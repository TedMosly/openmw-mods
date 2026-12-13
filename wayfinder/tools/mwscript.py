"""MWScript parser for Wayfinder: comment stripping, tokenising, if/elseif/else/endif guard tracking.

Works for INFO result scripts and for SCPT records.  Output of parse_script():

    Script.events : list of Event(cmd, ref, args, guards, line)
        cmd    lower-case command name ("journal", "choice", "addtopic", "startscript", "positioncell", ...)
        ref    object prefix before "->" (lower-case, quotes stripped) or None
        args   list of string tokens (quotes stripped; commas are separators)
        guards list of Cond (conjunction of every enclosing branch condition, negated for else-branches)
    Script.aliases : local var -> journal quest id (lower) for `set v to GetJournalIndex "Q"`
    Script.assigns : local var -> set of constant ints assigned with `set v to N`
    Script.commands: set of every lower-case command / function name seen (also inside conditions)

Cond = dict(k=kind, name=..., ref=..., op=..., val=..., fn=...)
    kind: journal (name = quest id lower), item, dead, ondeath, onactivate, onpcequip, pccell, cellchanged,
          distance, aipackagedone, aipackage, timer, buttons, var (generic variable / unknown function)
"""

from __future__ import annotations

import re
import sys
from typing import TYPE_CHECKING, Any

if TYPE_CHECKING:
    from collections.abc import Iterator

Record = dict[str, Any]

QUOTES = 2
JOURNAL_ARGS = 2

if sys.version_info >= (3, 12):
    from typing import override
else:
    from typing_extensions import override


NUM = re.compile(r"^[+-]?\d+(\.\d+)?$")
LINE_RE = re.compile(
    r'^\s*(?:(?P<ref>"[^"]*"|[^\s,"<>=!()]+?)\s*->\s*)?(?P<cmd>[A-Za-z_][\w]*)(?P<rest>.*)$', re.DOTALL
)
TOK_RE = re.compile(r'"[^"]*"|[^\s,"]+')
OP_RE = re.compile(r"(==|!=|>=|<=|>|<|=)")
NEG = {"==": "!=", "!=": "==", ">=": "<", "<": ">=", ">": "<=", "<=": ">"}

FUNC_KIND = {
    "getjournalindex": "journal",
    "getitemcount": "item",
    "getdeadcount": "dead",
    "ondeath": "ondeath",
    "onactivate": "onactivate",
    "onpcequip": "onpcequip",
    "getpccell": "pccell",
    "cellchanged": "cellchanged",
    "getdistance": "distance",
    "getaipackagedone": "aipackagedone",
    "getcurrentaipackage": "aipackage",
    "getsecondspassed": "timer",
    "getbuttonpressed": "buttons",
    "gethourspassed": "timer",
    "getdayspassed": "timer",
    "getdaypassed": "timer",
}


def strip_comment(line: str) -> str:
    """Strip comments outside string literals."""
    inq = False
    for i, ch in enumerate(line):
        if ch == '"':
            inq = not inq
        elif ch == ";" and not inq:
            return line[:i]
    return line


def tokens(s: str) -> list[str]:
    """Split a command into arguments while preserving quoted strings."""
    return [t[1:-1] if t.startswith('"') else t for t in TOK_RE.findall(s)]


def _unq(s: str | None) -> str | None:
    if s is None:
        return None
    s = s.strip()
    if len(s) >= QUOTES and s[0] == '"' and s[-1] == '"':
        s = s[1:-1]
    return s.lower()


class Event:
    """One script command with its target and enclosing conditions."""

    __slots__ = ("args", "cmd", "guards", "line", "ref")

    def __init__(self, cmd: str, ref: str | None, args: list[str], guards: list[Record], line: str) -> None:
        """Store the command and its source line."""
        self.cmd, self.ref, self.args, self.guards, self.line = cmd, ref, args, guards, line

    @override
    def __repr__(self) -> str:
        return f"Event({self.cmd!s},{self.ref!s},{self.args!s},{len(self.guards)} guards)"


class Script:
    """Parsed commands, aliases and variable assignments."""

    def __init__(self) -> None:
        """Start an empty script index."""
        self.events: list[Event] = []
        self.aliases = {}
        self.assigns = {}
        self.commands = set()
        # var -> True when set to 1 inside a guarded block (DoOnce flag candidates)
        self.var_assign_guarded = {}

    def journal_events(self) -> list[Event]:
        """Select commands that advance the journal."""
        return [e for e in self.events if e.cmd == "journal"]


def _find_operator(t: str) -> tuple[str | None, int]:
    inq, op, pos = False, None, -1
    i = 0
    while i < len(t):
        ch = t[i]
        if ch == '"':
            inq = not inq
        elif not inq and ch == "-" and t[i + 1 : i + 2] == ">":
            i += 2
            continue
        elif not inq:
            m = OP_RE.match(t, i)
            if m:
                op, pos = str(m.group(1)), i
                break
        i += 1
    return op, pos


def _operands(t: str, op: str | None, pos: int) -> tuple[str, str, str]:
    if op is not None:
        lhs, rhs = t[:pos].strip(), t[pos + len(op) :].strip()
        if op == "=":
            op = "=="
        # operator-length fix for two-char ops
        if t[pos : pos + 2] in ("==", "!=", ">=", "<="):
            rhs = t[pos + 2 :].strip()
    else:
        lhs, rhs, op = t, "0", "!="
    rhs = rhs.strip().strip("() \t").strip('"')
    lhs = lhs.strip()
    while lhs.startswith("(") and lhs.count("(") > lhs.count(")"):
        lhs = lhs[1:].strip()
    while lhs.startswith("(") and lhs.endswith(")"):
        lhs = lhs[1:-1].strip()
    lhs = lhs.rstrip(")").strip() if lhs.count(")") > lhs.count("(") else lhs
    return lhs, rhs, op


