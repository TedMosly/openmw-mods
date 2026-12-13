"""Share quest data and condition logic between the generator and validator."""

from __future__ import annotations

import json
import operator
import os
import re
import time
from collections import defaultdict
from pathlib import Path
from typing import TYPE_CHECKING, Any, overload

if TYPE_CHECKING:
    from collections.abc import Callable, Iterable, Iterator, Sequence

Record = dict[str, Any]

ROOT = Path(__file__).resolve().parents[1]
# One generator process builds ONE locale, chosen by the env var WF_LOCALE (default "en");
# tools/build_all.sh loops over the locales.
LOC = os.environ.get("WF_LOCALE") or "en"
RAW = ROOT / "build" / ("raw_" + LOC)  # extract of that locale's load order
RAW_EN = ROOT / "build" / "raw_en"  # English reference (the locale-map reference for every other locale)
SHARED_CACHE = ROOT / "build" / "cache"  # locale-independent caches (baseline_pass1.json ...)
CACHE = SHARED_CACHE / LOC  # per-locale caches
REPORTS = ROOT / "build" / "reports" / LOC
OUT = ROOT / "mod" / "scripts" / "wayfinder" / "data" / LOC  # generated Lua modules of this locale
CACHE.mkdir(parents=True, exist_ok=True)
REPORTS.mkdir(parents=True, exist_ok=True)
INF = float("inf")


_MAN = {}


def manifest() -> Record:
    """Read and cache the active extract's manifest."""
    if "m" not in _MAN:
        try:
            _MAN["m"] = json.loads((RAW / "manifest.json").read_text(encoding="utf-8"))
        except OSError:
            _MAN["m"] = {}
    return _MAN["m"]


def locale() -> str:
    """Read the active edition's language code."""
    return str(manifest().get("locale", "en"))


def has_ref() -> bool:
    """Check whether a separate English journal is available."""
    return locale() != "en" and (RAW_EN / "journal.json").exists()


@overload
def lc(s: str) -> str: ...
@overload
def lc(s: None) -> None: ...
def lc(s: str | None) -> str | None:
    """Lowercase a record identifier while preserving missing values."""
    return s.lower() if isinstance(s, str) else s


def num(v: str | float | None) -> float | None:
    """Parse a numeric field and preserve integral values."""
    if v is None:
        return None
    if isinstance(v, (int, float)):
        return v
    try:
        f = float(v)
        return int(f) if f == int(f) else f
    except (TypeError, ValueError):
        return None


## World objects and placements
def _load_json_retry(path: Path, tries: int = 12) -> list[Record]:
    """Another track may be re-writing the raw JSON while we run: retry on a half-written file."""
    for _ in range(tries):
        data = _read_snapshot(path)
        if data is not None:
            return data
        time.sleep(5)
    return json.loads(Path(path).read_text(encoding="utf-8"))


def cell_names(raw: Path) -> dict[str, str]:
    """Read the optional cell name translations indexed by case-insensitive ESM name."""
    source = raw / "cel.json"
    if not source.exists():
        return {}
    names = json.loads(source.read_text(encoding="utf-8"))
    return {str(k).lower(): str(v) for k, v in names.items()}


def _read_snapshot(path: Path) -> list[Record] | None:
    try:
        return json.loads(Path(path).read_text(encoding="utf-8"))
    except json.JSONDecodeError:
        return None


def _cell_placements(cells: list[Record]) -> tuple[Any, ...]:
    place = defaultdict(list)
    interiors = {}
    ext_named = {}  # lower name -> (gx, gy)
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
    return place, interiors, ext_named


