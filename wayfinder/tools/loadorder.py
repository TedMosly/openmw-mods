"""Resolve OpenMW data directories, load order and plugin text encoding."""

from __future__ import annotations

import struct
from pathlib import Path
from typing import TYPE_CHECKING, Any, TypedDict

if TYPE_CHECKING:
    from collections.abc import Sequence

Record = dict[str, Any]

QUOTES = 2
HIGH_BIT = 0x80
CYRILLIC_START = 0xC0
MIN_CYRILLIC_BYTES = 3
MIN_CYRILLIC_STRINGS = 20

DEFAULT_CFG = str(Path("~/.config/openmw/openmw.cfg").expanduser())
ENC_NAMES = {"win1250": "cp1250", "win1251": "cp1251", "win1252": "cp1252"}


def _unquote(v: str) -> str:
    v = v.strip()
    if len(v) >= QUOTES and v[0] == '"' and v[-1] == '"':
        v = v[1:-1]
    return v


class Config(TypedDict):
    """Data directories, enabled content and encoding from OpenMW."""

    data: list[str]
    content: list[str]
    encoding: str | None


def parse_cfg(path: str | Path) -> Config:
    """Return dict(data=[...], content=[...], encoding=str|None) of an openmw.cfg (later data dirs win)."""
    out: Config = {"data": [], "content": [], "encoding": None}
    with Path(path).open(encoding="utf-8", errors="replace") as stream:
        lines = stream.readlines()
    for raw_line in lines:
        line = raw_line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        k, v = line.split("=", 1)
        k, v = k.strip(), _unquote(v)
        if k == "data":
            out["data"].append(str(Path(v).expanduser()))
        elif k == "content":
            out["content"].append(v)
        elif k == "encoding":
            out["encoding"] = v
    return out


def find_file(datadirs: Sequence[str], name: str) -> str | None:
    """LAST data dir containing `name` (case-insensitive match); returns full path or None."""
    return next((path for d in reversed(datadirs) if (path := _list_dir_ci(d, name)) is not None), None)


def resolve(
    cfg_path: str | Path = DEFAULT_CFG, data: list[str] | None = None, plugins: list[str] | None = None
) -> tuple[list[tuple[str, str]], Config]:
    """-> (paths: [(name, fullpath)], cfg dict). Explicit --data / --plugins override the cfg values."""
    data = [] if data is None else data
    plugins = [] if plugins is None else plugins
    cfg: Config = (
        parse_cfg(cfg_path)
        if (Path(cfg_path).exists() and (not data or not plugins))
        else {"data": [], "content": [], "encoding": None}
    )
    datadirs = list(data) if data else cfg["data"]
    content = (
        list(plugins)
        if plugins
        else [c for c in cfg["content"] if c.lower().endswith((".esm", ".esp", ".omwaddon"))]
    )
    paths = []
    for c in content:
        p = find_file(datadirs, c)
        if p is None:
            msg = f"content file {c} not found in data dirs {datadirs}"
            raise SystemExit(msg)
        paths.append((c, p))
    return paths, cfg


def detect_encoding(path: str | Path, limit: int = 6000) -> tuple[str, Record]:
    """Estimate the encoding from the distribution of text bytes.

    Auto detection: look at NPC_ FNAM, CELL NAME, DIAL NAME and INFO NAME strings; cp1251 when many
    strings are mostly made of
    bytes 0xC0..0xFF (Cyrillic letters). English text only has the odd accented letter. -> (encoding,
    details).
    """
    with Path(path).open("rb") as f:
        data = f.read()
    pos, n = 0, len(data)
    total = cnt = cyr_strings = high_strings = 0
    while pos < n and cnt < limit:
        typ = data[pos : pos + 4]
        size = struct.unpack_from("<I", data, pos + 4)[0]
        # Small dialogue ESPs can have fewer than 20 translated topic names.
        # The INFO NAME subrecord holds the actual response or journal text.
        if typ in (b"NPC_", b"CELL", b"DIAL", b"INFO"):
            body = data[pos + 16 : pos + 16 + size]
            p = 0
            want = b"FNAM" if typ == b"NPC_" else b"NAME"
            while p < len(body):
                st = body[p : p + 4]
                ss = struct.unpack_from("<I", body, p + 4)[0]
                if st == want:
                    s = body[p + 8 : p + 8 + ss].split(b"\0")[0]
                    cnt += 1
                    total += 1
                    hb = [b for b in s if b >= HIGH_BIT]
                    if hb:
                        high_strings += 1
                        if sum(1 for b in hb if b >= CYRILLIC_START) >= MIN_CYRILLIC_BYTES and len(
                            hb
                        ) >= 0.5 * len(s):
                            cyr_strings += 1
                    if typ != b"NPC_":
                        break  # first NAME of CELL/DIAL only (later NAMEs in CELL are refs)
                p += 8 + ss
        pos += 16 + size
    enc = "win1251" if cyr_strings >= MIN_CYRILLIC_STRINGS else "win1252"
    return enc, {
        "strings": cnt,
        "strings_with_high_bytes": high_strings,
        "mostly_cyrillic_strings": cyr_strings,
    }


