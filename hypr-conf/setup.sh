#!/usr/bin/env bash
set -euo pipefail

HYPR_OS_DIR="$HOME/hypr-os-custom"
LOG_FILE="$HYPR_OS_DIR/logs/setup.log"
mkdir -p "$(dirname "$LOG_FILE")"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"
}

log "=== hypr-os-custom Update ==="

# Symlinks (re-run)
log "Updating symlinks..."
bash "$HYPR_OS_DIR/scripts/setup/symlinks.sh" 2>>"$LOG_FILE"

# Services (re-enable in case of changes)
log "Updating services..."
bash "$HYPR_OS_DIR/scripts/setup/services.sh" 2>>"$LOG_FILE"

# Permissions
log "Setting permissions..."
bash "$HYPR_OS_DIR/scripts/setup/permissions.sh" 2>>"$LOG_FILE"

# Reload config
hyprctl reload 2>/dev/null || true
ags -r 2>/dev/null || true

log "=== Update complete ==="
