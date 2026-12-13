"""Build the routing graph and location tables from the active extract.

  uv run python build_world.py

Graph model
  * node = a standing point in a space ("@ext" or an interior cell). Kinds: door, travel (silt
  strider/boat/guild
    guide/gondola NPC), teleport (NPC/activator that teleports the player), arrival (landing point nobody can
    activate), anchor (exterior pathgrid sample), lattice (exterior land filler so wilderness is connected).
  * edges[i] = flat triples {to, cost, kind}: leave node i by an action. Door edge = walk through teleport
  door i,
    arriving at its paired return door (or an "arrival" node when the door is one-way).
  * interiors: implicit complete Euclidean graph between the nodes of a space (router does that).
  * "@ext": explicit walk[i] = {to, cost, ...}; road (pathgrid) edges cost 1.0 x length, off-road 1.15 x,
  segments
    whose sampled terrain is below sea level (0) or has no LAND record cost 6 x.
"""

from __future__ import annotations

import collections
import json
import math
import re
import sys
import time
from pathlib import Path
from typing import TYPE_CHECKING, Any, TextIO

import hints
import locale_map
from qmodel import (  # per-locale paths (env WF_LOCALE)
    CACHE,
    OUT,
    RAW,
    REPORTS,
    ROOT,
    cell_names,
    spawn_placements,
)

if TYPE_CHECKING:
    from collections.abc import Callable, Iterable, Sequence

Record = dict[str, Any]

ASCII_SPACE = 32
ASCII_DELETE = 127
ROUND_TOLERANCE = 1e-9
SAMPLE_LIMIT = 3
PLATFORM_HEIGHT = 300
LATTICE_MIN_HEIGHT = 30
LINK_RADIUS = 16384
CHUNK_SIZE = 1200
MAX_EXAMPLES = 40

OVERRIDES = ROOT / "overrides" / "world.yaml"
NEEDED = CACHE / "needed_ids.txt"
REPORT = REPORTS / "world_report.txt"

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


def log(*a: object) -> None:
    """Write a progress message for the world build."""
    s = " ".join(str(x) for x in a)
    sys.stdout.write(s + "\n")
    LOG.append(s)


def lc(s: str) -> str:
    """Normalize space keys across Latin and Cyrillic names.

    Unicode-aware lowercase (space keys). Lua's string.lower does not lowercase Cyrillic, so the runtime maps
    `world.space_alias[cell.name]` first (see docs/DATA_CONTRACT.md, "Localisation").
    """
    return s.lower()


def loadj(n: str) -> list[Record]:
    """Read extracted records for the active locale."""
    with (RAW / n).open(encoding="utf-8") as f:
        return json.load(f)


def rnd(v: float) -> int:
    """Round a coordinate to the nearest game unit."""
    return round(v)


# ------------------------------------------------------------------ overrides (YAML subset, PyYAML if
# present)
def strip_comment(line: str) -> str:
    """Discard a trailing script comment."""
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


try:
    import yaml
except ImportError:
    yaml = None


def load_overrides(path: Path) -> Record:
    """Read optional routing exceptions."""
    if yaml is not None:
        with Path(path).open(encoding="utf-8") as f:
            return yaml.safe_load(f) or {}
    out, key = {}, None
    with Path(path).open(encoding="utf-8") as f:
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
                    msg = f"{path!s}:{int(n)}: cannot parse list item (single-line JSON required): {e!s}"
                    raise SystemExit(msg) from e
                continue
            msg = f"{path!s}:{int(n)}: unsupported syntax: {raw!r}"
            raise SystemExit(msg)
    return out


# ------------------------------------------------------------------ Lua emission
def lua_str(s: str) -> str:
    """Quote a string for a Lua source file."""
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
        elif o < ASCII_SPACE or o == ASCII_DELETE:
            out.append(f"\\{int(o):03d}")
        else:
            out.append(ch)
    return '"' + "".join(out) + '"'


def lua_val(v: object) -> str:
    """Serialize a value as a Lua literal."""
    if v is None or isinstance(v, bool):
        return "true" if v is True else "false"
    if isinstance(v, int):
        return str(v)
    if isinstance(v, float):
        return str(rnd(v)) if abs(v - rnd(v)) < ROUND_TOLERANCE else repr(round(v, 3))
    if isinstance(v, str):
        return lua_str(v)
    if isinstance(v, (list, tuple)):
        return "{" + ",".join(lua_val(x) for x in v) + "}"
    if isinstance(v, dict):
        return (
            "{"
            + ",".join(
                "{}={}".format(k if re.match(r"^[A-Za-z_]\w*$", k) else f"[{lua_str(k)}]", lua_val(x))
                for k, x in v.items()
            )
            + "}"
        )
    raise TypeError(v)


CAT = "local function cat(t, c) local n = #t for i = 1, #c do t[n + i] = c[i] end end\n"


def emit_array(w: TextIO, var: str, items: Sequence[Any], per: int = 1200) -> None:
    """Isolate each table chunk in its own function to respect LuaJIT's constant limit."""
    w.write(f"{var} = {{}}\n")
    w.writelines(
        "cat({}, (function() return {{{}}} end)())\n".format(
            var, ",".join(lua_val(x) for x in items[i : i + per])
        )
        for i in range(0, len(items), per)
    )


