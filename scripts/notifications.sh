#!/usr/bin/env bash
set -euo pipefail

# NOTIFICATIONS: swaync shortcuts
# BUG FIX: proper dnd handling with state tracking

STATE_DIR="$HOME/hypr-os-custom/state"
DND_FILE="$STATE_DIR/dnd_status"

case "${1:-}" in
    --toggle)
        swaync-client -t
        ;;
    --close)
        swaync-client -C
        ;;
    --open-panel)
        swaync-client -op
        ;;
    --dnd)
        STATE="${2:-}"
        if [ "$STATE" = "on" ] || [ "$STATE" = "true" ]; then
            swaync-client -dnd on
            echo "enabled" > "$DND_FILE"
            notify-send "DND" "Notifications silenced"
        elif [ "$STATE" = "off" ] || [ "$STATE" = "false" ]; then
            swaync-client -dnd off
            echo "disabled" > "$DND_FILE"
        else
            # Toggle DND
            CURRENT=$(cat "$DND_FILE" 2>/dev/null || echo "disabled")
            if [ "$CURRENT" = "enabled" ]; then
                swaync-client -dnd off
                echo "disabled" > "$DND_FILE"
            else
                swaync-client -dnd on
                echo "enabled" > "$DND_FILE"
                notify-send "DND" "Notifications silenced"
            fi
        fi
        ;;
    --count)
        swaync-client --count 2>/dev/null || echo 0
        ;;
    *)
        echo "Usage: $0 {--toggle|--close|--open-panel|--dnd [on|off]|--count}"
        exit 1
        ;;
esac
