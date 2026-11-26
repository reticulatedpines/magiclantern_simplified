/** \file
 * Entry points into the firmware image.
 *
 * These are the functions that we can call from our tasks
 * in the Canon 2.0.2 firmware for the EOS M.
 *
 */
/*
 * Copyright (C) 2012 Magic Lantern Team
 * 
 * This program is free software; you can redistribute it and/or
 * modify it under the terms of the GNU General Public License
 * as published by the Free Software Foundation; either version 2
 * of the License, or (at your option) any later version.
 * 
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 * 
 * You should have received a copy of the GNU General Public License
 * along with this program; if not, write to the
 * Free Software Foundation, Inc.,
 * 51 Franklin Street, Fifth Floor,
 * Boston, MA  02110-1301, USA.
 */

#include <stub.h>

.text

//#define RAM_OFFSET 0xFFA69590 // some functions are copied to RAM at around ff0c009c; they have to be called from RAM...


/** Startup **/
NSTUB(MAIN_FIRMWARE_ADDR, firmware_entry)
NSTUB(0xFF0C1C10,  cstart)
NSTUB(   0x36ED8,  bzero32)
NSTUB(    0x2EB8,  create_init_task)           // 2EB8
NSTUB(0xFF0C5484,  init_task)
///NSTUB(   0x468b8,  additional_version)

/** File I/O **/
NSTUB(0xFF3468F4,  FIO_CloseFile)
NSTUB(0xFF3478EC,  FIO_FindClose)                           // proper name: FindClose
NSTUB(0xFF34780C,  FIO_FindNextEx)
NSTUB(0xFF3466A4, _FIO_ReadFile)
NSTUB(0xFF346754,  FIO_SeekSkipFile)
NSTUB(0xFF346844, _FIO_WriteFile)
NSTUB(0xFF347150, _FIO_CreateDirectory)
NSTUB(0xFF346550, _FIO_CreateFile)
NSTUB(0xFF347718, _FIO_FindFirstEx)
NSTUB(0xFF346A70, _FIO_GetFileSize)
NSTUB(0xFF346494, _FIO_OpenFile)
NSTUB(0xFF3465FC, _FIO_RemoveFile)
NSTUB(0xFF346F88, _FIO_RenameFile)

/** GUI **/
NSTUB(   0x3E154,  gui_main_struct)
NSTUB(   0x58DA0,  gui_task_list)
NSTUB(0xFF0D7674,  GUI_Control)
NSTUB(0xFF1A805C,  SetGUIRequestMode)
NSTUB(0xFF0D7D18,  gui_init_end)
NSTUB(0xFF0D72A0,  gui_main_task)
// NSTUB(    ???,  GUI_SetLvMode)                           /* present on 7D.203, 500D.111, 5D2.212, 50D.109 */
// NSTUB(    ???,  GUI_SetMovieSize_a)                      /* present on 50D.109 */
// NSTUB(    ???,  GUI_SetMovieSize_b)                      /* present on 50D.109 */

/** ASIF **/
NSTUB(0xFF1350F0,  PowerAudioOutput)                        // Look for actrlCpowerControl Case 1 Sub
NSTUB(0xFF134CE4,  PowerMicAmp)
NSTUB(0xFF1330A0,  SetAudioVolumeOut)
NSTUB(0xFF10B190,  SetNextASIFADCBuffer)                    // Int16
NSTUB(0xFF10B378,  SetNextASIFDACBuffer)                    // Int16 Regular
NSTUB(0xFF134504,  SetSamplingRate)
NSTUB(0xFF10D148,  SoundDevActiveIn)
NSTUB(0xFF10A674,  StartASIFDMAADC)                         // To Regular
NSTUB(0xFF10AA48,  StartASIFDMADAC)                         // Needs Patches Or
NSTUB(0xFF10A920,  StopASIFDMAADC)                          // Regular -- Stop ASIF ADC - needed for future changes to mlv_snd.c
NSTUB(0xFF10ACC8,  StopASIFDMADAC)                          // NormalStopAsif
// NSTUB(0xFF10D3A0,  SoundDevShutDownIn)                   /* breaks the audio meters */
// NSTUB(    ???,  SetASIFMode)                             /* present on 700D.113 */
// NSTUB(    ???,  SetAudioVolumeIn)                        /* present on 6D.113 */

