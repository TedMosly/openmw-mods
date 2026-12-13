"""Validation printout over build/raw/*.json."""

import json
import os
import re
import sys

RAW = (
    sys.argv[1]
    if len(sys.argv) > 1
    else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "build", "raw_en")
)


def L(n):
    return json.load(open(os.path.join(RAW, n), encoding="utf-8"))


journal, dialogue, scripts, cells, objects = (
    L("journal.json"),
    L("dialogue.json"),
    L("scripts.json"),
    L("cells.json"),
    L("objects.json"),
)


def jre(q):
    return re.compile(r'\bjournal\b[\s,]*"?\s*%s\s*"?[\s,]' % re.escape(q), re.IGNORECASE)


def jmatch(rx, text):
    return bool(text) and bool(rx.search(text + "\n"))


def quest(qid, npc_ids=(), n_info_limit=40):
    print("=" * 78)
    print("QUEST", qid)
    q = next((x for x in journal if x["quest_id"].lower() == qid.lower()), None)
    if not q:
        print("  NOT FOUND")
        return
    print("  name:", q["quest_name"])
    for s in q["stages"]:
        fl = "".join(c for c, b in (("N", s["quest_name"]), ("F", s["finished"]), ("R", s["restart"])) if b)
        print(
            "  stage %-4s [%-3s] (%s) %s"
            % (s["index"], fl, s["source"], s["text"][:110].replace("\r\n", " "))
        )
    rx = jre(qid)
    hits = [d for d in dialogue if jmatch(rx, d["result_script"])]
    print("  dialogue infos with Journal in result: %d" % len(hits))
    for d in hits[:n_info_limit]:
        who = (
            ", ".join(
                "%s=%s" % (k, d[k])
                for k in ("actor", "race", "class", "faction", "cell", "pc_faction")
                if d[k]
            )
            or "anyone"
        )
        print(
            "   - INFO %s topic=%r type=%s speaker[%s] rank=%s pcrank=%s sex=%s disp>=%s"
            % (d["info_id"], d["topic"], d["type"], who, d["rank"], d["pc_rank"], d["sex"], d["disposition"])
        )
        print("       conds:", "; ".join(c["text"] for c in d["conditions"]) or "-")
        print("       says:", d["text"][:80].replace("\r\n", " "))
        print(
            "       result:",
            " | ".join(line.strip() for line in d["result_script"].splitlines() if line.strip())[:160],
        )
    sh = [s for s in scripts if jmatch(rx, s["text"])]
    print("  scripts calling Journal for it: %s" % [s["id"] for s in sh])
    for s in sh[:3]:
        for line in s["text"].splitlines():
            if rx.search(line + "\n"):
                print("      %s: %s" % (s["id"], line.strip()))
    for n in npc_ids:
        place(n)


def place(oid):
    o = next((x for x in objects if x["id"].lower() == oid.lower()), None)
    print(
        "  object %s: %s"
        % (
            oid,
            {
                k: o.get(k)
                for k in ("type", "name", "race", "class", "faction", "script", "essential", "level")
            }
            if o
            else "NOT FOUND",
        )
    )
    if o and o.get("inventory"):
        print("     inventory:", o["inventory"][:6])
    if o and o.get("travel_destinations"):
        print("     travel:", o["travel_destinations"][:3])
    for c in cells:
        for r in c["refs"]:
            if (r["id"] or "").lower() == oid.lower():
                print(
                    "     placed in %s%s pos=%s rot=%s source=%s deleted=%s"
                    % (
                        "interior " if c["interior"] else "exterior ",
                        c["name"] or c["id"] + " (" + str(c["region"]) + ")",
                        r["pos"],
                        r["rot"],
                        r["source"],
                        r["deleted"],
                    )
                )


def find_door_example():
    for c in cells:
        for r in c["refs"]:
            if r.get("door", {}).get("cell") and r["id"] and "seyda" in c["name"].lower():
                print("  sample door:", c["name"], r["id"], r["pos"], "->", r["door"])
                return


quest("MS_FargothRing", ["fargoth"])
quest("TR_DBAttack")  # Tribunal main quest
quest("BM_Rumors_001") if False else None
quest("BM_WolfGiver")  # Bloodmoon
# script-driven quest: first script that calls Journal; show its quest
print("=" * 78)
print("SCRIPT-DRIVEN JOURNAL")
sj = [s for s in scripts if re.search(r"\bjournal\b", s["text"], re.IGNORECASE)]
print("  scripts with 'Journal':", len(sj))
js = []
for s in sj:
    for m in re.finditer(
        r'^\s*journal[\s,]+"?([A-Za-z0-9_]+)"?[\s,]+(\d+)', s["text"], re.IGNORECASE | re.MULTILINE
    ):
        js.append((s["id"], m.group(1), m.group(2)))
print("  sample journal calls in scripts:", js[:6])
if js:
    # prefer a quest with no dialogue result journal call
    pick = None
    for sid, q, i in js:
        rx = jre(q)
        if not any(jmatch(rx, d["result_script"]) for d in dialogue):
            pick = (sid, q, i)
            break
    pick = pick or js[0]
    print("  chosen script %s -> quest %s (stage %s)" % pick)
    src = next(s for s in scripts if s["id"] == pick[0])
    print("  script text excerpt:")
    [print("     |", line) for line in src["text"].splitlines()[:25]]
    quest(pick[1])
    # where is the script attached
    att = [o for o in objects if (o.get("script") or "").lower() == pick[0].lower()]
    print("  attached to objects:", [(o["type"], o["id"]) for o in att[:5]])
    for o in att[:2]:
        place(o["id"])

print("=" * 78)
print("TOTALS")
refs = [r for c in cells for r in c["refs"]]
live = [r for r in refs if not r["deleted"]]
tp = [r for r in live if r.get("door", {}).get("pos")]
print("  journal quests:", len(journal), " stages:", sum(len(q["stages"]) for q in journal))
print(
    "  dialogue infos:",
    len(dialogue),
    " (by type: %s)"
    % {t: sum(1 for d in dialogue if d["type"] == t) for t in ("topic", "greeting", "persuasion", "voice")},
)
print(
    "  cells:",
    len(cells),
    "(interior %d, exterior %d)" % (sum(c["interior"] for c in cells), sum(not c["interior"] for c in cells)),
)
print("  references:", len(refs), " live:", len(live), " deleted:", len(refs) - len(live))
print(
    "  teleport doors:",
    len(tp),
    " with DNAM name:",
    sum(1 for r in tp if r["door"].get("cell")),
    " exterior (no DNAM):",
    sum(1 for r in tp if not r["door"].get("cell")),
)
print("  scripts:", len(scripts), " containing 'Journal':", len(sj))
print(
    "  scripts word 'Journal' in dialogue result scripts:",
    sum(1 for d in dialogue if re.search(r"\bjournal\b", d["result_script"] or "", re.IGNORECASE)),
)
print("  cells with pathgrid:", sum(1 for c in cells if c["pathgrid_points"]), " objects:", len(objects))
print(
    "  conditions unknown kind:",
    sum(
        1
        for d in dialogue
        for c in d["conditions"]
        if c["kind"].startswith("unknown") or c["op"].startswith("?")
    ),
)
