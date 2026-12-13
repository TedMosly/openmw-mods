# /// script
# requires-python = ">=3.10"
# dependencies = ["pyyaml", "typing-extensions; python_version < '3.12'"]
# ///
"""Wayfinder quest generator.  Run:  uv run tools/build_quests.py

Reads build/raw/*.json (+ overrides/quests.yaml) and writes
  mod/scripts/wayfinder/data/quests_index.lua, data/<locale>/quests/<pack>.lua and data/rules/<pack>.lua
  build/cache/<locale>/needed_ids.txt, build/reports/quests_build.json (+ .md), build/cache/quest_objectives.json (for validation)
"""

import json
import math
import os
import re
import sys
import time
from collections import Counter, defaultdict
from collections.abc import Callable
from typing import Any, TypedDict

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import hints as HT
import locale_map as LMAP
import mwscript as M
import yaml
from qmodel import (
    CACHE,
    OUT,
    RAW,
    RAW_EN,
    REPORTS,
    ROOT,
    bounds,
    eval_journal,
    has_ref,
    lc,
    load_journal,
    load_world,
    locale,
    make_groups,
    num,
    window_class,
)
from qtriggers import (
    Info,
    build_triggers,
    guard_conds,
    implied,
    load_dialogue,
    min_count,
    positive,
    spec_covers,
)
from quest_packs import lua_str, lua_val, write_packs

OVERRIDES = os.path.join(ROOT, "overrides", "quests.yaml")
CAP = 6
MAX_TARGETS = 40


Record = dict[str, Any]


class OutputStage(TypedDict):
    finished: bool
    objectives: list[Record]


class OutputQuest(TypedDict):
    stages: dict[int, Record]
    start: OutputStage


class Ctx:
    """Indices and caches shared by the quest generation passes."""

    objs: dict[str, Record]
    place: dict[str, list[tuple[str, float, float, float, str | None]]]
    interiors: dict[str, str]
    ext_named: dict[str, tuple[str, tuple[int, int]]]
    holders: dict[str, list[str]]
    spk_cache: dict[tuple[Any, ...], tuple[list[str], bool, bool]]
    dlg_cache: dict[int, Record]
    scr_cache: dict[int, Record]
    reasons: Counter[str]
    diag: dict[tuple[str, int | str], Record]
    H: HT.En | HT.Ru
    hint_table: dict[str, str]
    untranslated_hints: list[tuple[str, str]]
    cur_override: str
    lm: LMAP.LocaleMap
    mapped_cells: dict[str, str]
    cel: dict[str, str]
    typed: dict[str, dict[str, str]]
    region_names: set[str]
    gmst: dict[str, str]
    names_en: dict[str, str] | None
    en_topic_map: dict[str, str]
    en_topic: Callable[[str], str]
    en_topics_of: defaultdict[str, set[str]]
    fac_by_id: dict[str, Record]
    en_factions: dict[str, Record]
    faction_names: dict[str, str]
    faction_ranks: dict[str, list[str]]
    space_of: Callable[[str], str]
    quests: dict[str, Record]
    qgroup: dict[str, str]
    parsed: dict[str, M.Script]
    by_topic: dict[str, list[Info]]
    chains: dict[str, list[tuple[str, list[Record], str]]]
    trig_by_quest: defaultdict[str, list[Record]]
    setters: defaultdict[tuple[str, int], list[Record]]
    stage_list: dict[str, list[int]]
    overrides: Record
    info_shadowed: Callable[[Info, str, int], bool]
    out_q: dict[str, OutputQuest]


# Generator fixes can be switched off one by one for before/after measurements: WF_DISABLE=G,M,N,I,E,K,B,D,O,C
DISABLED = {x.strip().upper() for x in os.environ.get("WF_DISABLE", "").split(",") if x.strip()}


def fix(name):
    return name not in DISABLED


# ------------------------------------------------------------------ names / hints
def nm(ctx, i):
    o = ctx.objs.get(lc(i))
    if o and o.get("name"):
        return o["name"]
    return i


def nm_en(ctx, i):
    """English display name (reference data) of a record id: used by the text heuristics only."""
    n = ctx.names_en.get(lc(i)) if ctx.names_en else None
    return n or nm(ctx, i)


def cdisp(ctx, esm_name):
    """Display name (active language) of a cell: the translated name from <esm>.cel when there is one."""
    if not esm_name:
        return esm_name
    return ctx.cel.get(esm_name.lower(), esm_name)


def cell_name(ctx, space):
    if space == "@ext":
        return ctx.H.VVARDENFELL
    return cdisp(ctx, ctx.interiors.get(space, space))


def tstr(v):
    return v


def list_names(ctx, ids, limit=3):
    cnt = Counter()
    order = []
    for i in ids:
        n = nm(ctx, i)
        if n not in cnt:
            order.append(n)
        cnt[n] += 1
    return ctx.H.list_names([(x, cnt[x]) for x in order], limit)


# ------------------------------------------------------------------ speaker resolution
def resolve_speaker(ctx, spec):
    key = (
        spec["actor"],
        spec["race"],
        spec["cls"],
        spec["faction"],
        spec["faction_none"],
        spec["cell"],
        spec["sex"],
        spec["rank"],
        tuple(sorted(spec["not_id"])),
        tuple(sorted(spec["not_faction"])),
        tuple(sorted(spec["not_class"])),
        tuple(sorted(spec["not_race"])),
        tuple(sorted(spec["not_cell"])),
    )
    if key in ctx.spk_cache:
        return ctx.spk_cache[key]
    if spec["actor"]:
        res = ([spec["actor"]], False, False)
    elif not any([spec["race"], spec["cls"], spec["faction"], spec["cell"], spec["faction_none"]]):
        res = ([], True, False)
    else:
        ids = []
        for k, o in ctx.objs.items():
            if o["type"] != "NPC_" or k not in ctx.place:
                continue
            if spec["faction"] and lc(o.get("faction")) != spec["faction"]:
                continue
            if spec["faction_none"] and o.get("faction"):
                continue
            if spec["cls"] and lc(o.get("class")) != spec["cls"]:
                continue
            if spec["race"] and lc(o.get("race")) != spec["race"]:
                continue
            if spec["sex"] and (("female" if o.get("female") else "male") != spec["sex"]):
                continue
            if spec["rank"] != -1 and spec["faction"] and (o.get("rank") is None or o["rank"] < spec["rank"]):
                continue
            if k in spec["not_id"]:
                continue
            if lc(o.get("faction")) in spec["not_faction"]:
                continue
            if lc(o.get("class")) in spec["not_class"]:
                continue
            if lc(o.get("race")) in spec["not_race"]:
                continue
            if spec["cell"] and not any(p[4] == spec["cell"] for p in ctx.place[k]):
                continue
            if spec["not_cell"] and all(p[4] in spec["not_cell"] for p in ctx.place[k]):
                continue
            ids.append(k)
        trunc = len(ids) > MAX_TARGETS
        if trunc:
            ids = ids[:MAX_TARGETS]
        res = (ids, True, trunc)
    ctx.spk_cache[key] = res
    return res


def spec_desc(ctx, spec):
    H = ctx.H
    if spec["faction"]:
        return H.spec_member(ctx.faction_names.get(spec["faction"], spec["faction"]))
    if spec["cls"]:
        return H.spec_class(spec["cls"], ctx.typed["CLAS"].get(spec["cls"], spec["cls"].title()))
    if spec["cell"]:
        # Some INFOs still mention an empty English cell in a translated master.
        key = spec["cell"]
        name = ctx.mapped_cells.get(key) or ctx.interiors.get(key, key.title())
        return H.spec_cell(key, cdisp(ctx, name))
    if spec["race"]:
        return H.spec_race(spec["race"], ctx.typed["RACE"].get(spec["race"], spec["race"].title()))
    return H.spec_npc()


# ------------------------------------------------------------------ requires
PC_NAMES = {"PCLevel": "Level", "PCReputation": "Reputation"}


PC_GMST = {
    "PCLevel": "sLevel",
    "PCReputation": "sReputation",
    "PCStrength": "sAttributeStrength",
    "PCIntelligence": "sAttributeIntelligence",
    "PCWillpower": "sAttributeWillpower",
    "PCAgility": "sAttributeAgility",
    "PCSpeed": "sAttributeSpeed",
    "PCEndurance": "sAttributeEndurance",
    "PCPersonality": "sAttributePersonality",
    "PCLuck": "sAttributeLuck",
    "PCBlock": "sSkillBlock",
    "PCArmorer": "sSkillArmorer",
    "PCMediumArmor": "sSkillMediumarmor",
    "PCHeavyArmor": "sSkillHeavyarmor",
    "PCBluntWeapon": "sSkillBluntweapon",
    "PCLongBlade": "sSkillLongblade",
    "PCAxe": "sSkillAxe",
    "PCSpear": "sSkillSpear",
    "PCAthletics": "sSkillAthletics",
    "PCEnchant": "sSkillEnchant",
    "PCDestruction": "sSkillDestruction",
    "PCAlteration": "sSkillAlteration",
    "PCIllusion": "sSkillIllusion",
    "PCConjuration": "sSkillConjuration",
    "PCMysticism": "sSkillMysticism",
    "PCRestoration": "sSkillRestoration",
    "PCAlchemy": "sSkillAlchemy",
    "PCUnarmored": "sSkillUnarmored",
    "PCSecurity": "sSkillSecurity",
    "PCSneak": "sSkillSneak",
    "PCAcrobatics": "sSkillAcrobatics",
    "PCLightArmor": "sSkillLightarmor",
    "PCShortBlade": "sSkillShortblade",
    "PCMarksman": "sSkillMarksman",
    "PCMerchantile": "sSkillMercantile",
    "PCSpeechcraft": "sSkillSpeechcraft",
    "PCHandToHand": "sSkillHandtohand",
}


def func_label(fn, ctx=None):
    if ctx is not None and ctx.H.locale != "en":
        if fn in PC_GMST and ctx.gmst.get(PC_GMST[fn]):
            return ctx.gmst[PC_GMST[fn]]
        if fn in ctx.H.stats:
            return ctx.H.stats[fn]
    if fn in PC_NAMES:
        return PC_NAMES[fn]
    s = fn.removeprefix("PC")
    return re.sub(r"(?<=[a-z])(?=[A-Z])", " ", s)