/** Audio **/
NSTUB(   0x3E46C,  sounddev)
NSTUB(0xFF339ADC, _audio_ic_read)                           // Good Candidate i2c read
NSTUB(0xFF339490, _audio_ic_write)                          // str:i2c(int *array)
NSTUB(0xFF7FBBDC,  audio_thresholds)
NSTUB(0xFF10CD40,  sounddev_task)
// NSTUB(    ???, _audio_ic_write_bulk)                     /* present on 6D.116 */
// NSTUB(    ???,  sounddev_active_in)                      /* present on 7D.203, 500D.111, 60D.111, 5D2.212, 600D.102, 650D.104, 550D.109, 1100D.105, 700D.113 */

/** Bitmap **/
NSTUB(   0x6BAB4,  LCD_Palette)                             // in InitializeBitmapDisplayDevice, right after 0xc0f14800
NSTUB(   0x6D2B4,  bmp_vram_info)                           // look in SetBitmapVramAddress - as in 60D

/** CFN **/
NSTUB(0xFF6818B4,  GetCFnData)
NSTUB(0xFF681ACC,  SetCFnData)
// NSTUB(    ???,  GUI_GetCFnForTab4)                       /* present on 7D.203 */
// NSTUB(    ???,  GUI_SetCFnForTab4)                       /* present on 7D.203 */

/** Camera interface? **/
NSTUB(0xC0220000,  camera_engine)

/** DMA **/
NSTUB(    0xAC40,  dma_memcpy)

/** Debug messages **/
NSTUB(   0x3EC7C,  dm_names)
NSTUB(    0x40d4,  DryosDebugMsg)
NSTUB(    0x4440,  dm_set_store_level)

/** Dialog API **/
NSTUB(0xFF4C48FC,  dialog_redraw)
NSTUB(0xFF52F748,  dialog_set_property_str)

/** Dialog handlers **/
NSTUB(0xFF6A2E00,  ErrCardForLVApp_handler)
NSTUB(0xFF520960,  ErrForCamera_handler)                    // ERR70, ERR80 etc (DlgErrForCamera.c, AJ_DIALOG.HANDLER_DlgErrForCamera.c)
NSTUB(0xFF53800C,  HideUnaviFeedBack_maybe)                 // look for StartUnaviFeedBackTimer
NSTUB(0xFF53A558,  LiveViewApp_handler)
NSTUB(0xFF6FBD44,  LiveViewShutterApp_handler)
NSTUB(0xFF715BA4,  PlayMain_handler)                        // StartPlayTouchPassFilterApp
NSTUB(0xFF5540E4,  PlayMovieGuideApp_handler)               // StartPlayMovieGuideApp
NSTUB(0xFF541BD4,  ShootOlcApp_handler)                     // AJ_DIALOG.HANDLER_DlgShootOlcInfo.c
// NSTUB(    ???,  LiveViewApp_handler_BL_JudgeBottomInfoDispTimerState)/* present on 60D.111, 6D.113, 600D.102, 650D.104, 550D.109, 1100D.105, 700D.113 */
// NSTUB(    ???,  LiveViewApp_handler_end)                 /* present on 60D.111, 600D.102, 650D.104, 550D.109, 1100D.105, 700D.113 */
// NSTUB(    ???,  LiveViewWifiApp_handler)                 /* present on 6D.113 */
// NSTUB(    ???,  StartPlayProtectGuideApp)                /* present on 7D.203, 5D2.212 */
// NSTUB(    ???,  StopPlayProtectGuideApp)                 /* present on 7D.203, 5D2.212 */

/** Display **/
// NSTUB(    ???,  MirrorDisplay)                           /* present on 60D.111, 600D.102, 650D.104, 550D.109, 1100D.105, 700D.113 */
// NSTUB(    ???,  NormalDisplay)                           /* present on 60D.111, 600D.102, 650D.104, 550D.109, 1100D.105, 700D.113 */
// NSTUB(    ???,  ReverseDisplay)                          /* present on 60D.111, 600D.102, 650D.104, 550D.109, 1100D.105, 700D.113 */

