"""Compare TES3 journal boundaries for an original plugin and a Russian translation.

Run python tools/check_translation.py path/to/original.esm path/to/translated.esm.
Checks structure, not translation quality. Does not distribute text or write game files.
"""

from __future__ import annotations

import argparse
import re
import struct
from collections import Counter
from typing import Any

from console import report
from tes3 import read_records


def journals(path: str, encoding: str) -> tuple[Any, ...]:
    """Collect journal stage flags and titles from a plugin."""
    groups, titles = {}, {}
    group = None
    for kind, _, fields in read_records(path):
        if kind == "DIAL":
            record = dict(fields)
            group = None
            if record.get("DATA") == b"\x04":
                group = record["NAME"].split(b"\0")[0].decode(encoding).lower()
                groups.setdefault(group, Counter())
        elif kind == "INFO" and group is not None:
            record = dict(fields)
            stage = struct.unpack_from("<i", record["DATA"], 4)[0]
            flags = tuple(k for k in ("QSTN", "QSTF", "QSTR", "DELE") if k in record)
            groups[group][stage, flags] += 1
            if "QSTN" in flags and "DELE" not in flags:
                titles[group] = record.get("NAME", b"").split(b"\0")[0].decode(encoding, "replace").strip()
    return groups, titles


def main() -> int:
    """Compare journal structure between original and translated plugins."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("original")
    parser.add_argument("russian")
    args = parser.parse_args()
    en, en_names = journals(args.original, "cp1252")
    ru, ru_names = journals(args.russian, "cp1251")
    changed = {k for k in en.keys() & ru.keys() if en[k] != ru[k]}
    report("Journal records EN / RU:", len(en), len(ru))
    report("INFO records EN / RU:", *(sum(sum(c.values()) for c in x.values()) for x in (en, ru)))
    report("Named records EN / RU:", len(en_names), len(ru_names))
    report(
        "RU names containing Cyrillic:", sum(bool(re.search("[\u0410-Яа-яЁё]", n)) for n in ru_names.values())
    )
    for caption, keys in [
        ("Missing", en.keys() - ru.keys()),
        ("Extra", ru.keys() - en.keys()),
        ("Stage or flag changes", changed),
        ("Title ID changes", en_names.keys() ^ ru_names.keys()),
    ]:
        report(caption, len(keys), *sorted(keys)[:10])
    return int(en != ru or en_names.keys() != ru_names.keys())


if __name__ == "__main__":
    raise SystemExit(main())
