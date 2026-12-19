# Chatbox 1.25.1 for LoongArch64

Native loong64 build of [Chatbox](https://github.com/chatboxai/chatbox) 1.25.1,
produced on a Loongson 3B6000 (Debian forky/sid, la64v1.0).

- Electron: 35.4.0 loong64 (darkyzhou/electron-loong64)
- Node: 24.22.2 (the app's `engines` asks for 22.x; the check is disabled)
- pnpm: 10.33.0
- Bundler: electron-vite 4 / Vite 7.3.6 with native esbuild 0.27.2 and
  Rollup 4.57.1 loong64 bindings
- libsql: 0.5.22 Node binding (Neon) built from source
- sherpa-onnx: 1.13.8 (Node addon built from source) with Debian's
  ONNX Runtime 1.23.2

## Artifacts

| File | Size | SHA-256 |
| --- | --- | --- |
| `chatbox_1.25.1_loong64.deb` | 102,785,408 | `6dbff645c20dd06de06a2e31dae4fc67d403226b6512eb3353d4e76f103ee6cc` |
| `chatbox-linux-loong64-1.25.1.tar.gz` | 155,572,743 | `4db0fd948406e4da7768ef5f568554e61257b0272010f8def8faad12691f9588` |
| `chatbox-linux-loong64-1.25.1.tar.xz` | 103,125,896 | `ed2ac7ad3c7582e05dad5c99e4a4e4018d265da60f0353116e38471a0595b8c9` |

## What works

- Chat UI, sessions, providers, streaming, tools, MCP
- Knowledge base (libsql local DB + vectors)
- Large session attachments (chunked indexing / RAG)
- Speech input (sherpa-onnx / Qwen3-ASR; the model is downloaded on first use)
- Desktop integration: window, tray, desktop entry, icons, protocol handler

## Install

```sh
sudo dpkg -i chatbox_1.25.1_loong64.deb
# or
tar -xJf chatbox-linux-loong64-1.25.1.tar.xz
./Chatbox/chatbox
```

The deb installs to `/opt/chatbox` with a `/usr/bin/chatbox` wrapper, desktop
entry and hicolor icons. `chrome-sandbox` is installed setuid root; for the
standalone archive, if the sandbox complains, either run
`sudo chown root:root Chatbox/chrome-sandbox && sudo chmod 4755 Chatbox/chrome-sandbox`
or start with `--no-sandbox`.

## Known limitations

- `@napi-rs/canvas` is intentionally absent. Chatbox only extracts PDF text and
  installs `DOMMatrix`/`Path2D`/`ImageData` polyfills; the warning is cosmetic.
- Built against Electron 35.4.0 although the app asks for `^35.7.5`; there is
  no 35.7.x loong64 build.
- Built with Node 24.22.2 although `engines` asks for 22.x.
- Tray icon needs a desktop environment with status-icon support.
- `electron-updater` should not be used: official updates contain only
  x64/arm64 assets.
- The first speech use downloads the Qwen3-ASR 0.6B int8 model (large); CPU
  inference speed depends on the machine.

## Build

See [docs/BUILD-loong64.md](docs/BUILD-loong64.md). Results:
[docs/STATUS.md](docs/STATUS.md).
