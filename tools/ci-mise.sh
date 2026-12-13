#!/usr/bin/env bash
# Bootstrap the pinned Linux x64 toolchain on GitHub's Ubuntu runners.
set -euo pipefail

version=v2026.12.7
sha256=76af7c63ab8c198f9a3e071839b6b3d1b68697d39e99b9af7d3b3c103abefc1d
bin=$(mktemp -d "${RUNNER_TEMP:?}/mise-XXXXXXXX")
curl --fail --silent --show-error --location --retry 3 \
  "https://github.com/jdx/mise/releases/download/$version/mise-$version-linux-x64" -o "$bin/mise"
printf '%s  %s\n' "$sha256" "$bin/mise" | sha256sum --check
chmod +x "$bin/mise"
export PATH="$bin:$PATH"
mise trust mise.toml
mise install
echo "$bin" >> "${GITHUB_PATH:?}"
