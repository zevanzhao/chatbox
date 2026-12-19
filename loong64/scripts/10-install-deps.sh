#!/bin/bash
# Install the workspace and the packaged app's production dependencies.
set -euo pipefail
source "$(dirname "$0")/config.sh"
export PATH="$PREFIX/bin:$PATH"
export ELECTRON_SKIP_BINARY_DOWNLOAD=1

# The app asks for Node 22.x; the build uses the system Node 24. The install
# otherwise refuses with ERR_PNPM_UNSUPPORTED_ENGINE.
grep -q '^engine-strict=false$' "$APP_SRC/.npmrc" || echo 'engine-strict=false' >> "$APP_SRC/.npmrc"

# Dev/build dependencies. --ignore-scripts skips electron's (x64) download and
# native rebuilds; the needed binaries (esbuild, rollup, sass) are pure JS or
# arrive as optionalDependencies.
cd "$APP_SRC"
run_node "$PNPM_HOME_DIR/bin/pnpm.cjs" install --ignore-scripts \
  --config.node-linker=hoisted --config.engine-strict=false \
  --network-concurrency=6 --child-concurrency=2

# Runtime dependencies that are copied into resources/app. Keep this outside
# the pnpm workspace (release/app has its own package.json/package-lock).
cd "$APP_SRC/release/app"
run_node "$PNPM_HOME_DIR/bin/pnpm.cjs" install --prod --ignore-scripts \
  --ignore-workspace --config.node-linker=hoisted --config.engine-strict=false \
  --config.confirm-modules-purge=false --network-concurrency=6

echo "dependencies installed"
