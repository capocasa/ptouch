# Nimble package manifest for ptouch wrapper
version       = "0.1.0"
author        = "Your Name"
description   = "Nim wrapper for the libptouch C library (Brother P‑Touch printers)"
license       = "GPL-3.0"
srcDir        = "src"
requires "libusb"
# Enable recursive submodule fetching when building
# (nimble will automatically include files from the vendor directory)
