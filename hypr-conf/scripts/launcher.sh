#!/usr/bin/env bash
set -euo pipefail

# LAUNCHER: emoji picker / overview / apps / command palette / fan control
# BUG FIX: added command palette (SUPER+/), fan control, process search

case "${1:-}" in
    --emoji)
        rofi -show emoji -theme ~/.config/rofi/emoji.rasi
        ;;
    --overview)
        hyprctl dispatch hyprexpo:expo toggle 2>/dev/null || true
        notify-send "Overview" "Toggled workspace overview"
        ;;
    --apps)
        rofi -show drun -theme ~/.config/rofi/launcher.rasi
        ;;
    --palette)
        # Command palette: searchable list of all keybinds + custom actions
        CHOICE=$(printf " Open terminal\n Launch Firefox\n Open VS Code\n File manager\n Spotify\n Discord\n Steam\n Audio settings\n Network manager\n System settings\n Power menu\n Screenshot menu\n Record screen\n OCR capture\n Clipboard\n Sleep\n Reboot\n Lock\n" | rofi -dmenu -p "Command" -theme ~/.config/rofi/search.rasi)
        case "$CHOICE" in
            *terminal*) kitty ;;
            *Firefox*) firefox ;;
            *Code*) code ;;
            *File*) thunar ;;
            *Spotify*) spotify ;;
            *Discord*) discord ;;
            *Steam*) steam ;;
            *Audio*) pavucontrol ;;
            *Network*) nmtui ;;
            *Power*) "$HOME/hypr-os-custom/scripts/powermenu.sh" ;;
            *Screenshot*) "$HOME/hypr-os-custom/scripts/screenshot.sh" --menu ;;
            *Record*) "$HOME/hypr-os-custom/scripts/record.sh" --menu ;;
            *OCR*) "$HOME/hypr-os-custom/scripts/ocr.sh" ;;
            *Clipboard*) "$HOME/hypr-os-custom/scripts/clipboard.sh" ;;
            *Sleep*) systemctl suspend ;;
            *Reboot*) systemctl reboot ;;
            *Lock*) hyprlock ;;
            *) exit 0 ;;
        esac
        ;;
    --process)
        # Search running processes with rofi
        ps aux | rofi -dmenu -p "Process" -theme ~/.config/rofi/search.rasi | awk '{print $2}' | xargs -r kill 2>/dev/null || true
        ;;
    --fan)
        SPEED=$(printf "30%\n50%\n70%\n100%\nAuto\nOff\n" | rofi -dmenu -p "Fan Speed" -theme ~/.config/rofi/search.rasi)
        case "$SPEED" in
            *%) "$HOME/hypr-os-custom/scripts/fan.sh" --speed "${SPEED%\%}" ;;
            Auto) "$HOME/hypr-os-custom/scripts/fan.sh" --on ;;
            Off) "$HOME/hypr-os-custom/scripts/fan.sh" --off ;;
        esac
        ;;
    *)
        rofi -show drun -theme ~/.config/rofi/launcher.rasi
        ;;
esac
