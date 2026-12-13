"""Shared data model for the Wayfinder quest generator and validator: raw-JSON loading, indexes, condition logic."""

import json
import os
import pickle
import re
from collections import defaultdict
from typing import Any

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
# One generator process builds ONE locale, chosen by the env var WF_LOCALE (default "en"); tools/build_all.sh loops over the locales.
LOC = os.environ.get("WF_LOCALE") or "en"
RAW = os.path.join(ROOT, "build", "raw_" + LOC)  # extract of that locale's load order
RAW_EN = os.path.join(
    ROOT, "build", "raw_en"
)  # English reference (the locale-map reference for every other locale)
SHARED_CACHE = os.path.join(ROOT, "build", "cache")  # locale-independent caches (baseline_pass1.json ...)
CACHE = os.path.join(SHARED_CACHE, LOC)  # per-locale caches
REPORTS = os.path.join(ROOT, "build", "reports", LOC)
OUT = os.path.join(ROOT, "mod", "scripts", "wayfinder", "data", LOC)  # generated Lua modules of this locale
os.makedirs(CACHE, exist_ok=True)
os.makedirs(REPORTS, exist_ok=True)
INF = float("inf")


_MAN = {}


def manifest():
    if "m" not in _MAN:
        try:
            _MAN["m"] = json.load(open(os.path.join(RAW, "manifest.json"), encoding="utf-8"))
        except OSError:
            _MAN["m"] = {}
    return _MAN["m"]


def locale():
    return manifest().get("locale", "en")


def has_ref():
    return locale() != "en" and os.path.exists(os.path.join(RAW_EN, "journal.json"))


def lc(s):
    return s.lower() if isinstance(s, str) else s


def num(v):
    if isinstance(v, (int, float)):
        return v
    try:
        f = float(v)
        return int(f) if f == int(f) else f
    except (TypeError, ValueError):
        return None


# ------------------------------------------------------------------ world (objects + placements)
def _load_json_retry(path, tries=12):
    """Another track may be re-writing the raw JSON while we run: retry on a half-written file."""
    import time

    for _i in range(tries):
        try:
            return json.load(open(path))
        except json.JSONDecodeError:
            time.sleep(5)
    return json.load(open(path))


def load_world():
    """objs: id_l -> record (with orig id); place: id_l -> [(space, x, y, z, cell_l)]; interiors: lower->orig name."""
    os.makedirs(CACHE, exist_ok=True)
    cp = os.path.join(CACHE, "quest_world.pkl")
    srcs = [os.path.join(RAW, f) for f in ("cells.json", "objects.json", "scripts.json", "cel.json")]
    stamp = [os.path.getmtime(p) for p in srcs]
    if os.path.exists(cp):
        try:
            d = pickle.load(open(cp, "rb"))
            if d.get("stamp") == stamp:
                return d
        except Exception:
            pass
    objects = _load_json_retry(srcs[1])
    objs = {}
    for o in objects:
        if o.get("deleted"):
            continue
        objs[lc(o["id"])] = o
    cells = _load_json_retry(srcs[0])
    place = defaultdict(list)
    interiors = {}
    ext_named = {}  # lower name -> (gx, gy)
    holders = defaultdict(list)  # item id -> [holder ids]
    for c in cells:
        if c["interior"]:
            nm = c["name"] or ""
            cl = nm.lower()
            interiors[cl] = nm
            space, cell_l = cl, cl
        else:
            space = "@ext"
            nm = c.get("name") or ""
            cell_l = (nm or c.get("region") or "").lower()
            if nm:
                ext_named.setdefault(nm.lower(), (nm, tuple(c["grid"])))
        for r in c["refs"]:
            if r.get("deleted") or not r.get("pos"):
                continue
            p = r["pos"]
            place[lc(r["id"])].append((space, p[0], p[1], p[2], cell_l))
    for k, o in objs.items():
        for it in o.get("inventory") or []:
            holders[lc(it["id"])].append(k)
    _refs = {i: [(sp, x, y, z) for sp, x, y, z, _c in v] for i, v in place.items()}
    for i, v in spawn_placements(
        objects, _load_json_retry(os.path.join(RAW, "scripts.json")), _refs, interiors
    ).items():
        place[i].extend((sp, x, y, z, "spawn:%s" % (src or "")) for sp, x, y, z, src in v)
    cel = {k.lower(): v for k, v in _load_json_retry(srcs[3]).items()} if os.path.exists(srcs[3]) else {}
    typed = defaultdict(dict)  # CLAS / RACE / REGN / FACT ... display names by (type, id lower)
    for o in objects:
        if o["type"] in ("CLAS", "RACE", "REGN") and not o.get("deleted"):
            typed[o["type"]][lc(o["id"])] = o.get("name") or o["id"]
    d = {
        "stamp": stamp,
        "objs": objs,
        "place": dict(place),
        "interiors": interiors,
        "ext_named": ext_named,
        "holders": dict(holders),
        "cel": cel,
        "typed": dict(typed),
    }
    pickle.dump(d, open(cp, "wb"))
    return d


