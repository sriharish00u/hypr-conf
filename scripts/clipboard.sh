#!/usr/bin/env bash
set -euo pipefail

# CLIPBOARD: open/tags/clear with proper tag search and individual delete
# BUG FIX: fzf integration, --tags flag filters by search term, --delete

CACHE_DIR="$HOME/hypr-os-custom/cache/generated"
CLIPBOARD_JSON="$CACHE_DIR/clipboard.json"

case "${1:-}" in
    --open|"")
        cliphist list | rofi -dmenu -p "Clipboard" \
            -theme ~/.config/rofi/clipboard.rasi \
            -kb-delete-entry "Delete" \
            -kb-remove-entry "Shift+Delete" | cliphist decode | wl-copy
        ;;
    --tags)
        TAG="${2:-}"
        if [ -n "$TAG" ]; then
            cliphist list | grep -i "$TAG" | fzf --multi | cliphist decode | wl-copy
        else
            cliphist list | fzf --multi --prompt="Search clipboard (tag/term): " | cliphist decode | wl-copy
        fi
        notify-send "Clipboard" "Tagged items copied" -i edit-paste
        ;;
    --delete)
        ITEM=$(cliphist list | rofi -dmenu -p "Delete item" \
            -theme ~/.config/rofi/clipboard.rasi)
        [ -n "$ITEM" ] && echo "$ITEM" | cliphist delete
        notify-send "Clipboard" "Item deleted" -i edit-paste
        ;;
    --delete-all|--clear)
        cliphist wipe
        echo '[]' > "$CLIPBOARD_JSON"
        notify-send "Clipboard" "History wiped" -i edit-paste
        ;;
    --file)
        # Store a file path permanently
        FILE="${2:-}"
        if [ -n "$FILE" ] && [ -f "$FILE" ]; then
            echo "$FILE" | wl-copy
            python3 -c "
import json, sys
p = '$CLIPBOARD_JSON'
try:
    d = json.load(open(p))
except: d = []
d.insert(0, {'text': '$FILE', 'type': 'file', 'source': 'persistent'})
with open(p, 'w') as f: json.dump(d[:100], f, indent=2)
" 2>/dev/null || true
            notify-send "Clipboard" "File path stored: $(basename "$FILE")"
        fi
        ;;
    *)
        echo "Usage: $0 {--open|--tags [TERM]|--delete|--delete-all|--file PATH}"
        exit 1
        ;;
esac
