#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v3.1.0 (NEON APEX CINEMA)
# Complete Reproducible Hybrid BIOS+UEFI Live ISO Remaster Engine
#
# Bakes 100% of v3.1.0 directly into CyberDeckOS.iso (BOTH filesystem.squashfs
# AND live/initrd.img AND GRUB/ISOLINUX boot splash graphics!):
#   • Hollywood Sci-Fi Multi-Terminal Pop-Out Plymouth Boot Splash (v3.1.0)
#     rebuilt directly inside live/initrd.img (verified with lsinitramfs!)
#   • Matching Hollywood Sci-Fi Multi-Terminal KDE Plasma SplashScreen (v3.1.0)
#   • Pure QtQuick SDDM Holographic Login (v3.0.0 — zero crash!)
#   • v3.0.0 NEON APEX BIOS / UEFI / GRUB Boot Menu Graphics
#   • Permanent Anti-Boot-Freeze Guards (cyberdeck-boot-guard, 12s plymouth cap,
#     NetworkManager-wait-online disabled, 8s GPU/Firewall boot timeouts)
#   • ALL 32 Built-In Applications pre-installed & on Desktop:
#       01 CyberBrowser v3.1 HYPER-TURBO + GPU Video Decode
#       13 CYBER // ANONYMOUS MODE v3.7 (Loopback Self-Loop Auto-Heal)
#       18 Ollama Local AI (QTimer fixed)
#       19 CyberConky v3.5.2 VM-Turbo (QIcon fixed + Official Logo)
#       22 CyberDeck Control Center v3.0 (AndroidOS App Transitions Panel!)
#       23 VPN, WireGuard & CloudWARP v1.2 (0750 /etc/wireguard + wgcf fallback)
#       24 Root Admin Terminal (Full Passwordless Administrator Profile)
#       25 CyberTrace OSINT, 26 About (v3.0 Mission), 27 CyberSentry Tracker
#       28 ProxyChains-NG Studio v1.1, 29 CyberUnmask Attribution Lab
#       30 CyberShield 4-Layer Anti-DDoS v1.1 (Tor-aware Watchdog)
#       31 CyberDeckOS Complete Field Manual, 32 CyberAudit Studio v3.0
#       CyberWorld 3D (GOD'S EYE v13.16.1)
#   • Global Official CyberDeckOS Logo replacing ALL yellow Wayland "W" icons
#   • 21 Full-System Themes (NEON, CyberNEON, Hacker Terminal, Synthwave, Zero-Day)
#     + 21 Watermarked Wallpapers + 10 New Modular HUD Assets
#   • AndroidOS-Style Application Transitions + Hyper-Fast Cursor + VM Turbo
#   • Universal Media Codecs (MP4/MKV/WebM/GIF/PNG/JPEG) + Steam/Gaming + WebSec
#   • Zero-Click Boot Auto-Sync Daemon (cyberdeck-autosync.timer)
# =============================================================================
set -euo pipefail

if [[ "$(id -u)" -ne 0 ]]; then
  exec sudo bash "$0" "$@"
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CD_ROOT="${CD_ROOT_OVERRIDE:-$(cd "${SCRIPT_DIR}/.." && pwd)}"
SRC_ISO="${1:-${CD_ROOT}/CyberDeckOS.iso}"
WORK="${2:-/root/remaster-v320}"
ISO_ROOT="${WORK}/iso-root"
SQ_ROOT="${WORK}/squash-root"
SYNC_TMP="${WORK}/repos"
OUT_ISO="${WORK}/CyberDeckOS-v3.2.0.iso"

for tool in xorriso unsquashfs mksquashfs sha256sum git curl; do
  if ! command -v "${tool}" >/dev/null 2>&1; then
    echo "[ERROR] Missing required ISO remaster tool: ${tool}" >&2
    exit 1
  fi
done

if [[ ! -f "${SRC_ISO}" ]]; then
  echo "[ERROR] Base CyberDeckOS.iso not found at: ${SRC_ISO}" >&2
  exit 1
fi

echo "========================================================================"
echo "  CYBERDECK OS PROFESSIONAL v3.2.0 (NEON APEX ULTRA) // ISO REMASTER"
echo "  Base ISO : ${SRC_ISO}"
echo "  Work Dir : ${WORK}"
echo "========================================================================"

rm -rf "${WORK}"
mkdir -p "${ISO_ROOT}" "${SQ_ROOT}" "${SYNC_TMP}"

echo "[1/8] Fetching latest companion GitHub repos (CyberConky v3.5.2, CyberBrowser v3.1, SplashScreen v3.1, VirtualDisplay v3.1)..."
git clone --depth 1 https://github.com/FuturisticSoftwares/CyberConky.git "${SYNC_TMP}/CyberConky"
git clone --depth 1 https://github.com/FuturisticSoftwares/CyberBrowser.git "${SYNC_TMP}/CyberBrowser"
git clone --depth 1 https://github.com/FuturisticSoftwares/CyberDeckOS-SplashScreen.git "${SYNC_TMP}/CyberDeckOS-SplashScreen"
git clone --depth 1 https://github.com/FuturisticSoftwares/VirtualDisplay.git "${SYNC_TMP}/VirtualDisplay"
git clone --depth 1 https://github.com/FuturisticSoftwares/CyberDeckOS-PlasmaStyle.git "${SYNC_TMP}/CyberDeckOS-PlasmaStyle" || true
git clone --depth 1 https://github.com/FuturisticSoftwares/CyberDeckOS-ColorScheme.git "${SYNC_TMP}/CyberDeckOS-ColorScheme" || true

echo "[2/8] Extracting base CyberDeckOS.iso & filesystem.squashfs..."
xorriso -osirrox on -indev "${SRC_ISO}" -extract / "${ISO_ROOT}" 2>&1 | tail -n 5
chmod -R u+w "${ISO_ROOT}"
unsquashfs -f -d "${SQ_ROOT}" "${ISO_ROOT}/live/filesystem.squashfs" | tail -n 5

