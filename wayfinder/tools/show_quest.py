"""(WF_LOCALE=ru) Print the derived objective chain of quests: uv run tools/show_quest.py ms_fargothring [more ids]"""

import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from qmodel import CACHE  # locale: env WF_LOCALE (default en)

d = json.load(open(os.path.join(CACHE, "quest_objectives.json")))
r1 = "--r1" in sys.argv
for qid in [a for a in sys.argv[1:] if not a.startswith("--")]:
    q = d["quests"][qid.lower()]
    print("=== %s (%s)" % (q["id"], q["name"]))

    def show(label, st, text=""):
        print(
            "[%s]%s %s"
            % (
                label,
                " FINISHED" if st.get("finished") else "",
                ("UNREACHABLE " if st.get("unreachable") else "") + text[:110].replace("\n", " "),
            )
        )
        for r, o in enumerate(st["objectives"][:1] if r1 else st["objectives"], 1):
            print(
                "   %d. ->%s c%d %s | %s%s  [%s %s %s]"
                % (
                    r,
                    o["next"],
                    o["confidence"],
                    o["action"],
                    o["hint"],
                    (" pos@" + str(o.get("space"))) if o.get("space") else "",
                    o.get("_gate"),
                    ",".join(o.get("_feats", [])),
                    o.get("src"),
                )
            )
            for rq in o.get("requires", []):
                print("        req:", rq)

    show("start", q["start"])
    for n in sorted(q["stages"], key=int):
        show(n, q["stages"][n], q["stages"][n]["text"])