# ------------------------------------------------------------------ main build
class WorldBuilder:
    """Construct the routing graph and serialize the world for one edition."""

    def __init__(self) -> None:
        """Load routing overrides, translations and region names."""
        self.t0 = time.time()
        self.ov = load_overrides(OVERRIDES)
        self.manifest = json.loads((RAW / "manifest.json").read_text(encoding="utf-8"))
        self.locale = self.manifest.get("locale", "en")
        self.H = hints.get(self.locale)
        self.lm = locale_map.LocaleMap()
        self.cel = cell_names(RAW)
        self.regn = {o["id"].lower(): o.get("name") for o in loadj("objects.json") if o["type"] == "REGN"}

    def cdisp(self, n: str) -> str:
        """Display name (active language) of a cell: translated name from <esm>.cel, else the ESM name."""
        return self.cel.get(n.lower(), n)

    def _load_inputs(self) -> None:

        # world.yaml holds English cell names: translate them to the active data (identity for English,
        # ESM names are not localised)
        self.excl_door_ids = {lc(x) for x in self.ov.get("exclude_door_ids", [])}
        self.excl_cells = {
            self.lm.space(lc(x), "world.yaml exclude_cells") for x in self.ov.get("exclude_cells", [])
        }
        for t_ in self.ov.get("teleports", []) or []:
            if "to_space" in t_:
                t_["to_space"] = self.lm.space(t_["to_space"], "world.yaml teleport to_space")
            if "from_space" in t_:
                t_["from_space"] = self.lm.space(t_["from_space"], "world.yaml teleport from_space")
        if self.lm.problems:
            raise SystemExit(
                "world.yaml: cell names without a counterpart in the active data:\n  "
                + "\n  ".join(self.lm.problems)
            )
        self.excl_tele_scripts = {lc(x) for x in self.ov.get("exclude_teleport_scripts", [])}
        self.cells = loadj("cells.json")
        self.objects = loadj("objects.json")
        self.scripts = {s["id"].lower(): s for s in loadj("scripts.json")}
        self.dialogue = loadj("dialogue.json")
        self.pgfull = loadj("pathgrids_full.json")
        self.land = {tuple(x["grid"]): x["h17"] for x in loadj("land.json")}
        self.obj_by_id = {}
        for o in self.objects:
            self.obj_by_id[o["id"].lower()] = o

    def _index_spaces(self) -> None:

        # ---- spaces
        self.interior_by_pylower = {}
        self.spaces = {"@ext": {"name": self.H.VVARDENFELL}}
        self.space_alias, disp_alias = {}, {}
        self.ext_cells = {}
        for c in self.cells:
            if c["interior"]:
                self.interior_by_pylower[c["name"].lower()] = c
                if lc(c["name"]) not in self.excl_cells:
                    self.spaces[lc(c["name"])] = {"name": self.cdisp(c["name"])}
                    self.space_alias[c["name"]] = lc(c["name"])
                    if self.cdisp(c["name"]) != c["name"]:
                        disp_alias.setdefault(self.cdisp(c["name"]), lc(c["name"]))
            else:
                self.ext_cells[tuple(c["grid"])] = c

        for (
            k_,
            v_,
        ) in (
            disp_alias.items()
        ):  # translated display names too (harmless extra keys, never override an ESM name)
            self.space_alias.setdefault(k_, v_)

    def space_of(self, c: Record) -> str:
        """Resolve the navigation space of a cell."""
        return lc(c["name"]) if c["interior"] else "@ext"

    def resolve_cell(self, name: str) -> tuple[str, Record | None]:
        """Name from DNAM/PositionCell -> (space, interior cell or None)."""
        c = self.interior_by_pylower.get(name.lower())
        return (lc(c["name"]), c) if c is not None else ("@ext", None)

    def ext_name(self, x: float, y: float) -> str | None:
        """Look up the exterior label at world coordinates."""
        c = self.ext_cells.get((math.floor(x / CELL), math.floor(y / CELL)))
        if c is None:
            return None
        if c["name"]:
            n = self.cdisp(c["name"])
        else:
            n = c["region"] or ""
            if n:
                n = self.cel.get(n.lower(), self.cdisp(self.regn.get(n.lower()) or n))
        return self.H.region(n) or None

    def short(self, name: str) -> str:
        """Drop the settlement prefix from a cell name."""
        i = name.find(", ")
        return name[i + 2 :] if i >= 0 else name

    def dest_label(self, space: str, pos: Sequence[float]) -> str:
        """Format the destination label for a route."""
        if space == "@ext":
            return self.ext_name(pos[0], pos[1]) or self.H.OUTSIDE
        return self.short(self.spaces[space]["name"])

    def town_of(self, space: str, pos: Sequence[float]) -> str:
        """Identify the town associated with a transport stop."""
        if space == "@ext":
            return self.ext_name(pos[0], pos[1]) or self.H.OUTSIDE
        n = self.spaces[space]["name"]
        return n.split(",")[0] if "," in n else n

    def _init_nodes(self) -> None:

        # ---- node store
        self.nodes = {"space": [], "x": [], "y": [], "z": [], "kind": [], "ref": [], "label": []}
        self.edges = collections.defaultdict(list)  # node -> [(to, cost, kind, label|None, req|None)]
        self.node_lock = {}

    def add_node(
        self,
        space: str,
        pos: Sequence[float],
        kind: str,
        *,
        ref: str | bool = False,
        label: str | bool = False,
    ) -> int:
        """Append a graph node and return its one-based index."""
        self.nodes["space"].append(space)
        self.nodes["x"].append(rnd(pos[0]))
        self.nodes["y"].append(rnd(pos[1]))
        self.nodes["z"].append(rnd(pos[2]))
        self.nodes["kind"].append(kind)
        self.nodes["ref"].append(ref)
        self.nodes["label"].append(label)
        return len(self.nodes["space"])

    def npos(self, i: int) -> tuple[float, float, float]:
        """Read a graph node's world coordinates."""
        return (float(self.nodes["x"][i - 1]), float(self.nodes["y"][i - 1]), float(self.nodes["z"][i - 1]))

    def dist3(self, a: Sequence[float], b: Sequence[float]) -> float:
        """Compute the distance between two points in three dimensions."""
        return math.sqrt((a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2 + (a[2] - b[2]) ** 2)

    def _index_nodes(self) -> None:
        self.nodes_in: dict[str, list[int]] = collections.defaultdict(list)

    def reg(self, i: int) -> int:
        """Index a node by space and return its identifier."""
        self.nodes_in[self.nodes["space"][i - 1]].append(i)
        return i

    def _door_destination(self, idl: str, d: Record) -> Record:
        # These two Sehutu doors never use their stored teleport destination.
        # The entrance is conditional on a key, so keep its normal labyrinth path.
        script = (self.obj_by_id.get(idl, {}).get("script") or "").lower()
        if script in ("tr_m4-313_door_conceal_win_sc", "tr_m4-313_door_conceal_lose_sc"):
            text = self.scripts[script]["text"]
            moves = re.findall(
                r'^\s*player\s*->\s*PositionCell[ ,]+(-?\d+)[ ,]+(-?\d+)[ ,]+(-?\d+)[ ,]+-?\d+[ ,]+"([^"]+)"',
                text,
                re.IGNORECASE | re.MULTILINE,
            )
            if len(moves) != 1:
                raise ValueError("Check Sehutu door script " + script)
            x, y, z, cell = moves[0]
            d = {"pos": [int(x), int(y), int(z)], "cell": cell}
        return d

    def _collect_doors(self) -> None:

        # ---- doors
        self.excluded = collections.Counter()
        self.excluded_examples = collections.defaultdict(list)
        self.broken = []
        self.doors: list[dict[str, Any]] = []
        for c in self.cells:
            src = self.space_of(c)
            if c["interior"] and src in self.excl_cells:
                n_ = sum(1 for r in c["refs"] if r.get("door"))
                if n_:
                    self.excluded["doors inside excluded cell " + src] += n_
                continue
            self._doors_from(c, src)

    def _doors_from(self, c: Record, src: str) -> None:
        for r in c["refs"]:
            d: dict[str, Any] | None = r.get("door")
            if d is None or not len(d) or r.get("deleted") or not r.get("pos"):
                continue
            idl = r["id"].lower()
            if idl in self.excl_door_ids:
                self.excluded["marker door id " + idl] += 1
                if len(self.excluded_examples[idl]) < SAMPLE_LIMIT:
                    self.excluded_examples[idl].append((src, r["refnum"]))
                continue
            d = self._door_destination(idl, d)
            dpos = d.get("pos")
            if not dpos or any(v is None for v in dpos):
                self.broken.append((src, r["refnum"], idl, "no destination position"))
                continue
            if d.get("cell"):
                dsp, dc = self.resolve_cell(d["cell"])
                if dc is None:
                    self.broken.append(
                        (src, r["refnum"], idl, "destination cell {!r} not found".format(d["cell"]))
                    )
                    continue
                if dsp in self.excl_cells:
                    self.excluded["door into excluded cell " + dsp] += 1
                    continue
            else:
                dsp = "@ext"
            self.doors.append(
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

    def _register_doors(self) -> None:
        log(f"doors: {len(self.doors)} teleport door refs kept")
        for k, v in sorted(self.excluded.items()):
            log(f"  excluded {k!s}: {int(v)}")
        for idl, ex in self.excluded_examples.items():
            log(f"   e.g. {idl}: {ex}")
        if self.broken:
            log(f"  BROKEN doors (skipped): {len(self.broken)}")
            for b in self.broken[:20]:
                log("    ", b)

        self.doors_by_space = collections.defaultdict(list)
        for dd in self.doors:
            dd["node"] = self.reg(self.add_node(dd["src"], dd["pos"], "door", ref=dd["id"]))
            self.doors_by_space[dd["src"]].append(dd)
            if dd["lock"]:
                self.node_lock[dd["node"]] = {"level": int(dd["lock"])}
                if dd["key"]:
                    self.node_lock[dd["node"]]["key"] = dd["key"]

        # ---- arrival/travel helpers

    def find_reuse(self, space: str, pos: Sequence[float], kinds: Iterable[str], maxd: float) -> int | None:
        """Find a nearby compatible node to reuse."""
        best, bd = None, maxd
        for i in self.nodes_in[space]:
            if self.nodes["kind"][i - 1] in kinds:
                dd_ = self.dist3(self.npos(i), pos)
                if dd_ <= bd:
                    best, bd = i, dd_
        return best

    def get_arrival(self, space: str, pos: Sequence[float], label: str) -> int:
        """Resolve the arrival point of a travel edge."""
        j = self.find_reuse(space, pos, ("travel", "arrival", "teleport"), ARRIVAL_MERGE)
        if j is not None:
            return j
        return self.reg(self.add_node(space, pos, "arrival", label=label))

    def _pair_doors(self) -> None:

        # ---- door edges
        self.paired = self.oneway = 0
        self.one_way_list = []
        for dd in self.doors:
            cands = [e for e in self.doors_by_space[dd["dsp"]] if e["dsp"] == dd["src"]]
            best, bd = None, PAIR_MAX
            for e in cands:
                x = self.dist3(e["pos"], dd["dpos"])
                if x <= bd:
                    best, bd = e, x
            if best is not None:
                to = best["node"]
                self.paired += 1
            else:
                to = self.get_arrival(dd["dsp"], dd["dpos"], self.dest_label(dd["dsp"], dd["dpos"]))
                self.oneway += 1
                self.one_way_list.append("{} [{}] -> {}".format(dd["src"], dd["id"], dd["dsp"]))
            dd["to"] = to
            dd["label"] = self.dest_label(dd["dsp"], dd["dpos"])
            self.nodes["label"][dd["node"] - 1] = dd["label"]
            self.edges[dd["node"]].append((to, DOOR_COST, "door", None, None, dd["label"]))

    def _index_references(self) -> None:
        log(
            f"door pairing: {int(self.paired)} paired with a return door, "
            f"{int(self.oneway)} one-way (arrival node created):"
        )
        for s in self.one_way_list:
            log("    one-way: " + s)

        # ---- travel NPCs
        self.all_refs_by_id = collections.defaultdict(list)  # every ref id -> (space, pos)
        for c in self.cells:
            sp = self.space_of(c)
            if c["interior"] and sp in self.excl_cells:
                continue
            for r in c["refs"]:
                if r.get("deleted") or not r.get("pos"):
                    continue
                self.all_refs_by_id[r["id"].lower()].append((sp, r["pos"]))

    def _collect_travel(self) -> None:
        services = {
            "Caravaner": "strider",
            "Shipmaster": "boat",
            "Guild Guide": "guild",
            "Gondolier": "gondola",
        }
        self.node_service = {}
        self.travel_report = []
        self.travel_nodes = []
        for o in self.objects:
            if o["type"] != "NPC_" or not o.get("travel_destinations"):
                continue
            idl = o["id"].lower()
            service = services.get(
                o.get("class"), "boat" if o.get("class") in ("Pauper", "Monk", "Rogue") else "travel"
            )
            places = self.all_refs_by_id.get(idl, [])
            if not places:
                log(
                    (
                        "  travel NPC {} ({}) has no placement in any cell: skipped "
                        "(probably placed by script)"
                    ).format(o["id"], o.get("class"))
                )
                continue
            for sp, pos in places:
                nm = o.get("name") or o["id"]
                i = self.reg(
                    self.add_node(
                        sp, pos, "travel", ref=idl, label=self.H.service_node(self.H.SERVICE[service], nm)
                    )
                )
                if service != "travel":
                    self.node_service[i] = service
                self.travel_nodes.append((i, o, service, sp, pos))

    def _link_travel(self) -> None:
        for i, o, service, sp, _pos in self.travel_nodes:
            for td in o["travel_destinations"]:
                if not td.get("pos") or any(v is None for v in td["pos"]):
                    continue
                if td.get("cell"):
                    dsp, dc = self.resolve_cell(td["cell"])
                    if dc is None:
                        log("  BROKEN travel destination cell {!r} of {}".format(td["cell"], o["id"]))
                        continue
                    if dsp in self.excl_cells:
                        continue
                else:
                    dsp = "@ext"
                if dsp not in self.spaces:
                    log("  BROKEN travel destination space {!r} of {}".format(dsp, o["id"]))
                    continue
                town = self.town_of(dsp, td["pos"])
                to = self.get_arrival(dsp, td["pos"], town)
                cost = TRAVEL_COST[service]
                label = self.H.service_edge(self.H.SERVICE[service], town)
                self.edges[i].append((to, cost, "travel", label, None, town))
                self.travel_report.append(
                    "{} ({}) {} -> {}".format(o["id"], service, sp if sp != "@ext" else "ext", town)
                )

    def _prepare_teleports(self) -> None:
        log(f"travel: {len(self.travel_nodes)} travel NPC nodes, {len(self.travel_report)} travel edges")

        # ---- scripted teleports
        self.pos_re = re.compile(
            r'Player\s*->\s*PositionCell[,\s]+(-?[\d.]+)[,\s]+(-?[\d.]+)[,\s]+(-?[\d.]+)[,\s]+(-?[\d.]+)[,\s]+"([^"]+)"',
            re.IGNORECASE,
        )
        self.item_re = re.compile(
            r'Player\s*->\s*GetItemCount[,\s]+"?([\w\- ]+?)"?\s*(?:>|>=|!=)\s*[01]\b', re.IGNORECASE
        )

    def script_teleports(self, sname: str) -> tuple[tuple[float, float, float], str, str | None, str] | None:
        """Extract a teleport destination and item requirement from a script."""
        s = self.scripts.get(sname.lower())
        if s is None:
            return None
        ms = self.pos_re.findall(s["text"])
        if len(ms) != 1:
            return None
        x, y, z, _rot, cell = ms[0]
        req = self.item_re.findall(s["text"])
        return (
            (float(x), float(y), float(z)),
            str(cell),
            (str(req[0]).lower() if req else None),
            str(s["text"]),
        )

    def _init_teleports(self) -> None:
        self.tele_report = []
        self.tele_seen = set()

    def add_tele(
        self,
        i: int,
        destination: tuple[str, Sequence[float]],
        edge: tuple[str, str | None, float, str],
        source: str,
    ) -> None:
        """Add a scripted teleport to the graph."""
        dsp, dpos = destination
        label, req, cost, kind = edge
        to = self.get_arrival(dsp, dpos, self.dest_label(dsp, dpos))
        self.edges[i].append((to, cost, kind, label, req, self.dest_label(dsp, dpos)))
        self.tele_report.append(
            "{} | {} -> {} {}{} | {}".format(
                self.nodes["ref"][i - 1] or "pos",
                self.nodes["space"][i - 1],
                dsp,
                tuple(rnd(v) for v in dpos),
                (" | requires " + req) if (req is not None and req) else "",
                source,
            )
        )

    def _dialogue_teleports(self) -> None:

        # (a) NPC dialogue results: StartScript X where X does Player->PositionCell
        ss_re = re.compile(r"StartScript[,\s]+\"?(\w+)\"?", re.IGNORECASE)
        for inf in self.dialogue:
            rs = inf.get("result_script") or ""
            m = ss_re.search(rs)
            if not m or not inf.get("actor"):
                continue
            if m.group(1).lower() in self.excl_tele_scripts:
                continue
            t = self.script_teleports(m.group(1))
            if not t:
                continue
            (pos, cell, req, _), actor = t, inf["actor"].lower()
            key = (actor, m.group(1).lower())
            if key in self.tele_seen:
                continue
            self.tele_seen.add(key)
            dsp, _dc = self.resolve_cell(cell)
            if dsp != "@ext" and dsp in self.excl_cells:
                continue
            if dsp == "@ext" and not any(c["name"].lower() == cell.lower() for c in self.ext_cells.values()):
                log(f"  teleport script {m.group(1)}: destination cell {cell!r} not found")
                continue
            o = self.obj_by_id.get(actor)
            for sp, p in self.all_refs_by_id.get(actor, []):
                nm = (o or {}).get("name") or actor
                i = self.reg(self.add_node(sp, p, "teleport", ref=actor, label=nm))
                self.add_tele(
                    i,
                    (dsp, pos),
                    (self.H.ask_transport(nm, self.cdisp(cell)), req, TELEPORT_COST, "teleport"),
                    "dialogue '{}' (INFO {}) -> script {}".format(inf["topic"], inf["info_id"], m.group(1)),
                )

    def _object_teleports(self) -> None:

        # (b) activators/statics with OnActivate scripts that teleport the player (propylon portals)
        for o in self.objects:
            if o["type"] in ("DOOR", "NPC_", "CREA") or not o.get("script"):
                continue
            s = self.scripts.get(o["script"].lower())
            if s is None or not re.search(r"OnActivate", s["text"], re.IGNORECASE):
                continue
            t = self.script_teleports(o["script"])
            if not t:
                continue
            pos, cell, req, _ = t
            dsp, _dc = self.resolve_cell(cell)
            if dsp in self.excl_cells:
                continue
            for sp, p in self.all_refs_by_id.get(o["id"].lower(), []):
                i = self.reg(
                    self.add_node(sp, p, "teleport", ref=o["id"].lower(), label=o.get("name") or o["id"])
                )
                self.add_tele(
                    i,
                    (dsp, pos),
                    (
                        self.H.use_portal(o.get("name") or self.H.PORTAL, self.cdisp(cell)),
                        req,
                        TELEPORT_COST,
                        "teleport",
                    ),
                    "object {} script {}".format(o["id"], o["script"]),
                )

    def _override_teleports(self) -> None:

        # (c) overrides
        for t in self.ov.get("teleports", []) or []:
            dsp = t["to_space"]
            if dsp not in self.spaces:
                msg = f"override teleport: unknown to_space {dsp!r}"
                raise SystemExit(msg)
            kind = t.get("kind", "teleport")
            froms = []
            if "from_ref" in t:
                for sp, p in self.all_refs_by_id.get(lc(t["from_ref"]), []):
                    if t.get("from_space") and sp != t["from_space"]:
                        continue
                    froms.append((sp, p))
                if not froms:
                    msg = "override teleport: from_ref {!r} has no placement".format(t["from_ref"])
                    raise SystemExit(msg)
            else:
                froms.append((t["from_space"], t["from_pos"]))
            for sp, p in froms:
                i = self.reg(
                    self.add_node(
                        sp,
                        p,
                        "teleport" if kind != "travel" else "travel",
                        ref=lc(t.get("from_ref", "")) or False,
                        label=t.get("label") or self.H.TELEPORT,
                    )
                )
                self.add_tele(
                    i,
                    (dsp, t["to_pos"]),
                    (
                        t.get("label") or self.H.TELEPORT,
                        t.get("requires_item"),
                        t.get("cost", TELEPORT_COST),
                        kind,
                    ),
                    "override",
                )
        log(f"teleport edges (auto + override): {len(self.tele_report)}")
        for s in self.tele_report:
            log("    " + s)

        # ---- exterior graph
        # ---------------------------------------------------------------------------------

    def terrain(self, x: float, y: float) -> float | None:
        """Interpolate terrain height from the sampled land grid."""
        gx, gy = math.floor(x / CELL), math.floor(y / CELL)
        h = self.land.get((gx, gy))
        if h is None:
            return None
        fx = min((x - gx * CELL) / 512.0, 16.0)
        fy = min((y - gy * CELL) / 512.0, 16.0)
        x0, y0 = min(int(fx), 15), min(int(fy), 15)
        tx, ty = fx - x0, fy - y0
        a, b, c_, d = h[y0 * 17 + x0], h[y0 * 17 + x0 + 1], h[(y0 + 1) * 17 + x0], h[(y0 + 1) * 17 + x0 + 1]
        return float((a * (1 - tx) + b * tx) * (1 - ty) + (c_ * (1 - tx) + d * tx) * ty)

    def seg_cost(self, p: Sequence[float], q: Sequence[float], *, road: bool) -> tuple[float, float]:
        """Price a walking segment using terrain samples."""
        length = self.dist3(p, q)
        if road:
            return length, 0.0
        n = max(1, math.ceil(length / SEG_STEP))

        # Vivec's canton platforms stand on water: when BOTH ends are > 300 above the (sub-sea) ground
        # the segment is a
        # structure, not a swim.
        def above(pt: Sequence[float]) -> bool:
            h0 = self.terrain(pt[0], pt[1])
            return (pt[2] - (h0 if h0 is not None else 0)) > PLATFORM_HEIGHT

        if above(p) and above(q):
            return length * WALK_LAND, 0.0
        wet = 0
        for k in range(n):
            t = (k + 0.5) / n
            h = self.terrain(p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t)
            if h is None or h < 0:
                wet += 1
        return length * ((n - wet) * WALK_LAND + wet * WALK_SWIM) / n, wet / n

    def _load_pathgrids(self) -> None:

        self.ext_nodes = list(self.nodes_in["@ext"])  # doors, travel, teleports, arrivals so far
        self.fixed_ext = len(self.ext_nodes)
        pg_ext = [g for g in self.pgfull if g["grid"]]
        self.raw_pts = []  # (world x,y,z, pgid)
        pt_index = {}
        for g in pg_ext:
            gx, gy = g["grid"]
            for k, (x, y, z) in enumerate(g["points"]):
                pt_index[(g["key"], k)] = len(self.raw_pts)
                self.raw_pts.append((gx * CELL + x, gy * CELL + y, z, g["key"]))
        self.raw_edges = []
        for g in pg_ext:
            for a, b in g["edges"]:
                ia, ib = pt_index[(g["key"], a)], pt_index[(g["key"], b)]
                if ia != ib:
                    self.raw_edges.append((ia, ib))
        self.adj = collections.defaultdict(set)
        for a, b in self.raw_edges:
            self.adj[a].add(b)
            self.adj[b].add(a)
        log(
            f"exterior pathgrid: {len(pg_ext)} cells, {len(self.raw_pts)} points, "
            f"{len(self.raw_edges)} directed edges"
        )

    def _representatives(self, kept: list[int]) -> dict[int, int | None]:
        rep: dict[int, int | None] = {k: k for k in kept}
        dq = collections.deque(kept)
        while dq:
            u = dq.popleft()
            for v in self.adj[u]:
                if v not in rep:
                    rep[v] = rep[u]
                    dq.append(v)
        for i in range(
            len(self.raw_pts)
        ):  # isolated single points (no edges) are their own representative if unkept
            if i not in rep:
                rep[i] = None
        return rep

    def thin(self, spacing: int) -> tuple[list[int], dict[int, int | None]]:
        """Space anchors greedily and assign nearby points by breadth-first search."""
        grid = collections.defaultdict(list)
        kept = []
        for i, (x, y, _z, _) in enumerate(self.raw_pts):
            cx, cy = int(x // spacing), int(y // spacing)
            ok = True
            for ax in (cx - 1, cx, cx + 1):
                for ay in (cy - 1, cy, cy + 1):
                    for j in grid[(ax, ay)]:
                        if (self.raw_pts[j][0] - x) ** 2 + (self.raw_pts[j][1] - y) ** 2 < spacing * spacing:
                            ok = False
                            break
                    if not ok:
                        break
                if not ok:
                    break
            if ok:
                kept.append(i)
                grid[(cx, cy)].append(i)
        rep = self._representatives(kept)
        return kept, rep

    def _sample_exterior(self) -> None:

        # lattice + thinning chosen to meet the exterior node budget
        lattice_spacing = 4096
        # Derive samples from occupied LAND cells. Mainland extends far beyond
        # the old Vvardenfell rectangle. Keep the original x/y iteration order.
        per_cell = int(CELL / lattice_spacing)
        samples = sorted(
            (gx * per_cell + x, gy * per_cell + y)
            for gx, gy in self.land
            for x in range(per_cell)
            for y in range(per_cell)
        )
        chosen = None
        for spacing in (250, 300, 350, 400, 500, 600, 800, 1000):
            self.kept, self.rep = self.thin(spacing)
            occ = {}
            pts = [(self.raw_pts[i][0], self.raw_pts[i][1]) for i in self.kept] + [
                (self.nodes["x"][i - 1], self.nodes["y"][i - 1]) for i in self.ext_nodes
            ]
            for x, y in pts:
                occ.setdefault((int(x // 1800), int(y // 1800)), []).append((x, y))
            self.lat = []
            for ix, iy in samples:
                x, y = ix * lattice_spacing + lattice_spacing / 2, iy * lattice_spacing + lattice_spacing / 2
                h = self.terrain(x, y)
                if h is None or h < LATTICE_MIN_HEIGHT:
                    continue
                cx, cy = int(x // 1800), int(y // 1800)
                if any(
                    (px - x) ** 2 + (py - y) ** 2 < 1800**2
                    for ax in (cx - 1, cx, cx + 1)
                    for ay in (cy - 1, cy, cy + 1)
                    for (px, py) in occ.get((ax, ay), ())
                ):
                    continue
                self.lat.append((x, y, h + 20))
            total = len(self.ext_nodes) + len(self.kept) + len(self.lat)
            chosen = (spacing, self.kept, self.rep, self.lat, total)
            if total <= EXT_BUDGET:
                break
        spacing, self.kept, self.rep, self.lat, total = chosen
        log(
            f"exterior thinning: spacing {int(spacing)} -> {len(self.kept)} anchors "
            f"(of {len(self.raw_pts)} pathgrid points), {len(self.lat)} lattice "
            f"nodes, {int(self.fixed_ext)} fixed nodes "
            f"(doors/travel/teleport/arrival) = {int(total)} exterior nodes (budget "
            f"{int(EXT_BUDGET)})"
        )

    def _register_exterior(self) -> None:
        self.anchor_node = {}
        for i in self.kept:
            x, y, z, _ = self.raw_pts[i]
            self.anchor_node[i] = self.reg(self.add_node("@ext", (x, y, z), "anchor"))
        lattice_nodes = []
        for x, y, z in self.lat:
            lattice_nodes.append(self.reg(self.add_node("@ext", (x, y, z), "lattice")))
        self.ext_all = list(self.nodes_in["@ext"])
        self.walk = collections.defaultdict(dict)  # node -> {to: cost}
        self.road_edges = set()

    def link(self, a: int, b: int, cost: float) -> None:
        """Connect distinct walking nodes at the specified cost."""
        if a == b:
            return
        if b not in self.walk[a] or self.walk[a][b] > cost:
            self.walk[a][b] = cost
        if a not in self.walk[b] or self.walk[b][a] > cost:
            self.walk[b][a] = cost

    def _link_roads(self) -> None:
        for a, b in self.raw_edges:
            ra, rb = self.rep.get(a), self.rep.get(b)
            if ra is None or rb is None or ra == rb:
                continue
            na, nb = self.anchor_node[ra], self.anchor_node[rb]
            if nb in self.walk[na]:
                continue
            c_, _ = self.seg_cost(self.npos(na), self.npos(nb), road=True)
            self.link(na, nb, c_)
            self.road_edges.add((min(na, nb), max(na, nb)))

        # spatial hash for kNN
        self.CS = 2048.0
        self.sgrid: dict[tuple[int, int], list[int]] = collections.defaultdict(list)
        for i in self.ext_all:
            self.sgrid[
                (int(self.nodes["x"][i - 1] // self.CS), int(self.nodes["y"][i - 1] // self.CS))
            ].append(i)

    def near(self, i: int, maxd: float, pred: Callable[[int], bool] | None = None) -> list[tuple[float, int]]:
        """Find nearby exterior nodes ordered by distance."""
        p = self.npos(i)
        cx, cy = int(p[0] // self.CS), int(p[1] // self.CS)
        r = math.ceil(maxd / self.CS)
        out = []
        for ax in range(cx - r, cx + r + 1):
            for ay in range(cy - r, cy + r + 1):
                for j in self.sgrid.get((ax, ay), ()):
                    if j == i or (pred and not pred(j)):
                        continue
                    d_ = self.dist3(p, self.npos(j))
                    if d_ <= maxd:
                        out.append((d_, j))
        out.sort()
        return out

    def _prepare_links(self) -> None:
        self.K, self.KMAX = 6, 6000

    def backbone(self, j: int) -> bool:
        """Check whether a node belongs to the exterior walking grid."""
        return self.nodes["kind"][j - 1] in ("anchor", "lattice")

    def _link_neighbours(self) -> None:
        for i in self.ext_all:
            cand = self.near(i, self.KMAX)
            pick = [j for _, j in cand[: self.K]]
            if self.nodes["kind"][i - 1] not in ("anchor", "lattice"):
                pick += [j for _, j in [x for x in cand if self.backbone(x[1])][:2]]
            for j in dict.fromkeys(pick):
                if j in self.walk[i]:
                    continue
                c_, _wet = self.seg_cost(self.npos(i), self.npos(j), road=False)
                self.link(i, j, c_)

        # connected components
        self.parent = {i: i for i in self.ext_all}

    def find(self, x: int) -> int:
        """Find a connected component root with path compression."""
        while self.parent[x] != x:
            self.parent[x] = self.parent[self.parent[x]]
            x = self.parent[x]
        return x

    def _find_components(self) -> None:
        for a in self.walk:
            for b in self.walk[a]:
                self.parent[self.find(a)] = self.find(b)
        self.comps = collections.defaultdict(list)
        for i in self.ext_all:
            self.comps[self.find(i)].append(i)

    def comp_desc(self, members: list[int]) -> str:
        """Summarize a disconnected component for the routing report."""
        ks = collections.Counter(self.nodes["kind"][i - 1] for i in members)
        sp = self.npos(members[0])
        return (
            f"size {len(members)} {dict(ks)!s} near ({int(sp[0])},{int(sp[1])}) "
            f"{self.ext_name(sp[0], sp[1])!s}"
        )

    def _nearest_component(self, small: list[int]) -> tuple[float, int, int] | None:
        sroot = self.find(small[0])
        best = None
        for i in small:
            # Search the existing spatial index first. A hit within the
            # radius is globally nearest because near() checks the whole disk.
            candidates = self.near(
                i, min(16384, best[0]) if best else 16384, lambda j, root=sroot: self.find(j) != root
            )
            if candidates:
                d_, j = candidates[0]
                if best is None or d_ < best[0]:
                    best = (d_, i, j)
            elif best is None or best[0] > LINK_RADIUS:
                p = self.npos(i)
                for j in self.ext_all:
                    if self.find(j) == sroot:
                        continue
                    d_ = self.dist3(p, self.npos(j))
                    if best is None or d_ < best[0]:
                        best = (d_, i, j)
        return best

    def _connect_components(self) -> None:

        log(f"exterior connectivity before swim-linking: {len(self.comps)} component(s)")
        for m in sorted(self.comps.values(), key=len, reverse=True)[:25]:
            log("    component " + self.comp_desc(m))
        link_log = []
        while len(self.comps) > 1:
            small = min(self.comps.values(), key=len)
            best = self._nearest_component(small)
            if best is None:
                msg = "No link between exterior components"
                raise ValueError(msg)
            d_, i, j = best
            c_, wet = self.seg_cost(self.npos(i), self.npos(j), road=False)
            self.link(i, j, c_)
            link_log.append(
                "linked {!s} -> node {} ({!s}) length {} cost {}, {}% of samples over water".format(
                    self.comp_desc(small),
                    int(j),
                    self.nodes["kind"][j - 1],
                    int(d_),
                    int(c_),
                    round(wet * 100),
                )
            )
            self.parent[self.find(i)] = self.find(j)
            self.comps = collections.defaultdict(list)
            for k in self.ext_all:
                self.comps[self.find(k)].append(k)
        for s in link_log:
            log("    " + s)
        log(f"exterior connectivity after linking: {len(self.comps)} component(s), {len(self.ext_all)} nodes")

    def _index_markers(self) -> None:

        # ---- finalize node arrays --------------------------------------------------------------------------
        self.total_nodes = len(self.nodes["space"])
        for i in range(self.total_nodes):
            if self.nodes["kind"][i] in ("anchor", "lattice"):
                self.nodes["label"][i] = False

        # intervention markers
        self.divine, self.almsivi, self.divine_other, self.almsivi_other = [], [], [], []
        for sp_pos in self.all_refs_by_id.get("divinemarker", []):
            sp, p = sp_pos
            (self.divine if sp == "@ext" else self.divine_other).append(
                [rnd(v) for v in p] if sp == "@ext" else [sp] + [rnd(v) for v in p]
            )
        for sp_pos in self.all_refs_by_id.get("templemarker", []):
            sp, p = sp_pos
            (self.almsivi if sp == "@ext" else self.almsivi_other).append(
                [rnd(v) for v in p] if sp == "@ext" else [sp] + [rnd(v) for v in p]
            )
        log(
            f"intervention markers: divine {len(self.divine)} ext + "
            f"{len(self.divine_other)} other-space, almsivi (temple) "
            f"{len(self.almsivi)} ext + {len(self.almsivi_other)} other-space"
        )

    def _flatten_walks(self) -> None:
        self.walk_rows = []
        self.n_walk = 0
        for i in range(1, self.total_nodes + 1):
            if self.nodes["space"][i - 1] != "@ext" or i not in self.walk:
                self.walk_rows.append(False)
                continue
            row = []
            for j in sorted(self.walk[i]):
                row += [j, max(1, rnd(self.walk[i][j]))]
                self.n_walk += 1
            self.walk_rows.append(row)

    def _flatten_edges(self) -> None:
        # edge flat arrays
        self.edge_rows, self.edge_label, self.edge_req, self.edge_to_name = [], {}, {}, {}
        self.n_edges = 0
        for i in range(1, self.total_nodes + 1):
            row = []
            labs, reqs, tons = {}, {}, {}
            for k, (to, cost, kind, label, req, toname) in enumerate(self.edges.get(i, []), 1):
                row += [to, rnd(cost), kind]
                if label:
                    labs[k] = label
                if req:
                    reqs[k] = req
                if toname:
                    tons[k] = toname
                self.n_edges += 1
            self.edge_rows.append(row or False)
            if labs:
                self.edge_label[i] = labs
            if reqs:
                self.edge_req[i] = reqs
            if tons:
                self.edge_to_name[i] = tons
        self._flatten_walks()

    def _write_edge_metadata(self, w: TextIO) -> None:
        w.write("W.node_lock = {}\n")
        lk = sorted(self.node_lock.items())
        for i in range(0, len(lk), 500):
            w.write(";(function(L)\n")
            w.writelines(f"L[{int(k)}]={lua_val(v)!s}\n" for k, v in lk[i : i + 500])
            w.write("end)(W.node_lock)\n")
        for name, dct in (
            ("edge_label", self.edge_label),
            ("edge_req", self.edge_req),
            ("edge_to_name", self.edge_to_name),
        ):
            w.write(f"W.{name} = {{}}\n;(function(L)\n")
            w.writelines(
                "L[{}]={{{!s}}}\n".format(
                    int(k), ",".join((f"[{int(kk)}]={lua_str(vv)!s}" for kk, vv in sorted(v.items())))
                )
                for k, v in sorted(dct.items())
            )
            w.write(f"end)(W.{name})\n")
        # localisation additions (docs/DATA_CONTRACT.md "Localisation")
        w.write("W.node_service = {}\n;(function(L)\n")
        w.writelines(f"L[{int(k)}]={lua_str(v)!s}\n" for k, v in sorted(self.node_service.items()))
        w.write("end)(W.node_service)\n")

    def _write_world(self) -> None:

        OUT.mkdir(parents=True, exist_ok=True)
        space_nodes = {sp: lst for sp, lst in self.nodes_in.items() if lst}
        with (OUT / "world.lua").open("w", encoding="utf-8") as w:
            w.write("-- GENERATED by tools/build_world.py -- do not edit. See docs/DATA_CONTRACT.md\n")
            w.write("local W = { version = 1 }\n" + CAT)
            w.write("W.spaces = {}\n")
            sp_items = sorted(self.spaces.items())
            for i in range(0, len(sp_items), 400):
                w.write(";(function(S)\n")
                for k, v in sp_items[i : i + 400]:
                    w.write("S[{}]={{name={}}}\n".format(lua_str(k), lua_str(v["name"])))
                w.write("end)(W.spaces)\n")
            emit_array(w, "W.node_space", self.nodes["space"])
            emit_array(w, "W.node_x", self.nodes["x"])
            emit_array(w, "W.node_y", self.nodes["y"])
            emit_array(w, "W.node_z", self.nodes["z"])
            emit_array(w, "W.node_kind", self.nodes["kind"])
            emit_array(w, "W.node_ref", self.nodes["ref"])
            emit_array(w, "W.node_label", self.nodes["label"])
            emit_array(w, "W.edges", self.edge_rows, 500)
            emit_array(w, "W.walk", self.walk_rows, 300)
            self._write_edge_metadata(w)
            w.write("W.space_alias = {}\n")
            al = sorted(self.space_alias.items())
            for i in range(0, len(al), 400):
                w.write(";(function(A)\n")
                for k, v in al[i : i + 400]:
                    w.write(f"A[{lua_str(k)}]={lua_str(v)}\n")
                w.write("end)(W.space_alias)\n")
            w.write("W.space_nodes = {}\n")
            sn = sorted(space_nodes.items())
            for i in range(0, len(sn), 150):
                w.write(";(function(S)\n")
                for k, v in sn[i : i + 150]:
                    if len(v) > CHUNK_SIZE:
                        w.write(f"S[{lua_str(k)}]={{}}\n")
                        for j in range(0, len(v), 1200):
                            w.write(
                                "cat(S[{}],{{{}}})\n".format(lua_str(k), ",".join(map(str, v[j : j + 1200])))
                            )
                    else:
                        w.write("S[{}]={{{}}}\n".format(lua_str(k), ",".join(map(str, v))))
                w.write("end)(W.space_nodes)\n")
            w.write(
                f"W.divine = {lua_val(self.divine)}\nW.almsivi = "
                f"{lua_val(self.almsivi)}\nW.divine_other = "
                f"{lua_val(self.divine_other)}\nW.almsivi_other = "
                f"{lua_val(self.almsivi_other)}\n"
            )
            w.write(
                "W.counts = "
                f"{{nodes={int(self.total_nodes)}, edges={int(self.n_edges)}, "
                f"walk={int(self.n_walk)}}}\nreturn W\n"
            )
        log(
            f"world.lua: {int(self.total_nodes)} nodes ({len(self.ext_all)} ext), "
            f"{int(self.n_edges)} action edges, {int(self.n_walk)} exterior directed "
            "walk edges"
        )
        kinds = collections.Counter(self.nodes["kind"])
        log(f"node kinds: {dict(kinds)}")

    def _write_locations(self) -> None:

        # ---- locations & names
        # ------------------------------------------------------------------------------
        build_locations(self.objects, self.all_refs_by_id, self.obj_by_id, self.travel_nodes, self.doors)
        # Keep alternate actor destinations in the same coordinate system as the graph.
        gardens = self.lm.space("old mournhold: temple gardens", "Shunari Eye-Fly")
        with (OUT / "actor_places.lua").open("w", encoding="utf-8") as w:
            entry = f" ['shunari eye-fly'] = {{ {lua_str(gardens)} }} " if gardens in self.spaces else ""
            w.write(f"-- Generated by tools/build_world.py\nreturn {{{entry}}}\n")
        # tests/fixtures/locale_names.lua: English cell name (lower case, as the tests spell it) -> space
        # key / display name in the active data

    def _write_metadata(self) -> None:
        fx = ROOT / "tests" / "fixtures"
        if Path(fx).is_dir():
            en_cells = sorted(
                {
                    c["name"]
                    for c in (
                        json.loads((Path(locale_map.RAW_EN) / "cells.json").read_text(encoding="utf-8"))
                        if self.locale != "en" and (Path(locale_map.RAW_EN) / "cells.json").exists()
                        else self.cells
                    )
                    if c["interior"]
                }
            )
            with (Path(fx) / (f"locale_names_{self.locale}.lua")).open("w", encoding="utf-8") as w:
                w.write(
                    f"-- GENERATED by tools/build_world.py (locale {self.locale}) -- "
                    "do not edit. English cell name (lower case) -> value in the "
                    "active data.\n"
                )
                w.write(
                    "-- space[en key] = space key of the active build; name[en key] "
                    "= display name (what world.spaces[key].name holds)\n"
                )
                w.write("local space, name = {}, {}\n")
                for en in en_cells:
                    act = self.lm.cell(en) or en
                    w.write(
                        f"space[{lua_str(lc(en))}]={lua_str(lc(act))} "
                        f"name[{lua_str(lc(en))}]={lua_str(self.cdisp(act))}\n"
                    )
                w.write(f"return {{ locale = {lua_str(self.locale)}, space = space, name = name }}\n")
        with (OUT / "meta.lua").open("w", encoding="utf-8") as w:
            w.write(
                "-- GENERATED by tools/build_world.py -- do not edit. See "
                "docs/DATA_CONTRACT.md (Localisation)\n"
            )
            w.write(
                "return {{ locale = {}, encoding = {}, built_from = {} }}\n".format(
                    lua_str(self.locale),
                    lua_str(self.manifest.get("encoding", "win1252")),
                    lua_val(
                        [Path(self.manifest["files"][f]["path"]).name for f in self.manifest["load_order"]]
                    ),
                )
            )
        log("meta.lua: locale={} encoding={}".format(self.locale, self.manifest.get("encoding")))
        log(f"build_world finished in {time.time() - self.t0:.1f}s")
        with REPORT.open("w", encoding="utf-8") as f:
            f.write("\n".join(LOG) + "\n")

    def run(self) -> None:
        """Generate the travel graph and location tables."""
        self._load_inputs()
        self._index_spaces()
        self._init_nodes()
        self._index_nodes()
        self._collect_doors()
        self._register_doors()
        self._pair_doors()
        self._index_references()
        self._collect_travel()
        self._link_travel()
        self._prepare_teleports()
        self._init_teleports()
        self._dialogue_teleports()
        self._object_teleports()
        self._override_teleports()
        self._load_pathgrids()
        self._sample_exterior()
        self._register_exterior()
        self._link_roads()
        self._prepare_links()
        self._link_neighbours()
        self._find_components()
        self._connect_components()
        self._index_markers()
        self._flatten_edges()
        self._write_world()
        self._write_locations()
        self._write_metadata()


def main() -> None:
    """Build the world data for one language."""
    WorldBuilder().run()


ITEM_TYPES = {"WEAP", "ARMO", "CLOT", "BOOK", "ALCH", "INGR", "APPA", "LOCK", "PROB", "REPA", "LIGH", "MISC"}
PLACEABLE = ITEM_TYPES | {"CONT", "ACTI", "CREA", "NPC_", "DOOR"}


class LocationBuilder:
    """Index quest targets and holder positions in lazily loaded chunks."""

    def __init__(
        self,
        objects: list[Record],
        all_refs_by_id: Record,
        obj_by_id: dict[str, Record],
        travel_nodes: list[Any],
        doors: list[Record],
    ) -> None:
        """Initialize the placement index from the world build."""
        self.objects = objects
        self.all_refs_by_id = all_refs_by_id
        self.obj_by_id = obj_by_id
        self.travel_nodes = travel_nodes
        self.doors = doors
        self.needed = None
        if NEEDED.exists():
            self.needed = {
                line.strip().lower()
                for line in NEEDED.read_text(encoding="utf-8").splitlines()
                if line.strip()
            }
            log(f"needed_ids.txt: {len(self.needed)} ids")
        else:
            log(f"build/needed_ids.txt absent: including every non-NPC id with <= {int(MAX_LOC)} placements")
        self.locs = collections.defaultdict(list)
        for idl, lst in all_refs_by_id.items():
            o = obj_by_id.get(idl)
            if o is None or o["type"] not in PLACEABLE:
                continue
            for sp, p in lst:
                self.locs[idl].append((sp, rnd(p[0]), rnd(p[1]), rnd(p[2]), None))

    def _locate_inventory(self) -> None:
        # containment: container / NPC / creature inventories -> holder placements
        held = collections.defaultdict(list)
        for o in self.objects:
            if o["type"] not in ("CONT", "NPC_", "CREA") or not o.get("inventory"):
                continue
            hid = o["id"].lower()
            hp = self.locs.get(hid)
            if not hp:
                continue
            for it in o["inventory"]:
                iid = it["id"].lower()
                io = self.obj_by_id.get(iid)
                if io is None or io["type"] not in ITEM_TYPES:
                    continue
                for sp, x, y, z, _ in hp:
                    held[iid].append((sp, x, y, z, hid))
        for iid, lst in held.items():
            self.locs[iid].extend(lst)

    def _locate_spawns(self) -> None:
        # leveled-list spawn points, PlaceAtMe/PlaceItem script spawns (ids with no cell placement of
        # their own)

        _refs = {i: [(sp, p[0], p[1], p[2]) for sp, p in v] for i, v in self.all_refs_by_id.items()}
        _scripts = (
            json.loads((RAW / "scripts.json").read_text(encoding="utf-8"))
            if (RAW / "scripts.json").exists()
            else []
        )
        nsp = 0
        for iid, lst in spawn_placements(
            self.objects, _scripts, _refs, {sp for v in _refs.values() for sp, *_ in v if sp != "@ext"}
        ).items():
            io = self.obj_by_id.get(iid)
            if io is None or iid in self.locs:
                continue
            for sp, x, y, z, src in lst:
                self.locs[iid].append((sp, rnd(x), rnd(y), rnd(z), src))
            nsp += 1
        log(f"spawn-derived placements for {int(nsp)} ids")

    def _rank_locations(self) -> None:
        forced = {o["id"].lower() for o in self.objects if o["type"] == "NPC_"}
        forced |= {o["id"].lower() for _, o, _, _, _ in self.travel_nodes}
        forced |= {d["id"] for d in self.doors}
        self.out = {}
        self.truncated = 0
        for idl, locations in self.locs.items():
            o = self.obj_by_id[idl]
            want = (
                (o["type"] == "NPC_")
                or (self.needed is not None and idl in self.needed)
                or (self.needed is None and len(locations) <= MAX_LOC)
            )
            if idl in forced and o["type"] != "DOOR":
                want = True
            if idl in forced and o["type"] == "DOOR" and self.needed is None and len(locations) <= MAX_LOC:
                want = True
            if not want:
                continue
            lst = sorted(set(locations), key=lambda t: (t[0], t[1], t[2], t[3], t[4] or ""))
            trunc = False
            if len(lst) > MAX_LOC:
                lst = [lst[(i * len(lst)) // MAX_LOC] for i in range(MAX_LOC)]
                trunc = True
                self.truncated += 1
            self.out[idl] = (lst, trunc)

    def _resolve_names(self) -> None:
        self.names = {}
        for idl in self.out:
            nm = self.obj_by_id[idl].get("name")
            if nm:
                self.names[idl] = nm
        # A locked door's key may never be a direct quest target.
        for door in self.doors:
            key = door.get("key")
            if key and self.obj_by_id.get(key, {}).get("name"):
                self.names[key] = self.obj_by_id[key]["name"]
        # missing: needed ids with no placement
        if self.needed is not None:
            miss = sorted(i for i in self.needed if i not in self.out)
            log(
                "needed ids without any placement ({}): {!s}".format(
                    len(miss), ", ".join(miss[:40]) + (" ..." if len(miss) > MAX_EXAMPLES else "")
                )
            )
            for i in miss:
                if i in self.obj_by_id and self.obj_by_id[i].get("name"):
                    self.names[i] = self.obj_by_id[i]["name"]

    def _measure(self) -> None:
        self.nplace = sum(len(v[0]) for v in self.out.values())
        log(
            f"locations: {len(self.out)} ids, {int(self.nplace)} placements, "
            f"{int(self.truncated)} truncated to {int(MAX_LOC)}"
        )

        # chunk by stable hash of id

    def h(self, s: str) -> int:
        """Hash a UTF-8 identifier using the runtime's chunk selection algorithm."""
        v = 5381
        for ch in s.encode("utf-8"):
            v = (v * 33 + ch) & 0xFFFFFFFF
        return v

    def _write_chunks(self) -> None:
        nchunks = max(1, math.ceil(self.nplace / 12000.0))
        chunks = [{} for _ in range(nchunks)]
        for idl, v in self.out.items():
            chunks[self.h(idl) % nchunks][idl] = v
        for f in [entry.name for entry in OUT.iterdir()]:
            if re.match(r"locations_\d+\.lua$", f):
                (OUT / f).unlink()
        for n, ch in enumerate(chunks, 1):
            with (OUT / (f"locations_{int(n)}.lua")).open("w", encoding="utf-8") as w:
                w.write("-- GENERATED by tools/build_world.py -- do not edit\nlocal L = {}\n")
                items = sorted(ch.items())
                for i in range(0, len(items), 150):
                    w.write(";(function(L)\n")
                    for idl, (lst, trunc) in items[i : i + 150]:
                        body = ",".join(
                            "{{{}}}".format(",".join(lua_val(c) for c in loc if c is not None)) for loc in lst
                        )
                        w.write(
                            "L[{}]={{{}{}}}\n".format(lua_str(idl), body, ",truncated=true" if trunc else "")
                        )
                    w.write("end)(L)\n")
                w.write("return L\n")
        with (OUT / "locations.lua").open("w", encoding="utf-8") as w:
            w.write(f"return require('scripts.wayfinder.logic.locations')(..., {nchunks})\n")

    def _write_names(self) -> None:
        with (OUT / "names.lua").open("w", encoding="utf-8") as w:
            w.write("-- GENERATED by tools/build_world.py -- do not edit\nlocal T = {}\n")
            items = sorted(self.names.items())
            for i in range(0, len(items), 1000):
                w.write(";(function(T)\n")
                for k, v in items[i : i + 1000]:
                    w.write(f"T[{lua_str(k)}]={lua_str(v)}\n")
                w.write("end)(T)\n")
            w.write("return T\n")
        for f in sorted([entry.name for entry in OUT.iterdir()]):
            if f in ("world.lua", "names.lua", "locations.lua") or f.startswith("locations_"):
                log(f"  {f!s:<18} {(OUT / f).stat().st_size / 1024:8.1f} KB")

    def run(self) -> None:
        """Write the name index and partitioned location tables."""
        self._locate_inventory()
        self._locate_spawns()
        self._rank_locations()
        self._resolve_names()
        self._measure()
        self._write_chunks()
        self._write_names()


def build_locations(
    objects: list[Record],
    all_refs_by_id: Record,
    obj_by_id: dict[str, Record],
    travel_nodes: list[Any],
    doors: list[Record],
) -> None:
    """Build the location index used by the runtime."""
    LocationBuilder(objects, all_refs_by_id, obj_by_id, travel_nodes, doors).run()


if __name__ == "__main__":
    main()
