"""Format English hints with stable wording."""

from __future__ import annotations

import re
from types import MappingProxyType
from typing import Literal


class En:
    """English quest and navigation wording."""

    stats: MappingProxyType[str, str] = MappingProxyType({})
    higher = " or higher"
    locale = "en"
    VVARDENFELL = "Vvardenfell"
    OUTSIDE = "outside"

    # ---- lists of names: [(name, count)], limit
    def list_names(self, items: list[tuple[str, int]], limit: int = 3) -> str:
        """Format counted targets with a limit on visible names."""
        n = [f"{x!s} x{int(c)}" if c > 1 else x for x, c in items]
        if len(n) > limit:
            return ", ".join(n[:limit]) + f" (+{len(n) - limit} more)"
        if len(n) > 1:
            return ", ".join(n[:-1]) + " and " + n[-1]
        return n[0] if n else "?"

    # ---- speakers
    def nearest(self, who: str) -> str:
        """Mark the closest matching target."""
        return f"{who} (nearest)"

    def spec_member(self, fname: str) -> str:
        """Describe a speaker by faction membership."""
        return f"a member of {fname}"

    def spec_class(self, cid: str, _name: str, /) -> str:
        """Describe a speaker by class."""
        return "a " + cid.title()

    def spec_cell(self, cid: str, _name: str, /) -> str:
        """Describe a speaker by location."""
        return "someone in " + cid.title()

    def spec_race(self, rid: str, _name: str, /) -> str:
        """Describe a speaker by race."""
        return "a " + rid.title()

    def spec_npc(self) -> str:
        """Describe a speaker without identifying details."""
        return "an NPC"

    # ---- dialogue
    def persuade(self, who: str, result: str) -> str:
        """Format a persuasion action."""
        action = {
            "Bribe Success": "Bribe",
            "Intimidate Success": "Intimidate",
            "Admire Success": "Admire",
            "Taunt Success": "Taunt",
        }[result]
        return f"Use Persuasion on {who} and succeed with {action}."

    def talk(self, who: str, topic: str | Literal[False], choice: str | Literal[False]) -> str:
        """Format a conversation with its topic and response."""
        h = f"Talk to {who}"
        if topic:
            h += f' about "{topic}"'
        if choice:
            h += f' (choose: "{choice}")'
        return h + "."

    def bring(self, items: str, who: str, topic: str | Literal[False], choice: str | Literal[False]) -> str:
        """Describe an item delivery and the following dialogue."""
        h = f"Give {items} to {who}"
        if topic:
            h += f' (ask about "{topic}")'
        if choice:
            h += f' (choose: "{choice}")'
        return h + "."

    # ---- script objectives
    def kill(self, names: str | None, count: int = 1) -> str:
        """Describe a kill objective with its target count."""
        return "Kill {}{}.".format(names or "the target", f" ({int(count)})" if count > 1 else "")

    def activate(self, names: str | None) -> str:
        """Describe an activation objective."""
        return "Activate {!s}.".format("the " + names if (names is not None and names) else "the object")

    def equip(self, names: str | None) -> str:
        """Describe an equipment requirement."""
        return "Equip {!s}.".format(names or "the item")

    def get(self, names: str) -> str:
        """Describe an item collection objective."""
        return f"Get {names}."

    def escort(self, names: str | None, where: str) -> str:
        """Format an escort and its destination."""
        return "Escort {}{}.".format(names or "the NPC", (" to " + where) if where else "")

    def goto_cell(self, name: str) -> str:
        """Direct the player to a cell."""
        return f"Go to {name}."

    def goto_names(self, names: str | None) -> str:
        """Format a destination from target names."""
        return "Go to {!s}.".format(names or "the location")

    def wait(self, days: int | None) -> str:
        """Describe a delay in game days."""
        return (
            (f"Wait about {int(days)} days (rest or travel).")
            if days is not None and days > 1
            else "Wait a day."
        )

    def sleep(self) -> str:
        """Prompt the player to rest."""
        return "Sleep (rest) in a bed; this happens while you sleep."

    def unknown(self, script: str) -> str:
        """Identify a script whose trigger could not be inferred."""
        return f"Continue the quest (unknown trigger: script {script})."

    def pcspawn(self, names: str, *, plural: bool) -> str:
        """Describe targets that appear next to the player."""
        return (
            f"{names} will appear next to you (spawned by a script) when its trigger fires; "
            f"deal with {'them' if plural else 'it'} then."
        )

    def note(self) -> str:
        """Prompt the player to continue the quest."""
        return "Continue the quest."

    def nothing(self) -> str:
        """Explain why the current step has no location."""
        return (
            "Nothing can be located for this step (the script that advances it is not "
            "attached to anything); keep playing the quest."
        )

    # ---- requires texts
    def stat(self, label: str, op: str, val: float) -> str:
        """Format a stat comparison."""
        return f"{label} {op} {val}"

    def member_of(self, fname: str, rank: int | str | None = None) -> str:
        """Describe a faction and optional minimum rank."""
        t = f"Member of {fname}"
        if rank is not None:
            t += f", rank {rank} or higher"
        return t

    # ---- world labels
    def region(self, n: str) -> str:
        """Format a region label."""
        return re.sub(r" Region$", "", n)

    SERVICE = MappingProxyType(
        {
            "strider": "Silt Strider",
            "boat": "Boat",
            "gondola": "Gondola",
            "guild": "Mages Guild teleport",
            "travel": "Travel",
        }
    )

    def service_node(self, service: str, npc: str) -> str:
        """Label a transport stop."""
        return f"{service} ({npc})"

    def service_edge(self, service: str, town: str) -> str:
        """Label a transport connection."""
        return f"{service} to {town}"

    def ask_transport(self, npc: str, cell: str) -> str:
        """Describe a journey arranged through an NPC."""
        return f"Ask {npc} for transport to {cell}"

    def use_portal(self, obj: str, cell: str) -> str:
        """Describe a portal and its destination."""
        return f"Use the {obj} to reach {cell}"

    PORTAL = "portal"
    TELEPORT = "teleport"
