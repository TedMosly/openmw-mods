"""Exercise edition discovery with tiny synthetic TES3 records, without game files."""

from __future__ import annotations

import struct
import tempfile
import unittest
from pathlib import Path

from hamcrest import (
    assert_that,
    equal_to,
    has_key,
    is_not,
    none,
)

from tools import loadorder


def gmst(key: str, value: str) -> bytes:
    """Encode a game setting in a minimal TES3 record."""

    def field(tag: bytes, text: str) -> bytes:
        raw = text.encode("cp1252") + b"\0"
        return struct.pack("<4sI", tag, len(raw)) + raw

    payload = field(b"NAME", key) + field(b"STRV", value)
    return struct.pack("<4sI8x", b"GMST", len(payload)) + payload


class Editions(unittest.TestCase):
    """Language edition detection across data directories."""

    def test_shared_encoding_and_load_order(self) -> None:
        """Resolve editions sharing an encoding in plugin order."""
        samples = {
            "en": ("New Game", "You have reached the limit"),
            "de": ("Neues Spiel", "Maximale Anzahl gespeicherter Spiele"),
            "fr": ("Nouvelle partie", "Vous avez atteint le maximum"),
        }
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            config = root / "openmw.cfg"
            lines = []
            for code, (new, limit) in samples.items():
                data = root / code
                data.mkdir()
                lines.append(f'data="{data}"')
                (data / "Morrowind.esm").write_bytes(gmst("sNewGame", new))
                (data / "Tribunal.esm").write_bytes(gmst("sMaximumSaveGameMessage", limit))
                (data / "Extra.esp").write_bytes(gmst("sUnrelated", "test"))
            lines.extend(["content=Morrowind.esm", "content=Tribunal.esm", "content=extra.esp"])
            config.write_text("\n".join(lines), encoding="utf-8")
            found, active, _ = loadorder.discover(config)
            assert_that(set(found), equal_to(set(samples)))
            assert_that(active, equal_to("fr"))
            for code, entry in found.items():
                assert_that({Path(x).parent.name for x in entry["files"].values()}, equal_to({code}))
            # A mixed set of masters is not a complete edition.
            (root / "fr/Tribunal.esm").write_bytes(gmst("sMaximumSaveGameMessage", samples["de"][1]))
            found, active, _ = loadorder.discover(config)
            assert_that(found, is_not(has_key("fr")))
            assert_that(active, none())