def spawn_placements(objects, scripts, refs, interiors=None):
    """Where things that never appear in a cell record can be found.  objects: raw object records; scripts: raw script
    records; refs: id_l -> [(space, x, y, z)] of every placed reference; interiors: iterable of lowercase interior names.
    Returns id_l -> [(space, x, y, z, source_id_l)] for ids that have no placement of their own:
      - leveled creature/NPC/item lists: every entry (recursively) is found where the list itself is placed (spawn points)
      - `<ref>->PlaceAtMe X` / unqualified `PlaceAtMe X` in a script carried by objects: X spawns at <ref> / at the host
      - `PlaceItem X "cell" x y z`: exact position (PlaceAtPC is deliberately ignored: it appears next to the player).
    """
    interiors = set(interiors or [])
    by_id = {lc(o["id"]): o for o in objects if not o.get("deleted")}
    out = defaultdict(list)

    def add(i, src_pts, src):
        if i in refs or not src_pts:
            return
        for sp, x, y, z in src_pts:
            out[i].append((sp, x, y, z, src))

    # leveled lists (nested lists resolved by walking down)
    def leaves(i, seen):
        o = by_id.get(i)
        if o and o["type"] in ("LEVC", "LEVI", "LEVN") and i not in seen:
            seen.add(i)
            for e in o.get("entries") or []:
                yield from leaves(lc(e["id"]), seen)
        elif o:
            yield i

    for i, o in by_id.items():
        if o["type"] in ("LEVC", "LEVI", "LEVN") and refs.get(i):
            for leaf in leaves(i, set()):
                if leaf != i:
                    add(leaf, refs[i], i)
    hosts = defaultdict(list)
    for i, o in by_id.items():
        if o.get("script"):
            hosts[lc(o["script"])].append(i)
    pat = re.compile(r'(?:"?([^"\n>]+?)"?\s*->\s*)?placeatme\s*,?\s*"?([^"\s,]+)"?', re.IGNORECASE)
    pit = re.compile(
        r'placeitem\s*,?\s*"?([^"\s,]+)"?\s*,?\s*"([^"]*)"\s*,?\s*(-?[\d.]+)\s*,?\s*(-?[\d.]+)\s*,?\s*(-?[\d.]+)',
        re.IGNORECASE,
    )
    for sc in scripts:
        t = sc.get("text") or ""
        for m in pat.finditer(t):
            ref, what = lc(m.group(1).strip()) if m.group(1) else None, lc(m.group(2))
            if what not in by_id or what in refs:
                continue
            srcs = (
                [ref] if ref and ref != "player" else ([] if ref == "player" else hosts.get(lc(sc["id"]), []))
            )
            for h in srcs:
                add(what, refs.get(h), h)
        for m in pit.finditer(t):
            what, cell = lc(m.group(1)), lc(m.group(2))
            if what in by_id and what not in refs:
                sp = cell if cell in interiors else "@ext"
                out[what].append((sp, float(m.group(3)), float(m.group(4)), float(m.group(5)), None))
    return dict(out)


# ------------------------------------------------------------------ condition model
def cmp_op(a, op, b):
    if op == "==":
        return a == b
    if op == "!=":
        return a != b
    if op == ">":
        return a > b
    if op == ">=":
        return a >= b
    if op == "<":
        return a < b
    if op == "<=":
        return a <= b
    return None


def norm_dlg_cond(c):
    k = c["kind"]
    d = {"k": k, "op": c["op"], "val": num(c["value"]), "src": "info"}
    if k == "function":
        d["fn"] = c.get("function")
        d["name"] = None
    else:
        d["fn"] = None
        d["name"] = lc(c.get("name"))
    return d


def ckey(c):
    return (c["k"], c.get("name"), c.get("fn"), c["op"], c["val"])


def bounds(conds, qid):
    """(lo, hi) integer window implied by the journal conds on qid (None = unbounded)."""
    lo, hi = None, None
    for c in conds:
        if c["k"] != "journal" or c.get("name") != qid or c["val"] is None:
            continue
        v, op = c["val"], c["op"]
        if op == "==":
            lo = v if lo is None else max(lo, v)
            hi = v if hi is None else min(hi, v)
        elif op == ">=":
            lo = v if lo is None else max(lo, v)
        elif op == ">":
            lo = v + 1 if lo is None else max(lo, v + 1)
        elif op == "<=":
            hi = v if hi is None else min(hi, v)
        elif op == "<":
            hi = v - 1 if hi is None else min(hi, v - 1)
    return lo, hi


