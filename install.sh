#!/usr/bin/env bash
set -euo pipefail

HYPR_OS_DIR="$HOME/hypr-os-custom"
LOG_FILE="$HYPR_OS_DIR/logs/install.log"
mkdir -p "$(dirname "$LOG_FILE")"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"
}

log "=== hypr-os-custom Bootstrap ==="

# 1. Check arch + internet
log "Checking system..."
ARCH=$(uname -m)
if [ "$ARCH" != "x86_64" ]; then
    log "ERROR: x86_64 required (got $ARCH)"
    exit 1
fi

if ! ping -c1 archlinux.org &>/dev/null; then
    log "ERROR: No internet connection"
    exit 1
fi

# 2. Install yay if missing
if ! command -v yay &>/dev/null; then
    log "Installing yay..."
    sudo pacman -S --noconfirm --needed base-devel git
    TMP=$(mktemp -d)
    git clone https://aur.archlinux.org/yay.git "$TMP/yay"
    cd "$TMP/yay"
    makepkg -si --noconfirm
    rm -rf "$TMP"
    log "yay installed"
fi

# 3. Pacman packages
if [ -f "$HYPR_OS_DIR/packages/pacman.txt" ]; then
    log "Installing pacman packages..."
    sudo pacman -S --noconfirm --needed - < "$HYPR_OS_DIR/packages/pacman.txt" 2>>"$LOG_FILE" || true
fi

# 4. AUR packages
if [ -f "$HYPR_OS_DIR/packages/aur.txt" ]; then
    log "Installing AUR packages..."
    yay -S --noconfirm --needed - < "$HYPR_OS_DIR/packages/aur.txt" 2>>"$LOG_FILE" || true
fi

# 5. Python packages
if [ -f "$HYPR_OS_DIR/packages/pip.txt" ]; then
    log "Installing Python packages..."
    pip install --user -r "$HYPR_OS_DIR/packages/pip.txt" 2>>"$LOG_FILE" || true
fi

# 6. Symlinks
log "Setting up symlinks..."
bash "$HYPR_OS_DIR/scripts/setup/symlinks.sh" 2>>"$LOG_FILE"

# 6b. Asset placeholders
mkdir -p "$HYPR_OS_DIR/assets/grub"
mkdir -p "$HYPR_OS_DIR/assets/login"
mkdir -p "$HYPR_OS_DIR/cache/wallpapers"
echo "Place your GRUB theme assets here" > "$HYPR_OS_DIR/assets/grub/README.md"
echo "Place your SDDM login theme assets here" > "$HYPR_OS_DIR/assets/login/README.md"
log "Asset directories created"

# 7. Fonts
log "Installing fonts..."
bash "$HYPR_OS_DIR/scripts/setup/fonts.sh" 2>>"$LOG_FILE"

# 8. GRUB theme
log "Setting up GRUB..."
bash "$HYPR_OS_DIR/scripts/setup/grub/install.sh" 2>>"$LOG_FILE" || true

# 9. SDDM
log "Setting up SDDM..."
bash "$HYPR_OS_DIR/scripts/setup/sddm/install.sh" 2>>"$LOG_FILE" || true

# 10. Services
log "Enabling services..."
bash "$HYPR_OS_DIR/scripts/setup/services.sh" 2>>"$LOG_FILE"

# 11. Permissions
log "Setting permissions..."
bash "$HYPR_OS_DIR/scripts/setup/permissions.sh" 2>>"$LOG_FILE"

# 12. Dark theme
log "Applying dark theme..."
bash "$HYPR_OS_DIR/scripts/setup/themes.sh" 2>>"$LOG_FILE"

log "=== Install complete ==="
echo ""
echo "Reboot and select Hyprland in SDDM"
