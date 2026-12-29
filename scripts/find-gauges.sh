#!/bin/bash
# Finds MangoHud, the program that draws the gauges: find-gauges.sh <MANGOHUD_DIR or empty> <folder for a made file>
# Prints the extra Vulkan layer folder, or nothing if MangoHud is installed. Fails if there is no MangoHud.
set -euo pipefail
if [ -n "$1" ]; then
  lib="$(find "$1" -path '*lib32*' -prune -o -name libMangoHud.so -print | head -1)"
  json="$(find "$1" -name 'MangoHud.x86_64.json' | head -1)"
  [ -n "$lib" ] && [ -n "$json" ] || { echo "No MangoHud files in $1" >&2; exit 1; }
  mkdir -p "$2"
  # The packed file points to /usr, so this copy points to the unpacked folder.
  python3 -I - "$json" "$(realpath "$lib")" "$2/MangoHud.x86_64.json" <<'P'
import json, sys
data = json.load(open(sys.argv[1]))
data["layer"]["library_path"] = sys.argv[2]
json.dump(data, open(sys.argv[3], "w"), indent=2)
P
  echo "$2"; exit 0
fi
IFS=: read -ra dirs <<< "${XDG_DATA_HOME:-$HOME/.local/share}:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}:/etc:/usr/share"
for d in "${dirs[@]}"; do
  if compgen -G "$d/vulkan/implicit_layer.d/MangoHud*.json" >/dev/null; then exit 0; fi
done
exit 1
