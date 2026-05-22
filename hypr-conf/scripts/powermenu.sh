#!/usr/bin/env bash
set -euo pipefail

CHOICE=$(printf "⏻ Shutdown\n Sleep\n Restart\n Hibernate\n Lock\n Logout\n" | rofi -dmenu -p "Power" -theme ~/.config/rofi/powermenu.rasi)

case "$CHOICE" in
    *Shutdown) systemctl poweroff ;;
    *Sleep) systemctl suspend ;;
    *Restart) systemctl reboot ;;
    *Hibernate) systemctl hibernate ;;
    *Lock) hyprlock ;;
    *Logout) hyprctl dispatch exit ;;
    *) exit 0 ;;
esac
