import unittest
import ptouch

suite "ptouch wrapper basics":
  test "constants are accessible":
    check FLAG_NONE == 0
    check FLAG_RASTER_PACKBITS != 0
    check int(AUTO_CUT) == (1 shl 6)

  test "media type lookup":
    let res = pt_mediatype(0'u8)
    check res != nil

  test "tape color strings":
    check pt_tapecolor(0x01'u8) == "White"
    check pt_tapecolor(0x08'u8) == "Black"

  test "text color strings":
    check pt_textcolor(0x01'u8) == "White"
    check pt_textcolor(0x08'u8) == "Black"

  test "list supported printers does not crash":
    ptouch_list_supported()

  test "raw status with dummy buffer does not crash":
    var buf: array[32, uint8]
    ptouch_rawstatus(addr buf[0])

  test "open device fails gracefully when no printer attached":
    expect OSError:
      discard openDevice()

  test "close device on nil pointer fails":
    expect OSError:
      closeDevice(nil)
