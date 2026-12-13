# /// script
# requires-python = ">=3.11"
# dependencies = ["pyyaml", "typing-extensions; python_version < '3.12'"]
# ///
"""Wayfinder quest generator.  Run:  uv run tools/build_quests.py.

Reads build/raw/*.json (+ overrides/quests.yaml) and writes
  mod/scripts/wayfinder/data/quests_index.lua, data/<locale>/quests/<pack>.lua and data/rules/<pack>.lua
  build/cache/<locale>/needed_ids.txt, build/reports/quests_build.json (+ .md),
  build/cache/quest_objectives.json (for validation)
"""

from __future__ import annotations

import json
import math
import os
import re
import time
from collections import Counter, defaultdict
from functools import cache
from pathlib import Path
from typing import TYPE_CHECKING, Any, Literal, TypedDict

import hints
import locale_map
import mwscript
import yaml
from console import report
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

if TYPE_CHECKING:
    from collections.abc import Callable, Iterable, Sequence

ESCORT_ARGS = 5
CELL_ESCORT_ARGS = 6
XYZ_ARGS = 3
NEARBY_RADIUS = 9000
JOURNAL_ARGS = 2
MIN_MATCH_LENGTH = 4
MIN_FIRST_NAME = 5
MAX_ALTERNATIVES = 2
STRONG_CONFIDENCE = 2
MIN_CHAIN_LENGTH = 4
CELL_ARG_COUNT = 5
EXACT_CONFIDENCE = 3

OVERRIDES = ROOT / "overrides" / "quests.yaml"
CAP = 6
MAX_TARGETS = 40


Record = dict[str, Any]


class OutputStage(TypedDict):
    """Fields emitted for one journal stage."""

    finished: bool
    objectives: list[Record]


class OutputQuest(TypedDict):
    """Start state and numbered stages of a generated quest."""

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
    language: hints.En | hints.Ru
    hint_table: dict[str, str]
    untranslated_hints: list[tuple[str, str]]
    cur_override: str
    lm: locale_map.LocaleMap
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
    space_of: Callable[[str | None], str]
    quests: dict[str, Record]
    qgroup: dict[str, str]
    parsed: dict[str, mwscript.Script]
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


def fix(name: str) -> bool:
    """Check whether a named ranking adjustment is enabled."""
    return name not in DISABLED


# ------------------------------------------------------------------ names / hints
def nm(ctx: Ctx, i: str) -> str:
    """Resolve an object ID to its display name."""
    o = ctx.objs.get(lc(i))
    if o is not None and o.get("name"):
        return str(o["name"])
    return i


def nm_en(ctx: Ctx, i: str) -> str:
    """English display name (reference data) of a record id: used by the text heuristics only."""
    n = ctx.names_en.get(lc(i)) if (ctx.names_en is not None and ctx.names_en) else None
    return n or nm(ctx, i)


def cdisp(ctx: Ctx, esm_name: str) -> str:
    """Display name (active language) of a cell: the translated name from <esm>.cel when there is one."""
    if not esm_name:
        return esm_name
    return ctx.cel.get(esm_name.lower(), esm_name)


def cell_name(ctx: Ctx, space: str) -> str:
    """Look up a cell label in the active language."""
    if space == "@ext":
        return ctx.language.VVARDENFELL
    return cdisp(ctx, ctx.interiors.get(space, space))


def list_names(ctx: Ctx, ids: Sequence[str], limit: int = 3) -> str:
    """Format a localized list of target names."""
    cnt = Counter()
    order = []
    for i in ids:
        n = nm(ctx, i)
        if n not in cnt:
            order.append(n)
        cnt[n] += 1
    return ctx.language.list_names([(x, cnt[x]) for x in order], limit)


# ------------------------------------------------------------------ speaker resolution
def _matches_speaker(o: Record, spec: Record) -> bool:
    if spec["faction"] and lc(o.get("faction")) != spec["faction"]:
        return False
    if spec["faction_none"] and o.get("faction"):
        return False
    if (spec["cls"] and lc(o.get("class")) != spec["cls"]) or (
        spec["race"] and lc(o.get("race")) != spec["race"]
    ):
        return False
    if spec["sex"] and (("female" if o.get("female") else "male") != spec["sex"]):
        return False
    return not (
        spec["rank"] != -1 and spec["faction"] and (o.get("rank") is None or o["rank"] < spec["rank"])
    )


def resolve_speaker(ctx: Ctx, spec: Record) -> tuple[list[str], bool, bool]:
    """Find speakers matching a dialogue filter and report truncation."""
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
        res = ([str(spec["actor"])], False, False)
    elif not any([spec["race"], spec["cls"], spec["faction"], spec["cell"], spec["faction_none"]]):
        res = (list[str](), True, False)
    else:
        ids: list[str] = []
        for k, o in ctx.objs.items():
            if o["type"] != "NPC_" or k not in ctx.place:
                continue
            if not _matches_speaker(o, spec):
                continue
            if (
                k in spec["not_id"]
                or lc(o.get("faction")) in spec["not_faction"]
                or lc(o.get("class")) in spec["not_class"]
                or lc(o.get("race")) in spec["not_race"]
            ):
                continue
            if (spec["cell"] and not any(p[4] == spec["cell"] for p in ctx.place[k])) or (
                spec["not_cell"] and all(p[4] in spec["not_cell"] for p in ctx.place[k])
            ):
                continue
            ids.append(k)
        trunc = len(ids) > MAX_TARGETS
        if trunc:
            ids = ids[:MAX_TARGETS]
        res = (ids, True, trunc)
    ctx.spk_cache[key] = res
    return res


def spec_desc(ctx: Ctx, spec: Record) -> str:
    """Describe a speaker using the available dialogue constraints."""
    language = ctx.language
    if spec["faction"]:
        return language.spec_member(ctx.faction_names.get(spec["faction"], spec["faction"]))
    if spec["cls"]:
        return language.spec_class(spec["cls"], ctx.typed["CLAS"].get(spec["cls"], spec["cls"].title()))
    if spec["cell"]:
        # Some INFOs still mention an empty English cell in a translated master.
        key = spec["cell"]
        name = ctx.mapped_cells.get(key) or ctx.interiors.get(key, key.title())
        return language.spec_cell(key, cdisp(ctx, name))
    if spec["race"]:
        return language.spec_race(spec["race"], ctx.typed["RACE"].get(spec["race"], spec["race"].title()))
    return language.spec_npc()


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


def func_label(fn: str, ctx: Ctx | None = None) -> str:
    """Label a script function or player stat."""
    if ctx is not None and ctx.language.locale != "en":
        if fn in PC_GMST and (ctx.gmst.get(PC_GMST[fn], "")):
            return ctx.gmst[PC_GMST[fn]]
        if fn in ctx.language.stats:
            return ctx.language.stats[fn]
    if fn in PC_NAMES:
        return PC_NAMES[fn]
    s = fn.removeprefix("PC")
    return re.sub(r"(?<=[a-z])(?=[A-Z])", " ", s)


def _faction_requirement(ctx: Ctx, spec: Record | None, req: list[Record]) -> None:
    if spec is not None and spec["pc_faction"]:
        fn = ctx.faction_names.get(spec["pc_faction"], spec["pc_faction"])
        rank = None
        if spec["pc_rank"] > 0:
            rn = ctx.faction_ranks.get(spec["pc_faction"], [])
            rank = rn[spec["pc_rank"]] if spec["pc_rank"] < len(rn) else spec["pc_rank"]
        req.append({"type": "stat", "text": ctx.language.member_of(fn, rank)})


def _stat_requirement(ctx: Ctx, c: Record, seen: set[tuple[Any, ...]], req: list[Record]) -> int:
    fn = c.get("fn") or ""
    if fn.startswith("PC") and c["val"] is not None and c["op"] in (">=", ">", "=="):
        t = ctx.language.stat(func_label(fn, ctx), c["op"], c["val"])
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
        return 1
    return 0


def _journal_requirement(c: Record, qid: str, seen: set[tuple[Any, ...]], req: list[Record]) -> None:
    if c["name"] == qid or c["val"] is None:
        return
    key = ("journal", c["name"], c["op"], c["val"])
    if key in seen:
        return
    seen.add(key)
    req.append({"type": "journal", "id": c["name"], "op": c["op"], "value": int(c["val"])})


def build_requires(
    ctx: Ctx, conds: list[Record], qid: str, spec: Record | None, exclude: Sequence[str] = ()
) -> tuple[list[Record], int]:
    """Translate trigger conditions into objective prerequisites."""
    req, seen, unk = [], set(), 0
    for c in conds:
        if c.get("act"):
            continue
        k = c["k"]
        if k == "journal":
            _journal_requirement(c, qid, seen, req)
        elif k in ("item", "dead"):
            cnt = min_count(c)
            if cnt in (None, 0) or c["name"] in exclude:
                continue
            key = (k, c["name"])
            if key in seen:
                continue
            seen.add(key)
            req.append({"type": k, "id": c["name"], "count": cnt})
        elif k == "function":
            unk += _stat_requirement(ctx, c, seen, req)
        elif k in ("global", "local", "not_local") or (k == "var" and c.get("src") == "script"):
            unk += 1
    _faction_requirement(ctx, spec, req)
    return req, unk


@cache
def pc_spawned_ids() -> set[str]:
    """Ids that scripts/dialogue create with PlaceAtPC (they appear next to the player)."""
    pat = re.compile(r'placeatpc[\s,]+(?:"([^"]+)"|([^"\s,]+))', re.IGNORECASE)
    spawned: set[str] = set()
    for f in ("scripts.json", "dialogue.json"):
        for x in json.loads((RAW / f).read_text(encoding="utf-8")):
            for m in pat.finditer(x.get("result_script") or x.get("text") or ""):
                spawned.add((m.group(1) or m.group(2)).lower())
    return spawned


