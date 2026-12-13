# /// script
# requires-python = ">=3.11"
# dependencies = ["pyyaml", "typing-extensions; python_version < '3.12'"]
# ///
"""Build the review ledger from snapshots and reviewer verdicts.

Inputs for build/reports/quest_review.md:
   build/cache/baseline_pass1.json (rank-1 before the UESP pass), the current
   build/cache/quest_objectives.json and
   overrides/review.yaml (hand-written verdicts).  Run after build_quests.py:  uv run tools/make_review.py.

review.yaml:
  - quests: [id, ...]            # or a prefix glob like "b5_*"
    stages: all | [10, 20, start]   # default all
    verdict: correct | unresolved
    evidence: "UESP <page title>" | "data-only"
    note: "reason (required for unresolved)"
Later entries win.  A stage is "fixed-by-override" when overrides/quests.yaml has an entry for it (or it
is covered by
a vote group), "fixed-by-generator" when its rank-1 changed without an override and the entry says
correct, and
"unchecked" when no entry covers it.  Nothing is ever "correct" without an entry.
"""

from __future__ import annotations

import fnmatch
import json
from pathlib import Path
from typing import Any

import locale_map
import yaml
from console import report
from qmodel import CACHE, REPORTS, ROOT, SHARED_CACHE

Record = dict[str, Any]

MAX_SHOWN = 3

cur = json.loads((CACHE / "quest_objectives.json").read_text(encoding="utf-8"))["quests"]
base = json.loads((SHARED_CACHE / "baseline_pass1.json").read_text(encoding="utf-8"))["quests"]


entries = yaml.safe_load((ROOT / "overrides/review.yaml").read_text(encoding="utf-8")) or []
ovr = yaml.safe_load((ROOT / "overrides/quests.yaml").read_text(encoding="utf-8")) or {}
for _p in sorted(ROOT.glob("overrides/review.d/*.yaml")):
    entries += yaml.safe_load(Path(_p).read_text(encoding="utf-8")) or []
for _p in sorted(ROOT.glob("overrides/quests.d/*.yaml")):
    _e = yaml.safe_load(Path(_p).read_text(encoding="utf-8")) or {}
    ovr.setdefault("_vote_groups", []).extend(_e.pop("_vote_groups", None) or [])
    for _q, _v in _e.items():
        ovr.setdefault(str(_q).lower(), {}).update(_v or {})


def ovr_stages() -> set[tuple[str, str]]:
    """Collect individually reviewed quest stages."""
    out: set[tuple[str, str]] = set()
    for q, v in ovr.items():
        if q.startswith("_"):
            continue
        for k in v:
            out.add((q, str(k)))
    return out


def vote_stages() -> set[tuple[str, str]]:
    """Expand reviewed vote groups into quest stages."""
    out: set[tuple[str, str]] = set()
    for g in ovr.get("_vote_groups", []):
        for t in g["tiers"]:
            for m in t:
                for s in m["voted"]:
                    out.add((m["quest"], str(s)))
        for b in g.get("book_stages", []):
            out.add((b["quest"], str(b["stage"])))
    return out


OV = ovr_stages() | vote_stages()


def r1(q: str, k: int | str, src: Record) -> Record | None:
    """Look up the first objective for a stage."""
    st = src[q]["start"] if k == "start" else src[q]["stages"].get(str(k))
    if st is None:
        return None
    o = st["objectives"]
    return o[0] if o else None


_REV: dict[str, str] = {}


def en_topic(t: str) -> str:
    """Topic of the active language -> English topic (the baseline ledger and the verdicts are English)."""
    if not _REV:
        m = locale_map.ensure()
        for en, act in (m.get("topics") or {}).items():
            _REV.setdefault(act.lower(), en)
        _REV[""] = ""
    return _REV.get(t.lower(), t)


def sig(o: Record | None) -> str:
    """Summarize an objective for comparison in the ledger."""
    if o is None:
        return "none"
    t = ",".join(o["targets"][:3]) + ("+" if len(o["targets"]) > MAX_SHOWN else "")
    return "{} {}{} ->{} c{}".format(
        o["action"],
        t or "-",
        (" '{}'".format(en_topic(o["topic"]).lower())) if o.get("topic") else "",
        o["next"],
        o["confidence"],
    )


verd = {}
for e in entries:
    ids = []
    for pat in e["quests"]:
        ids += [q for q in cur if fnmatch.fnmatch(q, pat)]
    for q in ids:
        keys = ["start", *sorted(map(str, cur[q]["stages"]), key=int)]
        sel = keys if e.get("stages", "all") == "all" else [str(x) for x in e["stages"]]
        for k in sel:
            if k in keys:
                verd[(q, k)] = e
rows, counts = [], {}
for q in sorted(cur):
    for k in ["start", *sorted(map(str, cur[q]["stages"]), key=int)]:
        e = verd.get((q, k))
        if not e:
            continue
        b, a = r1(q, k, base) if q in base else None, r1(q, k, cur)
        v = e["verdict"]
        if v == "correct":
            if (q, k) in OV:
                v = "fixed-by-override"
            elif sig(b) != sig(a):
                v = "fixed-by-generator"
        elif v == "unresolved" and (q, k) in OV:
            v = "unresolved (override applied, partial)"
        note = e.get("note", "")
        if e["verdict"] == "unresolved" and not note:
            msg = f"unresolved entry without note: {q}/{k}"
            raise SystemExit(msg)
        counts[v.split(" ")[0]] = counts.get(v.split(" ")[0], 0) + 1
        ev = e["evidence"]
        rows.append((q, k, sig(b), sig(a), v + ((": " + note) if note and v != "correct" else ""), ev))
total = sum(len(v["stages"]) + 1 for v in cur.values())
out = [
    "# Quest review ledger",
    "",
    (
        "Rank-1 objective per journal stage. 'before' = generator output at the start of the UESP pass "
        "(build/cache/baseline_pass1.json); 'after' = current. Verdicts come from "
        "overrides/review.yaml; a stage that no entry covers is not listed (not "
        "checked)."
    ),
    "",
    "Stages listed: {} of {}. Counts: {!s}".format(
        len(rows), int(total), ", ".join("{}={}".format(*kv) for kv in sorted(counts.items()))
    ),
    "",
    "| quest | stage | rank-1 before | rank-1 after | verdict | evidence |",
    "|---|---|---|---|---|---|",
]
out.extend("| " + " | ".join(str(x).replace("|", "/") for x in r) + " |" for r in rows)
(REPORTS / "quest_review.md").write_text("\n".join(out) + "\n", encoding="utf-8")
report("rows", len(rows), counts)
