"""Print objective chains for quest IDs, for example uv run tools/show_quest.py ms_fargothring."""

from __future__ import annotations

import json
import sys
from typing import Any

from console import report
from qmodel import CACHE  # locale: env WF_LOCALE (default en)

Record = dict[str, Any]

d = json.loads((CACHE / "quest_objectives.json").read_text(encoding="utf-8"))
r1 = "--r1" in sys.argv
for qid in [a for a in sys.argv[1:] if not a.startswith("--")]:
    q = d["quests"][qid.lower()]
    report("=== {} ({})".format(q["id"], q["name"]))

    def show(label: str, st: Record, text: str = "") -> None:
        """Print one stage and its candidate objectives."""
        report(
            "[{}]{} {}".format(
                label,
                " FINISHED" if st.get("finished") else "",
                ("UNREACHABLE " if st.get("unreachable") else "") + text[:110].replace("\n", " "),
            )
        )
        for r, o in enumerate(st["objectives"][:1] if r1 else st["objectives"], 1):
            report(
                "   {}. ->{!s} c{} {!s} | {!s}{!s}  [{!s} {!s} {!s}]".format(
                    int(r),
                    o["next"],
                    int(o["confidence"]),
                    o["action"],
                    o["hint"],
                    " pos@" + str(o.get("space")) if o.get("space") else "",
                    o.get("_gate"),
                    ",".join(o.get("_feats", [])),
                    o.get("src"),
                )
            )
            for rq in o.get("requires", []):
                report("        req:", rq)

    show("start", q["start"])
    for n in sorted(map(str, q["stages"]), key=int):
        show(n, q["stages"][n], q["stages"][n]["text"])
