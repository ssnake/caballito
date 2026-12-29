#!/bin/bash
# Keeps the screen on until the game closes. start.sh runs this in the background.
# Desktops count only the keyboard and mouse as activity, so the screen goes off while you play with a controller.
set -euo pipefail
running() { pgrep -f '[t]equila\.exe run' >/dev/null; }
if [ "${1:-}" = --watch ]; then
  # Proton's starter can end before the game does, so this looks for the game itself.
  for _ in $(seq 60); do running && break; sleep 1; done
  while running || { sleep 2; running; }; do sleep 3; done
  exit 0
fi
me="$(readlink -f "$0")"; why="Playing GTA VI"
try() { "$@" true >/dev/null 2>&1; }
gnome=(gnome-session-inhibit --app-id caballito --reason "$why" --inhibit idle)
kde=(kde-inhibit --power --screenSaver)
other=(systemd-inhibit --what=idle --who=caballito "--why=$why")
case "${XDG_CURRENT_DESKTOP:-}" in
  *KDE*) if try "${kde[@]}"; then exec "${kde[@]}" "$me" --watch; fi ;;
  *) if try "${gnome[@]}"; then exec "${gnome[@]}" "$me" --watch; fi ;;
esac
if try "${other[@]}"; then exec "${other[@]}" "$me" --watch; fi
echo "Could not keep the screen on. It may go off while you play with a controller." >&2
