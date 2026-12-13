"""Plain text output shared by the command-line build and validation tools."""

import sys


def report(*fields: object) -> None:
    """Write a single space-separated status line to standard output."""
    sys.stdout.write(" ".join(map(str, fields)) + "\n")
