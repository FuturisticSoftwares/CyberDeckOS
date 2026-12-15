#!/usr/bin/env bash
# =============================================================================
# CyberBrowser v1.0.0 — Linux / CyberDeckOS Standalone Launcher
# Launches the bespoke PyQt6 WebEngine CyberBrowser HUD application.
# =============================================================================
set -euo pipefail

APP_SCRIPT="/opt/cyberdeck/cyberbrowser/cyberbrowser.py"
if [[ ! -f "${APP_SCRIPT}" ]]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  APP_SCRIPT="${SCRIPT_DIR}/cyberbrowser.py"
fi

# Enable smooth WebGL/GPU rendering in VirtualBox & WSLg while avoiding sandbox faults in containers
export QTWEBENGINE_CHROMIUM_FLAGS="--enable-webgl --ignore-gpu-blocklist --disable-background-networking"
if [[ -f /proc/sys/fs/binfmt_misc/WSLInterop ]] || [[ "$(id -u)" -eq 0 ]]; then
  export QTWEBENGINE_CHROMIUM_FLAGS="${QTWEBENGINE_CHROMIUM_FLAGS} --no-sandbox"
fi

if python3 -c "import PyQt6.QtWebEngineWidgets" 2>/dev/null; then
  exec python3 "${APP_SCRIPT}" "$@"
fi

echo "[CyberBrowser] PyQt6 WebEngine not found — install with:" >&2
echo "  sudo apt install -y python3-pyqt6 python3-pyqt6.qtwebengine" >&2
exit 1
