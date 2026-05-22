#!/usr/bin/env bash
set -euo pipefail

SCREENSHOTS_DIR="$HOME/Pictures/Screenshots"
mkdir -p "$SCREENSHOTS_DIR"
FILENAME="screenshot_$(date '+%Y%m%d_%H%M%S').png"
FILEPATH="$SCREENSHOTS_DIR/$FILENAME"

case "${1:-}" in
    --menu)
        CHOICE=$(printf "Fullscreen\nSelection\nWindow\n" | rofi -dmenu -p "Screenshot" -theme ~/.config/rofi/search.rasi)
        case "$CHOICE" in
            Fullscreen) grimblast copysave screen "$FILEPATH" ;;
            Selection) grimblast copysave area "$FILEPATH" ;;
            Window) grimblast copysave output "$FILEPATH" ;;
            *) exit 0 ;;
        esac
        ;;
    --crop)
        grimblast copysave area "$FILEPATH"
        ;;
    --window)
        grimblast copysave output "$FILEPATH"
        ;;
    --full)
        grimblast copysave screen "$FILEPATH"
        ;;
    *)
        grimblast copysave area "$FILEPATH"
        ;;
esac

if [ -f "$FILEPATH" ]; then
    cliphist store <"$FILEPATH" 2>/dev/null || true
    notify-send "Screenshot" "Saved: $FILENAME" -i "$FILEPATH"
    echo "$FILEPATH"
fi
