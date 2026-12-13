"""Validation printout over build/raw/*.json."""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path
from typing import TYPE_CHECKING, Any

from console import report

if TYPE_CHECKING:
    from collections.abc import Sequence

Record = dict[str, Any]

RAW = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[1] / "build" / "raw_en"


def load_json(n: str) -> list[Record]:
    """Read a raw record table."""
    return json.loads((RAW / n).read_text(encoding="utf-8"))


journal, dialogue, scripts, cells, objects = (
    load_json("journal.json"),
    load_json("dialogue.json"),
    load_json("scripts.json"),
    load_json("cells.json"),
    load_json("objects.json"),
)


def jre(q: str) -> re.Pattern[str]:
    """Compile a pattern for journal writes to one quest."""
    return re.compile(rf'\bjournal\b[\s,]*"?\s*{re.escape(q)}\s*"?[\s,]', re.IGNORECASE)


def jmatch(rx: re.Pattern[str], text: str) -> bool:
    """Match a journal command even at the end of a script."""
    return bool(text) and bool(rx.search(text + "\n"))


def quest(qid: str, npc_ids: Sequence[str] = (), n_info_limit: int = 40) -> None:
    """Print journal stages and related dialogue for inspection."""
    report("=" * 78)
    report("QUEST", qid)
    q = next((x for x in journal if x["quest_id"].lower() == qid.lower()), None)
    if q is None:
        report("  NOT FOUND")
        return
    report("  name:", q["quest_name"])
    for s in q["stages"]:
        fl = "".join(c for c, b in (("N", s["quest_name"]), ("F", s["finished"]), ("R", s["restart"])) if b)
        report(
            "  stage {!s:<4} [{!s:<3}] ({!s}) {!s}".format(
                s["index"], fl, s["source"], s["text"][:110].replace("\r\n", " ")
            )
        )
    rx = jre(qid)
    hits = [d for d in dialogue if jmatch(rx, d["result_script"])]
    report(f"  dialogue infos with Journal in result: {len(hits)}")
    for d in hits[:n_info_limit]:
        who = (
            ", ".join(
                f"{k}={d[k]}" for k in ("actor", "race", "class", "faction", "cell", "pc_faction") if d[k]
            )
            or "anyone"
        )
        report(
            "   - INFO {} topic={!r} type={} speaker[{}] rank={} pcrank={} sex={} disp>={}".format(
                d["info_id"],
                d["topic"],
                d["type"],
                who,
                d["rank"],
                d["pc_rank"],
                d["sex"],
                d["disposition"],
            )
        )
        report("       conds:", "; ".join(c["text"] for c in d["conditions"]) or "-")
        report("       says:", d["text"][:80].replace("\r\n", " "))
        report(
            "       result:",
            " | ".join(line.strip() for line in d["result_script"].splitlines() if line.strip())[:160],
        )
    sh = [s for s in scripts if jmatch(rx, s["text"])]
    report("  scripts calling Journal for it: {!s}".format([s["id"] for s in sh]))
    for s in sh[:3]:
        for line in s["text"].splitlines():
            if rx.search(line + "\n"):
                report("      {}: {}".format(s["id"], line.strip()))
    for n in npc_ids:
        place(n)


def place(oid: str) -> None:
    """Report object placements, inventories and travel destinations."""
    o = next((x for x in objects if x["id"].lower() == oid.lower()), None)
    report(
        "  object {}: {}".format(
            oid,
            {
                k: o.get(k)
                for k in ("type", "name", "race", "class", "faction", "script", "essential", "level")
            }
            if o is not None
            else "NOT FOUND",
        )
    )
    if o is not None and o.get("inventory"):
        report("     inventory:", o["inventory"][:6])
    if o is not None and o.get("travel_destinations"):
        report("     travel:", o["travel_destinations"][:3])
    for c in cells:
        for r in c["refs"]:
            if (r["id"] or "").lower() == oid.lower():
                report(
                    "     placed in {}{} pos={} rot={} source={} deleted={}".format(
                        "interior " if c["interior"] else "exterior ",
                        c["name"] or c["id"] + " (" + str(c["region"]) + ")",
                        r["pos"],
                        r["rot"],
                        r["source"],
                        r["deleted"],
                    )
                )


