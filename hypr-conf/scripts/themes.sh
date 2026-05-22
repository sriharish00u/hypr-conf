#!/usr/bin/env bash
set -euo pipefail

THEMES_DIR="$HOME/hypr-os-custom/themes"
STATE_DIR="$HOME/hypr-os-custom/state"
CURRENT_THEME_FILE="$STATE_DIR/current_theme"
HYPR_CONF_DIR="$HOME/.config/hypr"
KITTY_CONF_DIR="$HOME/.config/kitty"

apply_theme() {
    local theme="$1"
    local theme_dir="$THEMES_DIR/$theme"

    if [ ! -d "$theme_dir" ]; then
        notify-send "Theme" "Theme '$theme' not found in $THEMES_DIR" -u critical
        exit 1
    fi

    # Hyprland colors
    if [ -f "$theme_dir/colors.conf" ]; then
        cp "$theme_dir/colors.conf" "$HYPR_CONF_DIR/colors.conf"
    fi

    # Theme settings
    if [ -f "$theme_dir/theme.conf" ]; then
        source "$theme_dir/theme.conf"
        if [ -n "${wallpaper:-}" ]; then
            "$HOME/hypr-os-custom/scripts/wallpaper.sh" --set "$wallpaper"
        fi
        if [ -n "${kitty_theme:-}" ]; then
            echo "include themes/$kitty_theme.conf" >"$KITTY_CONF_DIR/current-theme.conf"
        fi
    fi

    echo "$theme" >"$CURRENT_THEME_FILE"
    hyprctl reload 2>/dev/null || true
    notify-send "Theme" "Applied: $theme"
}

case "${1:-}" in
    --apply)
        apply_theme "${2:-}"
        ;;
    --lock-theme-cycle)
        # rotates through dynamic themes on each lock
        HOUR=$(date '+%H')
        if [ "$HOUR" -ge 5 ] && [ "$HOUR" -lt 8 ]; then
            apply_theme "dynamic/dawn"
        elif [ "$HOUR" -ge 8 ] && [ "$HOUR" -lt 17 ]; then
            apply_theme "dynamic/day"
        elif [ "$HOUR" -ge 17 ] && [ "$HOUR" -lt 20 ]; then
            apply_theme "dynamic/dusk"
        else
            apply_theme "dynamic/night"
        fi
        ;;
    --list)
        echo "Available themes:"
        for d in "$THEMES_DIR"/*/; do
            basename "$d"
        done
        ;;
    *)
        apply_theme "dark"
        ;;
esac
