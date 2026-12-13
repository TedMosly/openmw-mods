"""Extract a merged Morrowind/Tribunal/Bloodmoon database to JSON (pure Python TES3 reader)."""

import argparse
import json
import math
import os
import struct
import sys
from collections import Counter, OrderedDict
from typing import Any

import loadorder
import tes3
from tes3 import cstr, dec, read_records

BUILD = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "build")
DEFAULT_OUT = None  # build/raw_<locale>, decided after the encoding detection
REF_OUT = os.path.abspath(os.path.join(BUILD, "raw_en"))
REF_DATA = os.environ.get(
    "WF_REF_DATA", ""
)  # English reference data dir (vanilla GOTY); default: discovered from openmw.cfg
ENCODINGS = {"win1250": "cp1250", "win1251": "cp1251", "win1252": "cp1252"}

DIAL_TYPES = {0: "topic", 1: "voice", 2: "greeting", 3: "persuasion", 4: "journal"}
OPS = {"0": "==", "1": "!=", "2": ">", "3": ">=", "4": "<", "5": "<="}
COND_KIND = {
    "1": "function",
    "2": "global",
    "3": "local",
    "4": "journal",
    "5": "item",
    "6": "dead",
    "7": "not_id",
    "8": "not_faction",
    "9": "not_class",
    "A": "not_race",
    "B": "not_cell",
    "C": "not_local",
}
FUNCS = [
    "RankLow",
    "RankHigh",
    "RankRequirement",
    "Reputation",
    "Health_Percent",
    "PCReputation",
    "PCLevel",
    "PCHealthPercent",
    "PCMagicka",
    "PCFatigue",
    "PCStrength",
    "PCBlock",
    "PCArmorer",
    "PCMediumArmor",
    "PCHeavyArmor",
    "PCBluntWeapon",
    "PCLongBlade",
    "PCAxe",
    "PCSpear",
    "PCAthletics",
    "PCEnchant",
    "PCDestruction",
    "PCAlteration",
    "PCIllusion",
    "PCConjuration",
    "PCMysticism",
    "PCRestoration",
    "PCAlchemy",
    "PCUnarmored",
    "PCSecurity",
    "PCSneak",
    "PCAcrobatics",
    "PCLightArmor",
    "PCShortBlade",
    "PCMarksman",
    "PCMerchantile",
    "PCSpeechcraft",
    "PCHandToHand",
    "PCGender",
    "PCExpelled",
    "PCCommonDisease",
    "PCBlightDisease",
    "PCClothingModifier",
    "PCCrimeLevel",
    "SameSex",
    "SameRace",
    "SameFaction",
    "FactionRankDifference",
    "Detected",
    "Alarmed",
    "Choice",
    "PCIntelligence",
    "PCWillpower",
    "PCAgility",
    "PCSpeed",
    "PCEndurance",
    "PCPersonality",
    "PCLuck",
    "PCCorprus",
    "Weather",
    "PCVampire",
    "Level",
    "Attacked",
    "TalkedToPC",
    "PCHealth",
    "CreatureTarget",
    "FriendHit",
    "Fight",
    "Hello",
    "Alarm",
    "Flee",
    "ShouldAttack",
    "Werewolf",
    "PCWerewolfKills",
]
SERVICES = [
    (0x1, "weapon"),
    (0x2, "armor"),
    (0x4, "clothing"),
    (0x8, "books"),
    (0x10, "ingredients"),
    (0x20, "picks"),
    (0x40, "probes"),
    (0x80, "lights"),
    (0x100, "apparatus"),
    (0x200, "repair_items"),
    (0x400, "misc"),
    (0x800, "spells"),
    (0x1000, "magic_items"),
    (0x2000, "potions"),
    (0x4000, "training"),
    (0x8000, "spellmaking"),
    (0x10000, "enchanting"),
    (0x20000, "repair"),
]

unknown = Counter()  # (record, subrecord) pairs we skipped / failed on


def u32(d, o=0):
    return struct.unpack_from("<I", d, o)[0]


def i32(d, o=0):
    return struct.unpack_from("<i", d, o)[0]


def f32(d, o=0):
    v = struct.unpack_from("<f", d, o)[0]
    return None if math.isnan(v) or math.isinf(v) else round(v, 4)


def lc(s):
    return s.lower()


# ---------------------------------------------------------------- dialogue
def decode_cond(scvr, val):
    s = dec(scvr)
    slot, kind_c = s[0], s[1]
    kind = COND_KIND.get(kind_c, "unknown_" + kind_c)
    op = OPS.get(s[4], "?" + s[4])
    name = s[5:].rstrip("\0")
    c = {"slot": int(slot) if slot.isdigit() else slot, "kind": kind, "op": op, "value": val}
    if kind == "function":
        idx = int(s[2:4])
        c["function"] = FUNCS[idx] if idx < len(FUNCS) else "func_%d" % idx
        c["name"] = name or None
        c["text"] = "%s %s %s" % (c["function"], op, val)
    else:
        c["name"] = name
        if kind in ("global", "local", "not_local"):
            c["var_type"] = s[2]
        if kind == "journal":
            c["text"] = 'Journal "%s" %s %s' % (name, op, val)
        elif kind in ("item", "dead", "global", "local", "not_local"):
            c["text"] = '%s "%s" %s %s' % (kind.capitalize(), name, op, val)
        else:
            c["text"] = '%s "%s"' % (kind, name)
    return c


