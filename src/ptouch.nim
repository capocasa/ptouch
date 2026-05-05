# Nim wrapper for libptouch (Brother P-Touch printers)

# Compile the original C source and include the header directory.
{.compile: "vendor/ptouch-print/src/libptouch.c".}
{.passC: "-Ivendor/ptouch-print/include".}

when defined(freebsd):
  {.passL: "-lusb".}
else:
  {.passL: "-lusb-1.0".}

type
  PtDevInfoObj* {.importc: "struct _pt_dev_info", header: "ptouch.h".} = object
    vid*: cint
    pid*: cint
    name*: cstring
    max_px*: cint
    dpi*: cint
    flags*: cint
  PtDevInfo* = ptr PtDevInfoObj

  PtDevStatObj* {.importc: "struct _ptouch_stat", header: "ptouch.h".} = object
    # Omitted fields – only a pointer is needed for the API.
  PtDevStat* = ptr PtDevStatObj

  PtTouchDevObj* {.importc: "struct _ptouch_dev", header: "ptouch.h".} = object
    h*: pointer            # libusb_device_handle*
    devinfo*: PtDevInfo
    status*: PtDevStat
    tape_width_px*: uint16
  PtTouchDev* = ptr PtTouchDevObj

const
  FLAG_NONE* = 0
  FLAG_UNSUP_RASTER* = 1 shl 0
  FLAG_RASTER_PACKBITS* = 1 shl 1
  FLAG_PLITE* = 1 shl 2
  FLAG_P700_INIT* = 1 shl 3
  FLAG_USE_INFO_CMD* = 1 shl 4
  FLAG_HAS_PRECUT* = 1 shl 5
  FLAG_D460BT_MAGIC* = 1 shl 6

type
  PtPageFlags* = enum
    FEED_NONE = 0x0,
    FEED_SMALL = 0x08,
    FEED_MEDIUM = 0x0c,
    FEED_LARGE = 0x1a,
    AUTO_CUT = 1 shl 6,
    MIRROR = 1 shl 7

# Function declarations – direct bindings to the C library.
proc ptouch_open*(ptdev: var PtTouchDev): cint {.importc, header: "ptouch.h".}
proc ptouch_close*(ptdev: PtTouchDev): cint {.importc, header: "ptouch.h".}
proc ptouch_send*(ptdev: PtTouchDev, data: ptr uint8, len: csize_t): cint {.importc, header: "ptouch.h".}
proc ptouch_init*(ptdev: PtTouchDev): cint {.importc, header: "ptouch.h".}
proc ptouch_lf*(ptdev: PtTouchDev): cint {.importc, header: "ptouch.h".}
proc ptouch_ff*(ptdev: PtTouchDev): cint {.importc, header: "ptouch.h".}
proc ptouch_get_dpi*(ptdev: PtTouchDev): cint {.importc, header: "ptouch.h".}
proc ptouch_calc_tape_px*(ptdev: PtTouchDev, tape_with_mm: uint8): cint {.importc, header: "ptouch.h".}
proc ptouch_get_max_width*(ptdev: PtTouchDev): csize_t {.importc, header: "ptouch.h".}
proc ptouch_get_tape_width*(ptdev: PtTouchDev): csize_t {.importc, header: "ptouch.h".}
proc ptouch_get_max_lines*(ptdev: PtTouchDev, fontsize_px: cint): cint {.importc, header: "ptouch.h".}
proc ptouch_page_flags*(ptdev: PtTouchDev, page_flags: uint8): cint {.importc, header: "ptouch.h".}
proc ptouch_finalize*(ptdev: PtTouchDev, chain: cint): cint {.importc, header: "ptouch.h".}
proc ptouch_getstatus*(ptdev: PtTouchDev, timeout: cint): cint {.importc, header: "ptouch.h".}
proc ptouch_getmaxwidth_legacy*(ptdev: PtTouchDev): cint {.importc: "ptouch_getmaxwidth", header: "ptouch.h".}
proc ptouch_send_d460bt_magic*(ptdev: PtTouchDev): cint {.importc, header: "ptouch.h".}
proc ptouch_send_d460bt_chain*(ptdev: PtTouchDev): cint {.importc, header: "ptouch.h".}
proc ptouch_enable_packbits*(ptdev: PtTouchDev): cint {.importc, header: "ptouch.h".}
proc ptouch_info_cmd*(ptdev: PtTouchDev, size_x: cint): cint {.importc, header: "ptouch.h".}
proc ptouch_send_precut_cmd*(ptdev: PtTouchDev, precut: cint): cint {.importc, header: "ptouch.h".}
proc ptouch_rasterstart*(ptdev: PtTouchDev): cint {.importc, header: "ptouch.h".}
proc ptouch_sendraster*(ptdev: PtTouchDev, data: ptr uint8, len: csize_t): cint {.importc, header: "ptouch.h".}
proc ptouch_list_supported*() {.importc, header: "ptouch.h".}
proc ptouch_rawstatus*(raw: ptr uint8) {.importc, header: "ptouch.h".}
proc pt_mediatype*(media_type: uint8): cstring {.importc, header: "ptouch.h".}
proc pt_tapecolor*(tape_color: uint8): cstring {.importc, header: "ptouch.h".}
proc pt_textcolor*(text_color: uint8): cstring {.importc, header: "ptouch.h".}

# Ergonomic wrappers.

proc openDevice*(): PtTouchDev =
  var dev: PtTouchDev = nil
  if ptouch_open(dev) != 0:
    raise newException(OSError, "Failed to open PTouch device")
  return dev

proc closeDevice*(ptdev: PtTouchDev) =
  if ptouch_close(ptdev) != 0:
    raise newException(OSError, "Failed to close PTouch device")