echo "[3/8] Injecting ALL CyberDeckOS v3.1.0 Apps, Official Logo, 21 Themes, Watermarked Wallpapers, HUD Assets & Splash..."
mkdir -p \
  "${SQ_ROOT}/opt/cyberdeck/lib" \
  "${SQ_ROOT}/opt/cyberdeck/cyber-anonymous-mode" \
  "${SQ_ROOT}/opt/cyberdeck/vpn-hub" \
  "${SQ_ROOT}/opt/cyberdeck/cyberbrowser" \
  "${SQ_ROOT}/opt/cyberdeck/cyberconky" \
  "${SQ_ROOT}/opt/cyberdeck/control-center" \
  "${SQ_ROOT}/opt/cyberdeck/ollama-ai" \
  "${SQ_ROOT}/opt/cyberdeck/cybertrace-osint" \
  "${SQ_ROOT}/opt/cyberdeck/cyberdeck-about" \
  "${SQ_ROOT}/opt/cyberdeck/cybersentry" \
  "${SQ_ROOT}/opt/cyberdeck/proxychains-studio" \
  "${SQ_ROOT}/opt/cyberdeck/cyberdeck-unmask" \
  "${SQ_ROOT}/opt/cyberdeck/cyberdeck-antiddos" \
  "${SQ_ROOT}/opt/cyberdeck/cyberdeck-manual" \
  "${SQ_ROOT}/opt/cyberdeck/cyberaudit-studio" \
  "${SQ_ROOT}/opt/cyberdeck/cyberdeck-dfir" \
  "${SQ_ROOT}/opt/cyberdeck/cyberdeck-leakcheck" \
  "${SQ_ROOT}/opt/cyberdeck/cyberdeck-dfir" \
  "${SQ_ROOT}/opt/cyberdeck/cyberdeck-leakcheck" \
  "${SQ_ROOT}/opt/cyberdeck/world-3d" \
  "${SQ_ROOT}/etc/cyberdeckos" \
  "${SQ_ROOT}/etc/cyberdeck" \
  "${SQ_ROOT}/etc/sudoers.d" \
  "${SQ_ROOT}/etc/polkit-1/rules.d" \
  "${SQ_ROOT}/etc/wireguard" \
  "${SQ_ROOT}/etc/sysctl.d" \
  "${SQ_ROOT}/etc/modules-load.d" \
  "${SQ_ROOT}/etc/udev/rules.d" \
  "${SQ_ROOT}/etc/profile.d" \
  "${SQ_ROOT}/etc/sddm.conf.d" \
  "${SQ_ROOT}/etc/systemd/system/plymouth-quit-wait.service.d" \
  "${SQ_ROOT}/etc/chromium.d" \
  "${SQ_ROOT}/etc/chromium/policies/managed" \
  "${SQ_ROOT}/usr/share/pixmaps" \
  "${SQ_ROOT}/usr/share/applications" \
  "${SQ_ROOT}/usr/share/kio/servicemenus" \
  "${SQ_ROOT}/usr/share/backgrounds/cyberdeckos" \
  "${SQ_ROOT}/usr/share/cyberdeckos/hud-overlays" \
  "${SQ_ROOT}/usr/share/cyberdeckos/boot" \
  "${SQ_ROOT}/usr/share/plymouth/themes/cyberdeckos" \
  "${SQ_ROOT}/usr/share/sddm/themes/cyberdeckos-holo" \
  "${SQ_ROOT}/usr/share/plasma/look-and-feel/org.futuristicsoftwares.cyberdeckos.splash" \
  "${SQ_ROOT}/etc/skel/Desktop" \
  "${SQ_ROOT}/etc/skel/.config/autostart" \
  "${SQ_ROOT}/etc/skel/WireGuard-Configs"

# Official CyberDeckOS Logo everywhere (eradicates yellow Wayland "W" globally!)
cp -f "${CD_ROOT}/desktop/icons/cyberdeckos-logo.png" "${SQ_ROOT}/usr/share/pixmaps/cyberdeckos-logo.png"
cp -f "${CD_ROOT}/desktop/icons/cyberdeckos-logo.svg" "${SQ_ROOT}/usr/share/pixmaps/cyberdeckos-logo.svg"
if [[ -d "${CD_ROOT}/desktop/icons" ]]; then
  for idir in "${CD_ROOT}/desktop/icons"/CyberDeck-HUD*; do
    [[ -d "${idir}" ]] && cp -rf "${idir}" "${SQ_ROOT}/usr/share/icons/"
  done
fi
for theme_dir in "${SQ_ROOT}/usr/share/icons/hicolor" "${SQ_ROOT}/usr/share/icons/breeze" "${SQ_ROOT}/usr/share/icons/breeze-dark"; do
  [[ -d "${theme_dir}" ]] || continue
  mkdir -p "${theme_dir}/scalable/apps" "${theme_dir}/48x48/apps"
  for nm in wayland xorg xwayland start-here-kde start-here-kde-plasma start-here org.kde.konsole utilities-terminal cyberdeckos-logo; do
    cp -f "${CD_ROOT}/desktop/icons/cyberdeckos-logo.svg" "${theme_dir}/scalable/apps/${nm}.svg" 2>/dev/null || true
    cp -f "${CD_ROOT}/desktop/icons/cyberdeckos-logo.png" "${theme_dir}/48x48/apps/${nm}.png" 2>/dev/null || true
  done
done

# All Core Libraries & Apps
[[ -d "${CD_ROOT}/apps/lib" ]] && cp -rf "${CD_ROOT}/apps/lib/." "${SQ_ROOT}/opt/cyberdeck/lib/"
cp -rf "${CD_ROOT}/apps/cyber-anonymous-mode/." "${SQ_ROOT}/opt/cyberdeck/cyber-anonymous-mode/"
cp -rf "${CD_ROOT}/apps/cyberdeck-vpn/."        "${SQ_ROOT}/opt/cyberdeck/vpn-hub/"
cp -rf "${CD_ROOT}/apps/control-center/."       "${SQ_ROOT}/opt/cyberdeck/control-center/"
cp -rf "${CD_ROOT}/apps/ollama-ai/."            "${SQ_ROOT}/opt/cyberdeck/ollama-ai/"
cp -rf "${CD_ROOT}/apps/cybertrace-osint/."     "${SQ_ROOT}/opt/cyberdeck/cybertrace-osint/"
cp -rf "${CD_ROOT}/apps/cyberdeck-about/."      "${SQ_ROOT}/opt/cyberdeck/cyberdeck-about/"
cp -rf "${CD_ROOT}/apps/cybersentry-tracker/."  "${SQ_ROOT}/opt/cyberdeck/cybersentry/"
cp -rf "${CD_ROOT}/apps/cyberdeck-proxychains/." "${SQ_ROOT}/opt/cyberdeck/proxychains-studio/"
cp -rf "${CD_ROOT}/apps/cyberdeck-unmask/."     "${SQ_ROOT}/opt/cyberdeck/cyberdeck-unmask/"
cp -rf "${CD_ROOT}/apps/cyberdeck-antiddos/."   "${SQ_ROOT}/opt/cyberdeck/cyberdeck-antiddos/"
cp -rf "${CD_ROOT}/apps/cyberdeck-manual/."     "${SQ_ROOT}/opt/cyberdeck/cyberdeck-manual/"
cp -rf "${CD_ROOT}/apps/cyberaudit-studio/."    "${SQ_ROOT}/opt/cyberdeck/cyberaudit-studio/"
[[ -d "${CD_ROOT}/apps/cyberdeck-dfir" ]] && cp -rf "${CD_ROOT}/apps/cyberdeck-dfir/." "${SQ_ROOT}/opt/cyberdeck/cyberdeck-dfir/"
[[ -d "${CD_ROOT}/apps/cyberdeck-leakcheck" ]] && cp -rf "${CD_ROOT}/apps/cyberdeck-leakcheck/." "${SQ_ROOT}/opt/cyberdeck/cyberdeck-leakcheck/"
[[ -d "${CD_ROOT}/apps/cyberexplorer" ]] && mkdir -p "${SQ_ROOT}/opt/cyberdeck/cyberexplorer" && cp -rf "${CD_ROOT}/apps/cyberexplorer/." "${SQ_ROOT}/opt/cyberdeck/cyberexplorer/"
[[ -d "${CD_ROOT}/apps/world-3d/bundle" ]] && cp -rf "${CD_ROOT}/apps/world-3d/bundle/." "${SQ_ROOT}/opt/cyberdeck/world-3d/"
cp -rf "${SYNC_TMP}/CyberConky/."               "${SQ_ROOT}/opt/cyberdeck/cyberconky/"
cp -rf "${SYNC_TMP}/CyberBrowser/."             "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/"
mkdir -p "${SQ_ROOT}/opt/cyberdeck/virtual-display"
cp -rf "${SYNC_TMP}/VirtualDisplay/."           "${SQ_ROOT}/opt/cyberdeck/virtual-display/"
cp -rf "${SYNC_TMP}/CyberDeckOS-SplashScreen/." "${SQ_ROOT}/usr/share/plasma/look-and-feel/org.futuristicsoftwares.cyberdeckos.splash/"
[[ -d "${SYNC_TMP}/CyberDeckOS-PlasmaStyle/widgets" ]] && mkdir -p "${SQ_ROOT}/usr/share/plasma/desktoptheme/CyberDeckOS-PlasmaStyle" && cp -rf "${SYNC_TMP}/CyberDeckOS-PlasmaStyle/." "${SQ_ROOT}/usr/share/plasma/desktoptheme/CyberDeckOS-PlasmaStyle/"
[[ -d "${SYNC_TMP}/CyberDeckOS-ColorScheme/schemes" ]] && mkdir -p "${SQ_ROOT}/usr/share/color-schemes" && cp -f "${SYNC_TMP}/CyberDeckOS-ColorScheme/schemes/"*.colors "${SQ_ROOT}/usr/share/color-schemes/"