def parse_info(subs, flags):
    r = {"id": None, "prev": "", "next": "", "text": "", "deleted": False}
    conds, pending = [], None
    r.update(
        actor=None,
        race=None,
        cls=None,
        faction=None,
        faction_none=False,
        cell=None,
        pc_faction=None,
        sound=None,
        result_script=None,
        quest_name=False,
        quest_finished=False,
        quest_restart=False,
    )
    for st, d in subs:
        if st == "INAM":
            r["id"] = cstr(d)
        elif st == "PNAM":
            r["prev"] = cstr(d)
        elif st == "NNAM":
            r["next"] = cstr(d)
        elif st == "DATA":
            r["type_num"] = i32(d, 0)
            r["disposition"] = i32(d, 4)
            r["rank"] = d[8] if d[8] != 0xFF else -1
            r["sex"] = {255: None, 0: "male", 1: "female"}.get(d[9])
            r["pc_rank"] = d[10] if d[10] != 0xFF else -1
        elif st == "NAME":
            r["text"] = dec(d).rstrip("\0")
        elif st == "ONAM":
            r["actor"] = cstr(d)
        elif st == "RNAM":
            r["race"] = cstr(d)
        elif st == "CNAM":
            r["cls"] = cstr(d)
        elif st == "FNAM":
            v = cstr(d)
            if v == "FFFF":
                r["faction_none"] = True
            else:
                r["faction"] = v
        elif st == "ANAM":
            r["cell"] = cstr(d)
        elif st == "DNAM":
            r["pc_faction"] = cstr(d)
        elif st == "SNAM":
            r["sound"] = cstr(d)
        elif st == "BNAM":
            r["result_script"] = dec(d).rstrip("\0")
        elif st == "QSTN":
            r["quest_name"] = bool(d[0]) if d else True
        elif st == "QSTF":
            r["quest_finished"] = bool(d[0]) if d else True
        elif st == "QSTR":
            r["quest_restart"] = bool(d[0]) if d else True
        elif st == "SCVR":
            if pending is not None:
                conds.append(decode_cond(pending, None))
            pending = d
        elif st in ("INTV", "FLTV"):
            if pending is None:
                unknown[("INFO", st + "(no SCVR)")] += 1
                continue
            v = i32(d) if st == "INTV" else f32(d)
            conds.append(decode_cond(pending, v))
            pending = None
        elif st == "DELE":
            r["deleted"] = True
        else:
            unknown[("INFO", st)] += 1
    if pending is not None:
        conds.append(decode_cond(pending, None))
    r["conditions"] = conds
    r["record_flags"] = flags
    if flags & 0x20:
        r["deleted"] = True
    return r


def merge_dialogue(topics, subs, flags, source):
    """Apply one DIAL record (+ its following INFOs are fed through add_info)."""
    name, typ, deleted = None, None, bool(flags & 0x20)
    for st, d in subs:
        if st == "NAME":
            name = cstr(d)
        elif st == "DATA":
            typ = d[0] if d else None
        elif st == "DELE":
            deleted = True
        else:
            unknown[("DIAL", st)] += 1
    k = lc(name)
    if k not in topics:
        topics[k] = {"id": name, "type_num": typ, "infos": [], "origin": source}
    t = topics[k]
    if typ is not None:
        t["type_num"] = typ
    t["id"] = name
    t["deleted"] = deleted
    return t


def add_info(topic, info):
    lst = topic["infos"]
    idx = next((i for i, x in enumerate(lst) if x["id"] == info["id"]), None)
    if info["deleted"]:
        if idx is not None:
            lst.pop(idx)
        return
    if idx is not None:
        lst[idx] = info  # modified in place (OpenMW behaviour)
        return
    prev = info["prev"]
    if not prev:
        lst.insert(0, info)
    else:
        pi = next((i for i, x in enumerate(lst) if x["id"] == prev), None)
        if pi is None:
            unknown[("INFO", "PNAM-not-found->appended")] += 1
            lst.append(info)
        else:
            lst.insert(pi + 1, info)


# ---------------------------------------------------------------- scripts
def parse_scpt(subs):
    r = {"id": None, "text": "", "locals": []}
    for st, d in subs:
        if st == "SCHD":
            r["id"] = cstr(d[:32])
            r["num_shorts"], r["num_longs"], r["num_floats"], r["bytecode_size"], r["locals_size"] = (
                struct.unpack_from("<5I", d, 32)
            )
        elif st == "SCTX":
            r["text"] = dec(d).rstrip("\0")
        elif st == "SCVR":
            r["locals"] = [dec(x) for x in d.split(b"\0") if x]
        elif st == "SCDT":
            pass  # compiled bytecode, not needed (source text is present)
        elif st == "DELE":
            r["deleted"] = True
        else:
            unknown[("SCPT", st)] += 1
    return r


# ---------------------------------------------------------------- cells
def cell_key(interior, name, gx, gy):
    return ("i", name.lower()) if interior else ("e", gx, gy)


