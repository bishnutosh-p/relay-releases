#!/usr/bin/env sh
set -e

REPO="bishnutosh-p/relay-releases"
DEST="$HOME/.local/share/relay"
BIN="$HOME/.local/bin"
DATA_DIR="$HOME/.relay"
VERSION_FILE="$DEST/.relay-version"
TMP_ZIP="/tmp/relay-latest.zip"

OS="$(uname -s | tr '[:upper:]' '[:lower:]')"
case "$OS" in
  darwin) PATTERN="darwin" ;;
  *)      PATTERN="linux" ;;
esac

get_installed_version() {
  if [ -f "$VERSION_FILE" ]; then
    tr -d '[:space:]' < "$VERSION_FILE"
    return
  fi
  if [ -f "$DEST/package.json" ]; then
    VER="$(grep -oE '"version"[[:space:]]*:[[:space:]]*"[^"]+"' "$DEST/package.json" | head -n 1 | cut -d'"' -f4)"
    if [ -n "$VER" ]; then
      echo "v$VER"
      return
    fi
  fi
  echo ""
}

register_protocol_handler() {
  if [ "$OS" = "linux" ]; then
    APP_DIR="$HOME/.local/share/applications"
    mkdir -p "$APP_DIR"
    cat > "$APP_DIR/relay-handler.desktop" <<EOF
[Desktop Entry]
Name=Relay
Exec=$DEST/relay %u
Type=Application
Terminal=true
NoDisplay=true
MimeType=x-scheme-handler/relay;
EOF
    if command -v xdg-mime >/dev/null 2>&1; then
      xdg-mime default relay-handler.desktop x-scheme-handler/relay || true
    fi
  fi
}

unregister_protocol_handler() {
  rm -f "$HOME/.local/share/applications/relay-handler.desktop"
}

install_relay() {
  LABEL="$1"
  URL="$(echo "$RELEASE_JSON" | grep -oE "https://[^\"]+${PATTERN}[^\"]*\.zip" | head -n 1)"
  if [ -z "$URL" ]; then
    echo "No matching ${PATTERN} release asset found for ${LATEST}." >&2
    exit 1
  fi

  echo "$LABEL ($LATEST)..."
  curl -fsSL "$URL" -o "$TMP_ZIP"

  rm -rf "$DEST" && mkdir -p "$DEST" "$BIN"
  unzip -qo "$TMP_ZIP" -d "$DEST"
  rm -f "$TMP_ZIP"
  chmod +x "$DEST/relay"
  ln -sf "$DEST/relay" "$BIN/relay"
  printf '%s' "$LATEST" > "$VERSION_FILE"
  register_protocol_handler
  echo "Relay $LATEST ready at $DEST"
}

uninstall_relay() {
  echo "Uninstalling Relay from $DEST..."
  unregister_protocol_handler
  rm -rf "$DEST"
  rm -f "$BIN/relay"
  if [ -d "$DATA_DIR" ]; then
    printf "Also delete local Relay data (%s)? [y/N]: " "$DATA_DIR"
    read -r RM_DATA < /dev/tty || RM_DATA="n"
    case "$RM_DATA" in
      [Yy]*) rm -rf "$DATA_DIR"; echo "Removed $DATA_DIR" ;;
    esac
  fi
  echo "Relay has been uninstalled."
}

echo "Checking latest Relay release on GitHub..."
RELEASE_JSON="$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest")"
LATEST="$(echo "$RELEASE_JSON" | grep -oE '"tag_name"[[:space:]]*:[[:space:]]*"[^"]+"' | head -n 1 | cut -d'"' -f4)"
INSTALLED="$(get_installed_version)"

NO_START="${RELAY_NO_START:-0}"

if [ ! -x "$DEST/relay" ]; then
  install_relay "Installing Relay"
  if [ "$NO_START" = "1" ]; then exit 0; fi
  echo "Starting Relay..."
  exec "$DEST/relay" start --app
fi

if [ -n "$INSTALLED" ] && [ "$INSTALLED" != "$LATEST" ]; then
  echo "Update available: $INSTALLED -> $LATEST"
  install_relay "Updating Relay"
  if [ "$NO_START" = "1" ]; then exit 0; fi
  echo "Starting Relay..."
  exec "$DEST/relay" start --app
fi

if [ "$NO_START" = "1" ]; then
  register_protocol_handler
  echo "Relay ${INSTALLED:-$LATEST} is already installed (up to date)."
  exit 0
fi

echo ""
echo "Relay ${INSTALLED:-$LATEST} is already installed (up to date) at $DEST"
echo "  [1] Launch Relay (default)"
echo "  [2] Reinstall / repair ($LATEST)"
echo "  [3] Uninstall Relay"
echo "  [q] Exit"
printf "Choose an option [1/2/3/q]: "
read -r CHOICE < /dev/tty || CHOICE="1"

case "$CHOICE" in
  2)
    install_relay "Reinstalling Relay"
    echo "Starting Relay..."
    exec "$DEST/relay" start --app
    ;;
  3)
    uninstall_relay
    ;;
  q|Q)
    echo "No changes made."
    ;;
  *)
    echo "Starting Relay..."
    exec "$DEST/relay" start --app
    ;;
esac