# ------------------------------------------------------------------ script classification
def find_dest(ctx: Ctx, cmds_sources: list[mwscript.Script], who: set[str]) -> tuple[str, list[float]] | None:
    """Find escort/follow/travel destination for NPC ids `who` in a list of Script objects."""
    for sc in cmds_sources:
        for e in sc.events:
            if e.cmd in ("aiescort", "aiescortcell", "aifollow", "aifollowcell", "aitravel") and (
                e.ref is None or e.ref in who
            ):
                a = e.args
                try:
                    if e.cmd in ("aiescort", "aifollow") and len(a) >= ESCORT_ARGS:
                        return ctx.space_of(None), [float(a[2]), float(a[3]), float(a[4])]
                    if e.cmd in ("aiescortcell", "aifollowcell") and len(a) >= CELL_ESCORT_ARGS:
                        return ctx.space_of(a[1]), [float(a[3]), float(a[4]), float(a[5])]
                    if e.cmd == "aitravel" and len(a) >= XYZ_ARGS:
                        return ctx.space_of(None), [float(a[0]), float(a[1]), float(a[2])]
                except ValueError:
                    pass
    return None


def escort_arrival(ctx: Ctx, sc: mwscript.Script, hosts: list[str]) -> str | None:
    """Find the destination object in an escort script.

    Name (lower) of the object an escorted NPC must reach, from the arrival guard `GetDistance "<object>"
    < n` of its own
    script; None when the script is not an escort script (host not an NPC, or no AI-package test).
    """
    if not any((ctx.objs.get(h) or {}).get("type") == "NPC_" for h in hosts):
        return None
    if not (sc.commands & {"getcurrentaipackage", "getaipackagedone", "aifollow", "aiescort", "ondeath"}):
        return None
    for g in guard_conds_all(sc):
        if g["k"] == "distance" and g["op"] in ("<", "<=") and g.get("args"):
            a = lc(str(g["args"][0]))
            if a and a != "player" and (a in ctx.place):
                return a
    return None


def _guard_actions(t: Record, hosts: list[str]) -> list[tuple[int, str, Record]]:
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
            if cnt not in (None, 0) and c["name"]:
                found.append((1, "kill", {"targets": [c["name"]], "count": cnt}))
        elif k == "onactivate" and positive(c):
            found.append(
                (2, "activate", {"targets": [c["ref"]] if c.get("ref") and c["ref"] != "player" else hosts})
            )
        elif k == "onpcequip" and positive(c):
            found.append((3, "equip", {"targets": hosts}))
        elif k == "item" and c.get("ref") in (None, "player"):
            cnt = min_count(c)
            if cnt not in (None, 0) and c["name"]:
                found.append((4, "get", {"targets": [c["name"]], "count": cnt}))
        else:
            _movement_guard(c, hosts, found)
    return found


def _movement_guard(c: Record, hosts: list[str], found: list[tuple[int, str, Record]]) -> None:
    k = c["k"]
    if k in ("aipackagedone", "aipackage"):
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


def _script_action(sc: mwscript.Script, hosts: list[str]) -> Record:
    cmds = sc.commands
    refs = sorted({e.ref for e in sc.events if e.ref is not None and e.ref != "player"})
    if "ondeath" in cmds and hosts:
        return {"action": "kill", "targets": hosts, "count": 1, "how": "script"}
    if "getdeadcount" in cmds:
        ids = [
            c["name"]
            for c in guard_conds_all(sc)
            if c["k"] == "dead" and c["name"] and min_count(c) not in (None, 0)
        ]
        if ids:
            return {"action": "kill", "targets": ids[:6], "count": 1, "how": "script"}
    if "onactivate" in cmds and hosts:
        return {"action": "activate", "targets": hosts, "how": "script"}
    if "onpcequip" in cmds and hosts:
        return {"action": "equip", "targets": hosts, "how": "script"}
    if ("getaipackagedone" in cmds or "getcurrentaipackage" in cmds) and (hosts or refs):
        return {"action": "escort", "targets": hosts or refs, "how": "script"}
    return _travel_action(cmds, hosts)


def _travel_action(cmds: set[str], hosts: list[str]) -> Record:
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


def classify_script(ctx: Ctx, t: Record) -> Record:
    """Return dict(action, targets, count, space, pos, conf_cap, how) for a script trigger."""
    sc, hosts = t["sc"], t["hosts"][:12]
    found = _guard_actions(t, hosts)
    if found:
        found.sort(key=lambda x: x[0])
        _, act, d = found[0]
        d = dict(d, action=act, how="guard")
        if fix("D") and act in ("goto", "wait") and hosts:
            arr = escort_arrival(ctx, sc, hosts)
            if arr is not None:
                # Fix D: an NPC script that follows the player (AI package) and tests GetDistance to a
                # named object is an
                # escort script; its reminder/timer events are the same escort, destination = that object
                return {"action": "escort", "targets": hosts, "dest_obj": arr, "how": "guard"}
        return d
    return _script_action(sc, hosts)


def guard_conds_all(sc: mwscript.Script) -> list[Record]:
    """Collect conditions guarding events throughout a script."""
    out = []
    for e in sc.events:
        out += guard_conds(e.guards)
    return out


# ------------------------------------------------------------------ objective building
def mk_obj(**kw: object) -> Record:
    """Create an objective with the standard fields."""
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


def _removed_items(i: Info) -> set[str]:
    removed = set()
    if i.sc:
        for e in i.sc.events:
            if e.cmd == "removeitem" and (e.ref in (None, "player")) and e.args and e.args[0].lower():
                removed.add(e.args[0].lower())
    return removed


def dlg_objective(ctx: Ctx, t: Record, qid: str) -> Record:
    """Derive a candidate objective from a dialogue trigger."""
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
    removed = _removed_items(i)
    conds = [c for c in t["conds"] if c.get("src") != "script" or c["k"] != "var"]
    req, unk = build_requires(ctx, conds, qid, spec)
    items = [r["id"] for r in req if r["type"] == "item"]
    bring = [x for x in items if x in removed]
    action = "bring" if bring else "talk"
    who = list_names(ctx, ids) if ids else spec_desc(ctx, spec)
    if any_ and len(ids) > 1:
        who = spec_desc(ctx, spec) if not spec["actor"] else who
        who = ctx.language.nearest(who)
    if root.type == "persuasion":
        hint = ctx.language.persuade(who, root.topic)
    elif action == "bring":
        hint = ctx.language.bring(list_names(ctx, bring), who, topic, choice)
    else:
        hint = ctx.language.talk(who, topic, choice)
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


def space_cell(ctx: Ctx, cellname: str) -> tuple[str, list[float] | None]:
    """Resolve a cell to a space key and optional exterior coordinates."""
    if not cellname:
        return "@ext", None
    cl = cellname.lower()
    if cl in ctx.interiors:
        return cl, None
    if cl in ctx.ext_named:
        _nmx, (gx, gy) = ctx.ext_named[cl]
        return "@ext", [(gx + 0.5) * 8192.0, (gy + 0.5) * 8192.0, 0.0]
    return cl, None


def nearest_ext_name(ctx: Ctx, pos: Sequence[float]) -> str | None:
    """Find the named exterior cell nearest a position."""
    best, bd = None, 9e9
    for nmx, (gx, gy) in ctx.ext_named.values():
        d = math.hypot((gx + 0.5) * 8192 - pos[0], (gy + 0.5) * 8192 - pos[1])
        if d < bd:
            best, bd = nmx, d
    return best if bd < NEARBY_RADIUS else None


def _escort_hint(
    ctx: Ctx, t: Record, qid: str, setters: list[Record], cl: Record
) -> tuple[str | Literal[False], list[float] | None, str]:
    targets = list(dict.fromkeys(cl.get("targets") or []))
    space: str | Literal[False] = False
    pos: list[float] | None = None
    srcs = (
        [t["sc"]]
        + [(x["info"].sc if x["kind"] == "dialogue" else x["sc"]) for x in setters]
        + [x["info"].sc for x in ctx.trig_by_quest.get(qid, []) if x["kind"] == "dialogue" and x["info"].sc]
    )
    srcs = [x for x in srcs if x]
    sib_cells = []
    for e in t["sc"].events:
        if (
            e.cmd == "journal"
            and len(e.args) >= JOURNAL_ARGS
            and e.args[0] == qid
            and num(e.args[1]) == t["n"]
        ):
            sib_cells += [c["name"] for c in guard_conds(e.guards) if c["k"] == "pccell" and c["name"]]
    dest = find_dest(ctx, srcs, set(targets))
    if cl.get("dest_obj"):
        pl = ctx.place[cl["dest_obj"]][0]
        sib_cells = []
        dest = (str(pl[0]), [float(pl[1]), float(pl[2]), float(pl[3])])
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
        where = cdisp(ctx, near) if (near is not None and near) else ""
    hint = ctx.language.escort(list_names(ctx, targets) if targets else None, where)
    return space, pos, hint


def _set_script_targets(
    o: Record, cl: Record, t: Record, space: str | Literal[False], pos: list[float] | None
) -> None:
    act, targets = o["action"], o["targets"]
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
        and t["guard_conds"] != []
        and any(
            c["k"] in ("ondeath", "onactivate", "onpcequip", "distance", "cellchanged")
            for c in t["guard_conds"]
        )
    ):
        o["any"] = True  # the same script runs on every host: whichever fires first sets the stage


def _wait_hint(ctx: Ctx, t: Record, cl: Record) -> str:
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
    hint = ctx.language.wait(days)
    if cl.get("sleep"):
        hint = ctx.language.sleep()
    return hint


