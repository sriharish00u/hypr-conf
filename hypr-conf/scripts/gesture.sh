#!/usr/bin/env bash
set -euo pipefail

# GESTURE: quarter-tile, maximize, split, show-desktop, restore-windows
# BUG FIX: proper quarter-tile positioning, split = edge-tiling not workspace-move

case "${1:-}" in
    --quarter-tile)
        # Move to corner then resize to quarter
        case "${2:-tl}" in
            tl|tr|bl|br) CORNER="${2}" ;;
            *) CORNER="tl" ;;
        esac
        case "$CORNER" in
            tl) hyprctl dispatch movewindow 0 0 && hyprctl dispatch resize 50% 50% ;;
            tr) hyprctl dispatch movewindow 100% 0 && hyprctl dispatch resize 50% 50% ;;
            bl) hyprctl dispatch movewindow 0 100% && hyprctl dispatch resize 50% 50% ;;
            br) hyprctl dispatch movewindow 100% 100% && hyprctl dispatch resize 50% 50% ;;
        esac
        notify-send "Gesture" "Quarter tile: $CORNER"
        ;;
    --maximize)
        hyprctl dispatch fullscreen 1
        ;;
    --split-left)
        hyprctl dispatch split:movewindow l
        ;;
    --split-right)
        hyprctl dispatch split:movewindow r
        ;;
    --show-desktop)
        # Minimize all → special workspace
        hyprctl clients -j | python3 -c "
import json, sys
clients = json.load(sys.stdin)
for c in clients:
    wid = c.get('workspace', {}).get('id', -1)
    if wid > 0 and not c.get('floating', False):
        addr = c.get('address', '')
        if addr:
            print(addr)
" 2>/dev/null | while read -r addr; do
            [ -n "$addr" ] && hyprctl dispatch movetoworkspace special,address:"$addr"
        done
        notify-send "Gesture" "Show desktop"
        ;;
    --restore-windows)
        # Move all from special back to workspace 1
        hyprctl clients -j | python3 -c "
import json, sys
clients = json.load(sys.stdin)
for c in clients:
    wid = c.get('workspace', {}).get('id', -1)
    if wid == -1 and not c.get('floating', False):
        addr = c.get('address', '')
        if addr:
            print(addr)
" 2>/dev/null | while read -r addr; do
            [ -n "$addr" ] && hyprctl dispatch movetoworkspace 1,address:"$addr"
        done
        notify-send "Gesture" "Restore windows"
        ;;
    *)
        echo "Usage: $0 {--quarter-tile|--maximize|--split-left|--split-right|--show-desktop|--restore-windows}"
        exit 1
        ;;
esac