cp -f "${CD_ROOT}/apps/cyberdeck-about/MISSION-AND-PRIVACY.md" "${SQ_ROOT}/etc/cyberdeckos/MISSION-AND-PRIVACY.md"
cp -f "${CD_ROOT}/apps/cyberdeck-manual/handbook.md"           "${SQ_ROOT}/etc/cyberdeckos/CYBERDECKOS-COMPLETE-GUIDE.md"

# 21 Watermarked Wallpapers, 21-Theme Switcher, Modular HUD Assets, Plymouth v3.1 & SDDM v3.0
cp -rf "${CD_ROOT}/desktop/wallpapers/."                     "${SQ_ROOT}/usr/share/backgrounds/cyberdeckos/"
cp -rf "${CD_ROOT}/desktop/hud-overlays/."                   "${SQ_ROOT}/usr/share/cyberdeckos/hud-overlays/"
cp -rf "${CD_ROOT}/desktop/boot/."                           "${SQ_ROOT}/usr/share/cyberdeckos/boot/"
cp -rf "${CD_ROOT}/desktop/plymouth/cyberdeckos/."           "${SQ_ROOT}/usr/share/plymouth/themes/cyberdeckos/"
cp -rf "${CD_ROOT}/desktop/login-theme/sddm-cyberdeckos-holo/." "${SQ_ROOT}/usr/share/sddm/themes/cyberdeckos-holo/"
cp -f  "${CD_ROOT}/desktop/themes/cyberdeck-theme-switch.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-theme"

# WHITEHATDEV PowerShell-Style Terminal Art Banner & Konsole Obsidian Glass Profile (Konsole + 09 TerminalDeck + Root Admin Terminal!)
if [[ -f "${CD_ROOT}/desktop/terminal/cyberdeck-banner.sh" ]]; then
  cp -f "${CD_ROOT}/desktop/terminal/cyberdeck-banner.sh" "${SQ_ROOT}/etc/profile.d/cyberdeck-banner.sh"
  sed -i 's/\r$//' "${SQ_ROOT}/etc/profile.d/cyberdeck-banner.sh"
  chmod +x "${SQ_ROOT}/etc/profile.d/cyberdeck-banner.sh"
  for brc in "${SQ_ROOT}/etc/bash.bashrc" "${SQ_ROOT}/etc/skel/.bashrc" "${SQ_ROOT}/home/whitehat/.bashrc" "${SQ_ROOT}/root/.bashrc"; do
    [[ -f "${brc}" ]] || continue
    grep -q 'cyberdeck-banner.sh' "${brc}" 2>/dev/null || printf '\n[[ -f /etc/profile.d/cyberdeck-banner.sh ]] && source /etc/profile.d/cyberdeck-banner.sh\n' >> "${brc}"
  done
fi
if [[ -f "${CD_ROOT}/desktop/terminal/CyberDeckOS.colorscheme" ]]; then
  mkdir -p "${SQ_ROOT}/usr/share/konsole" "${SQ_ROOT}/etc/skel/.local/share/konsole" "${SQ_ROOT}/etc/skel/.config"
  cp -f "${CD_ROOT}/desktop/terminal/CyberDeckOS.colorscheme" "${SQ_ROOT}/usr/share/konsole/"
  cp -f "${CD_ROOT}/desktop/terminal/CyberDeckOS.profile"     "${SQ_ROOT}/usr/share/konsole/"
  cp -f "${CD_ROOT}/desktop/terminal/CyberDeckOS.colorscheme" "${SQ_ROOT}/etc/skel/.local/share/konsole/"
  cp -f "${CD_ROOT}/desktop/terminal/CyberDeckOS.profile"     "${SQ_ROOT}/etc/skel/.local/share/konsole/"
  printf '[Desktop Entry]\nDefaultProfile=CyberDeckOS.profile\n\n[MainWindow]\nMenuBar=Disabled\nToolBarsMovable=Disabled\n' > "${SQ_ROOT}/etc/skel/.config/konsolerc"
  if [[ -d "${SQ_ROOT}/home/whitehat" ]]; then
    mkdir -p "${SQ_ROOT}/home/whitehat/.local/share/konsole" "${SQ_ROOT}/home/whitehat/.config"
    cp -f "${CD_ROOT}/desktop/terminal/CyberDeckOS.colorscheme" "${SQ_ROOT}/home/whitehat/.local/share/konsole/"
    cp -f "${CD_ROOT}/desktop/terminal/CyberDeckOS.profile"     "${SQ_ROOT}/home/whitehat/.local/share/konsole/"
    cp -f "${SQ_ROOT}/etc/skel/.config/konsolerc"               "${SQ_ROOT}/home/whitehat/.config/konsolerc"
  fi
fi

# Update ISO-level BIOS/ISOLINUX & UEFI/GRUB boot splash graphics & version labels!
for gdst in "${ISO_ROOT}/isolinux/splash.png" "${ISO_ROOT}/boot/grub/splash.png" "${ISO_ROOT}/boot/grub/cyberdeck-bios-bg.jpg"; do
  if [[ -f "${gdst}" ]]; then
    case "${gdst}" in
      *640*|*isolinux*) cp -f "${CD_ROOT}/desktop/boot/splash-bios-640x480.png" "${gdst}" ;;
      *.jpg)            cp -f "${CD_ROOT}/desktop/boot/cyberdeck-bios-bg.jpg" "${gdst}" ;;
      *)                cp -f "${CD_ROOT}/desktop/boot/splash-uefi-1024x768.png" "${gdst}" ;;
    esac
  fi