def parse_ref(subs, i, fidx_of):
    """subs[i] is FRMR. Returns (ref dict, next index, key)."""
    raw = u32(subs[i][1])
    idx, fb = raw & 0xFFFFFF, raw >> 24
    gfile = fidx_of(fb)
    ref: dict[str, Any] = {"refnum": "%d:%d" % (gfile, idx), "id": None, "deleted": False}
    key = (gfile, idx)
    i += 1
    pos = rot = None
    door_pos = door_rot = None
    while i < len(subs) and subs[i][0] not in ("FRMR", "MVRF"):
        st, d = subs[i]
        if st == "NAME":
            ref["id"] = cstr(d)
        elif st == "XSCL":
            ref["scale"] = f32(d)
        elif st == "DODT":
            door_pos = [f32(d, 0), f32(d, 4), f32(d, 8)]
            door_rot = [f32(d, 12), f32(d, 16), f32(d, 20)]
        elif st == "DNAM":
            ref.setdefault("door", {})["cell"] = cstr(d)
        elif st == "FLTV":
            ref["lock_level"] = i32(d)
        elif st == "KNAM":
            ref["key"] = cstr(d)
        elif st == "TNAM":
            ref["trap"] = cstr(d)
        elif st == "ANAM":
            ref["owner"] = cstr(d)
        elif st == "BNAM":
            ref["owner_global"] = cstr(d)
        elif st == "CNAM":
            ref["owner_faction"] = cstr(d)
        elif st == "INDX":
            ref["owner_faction_rank"] = i32(d)
        elif st == "XSOL":
            ref["soul"] = cstr(d)
        elif st == "NAM9":
            ref["count"] = u32(d)
        elif st == "XCHG":
            ref["charge"] = f32(d)
        elif st == "INTV":
            ref["health_or_uses"] = i32(d) if len(d) == 4 else None
        elif st == "UNAM":
            ref["blocked"] = bool(d[0]) if d else True
        elif st == "DATA":
            pos = [f32(d, 0), f32(d, 4), f32(d, 8)]
            rot = [f32(d, 12), f32(d, 16), f32(d, 20)]
        elif st == "DELE":
            ref["deleted"] = True
        elif st == "NAM0":
            pass  # persistent/temporary reference separator
        else:
            unknown[("CELL.ref", st)] += 1
        i += 1
    ref["pos"], ref["rot"] = pos, rot
    if door_pos is not None:
        door = ref.setdefault("door", {})
        door["pos"], door["rot"] = door_pos, door_rot
        if "cell" not in door:
            door["cell"] = None
            if door_pos[0] is not None:
                door["exterior_grid"] = [math.floor(door_pos[0] / 8192), math.floor(door_pos[1] / 8192)]
    return ref, i, key


def parse_cells(cells, refs_table, move_log, subs, flags, fidx_of, fname):
    name, gx, gy, cflags, region = "", 0, 0, 0, None
    hdr = {}
    i = 0
    while i < len(subs) and subs[i][0] not in ("FRMR", "MVRF"):
        st, d = subs[i]
        if st == "NAME":
            name = cstr(d)
        elif st == "DATA":
            cflags, gx, gy = struct.unpack_from("<Iii", d)
        elif st == "RGNN":
            region = cstr(d)
        elif st == "NAM5":
            hdr["map_color"] = list(d[:3])
        elif st == "WHGT":
            hdr["water_height"] = f32(d)
        elif st == "INTV":
            hdr["water_level"] = f32(d) if len(d) == 4 else None
        elif st == "AMBI":
            hdr["ambient"] = (
                {
                    "ambient": list(d[0:3]),
                    "sunlight": list(d[4:7]),
                    "fog": list(d[8:11]),
                    "fog_density": f32(d, 12),
                }
                if len(d) >= 16
                else None
            )
        elif st == "NAM0":
            hdr["ref_count_hint"] = u32(d)
        elif st == "DELE":
            hdr["deleted"] = True
        else:
            unknown[("CELL", st)] += 1
        i += 1
    interior = bool(cflags & 1)
    k = cell_key(interior, name, gx, gy)
    c: dict[str, Any] | None = cells.get(k)
    if c is None:
        c = cells[k] = {
            "interior": interior,
            "name": name,
            "grid": None if interior else [gx, gy],
            "region": None,
            "sources": [],
        }
    c["name"] = name or c["name"]
    c["flags"] = cflags
    c["flag_names"] = [
        n
        for b, n in (
            (1, "interior"),
            (2, "has_water"),
            (4, "illegal_to_sleep"),
            (0x80, "behave_like_exterior"),
        )
        if cflags & b
    ]
    if region:
        c["region"] = region
    c.update(hdr)
    if fname not in c["sources"]:
        c["sources"].append(fname)
    # references and moves
    while i < len(subs):
        st, d = subs[i]
        if st == "MVRF":
            raw = u32(d)
            tgt = None
            if i + 1 < len(subs) and subs[i + 1][0] == "CNDT":
                tgt = struct.unpack_from("<ii", subs[i + 1][1])
                i += 1
            move_log.append(((fidx_of(raw >> 24), raw & 0xFFFFFF), tgt, k))
            i += 1
        elif st == "FRMR":
            ref, i, rk = parse_ref(subs, i, fidx_of)
            ref["source"] = fname
            refs_table[rk] = (k, ref)
        else:
            unknown[("CELL", "stray:" + st)] += 1
            i += 1


# ---------------------------------------------------------------- objects
def parse_inventory_ai(r, st, d):
    if st == "NPCO":
        r.setdefault("inventory", []).append({"id": cstr(d[4:36]), "count": i32(d, 0)})
    elif st == "NPCS":
        r.setdefault("spells", []).append(cstr(d))
    elif st == "AIDT":
        r["ai"] = {"hello": d[0], "fight": d[2], "flee": d[3], "alarm": d[4]}
        svc = u32(d, 8)
        r["services_flags"] = svc
        r["services"] = [n for b, n in SERVICES if svc & b]
    elif st == "AI_W":
        r.setdefault("ai_packages", []).append(
            {
                "type": "wander",
                "distance": struct.unpack_from("<h", d, 0)[0],
                "duration": struct.unpack_from("<h", d, 2)[0],
            }
        )
    elif st == "AI_T":
        r.setdefault("ai_packages", []).append({"type": "travel", "pos": [f32(d, 0), f32(d, 4), f32(d, 8)]})
    elif st in ("AI_F", "AI_E"):
        r.setdefault("ai_packages", []).append(
            {
                "type": "follow" if st == "AI_F" else "escort",
                "pos": [f32(d, 0), f32(d, 4), f32(d, 8)],
                "duration": struct.unpack_from("<h", d, 12)[0],
                "target": cstr(d[14:46]),
                "cell": None,
            }
        )
    elif st == "AI_A":
        r.setdefault("ai_packages", []).append({"type": "activate", "target": cstr(d[:32])})
    elif st == "CNDT":
        pk = r.get("ai_packages")
        if pk and pk[-1]["type"] in ("follow", "escort"):
            pk[-1]["cell"] = cstr(d)
    elif st == "DODT":
        r.setdefault("travel_destinations", []).append(
            {
                "pos": [f32(d, 0), f32(d, 4), f32(d, 8)],
                "rot": [f32(d, 12), f32(d, 16), f32(d, 20)],
                "cell": None,
            }
        )
    elif st == "DNAM" and r.get("travel_destinations"):
        r["travel_destinations"][-1]["cell"] = cstr(d)
    else:
        return False
    return True


