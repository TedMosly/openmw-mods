"""Hand-written data tables must diff normally; only generated data is collapsed."""

from __future__ import annotations

import re
import unittest
from pathlib import Path

from hamcrest import assert_that, empty, is_

ROOT = Path(__file__).resolve().parents[2]
DATA = "wayfinder/mod/scripts/wayfinder/data"
HAND_WRITTEN = (
    "actor_place_fixes.lua",
    "objective_fixes.lua",
    "quest_title_fixes.lua",
    "start_fixes.lua",
    "it/extra.lua",
    "it/tr.lua",
)
GENERATED = ("en/names.lua", "de/quests/p00.lua", "rules/p00.lua", "locales.lua")


def _collapsed_patterns() -> list[re.Pattern[str]]:
    """Compile the .gitattributes patterns that hide a path from diffs or language stats."""
    patterns = []
    for raw in (ROOT / ".gitattributes").read_text(encoding="utf-8").splitlines():
        pattern, _, attributes = raw.partition(" ")
        if "linguist-generated" in attributes or "-diff" in attributes.split():
            regex = re.escape(pattern).replace(r"\*\*", ".*").replace(r"\*", "[^/]*")
            patterns.append(re.compile(regex + "$"))
    return patterns


def _collapsed(path: str) -> bool:
    return any(pattern.match(path) for pattern in _collapsed_patterns())


class GitAttributesTests(unittest.TestCase):
    """Check which data files the repository hides from review."""

    def test_hand_written_files_diff(self) -> None:
        """Keep the fix tables and Italian text reviewable."""
        hidden = [name for name in HAND_WRITTEN if _collapsed(f"{DATA}/{name}")]
        assert_that(hidden, is_(empty()))

    def test_generated_files_collapse(self) -> None:
        """Still collapse the tool output."""
        shown = [name for name in GENERATED if not _collapsed(f"{DATA}/{name}")]
        assert_that(shown, is_(empty()))