/** EDMAC **/
NSTUB(   0x1CA60,  AbortEDmac)
NSTUB(   0x1C76C,  ConnectReadEDmac)
NSTUB(   0x1C6A8,  ConnectWriteEDmac)
NSTUB(   0x1CBE8,  RegisterEDmacAbortCBR)
NSTUB(   0x1CB00,  RegisterEDmacCompleteCBR)
NSTUB(   0x1CC7C,  RegisterEDmacPopCBR)
NSTUB(   0x1C5FC,  SetEDmac)
NSTUB(   0x1C914,  StartEDmac)
NSTUB(   0x1CC24,  UnregisterEDmacAbortCBR)
NSTUB(   0x1CB3C,  UnregisterEDmacCompleteCBR)
NSTUB(   0x1CCB8,  UnregisterEDmacPopCBR)

/** Electronic Level **/
///NSTUB(0xFF1B4454,  GUI_SetRollingPitchingLevelStatus)

/** Engio **/
NSTUB(0xFF2C1694, _EngDrvOut)                               // AJ_EngDrvOut_1xVar_to_ShadowStruct
NSTUB(0xFF2C19AC, _engio_write)
NSTUB(0xFF2C1730,  shamem_read)                             // AJ_0x8FB0_engio_struct_n_R0_manipulation_to_get_ptr
// NSTUB(    ???,  EngDrvOut)                               /* present on 7D_MASTER.203 */

/** Eventprocs (call by name) **/
NSTUB(0xFF137C1C,  call)

/** Events **/
NSTUB(   0x2232C,  TryPostEvent)
NSTUB(   0x223B0,  TryPostEvent_end)
NSTUB(   0x21C4C,  TryPostStageEvent)
NSTUB(   0x21CD0,  TryPostStageEvent_end)

/** ExMem **/
NSTUB(    0x9638,  AddMemoryChunk)             // called before " 32(Src,bytes,Unit)=(%#lx,%#lx,%#lx)" in many places; see also hAddSuite
NSTUB(0xFF13B80C,  AllocateContinuousMemoryResource)        // m_pfContAllocMemoryCBR
NSTUB(0xFF13B7C0,  AllocateMemoryResource)                  // m_pfAllocMemoryCBR
NSTUB(    0x8B3C,  CreateMemoryChunk)          // called from CreateMemorySuite
NSTUB(    0x935C,  CreateMemorySuite)
NSTUB(    0x9154,  DeleteMemorySuite)
NSTUB(0xFF13B924,  FreeMemoryResource)                      // m_pfFreeMemoryCBR
NSTUB(    0x9708,  GetFirstChunkFromSuite)     // AJ_PackMemory_PackMem_p3
NSTUB(    0x90E0,  GetMemoryAddressOfMemoryChunk)
NSTUB(    0x9EA4,  GetNextMemoryChunk)
NSTUB(0xFF0E75DC,  SRM_AllocateMemoryResourceFor1stJob)
NSTUB(0xFF0EB63C,  SRM_FreeMemoryResourceFor1stJob)

/** GUI for old cameras **/
// NSTUB(    ???,  gui_change_lcd_state_post)               /* present on 7D.203, 500D.111, 50D.109, 5D2.212 */
// NSTUB(    ???,  gui_change_mode)                         /* present on 7D.203, 500D.111, 50D.109, 5D2.212, 600D.102, 550D.109, 1100D.105 */
// NSTUB(    ???,  gui_change_shoot_type_post)              /* present on 7D.203, 500D.111, 50D.109, 5D2.212 */
// NSTUB(    ???,  gui_init_event)                          /* present on 7D.203, 500D.111, 50D.109, 5D2.212 */
// NSTUB(    ???,  gui_local_post)                          /* present on 7D.203, 500D.111, 50D.109, 5D2.212, 600D.102, 550D.109, 1100D.105 */
// NSTUB(    ???,  gui_other_post)                          /* present on 7D.203, 500D.111, 50D.109, 5D2.212, 600D.102, 550D.109, 1100D.105 */
// NSTUB(    ???,  gui_post_10000085)                       /* present on 500D.111, 50D.109, 5D2.212 */
// NSTUB(    ???,  gui_timer_something)                     /* present on 7D.203, 500D.111, 50D.109, 5D2.212 */
// NSTUB(    ???,  gui_timer_struct)                        /* present on 7D.203, 500D.111, 60D.111, 50D.109, 5D2.212, 600D.102, 550D.109, 1100D.105 */

/** GUI timers **/
NSTUB(0xFF52CDC8,  CancelDateTimer)
NSTUB(    0xBEB8,  CancelTimer)
NSTUB(    0x5750,  SetHPTimerAfterNow)
NSTUB(    0x5840,  SetHPTimerNextTick)
NSTUB(    0xBCB8,  SetTimerAfter)

