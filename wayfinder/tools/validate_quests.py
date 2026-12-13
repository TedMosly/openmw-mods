# /// script
# requires-python = ">=3.11"
# dependencies = ["pyyaml", "typing-extensions; python_version < '3.12'"]
# ///
"""Validate generated quest data.  Run:  uv run tools/validate_quests.py [--no-lua].

Reads build/cache/quest_objectives.json (written by build_quests.py), the raw world and the generated Lua.
Writes build/reports/quest_validation.md and quest_validation.json, prints a summary.
"""

from __future__ import annotations

import json
import os
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path
from typing import Any

import oracle
from console import report
from process import run_tool
from qmodel import CACHE, OUT, RAW, RAW_EN, REPORTS, ROOT, SHARED_CACHE, cmp_op, has_ref, lc, load_world

Record = dict[str, Any]

STRONG_CONFIDENCE = 2
MIN_NAME_LENGTH = 5
MAX_TARGETS = 40
MANY_BRANCHES = 5
LEDGER_COLUMNS = 7

WORLD_PLACE, WORLD_HOLD = {}, {}


def _requirements_met(o: Record, r: Record) -> bool:
    ok = True
    for rq in o["requires"]:
        if (
            rq["type"] == "journal"
            and rq["id"] in r
            and not any(cmp_op(v, rq["op"], rq["value"]) for v in r[rq["id"]])
        ):
            ok = False
            break
    return ok


