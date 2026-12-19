#!/bin/bash
# Fetch the Chatbox source, the loong64 Electron runtime and pnpm.
set -euo pipefail
source "$(dirname "$0")/config.sh"

# Upstream source (depth 1 is enough; the build does not need history).
[ -d "$APP_SRC" ] || git clone --depth 1 --branch "v$CHATBOX_VERSION" \
  https://github.com/chatboxai/chatbox.git "$APP_SRC"

# Electron 35.4.0 loong64 from darkyzhou/electron-loong64. There is no 35.7.x.
ELECTRON_ZIP="$TOOLCHAIN/electron-v$ELECTRON_VERSION-linux-loong64.zip"
if [ ! -x "$ELECTRON_DIR/electron" ]; then
  if [ ! -f "$ELECTRON_ZIP" ]; then
    curl -fL --retry 3 -o "$ELECTRON_ZIP" \
      "https://github.com/darkyzhou/electron-loong64/releases/download/v$ELECTRON_VERSION/electron-v$ELECTRON_VERSION-linux-loong64.zip"
  fi
  echo "37d95342b35c20e36f85ef3cccf8d714e83ca8fd58f8413b0b6b46b251a0f47d  $ELECTRON_ZIP" | sha256sum -c -
  rm -rf "$ELECTRON_DIR"; mkdir -p "$ELECTRON_DIR"
  unzip -q "$ELECTRON_ZIP" -d "$ELECTRON_DIR"
  chmod +x "$ELECTRON_DIR/electron" "$ELECTRON_DIR/chrome-sandbox" "$ELECTRON_DIR/chrome_crashpad_handler"
fi

# pnpm (the tarball is a plain CLI; it runs under node).
if [ ! -f "$PNPM_HOME_DIR/bin/pnpm.cjs" ]; then
  PNPM_TGZ="$TOOLCHAIN/pnpm-$PNPM_VERSION.tgz"
  [ -f "$PNPM_TGZ" ] || curl -fL --retry 3 -o "$PNPM_TGZ" \
    "https://registry.npmjs.org/pnpm/-/pnpm-$PNPM_VERSION.tgz"
  echo "bfcc1bcbad279b13a516c446a75b3c58b6904b45d57a1951411015e50b751a80  $PNPM_TGZ" | sha256sum -c -
  rm -rf "$PNPM_HOME_DIR"; mkdir -p "$PNPM_HOME_DIR"
  tar -xzf "$PNPM_TGZ" -C "$PNPM_HOME_DIR" --strip-components=1
fi

# pnpm runs package scripts as `pnpm ...`; provide a wrapper on PATH.
mkdir -p "$PREFIX/bin"
cat > "$PREFIX/bin/pnpm" <<WRAP
#!/bin/sh
exec ${NODE_WRAPPER:+$NODE_WRAPPER }node "$PNPM_HOME_DIR/bin/pnpm.cjs" "\$@"
WRAP
chmod +x "$PREFIX/bin/pnpm"

echo "sources/runtime ready under $PREFIX"
