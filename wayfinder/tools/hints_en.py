"""English sentence templates of the generated hints (the reference wording; output must stay byte-identical)."""

import re


class En:
    locale = "en"
    VVARDENFELL = "Vvardenfell"
    OUTSIDE = "outside"

    # ---- lists of names: [(name, count)], limit
    def list_names(self, items, limit=3):
        n = ["%s x%d" % (x, c) if c > 1 else x for x, c in items]
        if len(n) > limit:
            return ", ".join(n[:limit]) + " (+%d more)" % (len(n) - limit)
        if len(n) > 1:
            return ", ".join(n[:-1]) + " and " + n[-1]
        return n[0] if n else "?"

    # ---- speakers
    def nearest(self, who):
        return "%s (nearest)" % who

    def spec_member(self, fname):
        return "a member of %s" % fname

    def spec_class(self, cid, name):
        return "a " + cid.title()

    def spec_cell(self, cid, name):
        return "someone in " + cid.title()

    def spec_race(self, rid, name):
        return "a " + rid.title()

    def spec_npc(self):
        return "an NPC"

    # ---- dialogue
    def persuade(self, who, result):
        action = {
            "Bribe Success": "Bribe",
            "Intimidate Success": "Intimidate",
            "Admire Success": "Admire",
            "Taunt Success": "Taunt",
        }[result]
        return f"Use Persuasion on {who} and succeed with {action}."

    def talk(self, who, topic, choice):
        h = "Talk to %s" % who
        if topic:
            h += ' about "%s"' % topic
        if choice:
            h += ' (choose: "%s")' % choice
        return h + "."

    def bring(self, items, who, topic, choice):
        h = "Give %s to %s" % (items, who)
        if topic:
            h += ' (ask about "%s")' % topic
        if choice:
            h += ' (choose: "%s")' % choice
        return h + "."

    # ---- script objectives
    def kill(self, names, count=1):
        return "Kill %s%s." % (names or "the target", " (%d)" % count if count > 1 else "")

    def activate(self, names):
        return "Activate %s." % ("the " + names if names else "the object")

    def equip(self, names):
        return "Equip %s." % (names or "the item")

    def get(self, names):
        return "Get %s." % names

    def escort(self, names, where):
        return "Escort %s%s." % (names or "the NPC", (" to " + where) if where else "")

    def goto_cell(self, name):
        return "Go to %s." % name

    def goto_names(self, names):
        return "Go to %s." % (names or "the location")

    def wait(self, days):
        return ("Wait about %d days (rest or travel)." % days) if days and days > 1 else "Wait a day."

    def sleep(self):
        return "Sleep (rest) in a bed; this happens while you sleep."

    def unknown(self, script):
        return "Continue the quest (unknown trigger: script %s)." % script

    def pcspawn(self, names, plural):
        return (
            "%s will appear next to you (spawned by a script) when its trigger fires; deal with %s then."
            % (names, "them" if plural else "it")
        )

    def note(self):
        return "Continue the quest."

    def nothing(self):
        return "Nothing can be located for this step (the script that advances it is not attached to anything); keep playing the quest."

    # ---- requires texts
    def stat(self, label, op, val):
        return "%s %s %s" % (label, op, val)

    def member_of(self, fname, rank=None):
        t = "Member of %s" % fname
        if rank is not None:
            t += ", rank %s or higher" % rank
        return t

    # ---- world labels
    def region(self, n):
        return re.sub(r" Region$", "", n)

    SERVICE = {
        "strider": "Silt Strider",
        "boat": "Boat",
        "gondola": "Gondola",
        "guild": "Mages Guild teleport",
        "travel": "Travel",
    }

    def service_node(self, service, npc):
        return "%s (%s)" % (service, npc)

    def service_edge(self, service, town):
        return "%s to %s" % (service, town)

    def ask_transport(self, npc, cell):
        return "Ask %s for transport to %s" % (npc, cell)

    def use_portal(self, obj, cell):
        return "Use the %s to reach %s" % (obj, cell)

    PORTAL = "portal"
    TELEPORT = "teleport"