class QuestValidator:
    """Validate one quest build against its world and collect coverage metrics."""

    def __init__(self) -> None:
        """Load generated quests and validation inputs."""
        self.d = json.loads((CACHE / "quest_objectives.json").read_text(encoding="utf-8"))
        world = load_world()
        self.objs, self.place, self.holders, self.interiors, self.ext_named = (
            world["objs"],
            world["place"],
            world["holders"],
            world["interiors"],
            world["ext_named"],
        )
        self.quests, self.groups, _qgroup = self.d["quests"], self.d["groups"], self.d["quest_group"]
        self.item_class = json.loads((CACHE / "quest_item_class.json").read_text(encoding="utf-8"))
        self.spawned = spawned_ids()
        self.out: dict[str, Any] = {"flags": {}, "metrics": {}}

        # ---------------------------------------------------------------- reachability simulation
        # Overrides replace the generated directions, but cannot remove a branch
        # from the game. Keep the original candidates in the all-edges diagnostic
        # only. R_gen and R_hi still measure what Wayfinder actually presents.
        with (CACHE / "quest_objectives_pre.json").open() as src:
            self.before_overrides = json.load(src)

    def simulate(self, min_conf: int, *, with_dropped: bool = False) -> Record:
        """Optimistic closure per group.

        Edge (id, s)->n from generated objectives with confidence >= min_conf.
        """
        reachable = {}
        for g in self.groups.values():
            ids = [i for i in g["ids"] if i in self.quests]
            r = {i: {0} for i in ids}
            changed = True
            while changed:
                changed = False
                for i in ids:
                    q = self.quests[i]
                    srcs = [(0, q["start"]["objectives"])] + [
                        (int(s), st["objectives"]) for s, st in q["stages"].items()
                    ]
                    if with_dropped:
                        srcs = [
                            (
                                s_,
                                ob_
                                + self.before_overrides[i]["start" if s_ == 0 else str(s_)]
                                + [
                                    {"next": e[0], "confidence": 1, "requires": e[2]}
                                    for e in self.d["diag"]
                                    .get("{}|{}".format(i, "start" if s_ == 0 else s_), {})
                                    .get("dropped_edges", [])
                                ],
                            )
                            for s_, ob_ in srcs
                        ]
                    for s, ob in srcs:
                        if s not in r[i]:
                            continue
                        for o in ob:
                            n = o.get("next")
                            if not n or o["confidence"] < min_conf or n in r[i]:
                                continue
                            ok = _requirements_met(o, r)
                            if ok:
                                r[i].add(n)
                                changed = True
            reachable.update(dict(r.items()))
        return reachable

    def _measure_stage(self, qid: str, s: str, st: Record) -> None:
        for o in st["objectives"]:
            self.actions[o["action"]] += 1
            self.conf_hist[o["confidence"]] += 1
        if not st["finished"]:
            self.non_final_reach += 1
            if not st["objectives"]:
                dg = self.d["diag"].get(f"{qid}|{s}", {})
                (self.terminal_ends if dg.get("higher_triggers", 0) == 0 else self.dead_ends).append(
                    f"{qid}[{s}]"
                )
            elif st["objectives"][0]["confidence"] >= STRONG_CONFIDENCE:
                self.rank1_ok += 1

    def _measure_reachability(self) -> None:
        self.R_gen, high_confidence, all_edges = (
            self.simulate(0),
            self.simulate(2),
            self.simulate(0, with_dropped=True),
        )

        self.dead_ends, self.only_low, self.unreach_nonfinal, self.only_dropped = [], [], [], []
        self.terminal_ends = []
        self.non_final_reach = 0
        self.rank1_ok = 0
        self.actions = Counter()
        self.conf_hist = Counter()
        for qid, q in self.quests.items():
            for s, st in q["stages"].items():
                si = int(s)
                if st["unreachable"]:
                    continue
                if si not in all_edges.get(qid, ()):
                    self.unreach_nonfinal.append(f"{qid}[{s}]")
                    continue
                if si not in self.R_gen.get(qid, ()):
                    self.only_dropped.append(f"{qid}[{s}]")
                if si not in high_confidence.get(qid, ()):
                    self.only_low.append(f"{qid}[{s}]")
                self._measure_stage(qid, s, st)
        # groups traversable

    def _measure_groups(self) -> None:
        trav, no_fin, not_trav = 0, 0, []
        for key, g in self.groups.items():
            ids = [i for i in g["ids"] if i in self.quests]
            fin = {i: [int(s) for s, st in self.quests[i]["stages"].items() if st["finished"]] for i in ids}
            if not any(fin.values()):
                no_fin += 1
                continue
            if any(set(fin[i]) & self.R_gen[i] for i in ids):
                trav += 1
            else:
                not_trav.append(key)
        self.out["metrics"] = {
            "quests": len(self.quests),
            "groups": len(self.groups),
            "stages": sum(len(q["stages"]) for q in self.quests.values()),
            "stages_unreachable_no_setter": sum(
                1 for q in self.quests.values() for st in q["stages"].values() if st["unreachable"]
            ),
            "nonfinal_reachable_stages": self.non_final_reach,
            "nonfinal_reachable_rank1_conf_ge2": self.rank1_ok,
            "pct_rank1_conf_ge2": round(100.0 * self.rank1_ok / max(self.non_final_reach, 1), 1),
            "dead_end_stages_with_higher_setter": len(self.dead_ends),
            "terminal_stages_no_finished_flag_no_higher_setter": len(self.terminal_ends),
            "stages_reachable_only_via_edges_beyond_cap_or_dup": len(self.only_dropped),
            "stages_reachable_only_via_conf1_or0": len(self.only_low),
            "stages_with_setter_unreachable_even_with_all_edges": len(self.unreach_nonfinal),
            "groups_with_finished_stage": len(self.groups) - no_fin,
            "groups_without_finished_stage": no_fin,
            "groups_traversable_to_finished": trav,
            "groups_not_traversable": len(not_trav),
            "objective_actions": dict(self.actions),
            "objective_confidence": dict(sorted(self.conf_hist.items())),
            "starts_with_objective": sum(1 for q in self.quests.values() if q["start"]["objectives"]),
            "start_rank1_conf_ge2": sum(
                1
                for q in self.quests.values()
                if q["start"]["objectives"] and q["start"]["objectives"][0]["confidence"] >= STRONG_CONFIDENCE
            ),
        }
        self.out["dead_ends"] = self.dead_ends
        self.out["terminal_ends"] = self.terminal_ends
        self.out["only_conf1"] = self.only_low
        self.out["sim_unreachable"] = self.unreach_nonfinal
        self.out["groups_not_traversable"] = not_trav

    def _check_targets(self) -> None:

        # ---------------------------------------------------------------- target flags
        self.zero, self.multi, self.moved_ct = [], [], 0
        for qid, q in self.quests.items():
            for s, st in [*list(q["stages"].items()), ("start", q["start"])]:
                for o in st["objectives"]:
                    if o.get("_moved"):
                        self.moved_ct += 1
                    if o["action"] in ("goto", "wait", "note") and not o["targets"]:
                        continue
                    for t in o["targets"]:
                        n = len(self.place.get(t, []))
                        isinv = t in self.holders
                        if n == 0 and not o["space"] and not isinv and t not in self.spawned:
                            self.zero.append("{}[{}] {} {}".format(qid, s, o["action"], t))
                        if (
                            n > 1
                            and not o["any"]
                            and o["action"] in ("talk", "kill", "escort", "bring")
                            and (self.objs.get(t) or {}).get("type") in ("NPC_", "CREA")
                            and not o["space"]
                        ):
                            self.multi.append(
                                "{!s}[{!s}] {!s} {!s} ({} placements)".format(qid, s, o["action"], t, int(n))
                            )
        self.out["flags"]["target_zero_placements"] = self.zero
        # objectives (any rank) that give the player nothing to walk to: not wait/note, no space/pos, and
        # no target with a

    def _check_placements(self) -> None:
        # placement or a holder.  Grouped by the expansion that introduced the quest (earliest plugin
        # among its journal infos).
        order = {"morrowind.esm": 0, "tribunal.esm": 1, "bloodmoon.esm": 2}
        names = {0: "Morrowind", 1: "Tribunal", 2: "Bloodmoon"}
        qsrc = {}
        for jq in json.loads((RAW / "journal.json").read_text(encoding="utf-8")):
            srcs = [order.get((x.get("source") or "").lower(), 3) for x in jq["stages"] if x.get("source")]
            qsrc[jq["quest_id"].lower()] = names.get(min(srcs), "other") if srcs else "other"
        unloc, ovr_unplaced = defaultdict(list), []
        for qid, q in self.quests.items():
            for s, st in [*list(q["stages"].items()), ("start", q["start"])]:
                for r, o in enumerate(st["objectives"], 1):
                    if o["action"] in ("wait", "note") or o.get("space"):
                        continue
                    located = [t for t in o["targets"] if self.place.get(t) or t in self.holders]
                    if not located:
                        unloc[qsrc.get(qid, "other")].append(
                            "{!s}[{!s}] r{} {!s} {!s}".format(
                                qid, s, int(r), o["action"], ",".join(o["targets"][:3]) or "<no target>"
                            )
                        )
                        if o.get("src") == "override":
                            ovr_unplaced.append(
                                "{!s}[{!s}] r{} {!s} {!s}".format(
                                    qid, s, int(r), o["action"], ",".join(o["targets"][:3]) or "<no target>"
                                )
                            )
        global WORLD_PLACE, WORLD_HOLD
        WORLD_PLACE, WORLD_HOLD = self.place, self.holders
        self.out["unlocated_by_expansion"] = dict(sorted(unloc.items()))
        self.out["metrics"]["objectives_unlocated"] = {k: len(v) for k, v in sorted(unloc.items())}
        self.out["flags"]["override_objective_without_placement_or_space"] = ovr_unplaced
        self.out["flags"]["target_multi_placements_any_false"] = self.multi
        self.out["metrics"]["objectives_with_moved_target"] = self.moved_ct

    def _classify_items(self) -> None:
        cls = Counter(self.item_class.values())
        self.out["flags"]["required_item_classes"] = dict(cls)
        self.out["flags"]["required_item_not_locatable"] = sorted(
            i for i, c in self.item_class.items() if c == "not-locatable"
        )
        self.out["flags"]["required_item_script_added"] = sorted(
            i for i, c in self.item_class.items() if c == "script-added"
        )
        self.out["flags"]["required_item_held_by_npc_or_container"] = sorted(
            i for i, c in self.item_class.items() if c.startswith("held")
        )

    def _index_names(self) -> None:
        # ---------------------------------------------------------------- stage text names an NPC / cell
        # absent from targets
        self.name_to_ids = defaultdict(set)
        names_en = (
            {
                lc(o["id"]): o.get("name")
                for o in json.loads((RAW_EN / "objects.json").read_text(encoding="utf-8"))
            }
            if has_ref()
            else {}
        )
        for k, o in self.objs.items():
            nme = names_en.get(k) or o.get("name")
            if o["type"] == "NPC_" and nme and len(nme) >= MIN_NAME_LENGTH and k in self.place:
                self.name_to_ids[nme.lower()].add(k)
        self.cell_names = {c: c for c in self.interiors}
        self.cell_names.update({c: c for c in self.ext_named})
        self.cell_names = {c for c in self.cell_names if len(c) >= MIN_NAME_LENGTH}
        self.miss_npc, self.miss_cell = [], []
        self.tokre = re.compile(r"[a-z0-9'\-]+")

    def _targets(self, st: Record) -> tuple[set[str], set[str]]:
        tg: set[str] = set()
        tcells: set[str] = set()
        for o in st["objectives"]:
            tg.update(o["targets"])
            if o["space"]:
                tcells.add(o["space"])
            for t in o["targets"]:
                for p in self.place.get(t, []):
                    tcells.add(p[4])
                    tcells.add(p[0])
            for r in o["requires"]:
                if r["type"] in ("item", "dead"):
                    tg.add(r["id"])
        return tg, tcells

    def _check_text(self) -> None:
        for qid, q in self.quests.items():
            for s, st in q["stages"].items():
                if st["finished"] or st["unreachable"] or not st["objectives"]:
                    continue
                words = self.tokre.findall(
                    st.get("etext", st["text"]).lower()
                )  # English reference text (names/cells are matched in English)
                grams = set()
                for n in range(1, 6):
                    for i in range(len(words) - n + 1):
                        grams.add(" ".join(words[i : i + n]))
                tg, tcells = self._targets(st)
                for g in grams:
                    if g in self.name_to_ids and not (self.name_to_ids[g] & tg):
                        self.miss_npc.append(f"{qid}[{s}] {g}")
                    if (
                        g in self.cell_names
                        and g not in tcells
                        and not any(g in c for c in tcells if len(c) > len(g))
                    ):
                        self.miss_cell.append(f"{qid}[{s}] {g}")
        self.out["flags"]["text_names_npc_not_in_targets"] = self.miss_npc
        self.out["flags"]["text_names_cell_not_in_targets"] = self.miss_cell

    def _check_rank(self, qid: str, s: str, ob: list[Record]) -> None:
        if ob and ob[0].get("any") and len(ob[0]["targets"]) >= MAX_TARGETS:
            self.classes["rank-1 any-target list truncated"].append(f"{qid}[{s}]")
        if ob and sum(1 for o in ob if o["confidence"] >= STRONG_CONFIDENCE) >= MANY_BRANCHES:
            self.classes["many (>=5) equal-ish branches: ambiguous rank-1"].append(f"{qid}[{s}]")
        if ob and ob[0]["action"] in ("talk", "bring") and not ob[0]["targets"]:
            self.classes["talk without resolvable NPC"].append(f"{qid}[{s}]")
        if (
            ob
            and ob[0]["action"] in ("talk", "bring")
            and any(
                r["type"] == "item" and r["id"] in self.out["flags"]["required_item_not_locatable"]
                for r in ob[0]["requires"]
            )
        ):
            self.classes["rank-1 needs non-locatable item"].append(f"{qid}[{s}]")

    def _classify_failures(self) -> None:
        # ---------------------------------------------------------------- failure classes (override backlog)
        self.classes = defaultdict(list)
        for qid, q in self.quests.items():
            for s, st in q["stages"].items():
                if st["unreachable"]:
                    self.classes["cut content: stage has no setter"].append(f"{qid}[{s}]")
                    continue
                if st["finished"]:
                    continue
                ob = st["objectives"]
                if not ob:
                    dg = self.d["diag"].get(f"{qid}|{s}", {})
                    self.classes[
                        "no objective: higher setters exist but none applicable (dead end)"
                        if dg.get("higher_triggers", 0)
                        else "no objective: terminal (no higher setter, no finished flag)"
                    ].append(f"{qid}[{s}]")
                elif ob[0]["confidence"] == 0:
                    self.classes["rank-1 is fallback (conf 0)"].append(f"{qid}[{s}]")
                elif ob[0]["confidence"] == 1:
                    self.classes["rank-1 ungated guess (conf 1)"].append(f"{qid}[{s}]")
                elif ob[0]["action"] in ("wait", "note"):
                    self.classes["rank-1 has no target (wait/note)"].append(f"{qid}[{s}]")
                elif (
                    ob[0].get("_gate") in ("ge_loose", "upper", "none")
                    and ob[0]["confidence"] == STRONG_CONFIDENCE
                ):
                    self.classes["rank-1 inferred only (conf 2, no tight gate)"].append(f"{qid}[{s}]")
                self._check_rank(qid, s, ob)

    def _check_starts(self) -> None:
        for qid, q in self.quests.items():
            so = q["start"]["objectives"]
            if not so:
                self.classes["start: no objective"].append(qid)
            elif so[0]["confidence"] < STRONG_CONFIDENCE:
                self.classes["start: rank-1 conf<2"].append(qid)
        self.out["generator_checks"] = generator_checks(self.quests, self.objs, self.place, self.holders)
        self.out["failure_classes"] = {
            k: {"count": len(v), "examples": v[:8]}
            for k, v in sorted(self.classes.items(), key=lambda x: -len(x[1]))
        }
        self.out["reasons"] = self.d.get("reasons", {})
        self.out["trigger_stats"] = self.d.get("trigger_stats", {})
        self.out["nonexistent_stage_setters"] = self.d.get("nonexistent_stage_setters", [])

    def _check_lua(self) -> None:
        # ---------------------------------------------------------------- lua load test
        self.lua_msg = "skipped"
        if "--no-lua" not in sys.argv:
            r = run_tool(
                ["luajit", ROOT / "tools" / "check_quests.lua", OUT],
                cwd=ROOT,
                check=False,
                env=dict(os.environ, WF_SKIP_PLACES="1"),
            )  # places/starts are built later (build_places.py)
            self.lua_msg = (r.stdout + r.stderr).strip()
            self.out["lua_load_test"] = self.lua_msg
            self.out["lua_load_ok"] = r.returncode == 0

    def _write_reports(self) -> None:
        REPORTS.mkdir(parents=True, exist_ok=True)
        self.out["coverage"] = coverage_table(self.quests, self.out)
        (REPORTS / "quest_validation.json").write_text(json.dumps(self.out, indent=1), encoding="utf-8")
        write_md(self.out)
        # summary

    def _report(self) -> None:
        m = self.out["metrics"]
        report("== quest validation summary ==")
        for k, v in m.items():
            report(f"  {k!s:<45} {v!s}")
        report(
            (
                "  flags: zero-placement targets={}, multi-placement(any=false)={}, "
                "item not locatable={}, text-names-NPC-not-in-targets={}, "
                "text-names-cell-not-in-targets={}"
            ).format(
                len(self.zero),
                len(self.multi),
                len(self.out["flags"]["required_item_not_locatable"]),
                len(self.miss_npc),
                len(self.miss_cell),
            )
        )
        gc = self.out["generator_checks"]
        if "error" not in gc.get("oracle", {}):
            r_ = gc["oracle"]["replace"]
            report(
                "  oracle agreement (replace overrides): {}/{} = {:.1f}%  classes {!s}".format(
                    int(r_["match"]), int(r_["n"]), 100.0 * r_["match"] / max(r_["n"], 1), r_["classes"]
                )
            )
        report(
            "  talk-with-dead-require rank-1 without kill first: generated {}, final {}".format(
                int(gc["talk_dead_require_without_kill_first"]["generated"]["count"]),
                int(gc["talk_dead_require_without_kill_first"]["final"]["count"]),
            )
        )
        report(
            "  rank-1 leading to failure stage: generated {}, final {}".format(
                int(gc["rank1_leads_to_failure_stage"]["generated"]["count"]),
                int(gc["rank1_leads_to_failure_stage"]["final"]["count"]),
            )
        )
        report("  start objectives lacking chain gate: {}".format(gc["start_without_chain_gate"]["total"]))
        report("  required item classes:", self.out["flags"]["required_item_classes"])
        report("  failure classes:")
        for k, v in self.out["failure_classes"].items():
            report("    {:6d}  {!s}".format(int(v["count"]), k))
        report("  " + self.lua_msg.replace("\n", "\n  "))

    def run(self) -> None:
        """Check reachability, objectives and Lua loading, then write reports."""
        self._measure_reachability()
        self._measure_groups()
        self._check_targets()
        self._check_placements()
        self._classify_items()
        self._index_names()
        self._check_text()
        self._classify_failures()
        self._check_starts()
        self._check_lua()
        self._write_reports()
        self._report()


