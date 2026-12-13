"""Extract journal triggers from dialogue and scripts."""

from __future__ import annotations

import json
import re
from collections import Counter, defaultdict
from typing import TYPE_CHECKING, Any

import locale_map
import mwscript
from qmodel import MAINLAND_PLUGINS, RAW, ckey, eval_journal, has_ref, lc, norm_dlg_cond, num

if TYPE_CHECKING:
    from collections.abc import Sequence
    from typing import Self

Record = dict[str, Any]

MAX_CHAIN_DEPTH = 4
HOST_DEPTH = 2

GREETING_ORDER = re.compile(r"^greeting (\d+)$")


class Info:
    """A dialogue INFO with parsed result script and topic position."""

    d: Record
    spec: Record
    id: str
    topic: str
    text: str
    tl: str
    type: str
    gkey: str
    order: int
    choices: list[tuple[str, int]]
    sc: mwscript.Script | None
    conds: list[Record]
    __slots__ = ("choices", "conds", "d", "gkey", "id", "order", "sc", "spec", "text", "tl", "topic", "type")


def speaker_spec(d: Record) -> Record:
    """Speaker filter of an INFO: fields + not_* conditions."""
    s: dict[str, Any] = {
        "actor": lc(d["actor"]),
        "race": lc(d["race"]),
        "cls": lc(d["class"]),
        "faction": lc(d["faction"]),
        "faction_none": bool(d.get("faction_none")),
        "cell": lc(d["cell"]),
        "sex": d.get("sex"),
        "rank": d.get("rank", -1),
        "pc_faction": lc(d["pc_faction"]),
        "pc_rank": d.get("pc_rank", -1),
        "disp": d.get("disposition") or 0,
        "not_id": set(),
        "not_faction": set(),
        "not_class": set(),
        "not_race": set(),
        "not_cell": set(),
    }
    for c in d["conditions"]:
        k = c["kind"]
        if k in ("not_id", "not_faction", "not_class", "not_race", "not_cell"):
            s[k].add(lc(c.get("name")))
    return s


class Txt(str):
    """Extract journal triggers from dialogue and scripts.

    A choice text in the active language carrying the English reference text in `.en` (used by text
    heuristics only).
    """

    __slots__ = ("en",)
    en: str

    def __new__(cls, text: str, en: str) -> Self:
        """Attach the English reference label to a localized choice."""
        o = super().__new__(cls, text)
        o.en = en
        return o


def _link_choices(d: Record, i: Info, pairs: list[Any]) -> None:
    # Conditional blocks may reuse a choice number with different labels.
    # A number-only map would overwrite every earlier branch.
    if d["source"].lower() in MAINLAND_PLUGINS:
        labels = defaultdict(list)
        for n, label, _ in pairs:
            labels[n].append(label)
        counts = Counter(n for _, n in i.choices)
        used = Counter()
        linked: list[tuple[str, int]] = []
        for t, n in i.choices:
            label = labels[n][used[n]] if len(labels[n]) == counts[n] else t
            used[n] += 1
            linked.append((Txt(t, label), n))
        i.choices = linked
    else:
        en = {n: t for n, t, a in pairs}
        i.choices = [(Txt(t, en.get(n, t)), n) for t, n in i.choices]


def load_dialogue() -> tuple[list[Info], dict[str, list[Info]]]:
    """Index dialogue entries by topic in engine order."""
    choice_en = locale_map.ensure()["choices"] if has_ref() else None
    dlg = json.loads((RAW / "dialogue.json").read_text(encoding="utf-8"))
    infos: list[Info] = []
    by_topic: dict[str, list[Info]] = defaultdict(list)
    for d in dlg:
        # Persuasion results are a separate DIAL family. A successful action can
        # advance a quest even if the player never selects another topic.
        persuasion = (
            d["type"] == "persuasion"
            and d["source"].lower() in MAINLAND_PLUGINS
            and d["topic"] in {"Bribe Success", "Intimidate Success", "Admire Success", "Taunt Success"}
        )
        if d["type"] not in ("topic", "greeting") and not persuasion:
            continue
        i = Info()
        i.d, i.id, i.topic, i.tl, i.type = d, d["info_id"], d["topic"], d["topic"].lower(), d["type"]
        i.text = d["text"]
        i.gkey = "@greeting" if d["type"] == "greeting" else i.tl
        i.sc = None
        i.conds = [
            norm_dlg_cond(c)
            for c in d["conditions"]
            if c["kind"] not in ("not_id", "not_faction", "not_class", "not_race", "not_cell")
        ]
        i.spec = speaker_spec(d)
        i.choices = []
        rs = d.get("result_script")
        if rs:
            i.sc = mwscript.parse_script(rs)
            i.choices = mwscript.choices(i.sc)
            if choice_en is not None and d["info_id"] in choice_en:
                pairs = choice_en[d["info_id"]]
                _link_choices(d, i, pairs)
        m = GREETING_ORDER.match(i.tl)
        i.order = int(m.group(1)) if m else 0
        infos.append(i)
        by_topic[i.gkey].append(i)
    for g, lst in by_topic.items():
        if g == "@greeting":
            lst.sort(key=lambda x: x.order)  # stable: Greeting 0..9, engine order inside each
    for lst in by_topic.values():
        for p, i in enumerate(lst):
            i.order = p
    return infos, by_topic


