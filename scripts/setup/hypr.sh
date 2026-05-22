#!/usr/bin/env bash
set -euo pipefail

echo "Installing Hyprland plugins..."

# hyprgrass - touchpad gestures
if [ ! -f "/usr/lib/libhyprgrass.so" ]; then
    echo "hyprgrass not found. Install via: yay -S hyprgrass"
fi

# hyprexpo - workspace overview
if [ ! -f "/usr/lib/libhyprexpo.so" ]; then
    echo "hyprexpo not found. Install via: yay -S hyprexpo"
fi

# Auto-load plugins in hyprland.conf if not present
HYPR_CONF="$HOME/.config/hypr/hyprland.conf"
if [ -f "$HYPR_CONF" ]; then
    grep -q "hyprgrass" "$HYPR_CONF" 2>/dev/null || echo "exec-once = hyprctl plugin load /usr/lib/libhyprgrass.so" >>"$HYPR_CONF"
    grep -q "hyprexpo" "$HYPR_CONF" 2>/dev/null || echo "exec-once = hyprctl plugin load /usr/lib/libhyprexpo.so" >>"$HYPR_CONF"
fi

echo "Hyprland plugin setup complete."
