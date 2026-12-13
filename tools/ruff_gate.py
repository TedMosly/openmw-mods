#!/usr/bin/env python3
# Copyright (c) 2026 volcmen
"""Reject new Ruff diagnostics without exempting entire files or rules."""

import argparse
import json
import subprocess
import sys
from collections import Counter
from functools import cache
from hashlib import sha256
from pathlib import Path
from shutil import which

BASELINE = Path(__file__).with_name("ruff-baseline.txt")


@cache
def source(path: Path) -> list[str]:
    """Read each flagged file once."""
    return path.read_text(encoding="utf-8").splitlines()


def findings() -> list[tuple[str, str]]:
    """Identify each diagnostic by file, rule, message and affected source lines."""
    ruff = which("ruff")
    if ruff is None:
        sys.exit("Run mise install first")
    result = subprocess.run(  # noqa: S603 - fixed arguments to the project tool
        [ruff, "check", "--output-format", "json"], capture_output=True, check=False
    )
    sys.stderr.buffer.write(result.stderr)
    if result.returncode not in (0, 1):
        sys.exit(result.returncode)
    issues = []
    for item in json.loads(result.stdout):
        path = Path(item["filename"]).relative_to(Path.cwd())
        start = item["location"]
        row, column = start["row"], start["column"]
        lines = source(path)[row - 1 : item["end_location"]["row"]]
        rule, message = item["code"], item["message"]
        content = "\n".join([message, *lines])
        digest = sha256(content.encode()).hexdigest()[:24]
        issues.append((f"{path} {rule} {digest}", f"{path}:{row}:{column}: {rule} {message}"))
    return issues


def main() -> int:
    """Consume each known occurrence once. Pruning can only remove entries."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--prune", action="store_true", help="remove resolved diagnostics")
    args = parser.parse_args()
    known = Counter(BASELINE.read_text(encoding="utf-8").splitlines())
    remaining = []
    failed = False
    for key, message in findings():
        if known[key]:
            known[key] -= 1
            remaining.append(key)
        else:
            failed = True
            sys.stderr.write(message + "\n")
    if args.prune and not failed:
        BASELINE.write_text("".join(f"{key}\n" for key in sorted(remaining)), encoding="utf-8")
    elif known.total():
        sys.stderr.write("Resolved Ruff findings. Run mise run prune and stage tools/ruff-baseline.txt\n")
        failed = True
    return int(failed)


if __name__ == "__main__":
    sys.exit(main())
