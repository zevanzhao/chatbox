Chatbox 1.25.1 for LoongArch64 (loong64)
========================================

Native loong64 build produced on a Loongson 3B6000 (Debian forky/sid,
la64v1.0, glibc).

Included
--------
- Chatbox 1.25.1 (upstream tag v1.25.1)
- Electron 35.4.0 loong64 runtime
- Desktop entry, hicolor icons and a `/usr/bin/chatbox` wrapper in the deb
- Standalone archive with the same Electron + `resources/app` layout

Assets
------
- chatbox_1.25.1_loong64.deb
- chatbox-linux-loong64-1.25.1.tar.gz
- chatbox-linux-loong64-1.25.1.tar.xz
- SHA256SUMS

SHA-256
-------
  7c8f1151728d735b5d9f731696076ce5fff051eb69c80b020a572abb811e4c3c  chatbox_1.25.1_loong64.deb
  ad96bd104adf2941fa6a89c477b086a1bfc2cc291a392aa3bf9e3824ee10a93b  chatbox-linux-loong64-1.25.1.tar.gz
  f9303334de8b3bf558a2b1cac711361d75c9ad18b4b22a5a4592bfecd13c5100  chatbox-linux-loong64-1.25.1.tar.xz

Install
-------
  sudo dpkg -i chatbox_1.25.1_loong64.deb
or:
  tar -xJf chatbox-linux-loong64-1.25.1.tar.xz
  ./Chatbox/chatbox

The deb installs to /opt/chatbox, with /usr/bin/chatbox, a desktop entry and
icons. chrome-sandbox is installed setuid root. For the standalone archive, if
the sandbox complains, run as root:
  chown root:root Chatbox/chrome-sandbox && chmod 4755 Chatbox/chrome-sandbox
or start with --no-sandbox.

Verified
--------
- App starts under Xvfb, creates the window and tray, runs storage migrations
- Renderer loads (CDP reports the Chatbox page and the bundled index.html)
- The deb was extracted with dpkg-deb -x and starts the same way
- Build: electron-vite 4 / Vite 7.3.6 with native esbuild 0.27.2 and
  Rollup 4.57.1 loong64 bindings

Known limitations
-----------------
- Knowledge base and session-attachment RAG are disabled: libsql has no
  loong64 native binding. The app logs "databaseOpen is not a function" and
  continues; normal chat works.
- Speech recognition (sherpa-onnx) is unavailable (no loong64 binary).
- @napi-rs/canvas is unavailable; office/PDF attachment preview is degraded
  (warning only).
- Built against Electron 35.4.0 while the app asks for ^35.7.5 (no 35.7.x
  loong64 build).
- Built with Node 24.22.2 while package.json engines asks for 22.x
  (engine-strict=false).
- Tray icon needs a desktop environment with status-icon support.
- Do not use electron-updater: official releases only contain x64/arm64
  assets.

Source and build scripts:
https://github.com/zevanzhao/chatbox/tree/loong64-1.25.1/loong64
