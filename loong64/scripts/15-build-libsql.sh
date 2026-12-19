#!/bin/bash
# Build the libsql 0.5.22 Node binding (Neon) for loong64 and install it as
# @libsql/linux-loong64-gnu. libsql has no loong64 npm prebuilt.
set -euo pipefail
source "$(dirname "$0")/config.sh"

LIB="$SRC/libsql-js"
[ -d "$LIB" ] || git clone --depth 1 --branch v0.5.22 \
  https://github.com/tursodatabase/libsql-js.git "$LIB"
cd "$LIB"

# cmake is needed by libsql-ffi's SQLite3MultipleCiphers. If the system has no
# cmake, extract Debian's packages into $TOOLCHAIN/cmake (see BUILD-loong64.md).
if ! command -v cmake >/dev/null 2>&1; then
  export PATH="$TOOLCHAIN/cmake/usr/bin:$PATH"
  export LD_LIBRARY_PATH="$TOOLCHAIN/cmake/usr/lib/loongarch64-linux-gnu:${LD_LIBRARY_PATH:-}"
fi
export CARGO_BUILD_JOBS="${CARGO_BUILD_JOBS:-6}"
export CMAKE_BUILD_PARALLEL_LEVEL="${CMAKE_BUILD_PARALLEL_LEVEL:-6}"

cargo fetch

# SQLite3MultipleCiphers only skips -msse4.2/-maes for arm; add loongarch.
CM=$(find "$HOME/.cargo/registry/src" -path '*libsql-ffi-0.9.23/bundled/SQLite3MultipleCiphers/CMakeLists.txt' | head -1)
python3 - "$CM" <<'PY'
import sys
p = sys.argv[1]
s = open(p).read()
old = '''  if (CMAKE_SYSTEM_PROCESSOR STREQUAL "aarch64"
      OR CMAKE_SYSTEM_PROCESSOR STREQUAL "arm64"
      OR CMAKE_SYSTEM_PROCESSOR STREQUAL "armv7"
      OR CMAKE_SYSTEM_PROCESSOR STREQUAL "arm")'''
new = '''  if (CMAKE_SYSTEM_PROCESSOR STREQUAL "aarch64"
      OR CMAKE_SYSTEM_PROCESSOR STREQUAL "arm64"
      OR CMAKE_SYSTEM_PROCESSOR STREQUAL "armv7"
      OR CMAKE_SYSTEM_PROCESSOR STREQUAL "arm"
      OR CMAKE_SYSTEM_PROCESSOR STREQUAL "loongarch64"
      OR CMAKE_SYSTEM_PROCESSOR STREQUAL "loongarch"
      OR CMAKE_SYSTEM_PROCESSOR STREQUAL "loong64")'''
if old in s:
    open(p, "w").write(s.replace(old, new))
    print("patched", p)
else:
    print("already patched or unexpected layout:", p)
PY

cargo build --release

DEST="$APP_SRC/release/app/node_modules/@libsql/linux-loong64-gnu"
mkdir -p "$DEST"
cp target/release/liblibsql_js.so "$DEST/index.node"
cat > "$DEST/package.json" <<'JSON'
{"name":"@libsql/linux-loong64-gnu","version":"0.5.22","main":"index.node","files":["index.node"]}
JSON
echo "installed $DEST/index.node"
