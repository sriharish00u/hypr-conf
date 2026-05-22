#!/usr/bin/env bash
set -euo pipefail

# Check if AGS is installed
if ! command -v ags &>/dev/null; then
    echo "AGS not found. Please install: yay -S ags"
    exit 1
fi

echo "AGS found at $(command -v ags)"

# Link config (already done by symlinks.sh, but ensure ags can find it)
if [ ! -L "$HOME/.config/ags" ]; then
    ln -sf "$HOME/hypr-os-custom/configs/ags" "$HOME/.config/ags"
    echo "Linked AGS config"
fi

# Verify config is valid
if [ -f "$HOME/.config/ags/config.js" ]; then
    echo "AGS config found: $HOME/.config/ags/config.js"
    node --check "$HOME/.config/ags/config.js" 2>/dev/null && echo "Config syntax OK" || echo "Config has syntax issues (may still work in AGS)"
fi

echo "AGS setup complete."
