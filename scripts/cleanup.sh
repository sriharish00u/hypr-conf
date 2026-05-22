#!/usr/bin/env bash
set -euo pipefail

LOG="$HOME/hypr-os-custom/logs/update.log"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Running cleanup..." >>"$LOG"

# Pacman cache cleanup (keep last 2 versions)
sudo paccache -rk2 2>>"$LOG" || true

# Remove orphaned packages
ORPHANS=$(pacman -Qtdq 2>/dev/null || true)
if [ -n "$ORPHANS" ]; then
    sudo pacman -Rns $ORPHANS --noconfirm 2>>"$LOG" || true
fi

# Clean temp files
sudo rm -rf /tmp/* 2>/dev/null || true

# Journal cleanup
sudo journalctl --vacuum-time=7d 2>>"$LOG" || true

# Clear clipboard history
cliphist wipe 2>/dev/null || true

notify-send "Cleanup" "System cleaned: cache, orphans, tmp, journal"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Cleanup complete" >>"$LOG"
