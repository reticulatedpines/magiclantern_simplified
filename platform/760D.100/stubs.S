/** \file
 * Entry points into the firmware image.
 *
 * These are the functions that we can call from our tasks
 * in the Canon 1.1.0 firmware for the EOS 750D.
 *
 */
/*
 * Copyright (C) 2021 Magic Lantern Team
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

/* Warning: there are some ARM32 stubs, not only thumb! */

/** Startup **/
NSTUB(MAIN_FIRMWARE_ADDR,  firmware_entry)
THUMB_FN(0xfe0cd1d0, pre_cstart_func)  // 760D: BR_PRE_CSTART target
THUMB_FN(0xfe0cd1f0, cstart)  // 760D: b.w at BR_CSTART
ARM32_FN(0x800072c0,  bzero32)                              // zeros out a data structure
THUMB_FN(0x80000f78,  create_init_task)                     // low-level DryOS initialization
THUMB_FN(0xfe0cd418, init_task)  // 760D: create_init_task arg in cstart

/** Tasks **/
//DATA_PTR(    0x44D0,  interrupt_level)
DATA_PTR(    0x44D4,  current_interrupt) // See fe0cd12c() which uses both current_interrupt and interrupt_level.
                                         // It's read from d4011000, this was consistent on 3 Digic 6 cams I checked.
DATA_PTR(    0x44F4,  current_task)                         // from task_create; pointer to the current task structure
THUMB_FN(    0x1a9c,  msleep)                               // argument is always multiple of 10
THUMB_FN(    0x1e44,  task_create)                          // used to start TaskMain, GuiMainTask etc
DATA_PTR(    0x4678,  task_max)

/** File I/O **/
THUMB_FN(0xfe45553a, _FIO_CreateFile)  // 760D: [FACH] FIO_CreateFile
THUMB_FN(0xfe4554c4, _FIO_OpenFile)  // 760D: "FIO_OpenFile Error"
THUMB_FN(0xfe455790, FIO_CloseFile)
THUMB_FN(0xfe455610, _FIO_ReadFile)  // 760D: "FIO_ReadFile Error"
THUMB_FN(0xfe455722, _FIO_WriteFile)
THUMB_FN(0xfe455680, FIO_SeekSkipFile)
THUMB_FN(0xfe45587c, _FIO_GetFileSize)  // 760D: "FIO_GetFileSize Error"
THUMB_FN(0xfe4555a4, _FIO_RemoveFile)
THUMB_FN(0xfe455c00, _FIO_RenameFile)
THUMB_FN(0xfe455d7e, _FIO_CreateDirectory)
THUMB_FN(0xfe456146, _FIO_FindFirstEx)
THUMB_FN(0xfe4561da, FIO_FindNextEx)
THUMB_FN(0xfe45625c, FIO_FindClose)
THUMB_FN(0xfe455e6e, FIO_Flush)

/** Debug messages **/
THUMB_FN(     0x268,  DryosDebugMsg)                        // lots of debug messages; format string is third argument

/** Eventprocs (call by name) **/
THUMB_FN(0xfe458cfa, call)  // 760D: looks up event proc by name, calls it

/** GUI timers **/
THUMB_FN(0xfe48c41e, SetHPTimerNextTick)  // 760D: same worker as SetHPTimerAfterNow
THUMB_FN(0xfe48c3ce, SetHPTimerAfterNow)  // 760D: "adapterDelayMicroSecond : SetHPTimerAfterNow"
THUMB_FN(0xfe457d64, SetTimerAfter)  // 760D: "StartAnimationTimer SetTimerAfter"
THUMB_FN(0xfe457dd6, CancelTimer)

/** Memory allocation **/
THUMB_FN(    0x10ea, _AllocateMemory)                       // via _alloc_dma_memory
THUMB_FN(    0x1284, _FreeMemory)                           // via _free_dma_memory
THUMB_FN(     0xf94,  GetMemoryInformation)                 // via _AllocateMemory
THUMB_FN(     0xf68,  GetSizeOfMaxRegion)                   // via _AllocateMemory
THUMB_FN(0x800056ec, _alloc_dma_memory)
THUMB_FN(0x80005718, _free_dma_memory)
THUMB_FN(0xfe538158, _malloc)  // 760D: called before "can't malloc"
THUMB_FN(0xfe53818e, _free)

/** Memory info **/
THUMB_FN(0xfe2236cc, malloc_info)  // 760D: "Malloc Information"
//THUMB_FN(0xfe1d7a54, memmap_info) // not ported to 760D
//THUMB_FN(0xfe15c96a, smemShowFix) // not ported to 760D
THUMB_FN(0xfe223764, sysmem_info)  // 760D: "System Memory Information"

