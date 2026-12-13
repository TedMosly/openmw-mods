"""Run Wayfinder scenarios in fresh OpenMW profiles. Requires local testcfg configs."""

from __future__ import annotations

import argparse
import asyncio
import os
import re
import shutil
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TEST = ROOT / "testcfg"
SCENARIOS = {"s": 27, "journey": 46, "g": 13}
LANGUAGES = {"de": "Seyda Neen", "fr": "Seyda Nihyn", "en": "Seyda Neen", "ru": "Seyda Neen"}
PLUGINS = ("wayfinder.omwscripts", "wayfinder_test.omwscripts")
ERROR = re.compile(
    r"\s[EF]\]|Lua error|Fatal error:|"
    r"\[Wayfinder\].*?(?:FAIL:|ERROR in | error:| failed:|ENCODING-MISMATCH)"
)


def validate(log: str, locale: str, scenario: str) -> tuple[int, list[str]]:
    """Check language selection, assertion counts and engine shutdown."""
    failures = [line for line in log.splitlines() if ERROR.search(line)]
    markers = (
        f"[Wayfinder] load: spell language={locale} ",
        f"[Wayfinder] scenario {scenario.upper()} complete",
        "Quitting peacefully.",
    )
    failures.extend(f"Expected exactly one {marker}" for marker in markers if log.count(marker) != 1)
    detected = re.findall(r"\[Wayfinder\] data locale=(\w+) .*? ui=(\w+) ", log)
    if detected != [(locale, locale)]:
        failures.append(f"Wrong data/UI detection for {locale}: {detected}")
    labels = re.findall(r"\[Wayfinder\] PASS: (.+)", log)
    passed = len(labels)
    if passed != len(set(labels)):
        failures.append("Duplicate assertions")
    if passed != SCENARIOS[scenario]:
        failures.append(f"Got {passed} passes, expected {SCENARIOS[scenario]}")
    return passed, failures


def profile(folder: Path, locale: str, scenario: str, mod: Path) -> None:
    """Prepare a fresh scenario profile with isolated data directories."""
    cfg = TEST if locale == "en" else TEST / ("cfg_" + locale)
    template = (cfg / "openmw.cfg").read_text()
    lines = []
    for line in template.splitlines():
        key, _, value = line.partition("=")
        key, value = key.strip().lower(), value.strip().strip('"')
        if key in {"config", "user-data", "data-local"}:
            msg = f"Redirect in {cfg}/openmw.cfg would break isolation"
            raise ValueError(msg)
        if key == "data" and any((Path(value).expanduser() / name).is_file() for name in PLUGINS):
            continue
        if key == "content" and value.lower() in PLUGINS:
            continue
        lines.append(line)
    # Supply the exact mod under test and put the test driver last.
    driver = folder / "driver/scripts/wayfinder"
    driver.mkdir(parents=True)
    script = f"local scenario = require('scripts.wayfinder.dbg_{scenario}')\n"
    # G normally stays open for manual inspection.
    if scenario == "g":
        script += """local steps = scenario.steps
steps[#steps+1] = {at=steps[#steps].at+0.5, name='quit', run=function(c) c.core.quit() end}
"""
    (driver / "debug_on.lua").write_text(script + "return scenario\n")
    paths = [mod, TEST / "data", folder / "driver"]
    config = folder / "config"
    config.mkdir()
    (folder / "user").mkdir()
    (folder / "data/openmw/data").mkdir(parents=True)
    lines.extend(f'data="{path}"' for path in paths)
    lines.extend(f"content={name}" for name in PLUGINS)
    (config / "openmw.cfg").write_text("\n".join(lines) + "\n")
    (config / "settings.cfg").write_bytes((cfg / "settings.cfg").read_bytes())


def run(folder: Path, locale: str, scenario: str, mod: Path, timeout: int) -> tuple[int, list[str]]:
    """Launch one scenario and collect its assertion count and failures."""
    profile(folder, locale, scenario, mod)
    env = dict(
        os.environ,
        XDG_CONFIG_HOME=str(folder / "xdg"),
        XDG_DATA_HOME=str(folder / "data"),
        XDG_CACHE_HOME=str(folder / "cache"),
        SDL_VIDEODRIVER="offscreen",
        ALSOFT_DRIVERS="null",
    )
    cmd = [
        "--replace=config",
        f"--config={folder / 'config'}",
        f"--user-data={folder / 'user'}",
        "--skip-menu",
        "--start",
        LANGUAGES[locale],
        "--no-grab",
        "--no-sound",
    ]
    log = folder / "run.log"
    try:
        status = asyncio.run(asyncio.wait_for(_launch(cmd, env, log), timeout))
    except TimeoutError:
        return 0, [f"Timeout after {timeout}s"]
    count, failures = validate(log.read_text(errors="replace"), locale, scenario)
    if status:
        failures.append(f"OpenMW exited with status {status}")
    return count, failures


def _openmw() -> Path:
    executable = shutil.which("openmw")
    if executable is None:
        msg = "OpenMW not found on PATH"
        raise FileNotFoundError(msg)
    return Path(executable).absolute()


async def _launch(cmd: list[str], env: dict[str, str], log: Path) -> int:
    with log.open("wb") as out:
        proc = await asyncio.create_subprocess_exec(
            _openmw(), *cmd, env=env, stdout=out, stderr=asyncio.subprocess.STDOUT
        )
        try:
            return await proc.wait()
        finally:
            if proc.returncode is None:
                proc.kill()
                await proc.wait()


def main() -> int:
    """Run the requested scenarios for each selected language."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("languages", nargs="*", default=list(LANGUAGES))
    parser.add_argument("--scenario", choices=SCENARIOS, action="append")
    parser.add_argument("--mod", type=Path, default=ROOT / "mod")
    parser.add_argument("--timeout", type=int, default=90)
    args = parser.parse_args()
    if not (args.mod / "wayfinder.omwscripts").is_file():
        parser.error("--mod must point to a Wayfinder data directory")
    build = ROOT / "build"
    build.mkdir(exist_ok=True)
    dest = Path(tempfile.mkdtemp(prefix="openmw-", dir=build))
    sys.stdout.write(str(dest) + "\n")
    sys.stdout.flush()
    bad = False
    for locale in dict.fromkeys(args.languages):
        if locale not in LANGUAGES:
            parser.error(f"Invalid language code {locale}")
        for scenario in dict.fromkeys(args.scenario or SCENARIOS):
            name = f"{locale}-{scenario}"
            count, failures = run(dest / name, locale, scenario, args.mod.resolve(), args.timeout)
            sys.stdout.write(" ".join([str(name), str(count), "passed", *map(str, failures)]) + "\n")
            sys.stdout.flush()
            bad |= bool(failures)
    return int(bad)


if __name__ == "__main__":
    raise SystemExit(main())
