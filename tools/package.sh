#!/usr/bin/env bash
# Build the player-facing archive of one mod: dist/<mod>-<version>.zip
# Layout inside the zip: <Title>/ = the mod's data directory (point OpenMW's data= at it), plus README, CHANGELOG, LICENSE.
# usage: tools/package.sh <mod> <version>
set -euo pipefail
cd "$(dirname "$0")/.."
mod="${1:?mod dir, e.g. wayfinder}"; ver="${2:?version, e.g. 1.0.0}"
[[ -d "$mod/mod" ]] || { echo "no $mod/mod" >&2; exit 1; }
title="$(tr '[:lower:]' '[:upper:]' <<<"${mod:0:1}")${mod:1}"
stage="$(mktemp -d)"; trap 'rm -rf "$stage"' EXIT
mkdir -p "$stage/$title" "${PACKAGE_DIR:-dist}"
cp -R "$mod/mod/." "$stage/$title/"
cp LICENSE "$stage/$title/LICENSE.txt"
for f in README.md README.ru.md CHANGELOG.md; do [[ -f "$mod/$f" ]] && cp "$mod/$f" "$stage/$title/"; done
if [[ "$mod" == wayfinder ]]; then
  python3 tools/wayfinder_readme.py "$stage/$title" "$ver" Base
fi
find "$stage" -name '__pycache__' -prune -exec rm -rf {} +
out="$PWD/${PACKAGE_DIR:-dist}/$mod-$ver.zip"
rm -f "$out"
python3 -c 'import shutil,sys; shutil.make_archive(sys.argv[1][:-4], "zip", sys.argv[2], sys.argv[3])' "$out" "$stage" "$title"
echo "$out ($(du -h "$out" | cut -f1))"
