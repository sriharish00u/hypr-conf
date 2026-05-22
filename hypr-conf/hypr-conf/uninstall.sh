#!/usr/bin/env bash
set -euo pipefail

HYPR_OS_DIR="$HOME/hypr-os-custom"
BACKUP_DIR="$HOME/hypr-os-custom-backup/backup_$(date '+%Y%m%d_%H%M%S')"

echo "=== hypr-os-custom Uninstall ==="
echo "This will remove symlinks and disable services."
echo "Your existing configs (backed up by symlinks.sh during install) are preserved."
read -rp "Continue? [y/N] " CONFIRM
[ "$CONFIRM" != "y" ] && [ "$CONFIRM" != "Y" ] && echo "Cancelled." && exit 0

# Backup current state
mkdir -p "$BACKUP_DIR"
cp -r "$HYPR_OS_DIR/configs" "$BACKUP_DIR/" 2>/dev/null || true
cp -r "$HYPR_OS_DIR/scripts" "$BACKUP_DIR/" 2>/dev/null || true

# Remove symlinks
echo "Removing symlinks..."
for dir in "$HYPR_OS_DIR/configs/"*/; do
    name=$(basename "$dir")
    target="$HOME/.config/$name"
    if [ -L "$target" ]; then
        rm "$target"
        echo "  Removed: $target"
        # Restore backup if exists
        bak=$(ls -1 "$HOME/.config/$name.bak."* 2>/dev/null | head -1 || true)
        if [ -n "$bak" ]; then
            mv "$bak" "$target"
            echo "  Restored: $target from backup"
        fi
    fi
done

# Remove script symlinks
echo "Removing script symlinks..."
for f in "$HOME/.local/bin/hypr-"*; do
    [ -L "$f" ] && rm "$f" && echo "  Removed: $f"
done

# Disable services
echo "Disabling services..."
for unit in logic.service brightness.service cleanup.timer update.timer; do
    if systemctl --user is-enabled "$unit" &>/dev/null; then
        systemctl --user disable --now "$unit" 2>/dev/null || true
        echo "  Disabled: $unit"
    fi
done

# Kill daemons
echo "Stopping daemons..."
for proc in logic.py mode_daemon.py clipboard_daemon.py activity_indicator.py auto_brightness.py; do
    pkill -f "$proc" 2>/dev/null || true
done

echo ""
echo "=== Uninstall complete ==="
echo "Configs backed up to: $BACKUP_DIR"
echo "You may remove $HYPR_OS_DIR manually."
