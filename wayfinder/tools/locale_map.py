# /// script
# requires-python = ">=3.10"
# dependencies = ["pyyaml", "typing-extensions; python_version < '3.12'"]
# ///
"""EN -> active-locale mapping, built from the English reference extract (build/raw_en) and the active extract (build/raw).

  uv run tools/locale_map.py            build (or reuse) build/cache/locale_map.json and print the coverage report
  uv run tools/locale_map.py --force    rebuild

What is matched (the record ids are identical in every localisation, the display strings are not):
  cells     interior cells by an identical reference set (same object ids at the same positions); exterior cells by grid.
            `display` = the translated cell name from the OpenMW translation file <esm>.cel (the ESM names themselves are
            normally NOT translated in the official Russian localisation).
  topics    dialogue topic names via the INFO ids their INFOs share (ambiguous clusters are resolved by record order)
  choices   Choice "text" n of an INFO, matched by (INFO id, choice number)
  objects   display names by record id;  journal  quest names by journal id
Reusable by the generators through `LocaleMap` (translate English override strings into the active language).
"""

import difflib
import hashlib
import json
import os
import re
import sys
from collections import Counter, defaultdict
from typing import Any

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
ROOT = os.path.abspath(os.path.join(HERE, ".."))
LOC = os.environ.get("WF_LOCALE") or "en"
RAW = os.path.join(ROOT, "build", "raw_" + LOC)
RAW_EN = os.path.join(ROOT, "build", "raw_en")
CACHE = os.path.join(ROOT, "build", "cache", LOC, "locale_map.json")
REPORT = os.path.join(ROOT, "build", "reports", LOC, "locale_map.txt")


def norm(s):
    return re.sub(r"\s+", " ", (s or "").strip()).lower()


def _load(d, f):
    with open(os.path.join(d, f), encoding="utf-8") as fh:
        return json.load(fh)


def manifest(d):
    return _load(d, "manifest.json")


def active_locale(raw=RAW):
    try:
        return manifest(raw).get("locale", "en")
    except OSError:
        return "en"


CHOICE_RE = re.compile(r'"([^"]*)"\s*,?\s*(\d+)')


def choices_of(script):
    """[(n, text)] of every Choice command (regex; the script text has already been decoded)."""
    out = []
    for m in re.finditer(r"(?im)^\s*choice\b(.*)$", script or ""):
        for t, n in CHOICE_RE.findall(m.group(1)):
            out.append((int(n), t))
    return out


MANUAL = os.path.join(ROOT, "overrides", f"locale_manual_{LOC}.yaml")


def load_manual():
    """overrides/locale_manual_<locale>.yaml: topics: {en lower: active}, choices: {en text: active text}. JSON-flow-compatible YAML."""
    if not os.path.exists(MANUAL):
        return {}
    import yaml

    return yaml.safe_load(open(MANUAL, encoding="utf-8")) or {}


def cell_sig(c):
    items = sorted(
        "%s@%s" % (r["id"].lower(), ",".join("%.1f" % v for v in (r.get("pos") or [])))
        for r in c["refs"]
        if not r.get("deleted")
    )
    return hashlib.sha1("\n".join(items).encode(), usedforsecurity=False).hexdigest() if items else ""


