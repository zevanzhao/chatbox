#!/bin/bash
# Install a per-user Chatbox launcher that works around a machine-specific
# GBM/DMA-BUF problem, without changing the packaged application defaults.
#
# Usage:
#   ./local-gpu-workaround.sh                 # --disable-gpu-compositing
#   ./local-gpu-workaround.sh disable-gpu     # CHATBOX_DISABLE_GPU=1
#
# It writes ~/.local/bin/chatbox and a desktop entry override. Make sure
# ~/.local/bin comes before /usr/bin in PATH.
set -euo pipefail

MODE="${1:-compositing}"
BIN="${CHATBOX_BIN:-/opt/chatbox/chatbox}"
case "$MODE" in
  compositing)
    RUN='exec "$BIN" --disable-gpu-compositing "$@"'
    ;;
  disable-gpu)
    RUN='exec env CHATBOX_DISABLE_GPU=1 "$BIN" "$@"'
    ;;
  *)
    echo "usage: $0 [compositing|disable-gpu]" >&2
    exit 1
    ;;
esac

mkdir -p "$HOME/.local/bin" "$HOME/.local/share/applications"

cat > "$HOME/.local/bin/chatbox" <<EOF
#!/bin/sh
BIN="$BIN"
$RUN
EOF
chmod +x "$HOME/.local/bin/chatbox"

cat > "$HOME/.local/share/applications/chatbox.desktop" <<EOF
[Desktop Entry]
Name=Chatbox
Comment=Desktop client for multiple AI models
Exec=$HOME/.local/bin/chatbox %U
Terminal=false
Type=Application
Icon=chatbox
Categories=Development;Utility;
StartupWMClass=Chatbox
EOF

echo "installed $HOME/.local/bin/chatbox (mode: $MODE)"
echo "installed $HOME/.local/share/applications/chatbox.desktop"
echo
echo "Check that ~/.local/bin is before /usr/bin in PATH:"
echo "  echo \$PATH"
echo "Then run: chatbox"
