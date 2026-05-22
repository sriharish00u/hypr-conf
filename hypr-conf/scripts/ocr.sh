#!/usr/bin/env bash
set -euo pipefail

# OCR: grim+slurp→tesseract→wl-copy
# BUG FIX: graceful abort on slurp cancel, validate OCR output, cleanup on signal

TEMP=$(mktemp -p /tmp ocr-XXXXXX.png)
trap 'rm -f "$TEMP"' EXIT

if ! grim -g "$(slurp 2>/dev/null)" "$TEMP" 2>/dev/null; then
    notify-send "OCR" "Cancelled" -i dialog-information
    exit 0
fi

TEXT=$(tesseract "$TEMP" stdout 2>/dev/null | sed '/^[[:space:]]*$/d' || true)

if [ -z "$TEXT" ]; then
    notify-send "OCR" "No text detected" -i dialog-warning
    exit 0
fi

echo "$TEXT" | wl-copy
notify-send "OCR Complete" "${TEXT:0:200}" -i accessory-text-editor
echo "$TEXT"
