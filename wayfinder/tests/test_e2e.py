"""Check the OpenMW runner without requiring an engine or game data on CI."""

import sys

if sys.version_info >= (3, 12):
    from typing import override
else:
    from typing_extensions import override

import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from tools import e2e


class LogTests(unittest.TestCase):
    @override
    def setUp(self):
        self.count = e2e.SCENARIOS["s"]
        self.log = "\n".join(
            [
                "[Wayfinder] load: spell language=fr probe=gmst-fr",
                "[Wayfinder] data locale=fr reason=gmst-fr probe=/0 liveNames=false ui=fr gmst=primétoile",
                *(f"[Wayfinder] PASS: check {i}" for i in range(self.count)),
                "[Wayfinder] scenario S complete",
                "[12:00:00 I] Quitting peacefully.",
            ]
        )

    def test_success(self):
        self.assertEqual(e2e.validate(self.log, "fr", "s"), (self.count, []))

    def test_wrong_language_or_incomplete_log(self):
        for marker in (
            "language=fr",
            "locale=fr",
            "ui=fr",
            "PASS: check 0",
            "scenario S complete",
            "Quitting peacefully.",
        ):
            with self.subTest(marker=marker):
                log = self.log.replace(marker, "missing") + "\nother setting ui=fr unrelated"
                self.assertTrue(e2e.validate(log, "fr", "s")[1])

    def test_repeated_assertion_does_not_mask_missing_check(self):
        log = self.log.replace("PASS: check 0", "PASS: check 1")
        self.assertIn("Duplicate assertions", e2e.validate(log, "fr", "s")[1])

    def test_clean_exit_with_errors_is_failure(self):
        for line in (
            "[Wayfinder] FAIL: route",
            "[Wayfinder] ERROR in update",
            "[Wayfinder] ENCODING-MISMATCH",
            "[12:34 E] failed",
            "Lua error",
            "[Wayfinder] questlog callback error: widget",
            "[Wayfinder] savePrefs failed: write",
            "[Wayfinder] scenario S complete",
        ):
            with self.subTest(line=line):
                self.assertTrue(e2e.validate(line + "\n" + self.log, "fr", "s")[1])


class ProfileTests(unittest.TestCase):
    @override
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.out = self.root / "profile"
        self.cfg = self.root / "cfg_de"
        self.cfg.mkdir()
        self.template = self.cfg / "openmw.cfg"
        (self.cfg / "settings.cfg").write_text("[Video]\nresolution x = 1280\n")
        self.mod = self.root / "unzipped mod"
        test_root = patch.object(e2e, "TEST", self.root)
        test_root.start()
        self.addCleanup(test_root.stop)

    def test_source_cannot_mask_missing_archive_files(self):
        checkout = self.root / "source"
        checkout.mkdir()
        (checkout / e2e.PLUGINS[0]).touch()
        base = 'data="Data Files"\ndata="DE/Data Files"\ncontent=Morrowind.esm\n'
        original = base + f'data="{checkout}"\n' + "".join(f"content={n}\n" for n in e2e.PLUGINS)
        self.template.write_text(original)
        e2e.profile(self.out, "de", "journey", self.mod)
        cfg = (self.out / "config/openmw.cfg").read_text()
        self.assertTrue(cfg.startswith(base))
        self.assertNotIn(str(checkout), cfg)
        self.assertEqual(
            cfg.splitlines()[-5:],
            [
                f'data="{self.mod}"',
                f'data="{self.root / "data"}"',
                f'data="{self.out / "driver"}"',
                "content=wayfinder.omwscripts",
                "content=wayfinder_test.omwscripts",
            ],
        )
        self.assertIn("dbg_journey", (self.out / "driver/scripts/wayfinder/debug_on.lua").read_text())
        self.assertEqual(self.template.read_text(), original)

    def test_redirects_refused_before_writing(self):
        for key in ("config", "user-data", "data-local"):
            with self.subTest(key=key):
                self.template.write_text(f"  {key} = other-profile\n")
                with self.assertRaisesRegex(ValueError, "isolation"):
                    e2e.profile(self.out, "de", "s", self.mod)
                self.assertFalse(self.out.exists())