def main() -> None:
    """Validate generated quests for the active language."""
    QuestValidator().run()


def _check_chains(quests: dict[str, Record], objs: dict[str, Record], m: Record) -> None:
    chains = {}
    p = CACHE / "giver_chains.json"
    if Path(p).exists():
        chains = json.loads(Path(p).read_text(encoding="utf-8"))
    per = Counter()
    tot = Counter()
    ex = []
    for qid, ent in chains.items():
        so = quests[qid]["start"]["objectives"] if qid in quests else []
        rel = [
            (w, reqs)
            for w, reqs, _ in ent
            if reqs
            and any(
                o["action"] in ("talk", "bring")
                and (
                    w in o["targets"]
                    or any(lc((objs.get(t) or {}).get("faction")) == w for t in o["targets"])
                )
                for o in so[:1]
            )
        ]
        if not rel:
            continue
        g = prefix_group(qid)
        tot[g] += 1
        need = {r["id"] for _, reqs in rel for r in reqs}
        if not any(r["type"] == "journal" and r["id"] in need for r in so[0]["requires"]):
            per[g] += 1
            ex.append(qid + ("" if so[0].get("src") == "override" else " (generated)"))
    m["start_without_chain_gate"] = {
        "by_prefix": dict(per),
        "chain_quests_by_prefix": dict(tot),
        "total": sum(per.values()),
        "examples": ex[:15],
    }


