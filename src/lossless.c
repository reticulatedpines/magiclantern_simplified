#include "dryos.h"
#include "lens.h"
#include "raw.h"
#include "edmac.h"

#ifdef FEATURE_LOSSLESS_COMPRESS
struct TwoInTwoOutLosslessPath_args
{ 
  uint32_t * ResLockKey;
  uint32_t   ResLockKeySize;
  uint32_t * engio_cmd_1_prepare;
  uint32_t * engio_cmd_2_prepare;
  uint32_t * engio_cmd_pre_jpcore;
  uint32_t * engio_cmd_post_jpcore;
  uint32_t * engio_cmd_stop;
  uint32_t * engio_cmd_6_prepare;
  uint32_t * engio_cmd_7_prepare;
  uint32_t * engio_cmd_8_HIV_PPR;
  uint16_t * PPR_table;
  uint32_t * goes_to_obinteg_C0F0E000_size_0x188;
  uint32_t * goes_to_C0F21000_size_0x7E0;
  uint32_t * LuckyEnable_goes_to_C0F20000_size_0x1000;
  uint16_t   LuckyEnable;
  uint16_t   xRes;
  uint16_t   yRes;
  uint16_t   off_0x3E;
  uint32_t   SamplePrecision;
  uint32_t   off_0x44;
  uint32_t   RD1_Channel;
  uint32_t   RD1_StartFlags;
  uint32_t   RD1_Flags;
  uint32_t   RD1_Connection;
  void *     RD1_Address;
  uint32_t   RD1_Offset;
  uint32_t   RD2_Channel;
  uint32_t   RD2_StartFlags;
  uint32_t   RD2_Flags;
  uint32_t   RD2_Connection;
  void *     RD2_Address;
  uint32_t   RD2_Offset;
  uint32_t   WR1_Channel;
  uint32_t   WR1_StartFlags;
  uint32_t   WR1_Flags;
  uint32_t   WR1_Connection;
  struct memSuite * WR1_MemSuite;
  uint32_t   off_0x8C;
  uint32_t   WR2_Channel;
  uint32_t   WR2_StartFlags;
  uint32_t   WR2_Flags;
  uint32_t   WR2_Connection;
  void *     WR2_Address;
  uint32_t   WR2_Offset;
};

static struct TwoInTwoOutLosslessPath_args TITOL_Args;
static struct LockEntry *TITOL_ResLock = NULL;
static struct semaphore *lossless_sem = NULL;
static volatile int is_lossless_initialised = 0;
static int verbose = 0;

int lossless_initialised(void)
{
    return is_lossless_initialised;
}

static void LosslessCompleteCBR()
{
//    DryosDebugMsg(0, 0, "LosslessCompleteCBR\n");
    give_semaphore(lossless_sem);
}

/* pack two 16-bit values into a 32-bit one */
#define PACK32(lo,hi) (((uint32_t)(lo) & 0xFFFF) | ((uint32_t)(hi) << 16))

// Canon calls this system TwoInTwoOut, it has multiple functions.
// One is lossless, LJ92 compression.  ROMs use strings [TTL] and [TTJ],
// but TTL has obvious scope for confusion with Through The Lens, so we use TITOL.
void TITOL_SetArgs(int unused, void *TITOL_Args, int PictureSize);
void TITOL_Prepare(void *ResLock, void *TITOL_Args);
void TITOL_RegisterCBR(int id, void *cbr, void *cbr_arg);
void TITOL_SetFlags(int PictureType);
void TITOL_Start(void *TITOL_Args);
void TITOL_Stop(void *TITOL_Args);
void TITOL_Finish(void *ResLock, void *TITOL_Args, uint32_t *output_size);

/* edmac.c */
extern const uint32_t edmac_write_chan;
extern const uint32_t edmac_read_chan;

static void decompress_init(void);

