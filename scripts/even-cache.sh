#!/bin/bash
# Gives every NVIDIA cache file the content of the fullest one: even-cache.sh <cache folder>
# Every program that uses the video driver locks its own cache file. Proton starts a few helpers
# next to the game, so the game may get an almost empty file and prepare all shaders again.
# Run it only while the game is closed. start.sh does this for you.
set -euo pipefail
best="$(find "$1" -name '*.toc' -printf '%s %p\n' | sort -rn | sed -n '1s/^[0-9]* //p')"
[ -n "$best" ] || exit 0
dir="$(dirname "$best")"; best="${best%.toc}"
for toc in "$dir"/*.toc; do
  file="${toc%.toc}"
  [ "$file" = "$best" ] && continue
  cmp -s "$best.toc" "$toc" && [ "$(stat -c %s "$best.bin")" = "$(stat -c %s "$file.bin")" ] && continue
  cp "$best.bin" "$file.bin.new"; cp "$best.toc" "$file.toc.new"
  mv "$file.bin.new" "$file.bin"; mv "$file.toc.new" "$file.toc"
done