ITEM_DATA = {  # type: (subrecord, decoder returning dict)
    "WEAP": (
        "WPDT",
        lambda d: {"weight": f32(d, 0), "value": i32(d, 4), "weapon_type": struct.unpack_from("<H", d, 8)[0]},
    ),
    "ARMO": (
        "AODT",
        lambda d: {
            "armor_type": i32(d, 0),
            "weight": f32(d, 4),
            "value": i32(d, 8),
            "armor_rating": i32(d, 20),
        },
    ),
    "CLOT": (
        "CTDT",
        lambda d: {
            "clothing_type": i32(d, 0),
            "weight": f32(d, 4),
            "value": struct.unpack_from("<H", d, 8)[0],
        },
    ),
    "BOOK": (
        "BKDT",
        lambda d: {
            "weight": f32(d, 0),
            "value": i32(d, 4),
            "is_scroll": bool(i32(d, 8)),
            "skill_id": i32(d, 12),
        },
    ),
    "ALCH": ("ALDT", lambda d: {"weight": f32(d, 0), "value": i32(d, 4)}),
    "INGR": ("IRDT", lambda d: {"weight": f32(d, 0), "value": i32(d, 4)}),
    "APPA": (
        "AADT",
        lambda d: {"appa_type": i32(d, 0), "quality": f32(d, 4), "weight": f32(d, 8), "value": i32(d, 12)},
    ),
    "LOCK": (
        "LKDT",
        lambda d: {"weight": f32(d, 0), "value": i32(d, 4), "quality": f32(d, 8), "uses": i32(d, 12)},
    ),
    "PROB": (
        "PBDT",
        lambda d: {"weight": f32(d, 0), "value": i32(d, 4), "quality": f32(d, 8), "uses": i32(d, 12)},
    ),
    "REPA": (
        "RIDT",
        lambda d: {"weight": f32(d, 0), "value": i32(d, 4), "uses": i32(d, 8), "quality": f32(d, 12)},
    ),
    "LIGH": (
        "LHDT",
        lambda d: {
            "weight": f32(d, 0),
            "value": i32(d, 4),
            "time": i32(d, 8),
            "radius": i32(d, 12),
            "light_flags": i32(d, 20),
        },
    ),
    "MISC": ("MCDT", lambda d: {"weight": f32(d, 0), "value": i32(d, 4)}),
}
SIMPLE_TYPES = {"ACTI", "DOOR", "CONT", "NPC_", "CREA", "LEVI", "LEVC", "CLAS", "RACE", "REGN"} | set(
    ITEM_DATA
)


def parse_object(typ, subs, flags):
    r: dict[str, Any] = {"type": typ, "id": None, "name": None, "script": None, "model": None}
    persistent = bool(flags & 0x400)
    for st, d in subs:
        if st == "NAME":
            r["id"] = cstr(d)
        elif st == "FNAM":
            r["name"] = cstr(d)
        elif st == "MODL":
            r["model"] = cstr(d)
        elif st == "SCRI":
            r["script"] = cstr(d)
        elif st == "DELE":
            r["deleted"] = True
        elif typ in ITEM_DATA and st == ITEM_DATA[typ][0]:
            try:
                r.update(ITEM_DATA[typ][1](d))
            except struct.error:
                unknown[(typ, st + "(short)")] += 1
        elif typ == "BOOK" and st == "TEXT":
            r["text"] = dec(d).rstrip("\0")
        elif typ in ("NPC_", "CREA", "CONT") and parse_inventory_ai(r, st, d):
            pass
        elif typ == "NPC_" and st == "RNAM":
            r["race"] = cstr(d)
        elif typ == "NPC_" and st == "CNAM":
            r["class"] = cstr(d)
        elif typ == "NPC_" and st == "ANAM":
            r["faction"] = cstr(d)
        elif typ == "NPC_" and st == "BNAM":
            r["head"] = cstr(d)
        elif typ == "NPC_" and st == "KNAM":
            r["hair"] = cstr(d)
        elif typ == "NPC_" and st == "NPDT":
            if len(d) == 52:
                (r["level"],) = struct.unpack_from("<h", d, 0)
                r["health"], r["mana"], r["fatigue"] = struct.unpack_from("<HHH", d, 38)
                r["disposition"], r["reputation"], r["rank"] = struct.unpack_from("<bbb", d, 44)
                r["gold"] = i32(d, 48)
                r["autocalc"] = False
            elif len(d) == 12:
                (r["level"],) = struct.unpack_from("<h", d, 0)
                r["disposition"] = d[2]
                r["reputation"] = d[3]
                r["rank"] = d[4]
                r["gold"] = i32(d, 8)
                r["autocalc"] = True
            else:
                unknown[("NPC_", "NPDT(len%d)" % len(d))] += 1
        elif typ == "NPC_" and st == "FLAG":
            v = u32(d)
            r.update(
                female=bool(v & 1), essential=bool(v & 2), respawn=bool(v & 4), autocalc_flag=bool(v & 0x10)
            )
        elif typ == "CREA" and st == "FLAG":
            v = u32(d)
            r.update(
                biped=bool(v & 1),
                respawn=bool(v & 2),
                essential=bool(v & 0x80),
                swims=bool(v & 0x10),
                flies=bool(v & 0x20),
                walks=bool(v & 0x40),
            )
        elif typ == "CREA" and st == "NPDT":
            r["creature_type"] = (
                ["creature", "daedra", "undead", "humanoid"][i32(d, 0)] if 0 <= i32(d, 0) < 4 else i32(d, 0)
            )
            r["level"] = i32(d, 4)
            r["health"] = i32(d, 40)
            r["soul"] = i32(d, 52)
            r["gold"] = i32(d, 92)
        elif typ == "CREA" and st == "XSCL":
            r["scale"] = f32(d)
        elif typ == "CREA" and st == "CNAM":
            r["sound_gen_creature"] = cstr(d)
        elif typ == "CONT" and st == "CNDT":
            r["capacity"] = f32(d)
        elif typ == "CONT" and st == "FLAG":
            v = u32(d)
            r.update(organic=bool(v & 1), respawn=bool(v & 2))
        elif typ == "DOOR" and st == "SNAM":
            r["open_sound"] = cstr(d)
        elif typ == "DOOR" and st == "ANAM":
            r["close_sound"] = cstr(d)
        elif typ in ("LEVI", "LEVC"):
            if st == "DATA":
                r["list_flags"] = u32(d)
            elif st == "NNAM":
                r["chance_none"] = d[0]
            elif st == "INDX":
                r["entry_count"] = u32(d)
            elif st in ("INAM", "CNAM"):
                r.setdefault("entries", []).append({"id": cstr(d), "level": None})
            elif st == "INTV":
                if r.get("entries"):
                    r["entries"][-1]["level"] = struct.unpack_from("<H", d)[0]
            else:
                unknown[(typ, st)] += 1
        elif typ in ("CLAS", "RACE", "REGN") or st in (
            "ITEX",
            "ENAM",
            "ICON",
            "SCRI",
            "ENDT",
            "ESCT",
            "ALDT",
            "NAM0",
        ):
            pass  # name only
        elif typ in ("ACTI", "DOOR", "CONT", "NPC_", "CREA", "ALCH", "INGR") or typ in ITEM_DATA:
            if st not in (
                "EFID",
                "NIFT",
                "NIFZ",
                "NIFZ",
                "NPDT",
                "XIDX",
                "TEXT",
                "BKDT",
                "LHDT",
                "WPDT",
                "AODT",
                "CTDT",
                "INDX",
                "BNAM",
                "CNAM",
                "ENAM",
                "ITEX",
                "AIDT",
                "NPCO",
                "NPCS",
                "DODT",
                "DNAM",
                "SPLM",
                "MCDT",
                "AADT",
                "LKDT",
                "PBDT",
                "RIDT",
                "IRDT",
                "FLAG",
                "SNAM",
                "ANAM",
            ):
                unknown[(typ, st)] += 1
    if persistent:
        r["persistent"] = True
    if flags & 0x20:
        r["deleted"] = True
    return r


