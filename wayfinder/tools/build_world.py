"""Build mod/scripts/wayfinder/data/{world,names,locations*}.lua from build/raw/*.json (see docs/DATA_CONTRACT.md).

  uv run python build_world.py

Graph model
  * node = a standing point in a space ("@ext" or an interior cell). Kinds: door, travel (silt strider/boat/guild
    guide/gondola NPC), teleport (NPC/activator that teleports the player), arrival (landing point nobody can
    activate), anchor (exterior pathgrid sample), lattice (exterior land filler so wilderness is connected).
  * edges[i] = flat triples {to, cost, kind}: leave node i by an action. Door edge = walk through teleport door i,
    arriving at its paired return door (or an "arrival" node when the door is one-way).
  * interiors: implicit complete Euclidean graph between the nodes of a space (router does that).
  * "@ext": explicit walk[i] = {to, cost, ...}; road (pathgrid) edges cost 1.0 x length, off-road 1.15 x, segments
    whose sampled terrain is below sea level (0) or has no LAND record cost 6 x.
"""

import collections
import json
import math
import os
import re
import sys
import time
from typing import Any

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import hints as HT
import locale_map as LMAP
from qmodel import CACHE, OUT, RAW, REPORTS, ROOT  # per-locale paths (env WF_LOCALE)

OVERRIDES = os.path.join(ROOT, "overrides", "world.yaml")
NEEDED = os.path.join(CACHE, "needed_ids.txt")
REPORT = os.path.join(REPORTS, "world_report.txt")

DOOR_COST = 150  # walking-unit equivalent of opening a door + loading screen
TRAVEL_COST = {"strider": 1500, "boat": 1500, "gondola": 800, "guild": 600, "travel": 1500}
TELEPORT_COST = 400
PAIR_MAX = 1500  # max distance from a door's arrival point to the paired return door
ARRIVAL_MERGE = 400  # arrival point within this of an existing travel/arrival/teleport node -> reuse it
WALK_LAND = 1.15  # off-road factor
WALK_SWIM = 6.0
SEG_STEP = 256.0
CELL = 8192.0
MAX_LOC = 30
EXT_BUDGET = 6000

LOG = []


def log(*a):
    s = " ".join(str(x) for x in a)
    print(s)
    LOG.append(s)


def lc(s):
    """Unicode-aware lowercase (space keys). Lua's string.lower does not lowercase Cyrillic, so the runtime maps
    `world.space_alias[cell.name]` first (see docs/DATA_CONTRACT.md, "Localisation").
    """
    return s.lower()


def loadj(n):
    with open(os.path.join(RAW, n), encoding="utf-8") as f:
        return json.load(f)


def rnd(v):
    return int(round(v))


# ------------------------------------------------------------------ overrides (YAML subset, PyYAML if present)
def strip_comment(line):
    inq = False
    esc = False
    for i, ch in enumerate(line):
        if esc:
            esc = False
        elif ch == "\\" and inq:
            esc = True
        elif ch == '"':
            inq = not inq
        elif ch == "#" and not inq:
            return line[:i]
    return line


def load_overrides(path):
    try:
        import yaml

        with open(path, encoding="utf-8") as f:
            return yaml.safe_load(f) or {}
    except ImportError:
        pass
    out, key = {}, None
    with open(path, encoding="utf-8") as f:
        for n, raw in enumerate(f, 1):
            line = strip_comment(raw).rstrip()
            if not line.strip():
                continue
            m = re.match(r"^([A-Za-z_]\w*):\s*(.*)$", line)
            if m and not line.startswith((" ", "\t", "-")):
                key = m.group(1)
                rest = m.group(2).strip()
                out[key] = json.loads(rest) if rest else []
                continue
            m = re.match(r"^\s*-\s+(.*)$", line)
            if m and key is not None and key != "":
                try:
                    out[key].append(json.loads(m.group(1)))
                except json.JSONDecodeError as e:
                    raise SystemExit(
                        "%s:%d: cannot parse list item (single-line JSON required): %s" % (path, n, e)
                    ) from e
                continue
            raise SystemExit("%s:%d: unsupported syntax: %r" % (path, n, raw))
    return out


# ------------------------------------------------------------------ Lua emission
def lua_str(s):
    out = []
    for ch in s:
        o = ord(ch)
        if ch == "\\":
            out.append("\\\\")
        elif ch == '"':
            out.append('\\"')
        elif ch == "\n":
            out.append("\\n")
        elif ch == "\r":
            out.append("\\r")
        elif o < 32 or o == 127:
            out.append("\\%03d" % o)
        else:
            out.append(ch)
    return '"' + "".join(out) + '"'


def lua_val(v):
    if v is False or v is None:
        return "false"
    if v is True:
        return "true"
    if isinstance(v, int):
        return str(v)
    if isinstance(v, float):
        return str(rnd(v)) if abs(v - rnd(v)) < 1e-9 else repr(round(v, 3))
    if isinstance(v, str):
        return lua_str(v)
    if isinstance(v, (list, tuple)):
        return "{" + ",".join(lua_val(x) for x in v) + "}"
    if isinstance(v, dict):
        return (
            "{"
            + ",".join(
                "%s=%s" % (k if re.match(r"^[A-Za-z_]\w*$", k) else "[%s]" % lua_str(k), lua_val(x))
                for k, x in v.items()
            )
            + "}"
        )
    raise TypeError(v)


CAT = "local function cat(t, c) local n = #t for i = 1, #c do t[n + i] = c[i] end end\n"


def emit_array(w, var, items, per=1200):
    """Var = {} then cat() in chunks, each chunk inside its own function (LuaJIT constant/constructor limits)."""
    w.write("%s = {}\n" % var)
    for i in range(0, len(items), per):
        w.write(
            "cat(%s, (function() return {%s} end)())\n"
            % (var, ",".join(lua_val(x) for x in items[i : i + per]))
        )


