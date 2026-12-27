#!/usr/bin/env python3
"""Turn a picture drawn in text into an app's icon, as NewtonScript for the build.

  newton-icon.py ICON.txt [NAME]      prints NAME := {mask, bits, bounds}; NAME is kAppIcon

One character a pixel, one line a row: # is black, . is white, and a space is outside the
icon (whatever is behind it shows). Icons in Extras are about 24 wide and 27 high. The
package builder uses kAppIcon if a script sets it.
"""
import struct
import sys


def binary(rows, w, black):
    row_bytes = (w + 31) // 32 * 4
    out = struct.pack(">IHHhhhh", 0, row_bytes, 0, 0, 0, len(rows), w)
    for r in rows:
        bits = "".join("1" if c in black else "0" for c in r).ljust(row_bytes * 8, "0")
        out += int(bits, 2).to_bytes(row_bytes, "big")
    return out.hex().upper()


def main():
    if len(sys.argv) not in (2, 3):
        sys.exit(__doc__)
    path, name = sys.argv[1], (sys.argv[2] if len(sys.argv) == 3 else "kAppIcon")
    rows = open(path).read().rstrip("\n").split("\n")
    w = max(map(len, rows))
    rows = [r.ljust(w) for r in rows]
    odd = set("".join(rows)) - set("#. ")
    if odd or not w:
        sys.exit("%s: only #, . and spaces make an icon, not %r" % (path, "".join(sorted(odd))))
    print("// Made from %s by newton-icon.py." % path.rsplit("/", 1)[-1])
    print("%s := {" % name)
    print("\tmask: MakeBinaryFromHex(\"%s\", 'mask)," % binary(rows, w, "#."))
    print("\tbits: MakeBinaryFromHex(\"%s\", 'bits)," % binary(rows, w, "#"))
    print("\tbounds: {left: 0, top: 0, right: %d, bottom: %d}" % (w, len(rows)))
    print("};")


main()