// returns 1 for success, 0 for failure
static void lossless_init(void* unused)
{
    if (is_lossless_initialised)
        return; // should only be set if init succeeded previously

    if (lossless_sem == NULL)
        lossless_sem = create_named_semaphore(NULL, SEM_CREATE_LOCKED);

    if (lossless_sem == NULL)
        return;

#if defined(CONFIG_700D) || defined(CONFIG_650D) || defined(CONFIG_EOSM) || defined(CONFIG_100D)
    uint32_t resources[] = {
        0x00000 | edmac_channel_to_index(edmac_write_chan),
        0x10000 | edmac_channel_to_index(edmac_read_chan),
        0x20005,
        0x20016,
        0x30002,
        0x50034,
        0x5002d,
        0x50010,
        0x90001,
        0x90000,
        0xa0000,
        0x160000,
        0x260000,
        0x260001,
        0x260002,
        0x260003,
    };
#elif defined(CONFIG_5D3) || defined(CONFIG_6D)
    uint32_t resources[] = {
        0x00000 | edmac_channel_to_index(edmac_write_chan),
        0x10000 | edmac_channel_to_index(edmac_read_chan),
        0x30001,    /* Read connection 1 (uncompressed input) */
        0x2002d,    /* Write connection 45 (compressed output) */
      //0x20016,    /* Write connection 22 (for WR2 - not used) */
        0x50034,
        0x5002d,
        0x50010,
        0x90001,
        0x230000,
        0x160000,
        0x260000,
        0x260001,
        0x260002,
        0x260003,
    };
#elif defined(CONFIG_70D)
    uint32_t resources[] = {
        0x00000 | edmac_channel_to_index(edmac_write_chan),
        0x10000 | edmac_channel_to_index(edmac_read_chan),
        0x30001,    /* Read connection 1 (uncompressed input) */
        0x2002d,    /* Write connection 45 (compressed output) */
      //0x20016,    /* Write connection 22 (for WR2 - not used) */
        0x50034,
      //0x5002d,    /* workaround, TITOL_Prepare stucks otherwise if called in LV */
        0x50010,
        0x90001,
        0x230000,
        0x160000,
        0x260000,
        0x260001,
        0x260002,
        0x260003,
    };
#else
    return; // error, cannot init
#endif
    TITOL_ResLock = CreateResLockEntry(resources, COUNT(resources));
    if (TITOL_ResLock == NULL)
        return;

    decompress_init();

    // success
    is_lossless_initialised = 1;
    return;
}

static uint32_t start_time = 0;

