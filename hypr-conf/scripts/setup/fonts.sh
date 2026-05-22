#!/usr/bin/env bash
set -euo pipefail

FONT_DIR="$HOME/.local/share/fonts"
mkdir -p "$FONT_DIR"

echo "Installing Mona Sans..."
MONA_URL="https://github.com/github/mona-sans/releases/latest/download/MonaSans.zip"
TMP_DIR=$(mktemp -d)
curl -L "$MONA_URL" -o "$TMP_DIR/mona.zip" 2>/dev/null
unzip -qo "$TMP_DIR/mona.zip" -d "$TMP_DIR/mona" 2>/dev/null
cp "$TMP_DIR/mona/"*.ttf "$FONT_DIR/" 2>/dev/null || true

echo "Installing JetBrains Mono Nerd..."
JB_URL="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip"
curl -L "$JB_URL" -o "$TMP_DIR/jetbrains.zip" 2>/dev/null
unzip -qo "$TMP_DIR/jetbrains.zip" -d "$TMP_DIR/jetbrains" 2>/dev/null
cp "$TMP_DIR/jetbrains/"*.ttf "$FONT_DIR/" 2>/dev/null || true

rm -rf "$TMP_DIR"

fc-cache -f "$FONT_DIR"
echo "Fonts installed. Run: fc-cache -fv"
