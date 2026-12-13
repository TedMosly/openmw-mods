"""Launch the generator's external tools without a shell."""

from __future__ import annotations

import asyncio
import shutil
import sys
from pathlib import Path
from subprocess import CalledProcessError, CompletedProcess
from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from collections.abc import Mapping, Sequence


def _executable(command: str | Path) -> Path:
    if command == sys.executable:
        return Path(sys.executable)
    if command not in ("luajit", "uv", "esmtool"):
        msg = f"Unsupported tool: {command}"
        raise ValueError(msg)
    path = shutil.which(str(command))
    if path is None:
        msg = f"Required tool not found: {command}"
        raise FileNotFoundError(msg)
    return Path(path).absolute()


async def _execute(
    args: Sequence[str | Path], cwd: Path | None, env: Mapping[str, str] | None, *, capture: bool
) -> CompletedProcess[str]:
    stream = asyncio.subprocess.PIPE if capture else None
    proc = await asyncio.create_subprocess_exec(
        _executable(args[0]), *args[1:], cwd=cwd, env=env, stdout=stream, stderr=stream
    )
    stdout, stderr = await proc.communicate()
    return CompletedProcess(
        args, await proc.wait(), (stdout or b"").decode(), (stderr or b"").decode(errors="replace")
    )


def run_tool(
    args: Sequence[str | Path],
    *,
    cwd: Path | None = None,
    env: Mapping[str, str] | None = None,
    capture: bool = True,
    check: bool = True,
) -> CompletedProcess[str]:
    """Run a fixed build tool and preserve its output when it fails."""
    result = asyncio.run(_execute(args, cwd, env, capture=capture))
    if check and result.returncode:
        raise CalledProcessError(result.returncode, args, result.stdout, result.stderr)
    return result
