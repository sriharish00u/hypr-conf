#!/usr/bin/env bash
set -euo pipefail

# SOUNDS: play system sounds for events using swww/pipewire
# Uses pw-play (pipewire) if available, falls back to aplay

SOUNDS_DIR="$HOME/hypr-os-custom/assets/sounds"
mkdir -p "$SOUNDS_DIR"

play_sound() {
    local name="$1"
    local file="$SOUNDS_DIR/${name}.wav"

    if [ ! -f "$file" ]; then
        # Generate a basic sound if no asset exists
        case "$name" in
            screenshot) paplay /usr/share/sounds/freedesktop/stereo/camera-shutter.oga 2>/dev/null || true ;;
            notification) paplay /usr/share/sounds/freedesktop/stereo/message.oga 2>/dev/null || true ;;
            error) paplay /usr/share/sounds/freedesktop/stereo/dialog-error.oga 2>/dev/null || true ;;
            startup) paplay /usr/share/sounds/freedesktop/stereo/desktop-login.oga 2>/dev/null || true ;;
            shutdown) paplay /usr/share/sounds/freedesktop/stereo/desktop-logout.oga 2>/dev/null || true ;;
            volume) paplay /usr/share/sounds/freedesktop/stereo/audio-volume-change.oga 2>/dev/null || true ;;
            *) return ;;
        esac
        return
    fi

    if command -v pw-play &>/dev/null; then
        pw-play "$file"
    elif command -v aplay &>/dev/null; then
        aplay "$file"
    fi
}

case "${1:-}" in
    --play)
        play_sound "${2:-notification}"
        ;;
    --list)
        echo "Available sounds:"
        ls "$SOUNDS_DIR"/*.wav 2>/dev/null | xargs -n1 basename || echo "  (no custom sounds installed)"
        echo "Built-in: screenshot, notification, error, startup, shutdown, volume"
        ;;
    --install)
        # Install freedesktop sounds if available
        if [ -d "/usr/share/sounds/freedesktop" ]; then
            cp /usr/share/sounds/freedesktop/stereo/*.oga "$SOUNDS_DIR/" 2>/dev/null || true
            echo "Installed freedesktop sounds"
        else
            echo "freedesktop sounds not found. Install libcanberra."
        fi
        ;;
    *)
        echo "Usage: $0 {--play NAME|--list|--install}"
        exit 1
        ;;
esac
