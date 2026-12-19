# Chatbox 1.25.1 for LoongArch64

Native loong64 build of [Chatbox](https://github.com/chatboxai/chatbox) 1.25.1,
produced on a Loongson 3B6000 (Debian forky/sid, la64v1.0).

- Electron: 35.4.0 loong64 (darkyzhou/electron-loong64)
- Node: 24.22.2 (the app's `engines` asks for 22.x; the check is disabled)
- pnpm: 10.33.0
- Bundler: electron-vite 4 / Vite 7.3.6 with native esbuild 0.27.2 and
  Rollup 4.57.1 loong64 bindings

## Artifacts

| File | Size | SHA-256 |
| --- | --- | --- |
| `chatbox_1.25.1_loong64.deb` | 92,918,792 | `7c8f1151728d735b5d9f731696076ce5fff051eb69c80b020a572abb811e4c3c` |
| `chatbox-linux-loong64-1.25.1.tar.gz` | 140,553,455 | `ad96bd104adf2941fa6a89c477b086a1bfc2cc291a392aa3bf9e3824ee10a93b` |
| `chatbox-linux-loong64-1.25.1.tar.xz` | 93,282,676 | `f9303334de8b3bf558a2b1cac711361d75c9ad18b4b22a5a4592bfecd13c5100` |

## Install

```sh
sudo dpkg -i chatbox_1.25.1_loong64.deb
# or
tar -xJf chatbox-linux-loong64-1.25.1.tar.xz
./Chatbox/chatbox
```

The deb installs to `/opt/chatbox` with a `/usr/bin/chatbox` wrapper, desktop
entry and hicolor icons. `chrome-sandbox` is installed setuid root; if you run
the standalone archive and the sandbox complains, either run
`sudo chown root:root Chatbox/chrome-sandbox && sudo chmod 4755 Chatbox/chrome-sandbox`
or start with `--no-sandbox`.

## Known limitations

- **Knowledge base and session-attachment RAG are disabled**: `libsql` has no
  loong64 native binding. The app logs `databaseOpen is not a function` and
  continues; normal chat works.
- **Speech recognition (sherpa-onnx)** has no loong64 binary and is unavailable.
- **`@napi-rs/canvas`** is unavailable (office/PDF attachment preview is
  degraded); the app logs a warning and continues.
- Built against Electron 35.4.0 although the app asks for `^35.7.5`; there is
  no 35.7.x loong64 build.
- The package's `engines` requires Node 22.x; the build ran with Node 24.22.2
  and `engine-strict=false`.
- Tray icon needs a desktop environment with status-icon support.
- `electron-updater` should not be used: official updates contain only
  x64/arm64 assets.

## Build

See [docs/BUILD-loong64.md](docs/BUILD-loong64.md). Results:
[docs/STATUS.md](docs/STATUS.md).
