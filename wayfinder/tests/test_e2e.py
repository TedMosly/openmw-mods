"""Check the OpenMW runner without requiring an engine or game data on CI."""

from __future__ import annotations

import sys

if sys.version_info >= (3, 12):
    from typing import override
else:
    from typing_extensions import override

import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from hamcrest import (
    assert_that,
    calling,
    contains_string,
    empty,
    equal_to,
    has_item,
    is_not,
    raises,
)

from tools import e2e


class LogTests(unittest.TestCase):
    """Checks for the OpenMW scenario log parser."""

    @override
    def setUp(self) -> None:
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

    def test_success(self) -> None:
        """Accept a complete scenario with the expected language."""
        assert_that(e2e.validate(self.log, "fr", "s"), equal_to((self.count, [])))

    def test_wrong_language_or_incomplete_log(self) -> None:
        """Reject a language mismatch or truncated run."""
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
                assert_that(e2e.validate(log, "fr", "s")[1], is_not(empty()))

    def test_repeated_assertion_does_not_mask_missing_check(self) -> None:
        """Require every distinct assertion even if another appears twice."""
        log = self.log.replace("PASS: check 0", "PASS: check 1")
        assert_that(e2e.validate(log, "fr", "s")[1], has_item("Duplicate assertions"))

    def test_clean_exit_with_errors_is_failure(self) -> None:
        """Reject errors even when the engine exits normally."""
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
                assert_that(e2e.validate(line + "\n" + self.log, "fr", "s")[1], is_not(empty()))


class ProfileTests(unittest.TestCase):
    """Isolation checks for temporary OpenMW profiles."""

    @override
    def setUp(self) -> None:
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

    def test_source_cannot_mask_missing_archive_files(self) -> None:
        """Ensure an installed mod cannot fill gaps in a release archive."""
        checkout = self.root / "source"
        checkout.mkdir()
        (checkout / e2e.PLUGINS[0]).touch()
        base = 'data="Data Files"\ndata="DE/Data Files"\ncontent=Morrowind.esm\n'
        original = base + f'data="{checkout}"\n' + "".join(f"content={n}\n" for n in e2e.PLUGINS)
        self.template.write_text(original)
        e2e.profile(self.out, "de", "journey", self.mod)
        cfg = (self.out / "config/openmw.cfg").read_text()
        assert_that(cfg.startswith(base), equal_to(obj=True))
        assert_that(cfg, is_not(contains_string(str(checkout))))
        assert_that(
            cfg.splitlines()[-5:],
            equal_to(
                [
                    f'data="{self.mod}"',
                    f'''data="{self.root / "data"}"''',
                    f'''data="{self.out / "driver"}"''',
                    "content=wayfinder.omwscripts",
                    "content=wayfinder_test.omwscripts",
                ]
            ),
        )
        assert_that(
            (self.out / "driver/scripts/wayfinder/debug_on.lua").read_text(), contains_string("dbg_journey")
        )
        assert_that(self.template.read_text(), equal_to(original))

    def test_redirects_refused_before_writing(self) -> None:
        """Reject redirected profile paths before any files are written."""
        for key in ("config", "user-data", "data-local"):
            with self.subTest(key=key):
                self.template.write_text(f"  {key} = other-profile\n")
                assert_that(
                    calling(e2e.profile).with_args(self.out, "de", "s", self.mod),
                    raises(ValueError, "isolation"),
                )
                assert_that(self.out.exists(), equal_to(obj=False))
