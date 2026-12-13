"""Compare two local TR extracts and generated objectives without redistributing game text.

Run from the expanded build directory after building en and ru. Exit nonzero
on a structural discrepancy or a new script delta. Alternatives are reported
separately because the generated order may depend on localized dialogue.
"""

import json
import re
from collections import Counter
from pathlib import Path

from mwscript import parse_script


def load(path):
    with path.open(encoding="utf-8") as src:
        return json.load(src)


def faction_logic(text):
    """Ignore localized UI strings only. Keep quoted IDs and all branch numbers."""
    return re.sub(
        r"(?im)^([ \t]*(?:choice|messagebox|addtopic)\b[^\r\n]*)",
        lambda m: re.sub(r'"[^"]*"', '""', m[1]),
        text or "",
    )


def faction_records(base):
    records = {}
    for source, key, code in [("dialogue", "info_id", "result_script"), ("scripts", "id", "text")]:
        for row in load(base / (source + ".json")):
            if row["source"].lower() != "tr_factions.esp":
                continue
            record = (source, row[key].lower())
            if record in records:
                raise ValueError(f"Duplicate TR_Factions record {record}")
            # Translated strings also affect compiled script size.
            fields = {k: v for k, v in row.items() if k not in {"topic", "text", "bytecode_size", code}}
            fields[code] = faction_logic(row[code])
            records[record] = fields
    return records


def inspect(lang):
    base = Path("build") / ("raw_" + lang)
    journals = {
        q["quest_id"].lower(): q
        for q in load(base / "journal.json")
        if q["origin"].lower() in {"tr_mainland.esm", "tr_factions.esp"}
    }
    if not journals:
        raise ValueError("Extract Tamriel Rebuilt before running the paired audit")
    info = Counter(
        (qid, t["info_id"], t["index"], t["finished"], t["restart"], t["quest_name"])
        for qid, q in journals.items()
        for t in q["stages"]
    )
    writes = Counter()
    for source, field, script in [("scripts", "id", "text"), ("dialogue", "info_id", "result_script")]:
        for record in load(base / (source + ".json")):
            text = record[script] or ""
            if "journal" not in text.lower():
                continue
            for event in parse_script(text).events:
                if event.cmd in ("journal", "setjournalindex") and len(event.args) >= 2:
                    quest, value = (v.lower() for v in event.args[:2])
                    if quest in journals:
                        writes[source, record[field].lower(), event.cmd, quest, value] += 1

    db = load(Path("build/cache") / lang / "quest_objectives.json")

    def requirements(obj):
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
    print(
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


def main():
    en, a, left, first = inspect("en")
    ru, b, right, second = inspect("ru")
    errors = []
    if "tr_b7_mithrashort" in en or "tr_b7_mithrashort" in ru:
        en_fac, ru_fac = (faction_records(Path("build") / ("raw_" + lang)) for lang in ("en", "ru"))
        counts = Counter(source for source, _ in en_fac)
        print("TR_Factions", dict(counts))
        if not counts["dialogue"] or not counts["scripts"]:
            errors.append("Missing optional faction records")
        for key in sorted(en_fac.keys() | ru_fac.keys()):
            if en_fac.get(key) != ru_fac.get(key):
                errors.append("TR_Factions logic differs: " + "/".join(key))
    if en != ru or a != b:
        errors.append("Journal IDs, INFO, stage indices or flags differ")
    for label, changes in [("EN", left - right), ("RU", right - left)]:
        for row, n in sorted(changes.items()):
            print("Write only in", label, *row, n)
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
    print(
        len(rows),
        "common rows,",
        len(main_diffs),
        "first candidate differences,",
        len(alt_diffs),
        "rows with alternative differences",
    )
    for k in main_diffs:
        errors.append("First candidate differs: " + "/".join(k))
    for k in alt_diffs:
        errors.append("Alternative differs: " + "/".join(k))
    for error in errors:
        print("ERROR", error)
    return int(bool(errors))


if __name__ == "__main__":
    raise SystemExit(main())