def generator_checks(
    quests: dict[str, Record], objs: dict[str, Record], place: Record, holders: Record
) -> Record:
    """Measure ranking changes before and after overrides.

    Metrics for the generator fixes (see build/reports/generator_changes.md).  `generated` = rank-1
    produced by the generator
    itself (src != override); `final` = rank-1 after overrides.
    """
    m = {}
    # 1. oracle agreement
    try:
        summ = oracle.summarize(oracle.compute())
        m["oracle"] = summ
    except FileNotFoundError as e:  # no pre-override cache yet
        m["oracle"] = {"error": str(e)}
    # 2. rank-1 = talk/bring needing `dead X` (X placed) with no preceding kill objective for X
    lack = {"generated": [], "final": []}
    fail_r1 = {"generated": [], "final": []}
    for qid, q in quests.items():
        for s, st in [*list(q["stages"].items()), ("start", q["start"])]:
            ob = st["objectives"]
            if not ob:
                continue
            o = ob[0]
            kind = "final" if o.get("src") == "override" else "generated"
            for kk in ("final",) + ((kind,) if kind == "generated" else ()):
                deads = [
                    r["id"]
                    for r in o["requires"]
                    if r["type"] == "dead" and (place.get(r["id"]) or r["id"] in holders)
                ]
                if o["action"] in ("talk", "bring") and deads and not o.get("failure"):
                    prior = [x for x in ob[:1] if x["action"] == "kill"]
                    if not prior:
                        lack[kk].append(f"{qid}[{s}]")
                text = (
                    q["stages"][str(o["next"])].get("etext", q["stages"][str(o["next"])]["text"])
                    if o.get("next") and str(o["next"]) in q["stages"]
                    else ""
                )
                if o.get("failure") or (
                    text and FAIL_TXT.search(text) and q["stages"][str(o["next"])]["finished"]
                ):
                    fail_r1[kk].append(f"{qid}[{s}]")
    m["talk_dead_require_without_kill_first"] = {
        k: {"count": len(v), "examples": v[:10]} for k, v in lack.items()
    }
    m["rank1_leads_to_failure_stage"] = {k: {"count": len(v), "examples": v[:10]} for k, v in fail_r1.items()}
    # 3. start objectives lacking the giver-chain gate, per faction prefix
    _check_chains(quests, objs, m)
    return m