def parse_cond(text: str, script: Script | None = None) -> Record:
    """Parse the text inside if( ... ) into a Cond dict (un-negated)."""
    t = text.strip()
    while t.startswith("(") and t.endswith(")"):
        t = t[1:-1].strip()
    # operator outside quotes
    op, pos = _find_operator(t)
    lhs, rhs, op = _operands(t, op, pos)
    m = LINE_RE.match(lhs)
    if not m:
        return {
            "k": "var",
            "name": lhs.lower(),
            "fn": lhs.lower(),
            "ref": None,
            "args": [],
            "op": op,
            "val": rhs,
        }
    ref = _unq(m.group("ref"))
    fn = m.group("cmd").lower()
    args = tokens(m.group("rest"))
    c = {"fn": fn, "ref": ref, "args": [a.lower() for a in args], "op": op, "val": rhs}
    k = FUNC_KIND.get(fn)
    if k is None:
        if script is not None and fn in script.aliases:
            c.update(k="journal", name=script.aliases[fn])
        else:
            c.update(k="var", name=fn)
        return c
    c["k"] = k
    if k in {"journal", "item"}:
        c["name"] = c["args"][0] if c["args"] else None
    elif k == "dead":
        c["name"] = c["args"][0] if c["args"] else ref
    elif k in {"pccell", "distance"}:
        c["name"] = c["args"][0] if c["args"] else None
    else:
        c["name"] = ref or (c["args"][0] if c["args"] else None)
    return c


def negate(c: Record) -> Record:
    """Invert a condition for an alternative branch."""
    d = dict(c)
    d["op"] = NEG.get(c["op"], c["op"])
    return d


def _assign(sc: Script, stack: list[Record], rest: str) -> None:
    mm = re.match(r"^\s*([\w\.\"]+)\s+to\s+(.*)$", rest.strip(), re.IGNORECASE | re.DOTALL)
    if mm:
        var = mm.group(1).strip('"').lower()
        expr = mm.group(2).strip()
        em = LINE_RE.match(expr)
        if em and em.group("cmd").lower() == "getjournalindex":
            a = tokens(em.group("rest"))
            if a:
                sc.aliases[var] = a[0].lower()
        elif NUM.match(expr):
            sc.assigns.setdefault(var, set()).add(int(float(expr)))
            if stack and float(expr) == 1:
                sc.var_assign_guarded[var] = True
        else:
            sc.assigns.setdefault(var, set()).add(None)


def _branch(sc: Script, stack: list[Record], cmd: str, rest: str) -> bool:
    if cmd in ("if", "while"):
        c = parse_cond(rest, sc)
        stack.append({"prev": [], "cur": c})
        sc.commands.add(c["fn"])
        return True
    if cmd == "elseif":
        if stack:
            f = stack[-1]
            if f["cur"] is not None:
                f["prev"].append(f["cur"])
            f["cur"] = parse_cond(rest, sc)
            sc.commands.add(f["cur"]["fn"])
        return True
    if cmd == "else":
        if stack:
            f = stack[-1]
            if f["cur"] is not None:
                f["prev"].append(f["cur"])
            f["cur"] = None
        return True
    if cmd in ("endif", "endwhile"):
        if stack:
            stack.pop()
        return True
    return False


def _guards(stack: list[Record]) -> list[Record]:
    g = []
    for f in stack:
        g.extend(negate(p) for p in f["prev"])
        if f["cur"] is not None:
            g.append(f["cur"])
    return g


def parse_script(text: str) -> Script:
    """Parse script commands and track their enclosing branches."""
    sc = Script()
    # Each frame keeps previous branch conditions and the current guard.
    stack = []

    for raw in text.replace("\r", "\n").split("\n"):
        line = strip_comment(raw).strip()
        if not line:
            continue
        m = LINE_RE.match(line)
        if not m:
            continue
        ref = _unq(m.group("ref"))
        cmd = m.group("cmd").lower()
        rest = m.group("rest")
        if cmd in ("begin", "end", "short", "long", "float", "scriptname"):
            continue
        sc.commands.add(cmd)
        if _branch(sc, stack, cmd, rest):
            continue
        if cmd == "set":
            _assign(sc, stack, rest)
            continue
        if cmd == "return":
            continue
        args = tokens(rest)
        sc.events.append(Event(cmd, ref, args, _guards(stack), line))
    # normalise journal events: ("Journal", quest, index)
    for e in sc.events:
        if e.cmd == "journal" and len(e.args) >= JOURNAL_ARGS:
            e.args = [e.args[0].lower(), e.args[1]]
    return sc


def journal_calls(script: Script) -> Iterator[tuple[str, int | None, str | None, Event]]:
    """Yield (quest_id_lower, index_int_or_None, var_name_or_None, event)."""
    for e in script.events:
        if e.cmd != "journal" or len(e.args) < JOURNAL_ARGS:
            continue
        q, i = e.args[0], e.args[1]
        if NUM.match(i):
            yield q, int(float(i)), None, e
        else:
            yield q, None, i.lower(), e


def choices(script: Script) -> list[tuple[str, int]]:
    """Return list of (text, number) for every Choice command in the script."""
    out = []
    for e in script.events:
        if e.cmd == "choice":
            a = e.args
            out.extend((a[i], int(float(a[i + 1]))) for i in range(0, len(a) - 1, 2) if NUM.match(a[i + 1]))
    return out