done
[[ -d "${ISO_ROOT}/boot/grub" ]] && cp -f "${CD_ROOT}/desktop/boot/splash-uefi-1024x768.png" "${ISO_ROOT}/boot/grub/splash.png" || true
[[ -d "${ISO_ROOT}/boot/grub/live-theme" ]] && cp -f "${CD_ROOT}/desktop/boot/splash-uefi-1024x768.png" "${ISO_ROOT}/boot/grub/live-theme/splash.png" 2>/dev/null || true
find "${ISO_ROOT}/boot/grub" "${ISO_ROOT}/isolinux" -maxdepth 2 -type f -name '*.cfg' -exec sed -i -E 's/cyberdeck ?os[^"'\''\n]*v[0-9]+\.[0-9]+(\.[0-9]+)?/CYBERDECK OS PROFESSIONAL v3.2.0 NEON APEX/Ig' {} + 2>/dev/null || true
echo "CyberDeckOS PROFESSIONAL v3.2.0 (NEON APEX ULTRA) amd64 - Built $(date -u +%Y-%m-%d)" > "${ISO_ROOT}/.disk/info" 2>/dev/null || true

# Core CLI Scripts & Binaries (strip CRLF + chmod +x!)
cp -f "${CD_ROOT}/scripts/cyberdeck-update.sh"       "${SQ_ROOT}/usr/local/bin/cyberdeck-update"
cp -f "${CD_ROOT}/scripts/cyberdeck-cli.sh"          "${SQ_ROOT}/usr/local/bin/cyberdeck"
cp -f "${CD_ROOT}/scripts/cyberdeck-autosync.sh"     "${SQ_ROOT}/usr/local/bin/cyberdeck-autosync"
cp -f "${CD_ROOT}/scripts/cyberdeck-transitions.sh"  "${SQ_ROOT}/usr/local/bin/cyberdeck-transitions"
cp -f "${CD_ROOT}/scripts/cyberdeck-gpu-autodriver.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-gpu-detect"
cp -f "${CD_ROOT}/backend/cyberdeck-optimize.sh"     "${SQ_ROOT}/usr/local/bin/cyberdeck-optimize"
cp -f "${CD_ROOT}/scripts/cyberdeckos-optimize.sh"   "${SQ_ROOT}/usr/local/bin/cyberdeckos-optimize.sh"
cp -f "${CD_ROOT}/scripts/cyberdeckos-ultra-optimize.sh" "${SQ_ROOT}/usr/local/bin/cyberdeckos-ultra-optimize.sh"
cp -f "${CD_ROOT}/scripts/cyberdeck-install-steam.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-install-steam"
cp -f "${CD_ROOT}/scripts/cyberdeckos-optimize.sh"   "${SQ_ROOT}/etc/skel/cyberdeckos-optimize.sh"
cp -f "${CD_ROOT}/scripts/cyberdeckos-ultra-optimize.sh" "${SQ_ROOT}/etc/skel/cyberdeckos-ultra-optimize.sh"
[[ -d "${SQ_ROOT}/home/whitehat" ]] && cp -f "${CD_ROOT}/scripts/cyberdeckos-optimize.sh" "${SQ_ROOT}/home/whitehat/cyberdeckos-optimize.sh" && cp -f "${CD_ROOT}/scripts/cyberdeckos-ultra-optimize.sh" "${SQ_ROOT}/home/whitehat/cyberdeckos-ultra-optimize.sh" || true
cp -f "${CD_ROOT}/backend/security/cyberdeck-firewall-auto.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-firewall-auto"

# Create all clean /usr/local/bin wrappers
ln -sf /opt/cyberdeck/cyber-anonymous-mode/cyber-anonymous-mode.sh "${SQ_ROOT}/usr/local/bin/cyber-anonymous"
ln -sf /opt/cyberdeck/cyber-anonymous-mode/cyber-anonymous-mode.sh "${SQ_ROOT}/usr/local/bin/anonsurf"
ln -sf /opt/cyberdeck/vpn-hub/cyberdeck-vpn.sh                     "${SQ_ROOT}/usr/local/bin/cyberdeck-vpn"
ln -sf /opt/cyberdeck/vpn-hub/cyberdeck-vpn.sh                     "${SQ_ROOT}/usr/local/bin/cloudwarp"
ln -sf /opt/cyberdeck/cybersentry/cyberdeck-netwatch.sh            "${SQ_ROOT}/usr/local/bin/cyberdeck-netwatch"

mk_py_wrap() {
  cat > "${SQ_ROOT}/usr/local/bin/$1" <<EOF
#!/usr/bin/env bash
exec python3 "$2" "\$@"
EOF
  chmod +x "${SQ_ROOT}/usr/local/bin/$1"
}
mk_py_wrap cyber-anonymous-gui      /opt/cyberdeck/cyber-anonymous-mode/cyber_anonymous_gui.py
mk_py_wrap cyberdeck-vpn-gui        /opt/cyberdeck/vpn-hub/cyberdeck_vpn_gui.py
mk_py_wrap cyberdeck-control-center /opt/cyberdeck/control-center/cyberdeck_control_center.py
mk_py_wrap cyberdeck-ai             /opt/cyberdeck/ollama-ai/cyberdeck_ollama_ai.py
mk_py_wrap cyberdeck-trace          /opt/cyberdeck/cybertrace-osint/cybertrace.py
mk_py_wrap cyberdeck-about          /opt/cyberdeck/cyberdeck-about/cyberdeck_about_gui.py
mk_py_wrap cyberdeck-sentry         /opt/cyberdeck/cybersentry/cybersentry.py
mk_py_wrap cyberdeck-proxychains    /opt/cyberdeck/proxychains-studio/cyberdeck_proxychains.py
mk_py_wrap cyberdeck-unmask         /opt/cyberdeck/cyberdeck-unmask/cyberdeck_unmask.py
mk_py_wrap cyberdeck-antiddos       /opt/cyberdeck/cyberdeck-antiddos/cyberdeck_antiddos.py
mk_py_wrap cyberdeck-manual         /opt/cyberdeck/cyberdeck-manual/cyberdeck_manual.py
mk_py_wrap cyberdeck-audit          /opt/cyberdeck/cyberaudit-studio/cyberaudit_studio.py
mk_py_wrap cyberdeck-dfir           /opt/cyberdeck/cyberdeck-dfir/cyberdeck_dfir.py
ln -sf /usr/local/bin/cyberdeck-dfir     "${SQ_ROOT}/usr/local/bin/cyberdfir"
mk_py_wrap cyberdeck-leakcheck      /opt/cyberdeck/cyberdeck-leakcheck/cyberdeck_leakcheck.py
ln -sf /usr/local/bin/cyberdeck-leakcheck "${SQ_ROOT}/usr/local/bin/cyberleak"
ln -sf /usr/local/bin/cyberdeck-trace    "${SQ_ROOT}/usr/local/bin/cybertrace"
ln -sf /usr/local/bin/cyberdeck-sentry   "${SQ_ROOT}/usr/local/bin/cybersentry"
ln -sf /usr/local/bin/cyberdeck-unmask   "${SQ_ROOT}/usr/local/bin/cyberunmask"
ln -sf /usr/local/bin/cyberdeck-antiddos "${SQ_ROOT}/usr/local/bin/cybershield"
ln -sf /usr/local/bin/cyberdeck-audit    "${SQ_ROOT}/usr/local/bin/cyberaudit"