def script_objective(ctx: Ctx, t: Record, qid: str, setters: list[Record]) -> Record:
    """Infer a candidate objective from script events."""
    cl = classify_script(ctx, t)
    act = cl["action"]
    targets = list(dict.fromkeys(cl.get("targets") or []))
    conds = [
        dict(c, act=True) if c["k"] in ("item", "dead") and act in ("get", "kill") else c
        for c in t["guard_conds"]
    ]
    req, unk = build_requires(ctx, conds, qid, None)
    space, pos, hint = False, None, ""
    if act == "kill":
        cnt = cl.get("count", 1)
        hint = ctx.language.kill(list_names(ctx, targets) if targets else None, cnt)
    elif act == "activate":
        hint = ctx.language.activate(list_names(ctx, targets) if targets else None)
    elif act == "equip":
        hint = ctx.language.equip(list_names(ctx, targets) if targets else None)
    elif act == "get":
        hint = ctx.language.get(list_names(ctx, targets))
    elif act == "escort":
        space, pos, hint = _escort_hint(ctx, t, qid, setters, cl)
    elif act == "goto":
        if cl.get("cell"):
            sc_ = space_cell(ctx, cl["cell"])
            space, pos = sc_
            hint = ctx.language.goto_cell(
                cdisp(ctx, ctx.interiors.get(space) or ctx.ext_named.get(cl["cell"], (cl["cell"],))[0])
            )
            targets = []
        else:
            hint = ctx.language.goto_names(list_names(ctx, targets) if targets else None)
    elif act == "wait":
        hint = _wait_hint(ctx, t, cl)
    else:
        hint = ctx.language.unknown(t["script"])
    o = mk_obj(
        action=act, targets=targets, requires=req, hint=hint, src="script:" + t["script"], unk=unk, any=False
    )
    _set_script_targets(o, cl, t, space, pos)
    return o


# ------------------------------------------------------------------ main derivation
def setters_of(ctx: Ctx, qid: str, n: int) -> list[Record]:
    """Look up triggers that set a particular journal index."""
    return ctx.setters.get((qid, n), [])


def _advance_state(inf: Info, qid: str, state: int) -> int:
    if inf.sc:
        for q_, n_, _value, _event in mwscript.journal_calls(inf.sc):
            if q_ == qid and n_ is not None and n_ > state:
                state = n_
    return state


def _journal_conflict(conds: list[Record], qid: str, state: int) -> bool:
    return any(
        c["k"] == "journal"
        and c["name"] == qid
        and c["val"] is not None
        and eval_journal(c, state, state) is False
        for c in conds
    )


def chain_check(
    ctx: Ctx, t: Record, qid: str, s: int, *, relaxed: bool = False
) -> tuple[float, str, bool] | Literal["unsat", "noop", "shadowed"]:
    """Evaluate each choice against its journal state.

    Returns "unsat" | "shadowed" | "noop" | (gate score, gate label, gate-is-inherited).
    """
    chain = list(t["parents"])
    state = s
    best, inherited_only = (0, "none"), False
    for _k, inf in enumerate(chain):
        if not relaxed and _journal_conflict(inf.conds, qid, state):
            return "unsat"
        if ctx.info_shadowed(inf, qid, state):
            return "shadowed"
        gs = window_class(inf.conds, qid, state, ctx.stage_list[qid], t["n"])
        if gs[0] > best[0]:
            best, inherited_only = gs, True
        state = _advance_state(inf, qid, state)
    if t["n"] <= state:
        return "noop"
    last_conds = list(t["own_conds"]) + list(t["guard_conds"])
    if _journal_conflict(last_conds, qid, state):
        return "unsat"
    if t["kind"] == "dialogue" and ctx.info_shadowed(t["info"], qid, state):
        return "shadowed"
    gs = window_class(last_conds, qid, state, ctx.stage_list[qid], t["n"])
    if gs[0] >= best[0] and gs[0] > 0:
        best, inherited_only = gs, False
    return best[0], best[1], inherited_only


REFUSE_RE = re.compile(
    (
        r"(no\b|sorry|maybe|afraid not|i can'?t\b|i cannot|i won'?t|i refuse|i'?m no\b|"
        r"never ?mind|not now|decline)"
    ),
    re.IGNORECASE,
)


FAIL_A = re.compile(
    (
        r"\b(failed to (?!mention|tell|notice|say|warn)|have failed|has failed|i failed|"
        r"expelled|expels|too late|fell in battle|i (?:was|am|have been) unable to)\b"
    ),
    re.IGNORECASE,
)
FAIL_W = re.compile(
    r"\b(refused|refuses|declined|turned me down|furious|betrayed|banished|dismissed|"
    r"disgrace|decided (?:not|against)|"
    r"no time to (?:help|try)|will not (?:help|support)|won'?t (?:help|support))\b",
    re.IGNORECASE,
)
FAIL_B = re.compile(
    (
        r"\b(?:was|is|were|are|has been|have been|had been)\s+(?:found\s+)?(?:dead|"
        r"killed|slain|murdered)\b|\bdied\b|\buntimely end\b|\bmet (?:his|her|their|its) "
        r"(?:end|demise)\b|\bperished\b|\bdid(?:n't| not) survive\b|\bpassed away\b"
    ),
    re.IGNORECASE,
)
KILLISH = re.compile(
    r"\b(kill\w*|slay\w*|slain|slew|assassinat\w*|murder\w*|destroy\w*|eliminat\w*|dispatch\w*|hunt\w*|execut\w*|"
    r"eradicat\w*|defeat\w*|fight\w*|duel\w*|challeng\w*|attack\w*|bount\w*|silenc\w*|bandit\w*|outlaw\w*|"
    r"necromancer\w*|witch\w*|criminal\w*|brigand\w*|raider\w*|smuggler\w*|thug\w*|cultist\w*|vampire\w*|"
    r"monster\w*|creature\w*|rid\b|deal with|take care of|get rid)",
    re.IGNORECASE,
)


def penalty_script(info: Info) -> bool:
    """Detect punitive dialogue outcomes.

    INFO result script that punishes the player: faction expulsion, negative faction reputation /
    reputation, a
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


def is_decline(info: Info) -> bool:
    """Detect rejected offers that lower disposition and end the conversation."""
    sc = info.sc
    if not sc or "goodbye" not in sc.commands:
        return False
    for e in sc.events:
        if e.cmd == "moddisposition" and e.args:
            v = num(e.args[-1])
            if v is not None and v < 0:
                return True
    return False


def script_item_adds(t: Record) -> set[str]:
    """Lower-case ids of items this trigger's INFO result script / script gives to the player."""
    sc = t["info"].sc if t["kind"] == "dialogue" else t["sc"]
    out: set[str] = set()
    if sc:
        for e in sc.events:
            if e.cmd == "additem" and e.ref in (None, "player") and e.args:
                out.add(e.args[0].lower())
    return out


