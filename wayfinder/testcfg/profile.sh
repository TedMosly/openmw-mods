#!/bin/sh
# Sourced by run.sh and capture.sh. Each edition has its own Lua storage.
case "${WF_LANG:-en}" in
  en) CFG="$DIR" ;;
  de|fr|ru|ru_bad) CFG="$DIR/cfg_$WF_LANG" ;;
  *) echo "Unknown WF_LANG=$WF_LANG" >&2; exit 2 ;;
esac
[ -f "$CFG/openmw.cfg" ] || { echo "Missing $CFG/openmw.cfg" >&2; exit 2; }