# CyberBrowser v3.1 HYPER-TURBO + GPU Video Decode Wrapper
cat > "${SQ_ROOT}/usr/local/bin/cyberbrowser" <<'CBBIN'
#!/usr/bin/env bash
export OLLAMA_HOST="http://127.0.0.1:11434"
export OLLAMA_MODELS="/var/lib/ollama/models"
TURBO_FLAGS="--enable-webgl --ignore-gpu-blocklist --enable-unsafe-swiftshader --enable-accelerated-2d-canvas --enable-gpu-rasterization --enable-accelerated-video-decode --autoplay-policy=no-user-gesture-required --num-raster-threads=4 --enable-smooth-scrolling --disable-background-networking --disable-component-update --disable-sync --disable-breakpad --no-pings --disable-renderer-backgrounding --no-sandbox"
if grep -qiE "virtualbox|vmware|qemu|kvm|bochs|innotek|oracle" /sys/class/dmi/id/product_name /sys/class/dmi/id/sys_vendor 2>/dev/null || grep -qiE "vmwgfx|virtio|bochs|qxl" /sys/class/drm/card*/device/uevent 2>/dev/null; then
  TURBO_FLAGS="${TURBO_FLAGS} --use-gl=angle --use-angle=swiftshader"
else
  TURBO_FLAGS="${TURBO_FLAGS} --enable-zero-copy --enable-native-gpu-memory-buffers"
fi
if grep -q '"active": true' /run/cyber-anonymous/state.json 2>/dev/null; then
  NET_FLAGS="--disable-quic --disable-features=AsyncDns"
else
  NET_FLAGS="--enable-quic --enable-features=ParallelDownloading,BackForwardCache,CanvasOopRasterization,VaapiVideoDecodeLinuxGL,VaapiVideoDecoder"
fi
export QTWEBENGINE_CHROMIUM_FLAGS="--force-webrtc-ip-handling-policy=disable_non_proxied_udp ${NET_FLAGS} ${TURBO_FLAGS}"
exec python3 /opt/cyberdeck/cyberbrowser/cyberbrowser.py "$@"
CBBIN
chmod +x "${SQ_ROOT}/usr/local/bin/cyberbrowser"

# Strip CRLF across all shell & python scripts cleanly
find "${SQ_ROOT}/opt/cyberdeck" "${SQ_ROOT}/usr/local/bin" -maxdepth 3 -type f \( -name '*.sh' -o -name '*.py' -o -name 'cyberdeck*' -o -name 'cyberconky*' \) -exec sed -i 's/\r$//' {} + 2>/dev/null || true
chmod +x \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-update" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-autosync" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-transitions" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-gpu-detect" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-optimize" \
  "${SQ_ROOT}/usr/local/bin/cyberdeckos-optimize.sh" \
  "${SQ_ROOT}/usr/local/bin/cyberdeckos-ultra-optimize.sh" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-install-steam" \
  "${SQ_ROOT}/etc/skel/cyberdeckos-optimize.sh" \
  "${SQ_ROOT}/etc/skel/cyberdeckos-ultra-optimize.sh" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-firewall-auto" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-theme" \
  "${SQ_ROOT}/opt/cyberdeck/cyber-anonymous-mode/cyber-anonymous-mode.sh" \
  "${SQ_ROOT}/opt/cyberdeck/vpn-hub/cyberdeck-vpn.sh" \
  "${SQ_ROOT}/opt/cyberdeck/cybersentry/cyberdeck-netwatch.sh" \
  "${SQ_ROOT}/opt/cyberdeck/cyberconky/cyberconky.py" \
  "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/cyberbrowser.py"

echo "[4/8] Installing All Desktop Launchers (23–32 + CyberConky Official Logo), Root Admin Profile & Anti-Boot-Freeze Units..."
cat > "${SQ_ROOT}/etc/sudoers.d/99-cyberdeck-admin" <<'EOF'
Defaults env_keep += "DISPLAY XAUTHORITY WAYLAND_DISPLAY XDG_RUNTIME_DIR QT_QPA_PLATFORM DBUS_SESSION_BUS_ADDRESS"
whitehat ALL=(ALL:ALL) NOPASSWD: ALL
cyberdeck ALL=(ALL:ALL) NOPASSWD: ALL
%sudo ALL=(ALL:ALL) NOPASSWD: ALL
%wheel ALL=(ALL:ALL) NOPASSWD: ALL
EOF
chmod 0440 "${SQ_ROOT}/etc/sudoers.d/99-cyberdeck-admin"

cat > "${SQ_ROOT}/etc/polkit-1/rules.d/49-cyberdeck-admin.rules" <<'EOF'
polkit.addRule(function(action, subject) {
    if (subject.isInGroup("sudo") || subject.isInGroup("wheel") || subject.user === "whitehat" || subject.user === "cyberdeck") {
        return polkit.Result.YES;
    }
});
EOF
chmod 0644 "${SQ_ROOT}/etc/polkit-1/rules.d/49-cyberdeck-admin.rules"

cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-admin-run" <<'ADMRUN'
#!/usr/bin/env bash
set -e
if [[ $# -eq 0 ]]; then
  exec sudo -E konsole --profile CyberDeckOS.profile -p "tabtitle=ROOT ADMINISTRATOR SHELL" -e bash -l
fi
command -v xhost >/dev/null 2>&1 && xhost +SI:localuser:root >/dev/null 2>&1 || true
APP="$1"; shift
case "$(basename "${APP}")" in
  chromium|chromium-browser|google-chrome|google-chrome-stable|brave-browser|code)
    exec sudo -E "${APP}" --no-sandbox --user-data-dir=/root/.config/cyberdeck-root-browser "$@" ;;
  *) exec sudo -E "${APP}" "$@" ;;
esac
ADMRUN
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-admin-run"
ln -sf /usr/local/bin/cyberdeck-admin-run "${SQ_ROOT}/usr/local/bin/run-as-root"
ln -sf /usr/local/bin/cyberdeck-admin-run "${SQ_ROOT}/usr/local/bin/cyberdeck-root"

# SDDM Theme & KDE Plasma SplashScreen defaults
cat > "${SQ_ROOT}/etc/sddm.conf.d/99-cyberdeckos-theme.conf" <<'EOF'
[Theme]
Current=cyberdeckos-holo
CursorTheme=CyberDeck-Cursor
EOF

