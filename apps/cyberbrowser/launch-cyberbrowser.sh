#!/usr/bin/env bash
# =============================================================================
# CyberBrowser v2.1.0 — Linux / CyberDeckOS Smooth Performance Launcher
# Launches the bespoke PyQt6 WebEngine CyberBrowser HUD application with
# automatic VirtualBox/VM smoothness & PipeWire/YouTube audio tuning.
# =============================================================================
set -euo pipefail

APP_SCRIPT="/opt/cyberdeck/cyberbrowser/cyberbrowser.py"
if [[ ! -f "${APP_SCRIPT}" ]]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  APP_SCRIPT="${SCRIPT_DIR}/cyberbrowser.py"
fi

# Smooth rendering + stutter-free YouTube/WebRadio audio on VMs & low-RAM PCs
FLAGS="--enable-webgl --ignore-gpu-blocklist --enable-smooth-scrolling --num-raster-threads=2 --disable-gpu-vsync --audio-buffer-size=2048 --disable-background-networking --disable-features=MediaRouter"

# If running in a VM with software renderer (llvmpipe) or container/WSL, avoid GPU stall/sandbox faults
if command -v systemd-detect-virt >/dev/null 2>&1 && systemd-detect-virt -q 2>/dev/null; then
  FLAGS="${FLAGS} --disable-gpu-sandbox"
fi
if [[ -f /proc/sys/fs/binfmt_misc/WSLInterop ]] || [[ "$(id -u)" -eq 0 ]]; then
  FLAGS="${FLAGS} --no-sandbox"
fi

export QTWEBENGINE_CHROMIUM_FLAGS="${FLAGS}"

if python3 -c "import PyQt6.QtWebEngineWidgets" 2>/dev/null; then
  exec python3 "${APP_SCRIPT}" "$@"
fi

echo "[CyberBrowser] PyQt6 WebEngine not found — install with:" >&2
echo "  sudo apt install -y python3-pyqt6 python3-pyqt6.qtwebengine" >&2
exit 1
