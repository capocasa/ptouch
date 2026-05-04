import unittest
import ptouch

suite "ptouch wrapper basics":
  test "constants are accessible":
    check FLAG_NONE == 0
    check FLAG_RASTER_PACKBITS != 0
    check AUTO_CUT == (1 shl 6)

  test "media type lookup":
    let res = pt_mediatype(0'u8)
    # The function always returns a C string; ensure it is non‑null.
    check res != nil

  test "tape color strings":
    check pt_tapecolor(0x01'u8) == "White"
    check pt_tapecolor(0x08'u8) == "Black"

  test "text color strings":
    check pt_textcolor(0x01'u8) == "White"
    check pt_textcolor(0x08'u8) == "Black"

  test "open device fails gracefully when no printer attached":
    var dev: ptouch_dev = nil
    # ptouch_open returns non‑zero on failure; we expect that here.
    let rc = ptouch_open(dev)
    check rc != 0