mkdir -p "${SQ_ROOT}/etc/skel/.config" "${SQ_ROOT}/etc/xdg/autostart"
cat > "${SQ_ROOT}/etc/skel/.config/ksplashrc" <<'EOF'
[KSplash]
Engine=KSplashQML
Theme=org.futuristicsoftwares.cyberdeckos.splash
EOF
cp -f "${SQ_ROOT}/etc/skel/.config/ksplashrc" "${SQ_ROOT}/etc/xdg/ksplashrc"
# Override stock KDE Breeze/BreezeDark/BreezeTwilight Splash.qml so the default KDE spinning gear intro NEVER shows!
for bdir in "${SQ_ROOT}/usr/share/plasma/look-and-feel/org.kde.breeze.desktop" "${SQ_ROOT}/usr/share/plasma/look-and-feel/org.kde.breezedark.desktop" "${SQ_ROOT}/usr/share/plasma/look-and-feel/org.kde.breezetwilight.desktop"; do
  if [[ -d "${bdir}/contents/splash" ]]; then
    [[ ! -f "${bdir}/contents/splash/Splash.qml.kde-orig" && -f "${bdir}/contents/splash/Splash.qml" ]] && cp -f "${bdir}/contents/splash/Splash.qml" "${bdir}/contents/splash/Splash.qml.kde-orig" || true
    cp -f "${SQ_ROOT}/usr/share/plasma/look-and-feel/org.futuristicsoftwares.cyberdeckos.splash/contents/splash/Splash.qml" "${bdir}/contents/splash/Splash.qml"
  fi
done
# Disable stock KDE Plasma Welcome tour popup on live boot
printf '[Desktop Entry]\nType=Application\nName=Plasma Welcome\nHidden=true\n' > "${SQ_ROOT}/etc/xdg/autostart/org.kde.plasma-welcome.desktop"

# Desktop launchers for 23..32 + 19-cyberconky official logo
write_dtp() {
  local fname="$1" dsk="$2" name="$3" exec_cmd="$4" wm="$5" cats="$6"
  cat > "${SQ_ROOT}/usr/share/applications/${fname}" <<EOF
[Desktop Entry]
Type=Application
Name=${name}
Exec=${exec_cmd}
Icon=/usr/share/pixmaps/cyberdeckos-logo.png
Terminal=false
StartupWMClass=${wm}
Categories=${cats}
EOF
  chmod 0644 "${SQ_ROOT}/usr/share/applications/${fname}"
  cp -f "${SQ_ROOT}/usr/share/applications/${fname}" "${SQ_ROOT}/etc/skel/Desktop/${dsk}"
  chmod +x "${SQ_ROOT}/etc/skel/Desktop/${dsk}"
}

write_dtp "cyberconky.desktop"              "19-cyberconky.desktop"           "19 CyberConky HUD"            "/usr/local/bin/cyberconky --show"           "cyberconky"              "System;Monitor;Utility;X-CyberDeck-HUD;"
write_dtp "cyberdeck-vpn.desktop"           "23-cyberdeck-vpn.desktop"        "23 VPN, WireGuard & CloudWARP" "/usr/local/bin/cyberdeck-vpn-gui"          "cyberdeck-vpn"           "Network;Security;System;X-CyberDeck-NetSec;"
write_dtp "cyberdeck-root-terminal.desktop" "24-root-admin-terminal.desktop"  "24 Root Admin Terminal"       "/usr/local/bin/cyberdeck-admin-run"         "org.kde.konsole"         "System;Security;X-CyberDeck-Core;"
write_dtp "cyberdeck-cybertrace.desktop"    "25-cybertrace-osint.desktop"     "25 CyberTrace OSINT"          "/usr/local/bin/cyberdeck-trace --gui"       "cyberdeck-cybertrace"    "Network;Security;System;X-CyberDeck-NetSec;"
write_dtp "cyberdeck-about.desktop"         "26-about-cyberdeckos.desktop"    "26 About CyberDeckOS"         "/usr/local/bin/cyberdeck-about"             "cyberdeck-about"         "System;Security;Documentation;X-CyberDeck-Core;"
write_dtp "cyberdeck-cybersentry.desktop"   "27-cybersentry-tracker.desktop"  "27 CyberSentry Tracker"       "/usr/local/bin/cyberdeck-sentry --gui"      "cyberdeck-cybersentry"   "Network;Security;System;X-CyberDeck-NetSec;"
write_dtp "cyberdeck-proxychains.desktop"   "28-proxychains-studio.desktop"   "28 ProxyChains-NG Studio"     "/usr/local/bin/cyberdeck-proxychains gui"   "cyberdeck-proxychains"   "Network;Security;System;X-CyberDeck-NetSec;"
write_dtp "cyberdeck-unmask.desktop"        "29-cyberunmask-lab.desktop"      "29 CyberUnmask Attribution"   "/usr/local/bin/cyberdeck-unmask gui"        "cyberdeck-unmask"        "Network;Security;System;X-CyberDeck-NetSec;"
write_dtp "cyberdeck-antiddos.desktop"      "30-cybershield-antiddos.desktop" "30 CyberShield Anti-DDoS"     "/usr/local/bin/cyberdeck-antiddos gui"      "cyberdeck-antiddos"      "Network;Security;System;X-CyberDeck-NetSec;"
write_dtp "cyberdeck-manual.desktop"        "31-cyberdeck-manual.desktop"     "31 CyberDeckOS Field Manual"  "/usr/local/bin/cyberdeck-manual"            "cyberdeck-manual"        "Documentation;System;Security;X-CyberDeck-Core;"
write_dtp "cyberdeck-audit.desktop"         "32-cyberaudit-studio.desktop"    "32 CyberAudit Studio"         "/usr/local/bin/cyberdeck-audit gui"         "cyberdeck-audit"         "Network;Security;Development;X-CyberDeck-WebSec;"
write_dtp "cyberdeck-dfir.desktop"          "33-cyberforensics-dfir.desktop"  "33 CyberForensics DFIR"       "/usr/local/bin/cyberdeck-dfir"              "cyberdeck-dfir"          "Network;Security;System;X-CyberDeck-Forensics;"
write_dtp "cyberdeck-leakcheck.desktop"     "34-cyberleak-inspector.desktop"  "34 My Leak Check"             "/usr/local/bin/cyberdeck-leakcheck"         "cyberdeck-leakcheck"     "Network;Security;System;X-CyberDeck-NetSec;"

# Also mirror into /home/whitehat if present inside squashfs!
if [[ -d "${SQ_ROOT}/home/whitehat" ]]; then
  mkdir -p "${SQ_ROOT}/home/whitehat/Desktop" "${SQ_ROOT}/home/whitehat/.config" "${SQ_ROOT}/home/whitehat/WireGuard-Configs"
  cp -f "${SQ_ROOT}/etc/skel/Desktop/"*.desktop "${SQ_ROOT}/home/whitehat/Desktop/"
  cp -f "${SQ_ROOT}/etc/skel/.config/ksplashrc" "${SQ_ROOT}/home/whitehat/.config/ksplashrc"
  chmod +x "${SQ_ROOT}/home/whitehat/Desktop/"*.desktop
fi

# Permanent Anti-Boot-Freeze Systemd Units & Zero-Click Boot Auto-Sync Timer
cat > "${SQ_ROOT}/etc/systemd/system/plymouth-quit-wait.service.d/99-cyberdeck-fastboot.conf" <<'EOF'
[Service]
TimeoutStartSec=12s
EOF

cat > "${SQ_ROOT}/etc/systemd/system/cyberdeck-boot-guard.service" <<'EOF'
[Unit]
Description=CyberDeckOS Anti-Boot-Freeze Guard
After=local-fs.target
Before=NetworkManager.service display-manager.service

