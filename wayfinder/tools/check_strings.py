"""Validate the YAML catalogs used by OpenMW and Wayfinder."""

import json
import re
from pathlib import Path

MOD = Path(__file__).resolve().parents[1] / "mod"


def parse(path):
    # The mod uses flat YAML with double-quoted strings. Keep keys like 'off' literal.
    strings = {}
    for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        if not line.strip() or line.startswith("#"):
            continue
        key, _, value = line.partition(": ")
        if not re.fullmatch(r"[a-zA-Z_]\w*", key, re.ASCII) or key in strings:
            raise ValueError(f"{path}:{number}: invalid or duplicate key {key}")
        try:
            text = json.loads(value)
        except ValueError as error:
            raise ValueError(f"{path}:{number}: use a double-quoted string") from error
        if not isinstance(text, str) or not text.strip() or any(ord(c) < 32 for c in text):
            raise ValueError(f"{path}:{number}: expected a nonempty single-line string")
        strings[key] = text
    return strings


def placeholders(value):
    return sorted(re.findall(r"\{[\w_]+\}", value))


def main():
    locales = {p.stem: parse(p) for p in sorted((MOD / "l10n/Wayfinder").glob("*.yaml"))}
    reference = locales["en"]
    labels = set(locales)
    if missing := labels - reference.keys():
        raise SystemExit(f"Missing language names in en.yaml: {sorted(missing)}")
    for lang, strings in locales.items():
        expected = set(reference) if lang == "en" else reference.keys() - labels
        if diff := strings.keys() ^ expected:
            raise SystemExit(f"{lang}: mismatched keys {sorted(diff)}")
        for key, value in strings.items():
            if placeholders(value) != placeholders(reference[key]):
                raise SystemExit(f"{lang}: placeholder mismatch for {key}")
    print(
        f"UI languages {', '.join(locales)} · {len(reference) - len(labels)} keys each · {len(labels)} shared labels"
    )


if __name__ == "__main__":
    main()
