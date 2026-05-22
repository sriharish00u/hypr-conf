#!/usr/bin/env bash
set -euo pipefail

SCRATCHPAD_FILE="$HOME/hypr-os-custom/state/scratchpad"

toggle_scratchpad() {
    local has_windows
    has_windows=$(hyprctl clients -j | python3 -c "
import json, sys
clients = json.load(sys.stdin)
for c in clients:
    if c.get('workspace', {}).get('id') == -1:
        print('yes')
        sys.exit(0)
print('no')
" 2>/dev/null)
    if [ "$has_windows" = "yes" ]; then
        hyprctl dispatch togglespecialworkspace
        echo "hidden" > "$SCRATCHPAD_FILE"
    else
        hyprctl dispatch togglespecialworkspace
        echo "visible" > "$SCRATCHPAD_FILE"
    fi
}

minimize_window() {
    local addr
    addr=$(hyprctl activewindow -j 2>/dev/null | python3 -c "
import json, sys
try:
    c = json.load(sys.stdin)
    print(c.get('address', ''))
except: pass
" 2>/dev/null)
    if [ -n "$addr" ]; then
        echo "$addr" >> "$SCRATCHPAD_FILE"
        hyprctl dispatch movetoworkspace special,address:"$addr"
    fi
}

restore_window() {
    if [ -s "$SCRATCHPAD_FILE" ]; then
        local addr
        addr=$(tail -1 "$SCRATCHPAD_FILE")
        hyprctl dispatch movetoworkspace 1,address:"$addr"
        head -n -1 "$SCRATCHPAD_FILE" > "${SCRATCHPAD_FILE}.tmp" && mv "${SCRATCHPAD_FILE}.tmp" "$SCRATCHPAD_FILE"
    fi
}

case "${1:-}" in
    --toggle-scratchpad) toggle_scratchpad ;;
    --minimize) minimize_window ;;
    --restore) restore_window ;;
    *)
        echo "Usage: $0 {--toggle-scratchpad|--minimize|--restore}"
        exit 1
        ;;
esac