def eval_journal(c, lo, hi):
    """Three-valued: does cond c hold for every x in [lo, hi] (True), for none (False), else None."""
    v, op = c["val"], c["op"]
    if v is None:
        return None
    lo = -INF if lo is None else lo
    hi = INF if hi is None else hi
    if op == "!=":
        if lo == hi:
            return lo != v
        return None if lo <= v <= hi else True
    if op == "==":
        if lo == hi:
            return lo == v
        return None if lo <= v <= hi else False
    if op == ">=":
        return True if lo >= v else (False if hi < v else None)
    if op == ">":
        return True if lo > v else (False if hi <= v else None)
    if op == "<=":
        return True if hi <= v else (False if lo > v else None)
    if op == "<":
        return True if hi < v else (False if lo >= v else None)
    return None


def window_class(conds, qid, s, stages=(), n=None):
    """Gate class of the own-index window at state s: (score, label). 0 = no own gate.
    stages = sorted stage indices of the quest, n = index the trigger sets (used to judge how 'near' a loose gate is).
    """
    lo, hi = bounds(conds, qid)
    if lo is None and hi is None:
        return 0, "none"

    def between(a, b):
        return len([k for k in stages if a < k <= b])

    if lo is not None and hi is not None and lo == hi:
        return 400, "eq"
    if lo is not None and hi is None:
        if lo >= s:
            return 330, "ge_tight"
        d = between(lo, s)
        return max(150, 300 - 15 * d), ("ge_tight" if d <= 1 else "ge_loose")
    if lo is not None and hi is not None:
        return 250 - min(hi - lo, 50), "range"
    d = between(s, n) if n is not None else 5
    return 220 - 10 * min(d, 10), "upper"


# ------------------------------------------------------------------ journal model
MAINLAND_PLUGINS = frozenset({"tr_mainland.esm", "tr_factions.esp"})


def load_journal():
    j = json.load(open(os.path.join(RAW, "journal.json")))
    quests: dict[str, dict[str, Any]] = {}
    for q in j:
        qid = lc(q["quest_id"])
        st = {}
        name = q.get("quest_name")
        for s in q["stages"]:
            if s["quest_name"]:
                name = name or s["text"]
                continue
            d = st.setdefault(s["index"], {"finished": False, "restart": False, "texts": [], "src": []})
            d["finished"] |= bool(s["finished"])
            d["restart"] |= bool(s["restart"])
            d["texts"].append(s["text"])
        # Preserve the first DIAL owner even when later plugins change individual INFOs.
        mainland = (q.get("origin") or "").lower() in MAINLAND_PLUGINS
        quests[qid] = {
            "mainland": mainland,
            "id": q["quest_id"],
            "idl": qid,
            "name": name,
            "name_en": name,
            "stages": st,
        }
    if has_ref():
        # grouping, file names and the text heuristics are done on the ENGLISH reference (ids / indices are identical in
        # every localisation); `name`/`texts` stay in the active language for display.
        for q in json.load(open(os.path.join(RAW_EN, "journal.json"), encoding="utf-8")):
            qid = lc(q["quest_id"])
            if qid not in quests:
                continue
            en_name = q.get("quest_name")
            ets = {}
            for s_ in q["stages"]:
                if s_["quest_name"]:
                    en_name = en_name or s_["text"]
                    continue
                ets.setdefault(s_["index"], []).append(s_["text"])
            quests[qid]["name_en"] = en_name
            for idx, d in quests[qid]["stages"].items():
                d["etexts"] = ets.get(idx, d["texts"])
    for q in quests.values():
        for d in q["stages"].values():
            d.setdefault("etexts", d["texts"])
    return quests


def sanitize(s):
    s = re.sub(r"[^a-z0-9]+", "_", s.lower()).strip("_")
    return s or "q"


def make_groups(quests):
    by_name = defaultdict(list)
    for qid, q in quests.items():
        if q["name"]:
            title = (q.get("name_en") or q["name"]).strip().lower()
            # TR_Factions extends the existing Telvanni vote. Keep its seven
            # journal IDs in that group without merging unrelated mainland titles.
            mainland = q.get("mainland", False)
            if qid.startswith("tr_b7_") and "b7_telvannihort" in quests and title == "telvanni hortator":
                mainland = False
            by_name[(mainland, title)].append(qid)
    groups, qgroup = {}, {}
    for (mainland, nm), members in sorted(by_name.items()):
        ids = sorted(members)
        if len(ids) == 1:
            key = ids[0]
        else:
            key = sanitize(nm)
            if mainland and (False, nm) in by_name:
                key = "tr_mainland_" + key
            if key in quests and key not in ids:
                key += "_group"
        base, i = key, 2
        while key in groups:
            key = "%s_%d" % (base, i)
            i += 1
        groups[key] = {"name": quests[ids[0]]["name"], "ids": ids, "hidden": False}
        for i_ in ids:
            qgroup[i_] = key
    for qid, q in sorted(quests.items()):
        if qid in qgroup:
            continue
        key = qid
        while key in groups:
            key += "_h"
        groups[key] = {"name": q["id"], "ids": [qid], "hidden": True}
        qgroup[qid] = key
    return groups, qgroup