def build_requires(ctx, conds, qid, spec, exclude=()):
    req, seen, unk = [], set(), 0
    for c in conds:
        if c.get("act"):
            continue
        k = c["k"]
        if k == "journal":
            if c["name"] == qid or c["val"] is None:
                continue
            key = ("journal", c["name"], c["op"], c["val"])
            if key in seen:
                continue
            seen.add(key)
            req.append({"type": "journal", "id": c["name"], "op": c["op"], "value": int(c["val"])})
        elif k == "item":
            cnt = min_count(c)
            if not cnt or c["name"] in exclude:
                continue
            key = ("item", c["name"])
            if key in seen:
                continue
            seen.add(key)
            req.append({"type": "item", "id": c["name"], "count": cnt})
        elif k == "dead":
            cnt = min_count(c)
            if not cnt or c["name"] in exclude:
                continue
            key = ("dead", c["name"])
            if key in seen:
                continue
            seen.add(key)
            req.append({"type": "dead", "id": c["name"], "count": cnt})
        elif k == "function":
            fn = c.get("fn") or ""
            if fn.startswith("PC") and c["val"] is not None and c["op"] in (">=", ">", "=="):
                t = ctx.H.stat(func_label(fn, ctx), c["op"], c["val"])
                if ("stat", t) not in seen:
                    seen.add(("stat", t))
                    req.append({"type": "stat", "text": t})
            elif fn.startswith("PC") and c["op"] in ("<", "<=", "!="):
                pass
            elif fn not in (
                "Choice",
                "SameSex",
                "SameRace",
                "SameFaction",
                "Hello",
                "Fight",
                "Flee",
                "Alarm",
                "Level",
                "Reputation",
                "Health_Percent",
                "RankLow",
                "RankHigh",
                "RankRequirement",
                "FactionRankDifference",
                "Detected",
                "Alarmed",
                "TalkedToPC",
                "Attacked",
                "Weather",
                "ShouldAttack",
                "CreatureTarget",
                "FriendHit",
            ):
                unk += 1
        elif k in ("global", "local", "not_local") or (k in ("var",) and c.get("src") == "script"):
            unk += 1
    if spec:
        if spec["pc_faction"]:
            fn = ctx.faction_names.get(spec["pc_faction"], spec["pc_faction"])
            rank = None
            if spec["pc_rank"] > 0:
                rn = ctx.faction_ranks.get(spec["pc_faction"], [])
                rank = rn[spec["pc_rank"]] if spec["pc_rank"] < len(rn) else spec["pc_rank"]
            req.append({"type": "stat", "text": ctx.H.member_of(fn, rank)})
    return req, unk


_PCSPAWN = None


def pc_spawned_ids(ctx):
    """Ids that scripts/dialogue create with PlaceAtPC (they appear next to the player)."""
    global _PCSPAWN
    if _PCSPAWN is None:
        pat = re.compile(r'placeatpc[\s,]+(?:"([^"]+)"|([^"\s,]+))', re.IGNORECASE)
        _PCSPAWN = set()
        for f in ("scripts.json", "dialogue.json"):
            for x in json.load(open(os.path.join(RAW, f))):
                for m in pat.finditer(x.get("result_script") or x.get("text") or ""):
                    _PCSPAWN.add((m.group(1) or m.group(2)).lower())
    return _PCSPAWN


# ------------------------------------------------------------------ script classification
def event_targets(sc, hosts):
    return hosts


def find_dest(ctx, cmds_sources, who):
    """Find escort/follow/travel destination for NPC ids `who` in a list of Script objects."""
    for sc in cmds_sources:
        for e in sc.events:
            if e.cmd in ("aiescort", "aiescortcell", "aifollow", "aifollowcell", "aitravel") and (
                e.ref is None or e.ref in who
            ):
                a = e.args
                try:
                    if e.cmd in ("aiescort", "aifollow") and len(a) >= 5:
                        return ctx.space_of(None), [float(a[2]), float(a[3]), float(a[4])]
                    if e.cmd in ("aiescortcell", "aifollowcell") and len(a) >= 6:
                        return ctx.space_of(a[1]), [float(a[3]), float(a[4]), float(a[5])]
                    if e.cmd == "aitravel" and len(a) >= 3:
                        return ctx.space_of(None), [float(a[0]), float(a[1]), float(a[2])]
                except ValueError:
                    pass
    return None


def escort_arrival(ctx, sc, hosts):
    """Name (lower) of the object an escorted NPC must reach, from the arrival guard `GetDistance "<object>" < n` of its own
    script; None when the script is not an escort script (host not an NPC, or no AI-package test).
    """
    if not any((ctx.objs.get(h) or {}).get("type") == "NPC_" for h in hosts):
        return None
    if not (sc.commands & {"getcurrentaipackage", "getaipackagedone", "aifollow", "aiescort", "ondeath"}):
        return None
    for g in guard_conds_all(sc):
        if g["k"] == "distance" and g["op"] in ("<", "<=") and g.get("args"):
            a = lc(g["args"][0])
            if a and a != "player" and (a in ctx.place):
                return a
    return None


def classify_script(ctx, t):
    """Return dict(action, targets, count, space, pos, conf_cap, how) for a script trigger."""
    sc, hosts = t["sc"], t["hosts"][:12]
    found = []
    for c in t["guard_conds"]:
        k = c["k"]
        if k == "ondeath" and positive(c):
            found.append(
                (
                    1,
                    "kill",
                    {"targets": [c["ref"]] if c.get("ref") and c["ref"] != "player" else hosts, "count": 1},
                )
            )
        elif k == "dead":
            cnt = min_count(c)
            if cnt and c["name"]:
                found.append((1, "kill", {"targets": [c["name"]], "count": cnt}))
        elif k == "onactivate" and positive(c):
            found.append(
                (2, "activate", {"targets": [c["ref"]] if c.get("ref") and c["ref"] != "player" else hosts})
            )
        elif k == "onpcequip" and positive(c):
            found.append((3, "equip", {"targets": hosts}))
        elif k == "item" and c.get("ref") in (None, "player"):
            cnt = min_count(c)
            if cnt and c["name"]:
                found.append((4, "get", {"targets": [c["name"]], "count": cnt}))
        elif k in ("aipackagedone", "aipackage"):
            who = [c["ref"]] if c.get("ref") and c["ref"] != "player" else hosts
            found.append((5, "escort", {"targets": who}))
        elif k == "pccell" and positive(c) and c["name"]:
            found.append((6, "goto", {"cell": c["name"], "targets": []}))
        elif k == "cellchanged":
            found.append((6, "goto", {"cell": None, "targets": hosts}))
        elif k == "distance" and c["op"] in ("<", "<=", "=="):
            tgt = (
                c.get("ref")
                if c.get("ref") and c["ref"] != "player"
                else (c["args"][0] if c.get("args") and c["args"][0] != "player" else None)
            )
            found.append((7, "goto", {"targets": [tgt] if tgt else hosts}))
        elif k == "timer" or (
            k == "var"
            and re.search(r"(timer|dayspassed|hourspassed|^day$|waitday|onedaypassed)", c.get("name") or "")
        ):
            found.append((8, "wait", {"targets": []}))
    if found:
        found.sort(key=lambda x: x[0])
        _, act, d = found[0]
        d = dict(d, action=act, how="guard")
        if fix("D") and act in ("goto", "wait") and hosts:
            arr = escort_arrival(ctx, sc, hosts)
            if arr:
                # Fix D: an NPC script that follows the player (AI package) and tests GetDistance to a named object is an
                # escort script; its reminder/timer events are the same escort, destination = that object
                return {"action": "escort", "targets": hosts, "dest_obj": arr, "how": "guard"}
        return d
    cmds = sc.commands
    refs = sorted({e.ref for e in sc.events if e.ref and e.ref != "player"})
    if "ondeath" in cmds and hosts:
        return {"action": "kill", "targets": hosts, "count": 1, "how": "script"}
    if "getdeadcount" in cmds:
        ids = [c["name"] for c in guard_conds_all(sc) if c["k"] == "dead" and c["name"] and min_count(c)]
        if ids:
            return {"action": "kill", "targets": ids[:6], "count": 1, "how": "script"}
    if "onactivate" in cmds and hosts:
        return {"action": "activate", "targets": hosts, "how": "script"}
    if "onpcequip" in cmds and hosts:
        return {"action": "equip", "targets": hosts, "how": "script"}
    if ("getaipackagedone" in cmds or "getcurrentaipackage" in cmds) and (hosts or refs):
        return {"action": "escort", "targets": hosts or refs, "how": "script"}
    if "getpcsleep" in cmds and not hosts:
        # global script that fires while the player sleeps (dreams, ambushes): nothing to walk to
        return {"action": "wait", "targets": [], "how": "script", "sleep": True}
    if "getpccell" in cmds or "cellchanged" in cmds:
        return {"action": "goto", "targets": hosts, "cell": None, "how": "script"}
    if "getdistance" in cmds and hosts:
        return {"action": "goto", "targets": hosts, "how": "script"}
    if cmds & {"getsecondspassed", "gethourspassed", "getdayspassed"}:
        return {"action": "wait", "targets": [], "how": "script"}
    if hosts:
        return {"action": "goto", "targets": hosts, "how": "fallback"}
    return {"action": "note", "targets": [], "how": "fallback"}


def guard_conds_all(sc):
    out = []
    for e in sc.events:
        out += guard_conds(e.guards)
    return out


# ------------------------------------------------------------------ objective building
def mk_obj(**kw):
    o = {
        "next": False,
        "action": "note",
        "targets": [],
        "space": False,
        "topic": False,
        "choice": False,
        "any": False,
        "requires": [],
        "hint": "",
        "confidence": 1,
    }
    o.update(kw)
    return o


def dlg_objective(ctx, t, qid):
    i = t["info"]
    spec = dict(i.spec)
    # inherit actor from choice parent when the child has none
    if not spec["actor"]:
        for p in reversed(t["parents"]):
            if p.spec["actor"]:
                spec = dict(spec, actor=p.spec["actor"])
                break
    ids, any_, trunc = resolve_speaker(ctx, spec)
    root = t["parents"][0] if t["parents"] else i
    greeting = root.type == "greeting"
    topic = False if greeting or root.type == "persuasion" else root.topic
    choice = " > ".join(t["choice_texts"]) if t["choice_texts"] else False
    # bring detection: RemoveItem on player of an item the INFO also requires
    removed = set()
    if i.sc:
        for e in i.sc.events:
            if e.cmd == "removeitem" and (e.ref in (None, "player")) and e.args and e.args[0].lower():
                removed.add(e.args[0].lower())
    conds = [c for c in t["conds"] if c.get("src") != "script" or c["k"] != "var"]
    req, unk = build_requires(ctx, conds, qid, spec)
    items = [r["id"] for r in req if r["type"] == "item"]
    bring = [x for x in items if x in removed]
    action = "bring" if bring else "talk"
    who = list_names(ctx, ids) if ids else spec_desc(ctx, spec)
    if any_ and len(ids) > 1:
        who = spec_desc(ctx, spec) if not spec["actor"] else who
        who = ctx.H.nearest(who)
    if root.type == "persuasion":
        hint = ctx.H.persuade(who, root.topic)
    elif action == "bring":
        hint = ctx.H.bring(list_names(ctx, bring), who, topic, choice)
    else:
        hint = ctx.H.talk(who, topic, choice)
    o = mk_obj(
        action=action,
        targets=list(ids),
        topic=topic,
        choice=choice,
        any=bool(any_ and len(ids) != 1),
        requires=req,
        hint=hint,
        src="info:" + i.id,
        unk=unk,
    )
    if ctx.quests[qid]["mainland"] and t["choice_texts"]:
        # Translation variants of the same reply must not split item alternatives.
        o["_choice_key"] = " > ".join(getattr(x, "en", x) for x in t["choice_texts"])
    o["_trunc"] = trunc
    return o


