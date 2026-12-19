# Building Chatbox 1.25.1 for LoongArch64

Produced on a Loongson 3B6000, Debian forky/sid (la64v1.0, glibc), 24 CPUs.

## Component matrix

| Component | Version | Source | Why |
| --- | --- | --- | --- |
| Electron | 35.4.0 | `darkyzhou/electron-loong64` | no official loong64 Electron; app asks `^35.7.5` |
| Node | 24.22.2 | local Debian loong64 install | app `engines` wants 22.x; check disabled |
| pnpm | 10.33.0 | npm tarball | package manager used by the repo |
| esbuild | 0.27.2 | npm `@esbuild/linux-loong64` | native binary exists |
| Rollup | 4.57.1 | npm `@rollup/rollup-linux-loong64-gnu` | native binding exists |
| electron-vite | 4.0.1 | npm | main/preload/renderer build |
| Vite | 7.3.6 | npm | renderer build |
| libsql | 0.5.22 | `tursodatabase/libsql-js` | knowledge base / attachment RAG |
| sherpa-onnx | 1.13.8 | `k2-fsa/sherpa-onnx` | speech recognition |
| ONNX Runtime | 1.23.2 | Debian `libonnxruntime-dev` | sherpa backend |
| cmake | 4.4.5 | Debian (extracted) | libsql SQLite3MC + sherpa |

No source changes are needed for the JavaScript build: esbuild and Rollup both
publish loong64 native packages. The only build-time changes are:

- `.npmrc`: `engine-strict=false` (Node 24 instead of 22).
- `release/app/node_modules/libsql`: patched at runtime (see below).

## Why Electron 35.4.0

Chatbox 1.25.1 declares `electron ^35.7.5`. `darkyzhou/electron-loong64`
publishes 35.4.0 (and 37/39/42/43), but no 35.7.x. 35.4.0 is API-compatible
for this app; it starts, creates the window and the tray, and runs the
renderer normally. Newer Electron majors were not tried because the app pins
the 35.x line.

## libsql on loong64

`@libsql/client` is used by the knowledge base and session-attachment RAG.
`libsql` has no loong64 native binding, and it aborts the main process before
its own fallback runs:

1. `@neon-rs/load.currentTarget()` throws `unsupported Linux architecture: loong64`;
2. the loader only looks for `@libsql/linux-loong64-gnu` or a bundled
   `resources/libsql/linux-loong64-gnu.node`.

`scripts/20-patch-libsql.sh` wraps `currentTarget()` and replaces the direct
`require` with the upstream "missing target" fallback. The module then loads
with an empty native binding; the KB/RAG initialization logs an error and the
rest of the app keeps working.

## Build

```sh
export PREFIX=$HOME/chatbox-loong64
export NODE_WRAPPER=$HOME/bin/ns-run   # Debian externalized node builtins
./build-all.sh
```

Step by step:

```sh
./scripts/00-fetch.sh        # chatbox v1.25.1, Electron 35.4.0, pnpm
./scripts/10-install-deps.sh # root + release/app (--ignore-scripts)
./scripts/15-build-libsql.sh # libsql 0.5.22 Node binding
./scripts/20-patch-libsql.sh
./scripts/16-build-sherpa.sh # sherpa-onnx + Node addon
./scripts/30-build.sh        # electron-vite build
./scripts/40-assemble.sh     # Electron + resources/app + assets
./scripts/50-package.sh      # deb, tar.gz, tar.xz
```

### Node wrapper on Debian loong64

The Debian node package externalizes builtins to `/usr/share/nodejs`. Without
a bind mount, `node` aborts with
`Cannot load externalized builtin: internal/deps/undici/undici`. The 3B6000
uses `~/bin/ns-run` (user namespace + tmpfs + bind mount of a minimal
`/usr/share/nodejs`). `NODE_WRAPPER` makes every script use it. The pnpm
wrapper in `$PREFIX/bin/pnpm` also goes through it, so the recursive
`pnpm run build:main` calls work.

### install details

- `ELECTRON_SKIP_BINARY_DOWNLOAD=1`: Electron's install script would try to
  download an x64/loong64 asset that does not exist for 35.7.5. The runtime is
  supplied separately from the darkyzhou zip.
- `--ignore-scripts` skips `electron-rebuild` (no loong64 Electron headers) and
  sherpa's prebuilt-binary download.
- `release/app` is installed with `--ignore-workspace --prod`, mirroring
  electron-builder's `beforePack` `npm ci --omit=dev`.
- esbuild's loong64 binary and Rollup's loong64 binding are installed as
  optional dependencies; no manual native build is needed.

## libsql 0.5.22