def parse_glob(subs):
    r = {"id": None}
    for st, d in subs:
        if st == "NAME":
            r["id"] = cstr(d)
        elif st == "FNAM":
            r["type"] = {"s": "short", "l": "long", "f": "float"}.get(
                d[:1].decode("ascii", "replace"), d[:1].decode("ascii", "replace")
            )
        elif st == "FLTV":
            r["value"] = f32(d)
        elif st == "DELE":
            r["deleted"] = True
    return r


def parse_fact(subs):
    r = {"id": None, "name": None, "ranks": [], "reactions": []}
    for st, d in subs:
        if st == "NAME":
            r["id"] = cstr(d)
        elif st == "FNAM":
            r["name"] = cstr(d)
        elif st == "RNAM":
            r["ranks"].append({"name": cstr(d)})
        elif st == "FADT":
            r["attributes"] = [i32(d, 0), i32(d, 4)]
            for n in range(10):
                o = 8 + 20 * n
                if n < len(r["ranks"]):
                    r["ranks"][n].update(
                        attr_mods=[i32(d, o), i32(d, o + 4)],
                        skill_mods=[i32(d, o + 8), i32(d, o + 12)],
                        faction_reputation=i32(d, o + 16),
                    )
            r["favored_skills"] = [i32(d, 208 + 4 * n) for n in range(6)]
            r["hidden"] = bool(i32(d, 232) & 1)
        elif st == "ANAM":
            r["reactions"].append({"faction": cstr(d), "value": None})
        elif st == "INTV" and r["reactions"]:
            r["reactions"][-1]["value"] = i32(d)
        elif st == "DELE":
            r["deleted"] = True
        else:
            unknown[("FACT", st)] += 1
    return r


def parse_pgrd(subs):
    """Pathgrid. points: [[x,y,z],...] (exterior: world coords, interior: cell-local), edges: [[a,b],...] point indices.
    PGRP = 16-byte points (i32 x,y,z, u8 autogenerated, u8 connection count, u16 pad); PGRC = i32 destination
    indices, consumed sequentially: point i owns the next conn[i] entries.
    """
    r = {"cell": "", "grid": None, "points": 0, "edges": 0, "pts": [], "edge_list": []}
    conns, pgrc = [], b""
    for st, d in subs:
        if st == "NAME":
            r["cell"] = cstr(d)
        elif st == "DATA":
            gx, gy, gran, pts = struct.unpack_from("<iihh", d)
            r["grid"] = [gx, gy]
            r["points"] = pts & 0xFFFF
            r["granularity"] = gran
        elif st == "PGRP":
            for o in range(0, len(d) - 15, 16):
                x, y, z = struct.unpack_from("<iii", d, o)
                r["pts"].append([x, y, z])
                conns.append(d[o + 13])
        elif st == "PGRC":
            r["edges"] = len(d) // 4
            pgrc = d
        elif st == "DELE":
            r["deleted"] = True
    idx = [struct.unpack_from("<i", pgrc, o)[0] for o in range(0, len(pgrc) - 3, 4)]
    if sum(conns) != len(idx):
        unknown[("PGRD", "conn-sum-mismatch")] += 1
    p = 0
    for a, n in enumerate(conns):
        for b in idx[p : p + n]:
            r["edge_list"].append([a, b])
        p += n
    return r


