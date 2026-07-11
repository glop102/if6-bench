#!/usr/bin/env python3
"""Pack a Glulx executable into a .gblorb with one generated test image.

Usage: mkblorb.py bench.ulx bench.gblorb

The PNG is generated deterministically (RGB gradient/xor pattern) so the
Nix build stays reproducible without an image-tool dependency.
"""

import struct
import sys
import zlib


def make_png(w, h):
    def chunk(typ, data):
        return (struct.pack(">I", len(data)) + typ + data
                + struct.pack(">I", zlib.crc32(typ + data) & 0xFFFFFFFF))

    raw = b""
    for y in range(h):
        raw += b"\0" + bytes(
            v for x in range(w)
            for v in (x * 255 // w, y * 255 // h, (x ^ y) & 255)
        )
    ihdr = struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)  # 8-bit RGB
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr)
            + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def iff_chunk(typ, data):
    out = typ + struct.pack(">I", len(data)) + data
    if len(data) % 2:
        out += b"\0"
    return out


def main():
    exec_data = open(sys.argv[1], "rb").read()
    out_path = sys.argv[2]

    resources = [
        (b"Exec", 0, b"GLUL", exec_data),
        (b"Pict", 1, b"PNG ", make_png(128, 128)),
    ]

    ridx_len = 4 + 12 * len(resources)
    # FORM header (12) + RIdx chunk header (8) + RIdx body (+ pad)
    offset = 12 + 8 + ridx_len + (ridx_len % 2)

    entries = b""
    body = b""
    for usage, num, typ, data in resources:
        entries += struct.pack(">4sII", usage, num, offset)
        c = iff_chunk(typ, data)
        body += c
        offset += len(c)

    ridx = iff_chunk(b"RIdx", struct.pack(">I", len(resources)) + entries)
    form = b"IFRS" + ridx + body
    with open(out_path, "wb") as f:
        f.write(b"FORM" + struct.pack(">I", len(form)) + form)


if __name__ == "__main__":
    main()