`libsql` has no loong64 npm package. `scripts/15-build-libsql.sh` builds the
official Neon binding from `tursodatabase/libsql-js` v0.5.22:

- `libsql-ffi`'s bundled SQLite3MultipleCiphers adds `-msse4.2 -maes` on every
  non-ARM Linux; the script adds `loongarch64` to the exclusion list before
  `cargo build --release`;
- SQLite3MC needs cmake. If the system has none, extract Debian's
  `cmake`, `cmake-data`, `librhash1` and `libjsoncpp26` into
  `$PREFIX/toolchain/cmake` and the script will use it;
- the result (`liblibsql_js.so`, 9 MB) is installed as
  `release/app/node_modules/@libsql/linux-loong64-gnu/index.node`
  with a two-line `package.json`.

`scripts/20-patch-libsql.sh` is still needed: `@neon-rs/load`'s
`currentTarget()` throws for loong64 before the npm package is looked up.
The patch wraps it with `linux-loong64-gnu` and keeps the upstream
missing-target fallback.

Verified with `@libsql/client`: create table/insert/select, and the app
initializes `chatbox_kb.db`, `chatbox_session_rag.db` and
`chatbox_session_rag_vectors.db`.

## sherpa-onnx 1.13.8

The app pins `sherpa-onnx-node 1.13.8`. `scripts/16-build-sherpa.sh`:

- uses Debian's ONNX Runtime 1.23.2 headers/libs
  (`SHERPA_ONNX_USE_PRE_INSTALLED_ONNXRUNTIME_IF_AVAILABLE=ON` plus
  `SHERPA_ONNXRUNTIME_INCLUDE_DIR`/`LIB_DIR`), avoiding an x86/arm-only
  prebuilt download or a full ONNX Runtime build;
- builds the C++ core with `BUILD_SHARED_LIBS=ON` (TTS/espeak, C API; no
  Python/tests/binaries), then the `scripts/node-addon-api` addon with
  `cmake-js`;
- the addon CMakeLists normally runs `node -p require('node-addon-api')`;
  on this Debian node that needs the namespace wrapper, so the script replaces
  it with the installed path;
- installs `sherpa-onnx.node` plus `libsherpa-onnx-c-api.so`,
  `libonnxruntime.so.1.23.2` and Debian's `libonnx.so.1` under
  `release/app/node_modules/sherpa-onnx-linux-loong64/` (the addon uses
  `$ORIGIN` rpath, and its loader looks for `sherpa-onnx-linux-<arch>`).

The model itself (Qwen3-ASR 0.6B int8) is downloaded by the app on first use
from ModelScope; it is not part of the package.

## Assembly and packaging

`scripts/40-assemble.sh` does what `electron-builder --dir` would do for the
Linux target:

- copy the Electron distribution, rename `electron` to `chatbox`;
- put `release/app` (package.json, `dist`, `node_modules`) under
  `resources/app` (unpacked, so `asarUnpack` is unnecessary);
- copy `assets/` to `resources/assets` (electron-builder's
  `extraResources: ./assets/**`; the tray reads `resources/assets/icon.png`);
- create `chatbox.desktop`;
- chmod 4755 `chrome-sandbox`.

electron-builder itself was not used: its `beforePack` runs `npm ci`, and the
deb/AppImage targets rely on `app-builder-bin`/fpm binaries that have no
loong64 build. The deb and tarballs are produced directly with `dpkg-deb` and
`tar`.

Deb layout:

```
/opt/chatbox/{chatbox,resources/...}
/usr/bin/chatbox                     (exec wrapper)
/usr/share/applications/chatbox.desktop
/usr/share/icons/hicolor/{48,96,512,1024}x.../apps/chatbox.png
```

`chrome-sandbox` is root:root 4755 in the deb. The tar archives store numeric
owner 0 and the same mode.

## Verification

- `Chatbox --version` needs a display (Electron exits without `$DISPLAY`), so
  the runtime was verified under Xvfb (`Xvfb :99 -screen 0 1280x800x24 -ac`).
- The app starts, creates the tray, runs storage migrations and initializes.
- Chrome DevTools Protocol on port 9222 reports:
  `page "Chatbox Web App: AI Chat Online with GPT, Claude & More"` with the
  bundled `index.html`, i.e. the renderer loaded.
- The deb was extracted with `dpkg-deb -x` and the binary at
  `/opt/chatbox/chatbox` was started the same way; same result.
- Knowledge base and session-attachment RAG initialize and create their
  databases (no `databaseOpen is not a function`).
- `require('sherpa-onnx-node')` loads the addon and reports version 1.13.8;
  `OfflineRecognizer`/`Vad`/... are exported.
- The only remaining warning is pdfjs's optional `@napi-rs/canvas` probe,
  which Chatbox deliberately polyfills.