def parse_land(subs):
    """LAND: INTV = grid (i32 x, y). VHGT = f32 offset + 65x65 int8 deltas (+3 pad), decoded like OpenMW:
    row_offset += delta[y][0]; h[y][0] = row_offset; then col_offset = row_offset, col_offset += delta[y][x]; h[y][x] = col_offset.
    World height = value * 8; vertex (x,y) sits at world (gx*8192 + x*128, gy*8192 + y*128).
    We keep a 17x17 subsample (every 4th vertex = 512 units), row-major (y outer), integer world units.
    """
    r = {"grid": None, "h17": None}
    for st, d in subs:
        if st == "INTV":
            r["grid"] = list(struct.unpack_from("<ii", d))
        elif st == "VHGT" and len(d) >= 4 + 65 * 65:
            off = struct.unpack_from("<f", d)[0]
            deltas = struct.unpack_from("<%db" % (65 * 65), d, 4)
            h = [[0] * 65 for _ in range(65)]
            row = off
            for y in range(65):
                row += deltas[y * 65]
                col = row
                h[y][0] = row * 8
                for x in range(1, 65):
                    col += deltas[y * 65 + x]
                    h[y][x] = col * 8
            r["h17"] = [int(round(h[y][x])) for y in range(0, 65, 4) for x in range(0, 65, 4)]
        elif st == "DELE":
            r["deleted"] = True
    return r


# ---------------------------------------------------------------- main
def dumpj(path, obj):
    with open(path, "w", encoding="utf-8") as f:
        json.dump(obj, f, ensure_ascii=False, separators=(",", ":"))
    return os.path.getsize(path)