/** H264 Encoder **/
NSTUB(   0x4C124,  mvr_config)
NSTUB(0xFF2C0944,  mvrFixQScale)
NSTUB(0xFF2C043C,  mvrSetDefQScale)
// NSTUB(    ???,  mvrSetFullHDOptSize)                     /* present on 500D.111, 50D.109, 600D.102, 550D.109, 1100D.105 */
// NSTUB(    ???,  mvrSetGopOptSizeFULLHD)                  /* present on 600D.102, 550D.109, 1100D.105 */

/** Interrupts **/
NSTUB(0x3DD6C,     post_isr_hook)
NSTUB(0x3DD68,     pre_isr_hook)
// NSTUB(    ???,  isr_table_handler)                       /* present on 7D_MASTER.203 */
// NSTUB(    ???,  isr_table_param)                         /* present on 7D_MASTER.203 */

/** LCD Sensor **/
// NSTUB(    ???,  DispSensorStart)                         /* present on 500D.111, 50D.109, 5D2.212, 600D.102, 650D.104, 550D.109, 700D.113 */
// NSTUB(    ???,  LightMeasure_n_Callback_r0)              /* present on 7D.203, 5D2.212 */

/** Making the card bootable **/
NSTUB(   0x606DC,  sd_device)
NSTUB(0xFF4F8348,  fsuDecodePartitionTable)                 // AJ_fsuGetPart_related
// NSTUB(    ???,  cf_device)                               /* present on 550D.109, 60D.111, 7D.203, 1100D.105, 500D.111, 5D2.212, 50D.109 */
// NSTUB(     ???, cf_device_ptr)                           /* present on 5D3.113 */ -- EOSM doesn't have a cf_device

/** Memory allocation **/
NSTUB(    0x7C78,  GetMemoryInformation)
NSTUB(    0x7C24,  GetSizeOfMaxRegion)
NSTUB(    0x7ED8, _AllocateMemory)
NSTUB(    0x8274, _FreeMemory)
NSTUB(   0x22574, _alloc_dma_memory)
NSTUB(0xFF0C83BC, _free)                                    // see "can't malloc"
NSTUB(   0x225A8, _free_dma_memory)
NSTUB(0xFF0C8364, _malloc)
// NSTUB(    ???,  free_dma_memory)                         /* present on 7D_MASTER.203 */

/** Message queues **/
NSTUB(   0x1EE84,  msg_queue_count)            // 0x1EE84 Above "!!!!!!! QUE Overflo"
NSTUB(   0x1EB48,  msg_queue_create)
NSTUB(   0x1EE44,  msg_queue_post)             // 1EE44
NSTUB(   0x1EC58,  msg_queue_receive)          // 1EC58

/** PTP **/
NSTUB(0xFF45FBDC,  ptp_register_handler)

/** Properties **/
NSTUB(0xFF12018C, _prop_cleanup)
NSTUB(0xFF11FB04, _prop_request_change)
NSTUB(0xFF1200C0,  prop_deliver)
NSTUB(0xFF11F910,  prop_register_slave)
// NSTUB(    ???,  prop_unregister_slave)                   /* present on 7D.203 */

/** RPC (for 7D) **/
// NSTUB(    ???,  BulkInIPCTransfer)                       /* present on 7D.203 */
// NSTUB(    ???,  BulkOutIPCTransfer)                      /* present on 7D.203 */
// NSTUB(    ???,  QuickOutIPCTransfer)                     /* present on 7D.203 */
// NSTUB(    ???,  RegisterRPCHandler)                      /* present on 7D.203, 7D_MASTER.203 */
// NSTUB(    ???,  RequestRPC)                              /* present on 7D.203, 7D_MASTER.203 */

/** Recursive locks **/
NSTUB(   0x1EF90,  AcquireRecursiveLock)       // AJ_KernelDry_KerRLock.c
NSTUB(    0xA8DC,  CreateRecursiveLock)
NSTUB(   0x1F0A4,  ReleaseRecursiveLock)       // AJ_KernelDry_KerRLock.c_p2

/** ResLock **/
NSTUB(0xFF2C5848,  CreateResLockEntry)
NSTUB(0xFF2C5D10,  LockEngineResources)
NSTUB(0xFF2C5EB4,  UnLockEngineResources)

