#!/usr/bin/env sh
set -e
DEST="$HOME/.local/share/relay"
BIN="$HOME/.local/bin"
rm -rf "$DEST" && mkdir -p "$DEST" "$BIN"
cp -R "$(cd "$(dirname "$0")" && pwd)"/* "$DEST"/
chmod +x "$DEST/relay"
ln -sf "$DEST/relay" "$BIN/relay"
echo "Relay installed to $DEST. Run: relay start"