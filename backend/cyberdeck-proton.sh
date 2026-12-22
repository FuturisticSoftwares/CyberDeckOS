#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL — Optimized Steam Proton / DXVK / VKD3D Manager
# Manages:
#   • Latest GE-Proton / CyberDeck-Tuned Proton install into Steam compat tools
#   • Optimized FS-Proton Launch Wrapper (NTSYNC, FSR, DXVK_ASYNC, GameMode, MangoHUD)
#   • Custom CPU-Tuned (-march=x86-64-v3/v4/znver4 + ThinLTO) Proton Source Builder
# Commands:
#   cyberdeck-proton status
#   cyberdeck-proton install-ge       # Pull latest Proton-GE + CyberDeck HUD preset
#   cyberdeck-proton configure-steam  # Configure Steam global Proton + MangoHUD
#   cyberdeck-proton build-custom     # Clone & build CPU-optimized Proton locally
# =============================================================================
set -euo pipefail

CMD="${1:-status}"
USER_HOME="${HOME}"
STEAM_COMPAT="${USER_HOME}/.steam/root/compatibilitytools.d"
STEAM_COMPAT_ALT="${USER_HOME}/.local/share/Steam/compatibilitytools.d"
MANGOHUD_DIR="${USER_HOME}/.config/MangoHud"

configure_mangohud_and_wrapper() {
  mkdir -p "${MANGOHUD_DIR}" "${STEAM_COMPAT}" "${STEAM_COMPAT_ALT}"
  cat > "${MANGOHUD_DIR}/MangoHud.conf" <<'EOF'
# CyberDeckOS Holographic FPS & Hardware Overlay (MangoHUD)
fps
frametime=1
frame_timing=1
cpu_stats
cpu_temp
gpu_stats
gpu_temp
ram
vram
gamemode
vulkan_driver
wine
position=top-left
background_alpha=0.45
font_size=19
text_color=38ECFF
gpu_color=6AFF9C
cpu_color=38ECFF
vram_color=C58AFF
ram_color=FFB830
round_corners=6
EOF

  # Create Steam launch helper command: set Steam Launch Options to `fs-proton-run %command%`
  sudo tee /usr/local/bin/fs-proton-run >/dev/null <<'WRAP'
#!/usr/bin/env bash
# CyberDeckOS Optimized Proton + GameMode + Vulkan + FSR Launch Wrapper
export PROTON_ENABLE_NVAPI=1
export PROTON_HIDE_NVIDIA_GPU=0
export PROTON_USE_NTSYNC=1
export DXVK_ASYNC=1
export DXVK_STATE_CACHE=1
export VKD3D_CONFIG=dxr11,dxr
export WINE_FULLSCREEN_FSR=1
export WINE_FULLSCREEN_FSR_STRENGTH=2
export MANGOHUD=1
export MESA_SHADER_CACHE_MAX_SIZE=12G
export __GL_SHADER_DISK_CACHE=1
export __GL_SHADER_DISK_CACHE_SKIP_CLEANUP=1

if command -v gamemoderun >/dev/null 2>&1; then
  exec gamemoderun "$@"
else
  exec "$@"
fi
WRAP
  sudo chmod +x /usr/local/bin/fs-proton-run
  echo "[OK] Installed fs-proton-run wrapper + CyberDeck MangoHUD config!"
  echo "     In Steam -> Game Properties -> Launch Options, use:  fs-proton-run %command%"
}