def journal_gate_redundant(
    r: Record, setters: list[Record], qid: str | None = None, ctx: Ctx | None = None
) -> bool:
    """Discard journal gates implied by an earlier stage.

    Fix M: a journal gate on ANOTHER quest at a stage the player is already in is bogus when every
    INFO/script that sets
    this stage already required it (monotone `>=`/`>`: it is still true), or when it is a `!=` exclusion
    (alternative-INFO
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


class StageRanker:
    """Rank possible next objectives using journal, dialogue and script evidence."""

    def __init__(self, ctx: Ctx, qid: str, s: int, *, is_start: bool) -> None:
        """Collect ranking inputs and diagnostics for one journal state."""
        self.ctx = ctx
        self.qid = qid
        self.s = s
        self.is_start = is_start
        self.q = self.ctx.quests[self.qid]
        self.stage_idx = self.ctx.stage_list[self.qid]
        self.trigs = self.ctx.trig_by_quest.get(self.qid, [])
        self.cands = []
        self.setter_trigs = setters_of(self.ctx, self.qid, self.s) if self.s else []
        self.setter_topics, self.setter_speakers, self.setter_text = set(), set(), ""
        if self.s:
            self.setter_text = " ".join(
                self.q["stages"].get(self.s, {}).get("etexts", [])
            ).lower()  # English reference text (heuristics)
        for st in self.setter_trigs:
            if st["kind"] == "dialogue":
                i = st["info"]
                if i.spec["actor"]:
                    self.setter_speakers.add(i.spec["actor"])
                if i.sc:
                    for e in i.sc.events:
                        if e.cmd == "addtopic" and e.args:
                            self.setter_topics.add(e.args[0].lower())
            else:
                self.setter_speakers.update(st["hosts"])
        self.next_idxs = [k for k in self.stage_idx if k > self.s]
        self.reasons = self.ctx.reasons
        self.diag: Record = {
            "higher_triggers": 0,
            "own_unsat": 0,
            "shadowed": 0,
            "weak_dropped": 0,
            "cap_dropped": 0,
            "dup_dropped": 0,
        }
        self.ctx.diag[(self.qid, "start" if self.is_start else self.s)] = self.diag

    def _template(self, t: Record) -> Record:
        if t["kind"] == "dialogue":
            o = self.ctx.dlg_cache.get(id(t))
            if o is None:
                o = dlg_objective(self.ctx, t, self.qid)
                self.ctx.dlg_cache[id(t)] = o
            o = json.loads(json.dumps(o))
        else:
            o = self.ctx.scr_cache.get(id(t))
            if o is None:
                o = script_objective(self.ctx, t, self.qid, self.setter_trigs)
                self.ctx.scr_cache[id(t)] = o
            o = json.loads(json.dumps(o))
        return o

    def _dialogue_score(self, t: Record, feats: list[str]) -> int:
        score = 0
        i = t["info"]
        root = t["parents"][0] if t["parents"] else i
        root_en = self.ctx.en_topic(root.tl)
        if root.type != "greeting" and (
            root.tl in self.setter_topics or re.search(rf"\b{re.escape(root_en)}\b", self.setter_text)
            if len(root_en) >= MIN_MATCH_LENGTH
            else False
        ):
            score += 30 if root.tl in self.setter_topics else 12
            feats.append("topic")
        if is_decline(i) or (
            t["choice_texts"]
            and REFUSE_RE.match(getattr(t["choice_texts"][-1], "en", t["choice_texts"][-1]).strip())
        ):
            score -= 60
            feats.append("decline")  # refusal branch: sets a stage but ends the conversation
        sp = i.spec["actor"] or (t["parents"][-1].spec["actor"] if t["parents"] else None)
        if sp and sp in self.setter_speakers:
            score += 20
            feats.append("speaker")
        if self.s and sp:
            full = nm_en(self.ctx, sp).lower()
            first = full.split()[0] if full else ""
            if (len(full) >= MIN_MATCH_LENGTH and re.search(rf"\b{re.escape(full)}\b", self.setter_text)) or (
                len(first) >= MIN_FIRST_NAME and re.search(rf"\b{re.escape(first)}\b", self.setter_text)
            ):
                score += 30
                feats.append("name_in_text")
        return score

    def _script_score(self, t: Record, feats: list[str]) -> int:
        score = 0
        sb = [x for x in t["started_by"] if (self.qid, self.s) in x[3]]
        if sb and self.s:
            score += 40
            feats.append("started_at_s")
        if t["hosts"] and set(t["hosts"]) & self.setter_speakers:
            score += 15
            feats.append("host_is_setter")
        if t["varidx"]:
            score -= 20
        if self.s:
            full_hosts = [nm_en(self.ctx, h).lower() for h in t["hosts"]]
            if any(
                len(h) >= MIN_MATCH_LENGTH and re.search(rf"\b{re.escape(h)}\b", self.setter_text)
                for h in full_hosts
            ):
                score += 30
                feats.append("name_in_text")
        return score

    def _stage_score(self, t: Record, o: Record, gscore: float, feats: list[str]) -> int:
        n = t["n"]
        score = 0
        if fix("N") and self.s:
            txt_n = " ".join(self.q["stages"].get(n, {}).get("etexts", []))
            o["_fa"] = bool(FAIL_A.search(txt_n))
            o["_fw"] = bool(FAIL_W.search(txt_n))
            o["_fb"] = bool(FAIL_B.search(txt_n))
            o["_pen"] = t["kind"] == "dialogue" and penalty_script(t["info"])
            o["_gk"] = (
                o["action"] == "kill" and bool(o["targets"]) and set(o["targets"]) <= self.setter_speakers
            )
        if fix("E") and self.q["stages"].get(n, {}).get("no_text"):
            score -= 400
            feats.append("no_text_target")
            o["_notext"] = True  # a stage without journal entry: invisible progress, rank after real ones
        if self.is_start and self.next_idxs and n == self.next_idxs[0]:
            score += 300
            feats.append("first_stage")
        gap = len([k for k in self.next_idxs if k < n])
        if gscore > 0:
            score += {0: 60, 1: 30}.get(gap, 0) - (min(4 * (gap - 1), 60) if gap > 1 else 0)
        else:
            score += (5 if gap == 0 else 0) - min(gap, 20)
        return score

    def _confidence(self, t: Record, o: Record, glabel: str, feats: list[str]) -> int:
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
        return conf

    def _locate(self, t: Record, o: Record) -> None:
        if (
            o["targets"]
            and o["action"] in ("talk", "kill", "activate", "escort", "goto", "bring", "get")
            and not o.get("space")
            and all(
                x in pc_spawned_ids() and x not in self.ctx.place and x not in self.ctx.holders
                for x in o["targets"]
            )
        ):
            # only ever created next to the player by PlaceAtPC: there is no place to walk to
            nm_ = list_names(self.ctx, o["targets"][:2])
            o["hint"] = self.ctx.language.pcspawn(nm_, plural=len(o["targets"]) != 1)
            o["action"] = "wait"
            o["targets"] = []
            o["topic"] = False
            self.diag["pcspawn_to_wait"] = self.diag.get("pcspawn_to_wait", 0) + 1
        if len(o["targets"]) > 1 and not os.environ.get("WF_KEEP_UNLOCATED", ""):
            loc_ = [x for x in o["targets"] if x in self.ctx.place or x in self.ctx.holders]
            if loc_ and len(loc_) < len(o["targets"]):
                # aliases / debug records / script-only ids next to a placed target: nothing to point at,
                # drop them
                self.diag["unplaced_sibling_targets_dropped"] = (
                    self.diag.get("unplaced_sibling_targets_dropped", 0) + len(o["targets"]) - len(loc_)
                )
                o["targets"] = loc_
        if (
            not os.environ.get("WF_NO_DEADNOTE", "")
            and t["kind"] == "script"
            and not o["targets"]
            and not o.get("space")
            and o["action"] in ("kill", "activate", "equip", "get", "escort", "goto")
        ):
            # script that no object carries and no other script starts: dead code (cut content), nothing
            # to point at
            # (kept as a `note`, not dropped: dropping the edge made 25 more stages unreachable in the
            # simulation)
            self.diag["dead_script_to_note"] = self.diag.get("dead_script_to_note", 0) + 1
            o["action"] = "note"
            o["hint"] = self.ctx.language.nothing()
            o["_how"] = "fallback"
        if not os.environ.get("WF_NO_TALKNOTE", "") and o["action"] == "talk" and not o["targets"]:
            # "talk to a <class> about X" with no resolvable NPC: keep the hint, but it is a note, not a
            # place to go
            o["action"] = "note"
            self.diag["talk_class_to_note"] = self.diag.get("talk_class_to_note", 0) + 1

    def _consider(self, t: Record, *, relaxed: bool) -> None:
        n = t["n"]
        if n <= self.s:
            return
        if not relaxed:
            self.diag["higher_triggers"] += 1
        res = chain_check(self.ctx, t, self.qid, self.s, relaxed=relaxed)
        if res in ("unsat", "noop"):
            self.diag["own_unsat"] += 0 if relaxed else 1
            return
        if res == "shadowed":
            if not relaxed:
                self.reasons["shadowed"] += 1
                self.diag["shadowed"] += 1
            return
        gscore, glabel, inherited_only = res
        if self.is_start and glabel == "eq":
            gscore, glabel = 0, "none"  # "Journal Q == 0" is the not-started state: no information
        o = self._template(t)
        o["next"] = n
        if self.s and fix("M"):
            o["requires"] = [
                r
                for r in o["requires"]
                if not (
                    r["type"] == "journal"
                    and journal_gate_redundant(r, self.setter_trigs, self.qid, self.ctx)
                )
            ]
        score = float(gscore) - (60 if inherited_only else 0)
        feats = []
        if t["kind"] == "dialogue":
            score += self._dialogue_score(t, feats)
        else:
            score += self._script_score(t, feats)
        score += self._stage_score(t, o, gscore, feats)
        conf = self._confidence(t, o, glabel, feats)
        if relaxed:
            conf = min(conf, 1)
            feats.append("relaxed")
        self._locate(t, o)
        o["confidence"] = conf
        o["_chain"] = bool(t["parents"])
        o["_score"] = score
        o["_gate"] = glabel
        o["_feats"] = feats
        o["_adds"] = sorted(script_item_adds(t))
        self.cands.append(o)

    def friendly(self, o: Record, xs: Iterable[str]) -> bool:
        """Check for another action involving these targets at a different stage."""
        return any(
            a is not o
            and a["next"] != o["next"]
            and a["action"] in ("talk", "bring", "escort", "goto")
            and set(a["targets"]) & set(xs)
            for a in self.cands
        )

    def terminal(self, n_: int) -> bool:
        # off the main chain: the stage ends the quest or nothing can lead on from it
        """Check whether a stage finishes the quest or has no later trigger."""
        return bool(self.q["stages"].get(n_, {}).get("finished")) or not any(
            t_["n"] > n_ for t_ in self.trigs
        )

    def _failure(self, o: Record, esc: list[Record], *, kill_ctx: bool) -> str | None:
        why = None
        if (
            fix("D")
            and esc
            and self.terminal(o["next"])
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
        elif not self.terminal(o["next"]):
            return None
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
            if o["action"] != "kill" or self.friendly(o, xs):
                why = "dead-text"
        return why or self._friendly_failure(o, kill_ctx=kill_ctx)

    def _friendly_failure(self, o: Record, *, kill_ctx: bool) -> str | None:
        why = None
        if o.get("_gk") and not kill_ctx and self.friendly(o, o["targets"]):
            why = "kills-giver"
        if not why and not kill_ctx:
            # the current stage is not a kill assignment: needing X dead while the friendly path to X
            # exists is the failure
            dx = [r["id"] for r in o["requires"] if r["type"] == "dead"] + (
                o["targets"] if o["action"] == "kill" else []
            )
            if (
                dx
                and self.friendly(o, dx)
                and not any(
                    a is not o
                    and a["next"] != o["next"]
                    and a["action"] in ("talk", "bring", "escort", "goto")
                    and set(a["targets"]) & set(dx)
                    and any(r["type"] == "dead" and r["id"] in dx for r in a["requires"])
                    for a in self.cands
                )
            ):
                why = "dead-friendly"
        return why

    def _penalize_failures(self) -> None:
        # the quest is a kill assignment (so "X is dead" is success): kill-ish words in this or any
        # earlier stage text
        kill_ctx = bool(
            KILLISH.search(
                " ".join(
                    " ".join(self.q["stages"][k].get("etexts", self.q["stages"][k]["texts"]))
                    for k in self.stage_idx
                    if k <= self.s
                )
            )
        )

        esc = [a for a in self.cands if a["action"] == "escort"]
        for o in self.cands:
            # Keep escort objectives ahead of forced greetings from the escorted NPC.
            if (
                o["action"] == "talk"
                and not o["topic"]
                and not o["choice"]
                and o["targets"]
                and fix("D")
                and any(e["next"] != o["next"] and set(o["targets"]) <= set(e["targets"]) for e in esc)
            ):
                o["_score"] -= 200
                o["_feats"] = o["_feats"] + ["escort_reminder"]
        for o in self.cands:
            why = self._failure(o, esc, kill_ctx=kill_ctx)
            if why is not None and why:
                o["_score"] -= 1000
                o["_feats"] = o["_feats"] + ["failure:" + why]
                o["failure"] = True

    def _prioritize_providers(self) -> None:
        # an objective that needs item X which another candidate hands over (AddItem in that
        # INFO/script): the provider
        # must come first.  Only for items that exist nowhere in the world (a placed copy would already
        # be a target).
        for a in self.cands:
            for r in a["requires"]:
                if r["type"] != "item":
                    continue
                if r["id"] in self.ctx.place or r["id"] in self.ctx.holders:
                    continue
                for b in self.cands:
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

    def _rank_siblings(self) -> None:
        # sibling alternatives (same speaker+topic): the conversation that goes further ranks higher
        sib = defaultdict(list)
        for o in self.cands:
            sib[(o["action"], tuple(sorted(o["targets"])), o["topic"])].append(o)
        for lst in sib.values():
            for r, o in enumerate(sorted({x["next"] for x in lst})):
                for x in lst:
                    if x["next"] == o:
                        x["_score"] += 3 * r
        # merge duplicates (same action/targets/topic/choice/space): keep best score

    def _merge(self) -> list[Record]:
        self.cands.sort(key=lambda o: -o["_score"])
        merged, seen = [], {}
        for o in self.cands:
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
                # The same objective reached through several INFOs (e.g. a faction-member variant and a
                # generic variant
                # of one reply): each suffices alone, so a `stat` gate (faction/rank/skill) is only real
                # if every one has it.
                # Fix M: INFO variants (plain or choice children) that lead to the same next index are
                # first-match alternatives, so
                # any one of them suffices: only requirements common to ALL of them (stat, item, dead,
                # journal) are real.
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
            if seen.get(key1, 0) >= MAX_ALTERNATIVES:
                self.diag["dup_dropped"] += 1
                o["_dup"] = True
                continue
            seen[key] = o
            seen[key1] = seen.get(key1, 0) + 1
            merged.append(o)
        return merged

    def _select(self, merged: list[Record]) -> list[Record]:
        # drop weak ungated alternatives when decent ones exist
        strong = [o for o in merged if o["confidence"] >= STRONG_CONFIDENCE]
        if len(strong) >= 1:
            weak = [o for o in merged if o["confidence"] < STRONG_CONFIDENCE]
            merged = strong + weak[:2]
            if fix("N"):
                merged.sort(
                    key=lambda o: (bool(o.get("failure")), bool(o.get("_notext")))
                )  # stable: failure / no-journal-text targets last
        self.diag["cap_dropped"] = max(0, len(merged) - CAP)
        kept = add_kill_prereqs(self.ctx, merged[:CAP]) if fix("G") else merged[:CAP]
        kept_ids = {id(o) for o in kept}
        self.diag["dropped_edges"] = [
            [o["next"], o["confidence"], [r for r in o["requires"] if r["type"] == "journal"]]
            for o in self.cands
            if id(o) not in kept_ids
        ]
        return kept

    def rank(self) -> list[Record]:
        """Score and filter candidates, relaxing constraints only if necessary."""
        for relaxed in (False, True):
            if relaxed and (self.cands or not self.diag["higher_triggers"]):
                break
            for t in self.trigs:
                self._consider(t, relaxed=relaxed)
        if fix("N") and self.s:
            self._penalize_failures()
        self._prioritize_providers()
        self._rank_siblings()
        return self._select(self._merge())


def stage_objectives(ctx: Ctx, qid: str, s: int, *, is_start: bool = False) -> list[Record]:
    """Compute ranked objectives for quest qid at stage s (0 = not started)."""
    return StageRanker(ctx, qid, s, is_start=is_start).rank()


def _merge_alternatives(pend_a: list[Record], b: list[Record], used_b: set[int], out: list[Record]) -> None:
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


def _merge_identical_or_item(r: Record, c: Record, out: list[Record]) -> bool:
    if r == c:
        out.append(r)
        return True
    if r["type"] == "item" and (
        r.get("id") in (c.get("ids") or [c.get("id")]) or c.get("id") in (r.get("ids") or [r.get("id")])
    ):
        m = dict(r, count=min(r.get("count", 1), c.get("count", 1)))
        ids = list(dict.fromkeys((r.get("ids") or [r["id"]]) + (c.get("ids") or [c["id"]])))
        if len(ids) > 1 and fix("K"):
            m["ids"] = ids
        out.append(m)
        return True
    return False


def merge_requires(a: list[Record], b: list[Record]) -> list[Record]:
    """Combine requirements for alternative routes to the same objective.

    Weakest common requirement set of two alternatives that lead to the same place (item/dead/gold: lower
    count;
    journal `>=`/`>`: lower value, `<`/`<=`: higher value; anything else must be identical).  Fix K: item
    requirements that
    only one side has, when the other side has item requirements too, are interchangeable ("any soul
    gem"): one item
    requirement `{id = first, ids = {all ids, first-seen first}}`.
    """
    out, used_b = [], set()
    pend_a = []
    for r in a:
        hit = False
        for k, c in enumerate(b):
            if r["type"] != c["type"]:
                continue
            if _merge_identical_or_item(r, c, out):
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
    _merge_alternatives(pend_a, b, used_b, out)
    return out


def _giver_steps(infos_: list[Info]) -> list[Any]:
    chain: list[
        tuple[list[tuple[tuple[str, str, int], ...]], str]
    ] = []  # steps: [gate variants (engine order), text key]; INFOs with the same reply text are variants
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
        chain.append(([gates], tk))
    return chain


def giver_chains(ctx: Ctx, by_topic: dict[str, list[Info]]) -> Record:
    """Infer quest order from the giver's dialogue topics.

    Fix B: derive "previous quest of this giver done" from the giver's hub topics (Orders / duties / jobs
    / ...).
    In such a topic the INFOs are listed newest-quest first, each gated by `Journal <previous quest> >=
    n`, and the INFO
    that offers quest Q sits right AFTER the INFO that is gated by Q.  So prereq(Q) = the gate of the INFO
    listed after the
    one gated by Q (none for the last, ungated INFO).  Returns {quest: [(actor_or_faction, [journal req,
    ...], topic)]}.
    """
    out = defaultdict(list)
    hubs = {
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
        if gk not in hubs and not (hubs & ctx.en_topics_of.get(gk, set())):
            continue
        groups = defaultdict(list)
        for i in lst:
            if any(c["k"] == "function" and c["fn"] == "Choice" for c in i.conds):
                continue
            key = (i.spec["actor"], i.spec["faction"], i.spec["cls"], i.spec["cell"])
            groups[key].append(i)
        for key, infos_ in groups.items():
            chain = _giver_steps(infos_)
            if len({n_ for vs_, _ in chain for g in vs_ for n_, _, _ in g}) < MIN_CHAIN_LENGTH:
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


def pure_start_gates(ctx: Ctx) -> None:
    """Infer prerequisites from the first offer of a quest.

    Fix B (second source): the INFO variant that starts quest Q for the first time (own-quest window `Q <
    1` / `Q == 0`)
    carries the real "previous quest done" gates (`R >= n`); retry variants (after a declined attempt)
    carry others, which
    the alternative-merge rightly drops.  Adds (speaker, [gate...], topic) entries to ctx.chains.
    """

    def fam(i: str) -> str:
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


def add_kill_prereqs(ctx: Ctx, objs: list[Record]) -> list[Record]:
    """Add a kill objective before reporting a death.

    Fix G: an objective that requires `dead X` (talk to the giver once X is dead) gets an explicit `kill
    X` objective
    ranked directly BEFORE it, with prereq_of = 1-based index of the dependent objective in the final
    list.  The `dead`
    require stays on the dependent objective.
    """
    out = []
    for o in objs:
        kills = []
        if o["action"] != "kill" and not o.get("failure") and not (o.get("_notext") and len(objs) > 1):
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
                    hint=ctx.language.kill(nm(ctx, x), r.get("count", 1)),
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


def apply_chain_gate(ctx: Ctx, qid: str, objs: list[Record]) -> None:
    """Require the giver's previous quest before offering the next one."""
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


