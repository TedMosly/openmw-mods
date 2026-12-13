# Contributing to OpenMW Mods

[Report a problem, suggest a feature or propose a translation](https://github.com/volcmen/openmw-mods/issues/new/choose).
For larger changes, open an issue first so we can agree on scope. Please follow our
[code of conduct](CODE_OF_CONDUCT.md) and [report security issues privately](SECURITY.md).

## Reproduce a bug

Include the mod edition and version, OpenMW version, platform, game language and UI language.
For Wayfinder routes, include the quest ID or title, journal stage, starting cell and destination.
Mention Tamriel Rebuilt, TR_Factions and any other relevant plugins. Remove personal paths from logs.
Keep game assets, raw plugin extracts, saves and machine-specific configs out of the repository.

## Submit a patch

1. Fork the repository and branch from the latest `main`.
2. Keep the patch focused. Add a regression test under `wayfinder/tests/` for changed logic.
3. Run the checks below from the repository root. The committed data is sufficient.
4. Open a pull request against `main`. Describe the player-visible change, the checks you ran
   and any in-game testing that remains. Resolve conversations and update the branch before merging.

On Ubuntu, install Git, Bash, Python 3.10+, LuaJIT, ShellCheck and coreutils. Then run

```sh
./tools/check.sh
./tools/prepare-release.sh wayfinder-v0.0.0 --smoke
```

The **Validate** job runs shared suites once. A suite that uses `H.locale`, `H.dataPrefix`
or `WF_LOCALE` runs for each full world. Test translation overlays with a dedicated suite
using the fallback data, as in [test_italian.lua](wayfinder/tests/test_italian.lua).
See [Wayfinder development](wayfinder/docs/DEVELOPMENT.md) for rebuilding data and running OpenMW.

## Translate Wayfinder

1. Start with [en.yaml](wayfinder/mod/l10n/Wayfinder/en.yaml). Edit or add a file alongside it
   using the locale code. Keep the keys, double quotes and placeholders such as `{count}`.
2. Run `python3 wayfinder/assets/gen_strings.py` and include the generated Lua strings.
3. Add the native data or declare a translation fallback in the locale metadata. Run
   `uv run tools/write_locales.py` from `wayfinder/` to update both language selectors.
   Add a detection test and follow the [localization contract](wayfinder/docs/DATA_CONTRACT.md).
4. Check the settings and journal in OpenMW for clipped labels, missing glyphs and wrong substitutions.
   If you cannot test in game, mention that in the PR.
