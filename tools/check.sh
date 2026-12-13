#!/usr/bin/env bash
# Run the same checks locally, on a PR and on the tagged release commit.
set -euo pipefail
cd "$(dirname "$0")/.."

git ls-files -z '*.py' | xargs -0 python3 -m py_compile
git ls-files -z '*.sh' | xargs -0 shellcheck --severity=warning
git ls-files -z '*.lua' | luajit -e '
  for file in io.read("*a"):gmatch("[^%z]+") do assert(loadfile(file)) end
'
python3 wayfinder/assets/gen_strings.py --check

cd wayfinder
python3 -m unittest discover -s tests -p "test_*.py"
luajit tools/check_quests.lua
luajit - mod/l10n/Wayfinder/*.yaml <<'LUA'
package.path = './mod/?.lua;' .. package.path
local tables = require('scripts.wayfinder.logic.i18n').tables
local found = {}
for _, path in ipairs(arg) do
  local lang = path:match('/([^/]+)%.yaml$')
  assert(tables[lang], 'Register UI language in i18n.lua: ' .. lang)
  found[lang] = true
end
for lang in pairs(tables) do assert(found[lang], 'Missing UI file for ' .. lang) end
LUA

# Generated worlds need data-dependent tests. Translation overlays share their source world.
worlds=$(luajit - <<'LUA'
local root = 'mod/scripts/wayfinder/data/'
for _, lang in ipairs(dofile(root .. 'locales.lua').available) do
  if not dofile(root .. lang .. '/meta.lua').fallback then print(lang) end
end
LUA
)
mapfile -t locales <<< "$worlds"
test -n "$worlds"
for suite in tests/test_*.lua; do
  targets=("${locales[0]}")
  if grep -Eq 'H\.(dataPrefix|locale)|WF_LOCALE' "$suite"; then
    targets=("${locales[@]}")
  fi
  for locale in "${targets[@]}"; do
    echo "[$locale] $suite"
    if ! output=$(WF_LOCALE="$locale" luajit "$suite" 2>&1); then
      echo "$output" >&2
      exit 1
    fi
    if [[ ${output##*$'\n'} != *" 0 failed" ]]; then
      echo "Missing passing test summary or unexpected skip: $output" >&2
      exit 1
    fi
  done
done