def filter_objs(objs: list[Record], keep: Callable[[Record], bool]) -> list[Record]:
    """Filter objectives and remap prerequisite indices.

    Keep the objectives for which keep(o) holds; explicit prerequisite objectives (prereq_of) survive with
    their parent and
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


def _record_moves(ctx: Ctx, qid: str, sc: mwscript.Script, moves: Record) -> None:
    for e in sc.events:
        if e.ref is None or e.ref == "player":
            continue
        a = e.args
        try:
            if e.cmd == "positioncell" and len(a) >= XYZ_ARGS:
                cell = a[4] if len(a) >= CELL_ARG_COUNT else ""
                sp = space_cell(ctx, cell)[0] if cell else "@ext"
                # PositionCell accepts a region display name for exterior moves.
                if ctx.quests[qid]["mainland"] and sp not in ctx.interiors and sp in ctx.region_names:
                    sp = "@ext"
                moves[e.ref] = (sp, [float(a[0]), float(a[1]), float(a[2])])
            elif e.cmd == "aitravel" and len(a) >= XYZ_ARGS:
                pl = ctx.place.get(e.ref)
                if pl is not None:
                    moves.setdefault(e.ref, (pl[0][0], [float(a[0]), float(a[1]), float(a[2])]))
        except ValueError:
            continue


def _setter_scripts(ctx: Ctx, st: Record) -> list[mwscript.Script]:
    srcs: list[mwscript.Script] = []
    sc = st["info"].sc if st["kind"] == "dialogue" else st["sc"]
    if sc:
        srcs.append(sc)
        srcs.extend(
            ctx.parsed[lc(e.args[0])]
            for e in sc.events
            if e.cmd == "startscript" and e.args and lc(e.args[0]) in ctx.parsed
        )
    return srcs


def apply_moves(ctx: Ctx, qid: str, s: int, objs: list[Record]) -> None:
    """Item 6: movable NPCs. Look into the scripts run by the INFOs that set stage s."""
    if not s:
        return
    moves = {}
    for st in setters_of(ctx, qid, s):
        srcs = _setter_scripts(ctx, st)
        for sc in srcs:
            _record_moves(ctx, qid, sc, moves)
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
class Strict(yaml.SafeLoader):
    """Safe YAML loader that rejects duplicate override keys."""


def _no_dups(loader: Strict, node: yaml.MappingNode, *, deep: bool = False) -> dict[Any, Any]:
    seen = set()
    for k, _ in node.value:
        key = loader.construct_object(k, deep=deep)
        if key in seen:
            msg = f"overrides: duplicate key {key!r} (the later block would silently win)"
            raise SystemExit(msg)
        seen.add(key)
    return yaml.SafeLoader.construct_mapping(loader, node, deep)


def strict_load(text: str) -> Record:
    """Read YAML with duplicate key detection."""
    loader = Strict(text)
    try:
        return loader.get_single_data()
    finally:
        loader.dispose()


Strict.add_constructor(yaml.resolver.BaseResolver.DEFAULT_MAPPING_TAG, _no_dups)


def load_overrides() -> Record:
    """Index reviewed overrides by normalized quest ID."""
    if not OVERRIDES.exists():
        return {}

    d = strict_load(OVERRIDES.read_text(encoding="utf-8")) or {}
    groups = d.pop("_vote_groups", None) or []
    out = {str(k).lower(): v for k, v in d.items()}
    # additional per-quest-line files: overrides/quests.d/*.yaml (same format; a quest+stage may be
    # defined only once)

    for path in sorted((ROOT / "overrides" / "quests.d").glob("*.yaml")):
        extra = strict_load(Path(path).read_text(encoding="utf-8")) or {}
        groups += extra.pop("_vote_groups", None) or []
        for k, v in extra.items():
            q = str(k).lower()
            dst = out.setdefault(q, {})
            for st, body in (v or {}).items():
                if st in dst:
                    msg = f"overrides: {q} stage {st!r} defined twice ({Path(path).name})"
                    raise SystemExit(msg)
                dst[st] = body
    for g in groups:
        expand_vote_group(out, g)
    return out


def _vote_requirement(m: Record) -> Record:
    return {"type": "journal", "id": m["quest"], "op": ">=", "value": min(m["voted"])}


def _member_obj(m: Record, prev: list[Record]) -> Record:
    return {
        "next": False,
        "action": m.get("action", "talk"),
        "targets": [m["npc"]],
        "topic": m.get("topic", False),
        "hint": m["hint"],
        "confidence": 2,
        "requires": [{"type": "journal", "id": m["quest"], "op": "<", "value": 1}]
        + [_vote_requirement(x) for x in prev],
    }


def _vote_objectives(g: Record, exclude: Record | None) -> list[Record]:
    tiers = g["tiers"]
    objs, prev = [], []
    for tier in tiers:
        objs.extend(_member_obj(m, prev) for m in tier if m is not exclude)
        prev = prev + [m for m in tier if not m.get("optional")]
    fin = dict(g["final"])
    fin.setdefault("next", False)
    fin.setdefault("confidence", 2)
    fin["requires"] = [_vote_requirement(x) for x in prev if x is not exclude]
    objs.append(fin)
    return objs


def expand_vote_group(out: Record, g: Record) -> None:
    """Expand council votes into individual objectives.

    Council-vote quest lines (Hortator of a Great House): several journal quests, one per councillor, that all
    have to reach a "voted" stage before the final talk.  For every voted stage of every member the
    objectives are the
    councillors still to persuade (one `talk`/`kill` each, hidden at run time by `journal <quest> < 1`
    once that
    councillor's own quest is running, and by the previous tier's votes), then the final step gated by all
    votes.

    g = { id, why, tiers: [[member, ...], ...], final: {...objective, quest?}, book_stages: [{quest, stage}] }
    member = { quest, npc, topic?, action?, voted: [stages], hint, optional?, kill? }
    """
    why = g["why"]
    tiers = g["tiers"]

    def put(q: str, st: int | str, objs: list[Record]) -> None:
        slot = out.setdefault(q, {})
        if st in slot or str(st) in slot:
            msg = "vote group {}: {}/{} already has an explicit override".format(g["id"], q, st)
            raise SystemExit(msg)
        slot[st] = {"why": why, "replace": json.loads(json.dumps(objs))}

    for tier in tiers:
        for m in tier:
            for st in m["voted"]:
                put(m["quest"], st, _vote_objectives(g, m))
    for b in g.get("book_stages", []):
        put(b["quest"], b["stage"], _vote_objectives(g, None))


def _suppress_objectives(ctx: Ctx, spec: Record, objs: list[Record], report: list[str]) -> list[Record]:
    for raw_match in spec.get("suppress") or []:
        m = tr_obj(ctx, raw_match, f"suppress {ctx.cur_override}")
        before = len(objs)
        objs = [o for o in objs if not all(o.get(k) == v for k, v in m.items())]
        if before == len(objs):
            report.append(f"override {ctx.cur_override}: suppress {m!r} matched nothing")
    return objs


def apply_override(ctx: Ctx, qid: str, key: int | str, objs: list[Record], report: list[str]) -> list[Record]:
    """Apply the requested changes to a stage's candidates."""
    ov = ctx.overrides.get(qid) or {}
    spec = ov.get(key)
    if spec is None and isinstance(key, int):
        spec = ov.get(str(key))
    if not spec:
        return objs
    if not spec.get("why"):
        msg = f"override {qid}/{key} lacks why:"
        raise SystemExit(msg)
    if "if_unplaced" in spec:
        actor = spec["if_unplaced"].lower()
        if actor not in ctx.objs:
            msg = f"unknown if_unplaced actor {actor!r}"
            raise SystemExit(msg)
        if actor in ctx.place:
            return objs
    ctx.cur_override = f"{qid}/{key}"
    objs = _suppress_objectives(ctx, spec, objs, report)
    if "replace" in spec:
        objs = [fill_override(ctx, o) for o in spec["replace"] or []]
    for o in spec.get("append") or []:
        objs.append(fill_override(ctx, o))
    for o in objs:
        o.setdefault("src", "override") if o.get("_ovr") else None
    return objs