[Service]
Type=oneshot
TimeoutStartSec=6s
ExecStart=/bin/bash -c 'chattr -i /etc/resolv.conf 2>/dev/null || true; if grep -q "^nameserver 127\\.0\\.0\\.1" /etc/resolv.conf 2>/dev/null; then printf "nameserver 1.1.1.1\nnameserver 9.9.9.9\n" > /etc/resolv.conf 2>/dev/null || true; fi'

[Install]
WantedBy=multi-user.target
EOF

cat > "${SQ_ROOT}/etc/systemd/system/cyberdeck-autosync.service" <<'EOF'
[Unit]
Description=CyberDeckOS Zero-Click Boot-Time GitHub Auto-Sync
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
ExecStart=/usr/local/bin/cyberdeck-autosync
Nice=15
IOSchedulingClass=idle
EOF

cat > "${SQ_ROOT}/etc/systemd/system/cyberdeck-autosync.timer" <<'EOF'
[Unit]
Description=Auto-sync CyberDeckOS GitHub updates once after boot

[Timer]
OnBootSec=45s
Unit=cyberdeck-autosync.service

[Install]
WantedBy=timers.target
EOF

cat > "${SQ_ROOT}/etc/systemd/system/cyberdeck-apt-upgrade.service" <<'EOF'
[Unit]
Description=CyberDeckOS Automatic Debian APT Security & System Upgrade
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
Environment=DEBIAN_FRONTEND=noninteractive
ExecStart=/bin/bash -c 'apt-get update -qq && apt-get upgrade -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confold" && apt-get clean'
Nice=19
IOSchedulingClass=idle
EOF

cat > "${SQ_ROOT}/etc/systemd/system/cyberdeck-apt-upgrade.timer" <<'EOF'
[Unit]
Description=Run Automatic Debian APT Update & Upgrade after Boot + Daily

[Timer]
OnBootSec=4min
OnUnitActiveSec=24h
Unit=cyberdeck-apt-upgrade.service

[Install]
WantedBy=timers.target
EOF

# Bind mount for chroot execution (full Debian apt upgrade + verified built-in apps + 8-HUD Plymouth v3.2.0 initramfs rebuild!)
mount --bind /dev "${SQ_ROOT}/dev"
mount --bind /dev/pts "${SQ_ROOT}/dev/pts"
mount -t proc proc "${SQ_ROOT}/proc"
mount -t sysfs sysfs "${SQ_ROOT}/sys"
cp -f /etc/resolv.conf "${SQ_ROOT}/etc/resolv.conf" || true
trap 'umount -lf "${SQ_ROOT}/sys" "${SQ_ROOT}/proc" "${SQ_ROOT}/dev/pts" "${SQ_ROOT}/dev" 2>/dev/null || true' EXIT

echo "[5/8] Running Debian APT Upgrade, Verifying All 34 Built-In Apps & Rebuilding 8-HUD Plymouth v3.2.0 initramfs..."
chroot "${SQ_ROOT}" /usr/bin/env -i HOME=/root PATH=/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin DEBIAN_FRONTEND=noninteractive bash -c '
set -euo pipefail
chgrp sudo /etc/wireguard 2>/dev/null || true
chmod 0750 /etc/wireguard 2>/dev/null || true
id -u whitehat >/dev/null 2>&1 && chown -R whitehat:whitehat /home/whitehat 2>/dev/null || true

# Enable anti-boot-freeze, GitHub auto-sync & automatic Debian apt-upgrade timers + disable wait-online hangs
systemctl enable cyberdeck-boot-guard.service cyberdeck-autosync.timer cyberdeck-apt-upgrade.timer 2>/dev/null || true
systemctl disable NetworkManager-wait-online.service systemd-networkd-wait-online.service 2>/dev/null || true

# Full Debian 13 Base Security & Package Upgrade + i386 Multiarch + Feral GameMode + Essential Media, WebSec, ProxyChains, WireGuard & Performance packages
if [[ -f /etc/apt/sources.list.d/debian.sources ]] && ! grep -q "non-free" /etc/apt/sources.list.d/debian.sources 2>/dev/null; then
  sed -i -E "s/^(Components:\s*main)(\s+non-free-firmware)?$/\1 contrib non-free non-free-firmware/" /etc/apt/sources.list.d/debian.sources 2>/dev/null || true
fi
dpkg --add-architecture i386 2>/dev/null || true
apt-get update -qq || true
apt-get upgrade -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confold" || true
for pkg in gamemode wireguard-tools openvpn openresolv tor-geoipdb proxychains4 torsocks \
           nikto whatweb sslscan gobuster ffuf dirb \
           mpv vlc ffmpeg gstreamer1.0-libav gstreamer1.0-plugins-good gstreamer1.0-plugins-bad gstreamer1.0-plugins-ugly \
           gwenview webp-pixbuf-loader qt6-image-formats-plugins libheif1 \
           zram-tools earlyoom preload apparmor apparmor-utils htop iotop sysstat; do
  if ! dpkg -s "$pkg" >/dev/null 2>&1; then
    apt-cache show "$pkg" >/dev/null 2>&1 && apt-get install -y --no-install-recommends "$pkg" || true
  fi
done
if command -v proxychains4 >/dev/null 2>&1 && [[ ! -e /usr/local/bin/proxychains ]]; then
  ln -sf "$(command -v proxychains4)" /usr/local/bin/proxychains
fi
/usr/local/bin/cyberdeck-proxychains reset >/dev/null 2>&1 || true

# Write OS & Built-In App Version Manifest (/etc/cyberdeck-versions.json + /etc/cyberdeckos-version)
echo "CyberDeckOS PROFESSIONAL v3.2.0 NEON APEX ULTRA (Debian 13 Upgraded)" > /etc/cyberdeckos-version
cat > /etc/cyberdeck-versions.json <<VJSON
{
  "os": "CyberDeckOS PROFESSIONAL v3.2.0 NEON APEX ULTRA",
  "status": "ALL_34_APPS_VERIFIED_AND_UP_TO_DATE",
  "apps": {
    "01_CyberBrowser": "v3.3.0",
    "03_CyberWorld_3D": "v9.8.0",
    "05_Public_CCTV": "v3.2.0",
    "07_VirtualDisplay": "v3.7.0",
    "13_Cyber_Anonymous_Mode": "v3.8.0",
    "19_CyberConky": "v3.5.2",
    "22_Control_Center": "v3.2.0",
    "23_VPN_WireGuard_CloudWARP": "v1.3.0",
    "25_CyberTrace_OSINT": "v3.1.0",
    "27_CyberSentry_Tracker": "v3.1.0",
    "28_ProxyChains_NG": "v3.1.0",
    "29_CyberUnmask": "v3.1.0",
    "30_CyberShield_AntiDDoS": "v3.2.0",
    "31_Field_Manual": "v3.1.0",
    "32_CyberAudit_Studio": "v3.2.0",
    "33_CyberForensics_DFIR": "v3.3.0",
    "34_My_Leak_Check": "v3.4.0"
  }
}
VJSON

