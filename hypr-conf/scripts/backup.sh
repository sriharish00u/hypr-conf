#!/usr/bin/env bash
set -euo pipefail

BACKUP_DIR="$HOME/hypr-os-custom-backup"
TIMESTAMP=$(date '+%Y%m%d_%H%M%S')
BACKUP_PATH="$BACKUP_DIR/backup_$TIMESTAMP"

mkdir -p "$BACKUP_PATH"

rsync -avh --progress \
    "$HOME/hypr-os-custom/configs/" \
    "$HOME/hypr-os-custom/scripts/" \
    "$HOME/hypr-os-custom/daemons/" \
    "$HOME/hypr-os-custom/themes/" \
    "$BACKUP_PATH/" 2>&1 | tail -5

notify-send "Backup" "Saved to $BACKUP_PATH"
echo "$BACKUP_PATH"
