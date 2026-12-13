"""Minimal pure-Python TES3 (Morrowind) ESM/ESP reader."""

import struct

ENC = "cp1252"  # text encoding of the file being read (set per file by extract.py)


def set_encoding(enc):
    global ENC
    ENC = enc


def dec(b):
    return b.decode(ENC, errors="replace")


def cstr(b):
    i = b.find(b"\0")
    if i >= 0:
        b = b[:i]
    return b.decode(ENC, errors="replace")


def read_records(path):
    """Yield (type, flags, [(subtype, bytes), ...]) for every top-level record."""
    with open(path, "rb") as f:
        data = f.read()
    pos, n = 0, len(data)
    while pos < n:
        typ = data[pos : pos + 4].decode("ascii", "replace")
        size, _h1, flags = struct.unpack_from("<III", data, pos + 4)
        body = data[pos + 16 : pos + 16 + size]
        pos += 16 + size
        subs, p = [], 0
        while p < len(body):
            st = body[p : p + 4].decode("ascii", "replace")
            (ss,) = struct.unpack_from("<I", body, p + 4)
            subs.append((st, body[p + 8 : p + 8 + ss]))
            p += 8 + ss
        yield typ, flags, subs


def masters(subs):
    out = []
    for _i, (st, d) in enumerate(subs):
        if st == "MAST":
            out.append(cstr(d))
    return out
