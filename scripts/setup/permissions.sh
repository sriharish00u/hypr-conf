#!/usr/bin/env bash
set -euo pipefail

HYPR_OS_DIR="$HOME/hypr-os-custom"

echo "Setting permissions..."

# All scripts executable
find "$HYPR_OS_DIR/scripts" -type f -name '*.sh' -exec chmod +x {} \;
echo "  scripts/*.sh -> +x"

find "$HYPR_OS_DIR/scripts" -type f -name '*.py' -exec chmod +x {} \;
echo "  scripts/*.py -> +x"

find "$HYPR_OS_DIR/daemons" -type f -name '*.py' -exec chmod +x {} \;
echo "  daemons/*.py -> +x"

# Fix ownership
chown -R "$(whoami):$(whoami)" "$HYPR_OS_DIR"
echo "  ownership -> $(whoami)"

echo "Permissions set."
