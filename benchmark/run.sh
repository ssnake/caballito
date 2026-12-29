#!/bin/bash
# Measures one 30-second part of the game's intro and prints the speed.
# Usage: benchmark/run.sh <name> [seconds]    Read benchmark/README.md first.
# Change one value for a test: LARP_UPSCALER_SCALE=0.5 benchmark/run.sh size-50
set -euo pipefail
here="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"; repo="$(dirname "$here")"
name="${1:?name of the test}"; seconds="${2:-30}"; out="$repo/results/$name"; mkdir -p "$out"
[ -n "${DATA_DIR:-}" ] || { echo "Set DATA_DIR to a separate data folder without a story save, so your own saves stay safe." >&2; exit 1; }
[ ! -e "$out/frames.log" ] || { echo "$out already has a result. Choose another name." >&2; exit 1; }
: "${DISPLAY:=:0}"; export DISPLAY
wpath() { printf 'Z:%s' "${1//\//\\}"; }
running() { pgrep -f '[t]equila\.exe run' >/dev/null; }
window() { xwininfo -root -tree | awk '/Americas \|/{print $1; exit}'; }
finish() { [ -z "${smi:-}" ] || kill "$smi" 2>/dev/null || true; [ -z "${game:-}" ] || "$here/stop.sh"; }

python3 -I "$here/other-load.py" wait 12 900 || echo "Other programs are busy, so this result may be too low."
echo '# keys' > "$out/keys.txt"
# Gauges are off, so they cannot change the result.
export GAUGES="${BENCH_GAUGES:-0}"
export LARP_INPUT_SCRIPT="$(wpath "$out/keys.txt")" LARP_LOG=info NO_COLOR=1 LARP_LOG_FILE="$(wpath "$out/frames.log")" LOG_FILE="$out/proton.log"
"$repo/start.sh" --check
began=$(date +%s); trap finish EXIT; setsid "$repo/start.sh" </dev/null & game=$!

# The first start prepares about 100,000 shader programs and may take half an hour.
until grep -aq 'startup queue drained' "$out/frames.log" 2>/dev/null; do
  sleep 1; age=$(( $(date +%s) - began ))
  [ $age -lt 15 ] || running || { echo "The game closed after $age s. See $out/proton.log" >&2; exit 1; }
  [ $age -lt "${START_LIMIT:-2400}" ] || { echo "Not ready after $age s." >&2; exit 1; }
done
echo "Ready after $(( $(date +%s) - began )) s"
sleep 3; echo '+1s press A 200' >> "$out/keys.txt"
for i in $(seq 61); do
  running || { echo "The game closed." >&2; exit 1; }
  draws=$(grep -aoE '[0-9]+ draws/frame' "$out/frames.log" | tail -1 | cut -d' ' -f1 || true)
  [ "${draws:-0}" -gt 600 ] && break
  [ "$i" -le 60 ] || { echo "The intro did not start." >&2; exit 1; }; sleep 1
done
sleep 9
nvidia-smi --query-gpu=memory.used,utilization.gpu,power.draw,temperature.gpu --format=csv,noheader,nounits -lms 1000 > "$out/card.csv" & smi=$!
python3 -I "$here/other-load.py" watch $((seconds - 3)) & load=$!
from=$(date -u +%FT%T.%3N)
if [ "${RECORD:-1}" = 1 ]; then
  ffmpeg -hide_banner -loglevel error -nostdin -y -f x11grab -draw_mouse 0 -framerate 30 -window_id "$(window)" -i "$DISPLAY" \
    -t "$seconds" -c:v libx264 -preset ultrafast -crf 23 -pix_fmt yuv420p "$out/clip.mp4"
else sleep "$seconds"; fi
to=$(date -u +%FT%T.%3N); wait $load || true
python3 -I "$here/stats.py" "$out" "$from" "$to" | tee "$out/summary.txt"
