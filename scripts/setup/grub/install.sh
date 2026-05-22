#!/usr/bin/env bash
set -euo pipefail

# GRUB theme + boot configuration
# Custom boot theme for the OS

GRUB_THEME_DIR="/boot/grub/themes/hypr-os"
ASSETS_DIR="$HOME/hypr-os-custom/assets/grub"

mkdir -p "$GRUB_THEME_DIR"
mkdir -p "$ASSETS_DIR"

if [ "$(ls -A "$ASSETS_DIR" 2>/dev/null)" ]; then
    cp -r "$ASSETS_DIR"/* "$GRUB_THEME_DIR/"
    echo "Copied grub assets"
else
    echo "[WARN] Asset dir not found: $ASSETS_DIR — skipping custom assets, using defaults"
fi

# Write theme.txt if not present
if [ ! -f "$GRUB_THEME_DIR/theme.txt" ]; then
    cat >"$GRUB_THEME_DIR/theme.txt" <<'GTHEME'
# hypr-os GRUB theme
title-text: "hypr-os"
title-color: "#89b4fa"
title-font: "JetBrains Mono Nerd 18"
desktop-color: "#1e1e2e"
terminal-font: "JetBrains Mono Nerd 12"

+ boot_menu {
    left = 25%
    top = 30%
    width = 50%
    height = 40%
    item_color = "#cdd6f4"
    selected_item_color = "#89b4fa"
    item_height = 36
    item_padding = 8
    item_spacing = 4
    icon_width = 32
    icon_height = 32
    item_icon_space = 12
}

+ progress_bar {
    id = "__timeout__"
    left = 25%
    top = 75%
    width = 50%
    height = 4
    bar_color = "#89b4fa"
    bg_color = "#313244"
}
GTHEME
    echo "Created default GRUB theme"
fi

# Update /etc/default/grub
GRUB_DEFAULTS="/etc/default/grub"

sudo sed -i 's/^GRUB_CMDLINE_LINUX_DEFAULT=.*/GRUB_CMDLINE_LINUX_DEFAULT="quiet splash loglevel=3 rd.systemd.show_status=auto rd.udev.log_level=3"/' "$GRUB_DEFAULTS" 2>/dev/null || true

if grep -q "^GRUB_THEME=" "$GRUB_DEFAULTS" 2>/dev/null; then
    sudo sed -i "s|GRUB_THEME=.*|GRUB_THEME=\"$GRUB_THEME_DIR/theme.txt\"|" "$GRUB_DEFAULTS"
else
    echo "GRUB_THEME=\"$GRUB_THEME_DIR/theme.txt\"" | sudo tee -a "$GRUB_DEFAULTS"
fi

# Add plymouth if not present
if ! grep -q "GRUB_CMDLINE_LINUX_DEFAULT.*splash" "$GRUB_DEFAULTS" 2>/dev/null; then
    sudo sed -i 's/GRUB_CMDLINE_LINUX_DEFAULT="/GRUB_CMDLINE_LINUX_DEFAULT="splash /' "$GRUB_DEFAULTS"
fi

# Plymouth theme
if command -v plymouth-set-default-theme &>/dev/null; then
    sudo plymouth-set-default-theme bgrt 2>/dev/null || true
fi

sudo grub-mkconfig -o /boot/grub/grub.cfg
echo "GRUB theme installed and configured"