def find_door_example() -> None:
    """Find a sample door link in the extract."""
    for c in cells:
        for r in c["refs"]:
            if r.get("door", {}).get("cell") and r["id"] and "seyda" in c["name"].lower():
                report("  sample door:", c["name"], r["id"], r["pos"], "->", r["door"])
                return


quest("MS_FargothRing", ["fargoth"])
quest("TR_DBAttack")  # Tribunal main quest
quest("BM_WolfGiver")  # Bloodmoon
# script-driven quest: first script that calls Journal; show its quest
report("=" * 78)
report("SCRIPT-DRIVEN JOURNAL")
sj = [s for s in scripts if re.search(r"\bjournal\b", s["text"], re.IGNORECASE)]
report("  scripts with 'Journal':", len(sj))
js = []
for s in sj:
    js.extend(
        (s["id"], m.group(1), m.group(2))
        for m in re.finditer(
            r'^\s*journal[\s,]+"?([A-Za-z0-9_]+)"?[\s,]+(\d+)', s["text"], re.IGNORECASE | re.MULTILINE
        )
    )
report("  sample journal calls in scripts:", js[:6])
if js:
    # prefer a quest with no dialogue result journal call
    pick = None
    for sid, q, i in js:
        rx = jre(q)
        if not any(jmatch(rx, d["result_script"]) for d in dialogue):
            pick = (sid, q, i)
            break
    pick = pick or js[0]
    report("  chosen script {} -> quest {} (stage {})".format(*pick))
    src = next(s for s in scripts if s["id"] == pick[0])
    report("  script text excerpt:")
    for line in src["text"].splitlines()[:25]:
        report("     |", line)
    quest(pick[1])
    # where is the script attached
    att = [o for o in objects if (o.get("script") or "").lower() == pick[0].lower()]
    report("  attached to objects:", [(o["type"], o["id"]) for o in att[:5]])
    for o in att[:2]:
        place(o["id"])

report("=" * 78)
report("TOTALS")
refs = [r for c in cells for r in c["refs"]]
live = [r for r in refs if not r["deleted"]]
tp = [r for r in live if r.get("door", {}).get("pos")]
report("  journal quests:", len(journal), " stages:", sum(len(q["stages"]) for q in journal))
report(
    "  dialogue infos:",
    len(dialogue),
    " (by type: {!s})".format(
        {t: sum(1 for d in dialogue if d["type"] == t) for t in ("topic", "greeting", "persuasion", "voice")}
    ),
)
report(
    "  cells:",
    len(cells),
    "(interior {}, exterior {})".format(
        int(sum(c["interior"] for c in cells)), int(sum(not c["interior"] for c in cells))
    ),
)
report("  references:", len(refs), " live:", len(live), " deleted:", len(refs) - len(live))
report(
    "  teleport doors:",
    len(tp),
    " with DNAM name:",
    sum(1 for r in tp if r["door"].get("cell")),
    " exterior (no DNAM):",
    sum(1 for r in tp if not r["door"].get("cell")),
)
report("  scripts:", len(scripts), " containing 'Journal':", len(sj))
report(
    "  scripts word 'Journal' in dialogue result scripts:",
    sum(1 for d in dialogue if re.search("\\bjournal\\b", d["result_script"] or "", re.IGNORECASE)),
)
report("  cells with pathgrid:", sum(1 for c in cells if c["pathgrid_points"]), " objects:", len(objects))
report(
    "  conditions unknown kind:",
    sum(
        1
        for d in dialogue
        for c in d["conditions"]
        if c["kind"].startswith("unknown") or c["op"].startswith("?")
    ),
)
