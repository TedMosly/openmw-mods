"""Sanity checks: compare record counts with `esmtool -r` and check INFO link integrity / ref overrides."""

import collections
import json
import re
import sys
from pathlib import Path

import tes3
from console import report
from process import run_tool
from tes3 import read_records

# usage: sanity.py [raw dir]   (default build/raw = the active language; build/raw_en = English reference)
RAW = Path(
    sys.argv[1] if len(sys.argv) > 1 else Path(__file__).resolve().parents[1] / "build" / "raw"
).resolve()
man = json.loads((RAW / "manifest.json").read_text(encoding="utf-8"))
ENCODINGS = {"win1250": "cp1250", "win1251": "cp1251", "win1252": "cp1252"}
PATH = {f: man["files"][f]["path"] for f in man["load_order"]}
tes3.set_encoding(ENCODINGS[man["encoding"]])
report("sanity for", RAW, "locale", man.get("locale"), "encoding", man.get("encoding"))
ok = True
for f in man["load_order"]:
    out = run_tool(["esmtool", "dump", "-r", "TES3", PATH[f]], check=True).stdout
    es = collections.Counter(re.findall(r"^Record: (\w+)", out, re.MULTILINE))
    mine = {k: v for k, v in man["records_per_file"][f].items() if not k.startswith("_")}
    diff = {k: (es.get(k), mine.get(k)) for k in set(es) | set(mine) if es.get(k) != mine.get(k)}
    report(
        f,
        "record-type counts esmtool vs reader: {!s}".format(
            diff or f"ALL EQUAL ({len(es)} types, {int(sum(es.values()))} records)"
        ),
    )
    ok &= not diff
# INFO chain integrity on merged list
dial = json.loads((RAW / "dialogue.json").read_text(encoding="utf-8"))
by = collections.defaultdict(list)
for d in dial:
    by[d["topic"].lower()].append(d)
bad = tot = 0
for entries in by.values():
    for i, d in enumerate(entries):
        tot += 1
        exp = entries[i - 1]["info_id"] if i else ""
        if d["prev"] != exp:
            bad += 1
report(f"dialogue INFO prev-link mismatches against merged order: {int(bad)} / {int(tot)} (non-journal)")
jr = json.loads((RAW / "journal.json").read_text(encoding="utf-8"))
# FRMR override stats
n = coll = 0
for _fi, f in enumerate(man["load_order"]):
    for t, _fl, subs in read_records(PATH[f]):
        if t == "CELL":
            n += sum(1 for s, _ in subs if s == "FRMR")
merged = man["totals"]["refs_live"] + man["totals"]["refs_deleted"]
report("total FRMR in files:", n, "-> merged refs:", merged)
# regression: the ref-merge bug (master byte 0 = current file) collapsed distinct refs; vanilla files
# have no ref overrides
if n != merged:
    report(f"FAIL: merged ref count {int(merged)} != total FRMR {int(n)}")
    ok = False
for key, lo in (("land_cells", 1500),):
    if man.get(key, 0) < lo:
        report(f"FAIL: {key}={man.get(key)}")
        ok = False
pgf = json.loads((RAW / "pathgrids_full.json").read_text(encoding="utf-8"))
badpg = sum(
    1 for g in pgf for a, b in g["edges"] if not (0 <= a < len(g["points"]) and 0 <= b < len(g["points"]))
)
report(f"pathgrid edges with out-of-range point index: {int(badpg)} (of {len(pgf)} pathgrids)")
if badpg:
    ok = False
if man["unhandled_subrecords"]:
    report("note: unhandled subrecords", man["unhandled_subrecords"])
report(
    "MVRF subrecords in vanilla files:",
    sum(
        (
            1
            for f in man["load_order"]
            for t, fl, subs in read_records(PATH[f])
            if t == "CELL"
            for s, _ in subs
            if s == "MVRF"
        )
    ),
)
report(
    "DELE refs:",
    sum(
        (
            1
            for f in man["load_order"]
            for t, fl, subs in read_records(PATH[f])
            if t == "CELL"
            for s, _ in subs
            if s == "DELE"
        )
    ),
)
report(
    "INFO with DELE:",
    sum(
        (
            1
            for f in man["load_order"]
            for t, fl, subs in read_records(PATH[f])
            if t == "INFO"
            for s, _ in subs
            if s == "DELE"
        )
    ),
)
report(
    "record header deleted flag (0x20) any type:",
    sum((1 for f in man["load_order"] for t, fl, subs in read_records(PATH[f]) if fl & 32)),
)
report("unhandled subrecords:", man["unhandled_subrecords"])
sys.exit(0 if ok else 1)
