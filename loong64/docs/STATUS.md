# Build status

Built on 2026-12-19 on a Loongson 3B6000:

- Debian forky/sid, la64v1.0, glibc
- Electron 35.4.0 loong64 (`darkyzhou/electron-loong64`)
- Node 24.22.2, pnpm 10.33.0
- electron-vite 4.0.1 / Vite 7.3.6
- esbuild 0.27.2 and Rollup 4.57.1 with native loong64 binaries
- libsql 0.5.22 Node binding (Neon) built from source
- sherpa-onnx 1.13.8 Node addon + Debian ONNX Runtime 1.23.2

## Verification

| Check | Result |
| --- | --- |
| Renderer build | `release/app/dist/{main,preload,renderer}` built |
| Electron runtime | `electron --version` → `v35.4.0` |
| App start under Xvfb | window, tray, `initializeApp`, storage migrations |
| Renderer loaded | CDP page `Chatbox Web App: AI Chat Online with GPT, Claude & More` |
| libsql standalone | `create table` / `insert` / `select` → row returned |
| Knowledge base | `[KB] Database initialized`; `chatbox_kb.db` created |
| Session attachment RAG | `Initialized successfully`; `chatbox_session_rag*.db` created |
| sherpa-onnx addon | `require('sherpa-onnx-node')` loads; `version` = 1.13.8 |
| deb layout | `/opt/chatbox`, `/usr/bin/chatbox`, desktop entry, icons |
| `chrome-sandbox` | `-rwsr-xr-x root/root` (4755) in the deb |
| deb-extracted app | starts under Xvfb; KB/RAG initialize; no fatal errors |

## Artifacts (SHA-256)

```
66a9b69ca392bdb79a550f9cd7ae5012d077bb8f398a826571289db066daaee2  chatbox_1.25.1_loong64.deb                   (109380556 bytes)
51587718a7fbc3cea6a013d93db3b374cdd28ba3c885fd50dda1a5350e83e840  chatbox-linux-loong64-1.25.1.tar.gz          (165207514 bytes)
f0016835a6d7277403f53a206769a3f4647d2aff3122c6d48a6cde11b184c543  chatbox-linux-loong64-1.25.1.tar.xz          (109436924 bytes)
```

## How the two native modules are provided

- **libsql**: `libsql-js` v0.5.22 (Rust/Neon) built for loong64 after teaching
  SQLite3MultipleCiphers's cmake not to add `-msse4.2 -maes`; installed as
  `@libsql/linux-loong64-gnu`.
- **sherpa-onnx**: v1.13.8 C++ core linked against Debian's ONNX Runtime
  1.23.2, plus the `node-addon-api` addon; bundled with
  `libsherpa-onnx-c-api.so`, `libonnxruntime.so.1.23` and `libonnx.so.1` under
  `sherpa-onnx-linux-loong64/`.

## Notes / limitations

- `@napi-rs/canvas` remains absent on purpose: it is only pdfjs's optional
  probe; Chatbox extracts PDF text with polyfills and does not render pages.
- Electron 35.4.0 is used although the app asks for `^35.7.5`; there is no
  35.7.x loong64 build.
- Node 24 is used although `engines` asks for 22.x (`engine-strict=false`).
- Speech downloads the Qwen3-ASR 0.6B int8 model on first use; CPU inference
  speed depends on the machine.
- electron-builder is not used (no loong64 `app-builder-bin`/fpm); packaging is
  done with `dpkg-deb` and `tar`.
- `electron-updater` must not be used with official releases (no loong64
  assets).