FAIL_TXT = re.compile(
    (
        r"\b(died|failed to|have failed|expelled|too late|untimely end|was dead|is dead|"
        r"were killed|was killed)\b"
    ),
    re.IGNORECASE,
)


def spawned_ids() -> set[str]:
    """Collect object IDs created at runtime by placement or inventory commands."""
    out: set[str] = set()
    pat = re.compile(
        r'(?:placeatpc|placeatme|placeitem|placeitemcell|additem|addsoulgem)[\s,]+"?([^"\s,]+)"?',
        re.IGNORECASE,
    )
    for f in ("dialogue.json", "scripts.json"):
        data = json.loads((RAW / f).read_text(encoding="utf-8"))
        for x in data:
            t = x.get("result_script") or x.get("text") or ""
            for m in pat.finditer(t):
                out.add(m.group(1).lower())
    return out


PREFIX_GROUPS = [
    "main (a/b/c/cx)",
    "tr",
    "bm",
    "co",
    "fg",
    "mg",
    "tg",
    "il",
    "ic",
    "tt",
    "mt",
    "hh",
    "hr",
    "ht",
    "da",
    "va",
    "ms",
    "mv",
    "town",
    "eb",
    "blades",
    "other",
]


def prefix_group(qid: str) -> str:
    """Classify a quest ID for coverage reporting."""
    if re.match(r"^(a\d|b\d|c\d|cx)", qid):
        return "main (a/b/c/cx)"
    for g in PREFIX_GROUPS[1:-1]:
        if qid.startswith(g + "_") or (g in ("ic", "tr") and re.match(rf"^{g}\d", qid)):
            return g
    return "other"


