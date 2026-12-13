"""Single-language rebuilds must preserve rules needed by other editions."""

import sys

if sys.version_info >= (3, 12):
    from typing import override
else:
    from typing_extensions import override

import tempfile
import unittest
from pathlib import Path

from tools.quest_packs import pack_name, write_packs


class QuestPacks(unittest.TestCase):
    @override
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.file = pack_name("quest") + ".lua"
        self.rules = self.root / "rules" / self.file

    def build(self, code, hint, target="giver"):
        obj = dict(
            hint=hint,
            topic=code,
            choice=False,
            space=False,
            targets=[target],
            requires=[],
            action="talk",
            next=10,
        )
        stage = dict(finished=False, objectives=[obj])
        quests = {"quest": {"start": stage, "stages": {10: stage}}}
        write_packs(self.root / code, {"quest": {"ids": ["quest"]}}, quests)
        return (self.root / code / "quests" / self.file).read_text()

    def test_same_rule_and_repeated_row(self):
        en = self.build("en", "Speak")
        fr = self.build("fr", "Parler")
        self.assertEqual(self.rules.read_text().count("function()"), 1)
        self.assertEqual(fr.count("Parler"), 1)
        self.assertNotIn("Speak", fr)
        self.assertNotIn("Parler", en)
        self.assertNotIn("Parler", self.rules.read_text())
        self.assertEqual(fr, self.build("fr", "Parler"))

    def test_change_one_locale_then_remove_it(self):
        original = self.build("en", "Speak")
        before = self.rules.read_bytes()
        self.build("de", "Sprechen", "other")
        self.assertEqual(self.rules.read_text().count("function()"), 2)
        self.assertEqual(original, self.build("en", "Speak"))
        write_packs(self.root / "de", {}, {})
        self.assertEqual(before, self.rules.read_bytes())
        self.assertFalse((self.root / "de" / "quests" / self.file).exists())

    def test_reject_corrupt_shared_rule(self):
        self.build("de", "Sprechen")
        self.rules.write_text(self.rules.read_text().replace("giver", "wrong"))
        with self.assertRaisesRegex(ValueError, "conflicting rule"):
            self.build("fr", "Parler")