def space_cell(ctx, cellname):
    if not cellname:
        return None
    cl = cellname.lower()
    if cl in ctx.interiors:
        return cl, None
    if cl in ctx.ext_named:
        _nmx, (gx, gy) = ctx.ext_named[cl]
        return "@ext", [(gx + 0.5) * 8192.0, (gy + 0.5) * 8192.0, 0.0]
    return cl, None


def nearest_ext_name(ctx, pos):
    best, bd = None, 9e9
    for _k, (nmx, (gx, gy)) in ctx.ext_named.items():
        d = math.hypot((gx + 0.5) * 8192 - pos[0], (gy + 0.5) * 8192 - pos[1])
        if d < bd:
            best, bd = nmx, d
    return best if bd < 9000 else None


def script_objective(ctx, t, qid, setters):
    cl = classify_script(ctx, t)
    act = cl["action"]
    targets = [x for x in dict.fromkeys(cl.get("targets") or [])]
    conds = [
        dict(c, act=True) if c["k"] in ("item", "dead") and act in ("get", "kill") else c
        for c in t["guard_conds"]
    ]
    req, unk = build_requires(ctx, conds, qid, None)
    space, pos, hint = False, None, ""
    if act == "kill":
        cnt = cl.get("count", 1)
        hint = ctx.H.kill(list_names(ctx, targets) if targets else None, cnt)
    elif act == "activate":
        hint = ctx.H.activate(list_names(ctx, targets) if targets else None)
    elif act == "equip":
        hint = ctx.H.equip(list_names(ctx, targets) if targets else None)
    elif act == "get":
        hint = ctx.H.get(list_names(ctx, targets))
    elif act == "escort":
        srcs = (
            [t["sc"]]
            + [(x["info"].sc if x["kind"] == "dialogue" else x["sc"]) for x in setters]
            + [
                x["info"].sc
                for x in ctx.trig_by_quest.get(qid, [])
                if x["kind"] == "dialogue" and x["info"].sc
            ]
        )
        srcs = [x for x in srcs if x]
        sib_cells = []
        for e in t["sc"].events:
            if e.cmd == "journal" and len(e.args) >= 2 and e.args[0] == qid and num(e.args[1]) == t["n"]:
                sib_cells += [c["name"] for c in guard_conds(e.guards) if c["k"] == "pccell" and c["name"]]
        dest = find_dest(ctx, srcs, set(targets))
        if cl.get("dest_obj"):
            pl = ctx.place[cl["dest_obj"]][0]
            sib_cells = []
            dest = (pl[0], [pl[1], pl[2], pl[3]])
        if sib_cells:
            space, pos = space_cell(ctx, sib_cells[0])
        elif dest and dest[1] and any(dest[1]):
            space, pos = dest[0], dest[1]
        where = ""
        if sib_cells:
            where = cdisp(ctx, ctx.interiors.get(space, sib_cells[0]))
        elif space and space != "@ext":
            where = cell_name(ctx, space)
        elif pos is not None and len(pos) > 0:
            near = nearest_ext_name(ctx, pos)
            where = cdisp(ctx, near) if near else ""
        hint = ctx.H.escort(list_names(ctx, targets) if targets else None, where)
    elif act == "goto":
        if cl.get("cell"):
            sc_ = space_cell(ctx, cl["cell"])
            space, pos = sc_
            hint = ctx.H.goto_cell(
                cdisp(ctx, ctx.interiors.get(space) or ctx.ext_named.get(cl["cell"], (cl["cell"],))[0])
            )
            targets = []
        else:
            hint = ctx.H.goto_names(list_names(ctx, targets) if targets else None)
    elif act == "wait":
        days = None
        for c in t["guard_conds"]:
            if (
                c["k"] in ("var", "timer")
                and re.search(r"day", (c.get("name") or c.get("fn") or ""), re.IGNORECASE)
                and c.get("val") is not None
                and c["op"] in (">", ">=")
            ):
                d_ = int(c["val"]) + (1 if c["op"] == ">" else 0)
                if d_ >= 1:
                    days = d_
        hint = ctx.H.wait(days)
        if cl.get("sleep"):
            hint = ctx.H.sleep()
    else:
        hint = ctx.H.unknown(t["script"])
    o = mk_obj(
        action=act, targets=targets, requires=req, hint=hint, src="script:" + t["script"], unk=unk, any=False
    )
    if space:
        o["space"] = space
    if pos is not None and len(pos) > 0:
        o["pos"] = pos
    o["_how"] = cl["how"]
    if act == "kill" and cl.get("count", 1) > 1:
        o["count"] = cl["count"]
    if (
        act in ("kill", "activate", "equip", "goto")
        and cl.get("how") != "guard-dead"
        and len(targets) > 1
        and not t["guard_conds"] == []
        and any(
            c["k"] in ("ondeath", "onactivate", "onpcequip", "distance", "cellchanged")
            for c in t["guard_conds"]
        )
    ):
        o["any"] = True  # the same script runs on every host: whichever fires first sets the stage
    return o


# ------------------------------------------------------------------ main derivation
def setters_of(ctx, qid, n):
    return ctx.setters.get((qid, n), [])


def chain_check(ctx, t, qid, s, relaxed=False):
    """Walk the Choice chain (root parent first) with the journal state each level sees.
    Returns "unsat" | "shadowed" | "noop" | (gate score, gate label, gate-is-inherited).
    """
    chain = list(t["parents"])
    state = s
    best, inherited_only = (0, "none"), False
    for _k, inf in enumerate(chain):
        for c in inf.conds:
            if (
                c["k"] == "journal"
                and c["name"] == qid
                and c["val"] is not None
                and eval_journal(c, state, state) is False
            ):
                if relaxed:
                    continue  # parent menu that already ran (it may have set this very stage itself)
                return "unsat"
        if ctx.info_shadowed(inf, qid, state):
            return "shadowed"
        gs = window_class(inf.conds, qid, state, ctx.stage_list[qid], t["n"])
        if gs[0] > best[0]:
            best, inherited_only = gs, True
        if inf.sc:
            for q_, n_, _value, _event in M.journal_calls(inf.sc):
                if q_ == qid and n_ is not None and n_ > state:
                    state = n_
    if t["n"] <= state:
        return "noop"
    last_conds = list(t["own_conds"]) + list(t["guard_conds"])
    for c in last_conds:
        if (
            c["k"] == "journal"
            and c["name"] == qid
            and c["val"] is not None
            and eval_journal(c, state, state) is False
        ):
            return "unsat"
    if t["kind"] == "dialogue" and ctx.info_shadowed(t["info"], qid, state):
        return "shadowed"
    gs = window_class(last_conds, qid, state, ctx.stage_list[qid], t["n"])
    if gs[0] >= best[0] and gs[0] > 0:
        best, inherited_only = gs, False
    return best[0], best[1], inherited_only


REFUSE_RE = re.compile(
    r"(no\b|sorry|maybe|afraid not|i can'?t\b|i cannot|i won'?t|i refuse|i'?m no\b|never ?mind|not now|decline)",
    re.IGNORECASE,
)


FAIL_A = re.compile(
    r"\b(failed to (?!mention|tell|notice|say|warn)|have failed|has failed|i failed|expelled|expels|too late|fell in battle|i (?:was|am|have been) unable to)\b",
    re.IGNORECASE,
)
FAIL_W = re.compile(
    r"\b(refused|refuses|declined|turned me down|furious|betrayed|banished|dismissed|disgrace|decided (?:not|against)|"
    r"no time to (?:help|try)|will not (?:help|support)|won'?t (?:help|support))\b",
    re.IGNORECASE,
)
FAIL_B = re.compile(
    r"\b(?:was|is|were|are|has been|have been|had been)\s+(?:found\s+)?(?:dead|killed|slain|murdered)\b|\bdied\b|\buntimely end\b|\bmet (?:his|her|their|its) (?:end|demise)\b|\bperished\b|\bdid(?:n't| not) survive\b|\bpassed away\b",
    re.IGNORECASE,
)
KILLISH = re.compile(
    r"\b(kill\w*|slay\w*|slain|slew|assassinat\w*|murder\w*|destroy\w*|eliminat\w*|dispatch\w*|hunt\w*|execut\w*|"
    r"eradicat\w*|defeat\w*|fight\w*|duel\w*|challeng\w*|attack\w*|bount\w*|silenc\w*|bandit\w*|outlaw\w*|"
    r"necromancer\w*|witch\w*|criminal\w*|brigand\w*|raider\w*|smuggler\w*|thug\w*|cultist\w*|vampire\w*|"
    r"monster\w*|creature\w*|rid\b|deal with|take care of|get rid)",
    re.IGNORECASE,
)


def penalty_script(info):
    """INFO result script that punishes the player: faction expulsion, negative faction reputation / reputation, a
    disposition drop with Goodbye.
    """
    sc = info.sc
    if not sc:
        return False
    for e in sc.events:
        if e.cmd in ("expell", "expel"):
            return True
        if e.cmd in ("modpcfacrep", "modreputation") and e.args:
            v = num(e.args[0])
            if v is not None and v < 0:
                return True
    return is_decline(info)


def is_decline(info):
    """INFO result script that lowers disposition and says Goodbye: the PC refused / failed, nothing progresses."""
    sc = info.sc
    if not sc or "goodbye" not in sc.commands:
        return False
    for e in sc.events:
        if e.cmd == "moddisposition" and e.args:
            v = num(e.args[-1])
            if v is not None and v < 0:
                return True
    return False


def script_item_adds(t):
    """Lower-case ids of items this trigger's INFO result script / script gives to the player."""
    sc = t["info"].sc if t["kind"] == "dialogue" else t["sc"]
    out = set()
    if sc:
        for e in sc.events:
            if e.cmd == "additem" and e.ref in (None, "player") and e.args:
                out.add(e.args[0].lower())
    return out


def journal_gate_redundant(r, setters, qid=None, ctx=None):
    """Fix M: a journal gate on ANOTHER quest at a stage the player is already in is bogus when every INFO/script that sets
    this stage already required it (monotone `>=`/`>`: it is still true), or when it is a `!=` exclusion (alternative-INFO
    variant selector, not a prerequisite).
    """
    if r["op"] == "!=":
        return True
    if ctx is not None and r["op"] in (">=", ">", "==") and ctx.qgroup.get(r["id"]) == ctx.qgroup.get(qid):
        return True  # sibling id of the same quest (a variant / alternative branch of it), not a prerequisite
    if r["op"] not in (">=", ">") or not setters:
        return False
    for st in setters:
        lo, _ = bounds(st["conds"], r["id"])
        if lo is None or lo < (r["value"] if r["op"] == ">=" else r["value"] + 1):
            return False
    return True


