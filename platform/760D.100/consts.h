/*
 *  760D 1.0.0 consts
 */

/* Same as 750D, checked on camera: 0x4D0002 = on */
#define CARD_LED_ADDRESS            0xD20B0A24
#define LEDON                       0x4D0002
#define LEDOFF                      0x4C0003

/* Boot hooks for boot-d678.c, from ROM disassembly, tested on camera.
 * Layout is identical to 750D 1.1.0: same entry offsets, cstart moved by +0x204. */
#define BR_PRE_CSTART      0xfe0a00a4 // call to function just before cstart
#define BR_CSTART          0xfe0a00fe // b.w to cstart (0xfe0cd1f0), end of firmware_entry
#define BR_BZERO32         0xfe0cd20e // blx bzero32 in cstart
#define BR_CREATE_ITASK    0xfe0cd262 // blx create_init_task at the very end

// Literal holding user_mem_start (0x1cc400), same value as 750D
#define PTR_USER_MEM_START 0xfe0cd27c

// entry literal pool ends at 0xfe0a0130; cstart code+pool is 0x9c
#define FIRMWARE_ENTRY_LEN 0x140
#define CSTART_LEN 0xa0

/* ---- Below: from 750D 1.1.0. Addresses marked "760D:" are verified in the ROM; the rest are unverified ---- */

/* "Malloc Information" */
#define MALLOC_STRUCT_ADDR 0x42498                    // 760D: from get_malloc_info (fe25b0d8)
//#define MALLOC_FREE_MEMORY (MEM(MALLOC_STRUCT + 8) - MEM(MALLOC_STRUCT + 0x1C)) // "Total Size" - "Allocated Size"
#define SRM_BUFFER_SIZE 0x296c000   /* print it from srm_malloc_cbr */
#define SRM_MAX_BUF_COUNT_VIDEO_MODE 1 // FIXME: this has not been checked.  1 is the max on 200D


/* high confidence */
#define DRYOS_ASSERT_HANDLER        0x260f0               // 760D: pointer read by assert fn fe538098

#define CURRENT_GUI_MODE (*(int*)0x273b8)                 // 760D: SetGUIRequestMode writes 0x27358+0x60

/**
 * Some GUI modes as dumped on camera
 * 0x01 - Play mode
 * 0x02 - Main menu
 * 0x2F - LV "Q" menu overlay
 * Note that overlays below timeout quickly, so they are bad for ML menu.
 * 0x5B - LV "Shutter speed" overlay
 * 0x5C - LV "Aperture" overlay
 * 0x5D - LV "Exposure compensation" overlay
 * 0x5E - LV "ISO" overlay
 */
#define GUIMODE_PLAY 1
#define GUIMODE_MENU 2

// In bindGUIEventFromGUICBR, look for "LV Set" => arg0 = 8
// Next, in SetGUIRequestMode, look at what code calls NotifyGUIEvent(8, something)
// skip RECORDING variant for now
#define GUIMODE_ML_MENU (lv ? 0x5B : GUIMODE_MENU)
//#define GUIMODE_ML_MENU (RECORDING ? 0 : lv ? 0x5B : GUIMODE_MENU)

// I can't find any official data. Unofficial say 100k
#define CANON_SHUTTER_RATING 100000

  #define DISPLAY_IS_ON               0x1  // TODO: find real value

#define GMT_FUNCTABLE               0xfe6edb88           // 760D: table copied by gui_main_task
#define GMT_NFUNCS                  0x7                  // size of table above

#define LVAE_STRUCT                 0x71530              // 760D: base written by the lvae ControlParam event proc (fe20bc72)
#define CONTROL_BV      (*(uint16_t*)(LVAE_STRUCT+0x20)) // via "lvae_sentcontrolbv"
#define CONTROL_BV_TV   (*(uint16_t*)(LVAE_STRUCT+0x22)) // via "lvae_setcontrolaeparam"
#define CONTROL_BV_AV   (*(uint16_t*)(LVAE_STRUCT+0x24)) // via "lvae_setcontrolaeparam"
#define CONTROL_BV_ISO  (*(uint16_t*)(LVAE_STRUCT+0x26)) // via "lvae_setcontrolaeparam"
#define CONTROL_BV_ZERO (*(uint16_t*)(LVAE_STRUCT+0x28)) // via "lvae_setcontrolaccumh"
  #define LVAE_DISP_GAIN  (*(uint16_t*)(LVAE_STRUCT+0x3C)) // via "lvae_setdispgain"
#define LVAE_MOV_M_CTRL (*(uint8_t* )(LVAE_STRUCT+0x1C)) // via "lvae_setmoviemanualcontrol"