def load_hint_table(locale_: str) -> dict[str, str]:
    """Load translations keyed by the original English override hint."""
    path = ROOT / "overrides" / (f"hints_{locale_}.yaml")
    if locale_ == "en" or not Path(path).exists():
        return {}
    data = yaml.safe_load(path.read_text(encoding="utf-8")) or {}
    return {str(k): str(v) for k, v in data.items()}


def compose_hint(ctx: Ctx, d: Record) -> str:
    """Compose a missing translation from the objective's fields."""
    language, a, tg = ctx.language, d["action"], d["targets"]
    names = list_names(ctx, tg) if tg else None
    items = [r["id"] for r in d.get("requires", []) if r.get("type") == "item"]

    def destination() -> str:
        return cell_name(ctx, d["space"]) if d.get("space") else ""

    render = {
        "bring": lambda: language.bring(
            list_names(ctx, items) if items else "?", names or "?", d["topic"], d["choice"]
        ),
        "talk": lambda: language.talk(names or language.spec_npc(), d["topic"], d["choice"]),
        "kill": lambda: language.kill(names, d.get("count", 1)),
        "activate": lambda: language.activate(names),
        "equip": lambda: language.equip(names),
        "get": lambda: language.get(names or "?"),
        "escort": lambda: language.escort(names, destination()),
        "goto": lambda: (
            language.goto_cell(destination()) if d.get("space") and not tg else language.goto_names(names)
        ),
        "wait": lambda: language.wait(None),
    }
    return render.get(a, language.note)()


MEMBER_RE = re.compile(r"^Member of (.+?)(?:, rank (.+?)( or higher)?)?$")


def tr_stat(ctx: Ctx, text: str, where: str) -> str:
    """Translate stat requirements using explicit overrides before templates."""
    if ctx.language.locale == "en":
        return text
    tbl = ctx.hint_table
    if tbl.get(text, ""):
        return tbl[text]
    m = MEMBER_RE.match(text)
    if m and ctx.en_factions:
        f = ctx.en_factions.get(m.group(1).lower())
        if f is not None:
            act = ctx.fac_by_id.get(lc(f["id"]))
            rank = None
            if m.group(2):
                ri = next(
                    (k for k, r in enumerate(f["ranks"]) if r["name"].lower() == m.group(2).lower()), None
                )
                if ri is not None and act is not None and ri < len(act["ranks"]):
                    rank = act["ranks"][ri]["name"]
            if act is not None and (rank is not None or not m.group(2)):
                t = ctx.language.member_of(act["name"] or act["id"], rank)
                if m.group(2) and not m.group(3):
                    t = t.removesuffix(ctx.language.higher)
                return t
    ctx.untranslated_hints.append((where, text))
    return text


def tr_obj(ctx: Ctx, o: Record, where: str) -> Record:
    """Localize the topic, choice, space and hint of an override."""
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


