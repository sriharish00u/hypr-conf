#!/usr/bin/env bash
set -euo pipefail

echo "Enabling systemd user services..."

SYSTEMD_USER_DIR="$HOME/.config/systemd/user"
mkdir -p "$SYSTEMD_USER_DIR"

# Copy daemon service files
cp "$HOME/hypr-os-custom/daemons/"*.service "$SYSTEMD_USER_DIR/" 2>/dev/null || true
cp "$HOME/hypr-os-custom/daemons/"*.timer "$SYSTEMD_USER_DIR/" 2>/dev/null || true

systemctl --user daemon-reload

# Enable services
for unit in logic.service brightness.service; do
    if [ -f "$SYSTEMD_USER_DIR/$unit" ]; then
        systemctl --user enable "$unit" 2>/dev/null || true
        systemctl --user start "$unit" 2>/dev/null || true
        echo "Enabled: $unit"
    fi
done

# Enable timers
for timer in cleanup.timer update.timer; do
    if [ -f "$SYSTEMD_USER_DIR/$timer" ]; then
        systemctl --user enable --now "$timer" 2>/dev/null || true
        echo "Enabled: $timer"
    fi
done

echo "Services enabled."
