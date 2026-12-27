#!/usr/bin/env python3
"""Turn a PNG into an app's icon, as NewtonScript for the build.

  newton-icon.py ICON.png [NAME]      prints NAME := {mask, bits, bounds}; NAME is kAppIcon

The picture is used pixel for pixel: black, white, and transparent outside the icon (whatever
is behind it shows). Extras has room for 29 by 29 pixels; Apple's advice is 25 by 25 or
smaller. The package builder uses kAppIcon if a script sets it.
"""
import struct
import sys

sys.dont_write_bytecode = True  # no __pycache__ beside the tools
import newton_png

BLACK, WHITE = (0, 0, 0, 255), (255, 255, 255, 255)


def binary(rows, w, on):
    row_bytes = (w + 31) // 32 * 4
    out = struct.pack(">IHHhhhh", 0, row_bytes, 0, 0, 0, len(rows), w)
    for r in rows:
        bits = "".join("1" if p in on else "0" for p in r).ljust(row_bytes * 8, "0")
        out += int(bits, 2).to_bytes(row_bytes, "big")
    return out.hex().upper()


def main():
    if len(sys.argv) not in (2, 3):
        sys.exit(__doc__)
    path, name = sys.argv[1], (sys.argv[2] if len(sys.argv) == 3 else "kAppIcon")
    w, h, rows = newton_png.read_rgba(path)
    for y, r in enumerate(rows):
        for x, p in enumerate(r):
            if p[3] and p not in (BLACK, WHITE):
                sys.exit("%s: the pixel at %d,%d is not black, white or fully transparent" % (path, x, y))
    if w > 29 or h > 29:
        sys.exit("%s: %d by %d pixels; Extras has room for 29 by 29" % (path, w, h))
    print("// Made from %s by newton-icon.py." % path.rsplit("/", 1)[-1])
    print("%s := {" % name)
    print("\tmask: MakeBinaryFromHex(\"%s\", 'mask)," % binary(rows, w, (BLACK, WHITE)))
    print("\tbits: MakeBinaryFromHex(\"%s\", 'bits)," % binary(rows, w, (BLACK,)))
    print("\tbounds: {left: 0, top: 0, right: %d, bottom: %d}" % (w, h))
    print("};")


main()
