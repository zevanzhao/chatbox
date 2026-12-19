#!/bin/bash
# Build the .deb, tar.gz and tar.xz.
# Usage: pack-deb.sh <version> <stage-app-dir> <out-dir> [arch]
set -euo pipefail
VER="${1:?version}"; APP="${2:?stage app dir}"; OUT="${3:?out dir}"; ARCH="${4:-loong64}"
NAME=chatbox
ASSETS="${ASSETS_DIR:-$APP/resources/assets}"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK/DEBIAN" "$WORK/opt" "$WORK/usr/bin" \
  "$WORK/usr/share/applications" \
  "$WORK/usr/share/icons/hicolor/48x48/apps" \
  "$WORK/usr/share/icons/hicolor/96x96/apps" \
  "$WORK/usr/share/icons/hicolor/512x512/apps" \
  "$WORK/usr/share/icons/hicolor/1024x1024/apps" \
  "$WORK/usr/share/doc/$NAME"
cp -a "$APP" "$WORK/opt/$NAME"
chmod 4755 "$WORK/opt/$NAME/chrome-sandbox"
cat > "$WORK/usr/bin/$NAME" <<'WRAP'
#!/bin/sh
exec /opt/chatbox/chatbox "$@"
WRAP
chmod 755 "$WORK/usr/bin/$NAME"
cat > "$WORK/usr/share/applications/chatbox.desktop" <<'DESK'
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
for s in 48 96 512 1024; do
  src="$ASSETS/icons/${s}x${s}.png"
  [ -f "$src" ] || src="$APP/resources/assets/icons/${s}x${s}.png"
  [ -f "$src" ] && install -m644 "$src" "$WORK/usr/share/icons/hicolor/${s}x${s}/apps/chatbox.png"
done
cat > "$WORK/usr/share/doc/$NAME/copyright" <<'CPR'
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: Chatbox
Source: https://github.com/chatboxai/chatbox
Files: *
Copyright: Chatbox contributors
License: GPL-3.0
 On Debian systems the full text of the GNU General Public License version 3
 can be found in /usr/share/common-licenses/GPL-3.
CPR
SIZE="$(du -sk "$WORK/opt" | awk '{print $1}')"
cat > "$WORK/DEBIAN/control" <<CTRL
Package: $NAME
Version: $VER
Section: utils
Priority: optional
Architecture: $ARCH
Maintainer: zevanzhao <yafanzhao@163.com>
Installed-Size: $SIZE
Depends: libgtk-3-0t64 | libgtk-3-0, libnotify4, libnss3, libxss1, libxtst6, libatspi2.0-0t64 | libatspi2.0-0, libuuid1, libsecret-1-0, libgbm1, libasound2t64 | libasound2, libcups2t64 | libcups2, libdrm2, libxcomposite1, libxdamage1, libxrandr2, libxkbcommon0, libpango-1.0-0, libcairo2, libglib2.0-0t64 | libglib2.0-0, libx11-6, libxcb1, libexpat1, libdbus-1-3, libxfixes3, libxi6, libxcursor1, libxinerama1, libxrender1, libxext6
Homepage: https://chatboxai.app
Description: Desktop client for multiple AI models (LoongArch64 build)
 Chatbox is a desktop client for multiple cutting-edge AI models.
 This package contains a native LoongArch64 (loong64) build produced
 from the v$VER source tree with the loong64 Electron runtime.
CTRL
mkdir -p "$OUT"
dpkg-deb --build --root-owner-group "$WORK" "$OUT/${NAME}_${VER}_${ARCH}.deb" >/dev/null
echo "built $OUT/${NAME}_${VER}_${ARCH}.deb"