/** Misc **/
THUMB_FN(0xfe454b8c, uart_printf)  // 760D: printf to stdout/UART, prints "%s READY" in init_task
THUMB_FN(0x8000469c,  vsnprintf)                            // from dryosdebugmsg, found via ""!!! ERROR !!!"'" print on uart

/** New stubs **/

/** Startup **/
//DATA_PTR(0x2bbfc, additional_version) // not ported to 760D
/* kitor: Please note that this points at '\n' char in char* with FW version */

/** Tasks **/
DATA_PTR(    0x46b4,  task_dispatch_hook)
THUMB_FN(0x80001722,  task_trampoline)
/*
 * kitor: task_create calls internal function (80000b88) which set up basic
 * task structure, and part of that is call to task_trampoline_caller (80001746)
 * (it is followed by check of caller return value).
 * task_trampoline_caller will pass task_trampoline+1 as parameter to another
 * function.
 */
THUMB_FN(0x80001358, _get_task_info_by_id)
/*
 * kitor: via extask (fe1d76d0). While on 5D3 it was called directly, now helper
 * is used. Find extask via string formats. Trace variables holding task id,
 * you will quickly find where it is verified (this is the mentioned helper).
 * In the helper code you will find call to our stub.
 */

/** Recursive locks **/
THUMB_FN(    0x3262,  CreateRecursiveLock)                  // "KernelDry/KerMisc.c"
THUMB_FN(    0x3448,  AcquireRecursiveLock)                 // "KernelDry/KerRLock.c", used in WINSYS_CreateController()
THUMB_FN(    0x3516,  ReleaseRecursiveLock)                 // "KernelDry/KerRLock.c"

/** Semaphores **/
THUMB_FN(    0x2fbc,  create_named_semaphore)
THUMB_FN(    0x30b2,  take_semaphore)                       // GetEndGuiInitState Take/Give
THUMB_FN(    0x3082,  take_semaphore_now)
THUMB_FN(    0x312a,  give_semaphore)

/** GUI **/
DATA_PTR(   0x2d2dc, gui_task_list)  // 760D: CtrlMan.c list (lock @0, current @8, signature @0x10), e.g. fe5a9a70
DATA_PTR(    0x4b18,  gui_main_struct)                      // structure used by gui_main_task
THUMB_FN(0xfe452318, SetGUIRequestMode)  // 760D: "SetGUIRequestMode(%d)"
THUMB_FN(0xfe141524, gui_main_task)  // 760D: msg_queue_receive loop over 7-entry GMT table
THUMB_FN(0xfe48c67c, gui_massive_event_loop)  // 760D: GUICMD_* strings
THUMB_FN(0xfe1414bc, gui_enqueue_message)  // 760D: "warning! QueueLength=%d"
THUMB_FN(0xfe456604, gui_init_end)  // 760D: "ERR EndGuiInit"
THUMB_FN(0xfe1416ca, GUI_Control)  // 760D: "GUI_Control"

/** Dialog API **/
THUMB_FN(0xfe46813e, dialog_redraw)  // 760D: StartPlayErrorApp, before assigning 0
THUMB_FN(0xfe461880, dialog_set_property_str)  // 760D: UpdateStroboZoomGuidance, char* buffer as 3rd param

/** GUI timers **/
THUMB_FN(0xfe675efc, CancelDateTimer)  // 760D: "CancelDateTimer"

/** Queue **/
THUMB_FN(    0x2ce8,  msg_queue_create)                     // easy to spot in create_gui_main_task aka GUI_initialize
THUMB_FN(    0x2db0,  msg_queue_receive)                    // used on gui queue in gui_main_task
THUMB_FN(    0x2f04,  msg_queue_post)                       // used in gui_enqueue_message
THUMB_FN(    0x2f3a,  msg_queue_count)                      // educated guess based on R/200D. Also xref from fn with "[TASK ERROR] GetNumOfEvent"

