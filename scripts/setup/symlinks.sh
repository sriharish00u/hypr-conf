#!/usr/bin/env bash
set -euo pipefail

HYPR_OS_DIR="$HOME/hypr-os-custom"
CONFIG_TARGET="$HOME/.config"

# Create symlinks for all config directories
for dir in "$HYPR_OS_DIR/configs/"*/; do
    name=$(basename "$dir")
    target="$CONFIG_TARGET/$name"

    # Backup existing
    if [ -e "$target" ] && [ ! -L "$target" ]; then
        mv "$target" "$target.bak.$(date '+%Y%m%d_%H%M%S')"
        echo "Backed up $target"
    fi

    # Remove existing symlink
    [ -L "$target" ] && rm "$target"

    ln -sf "$dir" "$target"
    echo "Linked: $dir -> $target"
done

# Script symlinks
mkdir -p "$HOME/.local/bin"
for script in "$HYPR_OS_DIR/scripts/"*.sh; do
    name=$(basename "$script")
    ln -sf "$script" "$HOME/.local/bin/hypr-$name"
    echo "Linked: $script -> ~/.local/bin/hypr-$name"
done

echo "All symlinks created."
