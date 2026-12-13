# /// script
# requires-python = ">=3.11"
# dependencies = ["pyyaml", "typing-extensions; python_version < '3.12'"]
# ///
"""Map English references to the active language using extracted game records.

  uv run tools/locale_map.py            build (or reuse) build/cache/locale_map.json and print the
  coverage report
  uv run tools/locale_map.py --force    rebuild

What is matched (the record ids are identical in every localisation, the display strings are not):
  cells     interior cells by an identical reference set (same object ids at the same positions); exterior
  cells by grid.
            `display` = the translated cell name from the OpenMW translation file <esm>.cel (the ESM names
            themselves are
            normally NOT translated in the official Russian localisation).
  topics    dialogue topic names via the INFO ids their INFOs share (ambiguous clusters are resolved by
  record order)
  choices   Choice "text" n of an INFO, matched by (INFO id, choice number)
  objects   display names by record id;  journal  quest names by journal id
Reusable by the generators through `LocaleMap` (translate English override strings into the active language).
"""

from __future__ import annotations

import difflib
import hashlib
import json
import os
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path
from typing import Any

import yaml
from console import report

Record = dict[str, Any]

MIN_SHARED_REFS = 3

HERE = Path(__file__).resolve().parent
ROOT = (HERE / "..").resolve()
LOC = os.environ.get("WF_LOCALE") or "en"
RAW = ROOT / "build" / ("raw_" + LOC)
RAW_EN = ROOT / "build" / "raw_en"
CACHE = ROOT / "build" / "cache" / LOC / "locale_map.json"
REPORT = ROOT / "build" / "reports" / LOC / "locale_map.txt"


def norm(s: str | None) -> str:
    """Normalize text for matching across editions."""
    return re.sub(r"\s+", " ", (s or "").strip()).lower()


def _load(d: Path, f: str) -> list[Record]:
    with (Path(d) / f).open(encoding="utf-8") as fh:
        return json.load(fh)


def manifest(d: Path) -> Record:
    """Read the extraction manifest."""
    return json.loads((d / "manifest.json").read_text(encoding="utf-8"))


def active_locale(raw: Path = RAW) -> str:
    """Resolve the selected language with an English default."""
    try:
        return str(manifest(raw).get("locale", "en"))
    except OSError:
        return "en"


CHOICE_RE = re.compile(r'"([^"]*)"\s*,?\s*(\d+)')


def choices_of(script: str) -> list[tuple[int, str]]:
    """[(n, text)] of every Choice command (regex; the script text has already been decoded)."""
    out: list[tuple[int, str]] = []
    for m in re.finditer(r"(?im)^\s*choice\b(.*)$", script or ""):
        for t, n in CHOICE_RE.findall(m.group(1)):
            out.append((int(n), t))
    return out


MANUAL = ROOT / "overrides" / f"locale_manual_{LOC}.yaml"


def load_manual() -> Record:
    """Map English strings to the active locale.

    overrides/locale_manual_<locale>.yaml: topics: {en lower: active}, choices: {en text: active text}.
    JSON-flow-compatible YAML.
    """
    if not MANUAL.exists():
        return {}

    return yaml.safe_load(MANUAL.read_text(encoding="utf-8")) or {}


def cell_sig(c: Record) -> str:
    """Fingerprint a cell using its object IDs and positions."""
    items = sorted(
        "{}@{}".format(r["id"].lower(), ",".join(f"{v:.1f}" for v in (r.get("pos") or [])))
        for r in c["refs"]
        if not r.get("deleted")
    )
    return hashlib.sha1("\n".join(items).encode(), usedforsecurity=False).hexdigest() if items else ""


class _JournalPattern:
    _rx = re.compile(r'(?im)^\s*journal\s+(?:"([^"]+)"|([^\s",]+))\s*,?\s*(\d+)')

    @classmethod
    def findall(cls, text: str) -> list[tuple[str, str]]:
        return [((a or b).lower(), n) for a, b, n in cls._rx.findall(text or "")]