def load_world() -> Record:
    """Share quest data and condition logic between the generator and validator.

    objs: id_l -> record (with orig id); place: id_l -> [(space, x, y, z, cell_l)]; interiors:
    lower->orig name.
    """
    CACHE.mkdir(parents=True, exist_ok=True)
    srcs = [RAW / f for f in ("cells.json", "objects.json", "scripts.json", "cel.json")]
    objects = _load_json_retry(srcs[1])
    objs = {}
    for o in objects:
        if o.get("deleted"):
            continue
        objs[lc(o["id"])] = o
    place, interiors, ext_named = _cell_placements(_load_json_retry(srcs[0]))
    holders = defaultdict(list)
    for k, o in objs.items():
        for it in o.get("inventory") or []:
            holders[lc(it["id"])].append(k)
    _refs = {i: [(sp, x, y, z) for sp, x, y, z, _c in v] for i, v in place.items()}
    for i, v in spawn_placements(objects, _load_json_retry(RAW / "scripts.json"), _refs, interiors).items():
        place[i].extend((sp, x, y, z, "spawn:{!s}".format(src or "")) for sp, x, y, z, src in v)
    cel = cell_names(RAW)
    typed = defaultdict(dict)  # CLAS / RACE / REGN / FACT ... display names by (type, id lower)
    for o in objects:
        if o["type"] in ("CLAS", "RACE", "REGN") and not o.get("deleted"):
            typed[o["type"]][lc(o["id"])] = o.get("name") or o["id"]
    return {
        "objs": objs,
        "place": dict(place),
        "interiors": interiors,
        "ext_named": ext_named,
        "holders": dict(holders),
        "cel": cel,
        "typed": dict(typed),
    }


def _leveled_spawns(
    by_id: dict[str, Record], refs: Record, add: Callable[[str, Sequence[Any] | None, str], None]
) -> None:
    # leveled lists (nested lists resolved by walking down)
    def leaves(i: str, seen: set[str]) -> Iterator[str]:
        o = by_id.get(i)
        if o is not None and o["type"] in ("LEVC", "LEVI", "LEVN") and i not in seen:
            seen.add(i)
            for e in o.get("entries") or []:
                yield from leaves(lc(e["id"]), seen)
        elif o is not None:
            yield i

    for i, o in by_id.items():
        if o["type"] in ("LEVC", "LEVI", "LEVN") and refs.get(i):
            for leaf in leaves(i, set()):
                if leaf != i:
                    add(leaf, refs[i], i)


def _script_spawns(
    by_id: dict[str, Record],
    refs: Record,
    scripts: list[Record],
    add: Callable[[str, Sequence[Any] | None, str], None],
) -> None:
    hosts = defaultdict(list)
    for i, o in by_id.items():
        if o.get("script"):
            hosts[lc(o["script"])].append(i)
    pat = re.compile(r'(?:"?([^"\n>]+?)"?\s*->\s*)?placeatme\s*,?\s*"?([^"\s,]+)"?', re.IGNORECASE)
    for sc in scripts:
        t = sc.get("text") or ""
        for m in pat.finditer(t):
            ref, what = lc(m.group(1).strip()) if m.group(1) else None, lc(m.group(2))
            if what not in by_id or what in refs:
                continue
            srcs = (
                [ref]
                if ref is not None and ref != "player"
                else ([] if ref == "player" else hosts.get(lc(sc["id"]), []))
            )
            for h in srcs:
                add(what, refs.get(h), h)


def spawn_placements(
    objects: list[Record], scripts: list[Record], refs: Record, interiors: Iterable[str] | None = None
) -> Record:
    """Find spawn positions for objects without direct placements.

    Where things that never appear in a cell record can be found.  objects: raw object records; scripts:
    raw script
    records; refs: id_l -> [(space, x, y, z)] of every placed reference; interiors: iterable of lowercase
    interior names.
    Returns id_l -> [(space, x, y, z, source_id_l)] for ids that have no placement of their own:
      - leveled creature/NPC/item lists: every entry (recursively) is found where the list itself is
      placed (spawn points)
      - `<ref>->PlaceAtMe X` / unqualified `PlaceAtMe X` in a script carried by objects: X spawns at <ref>
      / at the host
      - `PlaceItem X "cell" x y z`: exact position (PlaceAtPC is deliberately ignored: it appears next to
      the player).
    """
    interiors = set(interiors or [])
    by_id = {lc(o["id"]): o for o in objects if not o.get("deleted")}
    out = defaultdict(list)

    def add(i: str, src_pts: Sequence[Any] | None, src: str) -> None:
        if i in refs or src_pts is None:
            return
        for sp, x, y, z in src_pts:
            out[i].append((sp, x, y, z, src))

    _leveled_spawns(by_id, refs, add)
    _script_spawns(by_id, refs, scripts, add)
    pit = re.compile(
        r'placeitem\s*,?\s*"?([^"\s,]+)"?\s*,?\s*"([^"]*)"\s*,?\s*(-?[\d.]+)\s*,?\s*(-?[\d.]+)\s*,?\s*(-?[\d.]+)',
        re.IGNORECASE,
    )
    for sc in scripts:
        t = sc.get("text") or ""
        for m in pit.finditer(t):
            what, cell = lc(m.group(1)), lc(m.group(2))
            if what in by_id and what not in refs:
                sp = cell if cell in interiors else "@ext"
                out[what].append((sp, float(m.group(3)), float(m.group(4)), float(m.group(5)), None))
    return dict(out)


