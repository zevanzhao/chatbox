Chatbox 1.25.1 for LoongArch64 (loong64)
========================================

Native loong64 build produced on a Loongson 3B6000 (Debian forky/sid,
la64v1.0, glibc).

Included
--------
- Chatbox 1.25.1 (upstream tag v1.25.1)
- Electron 35.4.0 loong64 runtime
- libsql 0.5.22 native binding (knowledge base and session-attachment RAG)
- sherpa-onnx 1.13.8 Node addon with ONNX Runtime 1.23.2 (speech input)
- Desktop entry, hicolor icons and a /usr/bin/chatbox wrapper in the deb
- Standalone archive with the same Electron + resources/app layout

Assets
------
- chatbox_1.25.1_loong64.deb
- chatbox-linux-loong64-1.25.1.tar.gz
- chatbox-linux-loong64-1.25.1.tar.xz
- SHA256SUMS

SHA-256
-------
  6dbff645c20dd06de06a2e31dae4fc67d403226b6512eb3353d4e76f103ee6cc  chatbox_1.25.1_loong64.deb
  4db0fd948406e4da7768ef5f568554e61257b0272010f8def8faad12691f9588  chatbox-linux-loong64-1.25.1.tar.gz
  ed2ac7ad3c7582e05dad5c99e4a4e4018d265da60f0353116e38471a0595b8c9  chatbox-linux-loong64-1.25.1.tar.xz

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
- libsql: create table / insert / select works; knowledge base and session
  attachment RAG initialize and create their databases
- sherpa-onnx addon loads and reports version 1.13.8
- The deb was extracted with dpkg-deb -x and starts the same way

Known limitations
-----------------
- @napi-rs/canvas is intentionally absent. Chatbox only extracts PDF text and
  installs DOMMatrix/Path2D/ImageData polyfills; the startup warning is
  cosmetic.
- Built against Electron 35.4.0 while the app asks for ^35.7.5 (no 35.7.x
  loong64 build).
- Built with Node 24.22.2 while package.json engines asks for 22.x
  (engine-strict=false).
- Tray icon needs a desktop environment with status-icon support.
- The first speech use downloads the Qwen3-ASR 0.6B int8 model from
  ModelScope; it is not bundled. CPU inference speed depends on the machine.
- Do not use electron-updater: official releases only contain x64/arm64
  assets.

Source and build scripts:
https://github.com/zevanzhao/chatbox/tree/loong64-1.25.1/loong64