def _review_ledger() -> dict[Any, Any]:
    baseline = (SHARED_CACHE / "baseline_pass1.json").is_file()
    if baseline:
        run_tool(
            [sys.executable, Path(__file__).resolve().with_name("make_review.py")],
            check=True,
        )
    else:
        report("== historical review skipped (no baseline_pass1.json)")
    led = {}
    path = REPORTS / "quest_review.md"
    if baseline and Path(path).exists():
        for line in Path(path).read_text(encoding="utf-8").splitlines():
            c = [x.strip() for x in line.split("|")]
            if len(c) > LEDGER_COLUMNS and c[1] and c[2] and c[1] != "quest" and not c[1].startswith("---"):
                led[(c[1], c[2])] = (c[5], c[6])
    return led


def _stage_coverage(qid: str, q: Record, g: Counter[str], led: dict[Any, Any]) -> None:
    for s_, st in q["stages"].items():
        g["stages"] += 1
        e = led.get((qid, s_))
        if e:
            if e[0].startswith("unresolved"):
                g["ledger_unresolved"] += 1
            elif e[1].startswith("UESP"):
                g["ledger_uesp"] += 1
            else:
                g["ledger_data_only"] += 1
        if st["objectives"]:
            g["with_objective"] += 1
            if st["objectives"][0]["confidence"] >= STRONG_CONFIDENCE:
                g["r1_conf_ge2"] += 1


