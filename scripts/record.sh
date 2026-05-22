#!/usr/bin/env bash
set -euo pipefail

# RECORD: screen / app / live / stop
# BUG FIX: --app captures only the focused window geometry, not full screen
# BUG FIX: proper PID tracking for stop

RECORDINGS_DIR="$HOME/Videos/Recordings"
mkdir -p "$RECORDINGS_DIR"
STATE_FILE="$HOME/hypr-os-custom/state/recording"

stop_recording() {
    local pid
    pid=$(pgrep -x wf-recorder 2>/dev/null || true)
    if [ -n "$pid" ]; then
        kill -SIGINT "$pid" 2>/dev/null || true
        sleep 0.5
        notify-send "Recording" "Stopped" -i media-record
    fi
    rm -f "$STATE_FILE"
}

case "${1:-}" in
    --menu)
        CHOICE=$(printf "Full Screen\nFocused App\nLive Stream\nStop\n" | rofi -dmenu -p "Record" -theme ~/.config/rofi/search.rasi)
        case "$CHOICE" in
            "Full Screen") exec "$0" --screen ;;
            "Focused App") exec "$0" --app ;;
            "Live Stream") exec "$0" --live ;;
            Stop) exec "$0" --stop ;;
            *) exit 0 ;;
        esac
        ;;
    --app)
        # Capture only the focused window geometry
        GEO=$(hyprctl activewindow -j 2>/dev/null | python3 -c "
import json, sys
try:
    w = json.load(sys.stdin)
    x, y = w['at']
    ww, wh = w['size']
    print(f'{ww}x{wh}+{x}+{y}')
except: pass
" 2>/dev/null)
        if [ -z "$GEO" ]; then
            notify-send "Recording" "No active window found" -u critical
            exit 1
        fi
        FILENAME="recording_app_$(date '+%Y%m%d_%H%M%S').mp4"
        wf-recorder -g "$GEO" -f "$RECORDINGS_DIR/$FILENAME" &
        echo "$FILENAME" > "$STATE_FILE"
        notify-send "Recording" "App recording: $FILENAME"
        ;;
    --screen)
        FILENAME="recording_$(date '+%Y%m%d_%H%M%S').mp4"
        wf-recorder -f "$RECORDINGS_DIR/$FILENAME" &
        echo "$FILENAME" > "$STATE_FILE"
        notify-send "Recording" "Screen recording: $FILENAME"
        ;;
    --live)
        FILENAME="recording_live_$(date '+%Y%m%d_%H%M%S').mp4"
        # wf-recorder with mkv container for crash safety
        wf-recorder -c libx264 -p crf=18 -f "$RECORDINGS_DIR/${FILENAME%.mp4}.mkv" &
        echo "${FILENAME%.mp4}.mkv" > "$STATE_FILE"
        notify-send "Recording" "Live stream recording started"
        ;;
    --stop)
        stop_recording
        ;;
    *)
        echo "Usage: $0 {--menu|--screen|--app|--live|--stop}"
        exit 1
        ;;
esac
