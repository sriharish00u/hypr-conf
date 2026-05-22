#!/usr/bin/env bash
set -euo pipefail

# PHONE: GSConnect / KDE Connect integration
# BUG FIX: proper dbus activation, firewalld exception, bi-directional sharing

echo "╔═══════════════════════════════════════════════╗"
echo "║   Phone Integration — GSConnect / KDE Connect ║"
echo "╚═══════════════════════════════════════════════╝"
echo ""

install_gsconnect() {
    if command -v yay &>/dev/null; then
        yay -S --noconfirm gsconnect 2>/dev/null || true
    fi

    # Ensure DBus service is available
    if [ -f "/usr/share/dbus-1/services/org.gnome.Shell.Extensions.GSConnect.service" ]; then
        echo "GSConnect DBus service found"
    else
        echo "WARNING: GSConnect DBus service not found"
    fi

    # Firewall exception for KDE Connect
    if command -v firewall-cmd &>/dev/null; then
        sudo firewall-cmd --zone=public --add-service=kdeconnect --permanent 2>/dev/null || true
        sudo firewall-cmd --reload 2>/dev/null || true
    fi
}

case "${1:-}" in
    --install)
        install_gsconnect
        ;;
    --start)
        # Start GSConnect via dbus activation
        dbus-send --session --dest=org.freedesktop.DBus \
            --type=method_call --print-reply \
            /org/freedesktop/DBus org.freedesktop.DBus.StartServiceByName \
            string:org.gnome.Shell.Extensions.GSConnect uint32:0 2>/dev/null || \
        gsconnect & 2>/dev/null || true
        notify-send "Phone" "GSConnect started — pair from your phone"
        ;;
    --share)
        FILE="${2:-}"
        if [ -z "$FILE" ] || [ ! -f "$FILE" ]; then
            # Pick a file via rofi
            FILE=$(find ~/ -maxdepth 3 -type f 2>/dev/null | head -50 | rofi -dmenu -p "Share file" -theme ~/.config/rofi/search.rasi)
        fi
        if [ -n "$FILE" ] && [ -f "$FILE" ]; then
            # Try GSConnect share
            dbus-send --session --dest=org.gnome.Shell.Extensions.GSConnect \
                --type=method_call \
                /org/gnome/Shell/Extensions/GSConnect \
                org.gnome.Shell.Extensions.GSConnect.ShareFile \
                string:"$FILE" 2>/dev/null || \
            # Fallback: warpinator
            warpinator-send "$FILE" 2>/dev/null || \
            notify-send "Share" "No sharing service available. Install GSConnect or warpinator."
        fi
        ;;
    --pair)
        echo "Pairing instructions:"
        echo "1. Install 'KDE Connect' app on your Android phone"
        echo "2. Ensure both devices are on the same WiFi network"
        echo "3. Run: $0 --start"
        echo "4. Open KDE Connect on phone, tap your computer"
        echo "5. Accept pairing request on both devices"
        echo ""
        echo "After pairing, you can:"
        echo "  - Share clipboard (edit-paste sync)"
        echo "  - Send/receive files"
        echo "  - View phone notifications"
        echo "  - Control media playback"
        echo "  - Use phone as remote touchpad"
        ;;
    *)
        echo "Usage: $0 {--install|--start|--share [FILE]|--pair}"
        echo ""
        echo "Current status:"
        if command -v gsconnect &>/dev/null; then
            echo "  GSConnect: installed"
        else
            echo "  GSConnect: not installed (install with --install)"
        fi
        if command -v warpinator &>/dev/null; then
            echo "  Warpinator: installed"
        else
            echo "  Warpinator: not installed"
        fi
        ;;
esac
