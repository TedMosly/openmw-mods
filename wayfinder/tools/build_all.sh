#!/usr/bin/env bash
# Builds EVERY language the user's openmw.cfg load order can provide, side by side, so one installed copy of the mod works with
# the English game and with a localisation without rebuilding (the runtime picks the locale at start-up):
#   mod/scripts/wayfinder/data/<locale>/{quests_index,names,world,locations,meta}.lua + quests/*.lua + locations_N.lua
#   mod/scripts/wayfinder/data/locales.lua   { default, available, interface, sources }
# English comes from the base data dir(s) holding English ESMs; every other localisation (ru = win1251 data) from its own data dir.
# Per locale: extract (build/raw_<locale>, English reference build/raw_en) -> locale_map -> build_quests -> validate -> make_review
# -> build_world -> luajit load check; finally the Lua suites once per locale (env WF_LOCALE=<locale>) and a summary.
#
# Usage: tools/build_all.sh [--extract] [--only <locale>] [--cfg FILE]
#   (no option)    reuse the existing extracts build/raw_<locale>, rebuild all locales
#   --extract      re-read the game data of all locales (slow, ~40 s)
#   --only LOCALE  build one locale (en, de, fr, ru)
#   --cfg FILE     another openmw.cfg (default ~/.config/openmw/openmw.cfg)
set -uo pipefail
cd "$(dirname "$0")/.."
extract=0; only=""; cfg=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --extract) extract=1 ;;
    --only) only="$2"; shift ;;
    --cfg) cfg=(--cfg "$(realpath "$2")"); shift ;;
    *) echo "unknown option $1" >&2; exit 2 ;;
  esac
  shift
done
set -e
mapfile -t found < <(cd tools && uv run python extract.py "${cfg[@]}" --list)
(( ${#found[@]} )) || { echo "No locales found in load order" >&2; exit 1; }
echo "== locales found in the load order: ${found[*]}"
if [[ -n "$only" ]]; then
  [[ " ${found[*]} " == *" $only "* ]] || { echo "locale $only not found" >&2; exit 2; }
  todo=("$only")
else
  todo=("${found[@]}")
fi
need=0
for l in "${todo[@]}" en; do [[ -f build/raw_$l/manifest.json ]] || need=1; done
if [[ $extract == 1 || $need == 1 ]]; then
  (cd tools && uv run python extract.py "${cfg[@]}" --all ${only:+--only "$only"})
fi
declare -A summary
rc=0
for l in "${todo[@]}"; do
  export WF_LOCALE="$l"
  mkdir -p "build/reports/$l"
  log="build/reports/$l/build.log"
  echo "Building $l (see $log)"
  {
    uv run python -c "
import json
m = json.load(open('build/raw_$l/manifest.json'))
print('== building locale=%s encoding=%s from:' % (m['locale'], m['encoding']))
for f in m['load_order']: print('   ', m['files'][f]['path'], '(%s)' % m['files'][f]['encoding'])
print('    translation files:', ', '.join(m.get('cel_files', {})) or 'none')
"
    uv run tools/locale_map.py > /dev/null
    uv run tools/build_quests.py
    uv run tools/validate_quests.py
    (cd tools && uv run python build_world.py)
    (cd tools && uv run python build_places.py)
  } >"$log" 2>&1
  rg "^== |^places: |locale=|localisation:|PROBLEM|Traceback|Error|oracle agreement|luajit load test" "$log" || true
done
unset WF_LOCALE
uv run python tools/write_locales.py
luajit tools/check_quests.lua || rc=1
for l in "${todo[@]}"; do
  fail=0; res=""
  for t in tests/test_*.lua; do
    if ! out=$(WF_LOCALE="$l" luajit "$t" 2>&1); then
      echo "$out" >&2
      fail=$((fail+1))
      continue
    fi
    out=${out##*$'\n'}
    case "$out" in *" 0 failed"*) ;; *) fail=$((fail+1)); res+=$'\n      '"$t: $out" ;; esac
  done
  summary[$l]="lua suites: $fail failing$res"
  [[ $fail == 0 ]] || rc=1
done
echo
echo "================ per-locale summary ================"
for l in "${todo[@]}"; do
  echo "[$l] $(rg -o 'locale=\w+ encoding=\w+' "build/reports/$l/build.log" | head -1)"
  rg "oracle agreement|luajit load test|^localisation:|^rows" "build/reports/$l/build.log" | sed 's/^/    /' | cut -c1-170
  echo "    ${summary[$l]}"
  du -sh "mod/scripts/wayfinder/data/$l" | sed 's/^/    size: /'
done
exit $rc