# ------------------------------------------------------------------ main build
def main():
    t0 = time.time()
    ov = load_overrides(OVERRIDES)
    manifest = json.load(open(os.path.join(RAW, "manifest.json"), encoding="utf-8"))
    locale = manifest.get("locale", "en")
    H = HT.get(locale)
    lm = LMAP.LocaleMap()
    cel = (
        {k.lower(): v for k, v in loadj("cel.json").items()}
        if os.path.exists(os.path.join(RAW, "cel.json"))
        else {}
    )
    regn = {o["id"].lower(): o.get("name") for o in loadj("objects.json") if o["type"] == "REGN"}

    def cdisp(n):
        """Display name (active language) of a cell: translated name from <esm>.cel, else the ESM name"""
        return cel.get(n.lower(), n)

    # world.yaml holds English cell names: translate them to the active data (identity for English, ESM names are not localised)
    excl_door_ids = {lc(x) for x in ov.get("exclude_door_ids", [])}
    excl_cells = {lm.space(lc(x), "world.yaml exclude_cells") for x in ov.get("exclude_cells", [])}
    for t_ in ov.get("teleports", []) or []:
        if "to_space" in t_:
            t_["to_space"] = lm.space(t_["to_space"], "world.yaml teleport to_space")
        if "from_space" in t_:
            t_["from_space"] = lm.space(t_["from_space"], "world.yaml teleport from_space")
    if lm.problems:
        raise SystemExit(
            "world.yaml: cell names without a counterpart in the active data:\n  " + "\n  ".join(lm.problems)
        )
    excl_tele_scripts = {lc(x) for x in ov.get("exclude_teleport_scripts", [])}
    cells = loadj("cells.json")
    objects = loadj("objects.json")
    scripts = {s["id"].lower(): s for s in loadj("scripts.json")}
    dialogue = loadj("dialogue.json")
    pgfull = loadj("pathgrids_full.json")
    land = {tuple(x["grid"]): x["h17"] for x in loadj("land.json")}
    obj_by_id = {}
    for o in objects:
        obj_by_id[o["id"].lower()] = o

    # ---- spaces
    interior_by_pylower = {}
    spaces = {"@ext": {"name": H.VVARDENFELL}}
    space_alias, disp_alias = {}, {}
    ext_cells = {}
    for c in cells:
        if c["interior"]:
            interior_by_pylower[c["name"].lower()] = c
            if lc(c["name"]) not in excl_cells:
                spaces[lc(c["name"])] = {"name": cdisp(c["name"])}
                space_alias[c["name"]] = lc(c["name"])
                if cdisp(c["name"]) != c["name"]:
                    disp_alias.setdefault(cdisp(c["name"]), lc(c["name"]))
        else:
            ext_cells[tuple(c["grid"])] = c

    for (
        k_,
        v_,
    ) in disp_alias.items():  # translated display names too (harmless extra keys, never override an ESM name)
        space_alias.setdefault(k_, v_)

    def space_of(c):
        return lc(c["name"]) if c["interior"] else "@ext"

    def resolve_cell(name):
        """Name from DNAM/PositionCell -> (space, interior cell or None)."""
        c = interior_by_pylower.get(name.lower())
        return (lc(c["name"]), c) if c else ("@ext", None)

    def ext_name(x, y):
        c = ext_cells.get((math.floor(x / CELL), math.floor(y / CELL)))
        if c is None:
            return None
        if c["name"]:
            n = cdisp(c["name"])
        else:
            n = c["region"] or ""
            if n:
                n = cel.get(n.lower(), cdisp(regn.get(n.lower()) or n))
        return H.region(n) or None

    def short(name):
        i = name.find(", ")
        return name[i + 2 :] if i >= 0 else name

    def dest_label(space, pos):
        if space == "@ext":
            return ext_name(pos[0], pos[1]) or H.OUTSIDE
        return short(spaces[space]["name"])

    def town_of(space, pos):
        if space == "@ext":
            return ext_name(pos[0], pos[1]) or H.OUTSIDE
        n = spaces[space]["name"]
        return n.split(",")[0] if "," in n else n

    # ---- node store
    N = {"space": [], "x": [], "y": [], "z": [], "kind": [], "ref": [], "label": []}
    edges = collections.defaultdict(list)  # node -> [(to, cost, kind, label|None, req|None)]
    node_lock = {}

    def add_node(space, pos, kind, ref=False, label=False):
        N["space"].append(space)
        N["x"].append(rnd(pos[0]))
        N["y"].append(rnd(pos[1]))
        N["z"].append(rnd(pos[2]))
        N["kind"].append(kind)
        N["ref"].append(ref)
        N["label"].append(label)
        return len(N["space"])

    def npos(i):
        return (N["x"][i - 1], N["y"][i - 1], N["z"][i - 1])

    def dist3(a, b):
        return math.sqrt((a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2 + (a[2] - b[2]) ** 2)

    nodes_in = collections.defaultdict(list)

    def reg(i):
        nodes_in[N["space"][i - 1]].append(i)
        return i

    # ---- doors
    excluded = collections.Counter()
    excluded_examples = collections.defaultdict(list)
    broken = []
    doors: list[dict[str, Any]] = []
    for c in cells:
        src = space_of(c)
        if c["interior"] and src in excl_cells:
            n_ = sum(1 for r in c["refs"] if r.get("door"))
            if n_:
                excluded["doors inside excluded cell " + src] += n_
            continue
        for r in c["refs"]:
            d: dict[str, Any] | None = r.get("door")
            if d is None or not len(d) or r.get("deleted") or not r.get("pos"):
                continue
            idl = r["id"].lower()
            if idl in excl_door_ids:
                excluded["marker door id " + idl] += 1
                if len(excluded_examples[idl]) < 3:
                    excluded_examples[idl].append((src, r["refnum"]))
                continue
            # These two Sehutu doors never use their stored teleport destination.
            # The entrance is conditional on a key, so keep its normal labyrinth path.
            script = (obj_by_id.get(idl, {}).get("script") or "").lower()
            if script in ("tr_m4-313_door_conceal_win_sc", "tr_m4-313_door_conceal_lose_sc"):
                text = scripts[script]["text"]
                moves = re.findall(
                    r'^\s*player\s*->\s*PositionCell[ ,]+(-?\d+)[ ,]+(-?\d+)[ ,]+(-?\d+)[ ,]+-?\d+[ ,]+"([^"]+)"',
                    text,
                    re.IGNORECASE | re.MULTILINE,
                )
                if len(moves) != 1:
                    raise ValueError("Check Sehutu door script " + script)
                x, y, z, cell = moves[0]
                d = {"pos": [int(x), int(y), int(z)], "cell": cell}
            dpos = d.get("pos")
            if not dpos or any(v is None for v in dpos):
                broken.append((src, r["refnum"], idl, "no destination position"))
                continue
            if d.get("cell"):
                dsp, dc = resolve_cell(d["cell"])
                if dc is None:
                    broken.append((src, r["refnum"], idl, "destination cell %r not found" % d["cell"]))
                    continue
                if dsp in excl_cells:
                    excluded["door into excluded cell " + dsp] += 1
                    continue
            else:
                dsp = "@ext"
            doors.append(
                {
                    "src": src,
                    "pos": r["pos"],
                    "dsp": dsp,
                    "dpos": dpos,
                    "id": idl,
                    "ref": r["refnum"],
                    "lock": r.get("lock_level"),
                    "key": (r.get("key") or "").lower() or None,
                }
            )
    log("doors: %d teleport door refs kept" % len(doors))
    for k, v in sorted(excluded.items()):
        log("  excluded %s: %d" % (k, v))
    for idl, ex in excluded_examples.items():
        log("   e.g. %s: %s" % (idl, ex))
    if broken:
        log("  BROKEN doors (skipped): %d" % len(broken))
        for b in broken[:20]:
            log("    ", b)

    doors_by_space = collections.defaultdict(list)
    for dd in doors:
        dd["node"] = reg(add_node(dd["src"], dd["pos"], "door", dd["id"], False))
        doors_by_space[dd["src"]].append(dd)
        if dd["lock"]:
            node_lock[dd["node"]] = {"level": int(dd["lock"])}
            if dd["key"]:
                node_lock[dd["node"]]["key"] = dd["key"]

    # ---- arrival/travel helpers
    def find_reuse(space, pos, kinds, maxd):
        best, bd = None, maxd
        for i in nodes_in[space]:
            if N["kind"][i - 1] in kinds:
                dd_ = dist3(npos(i), pos)
                if dd_ <= bd:
                    best, bd = i, dd_
        return best

    def get_arrival(space, pos, label):
        j = find_reuse(space, pos, ("travel", "arrival", "teleport"), ARRIVAL_MERGE)
        if j:
            return j
        return reg(add_node(space, pos, "arrival", False, label))

    # ---- door edges
    paired = oneway = 0
    one_way_list = []
    for dd in doors:
        cands = [e for e in doors_by_space[dd["dsp"]] if e["dsp"] == dd["src"]]
        best, bd = None, PAIR_MAX
        for e in cands:
            x = dist3(e["pos"], dd["dpos"])
            if x <= bd:
                best, bd = e, x
        if best is not None:
            to = best["node"]
            paired += 1
        else:
            to = get_arrival(dd["dsp"], dd["dpos"], dest_label(dd["dsp"], dd["dpos"]))
            oneway += 1
            one_way_list.append("%s [%s] -> %s" % (dd["src"], dd["id"], dd["dsp"]))
        dd["to"] = to
        dd["label"] = dest_label(dd["dsp"], dd["dpos"])
        N["label"][dd["node"] - 1] = dd["label"]
        edges[dd["node"]].append((to, DOOR_COST, "door", None, None, dd["label"]))
    log("door pairing: %d paired with a return door, %d one-way (arrival node created):" % (paired, oneway))
    for s in one_way_list:
        log("    one-way: " + s)

    # ---- travel NPCs
    all_refs_by_id = collections.defaultdict(list)  # every ref id -> (space, pos)
    for c in cells:
        sp = space_of(c)
        if c["interior"] and sp in excl_cells:
            continue
        for r in c["refs"]:
            if r.get("deleted") or not r.get("pos"):
                continue
            all_refs_by_id[r["id"].lower()].append((sp, r["pos"]))

    SERVICE = {"Caravaner": "strider", "Shipmaster": "boat", "Guild Guide": "guild", "Gondolier": "gondola"}
    node_service = {}
    travel_report = []
    travel_nodes = []
    for o in objects:
        if o["type"] != "NPC_" or not o.get("travel_destinations"):
            continue
        idl = o["id"].lower()
        service = SERVICE.get(
            o.get("class"), "boat" if o.get("class") in ("Pauper", "Monk", "Rogue") else "travel"
        )
        places = all_refs_by_id.get(idl, [])
        if not places:
            log(
                "  travel NPC %s (%s) has no placement in any cell: skipped (probably placed by script)"
                % (o["id"], o.get("class"))
            )
            continue
        for sp, pos in places:
            nm = o.get("name") or o["id"]
            i = reg(add_node(sp, pos, "travel", idl, H.service_node(H.SERVICE[service], nm)))
            if service != "travel":
                node_service[i] = service
            travel_nodes.append((i, o, service, sp, pos))
    for i, o, service, sp, _pos in travel_nodes:
        for td in o["travel_destinations"]:
            if not td.get("pos") or any(v is None for v in td["pos"]):
                continue
            if td.get("cell"):
                dsp, dc = resolve_cell(td["cell"])
                if dc is None:
                    log("  BROKEN travel destination cell %r of %s" % (td["cell"], o["id"]))
                    continue
                if dsp in excl_cells:
                    continue
            else:
                dsp = "@ext"
            if dsp not in spaces:
                log("  BROKEN travel destination space %r of %s" % (dsp, o["id"]))
                continue
            town = town_of(dsp, td["pos"])
            to = get_arrival(dsp, td["pos"], town)
            cost = TRAVEL_COST[service]
            label = H.service_edge(H.SERVICE[service], town)
            edges[i].append((to, cost, "travel", label, None, town))
            travel_report.append("%s (%s) %s -> %s" % (o["id"], service, sp if sp != "@ext" else "ext", town))
    log("travel: %d travel NPC nodes, %d travel edges" % (len(travel_nodes), len(travel_report)))

    # ---- scripted teleports
    pos_re = re.compile(
        r'Player\s*->\s*PositionCell[,\s]+(-?[\d.]+)[,\s]+(-?[\d.]+)[,\s]+(-?[\d.]+)[,\s]+(-?[\d.]+)[,\s]+"([^"]+)"',
        re.IGNORECASE,
    )
    item_re = re.compile(
        r'Player\s*->\s*GetItemCount[,\s]+"?([\w\- ]+?)"?\s*(?:>|>=|!=)\s*[01]\b', re.IGNORECASE
    )

    def script_teleports(sname):
        s = scripts.get(sname.lower())
        if not s:
            return None
        ms = pos_re.findall(s["text"])
        if len(ms) != 1:
            return None
        x, y, z, _rot, cell = ms[0]
        req = item_re.findall(s["text"])
        return (float(x), float(y), float(z)), cell, (req[0].lower() if req else None), s["text"]

    tele_report = []
    tele_seen = set()

    def add_tele(i, dsp, dpos, label, req, cost, kind, source):
        to = get_arrival(dsp, dpos, dest_label(dsp, dpos))
        edges[i].append((to, cost, kind, label, req, dest_label(dsp, dpos)))
        tele_report.append(
            "%s | %s -> %s %s%s | %s"
            % (
                N["ref"][i - 1] or "pos",
                N["space"][i - 1],
                dsp,
                tuple(rnd(v) for v in dpos),
                (" | requires " + req) if req else "",
                source,
            )
        )

    # (a) NPC dialogue results: StartScript X where X does Player->PositionCell
    ss_re = re.compile(r"StartScript[,\s]+\"?(\w+)\"?", re.IGNORECASE)
    for inf in dialogue:
        rs = inf.get("result_script") or ""
        m = ss_re.search(rs)
        if not m or not inf.get("actor"):
            continue
        if m.group(1).lower() in excl_tele_scripts:
            continue
        t = script_teleports(m.group(1))
        if not t:
            continue
        (pos, cell, req, _), actor = t, inf["actor"].lower()
        key = (actor, m.group(1).lower())
        if key in tele_seen:
            continue
        tele_seen.add(key)
        dsp, dc = resolve_cell(cell)
        if dsp != "@ext" and dsp in excl_cells:
            continue
        if dsp == "@ext" and not any(c["name"].lower() == cell.lower() for c in ext_cells.values()):
            log("  teleport script %s: destination cell %r not found" % (m.group(1), cell))
            continue
        o = obj_by_id.get(actor)
        for sp, p in all_refs_by_id.get(actor, []):
            nm = (o or {}).get("name") or actor
            i = reg(add_node(sp, p, "teleport", actor, nm))
            add_tele(
                i,
                dsp,
                pos,
                H.ask_transport(nm, cdisp(cell)),
                req,
                TELEPORT_COST,
                "teleport",
                "dialogue '%s' (INFO %s) -> script %s" % (inf["topic"], inf["info_id"], m.group(1)),
            )

    # (b) activators/statics with OnActivate scripts that teleport the player (propylon portals)
    for o in objects:
        if o["type"] in ("DOOR", "NPC_", "CREA") or not o.get("script"):
            continue
        s = scripts.get(o["script"].lower())
        if not s or not re.search(r"OnActivate", s["text"], re.IGNORECASE):
            continue
        t = script_teleports(o["script"])
        if not t:
            continue
        pos, cell, req, _ = t
        dsp, dc = resolve_cell(cell)
        if dsp in excl_cells:
            continue
        for sp, p in all_refs_by_id.get(o["id"].lower(), []):
            i = reg(add_node(sp, p, "teleport", o["id"].lower(), o.get("name") or o["id"]))
            add_tele(
                i,
                dsp,
                pos,
                H.use_portal(o.get("name") or H.PORTAL, cdisp(cell)),
                req,
                TELEPORT_COST,
                "teleport",
                "object %s script %s" % (o["id"], o["script"]),
            )

    # (c) overrides
    for t in ov.get("teleports", []) or []:
        dsp = t["to_space"]
        if dsp not in spaces:
            raise SystemExit("override teleport: unknown to_space %r" % dsp)
        kind = t.get("kind", "teleport")
        froms = []
        if "from_ref" in t:
            for sp, p in all_refs_by_id.get(lc(t["from_ref"]), []):
                if t.get("from_space") and sp != t["from_space"]:
                    continue
                froms.append((sp, p))
            if not froms:
                raise SystemExit("override teleport: from_ref %r has no placement" % t["from_ref"])
        else:
            froms.append((t["from_space"], t["from_pos"]))
        for sp, p in froms:
            i = reg(
                add_node(
                    sp,
                    p,
                    "teleport" if kind != "travel" else "travel",
                    lc(t.get("from_ref", "")) or False,
                    t.get("label") or H.TELEPORT,
                )
            )
            add_tele(
                i,
                dsp,
                t["to_pos"],
                t.get("label") or H.TELEPORT,
                t.get("requires_item"),
                t.get("cost", TELEPORT_COST),
                kind,
                "override",
            )
    log("teleport edges (auto + override): %d" % len(tele_report))
    for s in tele_report:
        log("    " + s)

    # ---- exterior graph ---------------------------------------------------------------------------------
    def terrain(x, y):
        gx, gy = math.floor(x / CELL), math.floor(y / CELL)
        h = land.get((gx, gy))
        if h is None:
            return None
        fx = min((x - gx * CELL) / 512.0, 16.0)
        fy = min((y - gy * CELL) / 512.0, 16.0)
        x0, y0 = min(int(fx), 15), min(int(fy), 15)
        tx, ty = fx - x0, fy - y0
        a, b, c_, d = h[y0 * 17 + x0], h[y0 * 17 + x0 + 1], h[(y0 + 1) * 17 + x0], h[(y0 + 1) * 17 + x0 + 1]
        return (a * (1 - tx) + b * tx) * (1 - ty) + (c_ * (1 - tx) + d * tx) * ty

    def seg_cost(p, q, road):
        L = dist3(p, q)
        if road:
            return L, 0.0
        n = max(1, int(math.ceil(L / SEG_STEP)))

        # Vivec's canton platforms stand on water: when BOTH ends are > 300 above the (sub-sea) ground the segment is a
        # structure, not a swim.
        def above(pt):
            h0 = terrain(pt[0], pt[1])
            return (pt[2] - (h0 if h0 is not None else 0)) > 300

        if above(p) and above(q):
            return L * WALK_LAND, 0.0
        wet = 0
        for k in range(n):
            t = (k + 0.5) / n
            h = terrain(p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t)
            if h is None or h < 0:
                wet += 1
        return L * ((n - wet) * WALK_LAND + wet * WALK_SWIM) / n, wet / n

    ext_nodes = list(nodes_in["@ext"])  # doors, travel, teleports, arrivals so far
    fixed_ext = len(ext_nodes)
    pg_ext = [g for g in pgfull if g["grid"]]
    raw_pts = []  # (world x,y,z, pgid)
    pt_index = {}
    for g in pg_ext:
        gx, gy = g["grid"]
        for k, (x, y, z) in enumerate(g["points"]):
            pt_index[(g["key"], k)] = len(raw_pts)
            raw_pts.append((gx * CELL + x, gy * CELL + y, z, g["key"]))
    raw_edges = []
    for g in pg_ext:
        for a, b in g["edges"]:
            ia, ib = pt_index[(g["key"], a)], pt_index[(g["key"], b)]
            if ia != ib:
                raw_edges.append((ia, ib))
    adj = collections.defaultdict(set)
    for a, b in raw_edges:
        adj[a].add(b)
        adj[b].add(a)
    log(
        "exterior pathgrid: %d cells, %d points, %d directed edges"
        % (len(pg_ext), len(raw_pts), len(raw_edges))
    )

    def thin(S):
        """Greedy spacing S (2D) -> kept point list, then BFS-assign every point to a kept point of its component."""
        grid = collections.defaultdict(list)
        kept = []
        for i, (x, y, _z, _) in enumerate(raw_pts):
            cx, cy = int(x // S), int(y // S)
            ok = True
            for ax in (cx - 1, cx, cx + 1):
                for ay in (cy - 1, cy, cy + 1):
                    for j in grid[(ax, ay)]:
                        if (raw_pts[j][0] - x) ** 2 + (raw_pts[j][1] - y) ** 2 < S * S:
                            ok = False
                            break
                    if not ok:
                        break
                if not ok:
                    break
            if ok:
                kept.append(i)
                grid[(cx, cy)].append(i)
        rep: dict[int, int | None] = {k: k for k in kept}
        dq = collections.deque(kept)
        while dq:
            u = dq.popleft()
            for v in adj[u]:
                if v not in rep:
                    rep[v] = rep[u]
                    dq.append(v)
        for i in range(
            len(raw_pts)
        ):  # isolated single points (no edges) are their own representative if unkept
            if i not in rep:
                rep[i] = None
        return kept, rep

    # lattice + thinning chosen to meet the exterior node budget
    lattice_spacing = 4096
    # Derive samples from occupied LAND cells. Mainland extends far beyond
    # the old Vvardenfell rectangle. Keep the original x/y iteration order.
    per_cell = int(CELL / lattice_spacing)
    samples = sorted(
        (gx * per_cell + x, gy * per_cell + y)
        for gx, gy in land
        for x in range(per_cell)
        for y in range(per_cell)
    )
    chosen = None
    for S in (250, 300, 350, 400, 500, 600, 800, 1000):
        kept, rep = thin(S)
        occ = {}
        pts = [(raw_pts[i][0], raw_pts[i][1]) for i in kept] + [
            (N["x"][i - 1], N["y"][i - 1]) for i in ext_nodes
        ]
        for x, y in pts:
            occ.setdefault((int(x // 1800), int(y // 1800)), []).append((x, y))
        lat = []
        for ix, iy in samples:
            x, y = ix * lattice_spacing + lattice_spacing / 2, iy * lattice_spacing + lattice_spacing / 2
            h = terrain(x, y)
            if h is None or h < 30:
                continue
            cx, cy = int(x // 1800), int(y // 1800)
            if any(
                (px - x) ** 2 + (py - y) ** 2 < 1800**2
                for ax in (cx - 1, cx, cx + 1)
                for ay in (cy - 1, cy, cy + 1)
                for (px, py) in occ.get((ax, ay), ())
            ):
                continue
            lat.append((x, y, h + 20))
        total = len(ext_nodes) + len(kept) + len(lat)
        chosen = (S, kept, rep, lat, total)
        if total <= EXT_BUDGET:
            break
    S, kept, rep, lat, total = chosen
    log(
        "exterior thinning: spacing %d -> %d anchors (of %d pathgrid points), %d lattice nodes, %d fixed nodes (doors/travel/teleport/arrival) = %d exterior nodes (budget %d)"
        % (S, len(kept), len(raw_pts), len(lat), fixed_ext, total, EXT_BUDGET)
    )
    anchor_node = {}
    for i in kept:
        x, y, z, _ = raw_pts[i]
        anchor_node[i] = reg(add_node("@ext", (x, y, z), "anchor"))
    lattice_nodes = []
    for x, y, z in lat:
        lattice_nodes.append(reg(add_node("@ext", (x, y, z), "lattice")))
    ext_all = list(nodes_in["@ext"])
    walk = collections.defaultdict(dict)  # node -> {to: cost}
    road_edges = set()

    def link(a, b, cost):
        if a == b:
            return
        if b not in walk[a] or walk[a][b] > cost:
            walk[a][b] = cost
        if a not in walk[b] or walk[b][a] > cost:
            walk[b][a] = cost

    for a, b in raw_edges:
        ra, rb = rep.get(a), rep.get(b)
        if ra is None or rb is None or ra == rb:
            continue
        na, nb = anchor_node[ra], anchor_node[rb]
        if nb in walk[na]:
            continue
        c_, _ = seg_cost(npos(na), npos(nb), True)
        link(na, nb, c_)
        road_edges.add((min(na, nb), max(na, nb)))

    # spatial hash for kNN
    CS = 2048.0
    sgrid = collections.defaultdict(list)
    for i in ext_all:
        sgrid[(int(N["x"][i - 1] // CS), int(N["y"][i - 1] // CS))].append(i)

    def near(i, maxd, pred=None):
        p = npos(i)
        cx, cy = int(p[0] // CS), int(p[1] // CS)
        r = int(math.ceil(maxd / CS))
        out = []
        for ax in range(cx - r, cx + r + 1):
            for ay in range(cy - r, cy + r + 1):
                for j in sgrid.get((ax, ay), ()):
                    if j == i or (pred and not pred(j)):
                        continue
                    d_ = dist3(p, npos(j))
                    if d_ <= maxd:
                        out.append((d_, j))
        out.sort()
        return out

    K, KMAX = 6, 6000

    def backbone(j):
        return N["kind"][j - 1] in ("anchor", "lattice")

    for i in ext_all:
        cand = near(i, KMAX)
        pick = [j for _, j in cand[:K]]
        if N["kind"][i - 1] not in ("anchor", "lattice"):
            pick += [j for _, j in [x for x in cand if backbone(x[1])][:2]]
        for j in dict.fromkeys(pick):
            if j in walk[i]:
                continue
            c_, wet = seg_cost(npos(i), npos(j), False)
            link(i, j, c_)

    # connected components
    parent = {i: i for i in ext_all}

    def find(x):
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    for a in walk:
        for b in walk[a]:
            parent[find(a)] = find(b)
    comps = collections.defaultdict(list)
    for i in ext_all:
        comps[find(i)].append(i)

    def comp_desc(members):
        ks = collections.Counter(N["kind"][i - 1] for i in members)
        sp = npos(members[0])
        return "size %d %s near (%d,%d) %s" % (len(members), dict(ks), sp[0], sp[1], ext_name(sp[0], sp[1]))

    log("exterior connectivity before swim-linking: %d component(s)" % len(comps))
    for m in sorted(comps.values(), key=len, reverse=True)[:25]:
        log("    component " + comp_desc(m))
    link_log = []
    while len(comps) > 1:
        small = min(comps.values(), key=len)
        sroot = find(small[0])
        best = None
        for i in small:
            # Search the existing spatial index first. A hit within the
            # radius is globally nearest because near() checks the whole disk.
            candidates = near(
                i, min(16384, best[0]) if best else 16384, lambda j, root=sroot: find(j) != root
            )
            if candidates:
                d_, j = candidates[0]
                if best is None or d_ < best[0]:
                    best = (d_, i, j)
            elif best is None or best[0] > 16384:
                p = npos(i)
                for j in ext_all:
                    if find(j) == sroot:
                        continue
                    d_ = dist3(p, npos(j))
                    if best is None or d_ < best[0]:
                        best = (d_, i, j)
        if best is None:
            raise ValueError("No link between exterior components")
        d_, i, j = best
        c_, wet = seg_cost(npos(i), npos(j), False)
        link(i, j, c_)
        link_log.append(
            "linked %s -> node %d (%s) length %d cost %d, %d%% of samples over water"
            % (comp_desc(small), j, N["kind"][j - 1], d_, c_, round(wet * 100))
        )
        parent[find(i)] = find(j)
        comps = collections.defaultdict(list)
        for k in ext_all:
            comps[find(k)].append(k)
    for s in link_log:
        log("    " + s)
    log("exterior connectivity after linking: %d component(s), %d nodes" % (len(comps), len(ext_all)))

    # ---- finalize node arrays --------------------------------------------------------------------------
    total_nodes = len(N["space"])
    for i in range(total_nodes):
        if N["kind"][i] in ("anchor", "lattice"):
            N["label"][i] = False

    # intervention markers
    divine, almsivi, divine_other, almsivi_other = [], [], [], []
    for sp_pos in all_refs_by_id.get("divinemarker", []):
        sp, p = sp_pos
        (divine if sp == "@ext" else divine_other).append(
            [rnd(v) for v in p] if sp == "@ext" else [sp] + [rnd(v) for v in p]
        )
    for sp_pos in all_refs_by_id.get("templemarker", []):
        sp, p = sp_pos
        (almsivi if sp == "@ext" else almsivi_other).append(
            [rnd(v) for v in p] if sp == "@ext" else [sp] + [rnd(v) for v in p]
        )
    log(
        "intervention markers: divine %d ext + %d other-space, almsivi (temple) %d ext + %d other-space"
        % (len(divine), len(divine_other), len(almsivi), len(almsivi_other))
    )

    # edge flat arrays
    edge_rows, edge_label, edge_req, edge_to_name = [], {}, {}, {}
    n_edges = 0
    for i in range(1, total_nodes + 1):
        row = []
        labs, reqs, tons = {}, {}, {}
        for k, (to, cost, kind, label, req, toname) in enumerate(edges.get(i, []), 1):
            row += [to, rnd(cost), kind]
            if label:
                labs[k] = label
            if req:
                reqs[k] = req
            if toname:
                tons[k] = toname
            n_edges += 1
        edge_rows.append(row or False)
        if labs:
            edge_label[i] = labs
        if reqs:
            edge_req[i] = reqs
        if tons:
            edge_to_name[i] = tons
    walk_rows = []
    n_walk = 0
    for i in range(1, total_nodes + 1):
        if N["space"][i - 1] != "@ext" or i not in walk:
            walk_rows.append(False)
            continue
        row = []
        for j in sorted(walk[i]):
            row += [j, max(1, rnd(walk[i][j]))]
            n_walk += 1
        walk_rows.append(row)

    os.makedirs(OUT, exist_ok=True)
    space_nodes = {sp: lst for sp, lst in nodes_in.items() if lst}
    with open(os.path.join(OUT, "world.lua"), "w", encoding="utf-8") as w:
        w.write("-- GENERATED by tools/build_world.py -- do not edit. See docs/DATA_CONTRACT.md\n")
        w.write("local W = { version = 1 }\n" + CAT)
        w.write("W.spaces = {}\n")
        sp_items = sorted(spaces.items())
        for i in range(0, len(sp_items), 400):
            w.write(";(function(S)\n")
            for k, v in sp_items[i : i + 400]:
                w.write("S[%s]={name=%s}\n" % (lua_str(k), lua_str(v["name"])))
            w.write("end)(W.spaces)\n")
        emit_array(w, "W.node_space", N["space"])
        emit_array(w, "W.node_x", N["x"])
        emit_array(w, "W.node_y", N["y"])
        emit_array(w, "W.node_z", N["z"])
        emit_array(w, "W.node_kind", N["kind"])
        emit_array(w, "W.node_ref", N["ref"])
        emit_array(w, "W.node_label", N["label"])
        emit_array(w, "W.edges", edge_rows, 500)
        emit_array(w, "W.walk", walk_rows, 300)
        w.write("W.node_lock = {}\n")
        lk = sorted(node_lock.items())
        for i in range(0, len(lk), 500):
            w.write(";(function(L)\n")
            for k, v in lk[i : i + 500]:
                w.write("L[%d]=%s\n" % (k, lua_val(v)))
            w.write("end)(W.node_lock)\n")
        for name, dct in (("edge_label", edge_label), ("edge_req", edge_req), ("edge_to_name", edge_to_name)):
            w.write("W.%s = {}\n;(function(L)\n" % name)
            for k, v in sorted(dct.items()):
                w.write(
                    "L[%d]={%s}\n"
                    % (k, ",".join("[%d]=%s" % (kk, lua_str(vv)) for kk, vv in sorted(v.items())))
                )
            w.write("end)(W.%s)\n" % name)
        # localisation additions (docs/DATA_CONTRACT.md "Localisation")
        w.write("W.node_service = {}\n;(function(L)\n")
        for k, v in sorted(node_service.items()):
            w.write("L[%d]=%s\n" % (k, lua_str(v)))
        w.write("end)(W.node_service)\n")
        w.write("W.space_alias = {}\n")
        al = sorted(space_alias.items())
        for i in range(0, len(al), 400):
            w.write(";(function(A)\n")
            for k, v in al[i : i + 400]:
                w.write("A[%s]=%s\n" % (lua_str(k), lua_str(v)))
            w.write("end)(W.space_alias)\n")
        w.write("W.space_nodes = {}\n")
        sn = sorted(space_nodes.items())
        for i in range(0, len(sn), 150):
            w.write(";(function(S)\n")
            for k, v in sn[i : i + 150]:
                if len(v) > 1200:
                    w.write("S[%s]={}\n" % lua_str(k))
                    for j in range(0, len(v), 1200):
                        w.write("cat(S[%s],{%s})\n" % (lua_str(k), ",".join(map(str, v[j : j + 1200]))))
                else:
                    w.write("S[%s]={%s}\n" % (lua_str(k), ",".join(map(str, v))))
            w.write("end)(W.space_nodes)\n")
        w.write(
            "W.divine = %s\nW.almsivi = %s\nW.divine_other = %s\nW.almsivi_other = %s\n"
            % (lua_val(divine), lua_val(almsivi), lua_val(divine_other), lua_val(almsivi_other))
        )
        w.write("W.counts = {nodes=%d, edges=%d, walk=%d}\nreturn W\n" % (total_nodes, n_edges, n_walk))
    log(
        "world.lua: %d nodes (%d ext), %d action edges, %d exterior directed walk edges"
        % (total_nodes, len(ext_all), n_edges, n_walk)
    )
    kinds = collections.Counter(N["kind"])
    log("node kinds: %s" % dict(kinds))

    # ---- locations & names ------------------------------------------------------------------------------
    build_locations(cells, objects, all_refs_by_id, obj_by_id, travel_nodes, doors, excl_cells)
    # Keep alternate actor destinations in the same coordinate system as the graph.
    gardens = lm.space("old mournhold: temple gardens", "Shunari Eye-Fly")
    with open(os.path.join(OUT, "actor_places.lua"), "w", encoding="utf-8") as w:
        entry = " ['shunari eye-fly'] = { %s } " % lua_str(gardens) if gardens in spaces else ""
        w.write("-- Generated by tools/build_world.py\nreturn {%s}\n" % entry)
    # tests/fixtures/locale_names.lua: English cell name (lower case, as the tests spell it) -> space key / display name in the active data
    fx = os.path.join(ROOT, "tests", "fixtures")
    if os.path.isdir(fx):
        en_cells = sorted(
            {
                c["name"]
                for c in (
                    json.load(open(os.path.join(LMAP.RAW_EN, "cells.json"), encoding="utf-8"))
                    if locale != "en" and os.path.exists(os.path.join(LMAP.RAW_EN, "cells.json"))
                    else cells
                )
                if c["interior"]
            }
        )
        with open(os.path.join(fx, "locale_names_%s.lua" % locale), "w", encoding="utf-8") as w:
            w.write(
                "-- GENERATED by tools/build_world.py (locale %s) -- do not edit. English cell name (lower case) -> value in the active data.\n"
                % locale
            )
            w.write(
                "-- space[en key] = space key of the active build; name[en key] = display name (what world.spaces[key].name holds)\n"
            )
            w.write("local space, name = {}, {}\n")
            for en in en_cells:
                act = lm.cell(en) or en
                w.write(
                    "space[%s]=%s name[%s]=%s\n"
                    % (lua_str(lc(en)), lua_str(lc(act)), lua_str(lc(en)), lua_str(cdisp(act)))
                )
            w.write("return { locale = %s, space = space, name = name }\n" % lua_str(locale))
    with open(os.path.join(OUT, "meta.lua"), "w", encoding="utf-8") as w:
        w.write(
            "-- GENERATED by tools/build_world.py -- do not edit. See docs/DATA_CONTRACT.md (Localisation)\n"
        )
        w.write(
            "return { locale = %s, encoding = %s, built_from = %s }\n"
            % (
                lua_str(locale),
                lua_str(manifest.get("encoding", "win1252")),
                lua_val([os.path.basename(manifest["files"][f]["path"]) for f in manifest["load_order"]]),
            )
        )
    log("meta.lua: locale=%s encoding=%s" % (locale, manifest.get("encoding")))
    log("build_world finished in %.1fs" % (time.time() - t0))
    with open(REPORT, "w", encoding="utf-8") as f:
        f.write("\n".join(LOG) + "\n")


ITEM_TYPES = {"WEAP", "ARMO", "CLOT", "BOOK", "ALCH", "INGR", "APPA", "LOCK", "PROB", "REPA", "LIGH", "MISC"}
PLACEABLE = ITEM_TYPES | {"CONT", "ACTI", "CREA", "NPC_", "DOOR"}


def build_locations(cells, objects, all_refs_by_id, obj_by_id, travel_nodes, doors, excl_cells):
    needed = None
    if os.path.exists(NEEDED):
        needed = {line.strip().lower() for line in open(NEEDED, encoding="utf-8") if line.strip()}
        log("needed_ids.txt: %d ids" % len(needed))
    else:
        log("build/needed_ids.txt absent: including every non-NPC id with <= %d placements" % MAX_LOC)
    locs = collections.defaultdict(list)
    for idl, lst in all_refs_by_id.items():
        o = obj_by_id.get(idl)
        if not o or o["type"] not in PLACEABLE:
            continue
        for sp, p in lst:
            locs[idl].append((sp, rnd(p[0]), rnd(p[1]), rnd(p[2]), None))
    # containment: container / NPC / creature inventories -> holder placements
    held = collections.defaultdict(list)
    for o in objects:
        if o["type"] not in ("CONT", "NPC_", "CREA") or not o.get("inventory"):
            continue
        hid = o["id"].lower()
        hp = locs.get(hid)
        if not hp:
            continue
        for it in o["inventory"]:
            iid = it["id"].lower()
            io = obj_by_id.get(iid)
            if not io or io["type"] not in ITEM_TYPES:
                continue
            for sp, x, y, z, _ in hp:
                held[iid].append((sp, x, y, z, hid))
    for iid, lst in held.items():
        locs[iid].extend(lst)
    # leveled-list spawn points, PlaceAtMe/PlaceItem script spawns (ids with no cell placement of their own)
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from qmodel import spawn_placements

    _refs = {i: [(sp, p[0], p[1], p[2]) for sp, p in v] for i, v in all_refs_by_id.items()}
    _scripts = (
        json.load(open(os.path.join(RAW, "scripts.json")))
        if os.path.exists(os.path.join(RAW, "scripts.json"))
        else []
    )
    nsp = 0
    for iid, lst in spawn_placements(
        objects, _scripts, _refs, {sp for v in _refs.values() for sp, *_ in v if sp != "@ext"}
    ).items():
        io = obj_by_id.get(iid)
        if not io or iid in locs:
            continue
        for sp, x, y, z, src in lst:
            locs[iid].append((sp, rnd(x), rnd(y), rnd(z), src))
        nsp += 1
    log("spawn-derived placements for %d ids" % nsp)
    forced = {o["id"].lower() for o in objects if o["type"] == "NPC_"}
    forced |= {o["id"].lower() for _, o, _, _, _ in travel_nodes}
    forced |= {d["id"] for d in doors}
    out = {}
    truncated = 0
    for idl, locations in locs.items():
        o = obj_by_id[idl]
        want = (
            (o["type"] == "NPC_")
            or (needed is not None and idl in needed)
            or (needed is None and len(locations) <= MAX_LOC)
        )
        if idl in forced and o["type"] != "DOOR":
            want = True
        if idl in forced and o["type"] == "DOOR" and needed is None and len(locations) <= MAX_LOC:
            want = True
        if not want:
            continue
        lst = sorted(set(locations), key=lambda t: (t[0], t[1], t[2], t[3], t[4] or ""))
        trunc = False
        if len(lst) > MAX_LOC:
            lst = [lst[(i * len(lst)) // MAX_LOC] for i in range(MAX_LOC)]
            trunc = True
            truncated += 1
        out[idl] = (lst, trunc)
    names = {}
    for idl in out:
        nm = obj_by_id[idl].get("name")
        if nm:
            names[idl] = nm
    # A locked door's key may never be a direct quest target.
    for door in doors:
        key = door.get("key")
        if key and obj_by_id.get(key, {}).get("name"):
            names[key] = obj_by_id[key]["name"]
    # missing: needed ids with no placement
    if needed is not None:
        miss = sorted(i for i in needed if i not in out)
        log(
            "needed ids without any placement (%d): %s"
            % (len(miss), ", ".join(miss[:40]) + (" ..." if len(miss) > 40 else ""))
        )
        for i in miss:
            if i in obj_by_id and obj_by_id[i].get("name"):
                names[i] = obj_by_id[i]["name"]
    nplace = sum(len(v[0]) for v in out.values())
    log("locations: %d ids, %d placements, %d truncated to %d" % (len(out), nplace, truncated, MAX_LOC))

    # chunk by stable hash of id
    def h(s):
        v = 5381
        for ch in s.encode("utf-8"):
            v = (v * 33 + ch) & 0xFFFFFFFF
        return v

    nchunks = max(1, int(math.ceil(nplace / 12000.0)))
    chunks = [dict() for _ in range(nchunks)]
    for idl, v in out.items():
        chunks[h(idl) % nchunks][idl] = v
    for f in os.listdir(OUT):
        if re.match(r"locations_\d+\.lua$", f):
            os.remove(os.path.join(OUT, f))
    for n, ch in enumerate(chunks, 1):
        with open(os.path.join(OUT, "locations_%d.lua" % n), "w", encoding="utf-8") as w:
            w.write("-- GENERATED by tools/build_world.py -- do not edit\nlocal L = {}\n")
            items = sorted(ch.items())
            for i in range(0, len(items), 150):
                w.write(";(function(L)\n")
                for idl, (lst, trunc) in items[i : i + 150]:
                    body = ",".join(
                        "{%s}" % ",".join(lua_val(c) for c in loc if c is not None) for loc in lst
                    )
                    w.write("L[%s]={%s%s}\n" % (lua_str(idl), body, ",truncated=true" if trunc else ""))
                w.write("end)(L)\n")
            w.write("return L\n")
    with open(os.path.join(OUT, "locations.lua"), "w", encoding="utf-8") as w:
        w.write(f"return require('scripts.wayfinder.logic.locations')(..., {nchunks})\n")
    with open(os.path.join(OUT, "names.lua"), "w", encoding="utf-8") as w:
        w.write("-- GENERATED by tools/build_world.py -- do not edit\nlocal T = {}\n")
        items = sorted(names.items())
        for i in range(0, len(items), 1000):
            w.write(";(function(T)\n")
            for k, v in items[i : i + 1000]:
                w.write("T[%s]=%s\n" % (lua_str(k), lua_str(v)))
            w.write("end)(T)\n")
        w.write("return T\n")
    for f in sorted(os.listdir(OUT)):
        if f in ("world.lua", "names.lua", "locations.lua") or f.startswith("locations_"):
            log("  %-18s %8.1f KB" % (f, os.path.getsize(os.path.join(OUT, f)) / 1024))


if __name__ == "__main__":
    main()