# Encoding alone cannot distinguish Western editions. All three official
# masters have this GMST, even the expansions with very few settings.
MARKERS = {
    "snewgame": {"New Game": "en", "Neues Spiel": "de", "Nouvelle partie": "fr"},
    "smaximumsavegamemessage": {
        "You have reached": "en",
        "Maximale Anzahl": "de",
        "Le nombre de": "fr",
        "Vous avez atteint": "fr",
    },
}


def detect_locale(path: str | Path, encoding: str) -> str | None:
    """Identify the edition from its encoding and localized records."""
    if encoding == "win1251":
        return "ru"
    with Path(path).open("rb") as stream:
        while header := stream.read(16):
            size = struct.unpack_from("<I", header, 4)[0]
            if header[:4] != b"GMST":
                stream.seek(size, 1)
                continue
            body = stream.read(size)
            fields = {}
            offset = 0
            while offset + 8 <= size:
                tag, length = struct.unpack_from("<4sI", body, offset)
                offset += 8
                fields[tag] = (
                    body[offset : offset + length].rstrip(b"\0").decode(ENC_NAMES[encoding], "replace")
                )
                offset += length
            for prefix, locale in MARKERS.get(fields.get(b"NAME", "").lower(), {}).items():
                if fields.get(b"STRV", "").startswith(prefix):
                    return locale
    return None  # a plugin may have no language markers


def _list_dir_ci(d: str, name: str) -> str | None:
    low = name.lower()
    try:
        for f in [entry.name for entry in Path(d).iterdir()]:
            if f.lower() == low:
                return str(Path(d) / f)
    except OSError:
        return None
    return None


def _edition_candidates(content: list[str], cfg: Config) -> Record:
    cands = {}
    directories = {}
    for name in content:
        for d in cfg["data"]:
            p = _list_dir_ci(d, name)
            if p is not None:
                enc, _ = detect_encoding(p)
                lang = detect_locale(p, enc)
                if lang is not None and lang:
                    directories.setdefault(d, lang)
                cands.setdefault(name, []).append((d, p, lang))
    for name, entries in cands.items():
        cands[name] = [(d, p, lang or directories.get(d, "en")) for d, p, lang in entries]
    return cands


def discover(cfg_path: str | Path = DEFAULT_CFG) -> tuple[dict[str, Record], str | None, Config]:
    """Find every language the OpenMW load order can provide.

    Returns (locales, active, cfg) where locales = { code: { "data": [dirs], "plugins": [names], "files":
    {name: path} } } and
    active = the locale the ENGINE would load (last data dir wins per file). A locale needs all its
    content files; for each file the
    LAST data dir holding a copy that decodes as that locale is used. Unmarked plugins inherit their
    directory language.
    """
    cfg = parse_cfg(cfg_path)
    content = [c for c in cfg["content"] if c.lower().endswith((".esm", ".esp", ".omwaddon"))]
    cands = _edition_candidates(content, cfg)
    codes = []
    for entries in cands.values():
        for _, _, code in entries:
            if code not in codes:
                codes.append(code)
    locales = {}
    for code in sorted(codes, key=lambda c: (c != "en", c)):
        files, dirs = {}, []
        for name in content:
            mine = [x for x in cands.get(name, []) if x[2] == code]
            if not mine:
                files = None
                break
            files[name] = mine[-1][1]
            if mine[-1][0] not in dirs:
                dirs.append(mine[-1][0])
        if files is not None and len(files) > 0:
            locales[code] = {
                "data": [d for d in cfg["data"] if d in dirs],
                "plugins": content,
                "files": files,
            }
    active = None
    if content and all(cands.get(n) for n in content):
        last = {cands[n][-1][2] for n in content}
        active = last.pop() if len(last) == 1 else None
    return locales, active, cfg