/* returns output size if successful, negative on error */
int lossless_compress_raw_rectangle(
    struct memSuite * dst_suite, void * src,
    int src_width, int src_x, int src_y,
    int width, int height
)
{
    if (!is_lossless_initialised)
        return -1;

    /* setup photo quality (valid values: 0=RAW, 1=MRAW, 2=SRAW, 14, 15) */
    TITOL_SetArgs(0, &TITOL_Args, 0);

    /* trick the encoder so it configures slice width = image width */
    /* we'll have two slices on top of each other; this will give
     * valid lossless DNG as well, if we prepend a header :)
     */
    TITOL_Args.xRes = width;
    TITOL_Args.yRes = height;

    /* Default EDMAC channels may be used in LiveView;
     * use the ones from edmac_memcpy instead */
    TITOL_Args.RD1_Channel = edmac_read_chan;
    TITOL_Args.WR1_Channel = edmac_write_chan;

    /* set starting point (top-left corner) */
    /* we need to skip a multiple of 8 pixels horizontally for raw_pixblock alignment
     * and an even number of pixels vertically, to preserve the Bayer pattern
     */
    uint32_t src_adjusted = ((uint32_t)src & 0x1FFFFFFF)
        + ((src_x/8*8) + (src_y/2*2) * src_width) * 14/8;

    /* set buffers */
    TITOL_Args.WR1_MemSuite = dst_suite;
    TITOL_Args.WR2_Address  = 0;
    TITOL_Args.RD1_Address  = (void *) src_adjusted;

    /* to check whether the compression was successful */
    /* note: in dummy mode, dst_suite is NULL - don't check this case */
    void * WR1_Address = (TITOL_Args.WR1_MemSuite)
        ? GetMemoryAddressOfMemoryChunk(GetFirstChunkFromSuite(TITOL_Args.WR1_MemSuite))
        : 0;

    if (WR1_Address)
    {
        MEM(WR1_Address) = 0;
    }

    /* configure the processing modules */
    TITOL_Prepare(TITOL_ResLock, &TITOL_Args);

    if (is_camera("6D", "*") ||
        is_camera("650D", "*"))
    {
        /* not sure what exactly these do, but they seem to be required to get correct image
         * taken from register log diffs: http://www.magiclantern.fm/forum/index.php?topic=18443.msg197987#msg197987 */
        EngDrvOut(0xC0F37610, 0);       /* 0x11 on 650D, 0 on all other D5 (not sure if needed) */
        EngDrvOut(0xC0F37628, 0x71000); /* 72000 on 650D, 71000 on all other D5 */
        EngDrvOut(0xC0F3762C, 0x71000); /* 72000 on 650D, 71000 on all other D5 */
        EngDrvOut(0xC0F37630, 0x71000); /* 72000 on 650D, 71000 on all other D5 */
        EngDrvOut(0xC0F37634, 0x71000); /* 72000 on 6D and 650D, 71000 on all other D5 */
        EngDrvOut(0xC0F3763C, 0);       /* 0x1000000 on 6D and 650D, 0 on all other D5 */
        EngDrvOut(0xC0F37640, 0);       /* 0x2000000 on 6D and 650D, 0 on all other D5 */
        EngDrvOut(0xC0F37644, 0);       /* 0x4000000 on 6D and 650D, 0 on all other D5 */
        EngDrvOut(0xC0F37648, 0);       /* 0x8000000 on 6D and 650D, 0 on all other D5 */
    }

    if (is_camera("70D", "*"))
    {
        /* 70D is different */
        // EngDrvOut(0xC0F373F4, 0x00000000);  /* alternative fixing method; 0x7FFF7FFF on 70D */
        EngDrvOut(0xC0F373B4, 0);              /* 0x11 on 70D */
        EngDrvOut(0xC0F37300, PACK32(width    - 1,  height/2  - 1));  /* 0xE7B0ADF on 70D */
        EngDrvOut(0xC0F373E8, PACK32(width    - 1,  height/2  - 1));  /* 0xE7B0ADF on 70D */
    }
    else if (is_camera("DIGIC", "5"))
    {
        /* all other D5 models use this register instead */
        /* the hardware encoder (and other image processing modules that might be used)
         * expect slice width and slice height for these registers
         * Canon configuration: slice width = image width / 2, slice height = image height
         * our configuration:   slice width = image width, slice height = image height / 2 */
        EngDrvOut(0xC0F375B4, PACK32(width    - 1,  height/2  - 1));  /* 0xF6D0B8F on 5D3 */
    }

    if (is_camera("DIGIC", "5"))
    {
        /* required for full-res silent pictures? */
        /* this one doesn't seem to refer to slice size, but to total image size */
        /* sht_mirror shows 0xC0F13000 - 0xC0F13064 as RABBIT */
        EngDrvOut(0xC0F13068, PACK32(width    - 1,  height    - 1));  /* 0xF6D171F on 5D3 */
    }

    /* there are a few registers possibly related to RD2/WR2 - we don't use them */
    /* 5D3: [0xC0F375B4] <- 0xF6D0B8F, [0xC0F12020] <- 0x18A0127  =>  slice width / 10, slice height / 10 */
    /* 6D:  [0xC0F375B4] <- 0xE7B0ADF, [0xC0F12020] <- 0x13400E7  =>  slice width / 12, slice height / 12 */
    /* 70D: [0xC0F37300] <- 0xE7B0ADF, [0xC0F12020] <- 0x13400E7  =>  slice width / 12, slice height / 12 */
    /* 650D, 700D, 100D, EOSM, EOSM2:
     *      [0xC0F375B4] <- 0xDC70A4F, [0xC0F12020] <- 0x1B80149  =>  slice width / 8, slice height / 8 */
    if (0)
    {
        /* values for 5D3 - just for future reference */
        EngDrvOut(0xC0F12010,        width    - 1                 );  /* 0xB8F     */
        EngDrvOut(0xC0F12014, PACK32(width    - 1,  height/2  - 1));  /* 0xF6D0B8F */
        EngDrvOut(0xC0F1201C,        width/10 - 1                 );  /* 0x127     */
        EngDrvOut(0xC0F12020, PACK32(width/10 - 1,  height/20 - 1));  /* 0x18A0127 */
    }

    /* need to read the image data in 2 slices
     * default configuration is 2 vertical slices;
     * however, using 2 horizontal slices makes it easy
     * to just slap a DNG header, resulting in valid output.
     * 
     * => the input EDMAC will simply read the image as usual.
     */
    struct edmac_info RD1_info = {
        .xb     = width * 14/8,
        .yb     = height - 1,
        .off1b  = src_width * 14/8 - width * 14/8,
    };

    SetEDmac(TITOL_Args.RD1_Channel, TITOL_Args.RD1_Address, &RD1_info, TITOL_Args.RD1_Flags);

    if (verbose >= 2)
    {
        const char * WR1_SizeFmt = format_memory_size(GetSizeOfMemoryChunk(GetFirstChunkFromSuite(dst_suite)));
        printf("[TITOL] %dx%d %dbpp\n", TITOL_Args.xRes, TITOL_Args.yRes, TITOL_Args.SamplePrecision);
        printf(" WR1: %x EDMAC#%d<%d> (%x %s)\n",  WR1_Address,  TITOL_Args.WR1_Channel, TITOL_Args.WR1_Connection, TITOL_Args.WR1_MemSuite, WR1_SizeFmt);
        printf(" WR2: %x EDMAC#%d<%d>\n", TITOL_Args.WR2_Address,  TITOL_Args.WR2_Channel, TITOL_Args.WR2_Connection);
        printf(" RD1: %x EDMAC#%d<%d>\n", TITOL_Args.RD1_Address,  TITOL_Args.RD1_Channel, TITOL_Args.RD1_Connection);
        printf(" RD2: %x EDMAC#%d<%d>\n", TITOL_Args.RD2_Address,  TITOL_Args.RD1_Channel, TITOL_Args.RD2_Connection);
    }

    /* register our CBR, to be called when finished */
    TITOL_RegisterCBR(4, LosslessCompleteCBR, 0);
    
    /* this changes a few registers that appear to be bit fields */
    TITOL_SetFlags(0x10000);

    /* time the operation */
    start_time = get_us_clock();

    /* this starts the EDmac channels */
    TITOL_Start(&TITOL_Args);

    /* wait until finished */
    int err = take_semaphore(lossless_sem, 1000);

    if (verbose >= 2)
    {
        uint32_t stop_time = get_us_clock();
        printf("[TITOL] Elapsed time: %d us\n", (int)(stop_time - start_time));
    }

    /* stop processing; this will report output size */
    uint32_t output_size = 0;
    TITOL_Stop(&TITOL_Args);
    TITOL_Finish(TITOL_ResLock, &TITOL_Args, &output_size);

    if (verbose >= 1)
    {
        /* compute input size (uncompressed) */
        uint32_t input_size = RD1_info.xb * (RD1_info.yb + 1);

        int ratio_x100 = output_size * 10000.0 / input_size;
        printf("[TITOL] Output size : %s (%s%d.%02d%%)\n", format_memory_size(output_size), FMT_FIXEDPOINT2(ratio_x100));
    }

    if (err)
    {
        return -2;
    }

    /* do we have valid JPEG data in the output buffer? */
    if (WR1_Address && MEM(WR1_Address) != 0xC4FFD8FF)
    {
        return -3;
    }

    return output_size;
}