class LocaleBuilder:
    """Match localized records to their English counterparts by stable identifiers."""

    def __init__(self, raw: Path = RAW, ref: Path = RAW_EN) -> None:
        """Pair the active extract with the English reference."""
        self.raw = raw
        self.ref = ref
        man = manifest(raw)
        self.manual = load_manual()
        locale = man.get("locale", "en")
        self.rep = []
        self.out: dict[str, Any] = {
            "locale": locale,
            "cells": {},
            "ext_cells": {},
            "topics": {},
            "choices": {},
            "objects": {},
            "journal": {},
            "stats": {},
            "report": self.rep,
        }
        cel = (
            json.loads((raw / "cel.json").read_text(encoding="utf-8"))
            if (Path(raw) / "cel.json").exists()
            else {}
        )
        self.cel_l = {k.lower(): v for k, v in cel.items()}
        self.refcells = _load(ref, "cells.json")
        self.actcells = _load(raw, "cells.json")

    def _match_cells(self) -> None:
        # ---------------- cells
        self.ei = {c["name"]: c for c in self.refcells if c["interior"]}
        self.ai = {c["name"]: c for c in self.actcells if c["interior"]}
        self.esig = {n: cell_sig(c) for n, c in self.ei.items()}
        asig = {n: cell_sig(c) for n, c in self.ai.items()}
        self.used = set()
        self.bysig = defaultdict(list)
        for n, s in asig.items():
            self.bysig[s].append(n)
        self.same_name_diff_refs = []
        for name, mapped in (self.manual.get("cells") or {}).items():
            if name in self.ei and mapped in self.ai:
                self.out["cells"][name] = mapped
                self.used.add(mapped)
        for n in self.ei:
            if n in self.ai and n not in self.out["cells"]:
                if self.esig[n] == asig[n]:
                    self.out["cells"][n] = self.ai[n]["name"]
                    self.used.add(n)
                else:
                    self.same_name_diff_refs.append(n)

        # Localised masters may retain empty English cells, or move just one
        # reference. Match the populated cell by a unique majority of placements.

    def placements(self, cell: Record) -> set[tuple[str, tuple[float, ...]]]:
        """Collect live object placements rounded to a tenth of a unit."""
        return {
            (r["id"].lower(), tuple(round(v, 1) for v in r["pos"]))
            for r in cell["refs"]
            if not r.get("deleted") and r.get("pos")
        }

    def _match_placements(self) -> None:

        index = defaultdict(list)
        sizes = {}
        for name, cell in self.ai.items():
            if name in self.used:
                continue
            refs = self.placements(cell)
            sizes[name] = len(refs)
            for key in refs:
                index[key].append(name)
        self.unmatched_en = []
        for n in self.ei:
            if n in self.out["cells"]:
                continue
            cands = (
                [x for x in self.bysig.get(self.esig[n], []) if x not in self.used] if self.esig[n] else []
            )
            if len(cands) == 1:
                self.out["cells"][n] = cands[0]
                self.used.add(cands[0])
                continue
            refs = self.placements(self.ei[n])
            scores = Counter(k for r in refs for k in index[r] if k not in self.used)
            hits = [
                k
                for k, score in scores.items()
                if score >= MIN_SHARED_REFS and score >= 0.85 * max(len(refs), sizes[k])
            ]
            match = hits[0] if len(hits) == 1 else (n if n in self.ai and n not in self.used else None)
            if match:
                self.out["cells"][n] = match
                self.used.add(match)
            else:
                self.unmatched_en.append((n, len(cands)))

    def _report_cells(self) -> None:
        unmatched_act = [n for n in self.ai if n not in self.used]
        inv = Counter(self.out["cells"].values())
        self.non_bij = [k for k, v in inv.items() if v > 1]
        self.rep.append(
            (
                "cells: {} EN interiors, {} active interiors, {} matched ({} with a "
                "different name), non-bijective targets {}"
            ).format(
                len(self.ei),
                len(self.ai),
                len(self.out["cells"]),
                int(sum((1 for k, v in self.out["cells"].items() if k != v))),
                len(self.non_bij),
            )
        )
        for n in self.same_name_diff_refs:
            a, b = (
                {r["id"].lower() for r in self.ei[n]["refs"]},
                {r["id"].lower() for r in self.ai[n]["refs"]},
            )
            self.rep.append(
                (
                    "  CONTENT DIFF cell {!r}: same name, different refs (EN-only ids "
                    "{!s}, active-only ids {!s}; counts {} vs {})"
                ).format(
                    n, sorted(a - b)[:6], sorted(b - a)[:6], len(self.ei[n]["refs"]), len(self.ai[n]["refs"])
                )
            )
        for n, k in self.unmatched_en:
            self.rep.append(f"  UNMATCHED EN cell {n!r} ({int(k)} candidate(s) by ref set)")
        for n in unmatched_act:
            self.rep.append(f"  UNMATCHED active cell {n!r}")

    def _match_exteriors(self) -> None:
        for n in self.non_bij:
            self.rep.append(f"  NOT A BIJECTION: several EN cells map to {n!r}")
        # exterior (by grid)
        ee = {tuple(c["grid"]): c.get("name") or "" for c in self.refcells if not c["interior"]}
        ae = {tuple(c["grid"]): c.get("name") or "" for c in self.actcells if not c["interior"]}
        for g, n in ee.items():
            if n:
                self.out["ext_cells"][n] = ae.get(g, n)
        diff_ext = [(g, ee[g], ae.get(g)) for g in ee if ee[g] != ae.get(g)]
        self.rep.append(
            "exterior cells: {} EN, {} active, {} with different names{!s}".format(
                len(ee), len(ae), len(diff_ext), f": {diff_ext[:5]}" if diff_ext else ""
            )
        )
        # display names (.cel)
        disp_missing = [
            n
            for n in list(self.ai) + [x for x in ae.values() if x]
            if self.cel_l and n.lower() not in self.cel_l
        ]
        self.out["display"] = {}
        for n in list(self.ai) + [x for x in set(ae.values()) if x]:
            self.out["display"][n] = self.cel_l.get(n.lower(), n)
        if self.cel_l:
            self.rep.append(
                "display names from .cel: {} entries, {} of {} cells have no translation{!s}".format(
                    len(self.cel_l),
                    len(disp_missing),
                    len(self.ai) + len({x for x in ae.values() if x}),
                    f": {sorted(set(disp_missing))[:8]}" if disp_missing else "",
                )
            )

    def _index_dialogue(self) -> None:
        # ---------------- topics (shared INFO ids)
        self.de, self.da = _load(self.ref, "dialogue.json"), _load(self.raw, "dialogue.json")
        self.ie, self.ia = defaultdict(list), defaultdict(list)
        for d in self.de:
            self.ie[d["info_id"]].append(d)
        for d in self.da:
            self.ia[d["info_id"]].append(d)
        self.only_en, self.only_act = set(self.ie) - set(self.ia), set(self.ia) - set(self.ie)
        self.rep.append(
            f"INFO ids: {len(self.ie)} EN, {len(self.ia)} active, "
            f"{len(set(self.ie) & set(self.ia))} shared, {len(self.only_en)} only in "
            f"EN, {len(self.only_act)} only in active"
        )

    def _index_topics(self) -> None:
        self.first_en, self.first_act = {}, {}
        for k, d in enumerate(self.de):
            self.first_en.setdefault(d["topic"].lower(), k)
        for k, d in enumerate(self.da):
            self.first_act.setdefault(d["topic"].lower(), k)
        pairs = Counter()
        for i, entries in self.ie.items():
            for d in entries:
                for e in self.ia.get(i, []):
                    if d["type"] == e["type"]:
                        pairs[(d["topic"].lower(), e["topic"].lower())] += 1
        self.act_name = {}
        for d in self.da:
            self.act_name.setdefault(d["topic"].lower(), d["topic"])
        self.en2 = defaultdict(Counter)
        self.ru2 = defaultdict(Counter)
        for (a, b), n in pairs.items():
            self.en2[a][b] += n
            self.ru2[b][a] += n
        # connected components of the bipartite graph

    def _topic_component(self, a0: str) -> tuple[set[str], set[str]]:
        ce: set[str] = set()
        ca: set[str] = set()
        stack = [("e", a0)]
        while stack:
            side, x = stack.pop()
            if side == "e":
                if x in ce:
                    continue
                ce.add(x)
                stack += [("a", y) for y in self.en2[x]]
            else:
                if x in ca:
                    continue
                ca.add(x)
                stack += [("e", y) for y in self.ru2[x]]
        return ce, ca

    def _match_topics(self) -> None:
        seen_e, seen_a = set(), set()
        self.topics = {}
        self.amb = []
        for a0 in self.en2:
            if a0 in seen_e:
                continue
            ce, ca = self._topic_component(a0)
            seen_e |= ce
            seen_a |= ca
            if len(ce) == 1 and len(ca) == 1:
                self.topics[next(iter(ce))] = next(iter(ca))
                continue
            # ambiguous cluster: try dominance first (one partner holding > 60% of shared INFOs), else
            # record order
            es = sorted(ce, key=lambda x: self.first_en[x])
            as_ = sorted(ca, key=lambda x: self.first_act[x])
            res = {}
            for x in es:
                tot = sum(self.en2[x].values())
                top = self.en2[x].most_common(2)
                y, n = top[0]
                if n >= 0.5 * tot and (len(top) == 1 or n > top[1][1]):
                    res[x] = y
            if len(res) == len(es):
                how = "dominant partner (many-to-one allowed)"
            elif len(es) == len(as_):
                res = dict(zip(es, as_, strict=True))
                how = "record order"
            else:
                how = "UNRESOLVED"
            self.topics.update(res)
            self.amb.append((how, es, as_, res))

    def _report_topics(self) -> None:
        self.out["topics"] = {a: self.act_name[b] for a, b in self.topics.items()}
        for a, b in (self.manual.get("topics") or {}).items():
            if b.lower() not in self.act_name:
                self.rep.append(f"  MANUAL topic {a!r} -> {b!r}: no such active topic")
                continue
            self.out["topics"][a.lower()] = self.act_name[b.lower()]
            self.topics[a.lower()] = b.lower()
            self.rep.append(f"  manual topic mapping: {a!r} -> {b!r}")
        # topics whose EN name has no INFO in the active data at all
        en_all = {d["topic"].lower() for d in self.de}
        miss_t = sorted(en_all - set(self.topics))
        self.rep.append(
            f"topics: {len(en_all)} EN topic names (all types), {len(self.topics)} "
            f"mapped, {len(miss_t)} unmapped (no shared INFO), {len(self.amb)} "
            "ambiguous clusters"
        )
        for how, es, as_, res in self.amb:
            self.rep.append(f"  ambiguous ({how}): EN {es} <-> active {as_}")
            if how == "UNRESOLVED":
                for x in es:
                    if x not in res:
                        self.rep.append(f"     UNRESOLVED {x!r} candidates {dict(self.en2[x])}")
        for t in miss_t[:40]:
            self.rep.append(f"  unmapped topic: {t!r}")
        self.out["topics_unmapped"] = miss_t

    def _split_choices(self, i: str, d: Record, ce_: list[tuple[int, str]], rows: list[Any]) -> None:
        # the localisation split this INFO (e.g. an added "Continue" step): look for an active-only INFO
        # of the same
        # topic that performs the same Journal commands and carries the choices
        jset = set(_JournalPattern.findall(d.get("result_script") or ""))
        tp = self.topics.get(d["topic"].lower())
        have = {r[0] for r in rows}
        for j in self.only_act_by_topic.get(tp, []):
            if jset and set(_JournalPattern.findall(j.get("result_script") or "")) == jset:
                jd = dict(choices_of(j.get("result_script")))
                for n, t in ce_:
                    if n not in have and n in jd:
                        rows.append([n, t, jd[n]])
                        have.add(n)
                        self.n_pairs += 1
                        self.n_split += 1
                        self.chmap.setdefault(j["info_id"], []).append([n, t, jd[n]])
                        self.flat[norm(t)][jd[n]] += 1
                        self.by_topic[d["topic"].lower()][norm(t)][jd[n]] += 1
        for n, t in ce_:
            if n not in have:
                self.n_mis += 1
                self.mismatch.append((i, n, t))

    def _paired_choices(self, d: Record, ce_: list[tuple[int, str]], ad: dict[int, str]) -> list[Any]:
        rows = []
        for n, t in ce_:
            if n in ad:
                rows.append([n, t, ad[n]])
                self.n_pairs += 1
                self.flat[norm(t)][ad[n]] += 1
                self.by_topic[d["topic"].lower()][norm(t)][ad[n]] += 1
        return rows

    def _match_choices(self) -> None:
        # ---------------- choices
        self.chmap = {}  # info id -> [[n, en, act]]
        self.flat = defaultdict(Counter)  # en norm -> Counter(act text)
        self.by_topic = defaultdict(lambda: defaultdict(Counter))  # topic_en lower -> en norm -> act
        self.n_pairs = self.n_mis = self.n_split = 0
        self.mismatch = []

        self.only_act_by_topic = defaultdict(list)
        for i in self.only_act:
            for e in self.ia[i]:
                self.only_act_by_topic[e["topic"].lower()].append(e)
        for i, entries in self.ie.items():
            if i not in self.ia:
                continue
            for d in entries:
                ce_ = choices_of(d.get("result_script"))
                if not ce_:
                    continue
                cas = [x for e in self.ia[i] for x in choices_of(e.get("result_script"))]
                ad = dict(cas)
                rows = self._paired_choices(d, ce_, ad)
                if len(rows) < len(ce_):
                    self._split_choices(i, d, ce_, rows)
                if rows:
                    self.chmap[i] = rows

    def _apply_manual_choices(self) -> None:
        for a, b in (self.manual.get("choices") or {}).items():
            self.flat[norm(a)][b] += 1000
            self.rep.append(f"  manual choice mapping: {a!r} -> {b!r}")
        # A translated edition can merge a prompt or change its sequence.
        # Use exact record text here instead of voting across unrelated speakers.
        paths = {}
        for topic, variants in (self.manual.get("paths") or {}).items():
            paths[norm(topic)] = {}
            for path, steps in variants.items():
                labels = []
                for info, number in steps:
                    matches = {
                        label
                        for row in self.ia[info]
                        for n, label in choices_of(row.get("result_script"))
                        if n == number
                    }
                    if len(matches) != 1:
                        msg = f"Ambiguous or missing choice {info}/{number} for {topic}"
                        raise ValueError(msg)
                    labels.append(matches.pop())
                paths[norm(topic)][norm(path)] = " > ".join(labels) or False
        self.out["paths"] = paths
        self.out["choices"] = self.chmap
        self.out["choice_flat"] = {k: dict(v) for k, v in self.flat.items()}
        self.out["choice_by_topic"] = {
            t: {k: dict(v) for k, v in m.items()} for t, m in self.by_topic.items()
        }
        amb_c = [k for k, v in self.flat.items() if len(v) > 1]
        self.rep.append(
            f"choices: {int(self.n_pairs)} (INFO id, number) pairs matched "
            f"({int(self.n_split)} of them through a split INFO), {int(self.n_mis)} "
            f"EN choices without a counterpart, {len(self.chmap)} INFOs; "
            f"{len(self.flat)} distinct EN texts, {len(amb_c)} have several active "
            "renderings (context = topic)"
        )
        for i, n, t in self.mismatch[:10]:
            self.rep.append(f"  no active choice {int(n)} for INFO {i!s} ({t!r})")

    def _match_objects(self) -> None:
        # ---------------- objects & journal names
        oe = {
            (o["type"], o["id"].lower()): o.get("name")
            for o in _load(self.ref, "objects.json")
            if not o.get("deleted")
        }
        oa = {
            (o["type"], o["id"].lower()): o.get("name")
            for o in _load(self.raw, "objects.json")
            if not o.get("deleted")
        }
        for k, n in oe.items():
            if k in oa and n and oa[k]:
                self.out["objects"].setdefault(k[1], [n, oa[k]])
        self.rep.append(
            "objects: {} EN records, {} active, {} only in one, {} display names differ".format(
                len(oe),
                len(oa),
                len(set(oe) ^ set(oa)),
                int(sum(1 for v in self.out["objects"].values() if v[0] != v[1])),
            )
        )
        self.je = {q["quest_id"].lower(): q for q in _load(self.ref, "journal.json")}
        self.ja = {q["quest_id"].lower(): q for q in _load(self.raw, "journal.json")}
        for q, v in self.je.items():
            if q in self.ja and v["quest_name"]:
                self.out["journal"][q] = [v["quest_name"], self.ja[q]["quest_name"] or v["quest_name"]]
        nq = sum(1 for v in self.je.values() if v["quest_name"])
        miss_q = [
            q for q, v in self.je.items() if v["quest_name"] and not (self.ja.get(q) or {}).get("quest_name")
        ]
        self.rep.append(
            f"journal: {len(self.je)} EN ids, {len(self.ja)} active ids, {int(nq)} "
            f"EN quest names, {len(miss_q)} without an active name"
        )
        # journal stage differences

    def _report_differences(self) -> None:
        sdiff = []
        for q, v in self.je.items():
            if q not in self.ja:
                continue
            si = {s["index"] for s in v["stages"]}
            sa = {s["index"] for s in self.ja[q]["stages"]}
            if si != sa:
                sdiff.append((q, sorted(si - sa), sorted(sa - si)))
        self.rep.append(
            "journal stage-index differences: {} quests{!s}".format(
                len(sdiff), f" {sdiff[:10]}" if sdiff else ""
            )
        )
        # content differences in INFOs
        ex = Counter((self.ia[i][0]["source"], self.ia[i][0]["topic"]) for i in self.only_act)
        self.rep.append(
            f"INFOs only in active data: {len(self.only_act)} (by source: "
            f"{dict(Counter((s for s, t in ex.elements())))!s})"
        )
        self.rep.append(f"INFOs only in EN data: {len(self.only_en)}")
        self.out["stats"] = {
            "only_act_infos": len(self.only_act),
            "only_en_infos": len(self.only_en),
            "topics": len(self.topics),
        }

    def run(self) -> Record:
        """Match cells, topics and choices across editions."""
        self._match_cells()
        self._match_placements()
        self._report_cells()
        self._match_exteriors()
        self._index_dialogue()
        self._index_topics()
        self._match_topics()
        self._report_topics()
        self._match_choices()
        self._apply_manual_choices()
        self._match_objects()
        self._report_differences()
        return self.out


