#!/bin/bash
# Prints the Proton folder to use: pick-proton.sh <your Proton folder> <folder for the changed copy>
# With both files in vkd3d/dll it makes a copy of Proton with these files. Your Steam version stays as it is.
set -euo pipefail
dll="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)/vkd3d/dll"; proton="$1"; copy="$2"
if [ ! -f "$dll/d3d12.dll" ] && [ ! -f "$dll/d3d12core.dll" ]; then echo "$proton"; exit 0; fi
for f in d3d12.dll d3d12core.dll; do [ -f "$dll/$f" ] || { echo "vkd3d/dll needs both files, but $f is missing." >&2; exit 1; }; done
want="$(cat "$proton/version"; cd "$dll" && sha256sum d3d12.dll d3d12core.dll)"
if [ "$(cat "$copy/caballito-version" 2>/dev/null || true)" != "$want" ]; then
  # Never replace a folder that this script did not make.
  if [ -e "$copy" ] && [ ! -f "$copy/caballito-version" ]; then echo "$copy exists, but caballito did not make it." >&2; exit 1; fi
  target=files/lib/wine/vkd3d-proton/x86_64-windows
  [ -f "$proton/$target/d3d12core.dll" ] || { echo "$proton has no $target. Use Proton Experimental." >&2; exit 1; }
  echo "Making a copy of Proton with the changed files (about 1.5 GB)..." >&2
  rm -rf "$copy.new"; cp -a --reflink=auto "$proton" "$copy.new"
  for f in d3d12.dll d3d12core.dll; do rm -f "$copy.new/$target/$f"; cp "$dll/$f" "$copy.new/$target/$f"; done
  printf '%s\n' "$want" > "$copy.new/caballito-version"
  rm -rf "$copy"; mv "$copy.new" "$copy"
fi
echo "$copy"
