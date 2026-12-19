#!/bin/bash
# Build main, preload and renderer with electron-vite.
set -euo pipefail
source "$(dirname "$0")/config.sh"
export PATH="$PREFIX/bin:$PATH"
export ELECTRON_SKIP_BINARY_DOWNLOAD=1
export NODE_OPTIONS="--max-old-space-size=8192"
# Be polite on a shared 24-core box: esbuild honours GOMAXPROCS.
export GOMAXPROCS="${GOMAXPROCS:-6}"
export UV_THREADPOOL_SIZE="${UV_THREADPOOL_SIZE:-6}"

cd "$APP_SRC"
run_node "$PNPM_HOME_DIR/bin/pnpm.cjs" --config.engine-strict=false run build
echo "built $APP_SRC/release/app/dist"
