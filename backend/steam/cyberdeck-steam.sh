#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL — Smart Steam Launcher (Fixes Blank White Window!)
# Automatically detects VirtualBox / VMware / QEMU / Mesa llvmpipe / Wayland
# and applies Steam CEF safe rendering flags (-cef-disable-gpu, -no-cef-sandbox,
# -cef-disable-gpu-compositing) so the Steam Login & Store UI ALWAYS renders
# crisply on VirtualBox while keeping full Vulkan GPU acceleration on bare metal!
# =============================================================================
set -u

export STEAM_RUNTIME=1
export SDL_VIDEODRIVER=x11

STEAM_BIN="$(command -v steam 2>/dev/null || echo /usr/games/steam)"
if [[ ! -x "${STEAM_BIN}" ]]; then
  if command -v konsole >/dev/null 2>&1; then
    exec konsole --hold -e bash -c "echo '[CyberDeckOS] Installing Steam...'; sudo /usr/local/bin/cyberdeck-steam-prep; exec /usr/local/bin/cyberdeck-steam"
  fi
  echo "[ERROR] Steam binary not found. Run: sudo /usr/local/bin/cyberdeck-steam-prep" >&2
  exit 1
fi

# Detect VirtualBox / VM / software OpenGL renderer
VIRT="$(systemd-detect-virt 2>/dev/null || echo none)"
GL_REND="$(glxinfo -B 2>/dev/null | grep -i 'OpenGL renderer' || true)"

EXTRA_ARGS=("-no-cef-sandbox")
IS_VM="false"
if [[ "${VIRT}" != "none" ]] || echo "${GL_REND}" | grep -qiE "llvmpipe|svga|softpipe|virgl|vmware"; then
  IS_VM="true"
  export STEAM_DISABLE_GPU_ACCELERATION=1
  export LIBGL_ALWAYS_SOFTWARE=1
  export MESA_GL_VERSION_OVERRIDE=3.3
  export GDK_BACKEND=x11
  export QT_QPA_PLATFORM=xcb
  EXTRA_ARGS+=(
    "-cef-disable-gpu"
    "-cef-disable-gpu-compositing"
    "-cef-disable-seccomp-sandbox"
  )
fi

# Ensure Steam runtime folders & global Proton config exist before launch
mkdir -p "${HOME}/.steam/steam" "${HOME}/.steam/config" "${HOME}/.local/share/Steam/config" 2>/dev/null || true

# If a stuck blank steamwebhelper is lingering with no UI, reset cleanly on --reset
if [[ "${1:-}" == "--fix-white" ]]; then
  shift
  pkill -f "steamwebhelper" 2>/dev/null || true
  pkill -x "steam" 2>/dev/null || true
  sleep 1
fi

# Log launch mode for diagnostics
mkdir -p "${HOME}/.local/share/Steam/logs" 2>/dev/null || true
echo "[$(date -u +%FT%TZ)] cyberdeck-steam virt=${VIRT} vm_mode=${IS_VM} args=${EXTRA_ARGS[*]}" >> /tmp/cyberdeck-steam.log 2>/dev/null || true

exec "${STEAM_BIN}" "${EXTRA_ARGS[@]}" "$@"
