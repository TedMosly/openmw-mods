# /// script
# requires-python = ">=3.11"
# dependencies = ["pyyaml", "typing-extensions; python_version < '3.12'"]
# ///
"""Measure agreement between unmodified generator output and reviewer overrides.

  uv run tools/oracle.py                  agreement table (reads build/cache/quest_objectives{,_pre}.json)
  uv run tools/oracle.py --list CLASS     list the stages of one mismatch class
  uv run tools/oracle.py --snapshot NAME  save rank-1 signatures of all stages (build/cache/snap_NAME.json)
  uv run tools/oracle.py --diff NAME      list NON-overridden stages whose rank-1 changed since the snapshot

Oracle set = every stage with a `replace` override (vote-group expansions excluded).  Stages with only
suppress/append are
reported separately with the final rank-1 as reference.
match = same action class (talk/bring, kill, activate/get/equip, goto, escort, wait/note) and overlapping
targets (or the same
space, or both without targets), and the generator's rank-1 has no blocking `requires` (dead/item/journal)
that the override lacks.
"""

from __future__ import annotations

import json
import re
import sys
from collections import Counter
from pathlib import Path
from typing import TYPE_CHECKING, Any

import yaml
from console import report
from qmodel import CACHE, ROOT

if TYPE_CHECKING:
    from collections.abc import Sequence

Record = dict[str, Any]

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


def load_overrides_raw() -> tuple[Record, set[str]]:
    """Read reviewer overrides and identify voting stages."""
    paths = [ROOT / "overrides" / "quests.yaml", *sorted((ROOT / "overrides" / "quests.d").glob("*.yaml"))]
    ov, votes = {}, set()
    for p in paths:
        d = yaml.safe_load(Path(p).read_text(encoding="utf-8")) or {}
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


