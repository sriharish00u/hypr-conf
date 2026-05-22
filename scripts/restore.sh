#!/usr/bin/env bash
set -euo pipefail

BACKUP_DIR="$HOME/hypr-os-custom-backup"

if [ ! -d "$BACKUP_DIR" ]; then
    notify-send "Restore" "No backup directory found at $BACKUP_DIR" -u critical
    exit 1
fi

echo "Available backups:"
ls -1 "$BACKUP_DIR"

read -rp "Enter backup name to restore (or full path): " CHOICE

if [ -d "$BACKUP_DIR/$CHOICE" ]; then
    RESTORE_PATH="$BACKUP_DIR/$CHOICE"
elif [ -d "$CHOICE" ]; then
    RESTORE_PATH="$CHOICE"
else
    notify-send "Restore" "Backup not found" -u critical
    exit 1
fi

read -rp "Restore configs/ scripts/ daemons/ themes/ from $RESTORE_PATH? [y/N] " CONFIRM
if [ "$CONFIRM" != "y" ] && [ "$CONFIRM" != "Y" ]; then
    echo "Cancelled."
    exit 0
fi

rsync -avh --progress "$RESTORE_PATH/" "$HOME/hypr-os-custom/"
notify-send "Restore" "Complete from $RESTORE_PATH"
