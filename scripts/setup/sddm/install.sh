#!/usr/bin/env bash
set -euo pipefail

# SDDM login theme + autologin setup
# Custom login screen with Sugar Candy theme

THEME_DIR="/usr/share/sddm/themes/sugar-candy"
ASSETS_DIR="$HOME/hypr-os-custom/assets/login"
mkdir -p "$ASSETS_DIR"

# Install theme if missing
if [ ! -d "$THEME_DIR" ]; then
    echo "Installing SDDM Sugar Candy theme..."
    if command -v yay &>/dev/null; then
        yay -S --noconfirm sddm-sugar-candy-git
    elif command -v pacman &>/dev/null; then
        echo "Please install: yay -S sddm-sugar-candy-git"
        echo "Then re-run this script."
        exit 1
    fi
fi

if [ "$(ls -A "$ASSETS_DIR" 2>/dev/null)" ]; then
    cp -r "$ASSETS_DIR"/* "$THEME_DIR/" 2>/dev/null || true
else
    echo "[WARN] Asset dir not found: $ASSETS_DIR — skipping custom assets, using defaults"
fi

# Write sddm.conf
sudo tee /etc/sddm.conf >/dev/null <<'EOF'
[Autologin]
Session=hyprland.desktop
User=

[Theme]
Current=sugar-candy
CursorTheme=Bibata-Modern-Ice
Font=Mona Sans,11
Background=

[General]
HaltCommand=/usr/bin/systemctl poweroff
RebootCommand=/usr/bin/systemctl reboot

[Users]
DefaultSession=hyprland.desktop
HideUsers=
MaximumUid=65000
MinimumUid=1000
RememberLastSession=true
RememberLastUser=true

[Wayland]
EnableHiDPI=true
SessionDir=/usr/share/wayland-sessions
EOF

# Enable SDDM
sudo systemctl enable sddm 2>/dev/null || true

echo ""
echo "SDDM Sugar Candy theme installed."
echo "Edit /etc/sddm.conf to set your user for autologin."
echo "To preview: sudo sddm-greeter --test-mode --theme $THEME_DIR"
