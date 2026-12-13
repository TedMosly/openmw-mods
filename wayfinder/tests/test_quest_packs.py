"""Single-language rebuilds must preserve rules needed by other editions."""

from __future__ import annotations

import sys

if sys.version_info >= (3, 12):
    from typing import override
else:
    from typing_extensions import override

import tempfile
import unittest
from pathlib import Path

from hamcrest import (
    assert_that,
    calling,
    contains_string,
    equal_to,
    is_not,
    raises,
)
from tools.quest_packs import pack_name, write_packs


class QuestPacks(unittest.TestCase):
    """Regression cases for deduplication and locale removal."""

    @override
    def setUp(self) -> None:
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.file = pack_name("quest") + ".lua"
        self.rules = self.root / "rules" / self.file

    def build(self, code: str, hint: str, target: str = "giver") -> str:
        """Write a minimal pack in the temporary data directory."""
        obj = {
            "hint": hint,
            "topic": code,
            "choice": False,
            "space": False,
            "targets": [target],
            "requires": [],
            "action": "talk",
            "next": 10,
        }
        stage = {"finished": False, "objectives": [obj]}
        quests = {"quest": {"start": stage, "stages": {10: stage}}}
        write_packs(self.root / code, {"quest": {"ids": ["quest"]}}, quests)
        return (self.root / code / "quests" / self.file).read_text()

    def test_same_rule_and_repeated_row(self) -> None:
        """Reuse identical rules and repeated objectives."""
        en = self.build("en", "Speak")
        fr = self.build("fr", "Parler")
        assert_that(self.rules.read_text().count("function()"), equal_to(1))
        assert_that(fr.count("Parler"), equal_to(1))
        assert_that(fr, is_not(contains_string("Speak")))
        assert_that(en, is_not(contains_string("Parler")))
        assert_that(self.rules.read_text(), is_not(contains_string("Parler")))
        assert_that(fr, equal_to(self.build("fr", "Parler")))

    def test_change_one_locale_then_remove_it(self) -> None:
        """Retain rules referenced by the remaining locales."""
        original = self.build("en", "Speak")
        before = self.rules.read_bytes()
        self.build("de", "Sprechen", "other")
        assert_that(self.rules.read_text().count("function()"), equal_to(2))
        assert_that(original, equal_to(self.build("en", "Speak")))
        write_packs(self.root / "de", {}, {})
        assert_that(before, equal_to(self.rules.read_bytes()))
        assert_that((self.root / "de" / "quests" / self.file).exists(), equal_to(obj=False))

    def test_reject_corrupt_shared_rule(self) -> None:
        """Reject a shared rule whose contents disagree with its identifier."""
        self.build("de", "Sprechen")
        self.rules.write_text(self.rules.read_text().replace("giver", "wrong"))
        assert_that(calling(self.build).with_args("fr", "Parler"), raises(ValueError, "conflicting rule"))