/** Semaphores **/
NSTUB(    0x6958,  create_named_semaphore)
NSTUB(    0x6BA4,  give_semaphore)
NSTUB(    0x6AB8,  take_semaphore)
NSTUB(    0x6A60,  take_semaphore_now)

/** Task info **/
NSTUB(   0x3F14C,  task_max)
NSTUB(   0x2CFA0,  get_task_info_by_id)            // AJ_task_trampoline_related_p10
NSTUB(   0x3DE78,  current_task)
NSTUB(     0x674,  current_interrupt)                       // in interrupt handler (0x18), where MEM(C0201004) is stored

/** Task sleep **/
NSTUB(    0x6F94,  msleep)                     // 6F94

/** Tasks **/
NSTUB(   0x3DD60,  task_dispatch_hook)
NSTUB(    0x7048,  task_create)
NSTUB(    0xC360,  task_trampoline)
// NSTUB(    ???,  current_task_ctx)                        /* present on 7D.203 */
// NSTUB(    ???,  next_task_ctx)                           /* present on 7D.203 */

// TwoInTwoOutLosslessPath related.  Some of these are not functions, but midway through functions
NSTUB(0xFF361498,  TITOL_SetArgs)     // fills TITOL_Args struct; PictureSize(Mem2ToRaw)
NSTUB(0xFF429210,  TITOL_Prepare)     // called right after ProcessTwoInTwoOutLosslessPath(R) Start;
                                      // calls [TITOL] GetPathResources and sets up the encoder for RAW/SRAW/MRAW
NSTUB(0xFF4281F4,  TITOL_RegisterCBR) // RegisterTwoInTwoOutLosslessPathCompleteCBR
NSTUB(0xFF36D124,  TITOL_SetFlags)    // called next, with PictureType as arguments
NSTUB(0xFF4292B8,  TITOL_Start)       // called next; starts the EDmac transfers
NSTUB(0xFF428440,  TITOL_Stop)        // called right after sssStopMem1ToRawPath
NSTUB(0xFF429328,  TITOL_Finish)      // called next; calls UnlockEngineResources and returns output size from JpCoreCompleteCBR
// lossless decode:
NSTUB(0xFF42DBD0,  Setup_DecodeLosslessRawPath)
NSTUB(0xFF42DC98,  Start_DecodeLosslessPath)
NSTUB(0xFF42DDFC,  Cleanup_DecodeLosslessPath)

/** Misc **/
NSTUB(0xFF132118,  LoadCalendarFromRTC)
NSTUB(   0x205CC,  vsnprintf)                  // 205CC
// NSTUB(    ???,  EnableImagePhysicalScreenParameter)      /* present on 7D.203, 50D.109, 5D2.212 */
// NSTUB(    ???,  FSUunMountDevice)                        /* present on 5D3.113 */
// NSTUB(    ???,  PtpDps_remote_release_SW1_SW2_worker)    /* present on 7D.203, 5D2.212 */
// NSTUB(    ???,  lv_path_struct)                          /* present on 60D.111, 600D.102, 550D.109, 1100D.105 */
// NSTUB(    ???,  memcpy)                                  /* present on 7D_MASTER.203 */

