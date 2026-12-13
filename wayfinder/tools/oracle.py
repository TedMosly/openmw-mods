# /// script
# requires-python = ">=3.10"
# dependencies = ["pyyaml", "typing-extensions; python_version < '3.12'"]
# ///
"""Oracle metric: how often does the generator (WITHOUT overrides) agree with the reviewers' overrides?

  uv run tools/oracle.py                  agreement table (reads build/cache/quest_objectives{,_pre}.json)
  uv run tools/oracle.py --list CLASS     list the stages of one mismatch class
  uv run tools/oracle.py --snapshot NAME  save rank-1 signatures of all stages (build/cache/snap_NAME.json)
  uv run tools/oracle.py --diff NAME      list NON-overridden stages whose rank-1 changed since the snapshot

Oracle set = every stage with a `replace` override (vote-group expansions excluded).  Stages with only suppress/append are
reported separately with the final rank-1 as reference.
match = same action class (talk/bring, kill, activate/get/equip, goto, escort, wait/note) and overlapping targets (or the same
space, or both without targets), and the generator's rank-1 has no blocking `requires` (dead/item/journal) that the override lacks.
"""

import json
import os
import re
import sys
from collections import Counter

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from qmodel import CACHE, ROOT

CLS = {
    "talk": "talk",
    "bring": "talk",
    "kill": "kill",
    "activate": "act",
    "get": "act",
    "equip": "act",
    "goto": "goto",
    "escort": "escort",
    "wait": "wait",
    "note": "wait",
}
FAIL_RE = re.compile(
    r"\b(died|dead|death|failed|fail|refused|refuse|expelled|no longer|too late|lost|killed|murdered|"
    r"declined|abandon\w*|cannot|can't|never|betray\w*|ruined|destroyed|banished|dismissed)\b",
    re.IGNORECASE,
)
CLASSES = [
    "kill-vs-talk",
    "failure-branch",
    "missing-prev-quest-gate",
    "bogus-dead-require",
    "bogus-journal-gate",
    "bogus-item-require",
    "escort",
    "gold",
    "wrong-choice",
    "finished-stage-objective",
    "other",
]


def load_overrides_raw():
    import glob

    import yaml

    paths = [os.path.join(ROOT, "overrides", "quests.yaml")] + sorted(
        glob.glob(os.path.join(ROOT, "overrides", "quests.d", "*.yaml"))
    )
    ov, votes = {}, set()
    for p in paths:
        d = yaml.safe_load(open(p)) or {}
        for g in d.pop("_vote_groups", None) or []:
            for tier in g["tiers"]:
                for m in tier:
                    for st in m["voted"]:
                        votes.add((m["quest"].lower(), str(st)))
            for b in g.get("book_stages", []):
                votes.add((b["quest"].lower(), str(b["stage"])))
        for q, v in d.items():
            for s, b in (v or {}).items():
                ov.setdefault(str(q).lower(), {})[str(s)] = b
    return ov, votes


def req_keys(o, types=("dead", "item", "journal"), other=None):
    """Set of (type, id) of the objective's requirements.  With `other` (the reference objective): an item requirement
    counts as matched, and is represented by the reference's id, when any of its alternative ids (`ids`) is required there.
    """
    ref_items = set()
    if other is not None:
        for r in other.get("requires", []):
            if r["type"] == "item":
                ref_items.update(r.get("ids") or [r.get("id")])
    out = set()
    for r in o.get("requires", []):
        t = r["type"]
        if t == "item" and str(r.get("id", "")).startswith("gold_"):
            t = "gold"  # pre-override data still has gold as an item id
        if t in types:
            rid = r.get("id")
            if t == "item":
                alts = r.get("ids") or [rid]
                hit = [a for a in alts if a in ref_items]
                if hit:
                    rid = hit[0]
            out.add((t, rid))
    return out


def hits_target(g, o):
    if set(g["targets"]) & set(o["targets"]):
        return True
    if g.get("space") and g.get("space") == o.get("space"):
        return True
    if not g["targets"] and not o["targets"]:
        return True
    return False


def compare(g, o, stage_text=None, finished=False, ctx=None):
    """g, o: generator / override rank-1 (or None). Returns None on match, else a class name."""
    if g is None and o is None:
        return None
    if o is None:
        return "finished-stage-objective" if finished else "other"
    if g is None:
        return "other"
    ac, bc = CLS[g["action"]], CLS[o["action"]]

    def gold(x):
        return any(r["type"] == "gold" for r in x.get("requires", [])) or re.search(
            r"\bgold\b|septims|золот|септим", x.get("hint", ""), re.IGNORECASE
        )

    if ac == bc and hits_target(g, o):
        extra = req_keys(g, other=o) - req_keys(o)
        if (
            any(k[0] == "gold" for k in req_keys(g, ("gold",)))
            and not req_keys(o, ("gold",))
            and not any(r["type"] == "gold" for r in o["requires"])
        ):
            return "gold"
        # an item/dead require the override lacks blocks the objective at run time
        for t, label in (
            ("dead", "bogus-dead-require"),
            ("journal", "bogus-journal-gate"),
            ("item", "bogus-item-require"),
        ):
            if any(k[0] == t for k in extra):
                return label
        missing = req_keys(o, ("journal",)) - req_keys(g, ("journal",))
        if missing and o.get("next") == g.get("next"):
            return "missing-prev-quest-gate"
        if (
            (g.get("choice") or False) != (o.get("choice") or False)
            and ac == "talk"
            and g["targets"] == o["targets"]
        ):
            return "wrong-choice"
        return None
    # mismatch
    if finished and not o:
        return "finished-stage-objective"
    if "escort" in (ac, bc):
        return "escort"
    if gold(g) != gold(o) and (gold(g) or gold(o)):
        return "gold"
    if {ac, bc} == {"kill", "talk"}:
        return "kill-vs-talk"
    if g.get("next") and g.get("next") != o.get("next") and ctx is not None:
        txt = ctx.get(str(g["next"]), "")
        if FAIL_RE.search(txt) and not FAIL_RE.search(ctx.get(str(o.get("next")), "")):
            return "failure-branch"
    if ac == bc == "talk" and set(g["targets"]) & set(o["targets"]):
        return "wrong-choice"
    return "other"


