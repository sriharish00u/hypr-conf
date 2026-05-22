#!/usr/bin/env bash
set -euo pipefail

SHARE_DIR="/tmp/hypr-os-share"
mkdir -p "$SHARE_DIR"

usage() {
    echo "Usage: $0 {--file PATH|--dir PATH|--qr|--local-server}"
    exit 1
}

local_server() {
    local file="$1"
    local ip
    ip=$(ip route get 1 | awk '{print $7; exit}')
    cp "$file" "$SHARE_DIR/"
    notify-send "Sharing" "http://$ip:8080/$(basename "$file")"
    python3 -m http.server 8080 --directory "$SHARE_DIR"
}

qr_send() {
    local file="$1"
    local ip
    ip=$(ip route get 1 | awk '{print $7; exit}')
    qrencode -t utf8 "http://$ip:8080/$(basename "$file")"
    python3 -m http.server 8080 --directory "$(dirname "$file")"
}

case "${1:-}" in
    --file)
        if command -v warpinator &>/dev/null; then
            warpinator-send "${2:-}" &
        else
            local_server "${2:-}"
        fi
        ;;
    --dir)
        local_server "${2:-.}"
        ;;
    --qr)
        qr_send "${2:-}"
        ;;
    --local-server)
        local_server "${2:-$HOME/hypr-os-custom}"
        ;;
    *)
        usage
        ;;
esac
