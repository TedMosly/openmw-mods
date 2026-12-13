"""Run Wayfinder scenarios in fresh OpenMW profiles. Requires local testcfg configs."""

import argparse
import os
import re
import subprocess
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


def validate(log, locale, scenario):
    failures = [line for line in log.splitlines() if ERROR.search(line)]
    for marker in (
        f"[Wayfinder] load: spell language={locale} ",
        f"[Wayfinder] scenario {scenario.upper()} complete",
        "Quitting peacefully.",
    ):
        if log.count(marker) != 1:
            failures.append(f"Expected exactly one {marker}")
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


def profile(folder, locale, scenario, mod):
    cfg = TEST if locale == "en" else TEST / ("cfg_" + locale)
    template = (cfg / "openmw.cfg").read_text()
    lines = []
    for line in template.splitlines():
        key, _, value = line.partition("=")
        key, value = key.strip().lower(), value.strip().strip('"')
        if key in {"config", "user-data", "data-local"}:
            raise ValueError(f"Redirect in {cfg}/openmw.cfg would break isolation")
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


def run(folder, locale, scenario, mod, timeout):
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
        "openmw",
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
    with log.open("w") as out:
        try:
            result = subprocess.run(
                cmd, check=False, env=env, timeout=timeout, stdout=out, stderr=subprocess.STDOUT
            )
        except subprocess.TimeoutExpired:
            return 0, [f"Timeout after {timeout}s"]
    count, failures = validate(log.read_text(errors="replace"), locale, scenario)
    if result.returncode:
        failures.append(f"OpenMW exited with status {result.returncode}")
    return count, failures


def main():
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
    print(dest, flush=True)
    bad = False
    for locale in dict.fromkeys(args.languages):
        if locale not in LANGUAGES:
            parser.error(f"Invalid language code {locale}")
        for scenario in dict.fromkeys(args.scenario or SCENARIOS):
            name = f"{locale}-{scenario}"
            count, failures = run(dest / name, locale, scenario, args.mod.resolve(), args.timeout)
            print(name, count, "passed", *failures, sep=" ", flush=True)
            bad |= bool(failures)
    return int(bad)


if __name__ == "__main__":
    raise SystemExit(main())