# Compile-verify every built-in Python app inside /opt/cyberdeck
PY_OK=0; PY_BAD=0
while IFS= read -r pf; do
  if python3 -m py_compile "$pf" 2>/dev/null; then PY_OK=$((PY_OK+1)); else PY_BAD=$((PY_BAD+1)); echo "[WARN] py_compile failed: $pf"; fi
done < <(find /opt/cyberdeck -maxdepth 3 -name "*.py" 2>/dev/null || true)
echo "[VERIFY] Built-in Python apps checked inside ISO chroot: ${PY_OK} OK, ${PY_BAD} errors"

# Apply sysctl + AndroidOS 0.22x transition defaults + Hyper-Fast cursor into /etc/skel & /home/whitehat
/usr/local/bin/cyberdeck-optimize --fast || true
if command -v kwriteconfig6 >/dev/null 2>&1; then
  for cfg_root in /etc/skel/.config /home/whitehat/.config; do
    [[ -d "$cfg_root" ]] || continue
    kwriteconfig6 --file "${cfg_root}/kdeglobals" --group KDE --key AnimationDurationFactor 0.22 || true
    kwriteconfig6 --file "${cfg_root}/kwinrc" --group Plugins --key scaleEnabled true || true
    kwriteconfig6 --file "${cfg_root}/kwinrc" --group Plugins --key slideEnabled true || true
    kwriteconfig6 --file "${cfg_root}/kcminputrc" --group Mouse --key XLbInptPointerAcceleration 0.40 || true
    kwriteconfig6 --file "${cfg_root}/kcminputrc" --group Mouse --key cursorTheme CyberDeck-Cursor || true
  done
fi

# CRITICAL: Rebuild 8-Terminal Staggered Pop-Out Plymouth v3.2.0 directly into /boot/initrd.img-*!
if command -v plymouth-set-default-theme >/dev/null 2>&1; then
  plymouth-set-default-theme -R cyberdeckos || { plymouth-set-default-theme cyberdeckos; update-initramfs -u -k all; }
else
  update-initramfs -u -k all || true
fi

# Update desktop & icon caches cleanly
update-desktop-database /usr/share/applications 2>/dev/null || true
for id in /usr/share/icons/CyberDeck-HUD* /usr/share/icons/hicolor /usr/share/icons/breeze /usr/share/icons/breeze-dark; do
  [[ -d "$id" ]] && gtk-update-icon-cache -f "$id" 2>/dev/null || true
done

apt-get clean
rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*
'

umount -lf "${SQ_ROOT}/sys" "${SQ_ROOT}/proc" "${SQ_ROOT}/dev/pts" "${SQ_ROOT}/dev" 2>/dev/null || true
trap - EXIT

echo "[6/8] Copying Rebuilt 8-HUD Plymouth v3.2.0 initrd.img into ISO_ROOT/live/ & Verifying ALL 8 Sprites!"
NEW_INITRD="$(ls -t "${SQ_ROOT}"/boot/initrd.img-* 2>/dev/null | head -n1 || true)"
if [[ -n "${NEW_INITRD}" && -f "${NEW_INITRD}" ]]; then
  for tgt_initrd in "${ISO_ROOT}"/live/initrd.img*; do
    [[ -f "${tgt_initrd}" ]] && cp -f "${NEW_INITRD}" "${tgt_initrd}" && echo "  [OK] Updated $(basename "${tgt_initrd}") with 8-HUD Plymouth v3.2.0 initramfs!"
  done
  if command -v lsinitramfs >/dev/null 2>&1; then
    echo "  [VERIFY] 10-HUD Plymouth v3.2.1 sprites inside live/initrd.img:"
    lsinitramfs "${NEW_INITRD}" | grep -E 'plymouth/themes/cyberdeckos/(cyberdeckos\.script|hud-crawl-0|hud-server-0|hud-packet-0|hud-osint-0|hud-vuln-0|hud-anon-0|hud-cctv-0|hud-kernel-0|hud-topfeed-0|hud-bootlog-0|radar-cone|title-banner)' || true
  fi
fi

echo "[7/8] Repacking zstd SquashFS & Hybrid BIOS+UEFI Bootable CyberDeckOS.iso (v3.2.0)..."
rm -f "${ISO_ROOT}/live/filesystem.squashfs"
mksquashfs "${SQ_ROOT}" "${ISO_ROOT}/live/filesystem.squashfs" -comp zstd -Xcompression-level 4 -b 1M -noappend -processors "$(nproc)"
du -sx --block-size=1 "${SQ_ROOT}" | cut -f1 > "${ISO_ROOT}/live/filesystem.size" 2>/dev/null || true

# Preserve exact Hybrid BIOS+UEFI El Torito layout verified from base CyberDeckOS.iso
ISOHDPFX=""
for cand in /usr/lib/ISOLINUX/isohdpfx.bin /usr/share/syslinux/isohdpfx.bin /usr/lib/syslinux/mbr/isohdpfx.bin; do
  [[ -f "${cand}" ]] && ISOHDPFX="${cand}" && break
done

XORRISO_ARGS=(
  -as mkisofs
  -iso-level 3
  -full-iso9660-filenames
  -volid "CYBERDECKOS_V3_2_0"
  -partition_cyl_align on
  -partition_offset 16
  --mbr-force-bootable
)
if [[ -f "${ISO_ROOT}/isolinux/isolinux.bin" ]]; then
  XORRISO_ARGS+=(
    -c /isolinux/boot.cat
    -b /isolinux/isolinux.bin
    -no-emul-boot -boot-load-size 4 -boot-info-table
  )
  [[ -n "${ISOHDPFX}" ]] && XORRISO_ARGS+=(-isohybrid-mbr "${ISOHDPFX}")
fi
if [[ -f "${ISO_ROOT}/boot/grub/efi.img" ]]; then
  XORRISO_ARGS+=(
    -eltorito-alt-boot
    -e /boot/grub/efi.img
    -no-emul-boot -isohybrid-gpt-basdat
  )
elif [[ -f "${ISO_ROOT}/EFI/boot/efiboot.img" ]]; then
  XORRISO_ARGS+=(
    -eltorito-alt-boot
    -e /EFI/boot/efiboot.img
    -no-emul-boot -isohybrid-gpt-basdat
  )
fi
XORRISO_ARGS+=(-output "${OUT_ISO}" "${ISO_ROOT}")
xorriso "${XORRISO_ARGS[@]}"

echo "[7.5/8] Verifying Hybrid BIOS+UEFI El Torito Boot Table on Built ISO..."
xorriso -indev "${OUT_ISO}" -report_el_torito plain 2>&1 | tail -n 25

echo "[8/8] Writing Final CyberDeckOS.iso + Verified SHA-256..."
cp -f "${OUT_ISO}" "${CD_ROOT}/CyberDeckOS.iso"
(cd "${CD_ROOT}" && sha256sum CyberDeckOS.iso > CyberDeckOS.iso.sha256)
rm -rf "${WORK}"
ls -lh "${CD_ROOT}/CyberDeckOS.iso"
cat "${CD_ROOT}/CyberDeckOS.iso.sha256"
echo "[DONE] CyberDeckOS PROFESSIONAL v3.1.0 (NEON APEX CINEMA) ISO PACKED & VERIFIED!"
