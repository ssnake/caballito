#!/bin/bash
# Builds the two changed vkd3d-proton files and puts them into vkd3d/dll. Needs Docker and git.
set -euo pipefail
here="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
# The same version that Proton Experimental used on 2026-12-29.
commit=f5210c14b390d2d8000f5d234a3e4d97b3e6d415
src="$here/build/vkd3d-proton"
if [ ! -d "$src/.git" ]; then git clone https://github.com/HansKristian-Work/vkd3d-proton.git "$src"; fi
git -C "$src" checkout --quiet --force "$commit"
git -C "$src" clean -qfdx
git -C "$src" submodule update --init --recursive
git -C "$src" apply "$here/sampler-order.patch"
docker build -t caballito-vkd3d - < "$here/Dockerfile"
docker run --rm -u "$(id -u):$(id -g)" -e HOME=/tmp -v "$src:/src" -w /src caballito-vkd3d \
  bash -c 'meson setup --cross-file build-win64.txt --buildtype release --strip out && ninja -C out'
mkdir -p "$here/dll"
cp "$src/out/libs/d3d12/d3d12.dll" "$src/out/libs/d3d12core/d3d12core.dll" "$here/dll/"
(cd "$here/dll" && sha256sum d3d12.dll d3d12core.dll)
