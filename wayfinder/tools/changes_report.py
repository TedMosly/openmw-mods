# /// script
# requires-python = ">=3.10"
# dependencies = ["pyyaml", "typing-extensions; python_version < '3.12'"]
# ///
"""Per-fix before/after report for the quest generator:  uv run tools/changes_report.py  ->  build/reports/generator_changes.md

For every fix F (WF_DISABLE switch in build_quests.py) it builds with F disabled and with everything enabled, compares the oracle
agreement (tools/oracle.py) and lists the NON-overridden stages whose rank-1 changed.  Ends with a normal full build so the
generated data are left in the final state.  Takes about a minute.
"""

import json
import os
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import oracle
from qmodel import REPORTS, ROOT

FIXES = [
    (
        "G",
        "Kill-first: `talk giver, requires dead X` gets an explicit `kill X` objective directly before it (`prereq_of` = 1-based index of the dependent objective in the list, `count` for >1 kills); the `dead` require stays. Not added for failure branches.",
    ),
    (
        "M",
        "Alternative INFO variants that lead to the same next index are first-match alternatives: the merged objective keeps only requirements common to ALL variants (item/dead/gold: lowest count; journal >=: lowest value). Journal gates on another quest are dropped on non-start stages when every setter of the stage already required them, for `!=` gates, and for gates on a sibling id of the same quest group.",
    ),
    (
        "N",
        "Failure / aftermath branches rank last and carry `failure = true`. Evidence: failure words in the journal text of the target stage (strong words always; weaker ones only when the target stage is terminal), `X was dead` text or killing the giver when a friendly path to the same NPC exists and the quest is not a kill assignment, penalising result scripts (expulsion, negative reputation, disposition drop + Goodbye), killing an escortee.",
    ),
    (
        "I",
        "Finished stages keep an objective only when it leads back to an UNFINISHED stage (a restart); finished -> finished aftermath chatter is dropped. Kill-first prerequisites survive with their parent.",
    ),
    (
        "E",
        "Stage indexes a setter produces but that have no journal INFO are emitted as stages with `no_text = true` (45 stages). Candidates that lead to such a stage rank after real ones and get no kill-first objective.",
    ),
    (
        "K",
        "Interchangeable item requirements (variants that need different items) become one item requirement `{id = first, ids = {all}}`.",
    ),
    (
        "B",
        "Giver chains: gate of quest N+1's start = journal `>=` requirement on the previous quest, derived (1) from hub topics (Orders/duties/jobs/chores/errands/business/work...): INFOs are listed newest-quest first, the INFO that offers Q is listed right after the INFO gated by Q, so prereq(Q) = that INFO's gate; INFOs with the same reply text are variants (primary one wins); (2) otherwise from the first-start INFO variant (`Q < 1`) gates of the same quest line (id prefix), intersected over variants. Only added to start objectives that talk to that giver/its faction.",
    ),
    (
        "D",
        'Escorts: an NPC script with an AI-package/OnDeath test and `GetDistance "<object>" < n` is an escort script; all its events (arrival, timer reminders) become `escort` with destination = that object\'s placement (`space`, `pos`); forced-greeting reminder talks of the escortee rank after the escort; killing/needing-dead the escortee is a failure.',
    ),
]


def build(disable):
    env = dict(os.environ, WF_DISABLE=",".join(disable))
    subprocess.run(
        ["uv", "run", os.path.join(ROOT, "tools", "build_quests.py")],
        env=env,
        check=True,
        capture_output=True,
        cwd=ROOT,
    )
    return oracle.summarize(oracle.compute()), oracle.snapshot_data()


def row(s):
    r = s["replace"]
    return r["match"], r["n"]


