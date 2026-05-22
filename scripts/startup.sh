#!/usr/bin/env bash
set -euo pipefail

LOG="$HOME/hypr-os-custom/logs/shell.log"
mkdir -p "$(dirname "$LOG")"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" >>"$LOG"
}

log "=== startup ==="
log "Starting swww..."
swww init 2>>"$LOG" || true
sleep 0.5

# restore wallpaper
if [ -f "$HOME/hypr-os-custom/state/last_wallpaper" ]; then
    WP=$(cat "$HOME/hypr-os-custom/state/last_wallpaper")
    [ -f "$WP" ] && swww img "$WP" --transition-type wipe 2>>"$LOG" || true
fi

log "Starting AGS..."
ags 2>>"$LOG" &
sleep 1

log "Starting swaync..."
swaync 2>>"$LOG" &
sleep 0.5

log "Starting hypridle..."
hypridle 2>>"$LOG" &
sleep 0.5

log "Starting daemons..."
for daemon in logic.py mode_daemon.py clipboard_daemon.py activity_indicator.py auto_brightness.py; do
    python3 "$HOME/hypr-os-custom/daemons/$daemon" 2>>"$LOG" &
    log "  started $daemon"
done

log "=== startup complete ==="