def stage_objectives(ctx, qid, s, is_start=False):
    """Compute ranked objectives for quest qid at stage s (0 = not started)."""
    q = ctx.quests[qid]
    stage_idx = ctx.stage_list[qid]
    trigs = ctx.trig_by_quest.get(qid, [])
    cands = []
    setter_trigs = setters_of(ctx, qid, s) if s else []
    setter_topics, setter_speakers, setter_text = set(), set(), ""
    if s:
        setter_text = " ".join(
            q["stages"].get(s, {}).get("etexts", [])
        ).lower()  # English reference text (heuristics)
    for st in setter_trigs:
        if st["kind"] == "dialogue":
            i = st["info"]
            if i.spec["actor"]:
                setter_speakers.add(i.spec["actor"])
            if i.sc:
                for e in i.sc.events:
                    if e.cmd == "addtopic" and e.args:
                        setter_topics.add(e.args[0].lower())
        else:
            setter_speakers.update(st["hosts"])
    next_idxs = [k for k in stage_idx if k > s]
    reasons = ctx.reasons
    diag = {
        "higher_triggers": 0,
        "own_unsat": 0,
        "shadowed": 0,
        "weak_dropped": 0,
        "cap_dropped": 0,
        "dup_dropped": 0,
    }
    ctx.diag[(qid, "start" if is_start else s)] = diag
    for relaxed in (False, True):
        if relaxed and (cands or not diag["higher_triggers"]):
            break
        for t in trigs:
            n = t["n"]
            if n <= s:
                continue
            if not relaxed:
                diag["higher_triggers"] += 1
            res = chain_check(ctx, t, qid, s, relaxed)
            if res == "unsat":
                diag["own_unsat"] += 0 if relaxed else 1
                continue
            if res == "shadowed":
                if not relaxed:
                    reasons["shadowed"] += 1
                    diag["shadowed"] += 1
                continue
            if res == "noop":
                diag["own_unsat"] += 0 if relaxed else 1
                continue
            gscore, glabel, inherited_only = res
            if is_start and glabel == "eq":
                gscore, glabel = 0, "none"  # "Journal Q == 0" is the not-started state: no information
            if t["kind"] == "dialogue":
                o = ctx.dlg_cache.get(id(t))
                if o is None:
                    o = dlg_objective(ctx, t, qid)
                    ctx.dlg_cache[id(t)] = o
                o = json.loads(json.dumps(o))
            else:
                o = ctx.scr_cache.get(id(t))
                if o is None:
                    o = script_objective(ctx, t, qid, setter_trigs)
                    ctx.scr_cache[id(t)] = o
                o = json.loads(json.dumps(o))
            o["next"] = n
            if s and fix("M"):
                o["requires"] = [
                    r
                    for r in o["requires"]
                    if not (r["type"] == "journal" and journal_gate_redundant(r, setter_trigs, qid, ctx))
                ]
            score = float(gscore) - (60 if inherited_only else 0)
            feats = []
            if t["kind"] == "dialogue":
                i = t["info"]
                root = t["parents"][0] if t["parents"] else i
                root_en = ctx.en_topic(root.tl)
                if root.type != "greeting" and (
                    root.tl in setter_topics or re.search(r"\b%s\b" % re.escape(root_en), setter_text)
                    if len(root_en) >= 4
                    else False
                ):
                    score += 30 if root.tl in setter_topics else 12
                    feats.append("topic")
                if is_decline(i) or (
                    t["choice_texts"]
                    and REFUSE_RE.match(getattr(t["choice_texts"][-1], "en", t["choice_texts"][-1]).strip())
                ):
                    score -= 60
                    feats.append("decline")  # refusal branch: sets a stage but ends the conversation
                sp = i.spec["actor"] or (t["parents"][-1].spec["actor"] if t["parents"] else None)
                if sp and sp in setter_speakers:
                    score += 20
                    feats.append("speaker")
                if s and sp:
                    full = nm_en(ctx, sp).lower()
                    first = full.split()[0] if full else ""
                    if (len(full) >= 4 and re.search(r"\b%s\b" % re.escape(full), setter_text)) or (
                        len(first) >= 5 and re.search(r"\b%s\b" % re.escape(first), setter_text)
                    ):
                        score += 30
                        feats.append("name_in_text")
            else:
                sb = [x for x in t["started_by"] if (qid, s) in x[3]]
                if sb and s:
                    score += 40
                    feats.append("started_at_s")
                if t["hosts"] and set(t["hosts"]) & setter_speakers:
                    score += 15
                    feats.append("host_is_setter")
                if t["varidx"]:
                    score -= 20
                if s:
                    full_hosts = [nm_en(ctx, h).lower() for h in t["hosts"]]
                    if any(
                        len(h) >= 4 and re.search(r"\b%s\b" % re.escape(h), setter_text) for h in full_hosts
                    ):
                        score += 30
                        feats.append("name_in_text")
            if fix("N") and s:
                txt_n = " ".join(q["stages"].get(n, {}).get("etexts", []))
                o["_fa"] = bool(FAIL_A.search(txt_n))
                o["_fw"] = bool(FAIL_W.search(txt_n))
                o["_fb"] = bool(FAIL_B.search(txt_n))
                o["_pen"] = t["kind"] == "dialogue" and penalty_script(t["info"])
                o["_gk"] = (
                    o["action"] == "kill" and bool(o["targets"]) and set(o["targets"]) <= setter_speakers
                )
            if fix("E") and q["stages"].get(n, {}).get("no_text"):
                score -= 400
                feats.append("no_text_target")
                o["_notext"] = True  # a stage without journal entry: invisible progress, rank after real ones
            if is_start and next_idxs and n == next_idxs[0]:
                score += 300
                feats.append("first_stage")
            gap = len([k for k in next_idxs if k < n])
            if gscore > 0:
                score += {0: 60, 1: 30}.get(gap, 0) - (min(4 * (gap - 1), 60) if gap > 1 else 0)
            else:
                score += (5 if gap == 0 else 0) - min(gap, 20)
            # confidence
            if glabel in ("eq", "ge_tight", "range"):
                conf = 3
            elif glabel in ("ge_loose", "upper") or feats:
                conf = 2
            else:
                conf = 1
            if t["kind"] == "script" and o.get("_how") == "fallback" and o["action"] != "note":
                conf = 0
            elif t["kind"] == "script" and o.get("_how") == "script":
                conf = min(conf, 2)
            if t["kind"] == "dialogue" and t["choice_ambiguous"]:
                conf = min(conf, 2)
            if t["varidx"]:
                conf = min(conf, 1)
            if o["action"] in ("talk", "bring") and not o["targets"]:
                conf = min(conf, 1)
            if o["action"] in ("kill", "activate", "equip", "get", "escort") and not o["targets"]:
                conf = min(conf, 1)
            if relaxed:
                conf = min(conf, 1)
                feats.append("relaxed")
            if (
                o["targets"]
                and o["action"] in ("talk", "kill", "activate", "escort", "goto", "bring", "get")
                and not o.get("space")
                and all(
                    x in pc_spawned_ids(ctx) and x not in ctx.place and x not in ctx.holders
                    for x in o["targets"]
                )
            ):
                # only ever created next to the player by PlaceAtPC: there is no place to walk to
                nm_ = list_names(ctx, o["targets"][:2])
                o["hint"] = ctx.H.pcspawn(nm_, len(o["targets"]) != 1)
                o["action"] = "wait"
                o["targets"] = []
                o["topic"] = False
                diag["pcspawn_to_wait"] = diag.get("pcspawn_to_wait", 0) + 1
            if len(o["targets"]) > 1 and not os.environ.get("WF_KEEP_UNLOCATED", ""):
                loc_ = [x for x in o["targets"] if x in ctx.place or x in ctx.holders]
                if loc_ and len(loc_) < len(o["targets"]):
                    # aliases / debug records / script-only ids next to a placed target: nothing to point at, drop them
                    diag["unplaced_sibling_targets_dropped"] = (
                        diag.get("unplaced_sibling_targets_dropped", 0) + len(o["targets"]) - len(loc_)
                    )
                    o["targets"] = loc_
            if (
                not os.environ.get("WF_NO_DEADNOTE", "")
                and t["kind"] == "script"
                and not o["targets"]
                and not o.get("space")
                and o["action"] in ("kill", "activate", "equip", "get", "escort", "goto")
            ):
                # script that no object carries and no other script starts: dead code (cut content), nothing to point at
                # (kept as a `note`, not dropped: dropping the edge made 25 more stages unreachable in the simulation)
                diag["dead_script_to_note"] = diag.get("dead_script_to_note", 0) + 1
                o["action"] = "note"
                o["hint"] = ctx.H.nothing()
                o["_how"] = "fallback"
            if not os.environ.get("WF_NO_TALKNOTE", "") and o["action"] == "talk" and not o["targets"]:
                # "talk to a <class> about X" with no resolvable NPC: keep the hint, but it is a note, not a place to go
                o["action"] = "note"
                diag["talk_class_to_note"] = diag.get("talk_class_to_note", 0) + 1
            o["confidence"] = conf
            o["_chain"] = bool(t["parents"])
            o["_score"] = score
            o["_gate"] = glabel
            o["_feats"] = feats
            o["_adds"] = sorted(script_item_adds(t))
            cands.append(o)
    if fix("N") and s:
        # the quest is a kill assignment (so "X is dead" is success): kill-ish words in this or any earlier stage text
        kill_ctx = bool(
            KILLISH.search(
                " ".join(
                    " ".join(q["stages"][k].get("etexts", q["stages"][k]["texts"]))
                    for k in stage_idx
                    if k <= s
                )
            )
        )

        # Fix N/H/2: failure / aftermath / penalty branches rank last.  Evidence: failure words in the journal text of the
        # target stage; a penalising result script (expulsion, negative reputation, disposition drop + Goodbye); "X is
        # dead" text, or killing the giver, when another candidate (different next) talks to / escorts / brings to the
        # same NPC (i.e. the friendly path exists).
        def friendly(o, xs):
            return any(
                a is not o
                and a["next"] != o["next"]
                and a["action"] in ("talk", "bring", "escort", "goto")
                and set(a["targets"]) & set(xs)
                for a in cands
            )

        def terminal(n_):
            # off the main chain: the stage ends the quest or nothing can lead on from it
            return q["stages"].get(n_, {}).get("finished") or not any(t_["n"] > n_ for t_ in trigs)

        esc = [a for a in cands if a["action"] == "escort"]
        for o in cands:
            if o["action"] == "talk" and not o["topic"] and not o["choice"] and o["targets"] and fix("D"):
                # forced-greeting reminder ("I must be in Koal soon") of an NPC the player is escorting: the task stays the escort
                if any(e["next"] != o["next"] and set(o["targets"]) <= set(e["targets"]) for e in esc):
                    o["_score"] -= 200
                    o["_feats"] = o["_feats"] + ["escort_reminder"]
        for o in cands:
            why = None
            if (
                fix("D")
                and esc
                and terminal(o["next"])
                and (o["action"] == "kill" or any(r["type"] == "dead" for r in o["requires"]))
            ):
                xs = (
                    set(o["targets"])
                    if o["action"] == "kill"
                    else {r["id"] for r in o["requires"] if r["type"] == "dead"}
                )
                if any(e["next"] != o["next"] and xs & set(e["targets"]) for e in esc):
                    why = "kills-escortee"
            if why:
                pass
            elif o.get("_fa"):
                why = "text"
            elif not terminal(o["next"]):
                continue
            elif o.get("_fw"):
                why = "text-terminal"
            elif o.get("_pen"):
                why = "penalty"
            elif o.get("_fb") and not kill_ctx:
                xs = (
                    o["targets"]
                    if o["action"] == "kill"
                    else [r["id"] for r in o["requires"] if r["type"] == "dead"] + o["targets"]
                )
                if o["action"] != "kill" or friendly(o, xs):
                    why = "dead-text"
            if not why and o.get("_gk") and not kill_ctx and friendly(o, o["targets"]):
                why = "kills-giver"
            if not why and not kill_ctx:
                # the current stage is not a kill assignment: needing X dead while the friendly path to X exists is the failure
                dx = [r["id"] for r in o["requires"] if r["type"] == "dead"] + (
                    o["targets"] if o["action"] == "kill" else []
                )
                if (
                    dx
                    and friendly(o, dx)
                    and not any(
                        a is not o
                        and a["next"] != o["next"]
                        and a["action"] in ("talk", "bring", "escort", "goto")
                        and set(a["targets"]) & set(dx)
                        and any(r["type"] == "dead" and r["id"] in dx for r in a["requires"])
                        for a in cands
                    )
                ):
                    why = "dead-friendly"
            if why:
                o["_score"] -= 1000
                o["_feats"] = o["_feats"] + ["failure:" + why]
                o["failure"] = True
    # an objective that needs item X which another candidate hands over (AddItem in that INFO/script): the provider
    # must come first.  Only for items that exist nowhere in the world (a placed copy would already be a target).
    for a in cands:
        for r in a["requires"]:
            if r["type"] != "item":
                continue
            if r["id"] in ctx.place or r["id"] in ctx.holders:
                continue
            for b in cands:
                if (
                    b is a
                    or b["action"] == "get"
                    or r["id"] not in b["_adds"]
                    or r["id"] in a["_adds"]
                    or any(x["type"] == "dead" for x in b["requires"])
                ):
                    continue
                b["_score"] = max(b["_score"], a["_score"] + 1)
                b["_feats"] = b["_feats"] + ["item_source"]
                b["confidence"] = max(b["confidence"], min(a["confidence"], 3))
    # sibling alternatives (same speaker+topic): the conversation that goes further ranks higher
    sib = defaultdict(list)
    for o in cands:
        sib[(o["action"], tuple(sorted(o["targets"])), o["topic"])].append(o)
    for lst in sib.values():
        for r, o in enumerate(sorted({x["next"] for x in lst})):
            for x in lst:
                if x["next"] == o:
                    x["_score"] += 3 * r
    # merge duplicates (same action/targets/topic/choice/space): keep best score
    cands.sort(key=lambda o: -o["_score"])
    merged, seen = [], {}
    for o in cands:
        key = (
            o["action"],
            tuple(sorted(o["targets"])),
            o["topic"],
            o.get("_choice_key", o["choice"]),
            o["space"],
            o["next"],
        )
        key1 = (
            o["action"],
            tuple(sorted(o["targets"])),
            o["topic"],
            o.get("_choice_key", o["choice"]),
            o["space"],
        )
        if key in seen:
            # The same objective reached through several INFOs (e.g. a faction-member variant and a generic variant
            # of one reply): each suffices alone, so a `stat` gate (faction/rank/skill) is only real if every one has it.
            # Fix M: INFO variants (plain or choice children) that lead to the same next index are first-match alternatives, so
            # any one of them suffices: only requirements common to ALL of them (stat, item, dead, journal) are real.
            if fix("M"):
                seen[key]["requires"] = merge_requires(seen[key]["requires"], o["requires"])
            else:
                both_plain = not seen[key].get("_chain") and not o.get("_chain")
                seen[key]["requires"] = [
                    r
                    for r in seen[key]["requires"]
                    if (r["type"] == "journal" and r.get("op") != "==")
                    or r in o["requires"]
                    or (r["type"] in ("item", "dead") and not both_plain)
                ]
            seen[key]["_alts"] = seen[key].get("_alts", 0) + 1
            o["_dup"] = True
            continue
        if seen.get(key1, 0) >= 2:
            diag["dup_dropped"] += 1
            o["_dup"] = True
            continue
        seen[key] = o
        seen[key1] = seen.get(key1, 0) + 1
        merged.append(o)
    # drop weak ungated alternatives when decent ones exist
    strong = [o for o in merged if o["confidence"] >= 2]
    if len(strong) >= 1:
        weak = [o for o in merged if o["confidence"] < 2]
        merged = strong + weak[:2]
        if fix("N"):
            merged.sort(
                key=lambda o: (bool(o.get("failure")), bool(o.get("_notext")))
            )  # stable: failure / no-journal-text targets last
    diag["cap_dropped"] = max(0, len(merged) - CAP)
    kept = add_kill_prereqs(ctx, merged[:CAP]) if fix("G") else merged[:CAP]
    kept_ids = {id(o) for o in kept}
    diag["dropped_edges"] = [
        [o["next"], o["confidence"], [r for r in o["requires"] if r["type"] == "journal"]]
        for o in cands
        if id(o) not in kept_ids
    ]
    return kept