def compute():
    final = json.load(open(os.path.join(CACHE, "quest_objectives.json")))["quests"]
    pre = json.load(open(os.path.join(CACHE, "quest_objectives_pre.json")))
    ov, votes = load_overrides_raw()
    res = {"replace": [], "partial": []}
    for qid, stages in ov.items():
        if qid not in final:
            continue
        for s, body in stages.items():
            if (qid in votes and "vote" in (body.get("why") or "").lower()) or (
                qid in votes and body.get("why", "").startswith("Council")
            ):
                continue
            fq = final[qid]
            if s == "start":
                fobjs = fq["start"]["objectives"]
                fin = False
            elif s in fq["stages"]:
                fobjs = fq["stages"][s]["objectives"]
                fin = fq["stages"][s]["finished"]
            else:
                continue
            gobjs = pre.get(qid, {}).get(s, [])
            texts = {k: v.get("etext", v["text"]) for k, v in fq["stages"].items()}
            kind = "replace" if "replace" in body else "partial"
            r = compare(gobjs[0] if gobjs else None, fobjs[0] if fobjs else None, finished=fin, ctx=texts)
            res[kind].append(
                {
                    "id": "%s/%s" % (qid, s),
                    "cls": r,
                    "gen": gobjs[0] if gobjs else None,
                    "ovr": fobjs[0] if fobjs else None,
                }
            )
    return res


def summarize(res):
    out = {}
    for kind, rows in res.items():
        c = Counter(r["cls"] or "match" for r in rows)
        out[kind] = {
            "n": len(rows),
            "match": c.get("match", 0),
            "classes": {k: c[k] for k in CLASSES if c.get(k, 0)},
            "examples": {k: [r["id"] for r in rows if r["cls"] == k][:6] for k in CLASSES if c.get(k, 0)},
        }
    return out


def md_table(summ):
    L = [
        "| set | stages | agree | rate | " + " | ".join(CLASSES) + " |",
        "|---|---|---|---|" + "---|" * len(CLASSES),
    ]
    for kind, s in summ.items():
        L.append(
            "| %s | %d | %d | %.1f%% | %s |"
            % (
                kind,
                s["n"],
                s["match"],
                100.0 * s["match"] / max(s["n"], 1),
                " | ".join(str(s["classes"].get(k, 0)) for k in CLASSES),
            )
        )
    for kind, s in summ.items():
        for k, ex in s["examples"].items():
            L.append("- %s / %s: %s" % (kind, k, ", ".join(ex)))
    return L


def r1_sig(o):
    if not o:
        return None
    return [
        o["action"],
        sorted(o["targets"]),
        o.get("next"),
        sorted("%s:%s" % (r["type"], r.get("id", "")) for r in o["requires"]),
        o.get("space") or "",
    ]


def snapshot_data():
    final = json.load(open(os.path.join(CACHE, "quest_objectives.json")))["quests"]
    ov, votes = load_overrides_raw()
    snap = {}
    for qid, q in final.items():
        for s, st in list(q["stages"].items()) + [("start", q["start"])]:
            if s in ov.get(qid, {}) or (qid, s) in votes:
                continue
            snap["%s/%s" % (qid, s)] = {
                "sig": r1_sig(st["objectives"][0] if st["objectives"] else None),
                "hint": st["objectives"][0]["hint"] if st["objectives"] else "",
                "text": (st.get("text") or "")[:100] if s != "start" else "",
                "finished": st.get("finished", False),
            }
    return snap


def main():
    a = sys.argv[1:]
    if a[:1] == ["--snapshot"]:
        json.dump(snapshot_data(), open(os.path.join(CACHE, "snap_%s.json" % a[1]), "w"))
        print("snapshot", a[1])
        return
    if a[:1] == ["--diff"]:
        old = json.load(open(os.path.join(CACHE, "snap_%s.json" % a[1])))
        new = snapshot_data()
        ch = [k for k in new if k in old and old[k]["sig"] != new[k]["sig"]]
        print("non-overridden stages with changed rank-1: %d" % len(ch))

        def fmt(g):
            return (
                "-"
                if not g
                else "%s %s ->%s %s"
                % (g[0], ",".join(g[1][:3]), g[2], ("req " + ",".join(g[3])) if g[3] else "")
            )

        for k in ch:
            print(
                "%s | was %s | now %s | %s" % (k, fmt(old[k]["sig"]), fmt(new[k]["sig"]), new[k]["hint"][:70])
            )
        return
    res = compute()
    summ = summarize(res)
    if a[:1] == ["--list"]:
        for kind in res:
            for r in res[kind]:
                if r["cls"] == a[1]:
                    print(
                        kind,
                        r["id"],
                        "\n   gen:",
                        r["gen"]
                        and (r["gen"]["action"], r["gen"]["targets"], r["gen"]["next"], r["gen"]["requires"]),
                        "\n   ovr:",
                        r["ovr"]
                        and (r["ovr"]["action"], r["ovr"]["targets"], r["ovr"]["next"], r["ovr"]["requires"]),
                    )
        return
    print("\n".join(md_table(summ)))
    json.dump(summ, open(os.path.join(CACHE, "oracle.json"), "w"), indent=1)


if __name__ == "__main__":
    main()