def build(raw=RAW, ref=RAW_EN):
    man = manifest(raw)
    manual = load_manual()
    locale = man.get("locale", "en")
    rep = []
    out: dict[str, Any] = {
        "locale": locale,
        "cells": {},
        "ext_cells": {},
        "topics": {},
        "choices": {},
        "objects": {},
        "journal": {},
        "stats": {},
        "report": rep,
    }
    cel = _load(raw, "cel.json") if os.path.exists(os.path.join(raw, "cel.json")) else {}
    cel_l = {k.lower(): v for k, v in cel.items()}
    refcells = _load(ref, "cells.json")
    actcells = _load(raw, "cells.json")

    # ---------------- cells
    ei = {c["name"]: c for c in refcells if c["interior"]}
    ai = {c["name"]: c for c in actcells if c["interior"]}
    esig = {n: cell_sig(c) for n, c in ei.items()}
    asig = {n: cell_sig(c) for n, c in ai.items()}
    used = set()
    bysig = defaultdict(list)
    for n, s in asig.items():
        bysig[s].append(n)
    same_name_diff_refs = []
    for name, mapped in (manual.get("cells") or {}).items():
        if name in ei and mapped in ai:
            out["cells"][name] = mapped
            used.add(mapped)
    for n in ei:
        if n in ai and n not in out["cells"]:
            if esig[n] == asig[n]:
                out["cells"][n] = ai[n]["name"]
                used.add(n)
            else:
                same_name_diff_refs.append(n)

    # Localised masters may retain empty English cells, or move just one
    # reference. Match the populated cell by a unique majority of placements.
    def placements(cell):
        return {
            (r["id"].lower(), tuple(round(v, 1) for v in r["pos"]))
            for r in cell["refs"]
            if not r.get("deleted") and r.get("pos")
        }

    index = defaultdict(list)
    sizes = {}
    for name, cell in ai.items():
        if name in used:
            continue
        refs = placements(cell)
        sizes[name] = len(refs)
        for key in refs:
            index[key].append(name)
    unmatched_en = []
    for n in ei:
        if n in out["cells"]:
            continue
        cands = [x for x in bysig.get(esig[n], []) if x not in used] if esig[n] else []
        if len(cands) == 1:
            out["cells"][n] = cands[0]
            used.add(cands[0])
            continue
        refs = placements(ei[n])
        scores = Counter(k for r in refs for k in index[r] if k not in used)
        hits = [k for k, score in scores.items() if score >= 3 and score >= 0.85 * max(len(refs), sizes[k])]
        match = hits[0] if len(hits) == 1 else (n if n in ai and n not in used else None)
        if match:
            out["cells"][n] = match
            used.add(match)
        else:
            unmatched_en.append((n, len(cands)))
    unmatched_act = [n for n in ai if n not in used]
    inv = Counter(out["cells"].values())
    non_bij = [k for k, v in inv.items() if v > 1]
    rep.append(
        "cells: %d EN interiors, %d active interiors, %d matched (%d with a different name), non-bijective targets %d"
        % (
            len(ei),
            len(ai),
            len(out["cells"]),
            sum(1 for k, v in out["cells"].items() if k != v),
            len(non_bij),
        )
    )
    for n in same_name_diff_refs:
        a, b = {r["id"].lower() for r in ei[n]["refs"]}, {r["id"].lower() for r in ai[n]["refs"]}
        rep.append(
            "  CONTENT DIFF cell %r: same name, different refs (EN-only ids %s, active-only ids %s; counts %d vs %d)"
            % (n, sorted(a - b)[:6], sorted(b - a)[:6], len(ei[n]["refs"]), len(ai[n]["refs"]))
        )
    for n, k in unmatched_en:
        rep.append("  UNMATCHED EN cell %r (%d candidate(s) by ref set)" % (n, k))
    for n in unmatched_act:
        rep.append("  UNMATCHED active cell %r" % n)
    for n in non_bij:
        rep.append("  NOT A BIJECTION: several EN cells map to %r" % n)
    # exterior (by grid)
    ee = {tuple(c["grid"]): c.get("name") or "" for c in refcells if not c["interior"]}
    ae = {tuple(c["grid"]): c.get("name") or "" for c in actcells if not c["interior"]}
    for g, n in ee.items():
        if n:
            out["ext_cells"][n] = ae.get(g, n)
    diff_ext = [(g, ee[g], ae.get(g)) for g in ee if ee[g] != ae.get(g)]
    rep.append(
        "exterior cells: %d EN, %d active, %d with different names%s"
        % (len(ee), len(ae), len(diff_ext), (": %s" % diff_ext[:5]) if diff_ext else "")
    )
    # display names (.cel)
    disp_missing = [n for n in list(ai) + [x for x in ae.values() if x] if cel_l and n.lower() not in cel_l]
    out["display"] = {}
    for n in list(ai) + [x for x in set(ae.values()) if x]:
        out["display"][n] = cel_l.get(n.lower(), n)
    if cel_l:
        rep.append(
            "display names from .cel: %d entries, %d of %d cells have no translation%s"
            % (
                len(cel_l),
                len(disp_missing),
                len(ai) + len(set(x for x in ae.values() if x)),
                (": %s" % sorted(set(disp_missing))[:8]) if disp_missing else "",
            )
        )
    # ---------------- topics (shared INFO ids)
    de, da = _load(ref, "dialogue.json"), _load(raw, "dialogue.json")
    ie, ia = defaultdict(list), defaultdict(list)
    for d in de:
        ie[d["info_id"]].append(d)
    for d in da:
        ia[d["info_id"]].append(d)
    only_en, only_act = set(ie) - set(ia), set(ia) - set(ie)
    rep.append(
        "INFO ids: %d EN, %d active, %d shared, %d only in EN, %d only in active"
        % (len(ie), len(ia), len(set(ie) & set(ia)), len(only_en), len(only_act))
    )
    first_en, first_act = {}, {}
    for k, d in enumerate(de):
        first_en.setdefault(d["topic"].lower(), k)
    for k, d in enumerate(da):
        first_act.setdefault(d["topic"].lower(), k)
    pairs = Counter()
    for i, entries in ie.items():
        for d in entries:
            for e in ia.get(i, []):
                if d["type"] == e["type"]:
                    pairs[(d["topic"].lower(), e["topic"].lower())] += 1
    act_name = {}
    for d in da:
        act_name.setdefault(d["topic"].lower(), d["topic"])
    en2 = defaultdict(Counter)
    ru2 = defaultdict(Counter)
    for (a, b), n in pairs.items():
        en2[a][b] += n
        ru2[b][a] += n
    # connected components of the bipartite graph
    seen_e, seen_a = set(), set()
    topics = {}
    amb = []
    for a0 in en2:
        if a0 in seen_e:
            continue
        ce, ca, stack = set(), set(), [("e", a0)]
        while stack:
            side, x = stack.pop()
            if side == "e":
                if x in ce:
                    continue
                ce.add(x)
                stack += [("a", y) for y in en2[x]]
            else:
                if x in ca:
                    continue
                ca.add(x)
                stack += [("e", y) for y in ru2[x]]
        seen_e |= ce
        seen_a |= ca
        if len(ce) == 1 and len(ca) == 1:
            topics[next(iter(ce))] = next(iter(ca))
            continue
        # ambiguous cluster: try dominance first (one partner holding > 60% of shared INFOs), else record order
        es = sorted(ce, key=lambda x: first_en[x])
        as_ = sorted(ca, key=lambda x: first_act[x])
        res = {}
        for x in es:
            tot = sum(en2[x].values())
            top = en2[x].most_common(2)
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
        topics.update(res)
        amb.append((how, es, as_, res))
    out["topics"] = {a: act_name[b] for a, b in topics.items()}
    for a, b in (manual.get("topics") or {}).items():
        if b.lower() not in act_name:
            rep.append("  MANUAL topic %r -> %r: no such active topic" % (a, b))
            continue
        out["topics"][a.lower()] = act_name[b.lower()]
        topics[a.lower()] = b.lower()
        rep.append("  manual topic mapping: %r -> %r" % (a, b))
    # topics whose EN name has no INFO in the active data at all
    en_all = {d["topic"].lower() for d in de}
    miss_t = sorted(en_all - set(topics))
    rep.append(
        "topics: %d EN topic names (all types), %d mapped, %d unmapped (no shared INFO), %d ambiguous clusters"
        % (len(en_all), len(topics), len(miss_t), len(amb))
    )
    for how, es, as_, res in amb:
        rep.append("  ambiguous (%s): EN %s <-> active %s" % (how, es, as_))
        if how == "UNRESOLVED":
            for x in es:
                if x not in res:
                    rep.append("     UNRESOLVED %r candidates %s" % (x, dict(en2[x])))
    for t in miss_t[:40]:
        rep.append("  unmapped topic: %r" % t)
    out["topics_unmapped"] = miss_t
    # ---------------- choices
    chmap = {}  # info id -> [[n, en, act]]
    flat = defaultdict(Counter)  # en norm -> Counter(act text)
    by_topic = defaultdict(lambda: defaultdict(Counter))  # topic_en lower -> en norm -> act
    n_pairs = n_mis = n_split = 0
    mismatch = []

    class _JR:
        _rx = re.compile(r'(?im)^\s*journal\s+(?:"([^"]+)"|([^\s",]+))\s*,?\s*(\d+)')

        @classmethod
        def findall(cls, text):
            return [((a or b).lower(), n) for a, b, n in cls._rx.findall(text or "")]

    JOURNAL_RE = _JR
    only_act_by_topic = defaultdict(list)
    for i in only_act:
        for e in ia[i]:
            only_act_by_topic[e["topic"].lower()].append(e)
    for i, entries in ie.items():
        if i not in ia:
            continue
        for d in entries:
            ce_ = choices_of(d.get("result_script"))
            if not ce_:
                continue
            cas = [x for e in ia[i] for x in choices_of(e.get("result_script"))]
            ad = dict(cas)
            rows = []
            for n, t in ce_:
                if n in ad:
                    rows.append([n, t, ad[n]])
                    n_pairs += 1
                    flat[norm(t)][ad[n]] += 1
                    by_topic[d["topic"].lower()][norm(t)][ad[n]] += 1
            if len(rows) < len(ce_):
                # the localisation split this INFO (e.g. an added "Continue" step): look for an active-only INFO of the same
                # topic that performs the same Journal commands and carries the choices
                jset = set(JOURNAL_RE.findall(d.get("result_script") or ""))
                tp = topics.get(d["topic"].lower())
                have = {r[0] for r in rows}
                for j in only_act_by_topic.get(tp, []):
                    if jset and set(JOURNAL_RE.findall(j.get("result_script") or "")) == jset:
                        jd = dict(choices_of(j.get("result_script")))
                        for n, t in ce_:
                            if n not in have and n in jd:
                                rows.append([n, t, jd[n]])
                                have.add(n)
                                n_pairs += 1
                                n_split += 1
                                chmap.setdefault(j["info_id"], []).append([n, t, jd[n]])
                                flat[norm(t)][jd[n]] += 1
                                by_topic[d["topic"].lower()][norm(t)][jd[n]] += 1
                for n, t in ce_:
                    if n not in have:
                        n_mis += 1
                        mismatch.append((i, n, t))
            if rows:
                chmap[i] = rows
    for a, b in (manual.get("choices") or {}).items():
        flat[norm(a)][b] += 1000
        rep.append("  manual choice mapping: %r -> %r" % (a, b))
    # A translated edition can merge a prompt or change its sequence.
    # Use exact record text here instead of voting across unrelated speakers.
    paths = {}
    for topic, variants in (manual.get("paths") or {}).items():
        paths[norm(topic)] = {}
        for path, steps in variants.items():
            labels = []
            for info, number in steps:
                matches = {
                    label
                    for row in ia[info]
                    for n, label in choices_of(row.get("result_script"))
                    if n == number
                }
                if len(matches) != 1:
                    raise ValueError(f"Ambiguous or missing choice {info}/{number} for {topic}")
                labels.append(matches.pop())
            paths[norm(topic)][norm(path)] = " > ".join(labels) or False
    out["paths"] = paths
    out["choices"] = chmap
    out["choice_flat"] = {k: dict(v) for k, v in flat.items()}
    out["choice_by_topic"] = {t: {k: dict(v) for k, v in m.items()} for t, m in by_topic.items()}
    amb_c = [k for k, v in flat.items() if len(v) > 1]
    rep.append(
        "choices: %d (INFO id, number) pairs matched (%d of them through a split INFO), %d EN choices without a counterpart, %d INFOs; %d distinct EN texts, %d have several active renderings (context = topic)"
        % (n_pairs, n_split, n_mis, len(chmap), len(flat), len(amb_c))
    )
    for i, n, t in mismatch[:10]:
        rep.append("  no active choice %d for INFO %s (%r)" % (n, i, t))
    # ---------------- objects & journal names
    oe = {
        (o["type"], o["id"].lower()): o.get("name")
        for o in _load(ref, "objects.json")
        if not o.get("deleted")
    }
    oa = {
        (o["type"], o["id"].lower()): o.get("name")
        for o in _load(raw, "objects.json")
        if not o.get("deleted")
    }
    for k, n in oe.items():
        if k in oa and n and oa[k]:
            out["objects"].setdefault(k[1], [n, oa[k]])
    rep.append(
        "objects: %d EN records, %d active, %d only in one, %d display names differ"
        % (len(oe), len(oa), len(set(oe) ^ set(oa)), sum(1 for v in out["objects"].values() if v[0] != v[1]))
    )
    je = {q["quest_id"].lower(): q for q in _load(ref, "journal.json")}
    ja = {q["quest_id"].lower(): q for q in _load(raw, "journal.json")}
    for q, v in je.items():
        if q in ja and v["quest_name"]:
            out["journal"][q] = [v["quest_name"], ja[q]["quest_name"] or v["quest_name"]]
    nq = sum(1 for v in je.values() if v["quest_name"])
    miss_q = [q for q, v in je.items() if v["quest_name"] and not (ja.get(q) or {}).get("quest_name")]
    rep.append(
        "journal: %d EN ids, %d active ids, %d EN quest names, %d without an active name"
        % (len(je), len(ja), nq, len(miss_q))
    )
    # journal stage differences
    sdiff = []
    for q, v in je.items():
        if q not in ja:
            continue
        si = {s["index"] for s in v["stages"]}
        sa = {s["index"] for s in ja[q]["stages"]}
        if si != sa:
            sdiff.append((q, sorted(si - sa), sorted(sa - si)))
    rep.append(
        "journal stage-index differences: %d quests%s" % (len(sdiff), (" %s" % sdiff[:10]) if sdiff else "")
    )
    # content differences in INFOs
    ex = Counter((ia[i][0]["source"], ia[i][0]["topic"]) for i in only_act)
    rep.append(
        "INFOs only in active data: %d (by source: %s)"
        % (len(only_act), dict(Counter(s for (s, t) in ex.elements())))
    )
    rep.append("INFOs only in EN data: %d" % len(only_en))
    out["stats"] = {"only_act_infos": len(only_act), "only_en_infos": len(only_en), "topics": len(topics)}
    return out