def merge_requires(a, b):
    """Weakest common requirement set of two alternatives that lead to the same place (item/dead/gold: lower count;
    journal `>=`/`>`: lower value, `<`/`<=`: higher value; anything else must be identical).  Fix K: item requirements that
    only one side has, when the other side has item requirements too, are interchangeable ("any soul gem"): one item
    requirement `{id = first, ids = {all ids, first-seen first}}`.
    """
    out, used_b = [], set()
    pend_a = []
    for r in a:
        hit = False
        for k, c in enumerate(b):
            if r == c:
                out.append(r)
                used_b.add(k)
                hit = True
                break
            if r["type"] != c["type"]:
                continue
            if r["type"] == "item" and (
                r.get("id") in (c.get("ids") or [c.get("id")])
                or c.get("id") in (r.get("ids") or [r.get("id")])
            ):
                m = dict(r, count=min(r.get("count", 1), c.get("count", 1)))
                ids = list(dict.fromkeys((r.get("ids") or [r["id"]]) + (c.get("ids") or [c["id"]])))
                if len(ids) > 1 and fix("K"):
                    m["ids"] = ids
                out.append(m)
                used_b.add(k)
                hit = True
                break
            if r.get("id") != c.get("id"):
                continue
            if r["type"] in ("item", "dead", "gold") and "count" in r and "count" in c:
                out.append(dict(r, count=min(r["count"], c["count"])))
                used_b.add(k)
                hit = True
                break
            if r["type"] == "journal" and r["op"] == c["op"]:
                lo = r["op"] in (">=", ">")
                if lo or r["op"] in ("<", "<="):
                    out.append(dict(r, value=(min if lo else max)(r["value"], c["value"])))
                    used_b.add(k)
                    hit = True
                    break
        if not hit and r["type"] == "item":
            pend_a.append(r)
    pend_b = [c for k, c in enumerate(b) if k not in used_b and c["type"] == "item"]
    if fix("K") and pend_a and pend_b:
        ids = list(
            dict.fromkeys(
                [x for r in pend_a for x in (r.get("ids") or [r["id"]])]
                + [x for c in pend_b for x in (c.get("ids") or [c["id"]])]
            )
        )
        out.append(
            {
                "type": "item",
                "id": ids[0],
                "ids": ids,
                "count": min(r.get("count", 1) for r in pend_a + pend_b),
            }
        )
    return out


def giver_chains(ctx, by_topic):
    """Fix B: derive "previous quest of this giver done" from the giver's hub topics (Orders / duties / jobs / ...).
    In such a topic the INFOs are listed newest-quest first, each gated by `Journal <previous quest> >= n`, and the INFO
    that offers quest Q sits right AFTER the INFO that is gated by Q.  So prereq(Q) = the gate of the INFO listed after the
    one gated by Q (none for the last, ungated INFO).  Returns {quest: [(actor_or_faction, [journal req, ...], topic)]}.
    """
    out = defaultdict(list)
    HUBS = {
        "orders",
        "duties",
        "jobs",
        "job",
        "chores",
        "errands",
        "business",
        "work",
        "tasks",
        "assignments",
        "favors",
        "favor",
        "contracts",
        "missions",
        "commissions",
        "bounties",
        "any work",
        "work available",
        "my duties",
        "my orders",
    }
    for gk, lst in by_topic.items():
        if gk not in HUBS and not (HUBS & ctx.en_topics_of.get(gk, set())):
            continue
        groups = defaultdict(list)
        for i in lst:
            if any(c["k"] == "function" and c["fn"] == "Choice" for c in i.conds):
                continue
            key = (i.spec["actor"], i.spec["faction"], i.spec["cls"], i.spec["cell"])
            groups[key].append(i)
        for key, infos_ in groups.items():
            chain = []  # steps: [gate variants (engine order), text key]; INFOs with the same reply text are variants
            for i in infos_:
                gates = tuple(
                    sorted(
                        {
                            (c["name"], c["op"], int(c["val"]))
                            for c in i.conds
                            if c["k"] == "journal" and c["op"] in (">=", ">") and c["val"] is not None
                        }
                    )
                )
                tk = i.text[:40].lower()
                if chain and (chain[-1][1] == tk or gates in chain[-1][0]):
                    if gates not in chain[-1][0]:
                        chain[-1][0].append(gates)
                    continue
                chain.append([[gates], tk])
            if len({n_ for vs_, _ in chain for g in vs_ for n_, _, _ in g}) < 4:
                continue  # not an ordered chain
            who = key[0] or key[1]
            for k in range(1, len(chain)):
                prev_quests = {
                    n_ for n_, _, _ in chain[k - 1][0][0]
                }  # primary variant only (the others are alternatives)
                nxt = chain[k][0][0]  # primary (first) variant of the step that offers it
                reqs = [{"type": "journal", "id": n_, "op": op, "value": v} for n_, op, v in nxt]
                for n_ in sorted(prev_quests):
                    if n_ in ctx.quests:
                        out[n_].append((who, reqs, gk))
    return out


