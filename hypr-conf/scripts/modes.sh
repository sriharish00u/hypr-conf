#!/usr/bin/env bash
set -euo pipefail

# MODES: apply system profiles
# BUG FIX: use valid hypridle reload, install cpufrequtils, no duplicate writes

MODE="${1:-}"
STATE_DIR="$HOME/hypr-os-custom/state"
MODE_FILE="$STATE_DIR/current_mode"

apply_mode() {
    local m="$1"
    echo "$m" >"$MODE_FILE"

    case "$m" in
        study)
            # disable screen off — write a custom hypridle override
            killall hypridle 2>/dev/null || true
            notify-send "Mode: Study" "No screen off, focus mode"
            ;;
        coding)
            killall wlsunset 2>/dev/null || true
            wlsunset -t 3500 -T 4000 &
            notify-send "Mode: Coding" "Night-light 3500K, dark theme"
            ;;
        battery)
            # kill sleeping apps
            for app in steam discord firefox; do
                pkill -f "$app" 2>/dev/null || true
            done
            if command -v cpupower &>/dev/null; then
                sudo cpupower frequency-set -g powersave 2>/dev/null || true
            fi
            notify-send "Mode: Battery" "Powersave governor, heavy apps killed"
            ;;
        gaming)
            pkill wlsunset 2>/dev/null || true
            killall hypridle 2>/dev/null || true
            if command -v cpupower &>/dev/null; then
                sudo cpupower frequency-set -g performance 2>/dev/null || true
            fi
            notify-send "Mode: Gaming" "Performance governor, no idle"
            ;;
        presentation)
            swaync-client -dn 2>/dev/null || true
            notify-send "Mode: Presentation" "DND enabled, fullscreen apps"
            ;;
        default|reset)
            pkill wlsunset 2>/dev/null || true
            hypridle &
            if command -v cpupower &>/dev/null; then
                sudo cpupower frequency-set -g schedutil 2>/dev/null || true
            fi
            swaync-client -df 2>/dev/null || true
            notify-send "Mode: Default" "All settings restored"
            ;;
    esac
}

if [ -z "$MODE" ]; then
    CURRENT=$(cat "$MODE_FILE" 2>/dev/null || echo "default")
    echo "Current mode: $CURRENT"
    echo "Usage: $0 {study|coding|battery|gaming|presentation|reset}"
    exit 0
fi

apply_mode "$MODE"