def main():
    allf = [f for f, _ in FIXES]
    full, snap_all = build([])
    base, snap_base = build(allf)
    per = {}
    for f in allf:
        s, sn = build([f])
        per[f] = (s, sn)
    out = [
        "# Generator changes (oracle-driven)",
        "",
        "Oracle = stages with a `replace` override (vote-group expansions excluded); the generator WITHOUT overrides must reproduce the reviewers' "
        "rank-1 (same action class, overlapping targets or same space, no extra blocking dead/item/journal/gold requires). "
        "The oracle set grows while reviewers keep adding overrides, so every number below is measured on the same set, in one run "
        "(`uv run tools/changes_report.py`).",
        "",
    ]
    b, n = row(base)
    a, _ = row(full)
    out += [
        "## Overall",
        "",
        "- baseline (all fixes off): %d / %d = %.1f%%" % (b, n, 100.0 * b / n),
        "- final (all fixes on): %d / %d = %.1f%%" % (a, n, 100.0 * a / n),
        "- non-overridden stages whose rank-1 changed (baseline -> final): %d"
        % sum(1 for k in snap_all if k in snap_base and snap_base[k]["sig"] != snap_all[k]["sig"]),
        "",
        "### Agreement per mismatch class (baseline -> final)",
        "",
        "| class | baseline | final |",
        "|---|---|---|",
    ]
    for c in oracle.CLASSES:
        out.append(
            "| %s | %d | %d |"
            % (c, base["replace"]["classes"].get(c, 0), full["replace"]["classes"].get(c, 0))
        )
    out.append("| **agree** | %d | %d |" % (b, a))
    out += ["", "Examples of what is still wrong (final):", ""]
    for c, ex in full["replace"]["examples"].items():
        out.append("- %s: %s" % (c, ", ".join(ex)))
    out += ["", "## Per fix (marginal: everything on vs. only this fix off)", ""]
    verdicts = (
        json.load(open(os.path.join(ROOT, "tools", "changes_verdicts.json")))
        if os.path.exists(os.path.join(ROOT, "tools", "changes_verdicts.json"))
        else {}
    )
    lists = []
    for f, rule in FIXES:
        s, sn = per[f]
        m0, n0 = row(s)
        ch = sorted(k for k in snap_all if k in sn and sn[k]["sig"] != snap_all[k]["sig"])
        out += [
            "### Fix %s" % f,
            "",
            "- rule: " + rule,
            "- oracle agreement: without the fix %d/%d (%.1f%%), with %d/%d (%.1f%%), marginal %+d"
            % (m0, n0, 100.0 * m0 / n0, a, n, 100.0 * a / n, a - m0),
            "- non-overridden stages whose rank-1 changes because of this fix: %d" % len(ch),
            "- sample inspected / verdict: " + verdicts.get(f, "(not recorded)"),
            "",
        ]
        lists.append((f, ch, sn))
    out += (
        ["## Rejected experiments", ""]
        + [("- " + x) for x in verdicts.get("_rejected", [])]
        + [
            "",
            "## Non-overridden stages whose rank-1 changed (for reviewers), by fix",
            "",
            "Format: `quest/stage | was | now` (a stage appears under every fix that changes it; `start` = quest start).",
            "",
        ]
    )

    def fmt(g):
        return (
            "-"
            if not g
            else "%s %s ->%s%s" % (g[0], ",".join(g[1][:3]), g[2], (" req " + ",".join(g[3])) if g[3] else "")
        )

    for f, ch, sn in lists:
        out += ["### Fix %s (%d)" % (f, len(ch)), ""]
        for k in ch:
            out.append("- `%s` | %s | %s" % (k, fmt(sn[k]["sig"]), fmt(snap_all[k]["sig"])))
        out.append("")
    open(os.path.join(REPORTS, "generator_changes.md"), "w", encoding="utf-8").write("\n".join(out) + "\n")
    subprocess.run(
        ["uv", "run", os.path.join(ROOT, "tools", "build_quests.py")],
        check=True,
        capture_output=True,
        cwd=ROOT,
    )
    print("written build/reports/generator_changes.md; baseline %d/%d -> final %d/%d" % (b, n, a, n))


if __name__ == "__main__":
    main()