def main():
    ap = argparse.ArgumentParser(description="Extract the merged game database the way OpenMW would load it.")
    ap.add_argument(
        "--cfg", default=loadorder.DEFAULT_CFG, help="openmw.cfg to read data=/content=/encoding= from"
    )
    ap.add_argument(
        "--data", action="append", help="data dir (repeatable, later wins); replaces the cfg data= list"
    )
    ap.add_argument("--plugins", nargs="*", help="content files; replaces the cfg content= list")
    ap.add_argument("--encoding", default="auto", choices=["auto", "win1250", "win1251", "win1252"])
    ap.add_argument("--out", default=DEFAULT_OUT, help="default build/raw_<locale>")
    ap.add_argument(
        "--all",
        action="store_true",
        help="extract EVERY locale the cfg load order provides into build/raw_<locale>",
    )
    ap.add_argument("--only", help="with --all: only this locale (+ the English reference)")
    ap.add_argument(
        "--list", action="store_true", help="print the locale codes found in the cfg, one per line, and exit"
    )
    ap.add_argument(
        "--locale-ref",
        action="store_true",
        help="also extract the English reference to build/raw_en when the active data is not English",
    )
    ap.add_argument(
        "--ref-data", default=REF_DATA, help="English data dir for --locale-ref (env WF_REF_DATA)"
    )
    a = ap.parse_args()
    if a.list or a.all:
        locales, active, cfg0 = loadorder.discover(a.cfg)
        if a.list:
            print("\n".join(locales))
            return
        want = [c for c in locales if not a.only or c == a.only or c == "en"]
        if a.only and a.only not in locales:
            raise SystemExit("locale %r not found in %s (found: %s)" % (a.only, a.cfg, list(locales)))
        import subprocess

        for code in want:
            L = locales[code]
            cmd = (
                [sys.executable, os.path.abspath(__file__)]
                + ["--data=" + d for d in L["data"]]
                + ["--plugins"]
                + L["plugins"]
                + ["--out", os.path.join(BUILD, "raw_" + code)]
            )
            print("== locale %s: %s" % (code, " ".join(L["files"].values())))
            subprocess.run(cmd, check=True)
        enc_active = {"ru": "win1251"}.get(active, "win1252")
        if cfg0.get("encoding") and cfg0["encoding"] != enc_active:
            print(
                "WARNING: openmw.cfg says encoding=%s but the active data (%s) needs %s: OpenMW will decode the text wrongly."
                % (cfg0["encoding"], active, enc_active)
            )
        print("active locale in openmw.cfg: %s; found: %s" % (active, list(locales)))
        return
    paths, cfg = loadorder.resolve(a.cfg, a.data, a.plugins)
    a.plugins = [n for n, _ in paths]
    file_info: dict[str, dict[str, Any]] = {}
    for n, p in paths:
        if a.encoding == "auto":
            enc, det = loadorder.detect_encoding(p)
        else:
            enc, det = a.encoding, {"forced": True}
        file_info[n] = {"path": p, "encoding": enc, "detect": det}
        print("%s: %s -> %s %s" % (n, p, enc, det))
    encs = {v["encoding"] for v in file_info.values()}
    cfg_enc = cfg.get("encoding")
    main_enc = file_info[a.plugins[0]]["encoding"]
    if cfg_enc and cfg_enc != main_enc:
        print(
            "WARNING: openmw.cfg says encoding=%s but %s looks like %s: OpenMW will decode the text wrongly "
            "(garbled names, different cell/topic strings). Set encoding=%s in openmw.cfg."
            % (cfg_enc, a.plugins[0], main_enc, main_enc)
        )
    if len(encs) > 1:
        print("WARNING: content files use different encodings:", encs)
    locale = loadorder.detect_locale(paths[0][1], main_enc) or "en"
    if a.out is None:
        a.out = os.path.join(BUILD, "raw_" + locale)
    os.makedirs(a.out, exist_ok=True)

    topics = OrderedDict()
    scripts = OrderedDict()
    cells, refs_table, objects = {}, OrderedDict(), OrderedDict()
    globs, facts, pgrds = OrderedDict(), OrderedDict(), OrderedDict()
    gmsts = OrderedDict()  # string game settings (sSkillBlock, sAttributeStrength, sLevel ...)
    lands = OrderedDict()
    counts_per_file = {}
    loaded = []
    for fi, fname in enumerate(a.plugins):
        path = file_info[fname]["path"]
        tes3.set_encoding(ENCODINGS[file_info[fname]["encoding"]])
        cnt = Counter()
        masters_ = []
        move_log = []
        cur_topic = None
        for typ, flags, subs in read_records(path):
            cnt[typ] += 1
            if typ == "TES3":
                masters_ = [cstr(d) for st, d in subs if st == "MAST"]
                continue

            def fidx_of(fb, masters_=masters_, fi=fi):
                # TES3 rule: master byte 0 = the current file, k = masters[k-1]
                if fb == 0:
                    return fi
                if fb - 1 < len(masters_):
                    m = masters_[fb - 1]
                    return next((i for i, n in enumerate(a.plugins) if n.lower() == m.lower()), -1)
                return fi

            if typ == "DIAL":
                cur_topic = merge_dialogue(topics, subs, flags, fname)
            elif typ == "INFO":
                if cur_topic is None:
                    unknown[("INFO", "before-DIAL")] += 1
                    continue
                info = parse_info(subs, flags)
                info["source"] = fname
                add_info(cur_topic, info)
            elif typ == "SCPT":
                s = parse_scpt(subs)
                s["source"] = fname
                if s.get("deleted"):
                    scripts.pop(lc(s["id"]), None)
                else:
                    scripts[lc(s["id"])] = s
            elif typ == "CELL":
                parse_cells(cells, refs_table, move_log, subs, flags, fidx_of, fname)
            elif typ == "GMST":
                nm_ = next((cstr(d) for st, d in subs if st == "NAME"), None)
                sv_ = next((cstr(d) for st, d in subs if st == "STRV"), None)
                if nm_ and sv_ is not None:
                    gmsts[nm_] = sv_
                cnt["_skipped:GMST"] += 1
                continue
            elif typ == "GLOB":
                g = parse_glob(subs)
                globs[lc(g["id"])] = g
            elif typ == "FACT":
                g = parse_fact(subs)
                if g.get("deleted"):
                    facts.pop(lc(g["id"]), None)
                else:
                    facts[lc(g["id"])] = g
            elif typ == "PGRD":
                g = parse_pgrd(subs)
                key = (
                    ("i", g["cell"].lower())
                    if g["grid"] and (g["grid"] == [0, 0] and g["cell"])
                    else ("e", *(g["grid"] or (0, 0)))
                )
                # interior pathgrids have a name and grid (0,0)
                if g["cell"] and (g["grid"] or [0, 0]) == [0, 0]:
                    key = ("i", g["cell"].lower())
                elif g["cell"]:
                    key = ("e", *g["grid"])  # named exterior: keyed by grid
                if g.get("deleted"):
                    pgrds.pop(key, None)
                else:
                    pgrds[key] = g
            elif typ == "LAND":
                g = parse_land(subs)
                if g["grid"] is None:
                    unknown[("LAND", "no-INTV")] += 1
                else:
                    k = tuple(g["grid"])
                    if g.get("deleted"):
                        lands.pop(k, None)
                    elif k in lands and g["h17"] is None:
                        pass
                    else:
                        lands[k] = g
            elif typ in SIMPLE_TYPES:
                o = parse_object(typ, subs, flags)
                o["source"] = fname
                k = (typ, lc(o["id"] or ""))
                if o.get("deleted"):
                    objects.pop(k, None)
                else:
                    if k in objects:
                        o["overrides"] = objects[k].get("overrides", []) + [objects[k]["source"]]
                    objects[k] = o
            else:
                cnt["_skipped:" + typ] += 1
        # apply moved references (MVRF): ref now belongs to target cell
        for rk, tgt, _srck in move_log:
            if rk in refs_table and tgt is not None:
                ck, ref = refs_table[rk]
                tk = ("e", tgt[0], tgt[1])
                if ck != tk and tk in cells:
                    ref["moved_from"] = list(ck[1:]) if ck[0] == "e" else ck[1]
                    refs_table[rk] = (tk, ref)
        counts_per_file[fname] = {k: v for k, v in cnt.items()}
        loaded.append(fname)

    # --- journal / dialogue split
    journal, dialogue = [], []
    for t in topics.values():
        if t.get("deleted"):
            continue
        typ = DIAL_TYPES.get(t["type_num"], "unknown_%s" % t["type_num"])
        if typ == "journal":
            stages = []
            for inf in t["infos"]:
                stages.append(
                    {
                        "info_id": inf["id"],
                        "index": inf.get("disposition"),
                        "text": inf["text"],
                        "quest_name": inf["quest_name"],
                        "finished": inf["quest_finished"],
                        "restart": inf["quest_restart"],
                        "source": inf["source"],
                        "result_script": inf["result_script"],
                    }
                )
            qn = next((s["text"] for s in stages if s["quest_name"]), None)
            journal.append({"quest_id": t["id"], "origin": t["origin"], "quest_name": qn, "stages": stages})
        else:
            for inf in t["infos"]:
                dialogue.append(
                    {
                        "info_id": inf["id"],
                        "topic": t["id"],
                        "type": typ,
                        "text": inf["text"],
                        "sound": inf["sound"],
                        "actor": inf["actor"],
                        "race": inf["race"],
                        "class": inf["cls"],
                        "faction": inf["faction"],
                        "faction_none": inf["faction_none"],
                        "rank": inf["rank"],
                        "cell": inf["cell"],
                        "pc_faction": inf["pc_faction"],
                        "pc_rank": inf["pc_rank"],
                        "sex": inf["sex"],
                        "disposition": inf["disposition"],
                        "conditions": inf["conditions"],
                        "result_script": inf["result_script"],
                        "source": inf["source"],
                        "prev": inf["prev"],
                        "next": inf["next"],
                    }
                )
    # --- cells: attach refs and pathgrids
    for c in cells.values():
        c["refs"] = []
    for ck, ref in refs_table.values():
        c = cells.get(ck)
        if c is None:
            unknown[("CELL", "ref-in-missing-cell")] += 1
            continue
        c["refs"].append(ref)
    orphan_pg = 0
    for k, g in pgrds.items():
        c: dict[str, Any] | None = cells.get(k)
        if c is None:
            orphan_pg += 1
            continue
        c["pathgrid_points"], c["pathgrid_edges"] = g["points"], g["edges"]
    cell_list = []
    for c in cells.values():
        c["id"] = c["name"] if c["interior"] else "%d,%d" % tuple(c["grid"])
        c["display_name"] = c["name"] or (c["region"] if not c["interior"] else "") or None
        c.setdefault("pathgrid_points", 0)
        c.setdefault("pathgrid_edges", 0)
        cell_list.append(c)
    cell_list.sort(key=lambda c: (not c["interior"], c["name"].lower(), c["grid"] or [0, 0]))
    # --- OpenMW translation files: <esm basename>.cel = "<cell name in the ESM> TAB <translated cell name>"
    datadirs_ = a.data or cfg["data"]
    cel = {}
    cel_files = {}
    for fname in a.plugins:
        base = os.path.splitext(fname)[0] + ".cel"
        cp_ = loadorder.find_file(datadirs_, base)
        if not cp_:
            continue
        enc_ = ENCODINGS[file_info[fname]["encoding"]]
        n_ = 0
        with open(cp_, "rb") as f_:
            for line in f_.read().decode(enc_, errors="replace").splitlines():
                if "\t" in line:
                    k_, v_ = line.split("\t", 1)
                    if k_.strip() and v_.strip():
                        cel[k_.strip()] = v_.strip()
                        n_ += 1
        cel_files[base] = {"path": cp_, "entries": n_}
    # --- write
    sizes = {}
    sizes["gmst.json"] = dumpj(os.path.join(a.out, "gmst.json"), gmsts)
    sizes["cel.json"] = dumpj(os.path.join(a.out, "cel.json"), cel)
    sizes["journal.json"] = dumpj(os.path.join(a.out, "journal.json"), journal)
    sizes["dialogue.json"] = dumpj(os.path.join(a.out, "dialogue.json"), dialogue)
    sizes["scripts.json"] = dumpj(
        os.path.join(a.out, "scripts.json"), [{k: v for k, v in s.items()} for s in scripts.values()]
    )
    sizes["cells.json"] = dumpj(os.path.join(a.out, "cells.json"), cell_list)
    sizes["objects.json"] = dumpj(os.path.join(a.out, "objects.json"), list(objects.values()))
    sizes["globals.json"] = dumpj(os.path.join(a.out, "globals.json"), list(globs.values()))
    sizes["factions.json"] = dumpj(os.path.join(a.out, "factions.json"), list(facts.values()))
    sizes["pathgrids.json"] = dumpj(
        os.path.join(a.out, "pathgrids.json"),
        [
            {
                "cell": g["cell"],
                "grid": g["grid"] if not g["cell"] or g["grid"] != [0, 0] else None,
                "points": g["points"],
                "edges": g["edges"],
                "matched_cell": k in cells,
            }
            for k, g in pgrds.items()
        ],
    )
    sizes["pathgrids_full.json"] = dumpj(
        os.path.join(a.out, "pathgrids_full.json"),
        [
            {
                "cell": g["cell"],
                "key": ("i:" + g["cell"].lower()) if k[0] == "i" else "e:%d,%d" % k[1:],
                "grid": None if k[0] == "i" else list(k[1:]),
                "points": g["pts"],
                "edges": g["edge_list"],
            }
            for k, g in pgrds.items()
        ],
    )
    sizes["land.json"] = dumpj(
        os.path.join(a.out, "land.json"), [{"grid": list(k), "h17": g["h17"]} for k, g in lands.items()]
    )
    live_refs = sum(1 for c in cell_list for r in c["refs"] if not r["deleted"])
    manifest = {
        "load_order": loaded,
        "locale": locale,
        "encoding": main_enc,
        "files": file_info,
        "cfg": {"path": a.cfg, "encoding": cfg_enc, "data": cfg["data"]},
        "cel_files": cel_files,
        "records_per_file": counts_per_file,
        "unhandled_subrecords": {"%s.%s" % k: v for k, v in sorted(unknown.items())},
        "orphan_pathgrids": orphan_pg,
        "land_cells": len(lands),
        "file_sizes": sizes,
        "totals": {
            "journal_quests": len(journal),
            "journal_stages": sum(len(q["stages"]) for q in journal),
            "dialogue_infos": len(dialogue),
            "scripts": len(scripts),
            "cells": len(cell_list),
            "refs_live": live_refs,
            "refs_deleted": sum(1 for c in cell_list for r in c["refs"] if r["deleted"]),
            "objects": len(objects),
        },
    }
    dumpj(os.path.join(a.out, "manifest.json"), manifest)
    print(json.dumps(manifest["totals"], indent=1))
    print("unhandled:", manifest["unhandled_subrecords"])
    if a.locale_ref and locale != "en":
        if not a.ref_data:
            raise SystemExit(
                "--locale-ref needs --ref-data DIR or WF_REF_DATA (English Data Files); or use --all"
            )
        import subprocess

        cmd = (
            [sys.executable, os.path.abspath(__file__), "--data", a.ref_data, "--plugins"]
            + a.plugins
            + ["--out", REF_OUT, "--encoding", "win1252"]
        )
        print("extracting English reference:", " ".join(cmd))
        subprocess.run(cmd, check=True)


if __name__ == "__main__":
    main()