def ensure(force=False):
    srcs = [
        os.path.join(d, "manifest.json")
        for d in (RAW, RAW_EN)
        if os.path.exists(os.path.join(d, "manifest.json"))
    ]
    if (
        not os.path.exists(CACHE)
        or force
        or max(
            [os.path.getmtime(p) for p in srcs]
            + [os.path.getmtime(MANUAL) if os.path.exists(MANUAL) else 0, os.path.getmtime(__file__)]
        )
        > os.path.getmtime(CACHE)
    ):
        if active_locale() == "en":
            m: dict[str, Any] = {
                "locale": "en",
                "identity": True,
                "report": ["active data is English: identity mapping"],
            }
        else:
            if not os.path.exists(os.path.join(RAW_EN, "manifest.json")):
                raise SystemExit(
                    "locale_map: the active data is not English but build/raw_en is missing: run tools/extract.py --locale-ref"
                )
            m = build()
        os.makedirs(os.path.dirname(CACHE), exist_ok=True)
        os.makedirs(os.path.dirname(REPORT), exist_ok=True)
        with open(CACHE, "w", encoding="utf-8") as f:
            json.dump(m, f, ensure_ascii=False)
        with open(REPORT, "w", encoding="utf-8") as f:
            f.write("\n".join(m["report"]) + "\n")
    with open(CACHE, encoding="utf-8") as f:
        return json.load(f)