def _exclusions_cover(e: Record, t: Record) -> bool:
    for nk, f in (
        ("not_id", "actor"),
        ("not_faction", "faction"),
        ("not_class", "cls"),
        ("not_race", "race"),
        ("not_cell", "cell"),
    ):
        for x in e[nk]:
            if x in t[nk]:
                continue
            if t[f] is not None and t[f] != x:
                continue
            return False
    return True


def _rank_covers(e: Record, t: Record) -> bool:
    if e["pc_faction"] is not None:
        if e["pc_faction"] != t["pc_faction"]:
            return False
        if e["pc_rank"] != -1 and (t["pc_rank"] == -1 or t["pc_rank"] < e["pc_rank"]):
            return False
    return not e["disp"] > t["disp"]


def spec_covers(e: Record, t: Record) -> bool:
    """Check whether every speaker matching t also matches e."""
    for f in ("actor", "race", "cls", "faction", "cell"):
        if e[f] is not None and e[f] != t[f]:
            return False
    if e["faction_none"] and not t["faction_none"]:
        return False
    if e["sex"] is not None and e["sex"] != t["sex"]:
        return False
    if e["rank"] != -1 and (t["rank"] == -1 or t["rank"] < e["rank"]):
        return False
    if not _rank_covers(e, t):
        return False
    return _exclusions_cover(e, t)


def implied(ce: Record, tconds: list[Record], bnds: Record) -> bool:
    """Check whether a later INFO implies this earlier condition."""
    if ce["k"] == "journal":
        lo, hi = bnds.get(ce["name"], (None, None))
        return eval_journal(ce, lo, hi) is True
    k = ckey(ce)
    for c in tconds:
        if ckey(c) == k:
            return True
        # same function/var with a stronger comparison: handle >=/> on numbers
        if (
            c["k"] == ce["k"]
            and c.get("name") == ce.get("name")
            and c.get("fn") == ce.get("fn")
            and c["val"] is not None
            and ce["val"] is not None
            and c["op"] in (">=", ">", "==")
            and ce["op"] in (">=", ">")
        ):
            lo = c["val"] if c["op"] in (">=", "==") else c["val"] + 1
            need = ce["val"] if ce["op"] == ">=" else ce["val"] + 1
            if lo >= need:
                return True
    return False


# ------------------------------------------------------------------ choice parents
def _choice_candidates(info: Info, by_topic: dict[str, list[Info]], k: int) -> list[tuple[Info, str]]:
    cands: list[tuple[Info, str]] = []
    for p in by_topic[info.gkey]:
        if p is info:
            continue
        for text, n in p.choices:
            if n == k:
                cands.append((p, text))
    return cands


def _compat(a: str | None, p: Info) -> int:
    pa = p.spec["actor"]
    if a is not None and pa and a != pa:
        return 0
    if a is not None and pa:
        return 3
    if a is None and not pa:
        return 2
    return 1


