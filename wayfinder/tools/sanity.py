"""Sanity checks: compare record counts with `esmtool -r` and check INFO link integrity / ref overrides."""

import collections
import json
import os
import re
import subprocess
import sys

sys.path.insert(0, os.path.dirname(__file__))
import tes3
from tes3 import read_records

# usage: sanity.py [raw dir]   (default build/raw = the active language; build/raw_en = English reference)
RAW = (
    os.path.abspath(
        sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(__file__), "..", "build", "raw")
    )
    + "/"
)
man = json.load(open(RAW + "manifest.json"))
ENCODINGS = {"win1250": "cp1250", "win1251": "cp1251", "win1252": "cp1252"}
PATH = {f: man["files"][f]["path"] for f in man["load_order"]}
tes3.set_encoding(ENCODINGS[man["encoding"]])
print("sanity for", RAW, "locale", man.get("locale"), "encoding", man.get("encoding"))
ok = True
for f in man["load_order"]:
    out = subprocess.run(
        ["esmtool", "dump", "-r", "TES3", PATH[f]], check=True, capture_output=True, text=True
    ).stdout
    es = collections.Counter(re.findall(r"^Record: (\w+)", out, re.MULTILINE))
    mine = {k: v for k, v in man["records_per_file"][f].items() if not k.startswith("_")}
    diff = {k: (es.get(k), mine.get(k)) for k in set(es) | set(mine) if es.get(k) != mine.get(k)}
    print(
        f,
        "record-type counts esmtool vs reader: %s"
        % ("ALL EQUAL (%d types, %d records)" % (len(es), sum(es.values())) if not diff else diff),
    )
    ok &= not diff
# INFO chain integrity on merged list
dial = json.load(open(RAW + "dialogue.json"))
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
print("dialogue INFO prev-link mismatches against merged order: %d / %d (non-journal)" % (bad, tot))
jr = json.load(open(RAW + "journal.json"))
# FRMR override stats
n = coll = 0
for _fi, f in enumerate(man["load_order"]):
    for t, _fl, subs in read_records(PATH[f]):
        if t == "CELL":
            n += sum(1 for s, _ in subs if s == "FRMR")
merged = man["totals"]["refs_live"] + man["totals"]["refs_deleted"]
print("total FRMR in files:", n, "-> merged refs:", merged)
# regression: the ref-merge bug (master byte 0 = current file) collapsed distinct refs; vanilla files have no ref overrides
if n != merged:
    print("FAIL: merged ref count %d != total FRMR %d" % (merged, n))
    ok = False
for key, lo in (("land_cells", 1500),):
    if man.get(key, 0) < lo:
        print("FAIL: %s=%s" % (key, man.get(key)))
        ok = False
pgf = json.load(open(RAW + "pathgrids_full.json"))
badpg = sum(
    1 for g in pgf for a, b in g["edges"] if not (0 <= a < len(g["points"]) and 0 <= b < len(g["points"]))
)
print("pathgrid edges with out-of-range point index: %d (of %d pathgrids)" % (badpg, len(pgf)))
if badpg:
    ok = False
if man["unhandled_subrecords"]:
    print("note: unhandled subrecords", man["unhandled_subrecords"])
print(
    "MVRF subrecords in vanilla files:",
    sum(
        1
        for f in man["load_order"]
        for t, fl, subs in read_records(PATH[f])
        if t == "CELL"
        for s, _ in subs
        if s == "MVRF"
    ),
)
print(
    "DELE refs:",
    sum(
        1
        for f in man["load_order"]
        for t, fl, subs in read_records(PATH[f])
        if t == "CELL"
        for s, _ in subs
        if s == "DELE"
    ),
)
print(
    "INFO with DELE:",
    sum(
        1
        for f in man["load_order"]
        for t, fl, subs in read_records(PATH[f])
        if t == "INFO"
        for s, _ in subs
        if s == "DELE"
    ),
)
print(
    "record header deleted flag (0x20) any type:",
    sum(1 for f in man["load_order"] for t, fl, subs in read_records(PATH[f]) if fl & 0x20),
)
print("unhandled subrecords:", man["unhandled_subrecords"])
sys.exit(0 if ok else 1)