def pure_start_gates(ctx):
    """Fix B (second source): the INFO variant that starts quest Q for the first time (own-quest window `Q < 1` / `Q == 0`)
    carries the real "previous quest done" gates (`R >= n`); retry variants (after a declined attempt) carry others, which
    the alternative-merge rightly drops.  Adds (speaker, [gate...], topic) entries to ctx.chains.
    """

    def fam(i):
        return (re.match(r"[a-z]+", i) or [""])[0]

    for qid, trigs in ctx.trig_by_quest.items():
        if qid in ctx.chains:
            continue  # the hub-topic chain is the better source
        first = ctx.stage_list[qid][0]
        variants = []
        for t in trigs:
            if t["kind"] != "dialogue" or t["n"] != first or t["parents"]:
                continue
            _lo, hi = bounds(t["own_conds"], qid)
            if hi is None or hi > 0:
                continue
            who = t["info"].spec["actor"]
            if not who:
                continue
            reqs = [
                {"type": "journal", "id": c["name"], "op": c["op"], "value": int(c["val"])}
                for c in t["own_conds"]
                if c["k"] == "journal"
                and c["name"] != qid
                and c["op"] in (">=", ">")
                and c["val"] is not None
                and c["name"] in ctx.quests
                and fam(c["name"]) == fam(qid)
            ]
            variants.append((who, reqs, t["info"].topic))
        for who in dict.fromkeys(v[0] for v in variants):
            vs = [v for v in variants if v[0] == who]
            common = [r for r in vs[0][1] if all(r in v[1] for v in vs[1:])]
            reqs = common if len(vs) > 1 else vs[0][1]  # OR-variants without a common gate: no gate
            if reqs:
                ctx.chains.setdefault(qid, []).append((who, reqs, vs[0][2]))


def add_kill_prereqs(ctx, objs):
    """Fix G: an objective that requires `dead X` (talk to the giver once X is dead) gets an explicit `kill X` objective
    ranked directly BEFORE it, with prereq_of = 1-based index of the dependent objective in the final list.  The `dead`
    require stays on the dependent objective.
    """
    out = []
    for o in objs:
        kills = []
        if o["action"] not in ("kill",) and not o.get("failure") and not (o.get("_notext") and len(objs) > 1):
            for r in o["requires"]:
                x = r["id"] if r["type"] == "dead" else None
                if (
                    not x
                    or x in o["targets"]
                    or x not in ctx.objs
                    or not (x in ctx.place or x in ctx.holders)
                ):
                    continue
                if any(k["targets"] == [x] for k in kills):
                    continue
                k = mk_obj(
                    action="kill",
                    targets=[x],
                    hint=ctx.H.kill(nm(ctx, x), r.get("count", 1)),
                    confidence=max(o["confidence"], 2),
                    src="prereq:dead",
                    unk=0,
                )
                if r.get("count", 1) > 1:
                    k["count"] = r["count"]
                k.update({"_score": o["_score"] + 0.5, "_gate": "prereq", "_feats": ["prereq"], "_adds": []})
                kills.append(k)
        out += kills
        for k in kills:
            k["prereq_of"] = len(out) + 1
        out.append(o)
    return out


def apply_chain_gate(ctx, qid, objs):
    """Fix B: add the giver-chain journal gate to the start objectives that talk to that giver (or a member of its faction)."""
    if not fix("B"):
        return
    for who, reqs, _topic in ctx.chains.get(qid, []):
        for o in objs:
            if o["action"] not in ("talk", "bring"):
                continue
            # Hub ordering is heuristic. Do not replace a direct TR journal
            # condition (especially an exact branch) with a guessed threshold.
            if ctx.quests[qid]["mainland"] and any(r["type"] == "journal" for r in o["requires"]):
                continue
            ids = set(o["targets"])
            ok = who in ids or any(
                lc((ctx.objs.get(x) or {}).get("faction")) == who for x in ids if x in ctx.objs
            )
            if not ok:
                continue
            for r in reqs:
                if (
                    r["id"] == qid
                    or ctx.qgroup.get(r["id"]) == ctx.qgroup.get(qid)
                    or any(
                        x["type"] == "journal"
                        and x["id"] == r["id"]
                        and x["op"] == r["op"]
                        and x["value"] >= r["value"]
                        for x in o["requires"]
                    )
                ):
                    continue
                o["requires"] = [
                    x for x in o["requires"] if not (x["type"] == "journal" and x["id"] == r["id"])
                ] + [dict(r)]
                o["_chain_gate"] = True


def filter_objs(objs, keep):
    """Keep the objectives for which keep(o) holds; explicit prerequisite objectives (prereq_of) survive with their parent and
    prereq_of is renumbered.
    """
    kept = [i for i, o in enumerate(objs) if "prereq_of" not in o and keep(o)]
    kept += [i for i, o in enumerate(objs) if "prereq_of" in o and (o["prereq_of"] - 1) in kept]
    kept.sort()
    remap = {old: new + 1 for new, old in enumerate(kept)}
    out = []
    for i in kept:
        o = objs[i]
        if "prereq_of" in o:
            o = dict(o, prereq_of=remap[o["prereq_of"] - 1])
        out.append(o)
    return out


def apply_moves(ctx, qid, s, objs):
    """Item 6: movable NPCs. Look into the scripts run by the INFOs that set stage s."""
    if not s:
        return
    moves = {}
    for st in setters_of(ctx, qid, s):
        srcs = []
        sc = st["info"].sc if st["kind"] == "dialogue" else st["sc"]
        if sc:
            srcs.append(sc)
            for e in sc.events:
                if e.cmd == "startscript" and e.args and lc(e.args[0]) in ctx.parsed:
                    srcs.append(ctx.parsed[lc(e.args[0])])
        for sc in srcs:
            for e in sc.events:
                if not e.ref or e.ref == "player":
                    continue
                a = e.args
                try:
                    if e.cmd == "positioncell" and len(a) >= 3:
                        cell = a[4] if len(a) >= 5 else ""
                        sp = space_cell(ctx, cell)[0] if cell else "@ext"
                        # PositionCell accepts a region display name for exterior moves.
                        if ctx.quests[qid]["mainland"] and sp not in ctx.interiors and sp in ctx.region_names:
                            sp = "@ext"
                        moves[e.ref] = (sp, [float(a[0]), float(a[1]), float(a[2])])
                    elif e.cmd == "aitravel" and len(a) >= 3:
                        pl = ctx.place.get(e.ref)
                        if pl:
                            moves.setdefault(e.ref, (pl[0][0], [float(a[0]), float(a[1]), float(a[2])]))
                except ValueError:
                    pass
    if not moves:
        return
    for o in objs:
        if (
            len(o["targets"]) == 1
            and o["action"] in ("talk", "bring", "kill", "activate", "goto")
            and o["targets"][0] in moves
            and not o["space"]
        ):
            sp, pos = moves[o["targets"][0]]
            o["space"] = sp
            o["pos"] = pos
            o["_moved"] = True


# ------------------------------------------------------------------ overrides
def load_overrides():
    if not os.path.exists(OVERRIDES):
        return {}

    class Strict(yaml.SafeLoader):
        pass

    def no_dups(loader, node, deep=False):
        seen = set()
        for k, _ in node.value:
            key = loader.construct_object(k, deep=deep)
            if key in seen:
                raise SystemExit("overrides: duplicate key %r (the later block would silently win)" % (key,))
            seen.add(key)
        return yaml.SafeLoader.construct_mapping(loader, node, deep)

    Strict.add_constructor(yaml.resolver.BaseResolver.DEFAULT_MAPPING_TAG, no_dups)
    d = yaml.load(open(OVERRIDES), Loader=Strict) or {}
    groups = d.pop("_vote_groups", None) or []
    out = {str(k).lower(): v for k, v in d.items()}
    # additional per-quest-line files: overrides/quests.d/*.yaml (same format; a quest+stage may be defined only once)
    import glob

    for path in sorted(glob.glob(os.path.join(ROOT, "overrides", "quests.d", "*.yaml"))):
        extra = yaml.load(open(path), Loader=Strict) or {}
        groups += extra.pop("_vote_groups", None) or []
        for k, v in extra.items():
            q = str(k).lower()
            dst = out.setdefault(q, {})
            for st, body in (v or {}).items():
                if st in dst:
                    raise SystemExit(
                        "overrides: %s stage %r defined twice (%s)" % (q, st, os.path.basename(path))
                    )
                dst[st] = body
    for g in groups:
        expand_vote_group(out, g)
    return out


def expand_vote_group(out, g):
    """Council-vote quest lines (Hortator of a Great House): several journal quests, one per councillor, that all
    have to reach a "voted" stage before the final talk.  For every voted stage of every member the objectives are the
    councillors still to persuade (one `talk`/`kill` each, hidden at run time by `journal <quest> < 1` once that
    councillor's own quest is running, and by the previous tier's votes), then the final step gated by all votes.

    g = { id, why, tiers: [[member, ...], ...], final: {...objective, quest?}, book_stages: [{quest, stage}] }
    member = { quest, npc, topic?, action?, voted: [stages], hint, optional?, kill? }
    """
    why = g["why"]
    tiers = g["tiers"]

    def done(m):
        return {"type": "journal", "id": m["quest"], "op": ">=", "value": min(m["voted"])}

    def member_obj(m, prev):
        o = {
            "next": False,
            "action": m.get("action", "talk"),
            "targets": [m["npc"]],
            "topic": m.get("topic", False),
            "hint": m["hint"],
            "confidence": 2,
            "requires": [{"type": "journal", "id": m["quest"], "op": "<", "value": 1}]
            + [done(x) for x in prev],
        }
        return o

    def objectives(exclude):
        objs, prev = [], []
        for tier in tiers:
            for m in tier:
                if m is not exclude:
                    objs.append(member_obj(m, prev))
            prev = prev + [m for m in tier if not m.get("optional")]
        fin = dict(g["final"])
        fin.setdefault("next", False)
        fin.setdefault("confidence", 2)
        fin["requires"] = [done(x) for x in prev if x is not exclude]
        objs.append(fin)
        return objs

    def put(q, st, objs):
        slot = out.setdefault(q, {})
        if st in slot or str(st) in slot:
            raise SystemExit("vote group %s: %s/%s already has an explicit override" % (g["id"], q, st))
        slot[st] = {"why": why, "replace": json.loads(json.dumps(objs))}

    for tier in tiers:
        for m in tier:
            for st in m["voted"]:
                put(m["quest"], st, objectives(m))
    for b in g.get("book_stages", []):
        put(b["quest"], b["stage"], objectives(None))


def apply_override(ctx, qid, key, objs, report):
    ov = ctx.overrides.get(qid)
    if not ov:
        return objs
    spec = ov.get(key)
    if spec is None and isinstance(key, int):
        spec = ov.get(str(key))
    if not spec:
        return objs
    if not spec.get("why"):
        raise SystemExit("override %s/%s lacks why:" % (qid, key))
    if "if_unplaced" in spec:
        actor = spec["if_unplaced"].lower()
        if actor not in ctx.objs:
            raise SystemExit("unknown if_unplaced actor %r" % actor)
        if actor in ctx.place:
            return objs
    ctx.cur_override = "%s/%s" % (qid, key)
    for raw_match in spec.get("suppress") or []:
        m = tr_obj(ctx, raw_match, "suppress %s" % ctx.cur_override)
        before = len(objs)
        objs = [o for o in objs if not all(o.get(k) == v for k, v in m.items())]
        if before == len(objs):
            report.append("override %s/%s: suppress %r matched nothing" % (qid, key, m))
    if "replace" in spec:
        objs = [fill_override(ctx, o) for o in spec["replace"] or []]
    for o in spec.get("append") or []:
        objs.append(fill_override(ctx, o))
    for o in objs:
        o.setdefault("src", "override") if o.get("_ovr") else None
    return objs