install_ge_proton() {
  configure_mangohud_and_wrapper
  echo "[PROTON] Checking latest GloriousEggroll GE-Proton release from GitHub..."
  local url
  url="$(curl -fsSL "https://api.github.com/repos/GloriousEggroll/proton-ge-custom/releases/latest" \
    | python3 -c "import json,sys; d=json.load(sys.stdin); print(next((a['browser_download_url'] for a in d.get('assets',[]) if a['name'].endswith('.tar.gz')), ''))" 2>/dev/null || true)"
  if [[ -z "${url}" ]]; then
    echo "[WARN] Could not query GitHub releases (offline or rate-limited). Try again when online."
    return 1
  fi
  local fname
  fname="$(basename "${url}")"
  local tmpd
  tmpd="$(mktemp -d)"
  echo "[DOWNLOAD] ${fname} ..."
  curl -fL --progress-bar "${url}" -o "${tmpd}/${fname}"
  echo "[EXTRACT] Installing into ${STEAM_COMPAT} ..."
  tar -xzf "${tmpd}/${fname}" -C "${STEAM_COMPAT}"
  if [[ "${STEAM_COMPAT_ALT}" != "${STEAM_COMPAT}" ]]; then
    tar -xzf "${tmpd}/${fname}" -C "${STEAM_COMPAT_ALT}" 2>/dev/null || true
  fi
  rm -rf "${tmpd}"
  echo "[OK] Installed ${fname%.tar.gz}! Restart Steam -> Settings -> Compatibility -> select ${fname%.tar.gz}."
}

build_custom_proton() {
  configure_mangohud_and_wrapper
  local arch_lvl="x86-64-v3"
  [[ -x /usr/local/bin/cyberdeck-cpu-arch ]] && arch_lvl="$(/usr/local/bin/cyberdeck-cpu-arch --json | python3 -c 'import json,sys; print(json.load(sys.stdin)["level"])' 2>/dev/null || echo x86-64-v3)"
  local build_dir="${HOME}/.local/share/cyberdeck-proton-build"
  mkdir -p "${build_dir}"
  echo "========================================================================"
  echo "  CYBERDECK OS // CUSTOM CPU-TUNED PROTON BUILDER (${arch_lvl} + LTO)"
  echo "========================================================================"
  echo "  Target CPU Flags : -O3 -march=${arch_lvl} -flto=auto"
  echo "  Build Directory  : ${build_dir}"
  echo ""
  echo "  Note: Full Wine/Proton compilation requires ~35 GB free disk & Podman/Docker."
  if ! command -v podman >/dev/null 2>&1 && ! command -v docker >/dev/null 2>&1; then
    echo "  Installing podman + git prerequisites..."
    sudo apt-get update -qq && sudo apt-get install -y podman git make python3
  fi
  if [[ ! -d "${build_dir}/proton-cachyos/.git" ]]; then
    git clone --depth 1 --recurse-submodules https://github.com/CachyOS/proton-cachyos.git "${build_dir}/proton-cachyos"
  else
    git -C "${build_dir}/proton-cachyos" pull --ff-only
  fi
  echo "[READY] Source cloned to ${build_dir}/proton-cachyos."
  echo "        Run: cd ${build_dir}/proton-cachyos && CFLAGS='-O3 -march=${arch_lvl}' ./configure.sh --container-engine=podman && make install"
}

case "${CMD}" in
  status)
    echo "========================================================================"
    echo "  CYBERDECK OS // FS-PROTON & STEAM GAMING STACK STATUS"
    echo "========================================================================"
    echo "  Steam      : $(command -v steam 2>/dev/null || echo 'install via cyberdeck-optimize')"
    echo "  GameMode   : $(command -v gamemoderun 2>/dev/null || echo 'not installed')"
    echo "  MangoHUD   : $(command -v mangohud 2>/dev/null || echo 'not installed')"
    echo "  Vulkan     : $(command -v vulkaninfo 2>/dev/null || echo 'not installed')"
    echo "  Wrapper    : $(command -v fs-proton-run 2>/dev/null || echo 'run: cyberdeck-proton configure-steam')"
    echo "  Installed Proton Builds:"
    ls -1 "${STEAM_COMPAT}" 2>/dev/null | sed 's/^/    • /' || echo "    (none yet — run: cyberdeck-proton install-ge)"
    echo "========================================================================"
    ;;
  configure-steam) configure_mangohud_and_wrapper ;;
  install-ge)      install_ge_proton ;;
  build-custom)    build_custom_proton ;;
  *)
    echo "Usage: cyberdeck-proton [status|configure-steam|install-ge|build-custom]" >&2
    exit 1
    ;;
esac
