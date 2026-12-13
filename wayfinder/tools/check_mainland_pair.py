"""Compare two local TR extracts and generated objectives without redistributing game text.

Run from the expanded build directory after building en and ru. Exit nonzero
on a structural discrepancy or a new script delta. Alternatives are reported
separately because the generated order may depend on localized dialogue.
"""

from __future__ import annotations

import json
import re
from collections import Counter
from pathlib import Path
from typing import TYPE_CHECKING, Any

from console import report
from mwscript import parse_script

if TYPE_CHECKING:
    from collections.abc import Iterable

Record = dict[str, Any]

JOURNAL_ARGS = 2


def load(path: Path) -> list[Record]:
    """Read records from one edition."""
    with path.open(encoding="utf-8") as src:
        return json.load(src)


def faction_logic(text: str) -> str:
    """Ignore localized UI strings only. Keep quoted IDs and all branch numbers."""
    return re.sub(
        r"(?im)^([ \t]*(?:choice|messagebox|addtopic)\b[^\r\n]*)",
        lambda m: re.sub(r'"[^"]*"', '""', m[1]),
        text or "",
    )


def faction_records(base: Path) -> dict[Any, Any]:
    """Index faction plugin logic independently of translated text."""
    records = {}
    for source, key, code in [("dialogue", "info_id", "result_script"), ("scripts", "id", "text")]:
        for row in load(base / (source + ".json")):
            if row["source"].lower() != "tr_factions.esp":
                continue
            record = (source, row[key].lower())
            if record in records:
                msg = f"Duplicate TR_Factions record {record}"
                raise ValueError(msg)
            # Translated strings also affect compiled script size.
            fields = {k: v for k, v in row.items() if k not in {"topic", "text", "bytecode_size", code}}
            fields[code] = faction_logic(row[code])
            records[record] = fields
    return records


def _journal_writes(base: Path, journals: dict[str, Record]) -> Counter[tuple[str, str, str, str, str]]:
    writes: Counter[tuple[str, str, str, str, str]] = Counter()
    for source, field, script in [("scripts", "id", "text"), ("dialogue", "info_id", "result_script")]:
        for record in load(base / (source + ".json")):
            text = record[script] or ""
            if "journal" not in text.lower():
                continue
            for event in parse_script(text).events:
                if event.cmd in ("journal", "setjournalindex") and len(event.args) >= JOURNAL_ARGS:
                    quest, value = (v.lower() for v in event.args[:2])
                    if quest in journals:
                        writes[source, record[field].lower(), event.cmd, quest, value] += 1

    return writes


def inspect(lang: str) -> tuple[Any, ...]:
    """Collect mainland quest and objective signatures for one language."""
    base = Path("build") / ("raw_" + lang)
    journals = {
        q["quest_id"].lower(): q
        for q in load(base / "journal.json")
        if q["origin"].lower() in {"tr_mainland.esm", "tr_factions.esp"}
    }
    if not journals:
        msg = "Extract Tamriel Rebuilt before running the paired audit"
        raise ValueError(msg)
    info = Counter(
        (qid, t["info_id"], t["index"], t["finished"], t["restart"], t["quest_name"])
        for qid, q in journals.items()
        for t in q["stages"]
    )
    writes = _journal_writes(base, journals)
    db = json.loads((Path("build/cache") / lang / "quest_objectives.json").read_text(encoding="utf-8"))

    def requirements(obj: Record) -> list[Record]:
        # Localized stat labels may differ. Compare machine-readable gates.
        return [{k: v for k, v in req.items() if k != "text"} for req in obj.get("requires", [])]

    steps = {}
    for qid in journals:
        quest = db["quests"][qid]
        for n, stage in dict(quest["stages"], start=quest["start"]).items():
            steps[qid, n] = [
                (
                    obj["action"],
                    obj["next"],
                    sorted(obj["targets"]),
                    obj.get("space"),
                    obj.get("pos"),
                    obj.get("if_item"),
                    obj.get("unless_item"),
                    obj.get("delivered_to"),
                    requirements(obj),
                    obj.get("src"),
                )
                for obj in stage["objectives"]
                if not obj.get("failure")
            ]
    report(
        lang,
        len(journals),
        "journals,",
        info.total(),
        "INFO,",
        writes.total(),
        "parsed journal writes,",
        len(steps),
        "generated rows including starts",
    )
    return journals.keys(), info, writes, steps


def _compare_factions(en: Iterable[str], ru: Iterable[str], errors: list[str]) -> None:
    if "tr_b7_mithrashort" in en or "tr_b7_mithrashort" in ru:
        en_fac, ru_fac = (faction_records(Path("build") / ("raw_" + lang)) for lang in ("en", "ru"))
        counts = Counter(source for source, _ in en_fac)
        report("TR_Factions", dict(counts))
        if not counts["dialogue"] or not counts["scripts"]:
            errors.append("Missing optional faction records")
        errors.extend(
            "TR_Factions logic differs: " + "/".join(key)
            for key in sorted(en_fac.keys() | ru_fac.keys())
            if en_fac.get(key) != ru_fac.get(key)
        )


def main() -> int:
    """Compare mainland logic and objectives between editions."""
    en, a, left, first = inspect("en")
    ru, b, right, second = inspect("ru")
    errors = []
    _compare_factions(en, ru, errors)
    if en != ru or a != b:
        errors.append("Journal IDs, INFO, stage indices or flags differ")
    for label, changes in [("EN", left - right), ("RU", right - left)]:
        for row, n in sorted(changes.items()):
            report("Write only in", label, *row, n)
    ghost = "tr_m3_fg_oe_ghosts"
    known = Counter(("scripts", "tr_m3_oe_fg_q_aureliascr", "journal", ghost, i) for i in ("50", "55"))
    # Do not carry this exception forward silently if the translation changes.
    if left - right or right - left != known:
        errors.append("Review changed script differences against the installed translation")
    if first.keys() - second.keys() or second.keys() - first.keys() != {(ghost, "55")}:
        errors.append("Review changed generated stage sets")
    elif not second[ghost, "55"] or second[ghost, "55"][0][0] != "note":
        errors.append("Aurelia stage 55 must not suggest a destination")
    rows = sorted(first.keys() & second.keys())
    main_diffs = [k for k in rows if first[k][:1] != second[k][:1]]
    alt_diffs = [k for k in rows if first[k][1:] != second[k][1:]]
    report(
        len(rows),
        "common rows,",
        len(main_diffs),
        "first candidate differences,",
        len(alt_diffs),
        "rows with alternative differences",
    )
    errors.extend("First candidate differs: " + "/".join(k) for k in main_diffs)
    errors.extend("Alternative differs: " + "/".join(k) for k in alt_diffs)
    for error in errors:
        report("ERROR", error)
    return int(bool(errors))


if __name__ == "__main__":
    raise SystemExit(main())
