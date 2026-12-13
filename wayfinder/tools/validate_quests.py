# /// script
# requires-python = ">=3.10"
# dependencies = ["pyyaml", "typing-extensions; python_version < '3.12'"]
# ///
"""Validate generated quest data.  Run:  uv run tools/validate_quests.py [--no-lua]

Reads build/cache/quest_objectives.json (written by build_quests.py), the raw world and the generated Lua.
Writes build/reports/quest_validation.md and quest_validation.json, prints a summary.
"""

import json
import os
import re
import subprocess
import sys
from collections import Counter, defaultdict
from typing import Any

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from qmodel import CACHE, OUT, RAW, RAW_EN, REPORTS, ROOT, SHARED_CACHE, cmp_op, has_ref, lc, load_world

WORLD_PLACE, WORLD_HOLD = {}, {}


def main():
    d = json.load(open(os.path.join(CACHE, "quest_objectives.json")))
    W = load_world()
    objs, place, holders, interiors, ext_named = (
        W["objs"],
        W["place"],
        W["holders"],
        W["interiors"],
        W["ext_named"],
    )
    quests, groups, _qgroup = d["quests"], d["groups"], d["quest_group"]
    item_class = json.load(open(os.path.join(CACHE, "quest_item_class.json")))
    spawned = spawned_ids()
    out: dict[str, Any] = {"flags": {}, "metrics": {}}

    # ---------------------------------------------------------------- reachability simulation
    # Overrides replace the generated directions, but cannot remove a branch
    # from the game. Keep the original candidates in the all-edges diagnostic
    # only. R_gen and R_hi still measure what Wayfinder actually presents.
    with open(os.path.join(CACHE, "quest_objectives_pre.json")) as src:
        before_overrides = json.load(src)

    def simulate(min_conf, with_dropped=False):
        """Optimistic closure per group. Edge (id, s)->n from generated objectives with confidence >= min_conf."""
        R = {}
        for _key, g in groups.items():
            ids = [i for i in g["ids"] if i in quests]
            r = {i: {0} for i in ids}
            changed = True
            while changed:
                changed = False
                for i in ids:
                    q = quests[i]
                    srcs = [(0, q["start"]["objectives"])] + [
                        (int(s), st["objectives"]) for s, st in q["stages"].items()
                    ]
                    if with_dropped:
                        srcs = [
                            (
                                s_,
                                ob_
                                + before_overrides[i]["start" if s_ == 0 else str(s_)]
                                + [
                                    {"next": e[0], "confidence": 1, "requires": e[2]}
                                    for e in d["diag"]
                                    .get("%s|%s" % (i, "start" if s_ == 0 else s_), {})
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
                            ok = True
                            for rq in o["requires"]:
                                if rq["type"] == "journal" and rq["id"] in r:
                                    if not any(cmp_op(v, rq["op"], rq["value"]) for v in r[rq["id"]]):
                                        ok = False
                                        break
                            if ok:
                                r[i].add(n)
                                changed = True
            R.update({i: v for i, v in r.items()})
        return R

    R_gen, R_hi, R_all = simulate(0), simulate(2), simulate(0, True)

    dead_ends, only_low, unreach_nonfinal, only_dropped = [], [], [], []
    terminal_ends = []
    non_final_reach = 0
    rank1_ok = 0
    actions = Counter()
    conf_hist = Counter()
    for qid, q in quests.items():
        for s, st in q["stages"].items():
            si = int(s)
            if st["unreachable"]:
                continue
            if si not in R_all.get(qid, ()):
                unreach_nonfinal.append("%s[%s]" % (qid, s))
                continue
            if si not in R_gen.get(qid, ()):
                only_dropped.append("%s[%s]" % (qid, s))
            if si not in R_hi.get(qid, ()):
                only_low.append("%s[%s]" % (qid, s))
            for o in st["objectives"]:
                actions[o["action"]] += 1
                conf_hist[o["confidence"]] += 1
            if not st["finished"]:
                non_final_reach += 1
                if not st["objectives"]:
                    dg = d["diag"].get("%s|%s" % (qid, s), {})
                    (terminal_ends if dg.get("higher_triggers", 0) == 0 else dead_ends).append(
                        "%s[%s]" % (qid, s)
                    )
                elif st["objectives"][0]["confidence"] >= 2:
                    rank1_ok += 1
    # groups traversable
    trav, no_fin, not_trav = 0, 0, []
    for key, g in groups.items():
        ids = [i for i in g["ids"] if i in quests]
        fin = {i: [int(s) for s, st in quests[i]["stages"].items() if st["finished"]] for i in ids}
        if not any(fin.values()):
            no_fin += 1
            continue
        if any(set(fin[i]) & R_gen[i] for i in ids):
            trav += 1
        else:
            not_trav.append(key)
    out["metrics"] = {
        "quests": len(quests),
        "groups": len(groups),
        "stages": sum(len(q["stages"]) for q in quests.values()),
        "stages_unreachable_no_setter": sum(
            1 for q in quests.values() for st in q["stages"].values() if st["unreachable"]
        ),
        "nonfinal_reachable_stages": non_final_reach,
        "nonfinal_reachable_rank1_conf_ge2": rank1_ok,
        "pct_rank1_conf_ge2": round(100.0 * rank1_ok / max(non_final_reach, 1), 1),
        "dead_end_stages_with_higher_setter": len(dead_ends),
        "terminal_stages_no_finished_flag_no_higher_setter": len(terminal_ends),
        "stages_reachable_only_via_edges_beyond_cap_or_dup": len(only_dropped),
        "stages_reachable_only_via_conf1_or0": len(only_low),
        "stages_with_setter_unreachable_even_with_all_edges": len(unreach_nonfinal),
        "groups_with_finished_stage": len(groups) - no_fin,
        "groups_without_finished_stage": no_fin,
        "groups_traversable_to_finished": trav,
        "groups_not_traversable": len(not_trav),
        "objective_actions": dict(actions),
        "objective_confidence": dict(sorted(conf_hist.items())),
        "starts_with_objective": sum(1 for q in quests.values() if q["start"]["objectives"]),
        "start_rank1_conf_ge2": sum(
            1
            for q in quests.values()
            if q["start"]["objectives"] and q["start"]["objectives"][0]["confidence"] >= 2
        ),
    }
    out["dead_ends"] = dead_ends
    out["terminal_ends"] = terminal_ends
    out["only_conf1"] = only_low
    out["sim_unreachable"] = unreach_nonfinal
    out["groups_not_traversable"] = not_trav

    # ---------------------------------------------------------------- target flags
    zero, multi, moved_ct = [], [], 0
    for qid, q in quests.items():
        for s, st in list(q["stages"].items()) + [("start", q["start"])]:
            for o in st["objectives"]:
                if o.get("_moved"):
                    moved_ct += 1
                if o["action"] in ("goto", "wait", "note") and not o["targets"]:
                    continue
                for t in o["targets"]:
                    n = len(place.get(t, []))
                    isinv = t in holders
                    if n == 0 and not o["space"] and not isinv and t not in spawned:
                        zero.append("%s[%s] %s %s" % (qid, s, o["action"], t))
                    if (
                        n > 1
                        and not o["any"]
                        and o["action"] in ("talk", "kill", "escort", "bring")
                        and (objs.get(t) or {}).get("type") in ("NPC_", "CREA")
                        and not o["space"]
                    ):
                        multi.append("%s[%s] %s %s (%d placements)" % (qid, s, o["action"], t, n))
    out["flags"]["target_zero_placements"] = zero
    # objectives (any rank) that give the player nothing to walk to: not wait/note, no space/pos, and no target with a
    # placement or a holder.  Grouped by the expansion that introduced the quest (earliest plugin among its journal infos).
    order = {"morrowind.esm": 0, "tribunal.esm": 1, "bloodmoon.esm": 2}
    names = {0: "Morrowind", 1: "Tribunal", 2: "Bloodmoon"}
    qsrc = {}
    for jq in json.load(open(os.path.join(RAW, "journal.json"))):
        srcs = [order.get((x.get("source") or "").lower(), 3) for x in jq["stages"] if x.get("source")]
        qsrc[jq["quest_id"].lower()] = names.get(min(srcs), "other") if srcs else "other"
    unloc, ovr_unplaced = defaultdict(list), []
    for qid, q in quests.items():
        for s, st in list(q["stages"].items()) + [("start", q["start"])]:
            for r, o in enumerate(st["objectives"], 1):
                if o["action"] in ("wait", "note") or o.get("space"):
                    continue
                located = [t for t in o["targets"] if place.get(t) or t in holders]
                if not located:
                    unloc[qsrc.get(qid, "other")].append(
                        "%s[%s] r%d %s %s"
                        % (qid, s, r, o["action"], ",".join(o["targets"][:3]) or "<no target>")
                    )
                    if o.get("src") == "override":
                        ovr_unplaced.append(
                            "%s[%s] r%d %s %s"
                            % (qid, s, r, o["action"], ",".join(o["targets"][:3]) or "<no target>")
                        )
    global WORLD_PLACE, WORLD_HOLD
    WORLD_PLACE, WORLD_HOLD = place, holders
    out["unlocated_by_expansion"] = {k: v for k, v in sorted(unloc.items())}
    out["metrics"]["objectives_unlocated"] = {k: len(v) for k, v in sorted(unloc.items())}
    out["flags"]["override_objective_without_placement_or_space"] = ovr_unplaced
    out["flags"]["target_multi_placements_any_false"] = multi
    out["metrics"]["objectives_with_moved_target"] = moved_ct
    cls = Counter(item_class.values())
    out["flags"]["required_item_classes"] = dict(cls)
    out["flags"]["required_item_not_locatable"] = sorted(
        i for i, c in item_class.items() if c == "not-locatable"
    )
    out["flags"]["required_item_script_added"] = sorted(
        i for i, c in item_class.items() if c == "script-added"
    )
    out["flags"]["required_item_held_by_npc_or_container"] = sorted(
        i for i, c in item_class.items() if c.startswith("held")
    )

    # ---------------------------------------------------------------- stage text names an NPC / cell absent from targets
    name_to_ids = defaultdict(set)
    names_en = (
        {
            lc(o["id"]): o.get("name")
            for o in json.load(open(os.path.join(RAW_EN, "objects.json"), encoding="utf-8"))
        }
        if has_ref()
        else {}
    )
    for k, o in objs.items():
        nme = names_en.get(k) or o.get("name")
        if o["type"] == "NPC_" and nme and len(nme) >= 5 and k in place:
            name_to_ids[nme.lower()].add(k)
    cell_names = {c: c for c in interiors}
    cell_names.update({c: c for c in ext_named})
    cell_names = {c for c in cell_names if len(c) >= 5}
    miss_npc, miss_cell = [], []
    tokre = re.compile(r"[a-z0-9'\-]+")
    for qid, q in quests.items():
        for s, st in q["stages"].items():
            if st["finished"] or st["unreachable"] or not st["objectives"]:
                continue
            words = tokre.findall(
                st.get("etext", st["text"]).lower()
            )  # English reference text (names/cells are matched in English)
            grams = set()
            for n in range(1, 6):
                for i in range(len(words) - n + 1):
                    grams.add(" ".join(words[i : i + n]))
            tg = set()
            tcells = set()
            for o in st["objectives"]:
                tg.update(o["targets"])
                if o["space"]:
                    tcells.add(o["space"])
                for t in o["targets"]:
                    for p in place.get(t, []):
                        tcells.add(p[4])
                        tcells.add(p[0])
                for r in o["requires"]:
                    if r["type"] in ("item", "dead"):
                        tg.add(r["id"])
            for g in grams:
                if g in name_to_ids and not (name_to_ids[g] & tg):
                    miss_npc.append("%s[%s] %s" % (qid, s, g))
                if g in cell_names and g not in tcells and not any(g in c for c in tcells if len(c) > len(g)):
                    miss_cell.append("%s[%s] %s" % (qid, s, g))
    out["flags"]["text_names_npc_not_in_targets"] = miss_npc
    out["flags"]["text_names_cell_not_in_targets"] = miss_cell

    # ---------------------------------------------------------------- failure classes (override backlog)
    classes = defaultdict(list)
    for qid, q in quests.items():
        for s, st in q["stages"].items():
            if st["unreachable"]:
                classes["cut content: stage has no setter"].append("%s[%s]" % (qid, s))
                continue
            if st["finished"]:
                continue
            ob = st["objectives"]
            if not ob:
                dg = d["diag"].get("%s|%s" % (qid, s), {})
                classes[
                    "no objective: higher setters exist but none applicable (dead end)"
                    if dg.get("higher_triggers", 0)
                    else "no objective: terminal (no higher setter, no finished flag)"
                ].append("%s[%s]" % (qid, s))
            elif ob[0]["confidence"] == 0:
                classes["rank-1 is fallback (conf 0)"].append("%s[%s]" % (qid, s))
            elif ob[0]["confidence"] == 1:
                classes["rank-1 ungated guess (conf 1)"].append("%s[%s]" % (qid, s))
            elif ob[0]["action"] in ("wait", "note"):
                classes["rank-1 has no target (wait/note)"].append("%s[%s]" % (qid, s))
            elif ob[0].get("_gate") in ("ge_loose", "upper", "none") and ob[0]["confidence"] == 2:
                classes["rank-1 inferred only (conf 2, no tight gate)"].append("%s[%s]" % (qid, s))
            if ob and ob[0].get("any") and len(ob[0]["targets"]) >= 40:
                classes["rank-1 any-target list truncated"].append("%s[%s]" % (qid, s))
            if ob and sum(1 for o in ob if o["confidence"] >= 2) >= 5:
                classes["many (>=5) equal-ish branches: ambiguous rank-1"].append("%s[%s]" % (qid, s))
            if ob and ob[0]["action"] in ("talk", "bring") and not ob[0]["targets"]:
                classes["talk without resolvable NPC"].append("%s[%s]" % (qid, s))
            if (
                ob
                and ob[0]["action"] in ("talk", "bring")
                and any(
                    r["type"] == "item" and r["id"] in out["flags"]["required_item_not_locatable"]
                    for r in ob[0]["requires"]
                )
            ):
                classes["rank-1 needs non-locatable item"].append("%s[%s]" % (qid, s))
    for qid, q in quests.items():
        so = q["start"]["objectives"]
        if not so:
            classes["start: no objective"].append(qid)
        elif so[0]["confidence"] < 2:
            classes["start: rank-1 conf<2"].append(qid)
    out["generator_checks"] = generator_checks(quests, objs, place, holders)
    out["failure_classes"] = {
        k: {"count": len(v), "examples": v[:8]} for k, v in sorted(classes.items(), key=lambda x: -len(x[1]))
    }
    out["reasons"] = d.get("reasons", {})
    out["trigger_stats"] = d.get("trigger_stats", {})
    out["nonexistent_stage_setters"] = d.get("nonexistent_stage_setters", [])

    # ---------------------------------------------------------------- lua load test
    lua_msg = "skipped"
    if "--no-lua" not in sys.argv:
        r = subprocess.run(
            ["luajit", os.path.join(ROOT, "tools", "check_quests.lua"), OUT],
            cwd=ROOT,
            capture_output=True,
            text=True,
            check=False,
            env=dict(os.environ, WF_SKIP_PLACES="1"),
        )  # places/starts are built later (build_places.py)
        lua_msg = (r.stdout + r.stderr).strip()
        out["lua_load_test"] = lua_msg
        out["lua_load_ok"] = r.returncode == 0

    os.makedirs(REPORTS, exist_ok=True)
    out["coverage"] = coverage_table(quests, out)
    json.dump(out, open(os.path.join(REPORTS, "quest_validation.json"), "w"), indent=1)
    write_md(out)
    # summary
    m = out["metrics"]
    print("== quest validation summary ==")
    for k, v in m.items():
        print("  %-45s %s" % (k, v))
    print(
        "  flags: zero-placement targets=%d, multi-placement(any=false)=%d, item not locatable=%d, text-names-NPC-not-in-targets=%d, text-names-cell-not-in-targets=%d"
        % (
            len(zero),
            len(multi),
            len(out["flags"]["required_item_not_locatable"]),
            len(miss_npc),
            len(miss_cell),
        )
    )
    gc = out["generator_checks"]
    if "error" not in gc.get("oracle", {}):
        r_ = gc["oracle"]["replace"]
        print(
            "  oracle agreement (replace overrides): %d/%d = %.1f%%  classes %s"
            % (r_["match"], r_["n"], 100.0 * r_["match"] / max(r_["n"], 1), r_["classes"])
        )
    print(
        "  talk-with-dead-require rank-1 without kill first: generated %d, final %d"
        % (
            gc["talk_dead_require_without_kill_first"]["generated"]["count"],
            gc["talk_dead_require_without_kill_first"]["final"]["count"],
        )
    )
    print(
        "  rank-1 leading to failure stage: generated %d, final %d"
        % (
            gc["rank1_leads_to_failure_stage"]["generated"]["count"],
            gc["rank1_leads_to_failure_stage"]["final"]["count"],
        )
    )
    print("  start objectives lacking chain gate: %s" % gc["start_without_chain_gate"]["total"])
    print("  required item classes:", out["flags"]["required_item_classes"])
    print("  failure classes:")
    for k, v in out["failure_classes"].items():
        print("    %6d  %s" % (v["count"], k))
    print("  " + lua_msg.replace("\n", "\n  "))


def generator_checks(quests, objs, place, holders):
    """Metrics for the generator fixes (see build/reports/generator_changes.md).  `generated` = rank-1 produced by the generator
    itself (src != override); `final` = rank-1 after overrides.
    """
    import oracle

    m = {}
    # 1. oracle agreement
    try:
        summ = oracle.summarize(oracle.compute())
        m["oracle"] = summ
    except Exception as e:  # no pre-override cache yet
        m["oracle"] = {"error": str(e)}
    # 2. rank-1 = talk/bring needing `dead X` (X placed) with no preceding kill objective for X
    lack = {"generated": [], "final": []}
    fail_r1 = {"generated": [], "final": []}
    for qid, q in quests.items():
        for s, st in list(q["stages"].items()) + [("start", q["start"])]:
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
                        lack[kk].append("%s[%s]" % (qid, s))
                text = (
                    q["stages"][str(o["next"])].get("etext", q["stages"][str(o["next"])]["text"])
                    if o.get("next") and str(o["next"]) in q["stages"]
                    else ""
                )
                if o.get("failure") or (
                    text and FAIL_TXT.search(text) and q["stages"][str(o["next"])]["finished"]
                ):
                    fail_r1[kk].append("%s[%s]" % (qid, s))
    m["talk_dead_require_without_kill_first"] = {
        k: {"count": len(v), "examples": v[:10]} for k, v in lack.items()
    }
    m["rank1_leads_to_failure_stage"] = {k: {"count": len(v), "examples": v[:10]} for k, v in fail_r1.items()}
    # 3. start objectives lacking the giver-chain gate, per faction prefix
    chains = {}
    p = os.path.join(CACHE, "giver_chains.json")
    if os.path.exists(p):
        chains = json.load(open(p))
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
    return m


FAIL_TXT = re.compile(
    r"\b(died|failed to|have failed|expelled|too late|untimely end|was dead|is dead|were killed|was killed)\b",
    re.IGNORECASE,
)


def spawned_ids():
    """Ids that scripts create at run time (PlaceAtPC/PlaceAtMe/PlaceItem/AddItem...), so 0 placements is expected."""
    out = set()
    pat = re.compile(
        r'(?:placeatpc|placeatme|placeitem|placeitemcell|additem|addsoulgem)[\s,]+"?([^"\s,]+)"?',
        re.IGNORECASE,
    )
    for f in ("dialogue.json", "scripts.json"):
        data = json.load(open(os.path.join(RAW, f)))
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


def prefix_group(qid):
    if re.match(r"^(a\d|b\d|c\d|cx)", qid):
        return "main (a/b/c/cx)"
    for g in PREFIX_GROUPS[1:-1]:
        if qid.startswith(g + "_") or (g in ("ic", "tr") and re.match(r"^%s\d" % g, qid)):
            return g
    return "other"


def coverage_table(quests, out):
    """Per prefix group: stages (without 'start'), ledger coverage (build/reports/quest_review.md, refreshed here by running
    make_review.py first), rank-1 confidence >= 2 among stages that have an objective, unlocated objectives, dead ends.
    """
    baseline = os.path.isfile(os.path.join(SHARED_CACHE, "baseline_pass1.json"))
    if baseline:
        subprocess.run(
            [sys.executable, os.path.join(os.path.dirname(os.path.abspath(__file__)), "make_review.py")],
            stdout=subprocess.DEVNULL,
            check=True,
        )
    else:
        print("== historical review skipped (no baseline_pass1.json)")
    led = {}
    path = os.path.join(REPORTS, "quest_review.md")
    if baseline and os.path.exists(path):
        for line in open(path, encoding="utf-8"):
            c = [x.strip() for x in line.split("|")]
            if len(c) > 7 and c[1] and c[2] and c[1] != "quest" and not c[1].startswith("---"):
                led[(c[1], c[2])] = (c[5], c[6])
    rows = {g: Counter() for g in PREFIX_GROUPS}
    for qid, q in quests.items():
        g = rows[prefix_group(qid)]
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
                if st["objectives"][0]["confidence"] >= 2:
                    g["r1_conf_ge2"] += 1
        for st in [*q["stages"].values(), q["start"]]:
            for o in st["objectives"]:
                if not (o["action"] in ("wait", "note") or o.get("space")) and not any(
                    t in WORLD_PLACE or t in WORLD_HOLD for t in o["targets"]
                ):
                    g["zero_location_objectives"] += 1
    for x in out["dead_ends"]:
        rows[prefix_group(x.split("[")[0])]["dead_ends"] += 1
    return {k: dict(v) for k, v in rows.items()}


def oracle_md(summ):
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
    L = ["| set | stages | agree | rate | " + " | ".join(cl) + " |", "|---|---|---|---|" + "---|" * len(cl)]
    for kind, s_ in summ.items():
        L.append(
            "| %s | %d | %d | %.1f%% | %s |"
            % (
                kind,
                s_["n"],
                s_["match"],
                100.0 * s_["match"] / max(s_["n"], 1),
                " | ".join(str(s_["classes"].get(k, 0)) for k in cl),
            )
        )
    return L


def write_md(out):
    L = ["# Quest validation", "", "## Metrics", ""]
    for k, v in out["metrics"].items():
        L.append("- **%s**: %s" % (k, v))
    L += [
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
        L.append("- **%s**: %d  e.g. %s" % (k, v["count"], ", ".join(v["examples"][:5])))
    gc = out.get("generator_checks") or {}
    L += ["", "## Generator checks", ""]
    orc = gc.get("oracle") or {}
    if "error" not in orc and orc:
        L += (
            ["### Oracle agreement (generator without overrides vs reviewers' override rank-1)", ""]
            + oracle_md(orc)
            + [""]
        )
    for k in ("talk_dead_require_without_kill_first", "rank1_leads_to_failure_stage"):
        if k in gc:
            L.append(
                "- **%s**: generated %d, final (after overrides) %d  e.g. %s"
                % (
                    k,
                    gc[k]["generated"]["count"],
                    gc[k]["final"]["count"],
                    ", ".join(gc[k]["final"]["examples"][:5]),
                )
            )
    if "start_without_chain_gate" in gc:
        g_ = gc["start_without_chain_gate"]
        L.append(
            "- **start_without_chain_gate**: %d of %d chain quests; by prefix %s  e.g. %s"
            % (
                g_["total"],
                sum(g_["chain_quests_by_prefix"].values()),
                g_["by_prefix"],
                ", ".join(g_["examples"][:8]),
            )
        )
    L += ["", "## Flags", ""]
    for k, v in out["flags"].items():
        if isinstance(v, dict):
            L.append("- **%s**: %s" % (k, v))
        else:
            L.append("- **%s**: %d" % (k, len(v)))
            for x in v[:40]:
                L.append("    - %s" % x)
    L += [
        "",
        "## Objectives with nothing to walk to (no placement, no space/pos, not wait/note), per expansion",
        "",
    ]
    for k, v in out.get("unlocated_by_expansion", {}).items():
        L.append("### %s (%d)" % (k, len(v)))
        L += ["- " + x for x in v]
        L.append("")
    cov = out.get("coverage") or {}
    L += [
        "",
        "## Coverage per prefix group",
        "",
        "| group | stages | ledger UESP | ledger data-only | ledger unresolved | unchecked | with objective | rank-1 conf>=2 | zero-location objectives | dead ends |",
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
        L.append(
            "| %s | %d | %d | %d | %d | %d | %d | %d | %d | %d |"
            % (
                g,
                v.get("stages", 0),
                v.get("ledger_uesp", 0),
                v.get("ledger_data_only", 0),
                v.get("ledger_unresolved", 0),
                unchecked,
                v.get("with_objective", 0),
                v.get("r1_conf_ge2", 0),
                v.get("zero_location_objectives", 0),
                v.get("dead_ends", 0),
            )
        )
    unchecked = tot["stages"] - tot["ledger_uesp"] - tot["ledger_data_only"] - tot["ledger_unresolved"]
    L.append(
        "| **total** | %d | %d | %d | %d | %d | %d | %d | %d | %d |"
        % (
            tot["stages"],
            tot["ledger_uesp"],
            tot["ledger_data_only"],
            tot["ledger_unresolved"],
            unchecked,
            tot["with_objective"],
            tot["r1_conf_ge2"],
            tot["zero_location_objectives"],
            tot["dead_ends"],
        )
    )
    L += ["", "## Dead-end stages (first 80)", ""] + ["- " + x for x in out["dead_ends"][:80]]
    L += ["", "## Reachable only via confidence 0/1 edges (first 80)", ""] + [
        "- " + x for x in out["only_conf1"][:80]
    ]
    L += ["", "## Groups not traversable to a finished stage", ""] + [
        "- " + x for x in out["groups_not_traversable"][:120]
    ]
    L += ["", "## Stages with a setter but unreachable in the simulation (first 80)", ""] + [
        "- " + x for x in out["sim_unreachable"][:80]
    ]
    L += [
        "",
        "## Build notes",
        "",
        "- shadowed triggers dropped: %s" % out.get("reasons"),
        "- trigger stats: %s" % out.get("trigger_stats"),
        "- Journal calls to non-existent stages (engine no-ops, dropped): %d"
        % len(out.get("nonexistent_stage_setters", [])),
    ]
    open(os.path.join(REPORTS, "quest_validation.md"), "w").write("\n".join(L) + "\n")


if __name__ == "__main__":
    main()