def _scope_choices(
    info: Info, places: Record | None, a: str | None, picks: list[tuple[Info, str]]
) -> list[tuple[Info, str]]:
    # Prefer an explicit matching cell over generic scripted responses.
    if (
        places is not None
        and a is not None
        and info.d["source"].lower() in MAINLAND_PLUGINS
        and len(picks) > 1
    ):
        cells = {r[4] for r in places.get(a, ()) if r[4]}
        local = [
            (p, t)
            for p, t in picks
            if p.spec["cell"] and any(cell.startswith(p.spec["cell"]) for cell in cells)
        ]
        if local:
            picks = local
    if info.d["source"].lower() in MAINLAND_PLUGINS and len(picks) > 1:
        # Generic speakers can be scoped by a quest-specific local instead of
        # a cell (e.g. TR_m4_Bal_ArvsShadanVamp in the shared "go free" topic).
        def local_keys(i: Info) -> set[tuple[Any, ...]]:
            return {
                (c["name"], c["op"], c["val"])
                for c in i.conds
                if c["k"] == "local" and (c.get("name") or "").startswith("tr_m")
            }

        keys = local_keys(info)
        scoped = [(p, t) for p, t in picks if keys & local_keys(p)]
        if scoped:
            picks = scoped
    # several INFOs of one topic offer a choice number k (one per journal state).  The real parent is the one
    # for the same journal state as the child, so prefer parents that gate on a quest the child also gates on.
    child_q = {c["name"] for c in info.conds if c["k"] == "journal" and c.get("name")}
    if child_q and len(picks) > 1:
        shared = [
            (p, t)
            for p, t in picks
            if {c["name"] for c in p.conds if c["k"] == "journal" and c.get("name")} & child_q
        ]
        if shared:
            picks = shared
    return picks


def find_choice_parents(
    info: Info, by_topic: dict[str, list[Info]], places: Record | None = None
) -> list[tuple[Info, str]] | None:
    """For an INFO gated by `Choice == k`: list of (parent_info, choice text) for every compatible parent."""
    k = None
    for c in info.conds:
        if c["k"] == "function" and c["fn"] == "Choice" and c["op"] == "==" and c["val"] is not None:
            k = int(c["val"])
    if k is None:
        return None
    cands = _choice_candidates(info, by_topic, k)
    a = info.spec["actor"]

    scored = [(_compat(a, p), p, t) for p, t in cands]
    scored = [x for x in scored if x[0] > 0]
    if not scored:
        return []
    best = max(x[0] for x in scored)
    picks = [(p, t) for c, p, t in scored if c == best]
    # A shared choice number can occur in hundreds of unrelated cells.
    return _scope_choices(info, places, a, picks)


def inherit_chains(
    info: Info,
    by_topic: dict[str, list[Info]],
    limit: int = 6,
    places: Record | None = None,
    seen: Sequence[str] = (),
) -> list[tuple[list[Info], list[str]]]:
    """All parent chains: list of (parents root-first, choice texts root-first).

    [([], [])] when not a choice child.
    """
    ps = find_choice_parents(info, by_topic, places)
    if ps is None or len(seen) > MAX_CHAIN_DEPTH:
        return [([], [])]
    if not ps:
        return [([], [])]
    out = []
    for p, text in ps:
        if info.d["source"].lower() in MAINLAND_PLUGINS and p.id in seen:
            continue
        for pp, tt in inherit_chains(p, by_topic, limit, places, (*seen, info.id)):
            out.append(([*pp, p], [*tt, text]))
            if len(out) >= limit:
                return out
    return out or [([], [])]


# ------------------------------------------------------------------ guards -> conds
def guard_conds(guards: list[Record]) -> list[Record]:
    """Convert script branch guards to trigger conditions."""
    out = []
    for g in guards:
        k = g.get("k", "var")
        c = {
            "k": k,
            "op": g["op"],
            "val": num(g["val"]),
            "name": g.get("name"),
            "fn": g.get("fn"),
            "ref": g.get("ref"),
            "args": g.get("args", []),
            "src": "script",
        }
        if c["val"] is None and k != "var":
            c["k"] = "var"
            c["name"] = g.get("fn")
        if c["k"] == "var":
            c["name"] = g.get("name") or g.get("fn")
        out.append(c)
    return out


def positive(c: Record) -> bool:
    """Check whether a condition requires a positive event count."""
    v = c["val"]
    if v is None:
        return False
    op = c["op"]
    return bool(
        (op == "==" and v >= 1)
        or (op == ">" and v >= 0)
        or (op == "!=" and v == 0)
        or (op == ">=" and v >= 1)
    )


def min_count(c: Record) -> int | None:
    """Infer the minimum count required by an event comparison."""
    v, op = c["val"], c["op"]
    if v is None:
        return None
    if op in {">=", "=="}:
        return int(v) if v >= 1 else None  # "== 0" / ">= 0": alive / trivially true, no count to require
    if op == ">":
        return int(v) + 1
    if op == "!=" and v == 0:
        return 1
    return None


