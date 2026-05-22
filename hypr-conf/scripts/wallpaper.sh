#!/usr/bin/env bash
set -euo pipefail

STATE_FILE="$HOME/hypr-os-custom/state/last_wallpaper"
WALLPAPER_DIR="$HOME/hypr-os-custom/cache/wallpapers"

set_wallpaper() {
    local img="$1"
    if [ ! -f "$img" ]; then
        notify-send "Wallpaper" "File not found: $img" -u critical
        exit 1
    fi
    swww img "$img" --transition-type wipe --transition-duration 2
    echo "$img" >"$STATE_FILE"
    notify-send "Wallpaper" "Set: $(basename "$img")"
}

case "${1:-}" in
    --set)
        set_wallpaper "${2:-}"
        ;;
    --random)
        mkdir -p "$WALLPAPER_DIR"
        if [ -d "$WALLPAPER_DIR" ]; then
            IMG=$(find "$WALLPAPER_DIR" -type f \( -name '*.png' -o -name '*.jpg' -o -name '*.jpeg' \) 2>/dev/null | shuf -n1)
            [ -n "$IMG" ] && set_wallpaper "$IMG" || notify-send "Wallpaper" "No images in $WALLPAPER_DIR"
        fi
        ;;
    --cycle)
        if [ -f "$STATE_FILE" ]; then
            LAST=$(cat "$STATE_FILE")
            IMG=$(find "$(dirname "$LAST")" -type f \( -name '*.png' -o -name '*.jpg' -o -name '*.jpeg' \) 2>/dev/null | grep -A1 "$(basename "$LAST")" | tail -1)
            [ -n "$IMG" ] && [ "$IMG" != "$LAST" ] && set_wallpaper "$IMG" || set_wallpaper "$LAST"
        fi
        ;;
    --dynamic)
        # picks wallpaper based on time of day
        HOUR=$(date '+%H')
        if [ "$HOUR" -ge 5 ] && [ "$HOUR" -lt 8 ]; then
            THEME="dawn"
        elif [ "$HOUR" -ge 8 ] && [ "$HOUR" -lt 17 ]; then
            THEME="day"
        elif [ "$HOUR" -ge 17 ] && [ "$HOUR" -lt 20 ]; then
            THEME="dusk"
        else
            THEME="night"
        fi
        WP="$WALLPAPER_DIR/$THEME.png"
        [ -f "$WP" ] && set_wallpaper "$WP" || notify-send "Wallpaper" "No dynamic wallpaper for $THEME"
        ;;
    *)
        echo "Usage: $0 {--set FILE|--random|--cycle|--dynamic}"
        exit 1
        ;;
esac
