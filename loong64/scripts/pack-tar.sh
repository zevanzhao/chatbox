#!/bin/bash
# Usage: pack-tar.sh <version> <stage-app-dir> <out-dir>
set -euo pipefail
VER="${1:?version}"; APP="${2:?stage app dir}"; OUT="${3:?out dir}"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
cp -a "$APP" "$WORK/Chatbox"
chmod 4755 "$WORK/Chatbox/chrome-sandbox"
mkdir -p "$OUT"
tar --owner=0 --group=0 -czf "$OUT/chatbox-linux-loong64-$VER.tar.gz" -C "$WORK" Chatbox
tar --owner=0 --group=0 -cJf "$OUT/chatbox-linux-loong64-$VER.tar.xz" -C "$WORK" Chatbox
cp -f "$OUT/chatbox-linux-loong64-$VER.tar.gz" "$OUT/chatbox-linux-loong64.tar.gz"
echo "built $OUT/chatbox-linux-loong64-$VER.tar.gz and .tar.xz"