# ------------------------------------------------------------------ trigger extraction
def _dialogue_triggers(
    infos: list[Info],
    by_topic: dict[str, list[Info]],
    places: Record | None,
    stats: dict[str, int],
    trig: list[Record],
) -> None:
    for i in infos:
        if not i.sc:
            continue
        calls = list(mwscript.journal_calls(i.sc))
        if not calls:
            continue
        stats["dlg_infos"] += 1
        chains = inherit_chains(i, by_topic, places=places)
        for parents, ctexts in chains:
            inh = [
                dict(c, inh=True)
                for p in parents
                for c in p.conds
                if not (c["k"] == "function" and c["fn"] == "Choice")
            ]
            for q, n, var, ev in calls:
                if n is None:
                    vals = [v for v in i.sc.assigns.get(var, ()) if v is not None]
                    stats["dlg_var_index"] += 1
                    if not vals:
                        stats["dlg_unresolved_var"] += 1
                        continue
                    ns = vals
                else:
                    ns = [n]
                for nn in ns:
                    gconds = guard_conds(ev.guards)
                    trig.append(
                        {
                            "kind": "dialogue",
                            "id": "info:" + i.id,
                            "quest": q,
                            "n": nn,
                            "info": i,
                            "conds": list(i.conds) + inh + gconds,
                            "own_conds": list(i.conds),
                            "guard_conds": gconds,
                            "parents": parents,
                            "choice_texts": ctexts,
                            "choice_ambiguous": False,
                            "varidx": n is None,
                            "speaker": i.spec,
                            "event": ev,
                        }
                    )
                    stats["dlg_triggers"] += 1


def _host_index(objs: dict[str, Record]) -> dict[str, list[str]]:
    hosts: dict[str, list[str]] = defaultdict(list)
    for k, o in objs.items():
        if o.get("script"):
            hosts[lc(o["script"])].append(k)
    return hosts


def _host_trace(sid: str, hosts: Record, started: Record, depth: int = 0) -> list[str]:
    h: list[str] = list(hosts.get(sid, []))
    if h or depth >= HOST_DEPTH:
        return h
    for kind, src, _inf, _sets in started.get(sid, []):
        if kind == "script":
            h += _host_trace(src, hosts, started, depth + 1)
    return list(dict.fromkeys(h))


def _script_index(infos: list[Info], scripts: list[Record]) -> tuple[Record, Record]:
    started = defaultdict(list)  # script id -> [(kind, source id, info or None, set of (q,n))]
    for i in infos:
        if i.sc:
            sets = {(q, n) for q, n, v, e in mwscript.journal_calls(i.sc) if n is not None}
            for e in i.sc.events:
                if e.cmd == "startscript" and e.args:
                    started[lc(e.args[0])].append(("info", i.id, i, sets))
    parsed = {}
    for s in scripts:
        sid = lc(s["id"])
        sc = mwscript.parse_script(s["text"])
        parsed[sid] = sc
    for sid, sc in parsed.items():
        sets = {(q, n) for q, n, v, e in mwscript.journal_calls(sc) if n is not None}
        for e in sc.events:
            if e.cmd == "startscript" and e.args:
                started[lc(e.args[0])].append(("script", sid, None, sets))
    return started, parsed


def build_triggers(
    infos: list[Info],
    by_topic: dict[str, list[Info]],
    scripts: list[Record],
    objs: dict[str, Record],
    places: Record | None = None,
) -> tuple[list[Record], dict[str, int], dict[str, mwscript.Script], Record, Record]:
    """Return (triggers, stats). Each trigger is a dict, see keys below."""
    trig = []
    stats = defaultdict(int)
    stats["dlg_unresolved_var"] = 0
    _dialogue_triggers(infos, by_topic, places, stats, trig)
    # script triggers
    hosts = _host_index(objs)
    started, parsed = _script_index(infos, scripts)

    for sid, sc in parsed.items():
        for q, n, var, ev in mwscript.journal_calls(sc):
            if n is None:
                vals = [v for v in sc.assigns.get(var, ()) if v is not None]
                stats["scr_var_index"] += 1
                if not vals:
                    stats["scr_unresolved_var"] += 1
                    continue
                ns = vals
            else:
                ns = [n]
            for nn in ns:
                gconds = guard_conds(ev.guards)
                trig.append(
                    {
                        "kind": "script",
                        "id": "script:" + sid,
                        "script": sid,
                        "quest": q,
                        "n": nn,
                        "conds": gconds,
                        "own_conds": gconds,
                        "guard_conds": gconds,
                        "hosts": _host_trace(sid, hosts, started),
                        "started_by": started.get(sid, []),
                        "sc": sc,
                        "varidx": n is None,
                        "event": ev,
                        "parents": [],
                        "choice_texts": [],
                        "choice_ambiguous": False,
                        "speaker": None,
                    }
                )
                stats["scr_triggers"] += 1
    return trig, stats, parsed, hosts, started