def load_hint_table(locale_):
    """overrides/hints_<locale>.yaml: { <English override hint>: <hint in that language> } (not used for English)."""
    path = os.path.join(ROOT, "overrides", "hints_%s.yaml" % locale_)
    if locale_ == "en" or not os.path.exists(path):
        return {}
    return yaml.safe_load(open(path, encoding="utf-8")) or {}


def compose_hint(ctx, d):
    """Fallback for an override hint without a translation: build the sentence from the objective's structure."""
    H, a, tg = ctx.H, d["action"], d["targets"]
    names = list_names(ctx, tg) if tg else None
    items = [r["id"] for r in d.get("requires", []) if r.get("type") == "item"]

    def destination():
        return cell_name(ctx, d["space"]) if d.get("space") else ""

    render = {
        "bring": lambda: H.bring(
            list_names(ctx, items) if items else "?", names or "?", d["topic"], d["choice"]
        ),
        "talk": lambda: H.talk(names or H.spec_npc(), d["topic"], d["choice"]),
        "kill": lambda: H.kill(names, d.get("count", 1)),
        "activate": lambda: H.activate(names),
        "equip": lambda: H.equip(names),
        "get": lambda: H.get(names or "?"),
        "escort": lambda: H.escort(names, destination()),
        "goto": lambda: H.goto_cell(destination()) if d.get("space") and not tg else H.goto_names(names),
        "wait": lambda: H.wait(None),
    }
    return render.get(a, H.note)()


MEMBER_RE = re.compile(r"^Member of (.+?)(?:, rank (.+?)( or higher)?)?$")


def tr_stat(ctx, text, where):
    """English `stat` requirement text of an override -> active language (table first, then the Member-of pattern)."""
    if ctx.H.locale == "en":
        return text
    tbl = ctx.hint_table
    if tbl.get(text):
        return tbl[text]
    m = MEMBER_RE.match(text)
    if m and ctx.en_factions:
        f = ctx.en_factions.get(m.group(1).lower())
        if f:
            act = ctx.fac_by_id.get(lc(f["id"]))
            rank = None
            if m.group(2):
                ri = next(
                    (k for k, r in enumerate(f["ranks"]) if r["name"].lower() == m.group(2).lower()), None
                )
                if ri is not None and act and ri < len(act["ranks"]):
                    rank = act["ranks"][ri]["name"]
            if act and (rank is not None or not m.group(2)):
                t = ctx.H.member_of(act["name"] or act["id"], rank)
                if m.group(2) and not m.group(3):
                    t = t.removesuffix(ctx.H.higher)
                return t
    ctx.untranslated_hints.append((where, text))
    return text


def tr_obj(ctx, o, where):
    """Translate the English strings of an override objective (topic, choice, space, hint) into the active language."""
    lm = ctx.lm
    d = dict(o)
    topic_en = d.get("topic") if isinstance(d.get("topic"), str) else None
    if isinstance(d.get("topic"), str):
        d["topic"] = lm.topic(d["topic"], where)
    if isinstance(d.get("choice"), str):
        d["choice"] = lm.choice(d["choice"], topic_en, where)
    if isinstance(d.get("space"), str):
        d["space"] = lm.space(d["space"], where)
    if d.get("requires"):
        d["requires"] = [
            dict(r, text=tr_stat(ctx, r["text"], where))
            if r.get("type") == "stat" and isinstance(r.get("text"), str)
            else r
            for r in d["requires"]
        ]
    return d


def fill_override(ctx, o):
    d = mk_obj(confidence=3, src="override")
    d.update(o)
    en_hint = d.get("hint", "")
    where = "%s %s" % (ctx.cur_override, en_hint[:40])
    d = tr_obj(ctx, d, where)
    if ctx.H.locale != "en":
        tbl = ctx.hint_table
        if tbl.get(en_hint):
            d["hint"] = tbl[en_hint]
        else:
            d["hint"] = compose_hint(ctx, d)
            ctx.untranslated_hints.append((ctx.cur_override, en_hint))
    d["targets"] = [lc(t) for t in d["targets"]]
    for t in d["targets"]:
        if t not in ctx.objs:
            raise SystemExit("override target %r is not a known object id" % t)
    for gate in ("if_item", "unless_item", "delivered_to"):
        if gate in d and d[gate] not in ctx.objs:
            raise SystemExit("unknown %s in %s: %s" % (gate, where, d[gate]))
    if "delivered_to" in d and "unless_item" not in d:
        raise SystemExit("delivered_to needs unless_item in %s" % where)
    d["_ovr"] = True
    d["_score"] = 1e6
    return d