/** Unused stubs or porting notes **/
///NSTUB(0xFF4C3BC0,  CreateDialogBox)
///NSTUB(0xFF4C2B88,  DeleteDialogBox)
///NSTUB(0xFF19991C,  ENCODE_StartEncodeJpeg)
///NSTUB(0xFF346824,  FIO_SeekFile)
///NSTUB(0xFF0D783C,  GUI_ChangeMode)
///NSTUB(0xFF1BD13C,  GUI_GetFirmVersion)
///NSTUB(0x8c14, GetNumberOfChunks)
///NSTUB(0x87cc, GetRemainOfMemoryChunk)
///NSTUB(0x87fc, GetSizeOfMemoryChunk)
///NSTUB(0x8b34, GetSizeOfMemorySuite)
///NSTUB(0xFF1B4F70,  Gui_SetSoundRecord)                    // Look for GUI_setsoundrec - Just changes prop
///NSTUB(0xff658aa8,  LiveViewLevelApp_handler)
///NSTUB(0xFF623240,  LiveViewWbApp_handler)
///NSTUB(   0x35700,  MREQ_ISR)
///NSTUB(0xFF0E5808,  MVR_NotifyLvFrameTiming)
///NSTUB(0xFF1DD118,  MpuMonClose)
///NSTUB(0xFF1DD098,  MpuMonOpen)
///NSTUB(0xFF1DD2B8,  MpuMonRead)
///NSTUB(0xFF32D348,  MuteOff_0)
///NSTUB(0xFF32D300,  MuteOn_0)
///NSTUB(0xFF101E04,  PD_RemoteRelease)
///NSTUB(0xFF121774,  PROPAD_GetPropertyData)                  /* present on 7D.203, 60D.111, 6D.113, 5D3.113, 50D.109, 5D2.212, 600D.102, 550D.109 */
///NSTUB(0xFF5FF054,  PackMem_PopEDmacForMemorySuite)
///NSTUB(0xFF5FF25C,  PackMem_RegisterEDmacAbortCBRForMemorySuite)
///NSTUB(0xFF5FF124,  PackMem_RegisterEDmacCompleteCBRForMemorySuite)
///NSTUB(0xFF5FF1C0,  PackMem_RegisterEDmacPopCBRForMemorySuite)
///NSTUB(0xFF5FEE38,  PackMem_SetEDmacForMemorySuite)
///NSTUB(0xFF5FEF4C,  PackMem_StartEDmac)
///NSTUB(0x1caa8,  PopEDmac)                 // From popedmacformemorysuite
///NSTUB(0xFF425150,  ProcessPathForFurikake)
///NSTUB(0xFF4E4338,  RedrawDisplay)
///NSTUB(   0x35784,  SIO3_ISR)
///NSTUB(0xFF1299C4,  SetBitmapVramAddress)
///NSTUB(0x55cc,  SetHPTimerAfterTimeout)
///NSTUB(0xFF2BFAEC,  SetNextASIFDACBuffer_1)               // Int16 Direct Control
///NSTUB(0xFF10D174,  SoundDevActiveOut)
///NSTUB(0xFF10D3A0,  SoundDevShutDownIn_)                   // This is the real address
///NSTUB(0xFF2BF578,  StartASIFDMADAC_1)                    // Direct
///NSTUB(0xFF111D74,  StartASIFDMADAC_2)                    // SePlayStart
///NSTUB(0xFF10AC98,  StopASIFDMADAC_1)                     // NormalStopAsif
///NSTUB(0xFF2BF754,  StopASIFDMADAC_2)                     // ACTRL Direct
///NSTUB(0xFF4743D0,  StopASIFDMADAC_3)                     // AsifStopCBR
///NSTUB(0xFF133CA0,  StopASIFDMADAC_4)                     // StopPlayWavData
///NSTUB(0xFF111EE4,  StopASIFDMADAC_5)                     // TouchSoundSePlayStop
///NSTUB(0xFF111D10,  StopASIFDMADAC_6)                     // SeTerminate
///NSTUB(0xFF339938,  StopASIFDMADAC_7)                     // Call Play Stop
///NSTUB(0xFF130C94, _audio_ic_read_1)                      // Good Candidate i2c read
///NSTUB(0xFF339B00, _audio_ic_read_2)                      // Good Candidate i2c read
///NSTUB(0xFF0C10E4,  cli_save)
///NSTUB(0xFF143C18,  copy_malloc_info_maybe)
///NSTUB(0xFF4C135C,  ctrlman_dispatch_event)
///NSTUB(0x43d8,  dm_set_print_level)
///NSTUB(0xff1a4fc8,  gui_massive_event_loop)
///NSTUB(0xFF346230,  i2c_read)
///NSTUB(0xFF5B6688,  lvae_setdispgain)
///NSTUB(0xFF2C0968,  mvrSetPrintMovieLog)
///NSTUB(0xFF2C0378,  mvrSetQscale)
///NSTUB(0xFF1202E8,  prop_get_value)
///NSTUB(0xFF2A3378,  ptpPropSetUILock)
///NSTUB(0xFF3420F4,  register_func)
///NSTUB(    0x8FE4,  register_interrupt)
///NSTUB(0xFF642910,  sdReadBlk)
///NSTUB(0xFF0C10F8,  sei_restore)
///NSTUB(0xFF133DC0,  send_audio)
///NSTUB(0xFF334A98,  touch_cbr_canon)
///NSTUB(   0x8D330,  vram_info)