int lossless_compress_raw(struct raw_info * raw_info, struct memSuite * output_memsuite)
{
    return lossless_compress_raw_rectangle(
        output_memsuite, raw_info->buffer,
        raw_info->width, 0, 0,
        raw_info->width, raw_info->height
    );
}


/* decompression stuff wizardry goes here */
struct DecodeLossless_args
{
    void *address;
    int depth_type;
    int is_not_16bpp;
    int x_2;
    int x_1;
    int x_mul;
    int y_2;
    int ysize_raw;
    int y_mul;
};

void Setup_DecodeLosslessRawPath(struct DecodeLossless_args *args,
                                 void (*read_cbr)(int *), void (*done_cbr)(int *), int *cbr_ctx,
                                 int *a5);
void Start_DecodeLosslessPath(struct memSuite *a1);
void Cleanup_DecodeLosslessPath(void);
static struct semaphore *decompress_sem = NULL;

static void decompress_init(void)
{
#if defined(CONFIG_5D3_113) || defined(CONFIG_5D3_123) || defined(CONFIG_700D) \
    || defined(CONFIG_650D) || defined(CONFIG_EOSM) || defined(CONFIG_100D) \
    || defined(CONFIG_6D) || defined(CONFIG_70D)
    if (decompress_sem == NULL)
        decompress_sem = create_named_semaphore("decompress_sem", SEM_CREATE_LOCKED);
#endif
    // we use the creation of this sem to check if we can use decompress
}

/* this one is called when decompression is done */
static void DecodeLossless_DoneCBR(int *done)
{
    give_semaphore(decompress_sem);
}

/* the read cbr is not used */
static void DecodeLossless_ReadCBR(int *done)
{
}

int lossless_decompress_raw(
    struct memSuite * src, void * dst,
    int width, int height,
    int output_bpp
)
{
    if (!decompress_sem)
    {
        return -1;
    }

    struct DecodeLossless_args decode_opts;

    decode_opts.address = dst;
    decode_opts.depth_type = 4;
    decode_opts.is_not_16bpp = (output_bpp == 16) ? 0 : 1;
    decode_opts.x_1 = width;
    decode_opts.x_2 = 0;
    decode_opts.x_mul = 0;
    decode_opts.ysize_raw = height;
    decode_opts.y_2 = 0;
    decode_opts.y_mul = 0;
    
    /* we dont use that one */
    int done = 0;
    Setup_DecodeLosslessRawPath(&decode_opts, DecodeLossless_ReadCBR, DecodeLossless_DoneCBR, &done, &done);
    Start_DecodeLosslessPath(src);
    
    /* wait for decompression to finish */
    take_semaphore(decompress_sem, 0);
    
    /* clean up */
    Cleanup_DecodeLosslessPath();

    return 0;
}

INIT_FUNC("lossless_init", lossless_init);
#endif // FEATURE_LOSSLESS_COMPRESS
