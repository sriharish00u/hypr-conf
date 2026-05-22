#!/usr/bin/env bash
set -euo pipefail

LOG="$HOME/hypr-os-custom/logs/update.log"
mkdir -p "$(dirname "$LOG")"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Checking updates..." >>"$LOG"

if sudo pacman -Sy 2>>"$LOG"; then
    UPDATES=$(checkupdates 2>/dev/null | wc -l || echo 0)
    notify-send "Update Check" "$UPDATES package(s) available" -i software-update-available
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $UPDATES available" >>"$LOG"
else
    notify-send "Update Check" "Failed to sync repositories" -u critical
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] FAILED" >>"$LOG"
fi
