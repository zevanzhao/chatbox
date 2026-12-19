#!/bin/bash
set -euo pipefail
source "$(dirname "$0")/config.sh"
HERE="$(cd "$(dirname "$0")" && pwd)"

OUTDIR="$OUT/$CHATBOX_VERSION"
mkdir -p "$OUTDIR"

bash "$HERE/pack-deb.sh" "$CHATBOX_VERSION" "$STAGE" "$OUTDIR"
bash "$HERE/pack-tar.sh" "$CHATBOX_VERSION" "$STAGE" "$OUTDIR"
( cd "$OUTDIR" && sha256sum ./*.deb ./*.tar.gz ./*.tar.xz > SHA256SUMS )
ls -lh "$OUTDIR"
