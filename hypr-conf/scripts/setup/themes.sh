#!/usr/bin/env bash
set -euo pipefail

echo "Applying initial dark theme..."
"$HOME/hypr-os-custom/scripts/themes.sh" --apply dark

if command -v gsettings &>/dev/null; then
    gsettings set org.gnome.desktop.interface gtk-theme "catppuccin-mocha-mauve" 2>/dev/null || true
    gsettings set org.gnome.desktop.interface cursor-theme "Bibata-Modern-Ice" 2>/dev/null || true
    gsettings set org.gnome.desktop.interface font-name "Mona Sans 11" 2>/dev/null || true
fi

echo "Dark theme applied."
