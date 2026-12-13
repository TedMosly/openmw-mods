#!/usr/bin/env bash
# Build one validated release bundle in a new directory. CI uses --smoke without a changelog entry.
set -euo pipefail
cd "$(dirname "$0")/.."
tag=${1:?expected mod-vX.Y.Z}
number='(0|[1-9][0-9]*)'
if ! [[ $tag =~ ^[a-z][a-z0-9_-]*-v$number\.$number\.$number$ ]]; then
  echo "Invalid release tag: $tag" >&2
  exit 1
fi
mod=${tag%-v*}
version=${tag##*-v}
test -f "$mod/mod/$mod.omwscripts"
mkdir -p dist
bundle=$(mktemp -d dist/.bundle-XXXXXXXX)
trap 'rm -rf "$bundle"' EXIT
if [[ ${2:-} != --smoke ]]; then
  ./tools/changelog.sh "$mod" "$version" > "$bundle/notes.md"
  grep -q '[^[:space:]]' "$bundle/notes.md" || { echo "No changelog notes for $tag" >&2; exit 1; }
fi

PACKAGE_DIR="$bundle" ./tools/package.sh "$mod" "$version"
pushd "$bundle" >/dev/null
archive="$mod-$version.zip"
python3 - "$archive" "${mod^}" "$mod" <<'PY'
import sys
from zipfile import ZipFile

archive, title, mod = sys.argv[1:]
with ZipFile(archive) as z:
    corrupt = z.testzip()
    if corrupt:
        sys.exit(f"Corrupt ZIP member: {corrupt}")
    files = set(z.namelist())
    for path in files:
        if not path.startswith(title + "/") or ".." in path.split("/") or path.lower().endswith((".esm", ".bsa")):
            sys.exit(f"Unexpected ZIP member: {path}")
    for name in ("README.md", "LICENSE.txt", "CHANGELOG.md", mod + ".omwscripts"):
        if not z.read(f"{title}/{name}").strip():
            sys.exit(f"Empty file: {name}")
    for line in z.read(f"{title}/{mod}.omwscripts").decode().splitlines():
        if line.strip() and not line.lstrip().startswith("#"):
            script = line.split(":", 1)[1].strip()
            if f"{title}/{script}" not in files:
                sys.exit(f"Missing script: {script}")
PY
sha256sum "$archive" > SHA256SUMS.txt
sha256sum -c SHA256SUMS.txt
popd >/dev/null
if [[ ${2:-} != --smoke ]]; then
  mv -T --no-clobber "$bundle" "dist/$tag"
  if [[ -d $bundle ]]; then
    echo "Refusing to replace dist/$tag" >&2
    exit 1
  fi
  echo "Ready in dist/$tag"
fi
