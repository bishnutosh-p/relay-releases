#!/usr/bin/env sh
set -e

REPO="bishnutosh-p/relay-releases"
DEST="$HOME/.local/share/relay"
BIN="$HOME/.local/bin"
TMP_ZIP="/tmp/relay-latest.zip"

OS="$(uname -s | tr '[:upper:]' '[:lower:]')"
case "$OS" in
  darwin) PATTERN="darwin" ;;
  *)      PATTERN="linux" ;;
esac

echo "Fetching latest Relay release from GitHub..."
URL="$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest" | grep -oE "https://[^\"]+${PATTERN}[^\"]*\.zip" | head -n 1)"
if [ -z "$URL" ]; then
  URL="$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest" | grep -oE 'https://[^"]+\.zip' | head -n 1)"
fi
if [ -z "$URL" ]; then
  echo "No matching release asset found." >&2
  exit 1
fi

echo "Downloading $URL..."
curl -fsSL "$URL" -o "$TMP_ZIP"

rm -rf "$DEST" && mkdir -p "$DEST" "$BIN"
unzip -qo "$TMP_ZIP" -d "$DEST"
rm -f "$TMP_ZIP"
chmod +x "$DEST/relay"
ln -sf "$DEST/relay" "$BIN/relay"

echo "Relay installed to $DEST"
echo "Starting Relay..."
exec "$DEST/relay" start --app
