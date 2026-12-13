"""Prepare the player guides for a release archive without bundling the media."""

from __future__ import annotations

import sys
from pathlib import Path


def prepare(folder: Path, version: str, edition: str) -> None:
    """Rewrite guide links for the tagged release and the selected edition."""
    tag = f"wayfinder-v{version}"
    repo = "volcmen/openmw-mods"
    docs = f"https://github.com/{repo}/blob/{tag}/wayfinder/docs/"
    images = f"https://raw.githubusercontent.com/{repo}/{tag}/wayfinder/docs/media/"
    for name in ("README.md", "README.ru.md"):
        path = folder / name
        guide = path.read_text(encoding="utf-8")
        guide = guide.replace("(../LICENSE)", "(LICENSE.txt)")
        guide = guide.replace("(mod/LEGGIMI_IT.md)", "(LEGGIMI_IT.md)")
        guide = guide.replace("(docs/media/", "(" + images)
        guide = guide.replace('src="docs/media/', 'src="' + images)
        guide = guide.replace("(docs/", "(" + docs)
        path.write_text(f"# Wayfinder {version} · {edition}\n\n{guide}", encoding="utf-8")


if __name__ == "__main__":
    prepare(Path(sys.argv[1]), sys.argv[2], sys.argv[3])
