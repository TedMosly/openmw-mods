"""Validate the YAML catalogs used by OpenMW and Wayfinder."""

from __future__ import annotations

import json
import re
from pathlib import Path

from console import report

ASCII_SPACE = 32

MOD = Path(__file__).resolve().parents[1] / "mod"


def parse(path: Path) -> dict[str, str]:
    # The mod uses flat YAML with double-quoted strings. Keep keys like 'off' literal.
    """Read translation keys and values from a language file."""
    strings = {}
    for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        if not line.strip() or line.startswith("#"):
            continue
        key, _, value = line.partition(": ")
        if not re.fullmatch(r"[a-zA-Z_]\w*", key, re.ASCII) or key in strings:
            msg = f"{path}:{number}: invalid or duplicate key {key}"
            raise ValueError(msg)
        try:
            text = json.loads(value)
        except ValueError as error:
            msg = f"{path}:{number}: use a double-quoted string"
            raise ValueError(msg) from error
        if not isinstance(text, str) or not text.strip() or any(ord(c) < ASCII_SPACE for c in text):
            msg = f"{path}:{number}: expected a nonempty single-line string"
            raise ValueError(msg)
        strings[key] = text
    return strings


def placeholders(value: str) -> list[str]:
    """Extract the substitution fields used by a message."""
    return sorted(re.findall(r"\{[\w_]+\}", value))


def main() -> None:
    """Check translation keys and placeholders against the reference language."""
    locales = {p.stem: parse(p) for p in sorted((MOD / "l10n/Wayfinder").glob("*.yaml"))}
    reference = locales["en"]
    labels = set(locales)
    if missing := labels - reference.keys():
        msg = f"Missing language names in en.yaml: {sorted(missing)}"
        raise SystemExit(msg)
    for lang, strings in locales.items():
        expected = set(reference) if lang == "en" else reference.keys() - labels
        if diff := strings.keys() ^ expected:
            msg = f"{lang}: mismatched keys {sorted(diff)}"
            raise SystemExit(msg)
        for key, value in strings.items():
            if placeholders(value) != placeholders(reference[key]):
                msg = f"{lang}: placeholder mismatch for {key}"
                raise SystemExit(msg)
    report(
        f"UI languages {', '.join(locales)} · {len(reference) - len(labels)} "
        f"keys each · {len(labels)} shared labels"
    )


if __name__ == "__main__":
    main()