//#define LVAE_ISO_STRUCT 0x71f28
//#define LVAE_ISO_MIN    (*(uint8_t* )LVAE_ISO_STRUCT + 0x0E ) // via string: ISOMin:%d
//#define LVAE_ISO_HIS    (*(uint8_t* )(LVAE_STRUCT+0xXX)) // no idea, not referenced in ./src?!
//#define LVAE_ISO_SPEED  (*(uint8_t* )(LVAE_STRUCT+0xXX))  //WRONG, not sure how to follow

  #define YUV422_LV_BUFFER_1 0x5F422800                    // 760D: IMG_VRAM1 in memory map (fe16b774)
  #define YUV422_LV_BUFFER_2 0x5F817000                    // 760D: IMG_VRAM2
  #define YUV422_LV_BUFFER_3 0x5FC0B800                    // 760D: IMG_VRAM3
    #define YUV422_LV_PITCH    1024

    #define YUV422_LV_BUFFER_DISPLAY_ADDR 0x0 // it expects this to be pointer to address
    #define YUV422_HD_BUFFER_DMA_ADDR 0x0 // it expects this to be shamem_read(some_DMA_ADDR)

    #define HALFSHUTTER_PRESSED         0

#define NUM_PICSTYLES 10 // Digic 6 but with 10 picstyles / single sharpness slider

  #define AUDIO_MONITORING_HEADPHONES_CONNECTED 0
#define INFO_BTN_NAME               "INFO"
#define Q_BTN_NAME                  "Q/SET"

  #define MIN_MSLEEP 11
  #define PLAY_MODE (gui_state == GUISTATE_PLAYMENU && CURRENT_GUI_MODE == GUIMODE_PLAY)
  #define MENU_MODE (gui_state == GUISTATE_PLAYMENU && CURRENT_GUI_MODE == GUIMODE_MENU)

    /* WRONG: copied straight from 200d/50d */
    // Definitely wrong / hacks / no testing at all:
extern int winsys_bmp_dirty_bit_neg;
#define WINSYS_BMP_DIRTY_BIT_NEG MEM(&winsys_bmp_dirty_bit_neg) // faked via function_overrides.c
#define FOCUS_CONFIRMATION 0 // wrong, but safe, no focus lock

    #define LV_BOTTOM_BAR_DISPLAYED 0x0 // wrong, fake bool
    // this block all copied from 50D, and probably wrong, though likely safe
    #define FASTEST_SHUTTER_SPEED_RAW 160
    #define MAX_AE_EV 2
    #define FLASH_MAX_EV 3
    #define FLASH_MIN_EV -10
    #define COLOR_FG_NONLV 80
    #define AF_BTN_HALFSHUTTER 0
    #define AF_BTN_STAR 1 // via CFn menu
    // another block copied from 50D
    #define GUIMODE_WB 5
    #define GUIMODE_FOCUS_MODE 9
    #define GUIMODE_DRIVE_MODE 8
    #define GUIMODE_PICTURE_STYLE 4
    #define GUIMODE_Q_UNAVI 0x18
    #define GUIMODE_FLASH_AE 0x22
    #define GUIMODE_PICQ 6

    // all these MVR ones are junk, don't try and record video and they probably don't get used?
    #define MVR_190_STRUCT (*(void**)0x1ed8) // look in MVR_Initialize for AllocateMemory call;
                                             // decompile it and see where ret_AllocateMemory is stored.
    #define div_maybe(a,b) ((a)/(b))
    // see mvrGetBufferUsage, which is not really safe to call => err70
    // macros copied from arm-console
    #define MVR_BUFFER_USAGE 70 /* obviously wrong, don't try and record video
           // div_maybe(-100*MEM(236 + MVR_190_STRUCT) - \
           // 100*MEM(244 + MVR_190_STRUCT) - 100*MEM(384 + MVR_190_STRUCT) - \
           // 100*MEM(392 + MVR_190_STRUCT) + 100*MEM(240 + MVR_190_STRUCT) + \
           // 100*MEM(248 + MVR_190_STRUCT), \
           // - MEM(236 + MVR_190_STRUCT) - MEM(244 + MVR_190_STRUCT) + \
           // MEM(240 + MVR_190_STRUCT) +  MEM(248 + MVR_190_STRUCT)) */
    #define MVR_FRAME_NUMBER (*(int*)(220 + MVR_190_STRUCT))
    //#define MVR_LAST_FRAME_SIZE (*(int*)(512 + MVR_752_STRUCT))
    #define MVR_BYTES_WRITTEN MEM((212 + MVR_190_STRUCT))

    #define IMGPLAY_ZOOM_LEVEL_ADDR (0x2CBC) //wrong, code looks different

//address of XimrContext structure to redraw in FEATURE_VRAM_RGBA
//0x78360 + 0x10 is pointer to XimrContext struct
#define XIMR_CONTEXT ((void*)0x784b0) // 760D: RefreshVrmsSurface passes 0x784a0+0x10 to XimrExe
