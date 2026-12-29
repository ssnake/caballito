#!/bin/bash
# Starts GTA VI with Tequila through Proton, with a preset for NVIDIA cards with 8 GB of memory.
# Usage: ./start.sh [--check] [extra Tequila options]
set -euo pipefail
here="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
[ -f "$here/config.env" ] || { echo "Copy config.example.env to config.env and fill in your folders first." >&2; exit 1; }
# Values that are already in the environment win over config.env, so a test can change one of them.
before="$(export -p)"; set -a; . "$here/config.env"; set +a; eval "$before"

# DLSS_MODEL is the easy name for Tequila's own switch. Without it the preset decides.
if [ -n "${DLSS_MODEL:-}" ]; then
  case "$DLSS_MODEL" in E|K|L|M) ;; *) echo "DLSS_MODEL must be E, K, L or M, not '$DLSS_MODEL'." >&2; exit 1 ;; esac
  export LARP_DLSS_PRESET="${LARP_DLSS_PRESET:-$DLSS_MODEL}"
fi

: "${TEQUILA_DIR:?set it in config.env}" "${GAME_EXE:?set it in config.env}" "${PROTON_DIR:?set it in config.env}" "${STEAM_DIR:?set it in config.env}"
DATA_DIR="${DATA_DIR:-$TEQUILA_DIR/data}"; CACHE_DIR="${CACHE_DIR:-$TEQUILA_DIR/cache}"; PREFIX_DIR="${PREFIX_DIR:-$TEQUILA_DIR/prefix}"
LOG_FILE="${LOG_FILE:-$TEQUILA_DIR/logs/play.log}"; PRESET="${PRESET:-steady-30}"

for f in "$TEQUILA_DIR/tequila.exe" "$GAME_EXE" "$PROTON_DIR/proton" "$TEQUILA_DIR/d3dcompiler_47.dll" "$here/presets/$PRESET.env"; do
  [ -f "$f" ] || { echo "Missing file: $f" >&2; exit 1; }
done
for d in "$STEAM_DIR" "${DLSS_DIR:-$TEQUILA_DIR/runtimes/dlss}"; do [ -d "$d" ] || { echo "Missing folder: $d" >&2; exit 1; }; done
if pgrep -f '[t]equila\.exe run' >/dev/null; then echo "Tequila is already running." >&2; exit 1; fi
[ "${1:-}" = --check ] && { echo "All files found. Preset: $PRESET. DLSS model: ${LARP_DLSS_PRESET:-from the preset}"; exit 0; }

wpath() { printf 'Z:%s' "${1//\//\\}"; }
before="$(export -p)"; set -a; . "$here/presets/$PRESET.env"; set +a; eval "$before"
proton="$("$here/scripts/pick-proton.sh" "$PROTON_DIR" "${PROTON_COPY_DIR:-$TEQUILA_DIR/proton-caballito}")"
# Shaders saved with the normal vkd3d-proton do not match the changed one, so each has its own cache.
if [ "$proton" = "$PROTON_DIR" ]; then gl_cache="$CACHE_DIR/gl"; else gl_cache="$CACHE_DIR/gl-ordered"; fi
mkdir -p "$DATA_DIR" "$CACHE_DIR/vkd3d" "$gl_cache" "$PREFIX_DIR" "$(dirname "$LOG_FILE")"

export STEAM_COMPAT_DATA_PATH="$PREFIX_DIR" STEAM_COMPAT_CLIENT_INSTALL_PATH="$STEAM_DIR"
export LARP_DATA_DIR="$(wpath "$DATA_DIR")" LARP_CACHE_DIR="$(wpath "$CACHE_DIR")"
export LARP_DLSS_PATH="$(wpath "${DLSS_DIR:-$TEQUILA_DIR/runtimes/dlss}")" LARP_SHADER_REPLACE="$(wpath "$TEQUILA_DIR/shader-replace")"
export PROTON_FORCE_NVAPI=1 VKD3D_FILTER_DEVICE_NAME=NVIDIA DXVK_FILTER_DEVICE_NAME=NVIDIA
# This Proton helper opens the video driver too, and then takes one of its cache files.
export PROTON_USE_XALIA=0
# Do not add no_descriptor_heap: it hung the RTX 2070 in every test (docs/troubleshooting.md).
export VKD3D_CONFIG="${VKD3D_CONFIG:-pipeline_library_app_cache}" VKD3D_SHADER_CACHE_PATH="$CACHE_DIR/vkd3d"
# Other players found that this driver feature hangs the card in this game.
export VKD3D_DISABLE_EXTENSIONS="${VKD3D_DISABLE_EXTENSIONS:-VK_NV_raw_access_chains}"
# The driver's own cache is too small for this game. Just under 4 GB is the largest size that works.
export __GL_SHADER_DISK_CACHE=1 __GL_SHADER_DISK_CACHE_SKIP_CLEANUP=1
export __GL_SHADER_DISK_CACHE_PATH="$gl_cache" __GL_SHADER_DISK_CACHE_SIZE=4294967295
# Wine's own shader compiler rejects some of the game's shaders, so this asks for Microsoft's.
export WINEDLLOVERRIDES="d3dcompiler_47=n,b"

# Tequila makes settings.ini during the first start, so the game settings go in at the next one.
# This happens once for each version of a preset, so later changes in the game's F10 menu stay.
version="$PRESET $(cksum < "$here/presets/$PRESET.ini" 2>/dev/null || true)"
for ini in "$DATA_DIR"/*/settings.ini; do
  mark="$(dirname "$ini")/caballito-preset"
  if [ "${APPLY_SETTINGS:-1}" != 1 ] || [ ! -f "$ini" ] || [ ! -f "$here/presets/$PRESET.ini" ]; then continue; fi
  if [ "$(cat "$mark" 2>/dev/null || true)" = "$version" ]; then continue; fi
  if python3 "$here/scripts/apply-preset.py" "$PRESET" "$ini" | tail -1; then echo "$version" > "$mark"; else echo "The game settings were not changed." >&2; fi
done

# The gauges show fps, processor, card and memory use on the screen. The game also starts without them.
if [ "${GAUGES:-1}" = 1 ]; then
  if layer="$("$here/scripts/find-gauges.sh" "${MANGOHUD_DIR:-}" "$CACHE_DIR/gauges")"; then
    export MANGOHUD=1 MANGOHUD_CONFIGFILE="${MANGOHUD_CONFIGFILE:-$here/gauges.conf}"
    if [ -n "$layer" ]; then export VK_ADD_IMPLICIT_LAYER_PATH="$layer${VK_ADD_IMPLICIT_LAYER_PATH:+:$VK_ADD_IMPLICIT_LAYER_PATH}"; fi
  else echo "No gauges: install MangoHud to see them, or set GAUGES=0 to hide this message." >&2; fi
else
  unset MANGOHUD; export DISABLE_MANGOHUD=1
fi

"$here/scripts/even-cache.sh" "$gl_cache"
echo "Starting with preset $PRESET and $proton. Log: $LOG_FILE"
cd "$TEQUILA_DIR"
# A controller does not count as activity, so without this the screen goes off while you play.
if [ "${KEEP_SCREEN_ON:-1}" = 1 ]; then setsid "$here/scripts/keep-awake.sh" </dev/null >/dev/null & fi
exec "$proton/proton" run "$TEQUILA_DIR/tequila.exe" run "$(wpath "$GAME_EXE")" --execute --console series-s "$@" >"$LOG_FILE" 2>&1
