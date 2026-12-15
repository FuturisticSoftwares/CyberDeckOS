#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v1.0.0 — Reproducible Lean Debian 13 (Trixie) Builder
# Canonical Repo : https://github.com/FuturisticSoftwares/CyberDeckOS
# Target Host    : WSL2 CyberDeckOS / Debian 13 BuildLab VM (amd64)
# Output         : CyberDeckOS.iso (v1.0.0) + CyberDeckOS.iso.sha256
#
# Usage:
#   sudo ./build-cyberdeckos-iso.sh --profile full --version 1.0.0
# =============================================================================

set -euo pipefail

VERSION="1.0.0"
PROFILE="full"
DISTRO="trixie"
ARCH="amd64"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
WORK_DIR="${SCRIPT_DIR}/work"
OUT_DIR="${SCRIPT_DIR}/out"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --profile)
      PROFILE="${2:-full}"
      shift 2
      ;;
    --version)
      VERSION="${2:-1.0.0}"
      shift 2
      ;;
    --work-dir)
      WORK_DIR="${2:-${SCRIPT_DIR}/work}"
      shift 2
      ;;
    -h|--help)
      echo "Usage: sudo $0 [--profile core|full|pro-studio] [--version 1.0.0] [--work-dir /path]"
      exit 0
      ;;
    *)
      echo "[ERROR] Unknown argument: $1" >&2
      exit 1
      ;;
  esac
done

case "${PROFILE}" in
  core|full|pro-studio) ;;
  *)
    echo "[ERROR] Invalid profile '${PROFILE}'. Choose: core, full, or pro-studio." >&2
    exit 1
    ;;
esac

if [[ "$(id -u)" -ne 0 ]]; then
  echo "[ERROR] Must be run as root." >&2
  exit 1
fi

echo "========================================================================="
echo "  CYBERDECKOS PROFESSIONAL v${VERSION} — LEAN DEBIAN 13 (${DISTRO^^}) BUILDER"
echo "  Profile : ${PROFILE}   |   Arch : ${ARCH}   |   Boot : BIOS + UEFI"
echo "  Output  : CyberDeckOS.iso (Lean, Zero-Bloat, 4GB RAM Optimized)"
echo "========================================================================="

# 1. Verify required Debian 13 build tools
REQUIRED_BINS=(lb debootstrap mksquashfs xorriso sha256sum)
for bin in "${REQUIRED_BINS[@]}"; do
  if ! command -v "${bin}" >/dev/null 2>&1; then
    echo "[ERROR] Missing required tool '${bin}'." >&2
    exit 1
  fi
done

mkdir -p "${WORK_DIR}" "${OUT_DIR}"
cd "${WORK_DIR}"
lb clean --purge || true

# 2. Configure Lean Debian 13 Trixie ISO-Hybrid (BIOS + UEFI, --apt-recommends false for small ISO!)
export DEBIAN_FRONTEND=noninteractive
export MKSQUASHFS_OPTIONS="-processors 2 -mem 256M"
lb config \
  --mode debian \
  --distribution "${DISTRO}" \
  --architectures "${ARCH}" \
  --mirror-bootstrap "http://deb.debian.org/debian/" \
  --mirror-chroot "http://deb.debian.org/debian/" \
  --mirror-binary "http://deb.debian.org/debian/" \
  --archive-areas "main contrib non-free non-free-firmware" \
  --binary-images iso-hybrid \
  --bootloaders "syslinux,grub-efi" \
  --chroot-squashfs-compression-type zstd \
  --debian-installer none \
  --apt-indices false \
  --apt-recommends false \
  --memtest none \
  --firmware-binary false \
  --firmware-chroot false \
  --iso-application "CyberDeckOS PROFESSIONAL v${VERSION}" \
  --iso-publisher "FuturisticSoftwares (Team White Hat)" \
  --iso-volume "CYBERDECKOS_V${VERSION//./_}" \
  --bootappend-live "boot=live components quiet splash hostname=cyberdeckos username=whitehat locales=en_US.UTF-8 keyboard-layouts=us"

