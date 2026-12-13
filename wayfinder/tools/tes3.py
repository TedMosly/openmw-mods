"""Minimal pure-Python TES3 (Morrowind) ESM/ESP reader."""

from __future__ import annotations

import struct
from contextvars import ContextVar
from pathlib import Path
from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from collections.abc import Iterator

ENC = ContextVar(
    "encoding", default="cp1252"
)  # text encoding of the file being read (set per file by extract.py)


def set_encoding(enc: str) -> None:
    """Select the text encoding for subsequent records."""
    ENC.set(enc)


def dec(b: bytes) -> str:
    """Decode bytes with the current game encoding."""
    return b.decode(ENC.get(), errors="replace")


def cstr(b: bytes) -> str:
    """Decode a null-terminated game string."""
    i = b.find(b"\0")
    if i >= 0:
        b = b[:i]
    return b.decode(ENC.get(), errors="replace")


def read_records(path: str | Path) -> Iterator[tuple[str, int, list[tuple[str, bytes]]]]:
    """Yield (type, flags, [(subtype, bytes), ...]) for every top-level record."""
    with Path(path).open("rb") as f:
        data = f.read()
    pos, n = 0, len(data)
    while pos < n:
        typ = data[pos : pos + 4].decode("ascii", "replace")
        size, _h1, flags = struct.unpack_from("<III", data, pos + 4)
        body = data[pos + 16 : pos + 16 + size]
        pos += 16 + size
        subs: list[tuple[str, bytes]] = []
        p = 0
        while p < len(body):
            st = body[p : p + 4].decode("ascii", "replace")
            (ss,) = struct.unpack_from("<I", body, p + 4)
            subs.append((st, body[p + 8 : p + 8 + ss]))
            p += 8 + ss
        yield typ, flags, subs


def masters(subs: list[tuple[str, bytes]]) -> list[str]:
    """Read the plugin's master dependencies."""
    out = []
    for _i, (st, d) in enumerate(subs):
        if st == "MAST":
            out.append(cstr(d))
    return out