# ------------------------------------------------------------------ main
def main():
    t0 = time.time()
    ctx = Ctx()
    W = load_world()
    ctx.objs, ctx.place, ctx.interiors, ctx.ext_named, ctx.holders = (
        W["objs"],
        W["place"],
        W["interiors"],
        W["ext_named"],
        W["holders"],
    )
    ctx.spk_cache, ctx.dlg_cache, ctx.scr_cache = {}, {}, {}
    ctx.reasons = Counter()
    ctx.diag = {}
    ctx.H = HT.get(locale())
    ctx.hint_table = load_hint_table(ctx.H.locale)
    ctx.untranslated_hints = []
    ctx.cur_override = "?"
    ctx.lm = LMAP.LocaleMap()
    ctx.mapped_cells = {key.lower(): name for key, name in ctx.lm.m.get("cells", {}).items()}
    ctx.cel, ctx.typed = W.get("cel", {}), W.get("typed", {})
    for k_ in ("CLAS", "RACE", "REGN"):
        ctx.typed.setdefault(k_, {})
    ctx.region_names = set(ctx.typed["REGN"]) | {lc(n) for n in ctx.typed["REGN"].values()}
    ctx.gmst = (
        json.load(open(os.path.join(RAW, "gmst.json"), encoding="utf-8"))
        if os.path.exists(os.path.join(RAW, "gmst.json"))
        else {}
    )
    ctx.names_en = None
    ctx.en_topic_map = {}
    if has_ref():
        ctx.names_en = {
            lc(o["id"]): o["name"]
            for o in json.load(open(os.path.join(RAW_EN, "objects.json"), encoding="utf-8"))
            if o.get("name") and not o.get("deleted")
        }
        for en_, act_ in ctx.lm.m["topics"].items():
            ctx.en_topic_map.setdefault(act_.lower(), en_)
    ctx.en_topic = lambda tl: ctx.en_topic_map.get(tl, tl)
    ctx.en_topics_of = defaultdict(
        set
    )  # active topic (lower) -> every English topic name (lower) mapped onto it
    for en_, act_ in ctx.lm.m["topics"].items() if has_ref() else ():
        ctx.en_topics_of[act_.lower()].add(en_)
    fac = json.load(open(os.path.join(RAW, "factions.json")))
    ctx.fac_by_id = {lc(f["id"]): f for f in fac}
    ctx.en_factions = {}
    if has_ref():
        ctx.en_factions = {
            (f["name"] or f["id"]).lower(): f
            for f in json.load(open(os.path.join(RAW_EN, "factions.json"), encoding="utf-8"))
        }
    ctx.faction_names = {lc(f["id"]): f["name"] or f["id"] for f in fac}
    ctx.faction_ranks = {lc(f["id"]): [r["name"] for r in f["ranks"]] for f in fac}
    ctx.space_of = lambda cell: space_cell(ctx, cell)[0] if cell else "@ext"
    ctx.quests = load_journal()
    groups, qgroup = make_groups(ctx.quests)
    ctx.qgroup = qgroup
    infos, by_topic = load_dialogue()
    scripts = json.load(open(os.path.join(RAW, "scripts.json")))
    trig, tstats, parsed, _hosts, _started = build_triggers(infos, by_topic, scripts, ctx.objs, ctx.place)
    ctx.parsed = parsed
    ctx.by_topic = by_topic
    ctx.chains = {}
    print("triggers:", dict(tstats), "in %.1fs" % (time.time() - t0))
    ctx.trig_by_quest = defaultdict(list)
    ctx.setters = defaultdict(list)
    unknown_quest_triggers = Counter()
    nonexistent = Counter()
    no_text = set()
    for t in trig:
        if t["quest"] not in ctx.quests:
            unknown_quest_triggers[t["quest"]] += 1
            continue
        if t["n"] not in ctx.quests[t["quest"]]["stages"]:
            nonexistent[(t["quest"], t["n"])] += 1  # Journal to a stage without an entry
            if not fix("E") or not isinstance(t["n"], int) or t["n"] <= 0:
                continue
            # Fix E/F: keep it as a stage without journal text (flag no_text) so it gets objectives and can be overridden;
            # the runtime resolves a current index without an entry to the highest defined stage <= index (see contract)
            ctx.quests[t["quest"]]["stages"][t["n"]] = {
                "finished": False,
                "restart": False,
                "texts": [],
                "src": [],
                "no_text": True,
            }
            no_text.add((t["quest"], t["n"]))
        # tamrielrus 2026-11-22 has two extra writes in the old Aurelia script.
        # Preserve the textless index above for saves that reach it, but never
        # recommend her death or the obsolete detour to Dondril as objectives.
        if (
            ctx.H.locale == "ru"
            and t["quest"] == "tr_m3_fg_oe_ghosts"
            and t["id"] == "script:tr_m3_oe_fg_q_aureliascr"
            and t["n"] in (50, 55)
        ):
            continue
        ctx.trig_by_quest[t["quest"]].append(t)
        ctx.setters[(t["quest"], t["n"])].append(t)
    ctx.stage_list = {qid: sorted(q["stages"]) for qid, q in ctx.quests.items()}
    ctx.chains = giver_chains(
        ctx, by_topic
    )  # always computed (validator metric); applied to starts only with fix B
    pure_start_gates(ctx)
    ctx.overrides = load_overrides()

    # shadow check (first-match) -------------------------------------------------
    shadow_cache = {}

    def shadow_cands(i):
        key = i.id
        if key in shadow_cache:
            return shadow_cache[key]
        tconds = list(i.conds)
        out = []
        has_choice = any(c["k"] == "function" and c["fn"] == "Choice" for c in tconds)
        for e in by_topic[i.gkey]:
            if e.order >= i.order:
                break
            if not spec_covers(e.spec, i.spec):
                continue
            e_has_choice = any(c["k"] == "function" and c["fn"] == "Choice" for c in e.conds)
            if has_choice and not e_has_choice:
                continue
            jc, ok = [], True
            for c in e.conds:
                if c["k"] == "journal":
                    jc.append(c)
                elif not implied(c, tconds, {}):
                    ok = False
                    break
            if ok:
                out.append((e, jc))
        shadow_cache[key] = out
        return out

    def info_shadowed(i, qid, s):
        cs = shadow_cands(i)
        if not cs:
            return False
        names = {c["name"] for e, jc in cs for c in jc}
        bn = {}
        for nme in names:
            bn[nme] = (s, s) if nme == qid else bounds(i.conds, nme)
        for _e, jc in cs:
            if all(eval_journal(c, *bn[c["name"]]) is True for c in jc):
                return True
        return False

    ctx.info_shadowed = info_shadowed

    if os.environ.get("WF_DEBUG", ""):  # developer hook: run a script with ctx/trig in scope, then stop
        exec(open(os.environ["WF_DEBUG"]).read())
        return
    # objectives ------------------------------------------------------------------
    out_q: dict[str, OutputQuest] = {}
    report_msgs = []
    stats = Counter()
    pre = {}  # generator output BEFORE overrides (oracle input: tools/oracle.py)
    for qid, q in ctx.quests.items():
        stages_out = {}
        for s in ctx.stage_list[qid]:
            sd = q["stages"][s]
            has_setter = bool(ctx.setters.get((qid, s)))
            objs = stage_objectives(ctx, qid, s)
            apply_moves(ctx, qid, s, objs)
            if sd["finished"]:

                def keep(o, quest=q):
                    if o["confidence"] < 3:
                        return False
                    # Fix I: a finished stage has nothing left to do unless a trigger takes it back to an unfinished stage
                    # (a restart); an objective that only leads to another finished stage is aftermath chatter
                    return not fix("I") or bool(
                        o["next"] and not quest["stages"].get(o["next"], {}).get("finished", True)
                    )

                # A completed quest can still receive a follow-up journal entry.
                # Preserve the edge in the diagnostic graph without suggesting
                # a finished quest as an objective in the player UI.
                for o in objs:
                    if "prereq_of" not in o and not keep(o) and o.get("next"):
                        ctx.diag[qid, s]["dropped_edges"].append(
                            [o["next"], o["confidence"], [r for r in o["requires"] if r["type"] == "journal"]]
                        )
                objs = filter_objs(objs, keep)
            pre.setdefault(qid, {})[str(s)] = json.loads(json.dumps(objs))
            objs = apply_override(ctx, qid, s, objs, report_msgs)
            stages_out[s] = {"finished": sd["finished"], "objectives": objs, "unreachable": not has_setter}
            if sd.get("no_text"):
                stages_out[s]["no_text"] = True
            if not has_setter:
                stats["stages_unreachable"] += 1
        st0 = stage_objectives(ctx, qid, 0, is_start=True)
        apply_chain_gate(ctx, qid, st0)
        apply_moves(ctx, qid, 0, st0)
        pre.setdefault(qid, {})["start"] = json.loads(json.dumps(st0))
        st0 = apply_override(ctx, qid, "start", st0, report_msgs)
        out_q[qid] = {"stages": stages_out, "start": {"finished": False, "objectives": st0}}
    # gold is not an item to fetch: `{type="gold", count=N}` (never has a location; the runtime must not add a "Get Gold" step)
    ngold = 0
    for qd in out_q.values():
        for st_ in list(qd["stages"].values()) + [qd["start"]]:
            for o_ in st_["objectives"]:
                for r_ in o_["requires"]:
                    if r_.get("type") == "item" and str(r_.get("id", "")).lower().startswith("gold_"):
                        r_["type"] = "gold"
                        r_["count"] = r_.get("count", 1)
                        r_.pop("id", None)
                        ngold += 1
    ctx.out_q = out_q

    # emit ------------------------------------------------------------------------
    write_packs(OUT, groups, out_q)
    unobtainable_groups = []
    idx = ["-- GENERATED by tools/build_quests.py. Do not edit.", "return {", "  groups = {"]
    for key, g in sorted(groups.items()):
        # unobtainable: no INFO and no script anywhere sets any stage of any id of the group (cut content, stubs, test quests)
        unob = all(not ctx.trig_by_quest.get(i, []) for i in g["ids"]) and not any(
            ov for i in g["ids"] for ov in [ctx.overrides.get(i)] if ov and any(str(k) == "start" for k in ov)
        )
        # Since TR 26.08 the dialogue survives but the quest giver was removed.
        # Check placement so an older load order can still expose the quest.
        if "tr_m3_oe_wherehorsegone" in g["ids"] and "tr_m3_hormidac farralie" not in ctx.place:
            unob = True
        if unob:
            unobtainable_groups.append(key)
        idx.append(
            "    [%s] = { name = %s, ids = %s, file = %s, hidden = %s%s },"
            % (
                lua_str(key),
                lua_str(g["name"]),
                lua_val(g["ids"]),
                lua_str(g["file"]),
                lua_val(g["hidden"]),
                (", unobtainable = true" if unob else "")
                + (", mainland = true" if ctx.quests[g["ids"][0]]["mainland"] else ""),
            )
        )
    idx.append("  },")
    idx.append("  quest_group = {")
    for qid, key in sorted(qgroup.items()):
        idx.append("    [%s] = %s," % (lua_str(qid), lua_str(key)))
    idx.append("  },")
    idx.append("}")
    open(os.path.join(OUT, "quests_index.lua"), "w", encoding="utf-8").write("\n".join(idx) + "\n")

    # needed ids + reports ------------------------------------------------------------
    needed = set()
    for qd in out_q.values():
        allst = list(qd["stages"].values()) + [qd["start"]]
        for st in allst:
            for o in st["objectives"]:
                needed.update(lc(x) for x in o["targets"])
                for r in o["requires"]:
                    if r["type"] in ("item", "dead"):
                        needed.add(lc(r["id"]))
    open(os.path.join(CACHE, "needed_ids.txt"), "w").write("\n".join(sorted(needed)) + "\n")
    os.makedirs(REPORTS, exist_ok=True)
    os.makedirs(CACHE, exist_ok=True)

    def clean(o):
        return {
            k: v
            for k, v in o.items()
            if not k.startswith("_")
            or k in ("_score", "_gate", "_feats", "_how", "_trunc", "_moved", "_alts")
        }

    dump = {
        "groups": groups,
        "quest_group": qgroup,
        "quests": {
            qid: {
                "id": ctx.quests[qid]["id"],
                "name": ctx.quests[qid]["name"],
                "stages": {
                    str(n): {
                        "finished": st["finished"],
                        "unreachable": st["unreachable"],
                        "no_text": bool(st.get("no_text")),
                        "text": " | ".join(ctx.quests[qid]["stages"][n]["texts"]),
                        "etext": " | ".join(
                            ctx.quests[qid]["stages"][n].get("etexts", ctx.quests[qid]["stages"][n]["texts"])
                        ),
                        "objectives": [clean(o) for o in st["objectives"]],
                    }
                    for n, st in qd["stages"].items()
                },
                "start": {"objectives": [clean(o) for o in qd["start"]["objectives"]]},
            }
            for qid, qd in out_q.items()
        },
        "diag": {"%s|%s" % k: v for k, v in ctx.diag.items()},
        "triggers": [
            {
                "id": t["id"],
                "quest": t["quest"],
                "n": t["n"],
                "kind": t["kind"],
                "conds": [
                    {k: v for k, v in c.items() if k in ("k", "name", "fn", "op", "val", "inh")}
                    for c in t["conds"]
                    if c["k"] == "journal"
                ],
            }
            for t in trig
            if t["quest"] in ctx.quests
        ],
        "trigger_stats": dict(tstats),
        "reasons": dict(ctx.reasons),
        "messages": report_msgs,
        "unknown_quest_triggers": dict(unknown_quest_triggers),
        "nonexistent_stage_setters": ["%s:%s" % k for k in nonexistent],
    }
    json.dump(dump, open(os.path.join(CACHE, "quest_objectives.json"), "w"))
    json.dump(
        {q: [[w, r, t] for w, r, t in v] for q, v in ctx.chains.items()},
        open(os.path.join(CACHE, "giver_chains.json"), "w"),
    )
    json.dump(
        {q: {k: [clean(o) for o in v] for k, v in d_.items()} for q, d_ in pre.items()},
        open(os.path.join(CACHE, "quest_objectives_pre.json"), "w"),
    )
    # item classification
    item_ids = set()
    for qd in out_q.values():
        for st in list(qd["stages"].values()) + [qd["start"]]:
            for o in st["objectives"]:
                for r in o["requires"]:
                    if r["type"] == "item":
                        item_ids.add(lc(r["id"]))
    script_added = set()
    texts = [i.d["result_script"] for i in infos if i.d.get("result_script")] + [s["text"] for s in scripts]
    big = "\n".join(texts).lower()
    for iid in item_ids:
        if re.search(r"(additem|placeitem|placeatpc|placeatme)[\s,]+\"?%s\"?[\s,]" % re.escape(iid), big):
            script_added.add(iid)
    cls = {}
    for iid in sorted(item_ids):
        if iid in ctx.place:
            c = "placed"
        elif iid in ctx.holders:
            c = "held"
        elif iid in script_added:
            c = "script-added"
        else:
            c = "not-locatable"
        if iid in script_added and c in ("placed", "held"):
            c += "+script"
        cls[iid] = c
    json.dump(cls, open(os.path.join(CACHE, "quest_item_class.json"), "w"), indent=1)
    # localisation report: override strings that could not be translated (fail loudly), fuzzy matches, untranslated hints
    lines = ["locale: %s" % ctx.H.locale]
    probs = sorted(set(ctx.lm.problems))
    lines += ["PROBLEM: " + x for x in probs] + ["fuzzy: " + x for x in sorted(set(ctx.lm.fuzzy))]
    untr = sorted(set(ctx.untranslated_hints))
    lines += ["UNTRANSLATED override hint (%s): %s" % (w, h) for w, h in untr]
    n_ovr_hints = len(
        {
            h
            for q in ctx.overrides.values()
            for st in q.values()
            if isinstance(st, dict)
            for k in ("replace", "append")
            for o in (st.get(k) or [])
            for h in [o.get("hint")]
            if h
        }
    )
    lines.append(
        "distinct override hints (explicit replace/append, vote groups excluded): %d; hints without a translation: %d (composed from structure)"
        % (n_ovr_hints, len({h for w, h in untr}))
    )
    open(os.path.join(REPORTS, "locale_report.txt"), "w", encoding="utf-8").write("\n".join(lines) + "\n")
    print(
        "localisation: %d problems, %d fuzzy, %d untranslated hints (build/reports/locale_report.txt)"
        % (len(probs), len(set(ctx.lm.fuzzy)), len({h for w, h in untr}))
    )
    if probs:
        for x in probs:
            print("  PROBLEM:", x)
        raise SystemExit(
            "override strings without a counterpart in the active language (see above): fix the mapping (overrides/locale_manual_<locale>.yaml) or the override text"
        )
    print(
        "nonexistent-stage setters dropped:",
        len(nonexistent),
        "unknown-quest triggers:",
        len(unknown_quest_triggers),
    )
    print(
        "quests:",
        len(out_q),
        "groups:",
        len(groups),
        "needed ids:",
        len(needed),
        "items:",
        Counter(cls.values()),
        "reasons:",
        dict(ctx.reasons),
        "msgs:",
        len(report_msgs),
        "in %.1fs" % (time.time() - t0),
    )
    for m in report_msgs:
        print("  ", m)


if __name__ == "__main__":
    main()