# 3. Stage modular lean Debian 13 package lists
PKG_DEST="config/package-lists"
mkdir -p "${PKG_DEST}"
rm -f "${PKG_DEST}"/*.list.chroot

cp "${SCRIPT_DIR}/package-lists/00-base-debian13.list.chroot" "${PKG_DEST}/"
cp "${SCRIPT_DIR}/package-lists/10-kde-plasma-cyberdeck.list.chroot" "${PKG_DEST}/"
cp "${SCRIPT_DIR}/package-lists/20-dev-iot-toolchains.list.chroot" "${PKG_DEST}/"

if [[ "${PROFILE}" == "full" || "${PROFILE}" == "pro-studio" ]]; then
  cp "${SCRIPT_DIR}/package-lists/30-osint-secops-toolkit.list.chroot" "${PKG_DEST}/"
  cp "${SCRIPT_DIR}/package-lists/40-vpn-privacy-tunnels.list.chroot" "${PKG_DEST}/"
  cp "${SCRIPT_DIR}/package-lists/50-local-ai-agentic.list.chroot" "${PKG_DEST}/"
fi

if [[ "${PROFILE}" == "pro-studio" ]]; then
  cp "${SCRIPT_DIR}/package-lists/60-media-gaming-studio.list.chroot" "${PKG_DEST}/"
fi

# 4. Stage CyberDeckOS 4K Wallpapers, CyberDeck-HUD Icon Theme, WHITEHATDEV Terminal,
#    Standalone CyberBrowser v1.0.0, Bundled WORLD 3D Earth, Conky HUD & Local AI
CHROOT_INC="config/includes.chroot"
mkdir -p \
  "${CHROOT_INC}/etc/skel/.config/conky" \
  "${CHROOT_INC}/etc/skel/.config/autostart" \
  "${CHROOT_INC}/etc/skel/.local/share/konsole" \
  "${CHROOT_INC}/etc/profile.d" \
  "${CHROOT_INC}/usr/share/backgrounds/cyberdeckos" \
  "${CHROOT_INC}/usr/share/icons/CyberDeck-HUD" \
  "${CHROOT_INC}/usr/share/icons/cyberdeck-hud/svg" \
  "${CHROOT_INC}/usr/share/icons/cyberdeck-hud/png" \
  "${CHROOT_INC}/usr/share/applications" \
  "${CHROOT_INC}/usr/local/bin" \
  "${CHROOT_INC}/opt/cyberdeck/cyberbrowser" \
  "${CHROOT_INC}/opt/cyberdeck/world-3d" \
  "${CHROOT_INC}/opt/cyberdeck/ai-local" \
  "${CHROOT_INC}/opt/cyberdeck/terminaldeck-integration" \
  "${CHROOT_INC}/etc/calamares/branding/cyberdeckos"

# 4K Generated Wallpapers (4 built-in themes!)
cp "${REPO_ROOT}/desktop/wallpapers/"*.jpg "${CHROOT_INC}/usr/share/backgrounds/cyberdeckos/"
cp "${REPO_ROOT}/assets/image-assets/wallpaper-cyberdeck-nebula.png" "${CHROOT_INC}/usr/share/backgrounds/cyberdeckos/cyberdeck-nebula.png"

# Full Modern CyberDeck-HUD KDE Plasma Icon Theme + Legacy HUD SVG/PNG Assets
cp -r "${REPO_ROOT}/desktop/icons/CyberDeck-HUD/." "${CHROOT_INC}/usr/share/icons/CyberDeck-HUD/"
cp "${REPO_ROOT}/assets/icons-logos/logo-cyberdeckos.svg" "${CHROOT_INC}/usr/share/icons/cyberdeck-hud/logo-cyberdeckos.svg"
cp "${REPO_ROOT}/assets/icons-logos/logo-cyberdeckos-256.png" "${CHROOT_INC}/usr/share/icons/cyberdeck-hud/logo-cyberdeckos.png"
cp "${REPO_ROOT}/assets/icons-logos/hud-svg/"*.svg "${CHROOT_INC}/usr/share/icons/cyberdeck-hud/svg/"
cp "${REPO_ROOT}/assets/icons-logos/hud-png/"*.png "${CHROOT_INC}/usr/share/icons/cyberdeck-hud/png/"

# WHITEHATDEV Terminal Banner & Konsole Profile/ColorScheme
cp "${REPO_ROOT}/desktop/terminal/cyberdeck-banner.sh" "${CHROOT_INC}/etc/profile.d/cyberdeck-banner.sh"
chmod +x "${CHROOT_INC}/etc/profile.d/cyberdeck-banner.sh"
cp "${REPO_ROOT}/desktop/terminal/CyberDeckOS.colorscheme" "${CHROOT_INC}/etc/skel/.local/share/konsole/CyberDeckOS.colorscheme"
cp "${REPO_ROOT}/desktop/terminal/CyberDeckOS.profile" "${CHROOT_INC}/etc/skel/.local/share/konsole/CyberDeckOS.profile"

# Dynamic Conky HUD, 4-Theme Switcher & Calamares Branding
cp "${REPO_ROOT}/desktop/conky/cyberdeck-hud-dynamic.conkyrc" "${CHROOT_INC}/etc/skel/.config/conky/cyberdeck-hud.conkyrc"
cp "${REPO_ROOT}/desktop/autostart/cyberdeck-conky.desktop" "${CHROOT_INC}/etc/skel/.config/autostart/cyberdeck-conky.desktop"
cp "${REPO_ROOT}/desktop/themes/cyberdeck-theme-switch.sh" "${CHROOT_INC}/usr/local/bin/cyberdeck-theme"
chmod +x "${CHROOT_INC}/usr/local/bin/cyberdeck-theme"
cp "${REPO_ROOT}/desktop/calamares/branding/cyberdeckos/branding.desc" "${CHROOT_INC}/etc/calamares/branding/cyberdeckos/branding.desc"

# Custom Standalone CyberBrowser v1.0.0 (PyQt6 WebEngine HUD + Startpage)
cp "${REPO_ROOT}/apps/cyberbrowser/cyberbrowser.py" "${CHROOT_INC}/opt/cyberdeck/cyberbrowser/cyberbrowser.py"
chmod +x "${CHROOT_INC}/opt/cyberdeck/cyberbrowser/cyberbrowser.py"
cp -r "${REPO_ROOT}/apps/cyberbrowser/startpage" "${CHROOT_INC}/opt/cyberdeck/cyberbrowser/"
cp "${REPO_ROOT}/apps/cyberbrowser/launch-cyberbrowser.sh" "${CHROOT_INC}/usr/local/bin/cyberbrowser"
chmod +x "${CHROOT_INC}/usr/local/bin/cyberbrowser"
cp "${REPO_ROOT}/apps/cyberbrowser/cyberbrowser.desktop" "${CHROOT_INC}/usr/share/applications/cyberbrowser.desktop"

# Bundled WORLD 3D Earth & Cyber-Orbital OSINT Suite (Loopback Engine + Launcher)
cp -r "${REPO_ROOT}/apps/world-3d/bundle/." "${CHROOT_INC}/opt/cyberdeck/world-3d/"
cp "${REPO_ROOT}/apps/world-3d/launch-world-3d.sh" "${CHROOT_INC}/usr/local/bin/cyberdeck-world"
chmod +x "${CHROOT_INC}/usr/local/bin/cyberdeck-world"
cp "${REPO_ROOT}/apps/world-3d/cyberdeck-world.desktop" "${CHROOT_INC}/usr/share/applications/cyberdeck-world.desktop"

# Local-First Agentic AI CLI & Ollama Installer
cp "${REPO_ROOT}/ai-local/cyberdeck-ai.py" "${CHROOT_INC}/usr/local/bin/cyberdeck-ai"
chmod +x "${CHROOT_INC}/usr/local/bin/cyberdeck-ai"
cp "${REPO_ROOT}/ai-local/install-ollama-local.sh" "${CHROOT_INC}/opt/cyberdeck/ai-local/install-ollama-local.sh"
chmod +x "${CHROOT_INC}/opt/cyberdeck/ai-local/install-ollama-local.sh"

# TerminalDeck Ecosystem Integration
cp "${REPO_ROOT}/apps/terminaldeck-integration/sync-ecosystem.sh" "${CHROOT_INC}/opt/cyberdeck/terminaldeck-integration/sync-ecosystem.sh"
chmod +x "${CHROOT_INC}/opt/cyberdeck/terminaldeck-integration/sync-ecosystem.sh"
cp "${REPO_ROOT}/apps/terminaldeck-integration/cyberdeck-webui.service" "${CHROOT_INC}/opt/cyberdeck/terminaldeck-integration/cyberdeck-webui.service"

# 5. Stage Chroot Hooks
mkdir -p "config/hooks/live"
cp "${SCRIPT_DIR}/hooks/"*.hook.chroot "config/hooks/live/"
chmod +x config/hooks/live/*.hook.chroot
printf "%s\n" "${PROFILE}" > "${CHROOT_INC}/etc/cyberdeckos-profile"
printf "CYBERDECKOS_VERSION=%s\nCYBERDECKOS_PROFILE=%s\n" "${VERSION}" "${PROFILE}" > "${CHROOT_INC}/etc/cyberdeckos-release"

# 6. Compile Lean Bootable CyberDeckOS.iso (v1.0.0)
echo "[INFO] Starting Lean Debian 13 (trixie) live-build ISO compilation..."
lb build 2>&1 | tee "${OUT_DIR}/build-${VERSION}-${PROFILE}.log"

BUILT_ISO="$(ls -1 live-image-*.hybrid.iso 2>/dev/null | head -n 1 || true)"
if [[ -z "${BUILT_ISO}" || ! -f "${BUILT_ISO}" ]]; then
  echo "[ERROR] Build finished without producing a hybrid .iso file. Inspect ${OUT_DIR}/build-${VERSION}-${PROFILE}.log" >&2
  exit 1
fi

FINAL_NAME="CyberDeckOS.iso"
mv -f "${BUILT_ISO}" "${OUT_DIR}/${FINAL_NAME}"
(cd "${OUT_DIR}" && sha256sum "${FINAL_NAME}" > "${FINAL_NAME}.sha256")

echo "========================================================================="
echo "  [DONE] Bootable ISO Ready: ${OUT_DIR}/${FINAL_NAME} (v${VERSION})"
echo "  [SIZE] $(ls -lh "${OUT_DIR}/${FINAL_NAME}" | awk '{print $5}')"
echo "  [SHA256] $(cat "${OUT_DIR}/${FINAL_NAME}.sha256")"
echo "========================================================================="