def build(raw: Path = RAW, ref: Path = RAW_EN) -> Record:
    """Build the translation index for an extract."""
    return LocaleBuilder(raw, ref).run()


def ensure(*, force: bool = False) -> Record:
    """Load the saved index or rebuild it when needed."""
    srcs = [Path(d) / "manifest.json" for d in (RAW, RAW_EN) if (Path(d) / "manifest.json").exists()]
    if (
        not CACHE.exists()
        or force
        or max(
            [Path(p).stat().st_mtime for p in srcs]
            + [MANUAL.stat().st_mtime if MANUAL.exists() else 0, Path(__file__).stat().st_mtime]
        )
        > CACHE.stat().st_mtime
    ):
        if active_locale() == "en":
            m: dict[str, Any] = {
                "locale": "en",
                "identity": True,
                "report": ["active data is English: identity mapping"],
            }
        else:
            if not (RAW_EN / "manifest.json").exists():
                msg = (
                    "locale_map: the active data is not English but build/raw_en is "
                    "missing: run tools/extract.py --locale-ref"
                )
                raise SystemExit(msg)
            m = build()
        Path(CACHE.parent).mkdir(parents=True, exist_ok=True)
        Path(REPORT.parent).mkdir(parents=True, exist_ok=True)
        with CACHE.open("w", encoding="utf-8") as f:
            json.dump(m, f, ensure_ascii=False)
        with REPORT.open("w", encoding="utf-8") as f:
            f.write("\n".join(m["report"]) + "\n")
    with CACHE.open(encoding="utf-8") as f:
        return json.load(f)


