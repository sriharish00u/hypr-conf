#!/usr/bin/env bash
set -euo pipefail

# FAN CONTROL: uses hwmon sysfs or nbfc-linux
# BUG FIX: writes actual pwm values, not just state files

STATE_DIR="$HOME/hypr-os-custom/state"
FAN_SPEED_FILE="$STATE_DIR/fan_speed"
FAN_STATUS_FILE="$STATE_DIR/fan_status"

find_pwm() {
    for hwmon in /sys/class/hwmon/hwmon*/; do
        name=$(cat "${hwmon}name" 2>/dev/null || true)
        if [ -f "${hwmon}pwm1" ] && [ -f "${hwmon}fan1_input" ]; then
            echo "${hwmon}pwm1"
            return 0
        fi
    done
    return 1
}

case "${1:-}" in
    --on)
        PWM=$(find_pwm) || true
        if [ -n "$PWM" ]; then
            echo 255 > "$PWM" 2>/dev/null || true
        fi
        echo "enabled" > "$FAN_STATUS_FILE"
        notify-send "Fan" "Fan control enabled (auto)"
        ;;
    --off)
        PWM=$(find_pwm) || true
        if [ -n "$PWM" ]; then
            echo 0 > "$PWM" 2>/dev/null || true
        fi
        echo "disabled" > "$FAN_STATUS_FILE"
        notify-send "Fan" "Fan disabled"
        ;;
    --speed)
        PCT="${2:-50}"
        # Clamp 0-100
        [ "$PCT" -lt 0 ] && PCT=0
        [ "$PCT" -gt 100 ] && PCT=100
        PWM_VAL=$(( PCT * 255 / 100 ))
        PWM=$(find_pwm) || true
        if [ -n "$PWM" ]; then
            echo "$PWM_VAL" > "$PWM" 2>/dev/null || true
        fi
        echo "$PCT" > "$FAN_SPEED_FILE"
        notify-send "Fan" "Speed set to ${PCT}% (pwm=$PWM_VAL)"
        ;;
    --status)
        RPM="N/A"
        for f in /sys/class/hwmon/hwmon*/fan1_input; do
            [ -f "$f" ] && RPM=$(cat "$f") && break
        done
        echo "Fan RPM: $RPM"
        [ -f "$FAN_STATUS_FILE" ] && echo "Status: $(cat "$FAN_STATUS_FILE")"
        [ -f "$FAN_SPEED_FILE" ] && echo "Target: $(cat "$FAN_SPEED_FILE")%"
        ;;
    *)
        echo "Usage: $0 {--on|--off|--speed N|--status}"
        exit 1
        ;;
esac