def fill_override(ctx: Ctx, o: Record) -> Record:
    """Supply missing fields and localize a reviewed objective."""
    d = mk_obj(confidence=3, src="override")
    d.update(o)
    en_hint = d.get("hint", "")
    where = f"{ctx.cur_override} {en_hint[:40]}"
    d = tr_obj(ctx, d, where)
    if ctx.language.locale != "en":
        tbl = ctx.hint_table
        if tbl.get(en_hint, ""):
            d["hint"] = tbl[en_hint]
        else:
            d["hint"] = compose_hint(ctx, d)
            ctx.untranslated_hints.append((ctx.cur_override, en_hint))
    d["targets"] = [lc(t) for t in d["targets"]]
    for t in d["targets"]:
        if t not in ctx.objs:
            msg = f"override target {t!r} is not a known object id"
            raise SystemExit(msg)
    for gate in ("if_item", "unless_item", "delivered_to"):
        if gate in d and d[gate] not in ctx.objs:
            msg = f"unknown {gate} in {where}: {d[gate]}"
            raise SystemExit(msg)
    if "delivered_to" in d and "unless_item" not in d:
        msg = f"delivered_to needs unless_item in {where}"
        raise SystemExit(msg)
    d["_ovr"] = True
    d["_score"] = 1e6
    return d