# ------------------------------------------------------------------ condition model
COMPARISONS = {
    "==": operator.eq,
    "!=": operator.ne,
    ">": operator.gt,
    ">=": operator.ge,
    "<": operator.lt,
    "<=": operator.le,
}


def cmp_op(a: float, op: str, b: float) -> bool | None:
    """Evaluate a comparison or return None for an unknown operator."""
    compare = COMPARISONS.get(op)
    return bool(compare(a, b)) if compare is not None else None


def norm_dlg_cond(c: Record) -> Record:
    """Convert an INFO condition to the shared condition model."""
    k = c["kind"]
    d = {"k": k, "op": c["op"], "val": num(c["value"]), "src": "info"}
    if k == "function":
        d["fn"] = c.get("function")
        d["name"] = None
    else:
        d["fn"] = None
        d["name"] = lc(c.get("name"))
    return d


def ckey(c: Record) -> tuple[Any, ...]:
    """Build a stable comparison key for a condition."""
    return (c["k"], c.get("name"), c.get("fn"), c["op"], c["val"])


def bounds(conds: list[Record], qid: str) -> tuple[float | None, float | None]:
    """(lo, hi) integer window implied by the journal conds on qid (None = unbounded)."""
    lo: float | None = None
    hi: float | None = None
    for c in conds:
        if c["k"] != "journal" or c.get("name") != qid or c["val"] is None:
            continue
        v, op = float(c["val"]), c["op"]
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


def eval_journal(c: Record, lo: float | None, hi: float | None) -> bool | None:
    """Three-valued: does cond c hold for every x in [lo, hi] (True), for none (False), else None."""
    v, op = c["val"], c["op"]
    if v is None:
        return None
    lo = -INF if lo is None else lo
    hi = INF if hi is None else hi
    if op in ("!=", "=="):
        if lo == hi:
            return cmp_op(lo, op, v)
        return None if lo <= v <= hi else bool(op == "!=")
    lower = cmp_op(lo, op, v)
    upper = cmp_op(hi, op, v)
    return lower if lower == upper else None


def window_class(
    conds: list[Record], qid: str, s: int, stages: Sequence[int] = (), n: int | None = None
) -> tuple[float, str]:
    """Score the journal window for one quest.

    Gate class of the own-index window at state s: (score, label). 0 = no own gate.
    stages = sorted stage indices of the quest, n = index the trigger sets (used to judge how 'near' a
    loose gate is).
    """
    lo, hi = bounds(conds, qid)
    if lo is None and hi is None:
        return 0, "none"

    def between(a: float, b: float) -> int:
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


def _english_journal(quests: dict[str, Record]) -> None:
    if has_ref():
        # grouping, file names and the text heuristics are done on the ENGLISH reference (ids / indices
        # are identical in
        # every localisation); `name`/`texts` stay in the active language for display.
        for q in json.loads((RAW_EN / "journal.json").read_text(encoding="utf-8")):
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


def load_journal() -> dict[str, Record]:
    """Index journal stages by quest and stage number."""
    j = json.loads((RAW / "journal.json").read_text(encoding="utf-8"))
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
    _english_journal(quests)
    for q in quests.values():
        for d in q["stages"].values():
            d.setdefault("etexts", d["texts"])
    return quests


def sanitize(s: str) -> str:
    """Convert a quest name to a nonempty group identifier."""
    s = re.sub(r"[^a-z0-9]+", "_", s.lower()).strip("_")
    return s or "q"


def _group_names(quests: dict[str, Record]) -> dict[Any, Any]:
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
    return by_name


def make_groups(quests: dict[str, Record]) -> tuple[dict[str, Record], dict[str, str]]:
    """Group related quests and index each member by its group."""
    by_name = _group_names(quests)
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
            key = f"{base!s}_{int(i)}"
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
