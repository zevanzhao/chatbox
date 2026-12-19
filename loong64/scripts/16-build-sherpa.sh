#!/bin/bash
# Build sherpa-onnx 1.13.8 + its node-addon-api binding for loong64, and bundle
# it as sherpa-onnx-linux-loong64. ONNX Runtime is taken from Debian
# (libonnxruntime-dev 1.23.2) instead of downloading an x64/arm64 prebuilt.
set -euo pipefail
source "$(dirname "$0")/config.sh"

SHERPA="$SRC/sherpa-onnx"
[ -d "$SHERPA" ] || git clone --depth 1 --branch v1.13.8 \
  https://github.com/k2-fsa/sherpa-onnx.git "$SHERPA"

if ! command -v cmake >/dev/null 2>&1; then
  export PATH="$TOOLCHAIN/cmake/usr/bin:$PATH"
  export LD_LIBRARY_PATH="$TOOLCHAIN/cmake/usr/lib/loongarch64-linux-gnu:${LD_LIBRARY_PATH:-}"
fi
export CMAKE_BUILD_PARALLEL_LEVEL="${CMAKE_BUILD_PARALLEL_LEVEL:-6}"

# ONNX Runtime: use the system install, or the extracted Debian debs under
# $TOOLCHAIN/onnxruntime/root/usr.
if [ -f /usr/include/onnxruntime/onnxruntime_cxx_api.h ]; then
  ORT_INC=/usr/include/onnxruntime
  ORT_LIB=/usr/lib/loongarch64-linux-gnu
else
  ORT_INC="$TOOLCHAIN/onnxruntime/root/usr/include/onnxruntime"
  ORT_LIB="$TOOLCHAIN/onnxruntime/root/usr/lib/loongarch64-linux-gnu"
fi
export SHERPA_ONNXRUNTIME_INCLUDE_DIR="$ORT_INC"
export SHERPA_ONNXRUNTIME_LIB_DIR="$ORT_LIB"
export LD_LIBRARY_PATH="$ORT_LIB:${LD_LIBRARY_PATH:-}"

mkdir -p "$SHERPA/build"
cmake -S "$SHERPA" -B "$SHERPA/build" -DCMAKE_BUILD_TYPE=Release \
  -DBUILD_SHARED_LIBS=ON \
  -DCMAKE_INSTALL_PREFIX="$SHERPA/build/install" \
  -DSHERPA_ONNX_USE_PRE_INSTALLED_ONNXRUNTIME_IF_AVAILABLE=ON \
  -DSHERPA_ONNX_ENABLE_PYTHON=OFF \
  -DSHERPA_ONNX_ENABLE_TESTS=OFF \
  -DSHERPA_ONNX_ENABLE_BINARY=OFF \
  -DSHERPA_ONNX_ENABLE_C_API=ON \
  -DSHERPA_ONNX_ENABLE_WEBSOCKET=OFF \
  -DSHERPA_ONNX_ENABLE_PORTAUDIO=OFF
cmake --build "$SHERPA/build" -j"${CMAKE_BUILD_PARALLEL_LEVEL}"
cmake --install "$SHERPA/build"

ADDON="$SHERPA/scripts/node-addon-api"
cd "$ADDON"
run_node "$PNPM_HOME_DIR/bin/pnpm.cjs" add --ignore-workspace --ignore-scripts \
  --config.engine-strict=false node-addon-api cmake-js

# cmake-js runs `node -p require('node-addon-api')`; on this Debian node that
# needs the ns-run namespace. Use the installed path directly instead.
python3 - "$ADDON/CMakeLists.txt" <<'PY'
import sys
p = sys.argv[1]
s = open(p).read()
old = '''execute_process(
  COMMAND node -p "require('node-addon-api').include"
    WORKING_DIRECTORY ${CMAKE_SOURCE_DIR}
    OUTPUT_VARIABLE NODE_ADDON_API_DIR
)

string(REPLACE "\\n" "" NODE_ADDON_API_DIR ${NODE_ADDON_API_DIR})
string(REPLACE "\\"" "" NODE_ADDON_API_DIR ${NODE_ADDON_API_DIR})'''
new = 'set(NODE_ADDON_API_DIR "${CMAKE_SOURCE_DIR}/node_modules/node-addon-api")'
if old in s:
    open(p, "w").write(s.replace(old, new))
    print("patched", p)
PY

export SHERPA_ONNX_INSTALL_DIR="$SHERPA/build/install"
run_node node_modules/cmake-js/bin/cmake-js compile \
  --cmake-path "$(command -v cmake)" --log-level info

DEST="$APP_SRC/release/app/node_modules/sherpa-onnx-linux-loong64"
mkdir -p "$DEST"
cp build/Release/sherpa-onnx.node "$DEST/"
cp "$SHERPA/build/install/lib/libsherpa-onnx-c-api.so" "$DEST/"
cp "$SHERPA/build/install/lib/libonnxruntime.so.1.23.2" "$DEST/"
ln -sf libonnxruntime.so.1.23.2 "$DEST/libonnxruntime.so.1.23"
# Debian's onnxruntime links against libonnx.so.1 (libonnx1l).
cp /usr/lib/loongarch64-linux-gnu/libonnx.so.1 "$DEST/" 2>/dev/null || true
echo "installed $DEST"
