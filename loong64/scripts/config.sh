#!/bin/bash
# Common paths for the Chatbox 1.25.1 LoongArch64 build.
set -euo pipefail

export CHATBOX_VERSION="${CHATBOX_VERSION:-1.25.1}"
export ELECTRON_VERSION="${ELECTRON_VERSION:-35.4.0}"
export PNPM_VERSION="${PNPM_VERSION:-10.33.0}"

export PREFIX="${PREFIX:-$HOME/chatbox-loong64}"
export SRC="$PREFIX/src"
export TOOLCHAIN="$PREFIX/toolchain"
export OUT="$PREFIX/out"
export APP_SRC="$SRC/chatbox"
export STAGE="$PREFIX/stage/Chatbox"

mkdir -p "$SRC" "$TOOLCHAIN" "$OUT" "$PREFIX/stage"

export ELECTRON_DIR="$TOOLCHAIN/electron-$ELECTRON_VERSION"
export PNPM_HOME_DIR="$TOOLCHAIN/pnpm"

# Debian's node needs an unshare wrapper for /usr/share/nodejs on this machine;
# set NODE_WRAPPER to e.g. ~/bin/ns-run (empty on a normal node install).
export NODE_WRAPPER="${NODE_WRAPPER:-}"
run_node() {
  if [ -n "$NODE_WRAPPER" ]; then "$NODE_WRAPPER" node "$@"; else node "$@"; fi
}
