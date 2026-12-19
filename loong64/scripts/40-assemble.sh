#!/bin/bash
# Assemble Electron + the built app into $STAGE.
set -euo pipefail
source "$(dirname "$0")/config.sh"

rm -rf "$STAGE"
mkdir -p "$(dirname "$STAGE")"
cp -a "$ELECTRON_DIR" "$STAGE"
cd "$STAGE"
mv electron chatbox
rm -f resources/default_app.asar

mkdir -p resources/app
cp -a "$APP_SRC/release/app/package.json" resources/app/
cp -a "$APP_SRC/release/app/dist" resources/app/
cp -a "$APP_SRC/release/app/node_modules" resources/app/

# Keep the package small; source maps and bundle stats are not needed at runtime.
find resources/app/dist -name '*.map' -delete
rm -f resources/app/dist/*/stats.html

# electron-builder.yml has `extraResources: ./assets/**`.
mkdir -p resources/assets
cp -a "$APP_SRC/assets/." resources/assets/

# Tray/window icon (getAssetPath('icon.png') -> resources/assets/icon.png).
cp "$APP_SRC/assets/icons/512x512.png" chatbox.png
cat > chatbox.desktop <<'DESK'
[Desktop Entry]
Name=Chatbox
Comment=Desktop client for multiple AI models
Exec=chatbox %U
Terminal=false
Type=Application
Icon=chatbox
Categories=Development;Utility;
StartupWMClass=Chatbox
DESK

chmod 4755 chrome-sandbox
du -sh "$STAGE"