/** Memory **/
// SRM general
THUMB_FN(0xfe57564e, AllocateMemoryResource)  // 760D: Assert m_pfAllocMemoryCBR
THUMB_FN(0xfe57567c, AllocateContinuousMemoryResource)  // 760D: Assert m_pfContAllocMemoryCBR
THUMB_FN(0xfe575722, FreeMemoryResource)  // 760D: Assert m_pfFreeMemoryCBR
// SRM specific
THUMB_FN(0xfe40902a, SRM_AllocateMemoryResourceFor1stJob)
THUMB_FN(0xfe40b37a, SRM_FreeMemoryResourceFor1stJob)
// MemorySuite, MemoryChunk
THUMB_FN(0xfe45435e, ConcatMemorySuite)
THUMB_FN(0xfe453a9c, GetFirstChunkFromSuite)
THUMB_FN(0xfe454318, GetNextMemoryChunk)
THUMB_FN(0xfe45389c, GetMemoryAddressOfMemoryChunk)
THUMB_FN(0xfe45344a, CreateMemoryChunk)
THUMB_FN(0xfe453a10, AddMemoryChunk)
THUMB_FN(0xfe453f12, CreateMemorySuite)
THUMB_FN(0xfe453c2c, DeleteMemorySuite)  // 760D: "DeleteMemorySuite 0x%x"

/** Uncategorized **/
DATA_PTR(   0x2e0a4, sd_device)  // 760D: SD_DeviceCreate (fe280068)
THUMB_FN(0xfe53384a, _LoadCalendarFromRTC)  // 760D: RTC2062.c, 4 args, "LoadCalenderFromRTC"
THUMB_FN(0xfe641bde, ErrForCamera_handler)  // 760D: DlgErrForCamera.c

/** Properties **/
THUMB_FN(0xfe45801e, prop_register_slave)  // 760D: Assert "pRegisterSlave"
THUMB_FN(0xfe4580ee, _prop_request_change)  // 760D: Assert "pRequestChange"
THUMB_FN(0xfe458600, _prop_cleanup)  // 760D: PropertyMgr.c

/** PTP **/
THUMB_FN(0xfe42e4de, ptp_register_handler)  // 760D: AddListOperationFunction (fe42e460) wrapper

/** CFn **/
THUMB_FN(0xfe370d50, GetCFnData)  // 760D: "GetCFnData"
THUMB_FN(0xfe370dee, SetCFnData)
/**
 * RGBA / Compositor functions and structures
 */

/** General FEATURE_VRAM_RGBA stubs **/
THUMB_FN(0xfe2454c4, XimrExe)  // 760D: RefreshVrmsSurface, before "XimrExe"

/*
 * Pointer to first Canon RGBA buffer (GUI).
 * structure starts at 2d38c - easy to find from InitializeScreen
 *
 * 0x0  unknown
 * 0x4  is_initialized
 * 0x8  _rgb_vram_info (rgb buffer)
 * 0xc   bmp_vram_info.yuv1
 * 0x10  bmp_vram_info.yuv2
 * 0x14  bmp_vram_info.back_vram
 *
 * Structure is missing WinsysWait_v (vsync) semaphore as compared to D7+
 */
DATA_PTR(   0x2d3cc, _rgb_vram_info)  // 760D: InitializeScreen struct 0x2d3c4 + 8
DATA_PTR(   0x2d3d0, bmp_vram_info)  // 760D: InitializeScreen struct 0x2d3c4 + 0xc

/** Wrong on purpose **/
DATA_PTR(       0x0,  LCD_Palette)                          // D6 has no indexed RGB buffers.

/** App handlers **/
/**
 * Those can usually be found by looking at function address passed to
 * WINSYS_CreateDialogBox_wrapper / WINSYS_CreateDialogBox, just after some
 * debug message */
THUMB_FN(0xfe42279e, PlayMain_handler)  // 760D: CreateDialogBox arg in StartPlayMain
THUMB_FN(0xfe5bae18, ShootOlcApp_handler)  // 760D: CreateDialogBox arg in StartShootOlcApp
THUMB_FN(0xfe3cba54, LiveViewApp_handler)  // 760D: CreateDialogBox arg in StartLiveViewApp
//THUMB_FN(0xfe69c5d0,  LiveViewShutterApp_handler)         // msg: "LiveViewShutterApp"
THUMB_FN(0xfe481272, PlayMovieGuideApp_handler)  // 760D: CreateDialogBox arg in StartPlayMovieGuideApp

// See R180 stubs.s for details.
//DATA_PTR( 0x2BD60,  PlayMain_dialog)                      // in StartPlayMain(), 0x2bd54 + 0xc
//DATA_PTR( 0x35298,  ShootOlcApp_dialog)                   // in StartShootOlcApp()
DATA_PTR(   0x2fed0, LiveViewApp_dialog)  // 760D: in StartLiveViewApp()
//DATA_PTR( 0x35a58,  LiveViewShutterApp_dialog)            // in StartLiveViewShutterApp(), not sure if needed
//DATA_PTR( 0x3042c,  PlayMovieGuideApp_dialog)             // in StartPlayMovieGuideApp()