def coverage_table(quests: dict[str, Record], out: Record) -> Record:
    """Summarize review coverage by quest prefix.

    Per prefix group: stages (without 'start'), ledger coverage (build/reports/quest_review.md, refreshed
    here by running
    make_review.py first), rank-1 confidence >= 2 among stages that have an objective, unlocated
    objectives, dead ends.
    """
    led = _review_ledger()
    rows = {g: Counter() for g in PREFIX_GROUPS}
    for qid, q in quests.items():
        g = rows[prefix_group(qid)]
        _stage_coverage(qid, q, g, led)
        for st in [*q["stages"].values(), q["start"]]:
            for o in st["objectives"]:
                if not (o["action"] in ("wait", "note") or o.get("space")) and not any(
                    t in WORLD_PLACE or t in WORLD_HOLD for t in o["targets"]
                ):
                    g["zero_location_objectives"] += 1
    for x in out["dead_ends"]:
        rows[prefix_group(x.split("[")[0])]["dead_ends"] += 1
    return {k: dict(v) for k, v in rows.items()}


def oracle_md(summ: Record) -> list[str]:
    """Format agreement metrics for the validation report."""
    cl = [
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
    lines = [
        "| set | stages | agree | rate | " + " | ".join(cl) + " |",
        "|---|---|---|---|" + "---|" * len(cl),
    ]
    for kind, s_ in summ.items():
        lines.append(
            "| {!s} | {} | {} | {:.1f}% | {!s} |".format(
                kind,
                int(s_["n"]),
                int(s_["match"]),
                100.0 * s_["match"] / max(s_["n"], 1),
                " | ".join(str(s_["classes"].get(k, 0)) for k in cl),
            )
        )
    return lines


def _generator_summary(out: Record) -> list[str]:
    lines: list[str] = []
    gc = out.get("generator_checks") or {}
    lines += ["", "## Generator checks", ""]
    orc = gc.get("oracle") or {}
    if "error" not in orc and orc:
        lines += [
            "### Oracle agreement (generator without overrides vs reviewers' override rank-1)",
            "",
            *oracle_md(orc),
            "",
        ]
    for k in ("talk_dead_require_without_kill_first", "rank1_leads_to_failure_stage"):
        if k in gc:
            lines.append(
                "- **{!s}**: generated {}, final (after overrides) {}  e.g. {!s}".format(
                    k,
                    int(gc[k]["generated"]["count"]),
                    int(gc[k]["final"]["count"]),
                    ", ".join(gc[k]["final"]["examples"][:5]),
                )
            )
    if "start_without_chain_gate" in gc:
        g_ = gc["start_without_chain_gate"]
        lines.append(
            "- **start_without_chain_gate**: {} of {} chain quests; by prefix {!s}  e.g. {!s}".format(
                int(g_["total"]),
                int(sum(g_["chain_quests_by_prefix"].values())),
                g_["by_prefix"],
                ", ".join(g_["examples"][:8]),
            )
        )
    return lines


def write_md(out: Record) -> None:
    """Write the Markdown validation summary."""
    lines = ["# Quest validation", "", "## Metrics", ""]
    for k, v in out["metrics"].items():
        lines.append(f"- **{k}**: {v}")
    lines += [
        "",
        "## Lua load test",
        "",
        "```",
        out.get("lua_load_test", "skipped"),
        "```",
        "",
        "## Failure classes (override backlog)",
        "",
    ]
    for k, v in out["failure_classes"].items():
        lines.append("- **{!s}**: {}  e.g. {!s}".format(k, int(v["count"]), ", ".join(v["examples"][:5])))
    lines.extend(_generator_summary(out))
    lines += ["", "## Flags", ""]
    for k, v in out["flags"].items():
        if isinstance(v, dict):
            lines.append(f"- **{k}**: {v}")
        else:
            lines.append(f"- **{k!s}**: {len(v)}")
            for x in v[:40]:
                lines.append(f"    - {x}")
    lines += [
        "",
        "## Objectives with nothing to walk to (no placement, no space/pos, not wait/note), per expansion",
        "",
    ]
    for k, v in out.get("unlocated_by_expansion", {}).items():
        lines.append(f"### {k!s} ({len(v)})")
        lines += ["- " + x for x in v]
        lines.append("")
    cov = out.get("coverage") or {}
    lines += [
        "",
        "## Coverage per prefix group",
        "",
        (
            "| group | stages | ledger UESP | ledger data-only | ledger unresolved | "
            "unchecked | with objective | rank-1 conf>=2 | zero-location objectives | "
            "dead ends |"
        ),
        "|---|---|---|---|---|---|---|---|---|---|",
    ]
    tot = Counter()
    for g, v in cov.items():
        tot.update(v)
        unchecked = (
            v.get("stages", 0)
            - v.get("ledger_uesp", 0)
            - v.get("ledger_data_only", 0)
            - v.get("ledger_unresolved", 0)
        )
        lines.append(
            "| {!s} | {} | {} | {} | {} | {} | {} | {} | {} | {} |".format(
                g,
                int(v.get("stages", 0)),
                int(v.get("ledger_uesp", 0)),
                int(v.get("ledger_data_only", 0)),
                int(v.get("ledger_unresolved", 0)),
                int(unchecked),
                int(v.get("with_objective", 0)),
                int(v.get("r1_conf_ge2", 0)),
                int(v.get("zero_location_objectives", 0)),
                int(v.get("dead_ends", 0)),
            )
        )
    unchecked = tot["stages"] - tot["ledger_uesp"] - tot["ledger_data_only"] - tot["ledger_unresolved"]
    lines.append(
        "| **total** | {} | {} | {} | {} | {} | {} | {} | {} | {} |".format(
            int(tot["stages"]),
            int(tot["ledger_uesp"]),
            int(tot["ledger_data_only"]),
            int(tot["ledger_unresolved"]),
            int(unchecked),
            int(tot["with_objective"]),
            int(tot["r1_conf_ge2"]),
            int(tot["zero_location_objectives"]),
            int(tot["dead_ends"]),
        )
    )
    lines += ["", "## Dead-end stages (first 80)", ""] + ["- " + x for x in out["dead_ends"][:80]]
    lines += ["", "## Reachable only via confidence 0/1 edges (first 80)", ""] + [
        "- " + x for x in out["only_conf1"][:80]
    ]
    lines += ["", "## Groups not traversable to a finished stage", ""] + [
        "- " + x for x in out["groups_not_traversable"][:120]
    ]
    lines += ["", "## Stages with a setter but unreachable in the simulation (first 80)", ""] + [
        "- " + x for x in out["sim_unreachable"][:80]
    ]
    lines += [
        "",
        "## Build notes",
        "",
        "- shadowed triggers dropped: {}".format(out.get("reasons")),
        "- trigger stats: {}".format(out.get("trigger_stats")),
        "- Journal calls to non-existent stages (engine no-ops, dropped): {}".format(
            len(out.get("nonexistent_stage_setters", []))
        ),
    ]
    (REPORTS / "quest_validation.md").write_text("\n".join(lines) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
