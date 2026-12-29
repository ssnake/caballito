#!/bin/bash
# Asks the game to close, and waits until it is gone.
set -euo pipefail
repo="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"
before="$(export -p)"; . "$repo/config.env"; eval "$before"
export STEAM_COMPAT_CLIENT_INSTALL_PATH="$STEAM_DIR" STEAM_COMPAT_DATA_PATH="${PREFIX_DIR:-$TEQUILA_DIR/prefix}"
proton="$("$repo/scripts/pick-proton.sh" "$PROTON_DIR" "${PROTON_COPY_DIR:-$TEQUILA_DIR/proton-caballito}")"
timeout 40 "$proton/proton" runinprefix taskkill /IM tequila.exe >/dev/null 2>&1 || true
for _ in $(seq 50); do pgrep -f '[t]equila\.exe run' >/dev/null || { echo "Closed"; exit 0; }; sleep 1; done
echo "The game did not close." >&2; exit 1