class LocaleMap:
    """Translate English override strings into the active language. Collects problems in .problems (never silently)."""

    def __init__(self, force=False):
        self.m = ensure(force)
        self.identity = bool(self.m.get("identity"))
        self.locale = self.m["locale"]
        self.problems = []
        self.fuzzy = []
        if not self.identity:
            self.en_topics = {k: k for k in self.m["topics"]}
            # normalised EN texts for fuzzy choice matching
            self.choice_keys = list(self.m["choice_flat"])

    # --- cells / spaces
    def cell(self, name):
        """ESM interior/exterior cell name (EN) -> ESM name in the active data."""
        if self.identity or name is None:
            return name
        return self.m["cells"].get(name) or self.m["ext_cells"].get(name) or self._cell_ci(name)

    def _cell_ci(self, name):
        lower_name = name.lower()
        for k, v in list(self.m["cells"].items()) + list(self.m["ext_cells"].items()):
            if k.lower() == lower_name:
                return v
        return None

    def space(self, key, where=""):
        """Space key (lower-case EN cell name, or "@ext") -> space key in the active data."""
        if self.identity or key in (None, False, "@ext"):
            return key
        v = self.cell(key)
        if v is None:
            self.problems.append("space %r (%s): no matching cell in the active data" % (key, where))
            return key
        return v.lower()

    def display(self, esm_name):
        return (self.m.get("display") or {}).get(esm_name, esm_name)

    # --- topics
    def topic(self, t, where=""):
        if self.identity or not t:
            return t
        v = self.m["topics"].get(t.lower())
        if v is None:
            self.problems.append(
                "topic %r (%s): not an English topic with an active counterpart" % (t, where)
            )
            return t
        return v

    # --- choices
    def choice(self, c, topic_en=None, where=""):
        if self.identity or not c:
            return c
        paths = self.m["paths"].get(norm(topic_en), {})
        if norm(c) in paths:
            return paths[norm(c)]
        parts = [p.strip() for p in c.split(" > ")]
        return " > ".join(self._choice1(p, topic_en, where) for p in parts)

    def _choice1(self, p, topic_en, where):
        k = norm(p)
        cands = None
        if topic_en and topic_en.lower() in self.m["choice_by_topic"]:
            cands = self.m["choice_by_topic"][topic_en.lower()].get(k)
        if not cands:
            cands = self.m["choice_flat"].get(k)
        if cands:
            if len(cands) > 1:
                self.fuzzy.append(
                    "choice %r (%s): several renderings %s, took the most frequent" % (p, where, list(cands))
                )
            return max(cands.items(), key=lambda kv: kv[1])[0]
        # fuzzy: prefix or near match (override text truncated / differently punctuated)
        pool = self.m["choice_by_topic"].get((topic_en or "").lower(), {})
        for src in (pool, self.m["choice_flat"]):
            hit = [kk for kk in src if kk.startswith(k) or k.startswith(kk)]
            if len(hit) == 1 or (hit and len({tuple(src[h]) for h in hit}) == 1):
                self.fuzzy.append("choice %r (%s): matched by prefix to %r" % (p, where, hit[0]))
                return max(src[hit[0]].items(), key=lambda kv: kv[1])[0]
            near = difflib.get_close_matches(k, list(src), n=1, cutoff=0.88)
            if near:
                self.fuzzy.append("choice %r (%s): matched fuzzily to %r" % (p, where, near[0]))
                return max(src[near[0]].items(), key=lambda kv: kv[1])[0]
        self.problems.append("choice %r (%s): no active counterpart" % (p, where))
        return p


if __name__ == "__main__":
    m = ensure("--force" in sys.argv)
    print("\n".join(m["report"]))
