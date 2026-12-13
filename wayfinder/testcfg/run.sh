#!/bin/sh
# Bounded in-engine smoke run that never touches ~/.config/openmw or ~/.local/share/openmw.
# usage: [WF_LANG=en|de|fr|ru|ru_bad] testcfg/run.sh [seconds] [extra openmw args...]
#   en     (default) English data, encoding=win1252                         -> config dir testcfg/
#   de,fr German and French masters, win1252                             -> config dir testcfg/cfg_<language>/
#   ru     Russian data (RU/Data Files after the English ones), win1251     -> config dir testcfg/cfg_ru/
#   ru_bad Russian data but encoding=win1252 (the user's own cfg): mojibake -> config dir testcfg/cfg_ru_bad/
DIR="$(cd "$(dirname "$0")" && pwd)"
SECS="${1:-60}"; [ $# -gt 0 ] && shift
. "$DIR/profile.sh"
START="Seyda Neen"
[ "${WF_LANG:-en}" = fr ] && START="Seyda Nihyn"
rm -f "$DIR/user/openmw.log" "$CFG/openmw.log"
timeout "$SECS" openmw --replace=config --config="$CFG" --user-data="$DIR/user" \
  --skip-menu --start "${WF_START:-$START}" --no-grab "$@" > "$DIR/stdout.log" 2>&1
echo "exit=$?"