class LocaleMap:
    """Translate English override strings into the active language.

    Collects problems in .problems (never silently).
    """

    def __init__(self, *, force: bool = False) -> None:
        """Load translation tables and start fresh diagnostics."""
        self.m = ensure(force=force)
        self.identity = bool(self.m.get("identity"))
        self.locale = self.m["locale"]
        self.cells: dict[str, str] = self.m.get("cells", {})
        self.ext_cells: dict[str, str] = self.m.get("ext_cells", {})
        self.displays: dict[str, str] = self.m.get("display") or {}
        self.topics: dict[str, str] = self.m.get("topics", {})
        self.paths: dict[str, dict[str, str]] = self.m.get("paths", {})
        self.by_topic: dict[str, dict[str, dict[str, int]]] = self.m.get("choice_by_topic", {})
        self.flat: dict[str, dict[str, int]] = self.m.get("choice_flat", {})
        self.problems = []
        self.fuzzy = []
        if not self.identity:
            self.en_topics = {k: k for k in self.topics}
            # normalised EN texts for fuzzy choice matching
            self.choice_keys = list(self.flat)

    # --- cells / spaces
    def cell(self, name: str | None) -> str | None:
        """ESM interior/exterior cell name (EN) -> ESM name in the active data."""
        if self.identity or name is None:
            return name
        return self.cells.get(name) or self.ext_cells.get(name) or self._cell_ci(name)

    def _cell_ci(self, name: str) -> str | None:
        lower_name = name.lower()
        for k, v in list(self.cells.items()) + list(self.ext_cells.items()):
            if k.lower() == lower_name:
                return v
        return None

    def space(self, key: str, where: str = "") -> str:
        """Space key (lower-case EN cell name, or "@ext") -> space key in the active data."""
        if self.identity or key in (None, False, "@ext"):
            return key
        v = self.cell(key)
        if v is None:
            self.problems.append(f"space {key!r} ({where}): no matching cell in the active data")
            return key
        return v.lower()

    def display(self, esm_name: str) -> str:
        """Resolve a localized display name."""
        return self.displays.get(esm_name, esm_name)

    # --- topics
    def topic(self, t: str, where: str = "") -> str:
        """Translate an English topic and record missing matches."""
        if self.identity or not t:
            return t
        v = self.topics.get(t.lower())
        if v is None:
            self.problems.append(f"topic {t!r} ({where}): not an English topic with an active counterpart")
            return t
        return v

    # --- choices
    def choice(self, c: str, topic_en: str | None = None, where: str = "") -> str:
        """Translate a dialogue choice or a sequence of choices."""
        if self.identity or not c:
            return c
        paths = self.paths.get(norm(topic_en), {})
        if norm(c) in paths:
            return paths[norm(c)]
        parts = [p.strip() for p in c.split(" > ")]
        return " > ".join(self._choice1(p, topic_en, where) for p in parts)

    def _choice1(self, p: str, topic_en: str | None, where: str) -> str:
        k = norm(p)
        cands = None
        if (topic_en is not None and topic_en) and topic_en.lower() in self.by_topic:
            cands = self.by_topic[topic_en.lower()].get(k)
        if not (cands is not None and cands):
            cands = self.flat.get(k)
        if cands is not None and cands:
            if len(cands) > 1:
                self.fuzzy.append(
                    f"choice {p!r} ({where}): several renderings {list(cands)}, took the most frequent"
                )
            return max(cands.items(), key=lambda kv: kv[1])[0]
        # fuzzy: prefix or near match (override text truncated / differently punctuated)
        pool = self.by_topic.get((topic_en or "").lower(), {})
        for src in (pool, self.flat):
            hit = [kk for kk in src if kk.startswith(k) or k.startswith(kk)]
            if len(hit) == 1 or (hit and len({tuple(src[h]) for h in hit}) == 1):
                self.fuzzy.append(f"choice {p!r} ({where}): matched by prefix to {hit[0]!r}")
                return max(src[hit[0]].items(), key=lambda kv: kv[1])[0]
            near = difflib.get_close_matches(k, list(src), n=1, cutoff=0.88)
            if near:
                self.fuzzy.append(f"choice {p!r} ({where}): matched fuzzily to {near[0]!r}")
                return max(src[near[0]].items(), key=lambda kv: kv[1])[0]
        self.problems.append(f"choice {p!r} ({where}): no active counterpart")
        return p


if __name__ == "__main__":
    m = ensure(force="--force" in sys.argv)
    report("\n".join(m["report"]))