# ------------------------------------------------------------------ main
class QuestBuilder:
    """Generate quest objectives, apply overrides and write shared quest packs."""

    def __init__(self) -> None:
        """Initialize the world model and per-build indexes."""
        self.t0 = time.time()
        self.ctx = Ctx()
        world = load_world()
        self.ctx.objs, self.ctx.place, self.ctx.interiors, self.ctx.ext_named, self.ctx.holders = (
            world["objs"],
            world["place"],
            world["interiors"],
            world["ext_named"],
            world["holders"],
        )
        self.ctx.spk_cache, self.ctx.dlg_cache, self.ctx.scr_cache = {}, {}, {}
        self.ctx.reasons = Counter()
        self.ctx.diag = {}
        self.ctx.language = hints.get(locale())
        self.ctx.hint_table = load_hint_table(self.ctx.language.locale)
        self.ctx.untranslated_hints = []
        self.ctx.cur_override = "?"
        self.ctx.lm = locale_map.LocaleMap()
        self.ctx.mapped_cells = {key.lower(): name for key, name in self.ctx.lm.m.get("cells", {}).items()}
        self.ctx.cel, self.ctx.typed = world.get("cel", {}), world.get("typed", {})
        for k_ in ("CLAS", "RACE", "REGN"):
            self.ctx.typed.setdefault(k_, {})
        self.ctx.region_names = set(self.ctx.typed["REGN"]) | {lc(n) for n in self.ctx.typed["REGN"].values()}
        self.ctx.gmst = (
            json.loads((RAW / "gmst.json").read_text(encoding="utf-8"))
            if (RAW / "gmst.json").exists()
            else {}
        )

    def _load_names(self) -> None:
        self.ctx.names_en = None
        self.ctx.en_topic_map = {}
        if has_ref():
            self.ctx.names_en = {
                lc(o["id"]): o["name"]
                for o in json.loads((RAW_EN / "objects.json").read_text(encoding="utf-8"))
                if o.get("name") and not o.get("deleted")
            }
            for en_, act_ in self.ctx.lm.m["topics"].items():
                self.ctx.en_topic_map.setdefault(act_.lower(), en_)
        self.ctx.en_topic = lambda tl: self.ctx.en_topic_map.get(tl, tl)
        self.ctx.en_topics_of = defaultdict(
            set
        )  # active topic (lower) -> every English topic name (lower) mapped onto it
        for en_, act_ in self.ctx.lm.m["topics"].items() if has_ref() else ():
            self.ctx.en_topics_of[act_.lower()].add(en_)
        fac = json.loads((RAW / "factions.json").read_text(encoding="utf-8"))
        self.ctx.fac_by_id = {lc(f["id"]): f for f in fac}
        self.ctx.en_factions = {}
        if has_ref():
            self.ctx.en_factions = {
                (f["name"] or f["id"]).lower(): f
                for f in json.loads((RAW_EN / "factions.json").read_text(encoding="utf-8"))
            }
        self.ctx.faction_names = {lc(f["id"]): f["name"] or f["id"] for f in fac}
        self.ctx.faction_ranks = {lc(f["id"]): [r["name"] for r in f["ranks"]] for f in fac}
        self.ctx.space_of = lambda cell: (
            space_cell(self.ctx, cell)[0] if (cell is not None and cell) else "@ext"
        )

    def _load_triggers(self) -> None:
        self.ctx.quests = load_journal()
        self.groups, self.qgroup = make_groups(self.ctx.quests)
        self.ctx.qgroup = self.qgroup
        self.infos, self.by_topic = load_dialogue()
        self.scripts = json.loads((RAW / "scripts.json").read_text(encoding="utf-8"))
        self.trig, self.tstats, parsed, _hosts, _started = build_triggers(
            self.infos, self.by_topic, self.scripts, self.ctx.objs, self.ctx.place
        )
        self.ctx.parsed = parsed
        self.ctx.by_topic = self.by_topic
        self.ctx.chains = {}
        report("triggers:", dict(self.tstats), f"in {time.time() - self.t0:.1f}s")

    def _index_triggers(self) -> None:
        self.ctx.trig_by_quest = defaultdict(list)
        self.ctx.setters = defaultdict(list)
        self.unknown_quest_triggers = Counter()
        self.nonexistent = Counter()
        no_text = set()
        for t in self.trig:
            if t["quest"] not in self.ctx.quests:
                self.unknown_quest_triggers[t["quest"]] += 1
                continue
            if t["n"] not in self.ctx.quests[t["quest"]]["stages"]:
                self.nonexistent[(t["quest"], t["n"])] += 1  # Journal to a stage without an entry
                if not fix("E") or not isinstance(t["n"], int) or t["n"] <= 0:
                    continue
                # Fix E/F: keep it as a stage without journal text (flag no_text) so it gets objectives
                # and can be overridden;
                # the runtime resolves a current index without an entry to the highest defined stage <=
                # index (see contract)
                self.ctx.quests[t["quest"]]["stages"][t["n"]] = {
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
                self.ctx.language.locale == "ru"
                and t["quest"] == "tr_m3_fg_oe_ghosts"
                and t["id"] == "script:tr_m3_oe_fg_q_aureliascr"
                and t["n"] in (50, 55)
            ):
                continue
            self.ctx.trig_by_quest[t["quest"]].append(t)
            self.ctx.setters[(t["quest"], t["n"])].append(t)

    def _prepare_gates(self) -> None:
        self.ctx.stage_list = {qid: sorted(q["stages"]) for qid, q in self.ctx.quests.items()}
        self.ctx.chains = giver_chains(
            self.ctx, self.by_topic
        )  # always computed (validator metric); applied to starts only with fix B
        pure_start_gates(self.ctx)
        self.ctx.overrides = load_overrides()

        # shadow check (first-match) -------------------------------------------------
        self.shadow_cache = {}

    def shadow_cands(self, i: Info) -> list[Any]:
        """Collect earlier dialogue entries that may mask a trigger."""
        key = i.id
        if key in self.shadow_cache:
            return self.shadow_cache[key]
        tconds = list(i.conds)
        out = []
        has_choice = any(c["k"] == "function" and c["fn"] == "Choice" for c in tconds)
        for e in self.by_topic[i.gkey]:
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
        self.shadow_cache[key] = out
        return out

    def info_shadowed(self, i: Info, qid: str, s: int) -> bool:
        """Check whether an earlier entry always wins the dialogue match."""
        cs = self.shadow_cands(i)
        if not cs:
            return False
        names = {c["name"] for e, jc in cs for c in jc}
        bn = {}
        for nme in names:
            bn[nme] = (s, s) if nme == qid else bounds(i.conds, nme)
        return any(all(eval_journal(c, *bn[c["name"]]) is True for c in jc) for _e, jc in cs)

    def _build_stages(self) -> None:
        self.ctx.info_shadowed = self.info_shadowed

        # objectives ------------------------------------------------------------------
        self.out_q: dict[str, OutputQuest] = {}
        self.report_msgs = []
        stats = Counter()
        self.pre = {}  # generator output BEFORE overrides (oracle input: tools/oracle.py)
        for qid, q in self.ctx.quests.items():
            stages_out = {}
            for s in self.ctx.stage_list[qid]:
                sd = q["stages"][s]
                has_setter = bool(self.ctx.setters.get((qid, s)))
                objs = stage_objectives(self.ctx, qid, s)
                apply_moves(self.ctx, qid, s, objs)
                if sd["finished"]:

                    def keep(o: Record, quest: Record = q) -> bool:
                        if o["confidence"] < EXACT_CONFIDENCE:
                            return False
                        # Fix I: a finished stage has nothing left to do unless a trigger takes it back
                        # to an unfinished stage
                        # (a restart); an objective that only leads to another finished stage is
                        # aftermath chatter
                        return not fix("I") or bool(
                            o["next"] and not quest["stages"].get(o["next"], {}).get("finished", True)
                        )

                    # A completed quest can still receive a follow-up journal entry.
                    # Preserve the edge in the diagnostic graph without suggesting
                    # a finished quest as an objective in the player UI.
                    for o in objs:
                        if "prereq_of" not in o and not keep(o) and o.get("next"):
                            self.ctx.diag[qid, s]["dropped_edges"].append(
                                [
                                    o["next"],
                                    o["confidence"],
                                    [r for r in o["requires"] if r["type"] == "journal"],
                                ]
                            )
                    objs = filter_objs(objs, keep)
                self.pre.setdefault(qid, {})[str(s)] = json.loads(json.dumps(objs))
                objs = apply_override(self.ctx, qid, s, objs, self.report_msgs)
                stages_out[s] = {
                    "finished": sd["finished"],
                    "objectives": objs,
                    "unreachable": not has_setter,
                }
                if sd.get("no_text"):
                    stages_out[s]["no_text"] = True
                if not has_setter:
                    stats["stages_unreachable"] += 1
            st0 = stage_objectives(self.ctx, qid, 0, is_start=True)
            apply_chain_gate(self.ctx, qid, st0)
            apply_moves(self.ctx, qid, 0, st0)
            self.pre.setdefault(qid, {})["start"] = json.loads(json.dumps(st0))
            st0 = apply_override(self.ctx, qid, "start", st0, self.report_msgs)
            self.out_q[qid] = {"stages": stages_out, "start": {"finished": False, "objectives": st0}}

    def _normalize_gold(self) -> None:
        # gold is not an item to fetch: `{type="gold", count=N}` (never has a location; the runtime must
        # not add a "Get Gold" step)
        ngold = 0
        for qd in self.out_q.values():
            for st_ in [*list(qd["stages"].values()), qd["start"]]:
                for o_ in st_["objectives"]:
                    for r_ in o_["requires"]:
                        if r_.get("type") == "item" and str(r_.get("id", "")).lower().startswith("gold_"):
                            r_["type"] = "gold"
                            r_["count"] = r_.get("count", 1)
                            r_.pop("id", None)
                            ngold += 1
        self.ctx.out_q = self.out_q

    def _write_index(self) -> None:
        # emit ------------------------------------------------------------------------
        write_packs(OUT, self.groups, self.out_q)
        unobtainable_groups = []
        idx = ["-- GENERATED by tools/build_quests.py. Do not edit.", "return {", "  groups = {"]
        for key, g in sorted(self.groups.items()):
            # unobtainable: no INFO and no script anywhere sets any stage of any id of the group (cut
            # content, stubs, test quests)
            unob = all(not self.ctx.trig_by_quest.get(i, []) for i in g["ids"]) and not any(
                ov
                for i in g["ids"]
                for ov in [self.ctx.overrides.get(i)]
                if ov and any(str(k) == "start" for k in ov)
            )
            # Since TR 26.08 the dialogue survives but the quest giver was removed.
            # Check placement so an older load order can still expose the quest.
            if "tr_m3_oe_wherehorsegone" in g["ids"] and "tr_m3_hormidac farralie" not in self.ctx.place:
                unob = True
            if unob:
                unobtainable_groups.append(key)
            idx.append(
                "    [{}] = {{ name = {}, ids = {}, file = {}, hidden = {}{} }},".format(
                    lua_str(key),
                    lua_str(g["name"]),
                    lua_val(g["ids"]),
                    lua_str(g["file"]),
                    lua_val(g["hidden"]),
                    (", unobtainable = true" if unob else "")
                    + (", mainland = true" if self.ctx.quests[g["ids"][0]]["mainland"] else ""),
                )
            )
        idx.append("  },")
        idx.append("  quest_group = {")
        for qid, key in sorted(self.qgroup.items()):
            idx.append(f"    [{lua_str(qid)}] = {lua_str(key)},")
        idx.append("  },")
        idx.append("}")
        (OUT / "quests_index.lua").write_text("\n".join(idx) + "\n", encoding="utf-8")

    def _write_needed_ids(self) -> None:
        # needed ids + reports ------------------------------------------------------------
        self.needed = set()
        for qd in self.out_q.values():
            allst = [*list(qd["stages"].values()), qd["start"]]
            for st in allst:
                for o in st["objectives"]:
                    self.needed.update(lc(x) for x in o["targets"])
                    for r in o["requires"]:
                        if r["type"] in ("item", "dead"):
                            self.needed.add(lc(r["id"]))
        (CACHE / "needed_ids.txt").write_text("\n".join(sorted(self.needed)) + "\n", encoding="utf-8")
        REPORTS.mkdir(parents=True, exist_ok=True)
        CACHE.mkdir(parents=True, exist_ok=True)

    def clean(self, o: Record) -> Record:
        """Strip internal ranking fields before writing an objective."""
        return {
            k: v
            for k, v in o.items()
            if not k.startswith("_")
            or k in ("_score", "_gate", "_feats", "_how", "_trunc", "_moved", "_alts")
        }

    def _write_cache(self) -> None:
        dump = {
            "groups": self.groups,
            "quest_group": self.qgroup,
            "quests": {
                qid: {
                    "id": self.ctx.quests[qid]["id"],
                    "name": self.ctx.quests[qid]["name"],
                    "stages": {
                        str(n): {
                            "finished": st["finished"],
                            "unreachable": st["unreachable"],
                            "no_text": bool(st.get("no_text")),
                            "text": " | ".join(self.ctx.quests[qid]["stages"][n]["texts"]),
                            "etext": " | ".join(
                                self.ctx.quests[qid]["stages"][n].get(
                                    "etexts", self.ctx.quests[qid]["stages"][n]["texts"]
                                )
                            ),
                            "objectives": [self.clean(o) for o in st["objectives"]],
                        }
                        for n, st in qd["stages"].items()
                    },
                    "start": {"objectives": [self.clean(o) for o in qd["start"]["objectives"]]},
                }
                for qid, qd in self.out_q.items()
            },
            "diag": {"{}|{}".format(*k): v for k, v in self.ctx.diag.items()},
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
                for t in self.trig
                if t["quest"] in self.ctx.quests
            ],
            "trigger_stats": dict(self.tstats),
            "reasons": dict(self.ctx.reasons),
            "messages": self.report_msgs,
            "unknown_quest_triggers": dict(self.unknown_quest_triggers),
            "nonexistent_stage_setters": ["{}:{}".format(*k) for k in self.nonexistent],
        }
        (CACHE / "quest_objectives.json").write_text(json.dumps(dump), encoding="utf-8")
        (CACHE / "giver_chains.json").write_text(
            json.dumps({q: [[w, r, t] for w, r, t in v] for q, v in self.ctx.chains.items()}),
            encoding="utf-8",
        )
        (CACHE / "quest_objectives_pre.json").write_text(
            json.dumps(
                {q: {k: [self.clean(o) for o in v] for k, v in d_.items()} for q, d_ in self.pre.items()}
            ),
            encoding="utf-8",
        )

    def _required_items(self) -> set[str]:
        item_ids: set[str] = set()
        for qd in self.out_q.values():
            for st in [*list(qd["stages"].values()), qd["start"]]:
                for o in st["objectives"]:
                    for r in o["requires"]:
                        if r["type"] == "item":
                            item_ids.add(lc(r["id"]))
        return item_ids

    def _classify_items(self) -> None:
        # item classification
        item_ids = self._required_items()
        script_added = set()
        texts = [i.d["result_script"] for i in self.infos if i.d.get("result_script")] + [
            s["text"] for s in self.scripts
        ]
        big = "\n".join(texts).lower()
        for iid in item_ids:
            if re.search(rf"(additem|placeitem|placeatpc|placeatme)[\s,]+\"?{re.escape(iid)}\"?[\s,]", big):
                script_added.add(iid)
        self.cls = {}
        for iid in sorted(item_ids):
            if iid in self.ctx.place:
                c = "placed"
            elif iid in self.ctx.holders:
                c = "held"
            elif iid in script_added:
                c = "script-added"
            else:
                c = "not-locatable"
            if iid in script_added and c in ("placed", "held"):
                c += "+script"
            self.cls[iid] = c
        (CACHE / "quest_item_class.json").write_text(json.dumps(self.cls, indent=1), encoding="utf-8")

    def _report_translation(self) -> None:
        # localisation report: override strings that could not be translated (fail loudly), fuzzy
        # matches, untranslated hints
        lines = [f"locale: {self.ctx.language.locale}"]
        probs = sorted(set(self.ctx.lm.problems))
        lines += ["PROBLEM: " + x for x in probs] + ["fuzzy: " + x for x in sorted(set(self.ctx.lm.fuzzy))]
        untr = sorted(set(self.ctx.untranslated_hints))
        lines += [f"UNTRANSLATED override hint ({w}): {h}" for w, h in untr]
        n_ovr_hints = len(
            {
                h
                for q in self.ctx.overrides.values()
                for st in q.values()
                if isinstance(st, dict)
                for k in ("replace", "append")
                for o in (st.get(k) or [])
                for h in [o.get("hint")]
                if h
            }
        )
        lines.append(
            "distinct override hints (explicit replace/append, vote groups "
            f"excluded): {int(n_ovr_hints)}; hints without a translation: "
            f"{len({h for w, h in untr})} (composed from structure)"
        )
        (REPORTS / "locale_report.txt").write_text("\n".join(lines) + "\n", encoding="utf-8")
        report(
            f"localisation: {len(probs)} problems, {len(set(self.ctx.lm.fuzzy))} "
            f"fuzzy, {len({h for w, h in untr})} untranslated hints "
            "(build/reports/locale_report.txt)"
        )
        if probs:
            for x in probs:
                report("  PROBLEM:", x)
            msg = (
                "override strings without a counterpart in the active language (see "
                "above): fix the mapping (overrides/locale_manual_<locale>.yaml) or the "
                "override text"
            )
            raise SystemExit(msg)

    def _report(self) -> None:
        report(
            "nonexistent-stage setters dropped:",
            len(self.nonexistent),
            "unknown-quest triggers:",
            len(self.unknown_quest_triggers),
        )
        report(
            "quests:",
            len(self.out_q),
            "groups:",
            len(self.groups),
            "needed ids:",
            len(self.needed),
            "items:",
            Counter(self.cls.values()),
            "reasons:",
            dict(self.ctx.reasons),
            "msgs:",
            len(self.report_msgs),
            f"in {time.time() - self.t0:.1f}s",
        )
        for m in self.report_msgs:
            report("  ", m)

    def run(self) -> None:
        """Build localized quests, shared rules and review reports."""
        self._load_names()
        self._load_triggers()
        self._index_triggers()
        self._prepare_gates()
        self._build_stages()
        self._normalize_gold()
        self._write_index()
        self._write_needed_ids()
        self._write_cache()
        self._classify_items()
        self._report_translation()
        self._report()


def main() -> None:
    """Generate objectives for the active edition."""
    QuestBuilder().run()


if __name__ == "__main__":
    main()
