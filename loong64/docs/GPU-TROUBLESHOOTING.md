# GPU / GBM troubleshooting on a specific machine

Chatbox keeps Chromium's GPU acceleration enabled by default. That is correct
for machines with a working GPU stack, including LoongArch systems with a
supported discrete card.

Some LoongArch machines (integrated display, virtual display, or an incomplete
GBM/DMA-BUF driver) cannot export buffers. The symptom is a flood of:

```
ERROR:gbm_wrapper.cc(79)] Failed to get fd for plane.: No such file or directory
ERROR:gbm_wrapper.cc(261)] Failed to export buffer to dma_buf: ...
```

and sometimes a blank or flickering window. This is a **machine/driver**
problem; it should not change the package default for every loong64 system.

## Per-machine workaround

The preferred fix is to keep GPU rasterization but disable the display
compositor path that uses DMA-BUF:

```sh
# on the affected machine only
mkdir -p ~/.local/bin
cat > ~/.local/bin/chatbox <<'EOF'
#!/bin/sh
exec /opt/chatbox/chatbox --disable-gpu-compositing "$@"
EOF
chmod +x ~/.local/bin/chatbox
```

Make sure `~/.local/bin` precedes `/usr/bin` in `PATH`, then run `chatbox`.
For desktop launches, create `~/.local/share/applications/chatbox.desktop`
with:

```
[Desktop Entry]
Name=Chatbox
Exec=/home/<user>/.local/bin/chatbox %U
Terminal=false
Type=Application
Icon=chatbox
Categories=Development;Utility;
StartupWMClass=Chatbox
```

Or use the helper:

```sh
./scripts/local-gpu-workaround.sh compositing
# if that still fails:
./scripts/local-gpu-workaround.sh disable-gpu
```

`disable-gpu` sets `CHATBOX_DISABLE_GPU=1`, which turns off hardware
acceleration completely for that user. It is a fallback, not the default.

Observed on the Lenovo/Loongson laptop with the 7A2000 display controller
(`0014:7a36`, driver `loonggpu-dc`): `--disable-gpu-compositing` restored the
sidebar but the main pane stayed white and the GBM errors continued.
`CHATBOX_DISABLE_GPU=1` produced a fully rendered window and zero GBM errors.
For that machine, use `disable-gpu`.

## Diagnostics

Run these on the affected machine:

```sh
lspci -nnk | grep -iA3 -E 'vga|3d|display'
echo "DISPLAY=$DISPLAY WAYLAND_DISPLAY=$WAYLAND_DISPLAY SSH_CONNECTION=$SSH_CONNECTION"
ls -l /sys/class/drm/card*/device/driver
glxinfo -B 2>/dev/null | head -20
journalctl -b -k | grep -iE 'amdgpu|loonggpu|drm|gbm' | tail -30
```

- `amdgpu`/`nvidia` + a real local display: acceleration should work; if it
  does not, the driver/mesa stack needs fixing rather than Chatbox.
- `loongson*`, `virtio_gpu`, `qxl`, `vmware`, `bochs`: GBM export is often
  incomplete. Use `--disable-gpu-compositing` first, then
  `CHATBOX_DISABLE_GPU=1` if needed.
- `DISPLAY=localhost:*` or `SSH_CONNECTION` set: this is `ssh -X` forwarding.
  Do not expect GPU acceleration; use the same per-machine flags.

## Undo

```sh
rm -f ~/.local/bin/chatbox ~/.local/share/applications/chatbox.desktop
```

The packaged application is unchanged; removing the user launcher restores the
default behavior.
