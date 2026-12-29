#!/bin/bash
# Makes caballito.zip with the committed files and the two DLL files: make-release.sh <output folder>
set -euo pipefail
repo="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"; out="$(realpath "$1")"; tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
for f in d3d12.dll d3d12core.dll; do [ -f "$repo/vkd3d/dll/$f" ] || { echo "Run vkd3d/build.sh first." >&2; exit 1; }; done
git -C "$repo" archive --prefix=caballito/ HEAD | tar -x -C "$tmp"
mkdir "$tmp/caballito/vkd3d/dll"; cp "$repo"/vkd3d/dll/d3d12.dll "$repo"/vkd3d/dll/d3d12core.dll "$tmp/caballito/vkd3d/dll/"
rm -f "$out/caballito.zip"; (cd "$tmp" && zip -qr "$out/caballito.zip" caballito)
(cd "$out" && sha256sum caballito.zip > caballito.zip.sha256)
