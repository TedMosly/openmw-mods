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

## Install the checks

Install Git, Bash, coreutils, LuaJIT and [mise](https://mise.jdx.dev/). Review `mise.toml`
and run these commands once per clone from the repository root.

```sh
mise trust
mise install
mise run setup
```

Setup installs locked Python dependencies and registers prek for this repository.
Git must be able to find mise. The hooks use local executables and never run tests,
build archives, download dependencies or rewrite staged files.

- **Pre-commit and pre-push** check branch names, file integrity, dependency lock,
  Python with Ruff and ty, Lua with StyLua and Selene, shell scripts with ShellCheck
  and workflows with jactionlint. The hooks check changed Lua and shell files.
  Python checks scan the project so changes across modules are caught.
- **Commit-msg** uses committed to enforce [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/).
  Use an imperative subject of at most 72 characters without a trailing period.
  Leave a blank line before the body and wrap it at 100 characters.
  For example, `fix(wayfinder): keep the journal selection after scrolling`.
- **Branches** use `type/kebab-case`, for example `fix/journal-scroll` or
  `test/wayfinder-language-e2e`. Use the same types as commit messages in
  [committed.toml](committed.toml). The default branch and Dependabot's GitHub
  Actions branches are exempt. Push checks the destination branch.

## Run checks manually

```sh
mise run lint
mise run test
mise run check
```

`lint` checks all tracked sources. `test` runs the Python and Lua suites and data checks.
`check` runs both and builds and verifies a temporary player archive. CI also checks
the PR head commit. After a tool or dependency update, rerun `mise install` and `mise run setup`.

Ruff enables ALL with two docstring conflicts resolved and trailing commas handled
by the formatter. `tools/ruff-baseline.txt` tracks pre-existing findings by file, rule,
message and source fingerprint. New occurrences fail, even in an existing file.
After resolving findings, run `mise run prune` and stage the smaller baseline.
Use `mise exec -- ruff check` to see the full backlog. ty treats all rules as errors.
Selene denies all Lua 5.1 lints. Local comments mark the existing complexity
exceptions. Generated world tables and golden fixtures skip Lua formatting and linting.
LuaJIT parses every tracked Lua file in the test run.

Manual lint and CI also run `mise run lua-check`. LuaLS checks Wayfinder runtime
modules in LuaJIT mode, with the mod directory as the module root. Warnings and
errors fail the check. The generated world and rule directories are validated
separately by the data checks.

The **Validate** job runs shared suites once. A suite that uses `H.locale`, `H.dataPrefix`
or `WF_LOCALE` runs for each full world. Test translation overlays with a dedicated suite
using the fallback data, as in [test_italian.lua](wayfinder/tests/test_italian.lua).
See [Wayfinder development](wayfinder/docs/DEVELOPMENT.md) for rebuilding data and running OpenMW.

## Translate Wayfinder

1. Copy [en.yaml](wayfinder/mod/l10n/Wayfinder/en.yaml) to a new file named for your locale.
   Remove the shared language names from your copy and add your language’s own name once in
   `en.yaml`. Keep the other keys, double quotes and placeholders such as `{count}`.
2. Run `uv run wayfinder/tools/check_strings.py`. The settings, spells, HUD and journal read
   the YAML files directly.
3. Add the native data or declare a translation fallback in the locale metadata. Run
   `uv run tools/write_locales.py` from `wayfinder/` to update both language selectors.
   Add a detection test and follow the [localization contract](wayfinder/docs/DATA_CONTRACT.md).
4. Check the settings and journal in OpenMW for clipped labels, missing glyphs and wrong substitutions.
   If you cannot test in game, mention that in the PR.
