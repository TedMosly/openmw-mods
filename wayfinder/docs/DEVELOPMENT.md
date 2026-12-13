# Development

Wayfinder has two halves:

- **`tools/`** — Python generators that read the game's ESM files (the load order in your `openmw.cfg`) and write the Lua data
  modules in `mod/scripts/wayfinder/data/<locale>/`. Raw extracts go to `build/` (git-ignored; never commit game data).
- **`mod/`** — the OpenMW data directory players install: `wayfinder.omwscripts`, scripts, textures, l10n.
  `scripts/wayfinder/logic/` is pure Lua 5.1 with no `openmw.*` requires, so it runs under LuaJIT in the tests.

The interface between them is [`DATA_CONTRACT.md`](DATA_CONTRACT.md) — change it first when the data shape changes.

## Requirements

- [uv](https://docs.astral.sh/uv/) (Python dependencies are declared inline in each script)
- LuaJIT 2.1
- The game files, set up in `openmw.cfg` (`data=` / `content=` lines). Every localisation found in the load order is built.

## Rebuild the data

```sh
tools/build_all.sh              # all locales, reusing build/raw_<locale>
tools/build_all.sh --extract    # re-read the game files first (~40 s)
tools/build_all.sh --only ru    # one locale (English is always extracted as the reference)
tools/build_all.sh --cfg FILE   # another openmw.cfg
```

The script extracts, builds quests, validates, builds the world graph, places and quest starts, loads every module with LuaJIT
and runs the test suites per locale. Reports land in `build/reports/<locale>/`.

Hand-written corrections live in `overrides/` (YAML): `quests.yaml` and `quests.d/` for objectives, `world.yaml` for the route
graph, `hints_<locale>.yaml` for custom text and `locale_manual_<locale>.yaml` for exceptional mappings.

To rebuild German and French together, pass an **extraction-only** config to `tools/build_all.sh --extract --cfg FILE`.
List the English, German and French `Data Files` directories on separate `data=` lines, followed by one `content=`
line each for Morrowind.esm, Tribunal.esm and Bloodmoon.esm in that order. The extractor groups the files by
language. A playing profile should enable just one translation. The Base build does not require Tamriel Rebuilt.
Review each locale report for missing translations and ambiguous choices before committing the generated Lua.

To build data for a load order with quest mods, point `--cfg` at that `openmw.cfg`. Quests from mods get automatic objectives
only; expect rough edges.

## Tests

From the repository root, run `./tools/check.sh` and
`./tools/prepare-release.sh wayfinder-v0.0.0 --smoke`.
See the [contribution guide](../../CONTRIBUTING.md) for prerequisites and language coverage.
CI runs on pushes to main and pull requests. PRs limited to top-level Markdown and issue
forms take a fast path through the same required job.

## In-engine smoke runs

`testcfg/run.sh` starts OpenMW with a separate config and user-data dir (it never touches your own config or saves).
`testcfg/capture.sh` runs a scripted scenario on a private Xwayland display and saves screenshots. The configs themselves
(`testcfg/openmw.cfg`, `testcfg/cfg_<locale>/openmw.cfg`) hold local paths and are not committed — create them with your own `data=` lines plus
`data=".../wayfinder/mod"`, `data=".../wayfinder/testcfg/data"` and `content=wayfinder_test.omwscripts`.

For non-keyboard tests, use a fresh test profile and set `testcfg/data/scripts/wayfinder/debug_on.lua` to
`return require('scripts.wayfinder.dbg_s')`. Run `WF_LANG=fr sh testcfg/run.sh 30` (or use `de`, `ru` or `en`) and check the log for `scenario S complete`,
no `FAIL:` lines and no script errors. For manual clicks, use `scripts.wayfinder.dbg_seed` instead to start two quests.
Restore `return nil` after testing.

## Release

Update the Wayfinder changelog and both root README tables, commit the changes to
`main` and verify CI. Before tagging, run the following from the repository root
with the intended stable version in place of the example.

```sh
tag=wayfinder-v2.1.0
./tools/prepare-release.sh "$tag"
```

Inspect the ZIP, release notes and SHA256SUMS.txt in `dist/$tag/`. The script
refuses to overwrite an existing bundle. Release tags are protected against
changes and deletion. Once the commit and version are final, the owner can run

```sh
git tag "$tag" && git push origin "refs/tags/$tag"
```

GitHub Actions checks that the tagged commit belongs to main, tests that commit
and publishes the verified base ZIP with its checksum and changelog notes.
Add any separately tested TR editions and media to the release, updating the
checksum list to cover the additional archives. Upload the corresponding files
to Nexus Mods separately and verify the public downloads on both sites.
