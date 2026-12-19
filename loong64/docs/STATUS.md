# Build status

Built on 2026-12-19 on a Loongson 3B6000:

- Debian forky/sid, la64v1.0, glibc
- Electron 35.4.0 loong64 (`darkyzhou/electron-loong64`)
- Node 24.22.2, pnpm 10.33.0
- electron-vite 4.0.1 / Vite 7.3.6
- esbuild 0.27.2 and Rollup 4.57.1 with native loong64 binaries

## Verification

| Check | Result |
| --- | --- |
| Renderer build | `release/app/dist/{main,preload,renderer}` built; renderer 1m32s |
| Electron runtime | `electron --version` → `v35.4.0` |
| App start under Xvfb | window created, tray created, `initializeApp`, storage migrations |
| Renderer loaded | CDP page `Chatbox Web App: AI Chat Online with GPT, Claude & More`, `file://.../renderer/index.html` |
| deb layout | `/opt/chatbox`, `/usr/bin/chatbox`, desktop entry, hicolor icons |
| `chrome-sandbox` | `-rwsr-xr-x root/root` (4755) in the deb |
| deb-extracted app | starts under Xvfb with the same result |
| Knowledge base / RAG | **degraded**: libsql has no loong64 binding (`databaseOpen is not a function`), app continues |
| Speech (sherpa-onnx) | **unavailable** (no loong64 binary) |
| `@napi-rs/canvas` | **unavailable** (warning only) |

## Artifacts (SHA-256)

```
7c8f1151728d735b5d9f731696076ce5fff051eb69c80b020a572abb811e4c3c  chatbox_1.25.1_loong64.deb                   (92918792 bytes)
ad96bd104adf2941fa6a89c477b086a1bfc2cc291a392aa3bf9e3824ee10a93b  chatbox-linux-loong64-1.25.1.tar.gz          (140553455 bytes)
f9303334de8b3bf558a2b1cac711361d75c9ad18b4b22a5a4592bfecd13c5100  chatbox-linux-loong64-1.25.1.tar.xz          (93282676 bytes)
```

## Notes

- There is no Electron 35.7.x loong64 build; 35.4.0 is used although the app
  asks for `^35.7.5`.
- The build uses Node 24 while `engines` asks for 22.x; `engine-strict=false`.
- electron-builder is not used (no loong64 `app-builder-bin`/fpm); packaging is
  done with `dpkg-deb` and `tar`.
- `electron-updater` must not be used with official releases (no loong64
  assets).