def req_keys(
    o: Record, types: Sequence[str] = ("dead", "item", "journal"), other: Record | None = None
) -> set[tuple[Any, ...]]:
    """Collect comparable requirement keys.

    Set of (type, id) of the objective's requirements.  With `other` (the reference objective): an item
    requirement
    counts as matched, and is represented by the reference's id, when any of its alternative ids (`ids`)
    is required there.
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


def hits_target(g: Record, o: Record) -> bool:
    """Check whether the candidate and reference targets overlap."""
    if set(g["targets"]) & set(o["targets"]):
        return True
    if g.get("space") and g.get("space") == o.get("space"):
        return True
    return bool(not g["targets"] and not o["targets"])


def _compare_actions(g: Record, o: Record, ctx: dict[str, str] | None) -> str:
    ac, bc = CLS[g["action"]], CLS[o["action"]]
    if "escort" in (ac, bc):
        return "escort"
    if _gold(g) != _gold(o) and (_gold(g) or _gold(o)):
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


def _compare_requirements(g: Record, o: Record, ac: str) -> str | None:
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


def _gold(x: Record) -> bool:
    return (
        any(r["type"] == "gold" for r in x.get("requires", []))
        or re.search(r"\bgold\b|septims|золот|септим", x.get("hint", ""), re.IGNORECASE) is not None
    )


def compare(
    g: Record | None, o: Record | None, *, finished: bool = False, ctx: dict[str, str] | None = None
) -> str | None:
    """g, o: generator / override rank-1 (or None). Returns None on match, else a class name."""
    if g is None and o is None:
        return None
    if o is None:
        return "finished-stage-objective" if finished else "other"
    if g is None:
        return "other"
    ac, bc = CLS[g["action"]], CLS[o["action"]]

    if ac == bc and hits_target(g, o):
        return _compare_requirements(g, o, ac)
    # mismatch
    return _compare_actions(g, o, ctx)


def compute() -> dict[str, list[Record]]:
    """Compare generated stages with the reviewed objectives."""
    final = json.loads((CACHE / "quest_objectives.json").read_text(encoding="utf-8"))["quests"]
    pre = json.loads((CACHE / "quest_objectives_pre.json").read_text(encoding="utf-8"))
    ov, votes = load_overrides_raw()
    res: dict[str, list[Record]] = {"replace": [], "partial": []}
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
                    "id": f"{qid}/{s}",
                    "cls": r,
                    "gen": gobjs[0] if gobjs else None,
                    "ovr": fobjs[0] if fobjs else None,
                }
            )
    return res


def summarize(res: dict[str, list[Record]]) -> Record:
    """Count matches and mismatch classes by override type."""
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


def md_table(summ: Record) -> list[str]:
    """Format agreement counts as a Markdown table."""
    lines = [
        "| set | stages | agree | rate | " + " | ".join(CLASSES) + " |",
        "|---|---|---|---|" + "---|" * len(CLASSES),
    ]
    for kind, s in summ.items():
        lines.append(
            "| {!s} | {} | {} | {:.1f}% | {!s} |".format(
                kind,
                int(s["n"]),
                int(s["match"]),
                100.0 * s["match"] / max(s["n"], 1),
                " | ".join(str(s["classes"].get(k, 0)) for k in CLASSES),
            )
        )
    for kind, s in summ.items():
        for k, ex in s["examples"].items():
            lines.append("- {} / {}: {}".format(kind, k, ", ".join(ex)))
    return lines


def r1_sig(o: Record | None) -> list[Any] | None:
    """Describe the leading candidate for a snapshot."""
    if o is None:
        return None
    return [
        o["action"],
        sorted(o["targets"]),
        o.get("next"),
        sorted("{}:{}".format(r["type"], r.get("id", "")) for r in o["requires"]),
        o.get("space") or "",
    ]


def snapshot_data() -> Record:
    """Collect leading candidates for all journal states."""
    final = json.loads((CACHE / "quest_objectives.json").read_text(encoding="utf-8"))["quests"]
    ov, votes = load_overrides_raw()
    snap = {}
    for qid, q in final.items():
        for s, st in [*list(q["stages"].items()), ("start", q["start"])]:
            if s in ov.get(qid, {}) or (qid, s) in votes:
                continue
            snap[f"{qid}/{s}"] = {
                "sig": r1_sig(st["objectives"][0] if st["objectives"] else None),
                "hint": st["objectives"][0]["hint"] if st["objectives"] else "",
                "text": (st.get("text") or "")[:100] if s != "start" else "",
                "finished": st.get("finished", False),
            }
    return snap


def main() -> None:
    """Report agreement or compare saved snapshots."""
    a = sys.argv[1:]
    if a[:1] == ["--snapshot"]:
        (CACHE / (f"snap_{a[1]}.json")).write_text(json.dumps(snapshot_data()), encoding="utf-8")
        report("snapshot", a[1])
        return
    if a[:1] == ["--diff"]:
        old = json.loads((CACHE / (f"snap_{a[1]}.json")).read_text(encoding="utf-8"))
        new = snapshot_data()
        ch = [k for k in new if k in old and old[k]["sig"] != new[k]["sig"]]
        report(f"non-overridden stages with changed rank-1: {len(ch)}")

        def fmt(g: Sequence[Any] | None) -> str:
            return (
                "-"
                if g is None or not g
                else "{} {} ->{} {}".format(
                    str(g[0]), ",".join(g[1][:3]), str(g[2]), ("req " + ",".join(g[3])) if g[3] else ""
                )
            )

        for k in ch:
            report(
                "{} | was {} | now {} | {}".format(
                    k, fmt(old[k]["sig"]), fmt(new[k]["sig"]), new[k]["hint"][:70]
                )
            )
        return
    res = compute()
    summ = summarize(res)
    if a[:1] == ["--list"]:
        for kind in res:
            for r in res[kind]:
                if r["cls"] == a[1]:
                    report(
                        kind,
                        r["id"],
                        "\n   gen:",
                        r["gen"]
                        and (
                            r["gen"]["action"],
                            r["gen"]["targets"],
                            r["gen"]["next"],
                            r["gen"]["requires"],
                        ),
                        "\n   ovr:",
                        r["ovr"]
                        and (
                            r["ovr"]["action"],
                            r["ovr"]["targets"],
                            r["ovr"]["next"],
                            r["ovr"]["requires"],
                        ),
                    )
        return
    report("\n".join(md_table(summ)))
    (CACHE / "oracle.json").write_text(json.dumps(summ, indent=1), encoding="utf-8")


if __name__ == "__main__":
    main()
