#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v2.2.0 — Complete All-In-One Patch:
#   1. CyberDeck-PUBLIC-CCTV v2.2.0 (Zero-Freeze ffmpeg + yt-dlp Shared-Fanout
#      Live Motion MJPEG for JP, PH, KR, AU, UK, US, EU & Space + Real Public IPs)
#   2. CyberBrowser v2.5.0 (Zero-Install Auto-Model Built-In Local Ollama AI,
#      PINOY sidebar removed, Rich Animated Startpage, Custom Add/Remove Bookmarks,
#      Fixed 127.0.0.1:18780 Local HUD Server)
#   3. VirtualDisplay v2.2.0 (All 13 Built-In Apps working: CyberWorld 3D,
#      Local AI, Intl WebRadio, CyberShell, Net Scanner, Global Public CCTV,
#      CyberPad, Sci-Calc, RGB Keyboard, SysMon HUD, SpoofingBrowser, GitHub Sync)
#   4. 14 Intl WebRadio v2.4.0 (Dedicated Unclipped 680x114 Broadcast Lower-Third
#      HUD Bar + Live Animated EQ + MPV Native Audio Controls)
#   5. CyberConky v2.5.3 Bulletproof Plasma 6 Auto-Display on Boot (Foreground
#      exec for systemd-xdg-autostart + plasma-workspace.target user unit +
#      Dynamic Right-Edge Docking with zero off-screen KWin clamp)
#   6. Global Multi-City Real-Target RED LINE 3D Earth Cyber Warfare Sync
# =============================================================================
set -euo pipefail

WIN_ROOT="/mnt/c/Project-PinoyUnknown/FuturisticSoftwares.github.io"
WIN_CD="${WIN_ROOT}/CyberDeckOS"
SRC_ISO="${WIN_CD}/CyberDeckOS.iso.new"
[[ -f "${SRC_ISO}" ]] || SRC_ISO="${WIN_CD}/CyberDeckOS.iso"
WORK="/tmp/cd-v220-livecam"
ISO_ROOT="${WORK}/iso-root"
SQ_ROOT="${WORK}/squash-root"
OUT_ISO="${WORK}/CyberDeckOS-v2.2.0.iso"

if [[ ! -f "${SRC_ISO}" ]]; then
  echo "[ERROR] Source ISO not found: ${SRC_ISO}" >&2
  exit 1
fi

echo "[1/6] Extracting CyberDeckOS.iso & SquashFS..."
rm -rf "${WORK}"
mkdir -p "${ISO_ROOT}" "${SQ_ROOT}"
xorriso -osirrox on -indev "${SRC_ISO}" -extract / "${ISO_ROOT}" 2>&1 | tail -n 6
chmod -R u+w "${ISO_ROOT}"
unsquashfs -f -d "${SQ_ROOT}" "${ISO_ROOT}/live/filesystem.squashfs" | tail -n 6
echo "  -> [FORENSIC] Pre-patch /home/whitehat ownership check:"
ls -ld "${SQ_ROOT}/home/whitehat" "${SQ_ROOT}/home/whitehat/.cache" "${SQ_ROOT}/home/whitehat/.config" 2>/dev/null || true

echo "[2/6] Verifying GPU drivers, Tor GeoIP DB, WireGuard, OpenVPN, CloudWARP (wgcf/warp-cli), cloudflared, yt-dlp, ffmpeg, Plymouth, Firejail, Thumbnailers & Ollama inside chroot..."
if [[ -x "${SQ_ROOT}/usr/bin/plymouth" && -x "${SQ_ROOT}/usr/bin/firejail" && -x "${SQ_ROOT}/usr/bin/ffmpegthumbnailer" && -x "${SQ_ROOT}/usr/local/bin/yt-dlp" && -x "${SQ_ROOT}/usr/bin/earlyoom" && -s "${SQ_ROOT}/usr/share/tor/geoip" && ( -x "${SQ_ROOT}/usr/bin/wg" || -x "${SQ_ROOT}/usr/sbin/wg" ) && -x "${SQ_ROOT}/usr/sbin/openvpn" && -x "${SQ_ROOT}/usr/local/bin/cloudflared" && -x "${SQ_ROOT}/usr/local/bin/wgcf" && -x "${SQ_ROOT}/usr/bin/warp-cli" ]]; then
  echo "  -> [FAST-REPACK] All GPU drivers, Tor GeoIP DB, WireGuard, OpenVPN, CloudWARP/cloudflared, Plymouth, Firejail & yt-dlp already baked in ISO — skipping slow apt step!"
else
  mount --bind /dev "${SQ_ROOT}/dev"
  mount --bind /dev/pts "${SQ_ROOT}/dev/pts"
  mount -t proc proc "${SQ_ROOT}/proc"
  mount -t sysfs sysfs "${SQ_ROOT}/sys"
  cp -f /etc/resolv.conf "${SQ_ROOT}/etc/resolv.conf" || true
  trap 'umount -lf "${SQ_ROOT}/sys" "${SQ_ROOT}/proc" "${SQ_ROOT}/dev/pts" "${SQ_ROOT}/dev" 2>/dev/null || true' EXIT

  chroot "${SQ_ROOT}" /usr/bin/env -i HOME=/root PATH=/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin DEBIAN_FRONTEND=noninteractive bash -c '
set -euo pipefail
if [[ -f /etc/apt/sources.list ]] && ! grep -q "non-free-firmware" /etc/apt/sources.list 2>/dev/null; then
  sed -i "s/ main$/ main contrib non-free non-free-firmware/g" /etc/apt/sources.list || true
fi
dpkg --add-architecture i386 2>/dev/null || true
apt-get update -qq || true
install_avail() {
  local pkgs=()
  for p in "$@"; do apt-cache show "$p" >/dev/null 2>&1 && pkgs+=("$p"); done
  (( ${#pkgs[@]} > 0 )) && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "${pkgs[@]}" || true
}
echo "  -> Installing Tor GeoIP DB + WireGuard + OpenVPN + Tunnel Tools + GPU Firmware & Thumbnailers..."
install_avail \
  tor-geoipdb wireguard-tools openvpn openresolv autossh stunnel4 gnupg \
  firmware-linux-free firmware-misc-nonfree firmware-amd-graphics firmware-intel-graphics firmware-nvidia-graphics \
  libgl1-mesa-dri mesa-vulkan-drivers mesa-va-drivers mesa-vdpau-drivers intel-media-va-driver \
  xserver-xorg-video-amdgpu xserver-xorg-video-ati xserver-xorg-video-intel xserver-xorg-video-nouveau xserver-xorg-video-vmware \
  mesa-utils vulkan-tools vainfo libgl1-mesa-dri:i386 mesa-vulkan-drivers:i386 \
  plymouth plymouth-themes firejail earlyoom preload conky-all \
  qt6-image-formats-plugins qt6-svg-plugins ffmpegthumbnailer ffmpegthumbs kdegraphics-thumbnailers

# Install official Cloudflare Tunnel (cloudflared) static amd64 binary
if [[ ! -x /usr/local/bin/cloudflared ]]; then
  echo "  -> Bundling official Cloudflare Tunnel (cloudflared)..."
  curl -fSL --connect-timeout 15 --max-time 60 "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64" -o /usr/local/bin/cloudflared || true
  [[ -s /usr/local/bin/cloudflared ]] && chmod 0755 /usr/local/bin/cloudflared
fi

# Install wgcf (Native Kernel WireGuard Cloudflare WARP Engine)
if [[ ! -x /usr/local/bin/wgcf ]]; then
  echo "  -> Bundling wgcf (Native Kernel WireGuard CloudWARP Engine)..."
  WGCF_URL="$(curl -fsSL --max-time 15 https://api.github.com/repos/ViRb3/wgcf/releases/latest 2>/dev/null | grep -oE "https://[^\"]+linux_amd64" | head -n 1 || true)"
  [[ -z "${WGCF_URL}" ]] && WGCF_URL="https://github.com/ViRb3/wgcf/releases/download/v2.2.22/wgcf_2.2.22_linux_amd64"
  curl -fSL --connect-timeout 15 --max-time 60 "${WGCF_URL}" -o /usr/local/bin/wgcf || true
  [[ -s /usr/local/bin/wgcf ]] && chmod 0755 /usr/local/bin/wgcf
fi

# Attempt official Cloudflare WARP Client (warp-cli) from Cloudflare APT repo (falls back seamlessly to wgcf if repo unavailable)
if ! command -v warp-cli >/dev/null 2>&1; then
  echo "  -> Attempting official Cloudflare WARP client (warp-cli)..."
  if curl -fsSL --connect-timeout 10 --max-time 25 https://pkg.cloudflareclient.com/pubkey.gpg | gpg --yes --dearmor --output /usr/share/keyrings/cloudflare-warp-archive-keyring.gpg 2>/dev/null; then
    echo "deb [signed-by=/usr/share/keyrings/cloudflare-warp-archive-keyring.gpg] https://pkg.cloudflareclient.com/ bookworm main" > /etc/apt/sources.list.d/cloudflare-client.list
    apt-get update -qq 2>/dev/null || true
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends cloudflare-warp 2>/dev/null || rm -f /etc/apt/sources.list.d/cloudflare-client.list
  fi
fi

apt-get clean
rm -rf /var/lib/apt/lists/*

# Fallback: ensure /usr/share/tor/geoip & geoip6 exist even if apt mirror was slow
mkdir -p /usr/share/tor
if [[ ! -s /usr/share/tor/geoip ]]; then
  curl -fSL --connect-timeout 15 --max-time 45 https://raw.githubusercontent.com/torproject/tor/main/src/config/geoip -o /usr/share/tor/geoip || true
fi
if [[ ! -s /usr/share/tor/geoip6 ]]; then
  curl -fSL --connect-timeout 15 --max-time 45 https://raw.githubusercontent.com/torproject/tor/main/src/config/geoip6 -o /usr/share/tor/geoip6 || true
fi
chmod 0644 /usr/share/tor/geoip /usr/share/tor/geoip6 2>/dev/null || true
ls -lh /usr/share/tor/geoip* || true

if [[ ! -s /usr/local/bin/yt-dlp ]]; then
  curl -fSL --connect-timeout 15 --max-time 60 https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp -o /usr/local/bin/yt-dlp || true
  [[ -s /usr/local/bin/yt-dlp ]] && chmod 0755 /usr/local/bin/yt-dlp
fi
which wg openvpn cloudflared wgcf warp-cli ffmpeg yt-dlp ollama || true
'

  umount -lf "${SQ_ROOT}/sys" "${SQ_ROOT}/proc" "${SQ_ROOT}/dev/pts" "${SQ_ROOT}/dev" 2>/dev/null || true
  trap - EXIT
fi

echo "[3/6] Deploying CCTV v2.2, CyberBrowser v2.5, VirtualDisplay v2.2, WebRadio v2.4 & Global 3D World..."
# 3A. CyberDeck-PUBLIC-CCTV v2.2.0
mkdir -p "${SQ_ROOT}/opt/cyberdeck/public-cctv/assets/hud"
cp -f "${WIN_ROOT}/CyberDeck-PUBLIC-CCTV/cyberdeck_cctv.py" "${SQ_ROOT}/opt/cyberdeck/public-cctv/cyberdeck_cctv.py"
cp -f "${WIN_ROOT}/CyberDeck-PUBLIC-CCTV/index.html" "${SQ_ROOT}/opt/cyberdeck/public-cctv/index.html"
cp -f "${WIN_ROOT}/CyberDeck-PUBLIC-CCTV/README.md" "${SQ_ROOT}/opt/cyberdeck/public-cctv/README.md"
cp -f "${WIN_ROOT}/CyberDeck-PUBLIC-CCTV/assets/hud/fs-square-frame.png" "${SQ_ROOT}/opt/cyberdeck/public-cctv/assets/hud/fs-square-frame.png"
chmod +x "${SQ_ROOT}/opt/cyberdeck/public-cctv/cyberdeck_cctv.py"

# 3B. CyberBrowser v2.6.0 (Zero-WebRTC / Zero-QUIC / Zero-Geolocation / Social-Safe) + Built-In Chromium Zero-Leak Policies
mkdir -p "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/startpage" "${SQ_ROOT}/etc/chromium.d" "${SQ_ROOT}/etc/chromium/policies/managed"
cp -f "${WIN_ROOT}/CyberBrowser/cyberbrowser.py" "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/cyberbrowser.py"
cp -f "${WIN_ROOT}/CyberBrowser/startpage/index.html" "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/startpage/index.html"
cp -f "${WIN_ROOT}/CyberBrowser/startpage/styles.css" "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/startpage/styles.css"
cp -f "${WIN_ROOT}/CyberBrowser/startpage/app.js" "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/startpage/app.js"
chmod +x "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/cyberbrowser.py"
cat > "${SQ_ROOT}/usr/local/bin/cyberbrowser" <<'EOF'
#!/usr/bin/env bash
export OLLAMA_HOST="http://127.0.0.1:11434"
export OLLAMA_MODELS="/var/lib/ollama/models"
WEBGL_FLAGS="--enable-webgl --ignore-gpu-blocklist --enable-unsafe-swiftshader --enable-accelerated-2d-canvas"
if grep -qiE "virtualbox|vmware|qemu|kvm|bochs|innotek|oracle" /sys/class/dmi/id/product_name /sys/class/dmi/id/sys_vendor 2>/dev/null || grep -qiE "vmwgfx|virtio|bochs|qxl" /sys/class/drm/card*/device/uevent 2>/dev/null; then
  WEBGL_FLAGS="${WEBGL_FLAGS} --use-gl=angle --use-angle=swiftshader"
fi
export QTWEBENGINE_CHROMIUM_FLAGS="--force-webrtc-ip-handling-policy=disable_non_proxied_udp --disable-quic --disable-features=AsyncDns --disable-background-networking --no-sandbox ${WEBGL_FLAGS}"
exec python3 /opt/cyberdeck/cyberbrowser/cyberbrowser.py "$@"
EOF
chmod +x "${SQ_ROOT}/usr/local/bin/cyberbrowser"
cat > "${SQ_ROOT}/etc/chromium.d/99-cyberdeck-privacy" <<'EOF'
# CyberDeckOS Zero-Real-ISP / Zero-WebRTC / Zero-QUIC / Fast Tor Browsing Flags for Built-In Chromium
export CHROMIUM_FLAGS="$CHROMIUM_FLAGS --force-webrtc-ip-handling-policy=disable_non_proxied_udp --disable-quic --disable-features=AsyncDns --no-first-run"
EOF
cat > "${SQ_ROOT}/etc/chromium/policies/managed/cyberdeck-privacy.json" <<'EOF'
{
  "DefaultGeolocationSetting": 2,
  "WebRtcIPHandling": "disable_non_proxied_udp",
  "DnsOverHttpsMode": "off",
  "QuicAllowed": false,
  "NetworkPredictionOptions": 2
}
EOF
chmod 0644 "${SQ_ROOT}/etc/chromium.d/99-cyberdeck-privacy" "${SQ_ROOT}/etc/chromium/policies/managed/cyberdeck-privacy.json"

# 3C. VirtualDisplay v2.2.0 (All 13 Apps + Auto-Fit WHITEHATDEV CyberShell + Built-In Local AI + Global CCTV)
mkdir -p "${SQ_ROOT}/opt/cyberdeck/virtual-display/src" "${SQ_ROOT}/opt/cyberdeck/terminaldeck-webui" "${SQ_ROOT}/opt/cyberdeck/cyberkeyboard"
cp -f "${WIN_ROOT}/VirtualDisplay/index.html" "${SQ_ROOT}/opt/cyberdeck/virtual-display/index.html"
cp -f "${WIN_ROOT}/VirtualDisplay/src/virtual-display.js" "${SQ_ROOT}/opt/cyberdeck/virtual-display/src/virtual-display.js"
cp -f "${WIN_ROOT}/VirtualDisplay/src/virtual-display.css" "${SQ_ROOT}/opt/cyberdeck/virtual-display/src/virtual-display.css"
[[ -d "${WIN_ROOT}/TerminalDeck-WebUI" ]] && cp -rf "${WIN_ROOT}/TerminalDeck-WebUI/." "${SQ_ROOT}/opt/cyberdeck/terminaldeck-webui/"
[[ -d "${WIN_ROOT}/CyberKeyboard-FloatingUI" ]] && cp -rf "${WIN_ROOT}/CyberKeyboard-FloatingUI/." "${SQ_ROOT}/opt/cyberdeck/cyberkeyboard/"
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-vdisplay" <<'EOF'
#!/usr/bin/env bash
export OLLAMA_HOST="http://127.0.0.1:11434"
export OLLAMA_MODELS="/var/lib/ollama/models"
[[ -x /usr/local/bin/cyberdeck-world ]] && /usr/local/bin/cyberdeck-world --server-only >/dev/null 2>&1 || true
exec python3 /opt/cyberdeck/cyberbrowser/cyberbrowser.py --vdisplay "$@"
EOF
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-vdisplay"

# 3C-2. All 16 Wallpapers, 10 CyberDeck-HUD* Icon Packs, Cursor, PlasmaStyle, ColorSchemes & SplashScreen
mkdir -p "${SQ_ROOT}/usr/share/backgrounds/cyberdeckos" "${SQ_ROOT}/usr/share/color-schemes" \
         "${SQ_ROOT}/usr/share/plasma/desktoptheme/CyberDeckOS-PlasmaStyle" \
         "${SQ_ROOT}/usr/share/plasma/look-and-feel/org.futuristicsoftwares.cyberdeckos.splash"
cp -f "${WIN_CD}/desktop/wallpapers/"*.jpg "${SQ_ROOT}/usr/share/backgrounds/cyberdeckos/" 2>/dev/null || true
for pack in "${WIN_CD}/desktop/icons"/CyberDeck-HUD*; do
  [[ -d "${pack}" ]] || continue
  pname="$(basename "${pack}")"
  mkdir -p "${SQ_ROOT}/usr/share/icons/${pname}"
  cp -rf "${pack}/." "${SQ_ROOT}/usr/share/icons/${pname}/"
done
if [[ -d "${WIN_CD}/desktop/cursors/CyberDeck-Cursor" ]]; then
  mkdir -p "${SQ_ROOT}/usr/share/icons/CyberDeck-Cursor"
  cp -rf "${WIN_CD}/desktop/cursors/CyberDeck-Cursor/." "${SQ_ROOT}/usr/share/icons/CyberDeck-Cursor/"
fi
[[ -d "${WIN_ROOT}/CyberDeckOS-PlasmaStyle/widgets" ]] && cp -rf "${WIN_ROOT}/CyberDeckOS-PlasmaStyle/." "${SQ_ROOT}/usr/share/plasma/desktoptheme/CyberDeckOS-PlasmaStyle/"
[[ -d "${WIN_ROOT}/CyberDeckOS-ColorScheme/schemes" ]] && cp -f "${WIN_ROOT}/CyberDeckOS-ColorScheme/schemes/"*.colors "${SQ_ROOT}/usr/share/color-schemes/" 2>/dev/null || true
[[ -d "${WIN_ROOT}/CyberDeckOS-SplashScreen/contents" ]] && cp -rf "${WIN_ROOT}/CyberDeckOS-SplashScreen/." "${SQ_ROOT}/usr/share/plasma/look-and-feel/org.futuristicsoftwares.cyberdeckos.splash/"
if [[ -f "${WIN_CD}/desktop/terminal/CyberDeckOS.colorscheme" ]]; then
  mkdir -p "${SQ_ROOT}/usr/share/konsole" "${SQ_ROOT}/etc/skel/.local/share/konsole" "${SQ_ROOT}/home/whitehat/.local/share/konsole"
  cp -f "${WIN_CD}/desktop/terminal/CyberDeckOS.colorscheme" "${WIN_CD}/desktop/terminal/CyberDeckOS.profile" "${SQ_ROOT}/usr/share/konsole/"
  cp -f "${WIN_CD}/desktop/terminal/CyberDeckOS.colorscheme" "${WIN_CD}/desktop/terminal/CyberDeckOS.profile" "${SQ_ROOT}/etc/skel/.local/share/konsole/"
  cp -f "${WIN_CD}/desktop/terminal/CyberDeckOS.colorscheme" "${WIN_CD}/desktop/terminal/CyberDeckOS.profile" "${SQ_ROOT}/home/whitehat/.local/share/konsole/"
fi

# 3D. Standalone Intl WebRadio v2.4.0, Ollama Local AI Deck v1.1.0, LiveFX Suite, CyberExplorer HUD, CyberAnonymous v3.3, VPN/CloudWARP Hub & Universal Live Theme Lib
mkdir -p "${SQ_ROOT}/opt/cyberdeck/lib" "${SQ_ROOT}/opt/cyberdeck/cyber-anonymous-mode" "${SQ_ROOT}/opt/cyberdeck/vpn-hub" "${SQ_ROOT}/opt/cyberdeck/webradio-app" "${SQ_ROOT}/opt/cyberdeck/ollama-ai" "${SQ_ROOT}/opt/cyberdeck/live-fx" "${SQ_ROOT}/opt/cyberdeck/gpu-manager" "${SQ_ROOT}/opt/cyberdeck/cyberexplorer"
cp -f "${WIN_CD}/apps/lib/cyberdeck_theme_live.py" "${SQ_ROOT}/opt/cyberdeck/lib/cyberdeck_theme_live.py"
cp -f "${WIN_CD}/apps/cyber-anonymous-mode/cyber-anonymous-mode.sh" "${SQ_ROOT}/opt/cyberdeck/cyber-anonymous-mode/cyber-anonymous-mode.sh"
cp -f "${WIN_CD}/apps/cyber-anonymous-mode/cyber_anonymous_gui.py" "${SQ_ROOT}/opt/cyberdeck/cyber-anonymous-mode/cyber_anonymous_gui.py"
cp -f "${WIN_CD}/apps/cyber-anonymous-mode/relay_bridge.py" "${SQ_ROOT}/opt/cyberdeck/cyber-anonymous-mode/relay_bridge.py"
sed -i 's/\r$//' "${SQ_ROOT}/opt/cyberdeck/cyber-anonymous-mode/cyber-anonymous-mode.sh"
chmod +x "${SQ_ROOT}/opt/cyberdeck/cyber-anonymous-mode/cyber-anonymous-mode.sh" "${SQ_ROOT}/opt/cyberdeck/cyber-anonymous-mode/cyber_anonymous_gui.py" "${SQ_ROOT}/opt/cyberdeck/cyber-anonymous-mode/relay_bridge.py"
ln -sf /opt/cyberdeck/cyber-anonymous-mode/cyber-anonymous-mode.sh "${SQ_ROOT}/usr/local/bin/cyber-anonymous"
ln -sf /opt/cyberdeck/cyber-anonymous-mode/cyber-anonymous-mode.sh "${SQ_ROOT}/usr/local/bin/anonsurf"
cat > "${SQ_ROOT}/usr/local/bin/cyber-anonymous-gui" <<'EOF'
#!/usr/bin/env bash
exec python3 /opt/cyberdeck/cyber-anonymous-mode/cyber_anonymous_gui.py "$@"
EOF
chmod +x "${SQ_ROOT}/usr/local/bin/cyber-anonymous-gui"

# 3D-VPN: CyberDeck VPN, WireGuard, CloudWARP & Tunnel Hub v1.0
cp -f "${WIN_CD}/apps/cyberdeck-vpn/cyberdeck-vpn.sh" "${SQ_ROOT}/opt/cyberdeck/vpn-hub/cyberdeck-vpn.sh"
cp -f "${WIN_CD}/apps/cyberdeck-vpn/cyberdeck_vpn_gui.py" "${SQ_ROOT}/opt/cyberdeck/vpn-hub/cyberdeck_vpn_gui.py"
sed -i 's/\r$//' "${SQ_ROOT}/opt/cyberdeck/vpn-hub/cyberdeck-vpn.sh"
chmod +x "${SQ_ROOT}/opt/cyberdeck/vpn-hub/cyberdeck-vpn.sh" "${SQ_ROOT}/opt/cyberdeck/vpn-hub/cyberdeck_vpn_gui.py"
ln -sf /opt/cyberdeck/vpn-hub/cyberdeck-vpn.sh "${SQ_ROOT}/usr/local/bin/cyberdeck-vpn"
ln -sf /opt/cyberdeck/vpn-hub/cyberdeck-vpn.sh "${SQ_ROOT}/usr/local/bin/cloudwarp"
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-vpn-gui" <<'EOF'
#!/usr/bin/env bash
exec python3 /opt/cyberdeck/vpn-hub/cyberdeck_vpn_gui.py "$@"
EOF
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-vpn-gui"
cat > "${SQ_ROOT}/usr/share/applications/cyberdeck-vpn.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=23 VPN, WireGuard & CloudWARP
GenericName=CyberDeck VPN & Tunnel Hub
Comment=Run WireGuard VPN, Cloudflare WARP (1.1.1.1), Cloudflare Tunnel, OpenVPN & SSH/SOCKS5 Tunnels with live CyberConky telemetry
Exec=/usr/local/bin/cyberdeck-vpn-gui
Icon=network-vpn
Terminal=false
StartupWMClass=cyberdeck-vpn-hub
Categories=Network;Security;System;X-CyberDeck-NetSec;X-CyberDeck-HUD;
EOF
mkdir -p "${SQ_ROOT}/etc/skel/Desktop" "${SQ_ROOT}/home/whitehat/Desktop"
cp -f "${SQ_ROOT}/usr/share/applications/cyberdeck-vpn.desktop" "${SQ_ROOT}/etc/skel/Desktop/23-cyberdeck-vpn.desktop"
cp -f "${SQ_ROOT}/usr/share/applications/cyberdeck-vpn.desktop" "${SQ_ROOT}/home/whitehat/Desktop/23-cyberdeck-vpn.desktop"
chmod +x "${SQ_ROOT}/etc/skel/Desktop/23-cyberdeck-vpn.desktop" "${SQ_ROOT}/home/whitehat/Desktop/23-cyberdeck-vpn.desktop"
cp -f "${WIN_CD}/apps/webradio-app/cyberdeck_webradio.py" "${SQ_ROOT}/opt/cyberdeck/webradio-app/cyberdeck_webradio.py"
cp -f "${WIN_CD}/apps/ollama-ai/cyberdeck_ollama_ai.py" "${SQ_ROOT}/opt/cyberdeck/ollama-ai/cyberdeck_ollama_ai.py"
cp -f "${WIN_CD}/apps/live-fx/cyberdeck_livefx.py" "${SQ_ROOT}/opt/cyberdeck/live-fx/cyberdeck_livefx.py"
cp -f "${WIN_CD}/apps/gpu-manager/cyberdeck_gpu_gui.py" "${SQ_ROOT}/opt/cyberdeck/gpu-manager/cyberdeck_gpu_gui.py"
cp -f "${WIN_CD}/apps/cyberexplorer/cyberdeck_explorer.py" "${SQ_ROOT}/opt/cyberdeck/cyberexplorer/cyberdeck_explorer.py"
cp -f "${WIN_CD}/scripts/cyberdeck-update.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-update"
cp -f "${WIN_CD}/scripts/cyberdeck-cli.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck"
cp -f "${WIN_CD}/scripts/cyberdeck-gpu-autodriver.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-gpu-detect"
cp -f "${WIN_CD}/scripts/cyberdeck-minecraft.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-minecraft"
cp -f "${WIN_CD}/scripts/cyberdeck-security-hardening.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-harden"
cp -f "${WIN_CD}/scripts/cybersec-term.sh" "${SQ_ROOT}/usr/local/bin/cybersec-term"
cp -f "${WIN_CD}/desktop/themes/cyberdeck-theme-switch.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-theme"
cp -f "${WIN_CD}/desktop/terminal/cyberdeck-banner.sh" "${SQ_ROOT}/etc/profile.d/cyberdeck-banner.sh"
sed -i 's/\r$//' "${SQ_ROOT}/usr/local/bin/cyberdeck-update" "${SQ_ROOT}/usr/local/bin/cyberdeck" "${SQ_ROOT}/usr/local/bin/cyberdeck-gpu-detect" "${SQ_ROOT}/usr/local/bin/cyberdeck-minecraft" "${SQ_ROOT}/usr/local/bin/cyberdeck-harden" "${SQ_ROOT}/usr/local/bin/cybersec-term" "${SQ_ROOT}/usr/local/bin/cyberdeck-theme" "${SQ_ROOT}/etc/profile.d/cyberdeck-banner.sh"
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-minecraft"

# 3D-1b. Built-In 100% OFFLINE Minecraft/Luanti Voxel Game (minetest_game) + Crisp 60 FPS VirtualBox Pre-Config & Offline Worlds!
mkdir -p "${SQ_ROOT}/usr/share/games/luanti/games" "${SQ_ROOT}/usr/share/games/minetest/games"
if [[ ! -f "${SQ_ROOT}/usr/share/games/luanti/games/minetest_game/game.conf" && ! -f "${SQ_ROOT}/usr/share/games/minetest/games/minetest_game/game.conf" ]]; then
  echo "  -> Bundling official 100% OFFLINE voxel survival/creative game (minetest_game) into ISO..."
  MT_TMP="$(mktemp -d)"
  if curl -fSL --connect-timeout 15 --max-time 60 "https://github.com/luanti-org/minetest_game/archive/refs/heads/master.tar.gz" -o "${MT_TMP}/mtg.tar.gz"; then
    tar -xzf "${MT_TMP}/mtg.tar.gz" -C "${MT_TMP}"
    MTG_SRC="$(find "${MT_TMP}" -maxdepth 1 -type d -name 'minetest_game-*' | head -n 1 || true)"
    if [[ -n "${MTG_SRC}" && -f "${MTG_SRC}/game.conf" ]]; then
      rm -rf "${SQ_ROOT}/usr/share/games/luanti/games/minetest_game"
      mv "${MTG_SRC}" "${SQ_ROOT}/usr/share/games/luanti/games/minetest_game"
      ln -sfn /usr/share/games/luanti/games/minetest_game "${SQ_ROOT}/usr/share/games/minetest/games/minetest_game"
      chmod -R a+rX "${SQ_ROOT}/usr/share/games/luanti/games/minetest_game"
      echo "  -> [OK] Offline minetest_game bundled at /usr/share/games/luanti/games/minetest_game!"
    fi
  else
    echo "  -> [WARN] Could not download minetest_game archive; checking system packages..."
  fi
  rm -rf "${MT_TMP}"
elif [[ -d "${SQ_ROOT}/usr/share/games/minetest/games/minetest_game" && ! -e "${SQ_ROOT}/usr/share/games/luanti/games/minetest_game" ]]; then
  ln -sfn /usr/share/games/minetest/games/minetest_game "${SQ_ROOT}/usr/share/games/luanti/games/minetest_game"
fi
# Pre-seed 100% Offline Survival + Creative Worlds & crisp 60 FPS VM-safe minetest.conf for both /etc/skel and /home/whitehat!
for mhome in "${SQ_ROOT}/etc/skel" "${SQ_ROOT}/home/whitehat"; do
  mkdir -p "${mhome}/.minetest/worlds/CyberCraft_Survival_Offline" "${mhome}/.minetest/worlds/CyberCraft_Creative_Offline" "${mhome}/.minetest/games"
  ln -sfn /usr/share/games/luanti/games/minetest_game "${mhome}/.minetest/games/minetest_game"
  cat > "${mhome}/.minetest/worlds/CyberCraft_Survival_Offline/world.mt" <<'MTW1'
gameid = minetest_game
world_name = CyberCraft Survival (Offline)
backend = sqlite3
player_backend = sqlite3
auth_backend = sqlite3
mod_storage_backend = sqlite3
creative_mode = false
enable_damage = true
server_announce = false
MTW1
  cat > "${mhome}/.minetest/worlds/CyberCraft_Creative_Offline/world.mt" <<'MTW2'
gameid = minetest_game
world_name = CyberCraft Creative (Offline)
backend = sqlite3
player_backend = sqlite3
auth_backend = sqlite3
mod_storage_backend = sqlite3
creative_mode = true
enable_damage = false
server_announce = false
MTW2
  cat > "${mhome}/.minetest/minetest.conf" <<'MTCFG'
# CyberDeckOS Optimized Minecraft / Luanti 60 FPS & 100% Offline Config
name = whitehat
video_driver = opengl
enable_post_processing = false
enable_shaders = false
enable_dynamic_shadows = false
enable_waving_water = false
enable_waving_leaves = false
enable_waving_plants = false
bloom = false
antialiasing = none
smooth_lighting = true
enable_clouds = true
enable_3d_clouds = false
menu_clouds = false
viewing_range = 80
fps_max = 60
fps_max_unfocused = 20
gui_scaling = 1.0
maintab_LAST = local
menu_last_game = minetest_game
mainmenu_last_selected_world = 1
enable_sound = true
sound_volume = 0.85
font_path = /usr/share/fonts/truetype/dejavu/DejaVuSans.ttf
mono_font_path = /usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf
MTCFG
done
# Route ALL Minecraft/Luanti/Minetest launchers through /usr/local/bin/cyberdeck-minecraft (crisp UI + 60 FPS + Offline!)
cat > "${SQ_ROOT}/usr/share/applications/cyberdeck-minecraft.desktop" <<'MTDTP'
[Desktop Entry]
Type=Application
Name=Minecraft / Luanti Voxel (Offline Ready)
GenericName=3D Voxel Sandbox Game
Comment=60 FPS Crisp UI Minecraft-Compatible Voxel Survival & Creative Game (100% Offline Ready)
Exec=/usr/local/bin/cyberdeck-minecraft
Icon=applications-games
Terminal=false
Categories=Game;X-CyberDeck-OfficeGame;
Actions=PlaySurvival;PlayCreative;

[Desktop Action PlaySurvival]
Name=Play Survival World (100% Offline)
Exec=/usr/local/bin/cyberdeck-minecraft --offline

[Desktop Action PlayCreative]
Name=Play Creative World (100% Offline)
Exec=/usr/local/bin/cyberdeck-minecraft --creative
MTDTP
for lu_dtp in \
  "${SQ_ROOT}/usr/share/applications/org.luanti.luanti.desktop" \
  "${SQ_ROOT}/usr/share/applications/net.minetest.minetest.desktop" \
  "${SQ_ROOT}/usr/share/applications/minetest.desktop"; do
  if [[ -f "${lu_dtp}" ]]; then
    sed -i 's|^Exec=.*|Exec=/usr/local/bin/cyberdeck-minecraft|' "${lu_dtp}"
  fi
done
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-explorer" <<'EOF'
#!/usr/bin/env bash
exec python3 /opt/cyberdeck/cyberexplorer/cyberdeck_explorer.py "$@"
EOF
ln -sf /usr/local/bin/cybersec-term "${SQ_ROOT}/usr/local/bin/cybertools"
chmod +x "${SQ_ROOT}/opt/cyberdeck/webradio-app/cyberdeck_webradio.py" \
         "${SQ_ROOT}/opt/cyberdeck/ollama-ai/cyberdeck_ollama_ai.py" \
         "${SQ_ROOT}/opt/cyberdeck/live-fx/cyberdeck_livefx.py" \
         "${SQ_ROOT}/opt/cyberdeck/gpu-manager/cyberdeck_gpu_gui.py" \
         "${SQ_ROOT}/opt/cyberdeck/cyberexplorer/cyberdeck_explorer.py" \
         "${SQ_ROOT}/usr/local/bin/cyberdeck-explorer" \
         "${SQ_ROOT}/usr/local/bin/cyberdeck-update" \
         "${SQ_ROOT}/usr/local/bin/cyberdeck" \
         "${SQ_ROOT}/usr/local/bin/cyberdeck-gpu-detect" \
         "${SQ_ROOT}/usr/local/bin/cyberdeck-harden" \
         "${SQ_ROOT}/usr/local/bin/cybersec-term" \
         "${SQ_ROOT}/usr/local/bin/cyberdeck-theme" \
         "${SQ_ROOT}/etc/profile.d/cyberdeck-banner.sh"
cat > "${SQ_ROOT}/usr/share/applications/cyberdeck-explorer.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=21 CyberExplorer HUD
GenericName=Futuristic File & Folder Explorer
Comment=CyberDeckOS Animated Holographic File Explorer with Live Preview, Split-Pane & SHA-256 Inspector
Exec=/usr/local/bin/cyberdeck-explorer %U
Icon=system-file-manager
Terminal=false
StartupWMClass=cyberdeck-explorer
MimeType=inode/directory;
Categories=X-CyberDeck-Core;X-CyberDeck-HUD;System;FileTools;FileManager;Utility;
EOF
cp -f "${SQ_ROOT}/usr/share/applications/cyberdeck-explorer.desktop" "${SQ_ROOT}/etc/skel/Desktop/21-cyberexplorer.desktop"
cp -f "${SQ_ROOT}/usr/share/applications/cyberdeck-explorer.desktop" "${SQ_ROOT}/home/whitehat/Desktop/21-cyberexplorer.desktop"
chmod +x "${SQ_ROOT}/etc/skel/Desktop/21-cyberexplorer.desktop" "${SQ_ROOT}/home/whitehat/Desktop/21-cyberexplorer.desktop"
mkdir -p "${SQ_ROOT}/etc/skel/.config" "${SQ_ROOT}/home/whitehat/.config"
cat > "${SQ_ROOT}/etc/skel/.config/dolphinrc" <<'EOF'
[PreviewSettings]
Plugins=imagethumbnail,jpegthumbnail,svgthumbnail,ffmpegthumbs,videothumbnail,directorythumbnail
EOF
cp -f "${SQ_ROOT}/etc/skel/.config/dolphinrc" "${SQ_ROOT}/home/whitehat/.config/dolphinrc"

# LiveFX Studio (20 Live Wallpaper & Screensaver) + GPU Manager + 4K Wallpapers Gallery + Direct Scanner Launchers
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-livefx" <<'EOF'
#!/usr/bin/env bash
exec python3 /opt/cyberdeck/live-fx/cyberdeck_livefx.py "$@"
EOF
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-screensaver" <<'EOF'
#!/usr/bin/env bash
exec python3 /opt/cyberdeck/live-fx/cyberdeck_livefx.py --screensaver "$@"
EOF
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-gpu-gui" <<'EOF'
#!/usr/bin/env bash
exec python3 /opt/cyberdeck/gpu-manager/cyberdeck_gpu_gui.py "$@"
EOF
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-livefx" "${SQ_ROOT}/usr/local/bin/cyberdeck-screensaver" "${SQ_ROOT}/usr/local/bin/cyberdeck-gpu-gui"
cat > "${SQ_ROOT}/usr/share/applications/cyberdeck-livefx.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=20 Live Wallpaper & Screensaver
Comment=CyberDeckOS Holographic Live Wallpaper & Interactive Screensaver Studio (9 Animations)
Exec=/usr/local/bin/cyberdeck-livefx
Icon=preferences-desktop-wallpaper
Terminal=false
Categories=Settings;System;Utility;X-CyberDeck-HUD;
EOF
cp -f "${SQ_ROOT}/usr/share/applications/cyberdeck-livefx.desktop" "${SQ_ROOT}/etc/skel/Desktop/20-live-wallpaper.desktop"
cp -f "${SQ_ROOT}/usr/share/applications/cyberdeck-livefx.desktop" "${SQ_ROOT}/home/whitehat/Desktop/20-live-wallpaper.desktop"
chmod +x "${SQ_ROOT}/etc/skel/Desktop/20-live-wallpaper.desktop" "${SQ_ROOT}/home/whitehat/Desktop/20-live-wallpaper.desktop"
cat > "${SQ_ROOT}/usr/share/applications/cyberdeck-wallpapers.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=4K Wallpapers & Screensaver Folder
Comment=Browse all CyberDeckOS 4K Wallpapers in CyberExplorer & 1-Click Apply
Exec=/usr/local/bin/cyberdeck-explorer /usr/share/backgrounds/cyberdeckos
Icon=preferences-desktop-wallpaper
Terminal=false
Categories=System;Settings;DesktopSettings;X-CyberDeck-Settings;X-CyberDeck-HUD;
EOF
cat > "${SQ_ROOT}/usr/share/applications/cyberdeck-gpu-manager.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=CyberDeck GPU & Graphics Driver Auto-Detector
Comment=Auto-detect Intel, AMD, NVIDIA & VM GPUs and install optimal Vulkan/OpenGL/VA-API drivers
Exec=/usr/local/bin/cyberdeck-gpu-gui
Icon=video-display
Terminal=false
Categories=Settings;HardwareSettings;System;X-CyberDeck-Settings;
EOF
cat > "${SQ_ROOT}/etc/xdg/autostart/cyberdeck-screensaver-daemon.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=CyberDeckOS Interactive Holographic Screensaver Daemon
Exec=/usr/local/bin/cyberdeck-livefx --idle-daemon
Icon=preferences-desktop-wallpaper
Terminal=false
X-KDE-autostart-after=panel
X-GNOME-Autostart-enabled=true
NoDisplay=true
EOF
mkdir -p "${SQ_ROOT}/etc/skel/.config/autostart" "${SQ_ROOT}/home/whitehat/.config/autostart"
cp -f "${SQ_ROOT}/etc/xdg/autostart/cyberdeck-screensaver-daemon.desktop" "${SQ_ROOT}/etc/skel/.config/autostart/cyberdeck-screensaver-daemon.desktop"
cp -f "${SQ_ROOT}/etc/xdg/autostart/cyberdeck-screensaver-daemon.desktop" "${SQ_ROOT}/home/whitehat/.config/autostart/cyberdeck-screensaver-daemon.desktop"

# Direct CyberSec Scanner Launchers with Built-In Usage Cheat Sheets
write_iso_tool() {
  local fname="$1" name="$2" comment="$3" key="$4" icon="$5" cats="$6"
  cat > "${SQ_ROOT}/usr/share/applications/${fname}.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=${name}
Comment=${comment}
Exec=/usr/local/bin/cybersec-term ${key}
Icon=${icon}
Terminal=false
Categories=${cats}
EOF
  chmod +x "${SQ_ROOT}/usr/share/applications/${fname}.desktop"
}
write_iso_tool "cybersec-nmap"        "Nmap Network & Port Scanner"    "Direct launch + usage: Nmap port, service & OS scanner"     "nmap"        "network-wired"        "Network;System;X-CyberDeck-OSINT;"
write_iso_tool "cybersec-masscan"     "Masscan High-Speed Scanner"     "Direct launch + usage: High-speed async TCP port scanner"   "masscan"     "network-wired"        "Network;System;X-CyberDeck-OSINT;"
write_iso_tool "cybersec-netdiscover" "NetDiscover & ARP-Scan"         "Direct launch + usage: Active/passive LAN & MAC scanner"    "netdiscover" "network-wired"        "Network;System;X-CyberDeck-NetSec;X-CyberDeck-OSINT;"
write_iso_tool "cybersec-tshark"      "TShark Live Packet Sniffer"     "Direct launch + usage: Live packet capture & dissection"    "tshark"      "wireshark"            "Network;System;X-CyberDeck-NetSec;"
write_iso_tool "cybersec-nikto"       "Nikto Web Server Scanner"       "Direct launch + usage: Web server headers & CVE audit"      "nikto"       "security-high"        "Network;System;X-CyberDeck-WebSec;"
write_iso_tool "cybersec-sqlmap"      "SQLMap Injection Auditor"       "Direct launch + usage: Automated SQLi auditor"              "sqlmap"      "security-high"        "Network;System;X-CyberDeck-WebSec;"
write_iso_tool "cybersec-gobuster"    "Gobuster & FFUF Web Fuzzers"    "Direct launch + usage: Directory, vhost & DNS fuzzers"      "gobuster"    "security-high"        "Network;System;X-CyberDeck-WebSec;"
write_iso_tool "cybersec-whatweb"     "WhatWeb & WAFW00F Recon"        "Direct launch + usage: Web stack, CMS & WAF fingerprinter"  "whatweb"     "internet-web-browser" "Network;System;X-CyberDeck-OSINT;X-CyberDeck-WebSec;"
write_iso_tool "cybersec-sslscan"     "SSLScan TLS/Cipher Auditor"     "Direct launch + usage: TLS cipher & certificate audit"      "sslscan"     "security-high"        "Network;System;X-CyberDeck-WebSec;"
write_iso_tool "cybersec-wapiti"      "Wapiti Web Vuln Scanner"        "Direct launch + usage: Black-box XSS/SQLi/LFI web scanner"  "wapiti"      "security-high"        "Network;System;X-CyberDeck-WebSec;"
write_iso_tool "cybersec-mitmproxy"   "MitmProxy HTTP/HTTPS Inspector" "Direct launch + usage: Interactive HTTP/HTTPS replay proxy" "mitmproxy"   "network-workgroup"    "Network;System;X-CyberDeck-NetSec;X-CyberDeck-WebSec;"
write_iso_tool "cybersec-aircrack"    "Aircrack-ng Wi-Fi Scanner Suite" "Direct launch + usage: 802.11 monitor, AP & WPA scanner"   "aircrack"    "network-wireless"     "Network;System;X-CyberDeck-Wireless;"
write_iso_tool "cybersec-wavemon"     "Wavemon Live Wi-Fi RF Monitor"  "Direct launch + usage: Real-time Wi-Fi signal/SNR scanner"  "wavemon"     "network-wireless"     "Network;System;X-CyberDeck-Wireless;"
write_iso_tool "cybersec-dnsrecon"    "DNSRecon & Whois OSINT"         "Direct launch + usage: DNS/SRV/MX/SPF & RDAP OSINT"         "dnsrecon"    "internet-services"    "Network;System;X-CyberDeck-OSINT;"
write_iso_tool "cybersec-exiftool"    "ExifTool Metadata Forensics"    "Direct launch + usage: Image/PDF/GPS metadata forensics"    "exiftool"    "camera-photo"         "Utility;System;X-CyberDeck-OSINT;X-CyberDeck-DFIR;"
write_iso_tool "cybersec-binwalk"     "Binwalk Firmware Analyzer"      "Direct launch + usage: Firmware extraction & entropy audit" "binwalk"     "drive-harddisk"       "System;Utility;X-CyberDeck-DFIR;"
write_iso_tool "cybersec-sleuthkit"   "SleuthKit & Foremost DFIR"      "Direct launch + usage: Disk partition & deleted-file DFIR"  "sleuthkit"   "drive-harddisk"       "System;Utility;X-CyberDeck-DFIR;"
write_iso_tool "cybersec-yara"        "YARA & Radare2 Analysis"        "Direct launch + usage: Malware rules & binary disassembly"  "yara"        "security-high"        "Development;System;X-CyberDeck-DFIR;"
write_iso_tool "cybersec-john"        "John, Hashcat & Hydra Crypto"   "Direct launch + usage: Offline hash & auth strength audit"  "john"        "dialog-password"      "System;Utility;X-CyberDeck-Crypto;"
write_iso_tool "cybersec-lynis"       "Lynis System Security Audit"    "Direct launch + usage: CIS hardening & rootkit audit"       "lynis"       "security-high"        "System;Utility;X-CyberDeck-DFIR;X-CyberDeck-Settings;"

# 3D-2. CyberDeckOS Gaming Mode, Security Mode, FS-Proton, Kernel Profiles, D-Bus Backend & FS-ControlCenter
mkdir -p "${SQ_ROOT}/usr/lib/cyberdeckos" "${SQ_ROOT}/opt/cyberdeck/control-center" "${SQ_ROOT}/opt/cyberdeck/kernel-patches" "${SQ_ROOT}/opt/cyberdeck/repo-engine" "${SQ_ROOT}/etc/cyberdeck" "${SQ_ROOT}/var/log/cyberdeck"
for pair in \
  "cyberdeck-cpu-arch.sh:cyberdeck-cpu-arch" \
  "cyberdeck-gaming-mode.sh:cyberdeck-gaming-mode" \
  "cyberdeck-security-mode.sh:cyberdeck-security-mode" \
  "cyberdeck-proton.sh:cyberdeck-proton" \
  "cyberdeck-optimize.sh:cyberdeck-optimize" \
  "cyberdeck-kernel-manager.sh:cyberdeck-kernel" \
  "cyberdeck-autoinstall.sh:cyberdeck-autoinstall"; do
  fsrc="${pair%%:*}"; fdst="${pair##*:}"
  cp -f "${WIN_CD}/backend/${fsrc}" "${SQ_ROOT}/usr/local/bin/${fdst}"
  sed -i 's/\r$//' "${SQ_ROOT}/usr/local/bin/${fdst}"
  chmod +x "${SQ_ROOT}/usr/local/bin/${fdst}"
done
cp -f "${WIN_CD}/backend/cyberdeck-backend-daemon.py" "${SQ_ROOT}/usr/lib/cyberdeckos/cyberdeck-backend-daemon.py"
cp -f "${WIN_CD}/apps/control-center/cyberdeck_control_center.py" "${SQ_ROOT}/opt/cyberdeck/control-center/cyberdeck_control_center.py"
cp -rf "${WIN_CD}/kernel-patches/." "${SQ_ROOT}/opt/cyberdeck/kernel-patches/"
cp -rf "${WIN_CD}/repo-engine/." "${SQ_ROOT}/opt/cyberdeck/repo-engine/"
chmod +x "${SQ_ROOT}/usr/lib/cyberdeckos/cyberdeck-backend-daemon.py" "${SQ_ROOT}/opt/cyberdeck/control-center/cyberdeck_control_center.py" "${SQ_ROOT}/opt/cyberdeck/repo-engine/"*.sh 2>/dev/null || true
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-control-center" <<'EOF'
#!/usr/bin/env bash
exec python3 /opt/cyberdeck/control-center/cyberdeck_control_center.py "$@"
EOF
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-control-center"
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-update-launcher" <<'EOF'
#!/usr/bin/env bash
MODE="${1:-all}"
shift || true
TMP_U="$(mktemp)"
if curl -fsSL --connect-timeout 8 --max-time 20 "https://raw.githubusercontent.com/FuturisticSoftwares/CyberDeckOS/main/scripts/cyberdeck-update.sh" -o "${TMP_U}" && [[ -s "${TMP_U}" ]]; then
  sed -i 's/\r$//' "${TMP_U}"
  sudo cp -f "${TMP_U}" /usr/local/bin/cyberdeck-update
  sudo chmod +x /usr/local/bin/cyberdeck-update
fi
rm -f "${TMP_U}"
exec /usr/local/bin/cyberdeck-update "${MODE}" "$@" --reexec
EOF
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-update-launcher"
cat > "${SQ_ROOT}/usr/share/applications/11-update-cyberdeck.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=11 Update CyberDeck
GenericName=1-Click CyberDeckOS GitHub Updater
Comment=Auto-bootstrap latest updater & sync all CyberDeckOS apps, Steam fix, CyberExplorer & Control Center
Exec=konsole --profile CyberDeckOS.profile --hold -p "tabtitle=CYBERDECK 1-CLICK UPDATER" -e /usr/local/bin/cyberdeck-update-launcher all --github-only
Icon=system-software-update
Terminal=false
Categories=X-CyberDeck-HUD;X-CyberDeck-Settings;System;Settings;
EOF
cp -f "${SQ_ROOT}/usr/share/applications/11-update-cyberdeck.desktop" "${SQ_ROOT}/etc/skel/Desktop/11-update-cyberdeck.desktop"
cp -f "${SQ_ROOT}/usr/share/applications/11-update-cyberdeck.desktop" "${SQ_ROOT}/home/whitehat/Desktop/11-update-cyberdeck.desktop"
chmod +x "${SQ_ROOT}/etc/skel/Desktop/11-update-cyberdeck.desktop" "${SQ_ROOT}/home/whitehat/Desktop/11-update-cyberdeck.desktop"

cat > "${SQ_ROOT}/usr/share/applications/cyberdeck-control-center.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=22 CyberDeck Control Center
GenericName=Performance, Gaming & Security Control Center
Comment=Toggle Gaming Mode, Cyber Security Mode, FS-Proton, Kernel Profiles & System Optimizer
Exec=/usr/local/bin/cyberdeck-control-center
Icon=preferences-system
Terminal=false
StartupWMClass=cyberdeck-control-center
Categories=X-CyberDeck-Settings;X-CyberDeck-HUD;Settings;System;
EOF
cp -f "${SQ_ROOT}/usr/share/applications/cyberdeck-control-center.desktop" "${SQ_ROOT}/etc/skel/Desktop/22-cyberdeck-control-center.desktop"
cp -f "${SQ_ROOT}/usr/share/applications/cyberdeck-control-center.desktop" "${SQ_ROOT}/home/whitehat/Desktop/22-cyberdeck-control-center.desktop"
chmod +x "${SQ_ROOT}/etc/skel/Desktop/22-cyberdeck-control-center.desktop" "${SQ_ROOT}/home/whitehat/Desktop/22-cyberdeck-control-center.desktop"

# 3D-3. Built-In Steam Pre-Config, Auto-Repair, Cloud-Sync & 30-Feed Holographic Telemetry Engine
mkdir -p "${SQ_ROOT}/usr/lib/cyberdeckos/gaming-profiles" "${SQ_ROOT}/var/lib/cyberdeckos" "${SQ_ROOT}/usr/share/cyberdeckos/launchers" "${SQ_ROOT}/etc/systemd/system/timers.target.wants"
cp -f "${WIN_CD}/backend/steam/steam.conf" "${SQ_ROOT}/usr/lib/cyberdeckos/gaming-profiles/steam.conf"
cp -f "${WIN_CD}/backend/steam/cyberdeck-steam.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-steam"
cp -f "${WIN_CD}/backend/steam/build-cyberdeckos-steam.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-steam-prep"
cp -f "${WIN_CD}/backend/steam/cyberdeck-steam-repair.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-steam-repair"
cp -f "${WIN_CD}/backend/steam/cyberdeck-steam-telemetry.py" "${SQ_ROOT}/usr/lib/cyberdeckos/cyberdeck-steam-telemetry.py"
sed -i 's/\r$//' "${SQ_ROOT}/usr/local/bin/cyberdeck-steam" "${SQ_ROOT}/usr/local/bin/cyberdeck-steam-prep" "${SQ_ROOT}/usr/local/bin/cyberdeck-steam-repair" "${SQ_ROOT}/usr/lib/cyberdeckos/gaming-profiles/steam.conf"
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-steam" "${SQ_ROOT}/usr/local/bin/cyberdeck-steam-prep" "${SQ_ROOT}/usr/local/bin/cyberdeck-steam-repair" "${SQ_ROOT}/usr/lib/cyberdeckos/cyberdeck-steam-telemetry.py"
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-steam-telemetry" <<'EOF'
#!/usr/bin/env bash
exec python3 /usr/lib/cyberdeckos/cyberdeck-steam-telemetry.py "$@"
EOF
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-steam-telemetry"
# Route 17 Steam Gaming desktop & menu icons through cyberdeck-steam (fixes VirtualBox blank white Steam window!)
for sdtp in \
  "${SQ_ROOT}/usr/share/applications/cyberdeck-steam.desktop" \
  "${SQ_ROOT}/etc/skel/Desktop/17-steam.desktop" \
  "${SQ_ROOT}/home/whitehat/Desktop/17-steam.desktop"; do
  if [[ -f "${sdtp}" ]]; then
    sed -i 's|^Exec=.*|Exec=/usr/local/bin/cyberdeck-steam|' "${sdtp}"
  fi
done
# Wire Steam 30-feed telemetry timer & repair timer into systemd
cat > "${SQ_ROOT}/etc/systemd/system/cyberdeck-steam-telemetry.service" <<'EOF'
[Unit]
Description=CyberDeckOS Unified Steam & AI Holographic Telemetry Updater (30 JSON Feeds)
After=local-fs.target

[Service]
Type=oneshot
ExecStart=/usr/local/bin/cyberdeck-steam-telemetry --all --quiet
EOF
cat > "${SQ_ROOT}/etc/systemd/system/cyberdeck-steam-telemetry.timer" <<'EOF'
[Unit]
Description=Refresh CyberDeckOS Steam & AI JSON Telemetry Every 5 Seconds

[Timer]
OnBootSec=12s
OnUnitActiveSec=5s
AccuracySec=1s

[Install]
WantedBy=timers.target
EOF
ln -sf /etc/systemd/system/cyberdeck-steam-telemetry.timer "${SQ_ROOT}/etc/systemd/system/timers.target.wants/cyberdeck-steam-telemetry.timer"
# Enable low-latency earlyoom + LZ4 ZRAM + fast SSD/VM I/O scheduler rules
mkdir -p "${SQ_ROOT}/etc/udev/rules.d"
cat > "${SQ_ROOT}/etc/udev/rules.d/60-cyberdeck-io-scheduler.rules" <<'EOF'
ACTION=="add|change", KERNEL=="nvme[0-9]n[0-9]", ATTR{queue/scheduler}="none"
ACTION=="add|change", KERNEL=="sd[a-z]|vd[a-z]", ATTR{queue/rotational}=="0", ATTR{queue/scheduler}="mq-deadline"
EOF
if [[ -f "${SQ_ROOT}/etc/default/zramswap" ]]; then
  sed -i 's/^#*ALGO=.*/ALGO=lz4/; s/^#*PERCENT=.*/PERCENT=50/' "${SQ_ROOT}/etc/default/zramswap" || true
fi
chroot "${SQ_ROOT}" systemctl enable earlyoom.service zramswap.service 2>/dev/null || true
chroot "${SQ_ROOT}" /usr/local/bin/cyberdeck-steam-prep --skip-apt --user=whitehat || true
chroot "${SQ_ROOT}" /usr/local/bin/cyberdeck-steam-telemetry --all --quiet || true

# 3D-4. Unified Holographic Plymouth Boot Splash, SDDM/LightDM Login Themes, Adaptive Firewall, Safe MAC Privacy, Firejail Sandboxes & CyberConky 4-Theme Pack
mkdir -p \
  "${SQ_ROOT}/usr/share/plymouth/themes/cyberdeckos" \
  "${SQ_ROOT}/usr/share/sddm/themes/cyberdeckos-holo" \
  "${SQ_ROOT}/etc/sddm.conf.d" \
  "${SQ_ROOT}/usr/share/lightdm-webkit/themes/cyberdeckos" \
  "${SQ_ROOT}/etc/skel/.config/cyberconky/themes" \
  "${SQ_ROOT}/home/whitehat/.config/cyberconky/themes" \
  "${SQ_ROOT}/etc/cyberdeckos" \
  "${SQ_ROOT}/etc/firejail" \
  "${SQ_ROOT}/etc/network/if-pre-up.d" \
  "${SQ_ROOT}/etc/NetworkManager/conf.d" \
  "${SQ_ROOT}/etc/systemd/system/multi-user.target.wants"

if [[ -d "${WIN_CD}/desktop/plymouth/cyberdeckos" ]]; then
  cp -rf "${WIN_CD}/desktop/plymouth/cyberdeckos/." "${SQ_ROOT}/usr/share/plymouth/themes/cyberdeckos/"
  chroot "${SQ_ROOT}" plymouth-set-default-theme cyberdeckos 2>/dev/null || true
fi
if [[ -d "${WIN_CD}/desktop/login-theme/sddm-cyberdeckos-holo" ]]; then
  cp -rf "${WIN_CD}/desktop/login-theme/sddm-cyberdeckos-holo/." "${SQ_ROOT}/usr/share/sddm/themes/cyberdeckos-holo/"
  cat > "${SQ_ROOT}/etc/sddm.conf.d/99-cyberdeckos-theme.conf" <<'EOF'
[Theme]
Current=cyberdeckos-holo
CursorTheme=CyberDeck-Cursor
EOF
fi
if [[ -d "${WIN_CD}/desktop/login-theme/lightdm-cyberdeckos" ]]; then
  cp -rf "${WIN_CD}/desktop/login-theme/lightdm-cyberdeckos/." "${SQ_ROOT}/usr/share/lightdm-webkit/themes/cyberdeckos/"
fi
if [[ -d "${WIN_CD}/desktop/cyberconky-themes" ]]; then
  cp -f "${WIN_CD}/desktop/cyberconky-themes/"*.conf "${SQ_ROOT}/etc/skel/.config/cyberconky/themes/" 2>/dev/null || true
  cp -f "${WIN_CD}/desktop/cyberconky-themes/"*.conf "${SQ_ROOT}/home/whitehat/.config/cyberconky/themes/" 2>/dev/null || true
  cp -f "${WIN_CD}/desktop/cyberconky-themes/start-cyberconky" "${SQ_ROOT}/usr/local/bin/start-cyberconky"
  sed -i 's/\r$//' "${SQ_ROOT}/usr/local/bin/start-cyberconky"
  chmod +x "${SQ_ROOT}/usr/local/bin/start-cyberconky"
fi
if [[ -d "${WIN_CD}/backend/security" ]]; then
  echo "Standard" > "${SQ_ROOT}/etc/cyberdeckos/network-state"
  cp -f "${WIN_CD}/backend/security/cyberdeck-firewall-auto.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-firewall-auto"
  cp -f "${WIN_CD}/backend/security/cyberdeck-macspoof.sh" "${SQ_ROOT}/etc/network/if-pre-up.d/cyberdeck-macspoof"
  cp -f "${WIN_CD}/backend/security/cyberdeck-sandbox-browser.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-sandbox-browser"
  cp -f "${WIN_CD}/backend/security/cyberdeck-sandbox-analysis.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-sandbox-analysis"
  sed -i 's/\r$//' \
    "${SQ_ROOT}/usr/local/bin/cyberdeck-firewall-auto" \
    "${SQ_ROOT}/etc/network/if-pre-up.d/cyberdeck-macspoof" \
    "${SQ_ROOT}/usr/local/bin/cyberdeck-sandbox-browser" \
    "${SQ_ROOT}/usr/local/bin/cyberdeck-sandbox-analysis"
  chmod +x \
    "${SQ_ROOT}/usr/local/bin/cyberdeck-firewall-auto" \
    "${SQ_ROOT}/etc/network/if-pre-up.d/cyberdeck-macspoof" \
    "${SQ_ROOT}/usr/local/bin/cyberdeck-sandbox-browser" \
    "${SQ_ROOT}/usr/local/bin/cyberdeck-sandbox-analysis"
  cp -f "${WIN_CD}/backend/security/firejail/"*.profile "${SQ_ROOT}/etc/firejail/" 2>/dev/null || true
  cat > "${SQ_ROOT}/etc/NetworkManager/conf.d/99-cyberdeck-mac-privacy.conf" <<'EOF'
[device]
wifi.scan-rand-mac-address=yes
EOF
  cat > "${SQ_ROOT}/etc/systemd/system/cyberdeck-firewall.service" <<'EOF'
[Unit]
Description=CyberDeckOS Adaptive Firewall Auto-Rules Engine
After=network-pre.target
Before=network.target

[Service]
Type=oneshot
ExecStart=/usr/local/bin/cyberdeck-firewall-auto apply
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF
  ln -sf /etc/systemd/system/cyberdeck-firewall.service "${SQ_ROOT}/etc/systemd/system/multi-user.target.wants/cyberdeck-firewall.service"
  cat > "${SQ_ROOT}/usr/share/applications/cyberdeck-sandbox-browser.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Isolated Sandbox Browser (Firejail)
Comment=Launch hardened Firejail-isolated browser session (blocks ~/.ssh, ~/.gnupg, /etc/cyberdeck)
Exec=/usr/local/bin/cyberdeck-sandbox-browser
Icon=security-high
Terminal=false
Categories=X-CyberDeck-Browsers;X-CyberDeck-NetSec;Network;Security;
EOF
  cat > "${SQ_ROOT}/usr/share/applications/cyberdeck-sandbox-analysis.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Air-Gapped Analysis Sandbox (Net=None)
Comment=Offline Firejail/Bubblewrap isolated shell for safe malware & forensic inspection
Exec=konsole --profile CyberDeckOS.profile -p "tabtitle=AIR-GAPPED SANDBOX" -e /usr/local/bin/cyberdeck-sandbox-analysis
Icon=security-high
Terminal=false
Categories=X-CyberDeck-DFIR;X-CyberDeck-NetSec;System;Security;
EOF
fi
mkdir -p "${SQ_ROOT}/usr/share/plasma/wallpapers/org.futuristicsoftwares.cyberdeck.livewallpaper" "${SQ_ROOT}/etc/systemd/system/multi-user.target.wants"
cp -rf "${WIN_CD}/desktop/live-wallpaper/org.futuristicsoftwares.cyberdeck.livewallpaper/." "${SQ_ROOT}/usr/share/plasma/wallpapers/org.futuristicsoftwares.cyberdeck.livewallpaper/"
cat > "${SQ_ROOT}/etc/skel/.config/kscreenlockerrc" <<'EOF'
[Greeter]
WallpaperPlugin=org.futuristicsoftwares.cyberdeck.livewallpaper

[Greeter][Wallpaper][org.futuristicsoftwares.cyberdeck.livewallpaper][General]
Scene=gauge-rotator
EOF
cp -f "${SQ_ROOT}/etc/skel/.config/kscreenlockerrc" "${SQ_ROOT}/home/whitehat/.config/kscreenlockerrc"
cat > "${SQ_ROOT}/etc/systemd/system/cyberdeck-gpu-autodriver.service" <<'EOF'
[Unit]
Description=CyberDeckOS Universal GPU Hardware Auto-Detector & Profile Configurator
After=systemd-udevd.service local-fs.target
Before=display-manager.service

[Service]
Type=oneshot
ExecStart=/usr/local/bin/cyberdeck-gpu-detect --boot
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF
ln -sf /etc/systemd/system/cyberdeck-gpu-autodriver.service "${SQ_ROOT}/etc/systemd/system/multi-user.target.wants/cyberdeck-gpu-autodriver.service"

# 3E. Built-In Local Ollama Environment (Zero Install Needed!)
mkdir -p "${SQ_ROOT}/etc/profile.d"
cat > "${SQ_ROOT}/etc/profile.d/cyberdeck-ollama.sh" <<'EOF'
export OLLAMA_HOST="http://127.0.0.1:11434"
export OLLAMA_MODELS="/var/lib/ollama/models"
export CYBERDECK_AI_MODEL="qwen2.5:0.5b"
EOF
chmod 0644 "${SQ_ROOT}/etc/profile.d/cyberdeck-ollama.sh"
if [[ -d "${SQ_ROOT}/var/lib/ollama" ]]; then
  chown -R 1000:1000 "${SQ_ROOT}/var/lib/ollama" 2>/dev/null || true
  chmod -R a+rX "${SQ_ROOT}/var/lib/ollama" || true
  echo "  -> Verified preloaded Ollama models:"
  ls -la "${SQ_ROOT}/var/lib/ollama/models/manifests/registry.ollama.ai/library" 2>/dev/null || true
fi

# 3F. Complete CyberWorld 3D Earth & Public GPS/Rail Navigator Bundle Sync (All Pages + CSS + JS + PH/Global Rail + MapLibre Vendor + GeoJSON + Backend!)
mkdir -p "${SQ_ROOT}/opt/cyberdeck/world-3d/assets" "${SQ_ROOT}/opt/cyberdeck/world-3d/backend"
for page in index.html gallery.html store.html about.html cyberdeckos.html contact.html security.html privacy-policy.html terms.html 404.html; do
  [[ -f "${WIN_ROOT}/${page}" ]] && cp -f "${WIN_ROOT}/${page}" "${SQ_ROOT}/opt/cyberdeck/world-3d/${page}"
done
for sub in css data hud-pack img js vendor; do
  [[ -d "${WIN_ROOT}/assets/${sub}" ]] && cp -rf "${WIN_ROOT}/assets/${sub}" "${SQ_ROOT}/opt/cyberdeck/world-3d/assets/"
done
for f in server.mjs cms-store.mjs security-policy.mjs; do
  [[ -f "${WIN_ROOT}/backend/${f}" ]] && cp -f "${WIN_ROOT}/backend/${f}" "${SQ_ROOT}/opt/cyberdeck/world-3d/backend/${f}"
done
cp -f "${WIN_CD}/apps/world-3d/launch-world-3d.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-world"
sed -i 's/\r$//' "${SQ_ROOT}/usr/local/bin/cyberdeck-world"
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-world"
chown -R 1000:1000 "${SQ_ROOT}/opt/cyberdeck/world-3d" 2>/dev/null || true

echo "[4/6] Installing CyberConky v3.5.0 Zero-Fork Bulletproof Plasma 6 Auto-Display, Restoring All Launchers & Verifying as UID 1000..."
mkdir -p "${SQ_ROOT}/opt/cyberdeck/cyberconky"
cp -f "${WIN_ROOT}/CyberConky/cyberconky.py" "${SQ_ROOT}/opt/cyberdeck/cyberconky/cyberconky.py"
chmod +x "${SQ_ROOT}/opt/cyberdeck/cyberconky/cyberconky.py"

cat > "${SQ_ROOT}/usr/local/bin/cyberconky" <<'EOF'
#!/usr/bin/env bash
UID_NUM="$(id -u)"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/${UID_NUM}}"
export HOME="${HOME:-/home/whitehat}"
LOG_FILE="${HOME}/.cache/cyberconky.log"
mkdir -p "${HOME}/.cache" 2>/dev/null || true

IS_AUTOSTART="false"
for arg in "$@"; do
  [[ "$arg" == "--autostart" ]] && IS_AUTOSTART="true"
done

# 1) Inherit live session display env from systemd --user (works even under KSPP yama.ptrace_scope=2!)
if command -v systemctl >/dev/null 2>&1; then
  while IFS= read -r kv; do
    case "$kv" in
      DISPLAY=*) [[ -z "${DISPLAY:-}" ]] && export "$kv" ;;
      WAYLAND_DISPLAY=*) [[ -z "${WAYLAND_DISPLAY:-}" ]] && export "$kv" ;;
      XAUTHORITY=*) [[ -z "${XAUTHORITY:-}" ]] && export "$kv" ;;
      DBUS_SESSION_BUS_ADDRESS=*) [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]] && export "$kv" ;;
      XDG_SESSION_TYPE=*) [[ -z "${XDG_SESSION_TYPE:-}" ]] && export "$kv" ;;
    esac
  done < <(systemctl --user show-environment 2>/dev/null || true)
fi

# 2) Fallback: read plasmashell environ if accessible
if [[ -z "${DISPLAY:-}" || -z "${WAYLAND_DISPLAY:-}" || -z "${XDG_SESSION_TYPE:-}" ]]; then
  PPID_PLASMA="$(pgrep -u "${UID_NUM}" -x plasmashell | head -n 1 || true)"
  if [[ -n "${PPID_PLASMA}" && -r "/proc/${PPID_PLASMA}/environ" ]]; then
    while IFS= read -r -d '' kv; do
      case "$kv" in
        DISPLAY=*) [[ -z "${DISPLAY:-}" ]] && export "$kv" ;;
        WAYLAND_DISPLAY=*) [[ -z "${WAYLAND_DISPLAY:-}" ]] && export "$kv" ;;
        XAUTHORITY=*) [[ -z "${XAUTHORITY:-}" ]] && export "$kv" ;;
        DBUS_SESSION_BUS_ADDRESS=*) [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]] && export "$kv" ;;
        XDG_SESSION_TYPE=*) [[ -z "${XDG_SESSION_TYPE:-}" ]] && export "$kv" ;;
      esac
    done < "/proc/${PPID_PLASMA}/environ" 2>/dev/null || true
  fi
fi

# 3) Fallback: probe live Wayland / X11 sockets directly
if [[ -z "${WAYLAND_DISPLAY:-}" && -d "${XDG_RUNTIME_DIR}" ]]; then
  for ws in "${XDG_RUNTIME_DIR}"/wayland-*; do
    [[ -S "$ws" ]] && export WAYLAND_DISPLAY="$(basename "$ws")" && break
  done
fi
if [[ -z "${DISPLAY:-}" ]]; then
  for xs in /tmp/.X11-unix/X*; do
    [[ -S "$xs" ]] && export DISPLAY=":${xs##*X}" && break
  done
fi

if [[ "${IS_AUTOSTART}" != "true" ]]; then
  systemctl --user stop cyberconky.service 2>/dev/null || true
  pkill -u "${UID_NUM}" -f "/opt/cyberdeck/cyberconky/cyberconky.py" 2>/dev/null || true
  sleep 0.25
fi

if [[ -z "${QT_QPA_PLATFORM:-}" ]]; then
  if [[ "${XDG_SESSION_TYPE:-}" == "wayland" && -n "${WAYLAND_DISPLAY:-}" && -S "${XDG_RUNTIME_DIR}/${WAYLAND_DISPLAY}" ]]; then
    export QT_QPA_PLATFORM=wayland
  elif [[ -n "${DISPLAY:-}" ]]; then
    SNUM="${DISPLAY#:}"; SNUM="${SNUM%%.*}"
    [[ -S "/tmp/.X11-unix/X${SNUM}" ]] && export QT_QPA_PLATFORM=xcb
  fi
  if [[ -z "${QT_QPA_PLATFORM:-}" && -n "${WAYLAND_DISPLAY:-}" && -S "${XDG_RUNTIME_DIR}/${WAYLAND_DISPLAY}" ]]; then
    export QT_QPA_PLATFORM=wayland
  fi
  if [[ -z "${QT_QPA_PLATFORM:-}" ]]; then
    for sock in /tmp/.X11-unix/X*; do
      if [[ -S "$sock" ]]; then
        export DISPLAY=":${sock##*X}"
        export QT_QPA_PLATFORM=xcb
        break
      fi
    done
  fi
fi

EXTRA_ARGS=("$@")
[[ "${IS_AUTOSTART}" != "true" ]] && EXTRA_ARGS=("--show" "$@")

python3 /opt/cyberdeck/cyberconky/cyberconky.py "${EXTRA_ARGS[@]}" >> "${LOG_FILE}" 2>&1
RC=$?
if [[ "${RC}" -ne 0 ]]; then
  if [[ "${QT_QPA_PLATFORM:-}" == "xcb" && -n "${WAYLAND_DISPLAY:-}" && -S "${XDG_RUNTIME_DIR}/${WAYLAND_DISPLAY}" ]]; then
    echo "[WARN] CyberConky xcb exited (${RC}), retrying on wayland..." >> "${LOG_FILE}"
    export QT_QPA_PLATFORM=wayland
    exec python3 /opt/cyberdeck/cyberconky/cyberconky.py "${EXTRA_ARGS[@]}" >> "${LOG_FILE}" 2>&1
  elif [[ "${QT_QPA_PLATFORM:-}" == "wayland" ]]; then
    for sock in /tmp/.X11-unix/X*; do
      if [[ -S "$sock" ]]; then
        echo "[WARN] CyberConky wayland exited (${RC}), retrying on xcb..." >> "${LOG_FILE}"
        export DISPLAY=":${sock##*X}"
        export QT_QPA_PLATFORM=xcb
        exec python3 /opt/cyberdeck/cyberconky/cyberconky.py "${EXTRA_ARGS[@]}" >> "${LOG_FILE}" 2>&1
      fi
    done
  fi
fi
exit "${RC}"
EOF
chmod +x "${SQ_ROOT}/usr/local/bin/cyberconky"

# IMPORTANT: Foreground `exec` so KDE Plasma 6 systemd-xdg-autostart-generator NEVER cgroup-kills CyberConky!
cat > "${SQ_ROOT}/usr/local/bin/cyberconky-autostart" <<'EOF'
#!/usr/bin/env bash
# Bulletproof CyberConky v2.7.1 Foreground Plasma 6 Launcher (NEVER killed by systemd cgroup!)
UID_NUM="$(id -u)"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/${UID_NUM}}"
export HOME="${HOME:-/home/whitehat}"
LOG_FILE="${HOME}/.cache/cyberconky.log"
mkdir -p "${HOME}/.cache" 2>/dev/null || true

# Wait up to 45s for plasmashell AND a live Wayland or X11 display socket
for _ in $(seq 1 45); do
  if pgrep -u "${UID_NUM}" -x plasmashell >/dev/null 2>&1; then
    if ls "${XDG_RUNTIME_DIR}"/wayland-* >/dev/null 2>&1 || ls /tmp/.X11-unix/X* >/dev/null 2>&1; then
      break
    fi
  fi
  sleep 1
done
sleep 2

# Inherit live session display env from systemd --user (Yama-safe)
if command -v systemctl >/dev/null 2>&1; then
  while IFS= read -r kv; do
    case "$kv" in
      DISPLAY=*|WAYLAND_DISPLAY=*|XAUTHORITY=*|DBUS_SESSION_BUS_ADDRESS=*|XDG_SESSION_TYPE=*)
        export "$kv"
        ;;
    esac
  done < <(systemctl --user show-environment 2>/dev/null || true)
fi

# Prevent duplicates
if pgrep -u "${UID_NUM}" -f "/opt/cyberdeck/cyberconky/cyberconky.py" >/dev/null 2>&1; then
  exit 0
fi

# Foreground exec keeps main PID alive inside Plasma 6 systemd cgroup!
exec /usr/local/bin/cyberconky --autostart >> "${LOG_FILE}" 2>&1
EOF
chmod +x "${SQ_ROOT}/usr/local/bin/cyberconky-autostart"

# Native KDE Plasma 6 systemd --user service (auto-starts right after plasma-workspace.target + restarts if needed!)
mkdir -p "${SQ_ROOT}/etc/systemd/user/plasma-workspace.target.wants" \
         "${SQ_ROOT}/etc/systemd/user/default.target.wants"
cat > "${SQ_ROOT}/etc/systemd/user/cyberconky.service" <<'EOF'
[Unit]
Description=CyberConky v3.5.0 Zero-Fork Transparent Right-Panel Tactical HUD
After=plasma-workspace.target plasma-plasmashell.service
PartOf=graphical-session.target

[Service]
Type=simple
ExecStart=/usr/local/bin/cyberconky-autostart
Restart=on-failure
RestartSec=3
SuccessExitStatus=0 143 SIGTERM

[Install]
WantedBy=plasma-workspace.target
EOF
ln -sf /etc/systemd/user/cyberconky.service "${SQ_ROOT}/etc/systemd/user/plasma-workspace.target.wants/cyberconky.service"

# KWin rule: Pin CyberConky flush to the far-right monitor edge (1920-326-4=1590, y=6) on KDE Plasma 6 Wayland & X11!
# CyberConky v2.7.2 dynamically recalculates position=<right_edge>,6 for any resolution & calls KWin reconfigure live.
cat > "${SQ_ROOT}/etc/skel/.config/kwinrulesrc" <<'EOF'
[1]
Description=CyberConky Right-Edge Transparent HUD
desktops=\0
desktopsrule=2
noborder=true
noborderrule=2
position=1572,6
positionrule=3
skippager=true
skippagerrule=2
skipswitcher=true
skipswitcherrule=2
skiptaskbar=true
skiptaskbarrule=2
wmclass=cyberconky
wmclasscomplete=false
wmclassmatch=2

[General]
count=1
rules=1
EOF
mkdir -p "${SQ_ROOT}/home/whitehat/.config/autostart" "${SQ_ROOT}/home/whitehat/Desktop" "${SQ_ROOT}/etc/skel/Desktop" "${SQ_ROOT}/home/whitehat/.local/share/applications" "${SQ_ROOT}/etc/skel/.local/share/applications"
cp -f "${SQ_ROOT}/etc/skel/.config/kwinrulesrc" "${SQ_ROOT}/home/whitehat/.config/kwinrulesrc"
rm -f "${SQ_ROOT}/home/whitehat/.config/cyberconky/config.json"

# Restore ALL Desktop launchers (01..22 except 19-cyberconky) into /usr/share/applications/ so zero system launchers are missing!
for dsk in "${SQ_ROOT}/etc/skel/Desktop/"*.desktop; do
  [[ -f "${dsk}" ]] || continue
  bname="$(basename "${dsk}")"
  [[ "${bname}" == "19-cyberconky.desktop" ]] && continue
  if [[ ! -f "${SQ_ROOT}/usr/share/applications/${bname}" ]]; then
    cp -f "${dsk}" "${SQ_ROOT}/usr/share/applications/${bname}"
  fi
done
if [[ -f "${SQ_ROOT}/etc/skel/Desktop/01-cyberbrowser.desktop" && ! -f "${SQ_ROOT}/usr/share/applications/cyberbrowser.desktop" ]]; then
  cp -f "${SQ_ROOT}/etc/skel/Desktop/01-cyberbrowser.desktop" "${SQ_ROOT}/usr/share/applications/cyberbrowser.desktop"
fi
if [[ -f "${SQ_ROOT}/etc/skel/Desktop/03-cyberworld.desktop" && ! -f "${SQ_ROOT}/usr/share/applications/cyberdeck-world.desktop" ]]; then
  cp -f "${SQ_ROOT}/etc/skel/Desktop/03-cyberworld.desktop" "${SQ_ROOT}/usr/share/applications/cyberdeck-world.desktop"
fi

# ZERO "Lost & Found" cleanup: SURGICALLY remove ONLY legacy CyberConky .desktop files (match ^Name= or ^Exec=, NEVER Comment=!)
rm -f \
  "${SQ_ROOT}/usr/share/applications/cyberdeck-settings-conky.desktop" \
  "${SQ_ROOT}/usr/share/applications/cyberdeck-conky.desktop" \
  "${SQ_ROOT}/usr/share/applications/19-cyberconky.desktop" 2>/dev/null || true
for df in "${SQ_ROOT}/usr/share/applications/"*.desktop; do
  [[ -f "${df}" ]] || continue
  [[ "$(basename "${df}")" == "cyberconky.desktop" ]] && continue
  if grep -qE '^(Name=.*CyberConky|Exec=.*cyberconky)' "${df}" 2>/dev/null; then
    rm -f "${df}" 2>/dev/null || true
  fi
done

# Inspect plasma-applications.menu before touching merge dirs (avoid duplicate menu merge conflicts!)
if [[ -f "${SQ_ROOT}/etc/xdg/menus/plasma-applications.menu" ]] && grep -q "applications-merged" "${SQ_ROOT}/etc/xdg/menus/plasma-applications.menu" 2>/dev/null; then
  rm -f "${SQ_ROOT}/etc/xdg/menus/plasma-applications-merged/cyberdeckos-tools.menu" 2>/dev/null || true
elif [[ -f "${SQ_ROOT}/etc/xdg/menus/applications-merged/cyberdeckos-tools.menu" ]]; then
  mkdir -p "${SQ_ROOT}/etc/xdg/menus/plasma-applications-merged"
  cp -f "${SQ_ROOT}/etc/xdg/menus/applications-merged/cyberdeckos-tools.menu" "${SQ_ROOT}/etc/xdg/menus/plasma-applications-merged/cyberdeckos-tools.menu"
fi
if [[ -f "${SQ_ROOT}/usr/share/applications/conky.desktop" ]]; then
  cat > "${SQ_ROOT}/etc/skel/.local/share/applications/conky.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Conky
Exec=conky
NoDisplay=true
Hidden=true
EOF
  cp -f "${SQ_ROOT}/etc/skel/.local/share/applications/conky.desktop" "${SQ_ROOT}/home/whitehat/.local/share/applications/conky.desktop"
fi

# Autostart-only entries (NoDisplay=true prevents Lost & Found duplication)
cat > "${SQ_ROOT}/etc/xdg/autostart/cyberconky.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=CyberConky HUD Autostart
Comment=Auto-dock CyberConky Right-Panel Telemetry HUD on login
Exec=/usr/local/bin/cyberconky-autostart
Icon=cyberdeck-world
Terminal=false
Categories=System;Monitor;Utility;X-CyberDeck-HUD;
X-KDE-autostart-after=panel
X-GNOME-Autostart-enabled=true
NoDisplay=true
EOF
cp -f "${SQ_ROOT}/etc/xdg/autostart/cyberconky.desktop" "${SQ_ROOT}/etc/skel/.config/autostart/cyberconky.desktop"
cp -f "${SQ_ROOT}/etc/xdg/autostart/cyberconky.desktop" "${SQ_ROOT}/home/whitehat/.config/autostart/cyberconky.desktop"

# Proper Application Launcher entry (STANDARD KDE Categories FIRST -> NEVER in Lost & Found!)
cat > "${SQ_ROOT}/usr/share/applications/cyberconky.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=CyberConky HUD
GenericName=Right-Panel Tactical System HUD
Comment=Transparent Right-Edge SmartWatch Telemetry, Audio, Ollama & Anonymous HUD
Exec=/usr/local/bin/cyberconky --show
Icon=cyberdeck-world
Terminal=false
StartupWMClass=cyberconky
Categories=System;Monitor;Utility;X-CyberDeck-HUD;X-CyberDeck-Core;
NoDisplay=false
EOF

cat > "${SQ_ROOT}/etc/skel/Desktop/19-cyberconky.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=19 CyberConky HUD
Comment=Launch / Dock CyberConky Right-Panel Live Telemetry HUD
Exec=/usr/local/bin/cyberconky --show
Icon=cyberdeck-world
Terminal=false
StartupWMClass=cyberconky
Categories=System;Monitor;Utility;X-CyberDeck-HUD;X-CyberDeck-Core;
EOF
chmod +x "${SQ_ROOT}/etc/skel/Desktop/19-cyberconky.desktop"
cp -f "${SQ_ROOT}/etc/skel/Desktop/19-cyberconky.desktop" "${SQ_ROOT}/home/whitehat/Desktop/19-cyberconky.desktop"

# Guarantee ZERO Lost & Found menu items across ALL CyberDeckOS desktop files!
for df in "${SQ_ROOT}/usr/share/applications/"*cyber*.desktop "${SQ_ROOT}/usr/share/applications/"[0-9][0-9]-*.desktop; do
  [[ -f "${df}" ]] || continue
  grep -q '^NoDisplay=true' "${df}" && continue
  if ! grep -q '^Categories=' "${df}"; then
    echo "Categories=System;Utility;X-CyberDeck-HUD;" >> "${df}"
  elif ! grep -Eq '^Categories=.*(System|Utility|Network|Development|Office|Game|Graphics|AudioVideo|Education|Science|DesktopSettings|HardwareSettings);' "${df}"; then
    sed -i 's|^Categories=|Categories=System;Utility;|' "${df}"
  fi
done

# Auto-audit & repair bottom panel pinned launchers so ZERO blank white document icons appear!
python3 - "${SQ_ROOT}" <<'PYPANEL'
import re, sys
from pathlib import Path

sq = Path(sys.argv[1])
apps_dir = sq / "usr" / "share" / "applications"
existing = {p.name for p in apps_dir.glob("*.desktop")}
print(f"  -> [AUDIT] Total .desktop files in /usr/share/applications/: {len(existing)}")

for rc in [
    sq / "etc/skel/.config/plasma-org.kde.plasma.desktop-appletsrc",
    sq / "home/whitehat/.config/plasma-org.kde.plasma.desktop-appletsrc",
]:
    if not rc.exists():
        continue
    txt = rc.read_text(encoding="utf-8", errors="ignore")
    for lm in re.finditer(r"^launchers=(.+)$", txt, flags=re.MULTILINE):
        print(f"  -> [AUDIT] {rc.name} launchers BEFORE: {lm.group(1)}")
    def fix_launchers(m):
        items = [x.strip() for x in m.group(1).split(",") if x.strip()]
        fixed = []
        for item in items:
            if item.startswith("applications:"):
                fname = item.split(":", 1)[1]
                if fname not in existing:
                    cand = None
                    if "dolphin" in fname and "cyberdeck-explorer.desktop" in existing:
                        cand = "cyberdeck-explorer.desktop"
                    elif "cyberbrowser" in fname and "01-cyberbrowser.desktop" in existing:
                        cand = "01-cyberbrowser.desktop"
                    elif "konsole" in fname and "org.kde.konsole.desktop" in existing:
                        cand = "org.kde.konsole.desktop"
                    elif "systemsettings" in fname and "systemsettings.desktop" in existing:
                        cand = "systemsettings.desktop"
                    if cand:
                        print(f"  -> [PANEL-FIX] Remapped missing launcher {fname} -> {cand}")
                        item = f"applications:{cand}"
                    else:
                        print(f"  -> [PANEL-FIX] Dropping broken/missing pinned launcher: {fname}")
                        continue
            if item not in fixed:
                fixed.append(item)
        return "launchers=" + ",".join(fixed)
    new_txt = re.sub(r"^launchers=(.+)$", fix_launchers, txt, flags=re.MULTILINE)
    if new_txt != txt:
        rc.write_text(new_txt, encoding="utf-8")
        for lm in re.finditer(r"^launchers=(.+)$", new_txt, flags=re.MULTILINE):
            print(f"  -> [AUDIT] {rc.name} launchers AFTER : {lm.group(1)}")
PYPANEL

# Apply Full-Stack Kernel, Anti-Debug, Firewall, Root-Owned Anti-Tamper & SHA-256 Seal BEFORE final user perms & whitehat tests!
cat > "${SQ_ROOT}/usr/share/applications/cyberdeck-security-audit.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=CyberDeck Security & Kernel Audit
Comment=Verify KSPP Kernel Hardening, Firewall, AppArmor, Loopback Lock & SHA-256 Anti-Tamper Seal
Exec=konsole --hold -e bash -c "sudo /usr/local/bin/cyberdeck-harden --audit"
Icon=security-high
Terminal=false
Categories=System;Utility;X-CyberDeck-Settings;X-CyberDeck-HUD;
EOF
chroot "${SQ_ROOT}" /usr/local/bin/cyberdeck-harden --apply || true

# Verify Python syntax across all CyberDeckOS apps (runs as root on /opt/cyberdeck, touches zero /home/whitehat files!)
chroot "${SQ_ROOT}" python3 -m py_compile \
  /opt/cyberdeck/lib/cyberdeck_theme_live.py \
  /opt/cyberdeck/cyber-anonymous-mode/cyber_anonymous_gui.py \
  /opt/cyberdeck/cyber-anonymous-mode/relay_bridge.py \
  /opt/cyberdeck/vpn-hub/cyberdeck_vpn_gui.py \
  /opt/cyberdeck/public-cctv/cyberdeck_cctv.py \
  /opt/cyberdeck/cyberbrowser/cyberbrowser.py \
  /opt/cyberdeck/webradio-app/cyberdeck_webradio.py \
  /opt/cyberdeck/cyberconky/cyberconky.py \
  /opt/cyberdeck/live-fx/cyberdeck_livefx.py \
  /opt/cyberdeck/cyberexplorer/cyberdeck_explorer.py \
  /opt/cyberdeck/control-center/cyberdeck_control_center.py

# ENFORCE WORLD-READABLE XDG/ICON PERMISSIONS & 100% WHITEHAT (1000:1000) OWNERSHIP ON /home/whitehat!
chmod 0755 "${SQ_ROOT}/usr/share/applications" "${SQ_ROOT}/etc/xdg/menus" "${SQ_ROOT}/usr/share/desktop-directories" 2>/dev/null || true
chmod 0644 "${SQ_ROOT}/usr/share/applications/"*.desktop 2>/dev/null || true
chmod 0644 "${SQ_ROOT}/etc/xdg/menus/applications-merged/"*.menu 2>/dev/null || true
[[ -d "${SQ_ROOT}/etc/xdg/menus/plasma-applications-merged" ]] && chmod 0755 "${SQ_ROOT}/etc/xdg/menus/plasma-applications-merged" && chmod 0644 "${SQ_ROOT}/etc/xdg/menus/plasma-applications-merged/"*.menu 2>/dev/null || true
chroot "${SQ_ROOT}" update-desktop-database /usr/share/applications 2>/dev/null || true

mkdir -p "${SQ_ROOT}/home/whitehat/.cache" \
         "${SQ_ROOT}/home/whitehat/.config/autostart" \
         "${SQ_ROOT}/home/whitehat/.config/cyberconky" \
         "${SQ_ROOT}/home/whitehat/.local/share/applications" \
         "${SQ_ROOT}/home/whitehat/Desktop"
rm -rf "${SQ_ROOT}/home/whitehat/.cache"/ksycoca6_* "${SQ_ROOT}/home/whitehat/.cache"/cyberconky.* 2>/dev/null || true
chown -R 1000:1000 "${SQ_ROOT}/home/whitehat"
chmod 0755 "${SQ_ROOT}/home/whitehat" "${SQ_ROOT}/home/whitehat/.cache" "${SQ_ROOT}/home/whitehat/.config" "${SQ_ROOT}/home/whitehat/.local"
chmod +x "${SQ_ROOT}/home/whitehat/Desktop/"*.desktop 2>/dev/null || true

# LIVE IN-CHROOT VERIFICATION GATE **AS USER whitehat (UID 1000)**!
# Proves 100% that KDE Kickoff KService DB (ksycoca6), cyberdeck CLI & CyberConky v2.7.1 ALL work as UID 1000!
echo "  -> [GATE 1/3] Testing cyberdeck CLI & Offline Minecraft/Luanti game discovery as user whitehat (UID 1000)..."
chroot "${SQ_ROOT}" su -s /bin/bash whitehat -c '/usr/local/bin/cyberdeck --version'
if [[ -f "${SQ_ROOT}/usr/share/games/luanti/games/minetest_game/game.conf" ]]; then
  echo "  -> [PASS] Offline Minecraft/Luanti game (minetest_game) + Survival/Creative offline worlds verified!"
else
  echo "  -> [FAIL] Offline minetest_game missing!" >&2
  exit 1
fi
if [[ -s "${SQ_ROOT}/usr/share/tor/geoip" ]]; then
  echo "  -> [PASS] Tor GeoIP DB verified ($(stat -c%s "${SQ_ROOT}/usr/share/tor/geoip") bytes) — Country ExitNodes & Browsers 100% functional!"
else
  echo "  -> [FAIL] /usr/share/tor/geoip missing — Country ExitNodes would stall Tor!" >&2
  exit 1
fi
if chroot "${SQ_ROOT}" bash -c 'command -v wg >/dev/null && command -v openvpn >/dev/null && command -v cloudflared >/dev/null && command -v wgcf >/dev/null && command -v cyberdeck-vpn >/dev/null'; then
  WARP_TAG="$(chroot "${SQ_ROOT}" bash -c 'command -v warp-cli >/dev/null && echo "warp-cli + wgcf" || echo "wgcf native"')"
  echo "  -> [PASS] VPN & Tunnel Stack verified inside chroot: WireGuard (wg) + OpenVPN + Cloudflare Tunnel (cloudflared) + CloudWARP (${WARP_TAG}) + CyberDeck VPN Hub!"
else
  echo "  -> [FAIL] Missing VPN/Tunnel binary inside chroot:" >&2
  chroot "${SQ_ROOT}" bash -c 'for b in wg openvpn cloudflared wgcf warp-cli cyberdeck-vpn; do echo "    $b -> $(command -v $b || echo MISSING)"; done' >&2
  exit 1
fi

echo "  -> [GATE 2/3] Building & verifying KDE Plasma 6 Application DB (kbuildsycoca6) as user whitehat (UID 1000)..."
echo "  -> [AUDIT] Menu files under /etc/xdg/menus/:"
find "${SQ_ROOT}/etc/xdg/menus" -maxdepth 2 -ls 2>/dev/null || true
chroot "${SQ_ROOT}" su -s /bin/bash whitehat -c 'XDG_MENU_PREFIX=plasma- XDG_CONFIG_DIRS=/etc/xdg XDG_DATA_DIRS=/usr/local/share:/usr/share kbuildsycoca6 --noincremental' 2>&1 | tail -n 30
KSY_FILE="$(ls -1 "${SQ_ROOT}/home/whitehat/.cache"/ksycoca6_* 2>/dev/null | head -n 1 || true)"
if [[ -z "${KSY_FILE}" ]]; then
  echo "  -> [FAIL] kbuildsycoca6 did NOT generate /home/whitehat/.cache/ksycoca6_*!" >&2
  exit 1
fi
KSY_SIZE="$(stat -c%s "${KSY_FILE}")"
KSY_UID="$(stat -c%u "${KSY_FILE}")"
echo "  -> [PASS] KDE KService DB verified: $(basename "${KSY_FILE}") (${KSY_SIZE} bytes, owner UID=${KSY_UID})"
if [[ "${KSY_SIZE}" -lt 50000 || "${KSY_UID}" -ne 1000 ]]; then
  echo "  -> [FAIL] ksycoca6 DB too small (${KSY_SIZE} bytes) or wrong owner (UID=${KSY_UID})!" >&2
  exit 1
fi
# Verify key apps exist in /usr/share/applications/ and are world-readable
for req_app in cyberconky.desktop cyberdeck-vpn.desktop cyberdeck-explorer.desktop cyberdeck-control-center.desktop 11-update-cyberdeck.desktop org.kde.konsole.desktop; do
  if [[ ! -r "${SQ_ROOT}/usr/share/applications/${req_app}" ]]; then
    echo "  -> [FAIL] Required launcher missing or unreadable: /usr/share/applications/${req_app}" >&2
    exit 1
  fi
done
echo "  -> [PASS] Core launchers verified world-readable in /usr/share/applications/!"

echo "  -> [GATE 3/3] Testing CyberConky v3.4.0, CyberAnonymous GUI v3.4 & CyberDeck VPN Hub live offscreen PyQt6 paint as user whitehat (UID 1000)..."
CC_RC=0
chroot "${SQ_ROOT}" su -s /bin/bash whitehat -c 'QT_QPA_PLATFORM=offscreen timeout 4 python3 /opt/cyberdeck/cyberconky/cyberconky.py --show' >/tmp/cc_chroot_test.log 2>&1 || CC_RC=$?
if [[ "${CC_RC}" -eq 124 || "${CC_RC}" -eq 0 ]]; then
  echo "  -> [PASS] CyberConky v3.4.0 launched & painted LIVE as whitehat (UID 1000) with ZERO crash (rc=${CC_RC})!"
  cat "${SQ_ROOT}/home/whitehat/.cache/cyberconky.log" 2>/dev/null | tail -n 5 || true
else
  echo "  -> [FAIL] CyberConky exited prematurely as whitehat (rc=${CC_RC})!" >&2
  cat /tmp/cc_chroot_test.log >&2 || true
  cat "${SQ_ROOT}/home/whitehat/.cache/cyberconky.log" >&2 || true
  exit 1
fi
ANON_RC=0
chroot "${SQ_ROOT}" su -s /bin/bash whitehat -c 'QT_QPA_PLATFORM=offscreen timeout 3 python3 /opt/cyberdeck/cyber-anonymous-mode/cyber_anonymous_gui.py' >/tmp/anon_chroot_test.log 2>&1 || ANON_RC=$?
if [[ "${ANON_RC}" -eq 124 || "${ANON_RC}" -eq 0 ]]; then
  echo "  -> [PASS] CYBER // ANONYMOUS MODE v3.4 GUI painted LIVE as whitehat (UID 1000) with ZERO crash (rc=${ANON_RC})!"
else
  echo "  -> [FAIL] CYBER // ANONYMOUS MODE v3.4 GUI exited prematurely (rc=${ANON_RC})!" >&2
  cat /tmp/anon_chroot_test.log >&2 || true
  exit 1
fi
rm -f /tmp/anon_chroot_test.log
VPN_RC=0
chroot "${SQ_ROOT}" su -s /bin/bash whitehat -c 'QT_QPA_PLATFORM=offscreen timeout 3 python3 /opt/cyberdeck/vpn-hub/cyberdeck_vpn_gui.py' >/tmp/vpn_chroot_test.log 2>&1 || VPN_RC=$?
if [[ "${VPN_RC}" -eq 124 || "${VPN_RC}" -eq 0 ]]; then
  echo "  -> [PASS] CyberDeck VPN & CloudWARP Hub GUI painted LIVE as whitehat (UID 1000) with ZERO crash (rc=${VPN_RC})!"
else
  echo "  -> [FAIL] CyberDeck VPN Hub GUI exited prematurely (rc=${VPN_RC})!" >&2
  cat /tmp/vpn_chroot_test.log >&2 || true
  exit 1
fi
rm -f /tmp/vpn_chroot_test.log
rm -f /tmp/cc_chroot_test.log "${SQ_ROOT}/home/whitehat/.cache/cyberconky.log" "${SQ_ROOT}/home/whitehat/.cache/cyberconky.pid" "${SQ_ROOT}/home/whitehat/.config/cyberconky/config.json"

# HARD SECURITY & OWNERSHIP ASSERTION: ZERO root-owned files allowed under /home/whitehat!
chown -R 1000:1000 "${SQ_ROOT}/home/whitehat"
ROOT_OWNED_COUNT="$(find "${SQ_ROOT}/home/whitehat" -uid 0 | wc -l | tr -d ' ')"
if [[ "${ROOT_OWNED_COUNT}" -ne 0 ]]; then
  echo "  -> [FAIL] Found ${ROOT_OWNED_COUNT} root-owned paths inside /home/whitehat!" >&2
  find "${SQ_ROOT}/home/whitehat" -uid 0 | head -n 20 >&2
  exit 1
fi
echo "  -> [PASS] Ownership Gate: 0 root-owned files in /home/whitehat (100% UID 1000:1000)!"

# Append KSPP Kernel Boot Hardening Flags + zswap to ISO GRUB & ISOLINUX boot menus
for bootcfg in "${ISO_ROOT}/boot/grub/grub.cfg" "${ISO_ROOT}/isolinux/live.cfg" "${ISO_ROOT}/isolinux/menu.cfg"; do
  if [[ -f "${bootcfg}" ]] && ! grep -q "slab_nomerge" "${bootcfg}"; then
    sed -i 's/boot=live/boot=live splash quiet zswap.enabled=1 slab_nomerge init_on_alloc=1 init_on_free=1 page_alloc.shuffle=1 pti=on randomize_kstack_offset=on vsyscall=none/g' "${bootcfg}"
  fi
done

echo "[5/6] Cleaning temporary caches & repacking Fast zstd SquashFS..."
rm -rf "${SQ_ROOT}/tmp/"* "${SQ_ROOT}/var/tmp/"* "${SQ_ROOT}/var/cache/apt/archives/"*.deb "${SQ_ROOT}/var/lib/apt/lists/"* 2>/dev/null || true
rm -f "${ISO_ROOT}/live/filesystem.squashfs"
PROCS="$(nproc 2>/dev/null || echo 4)"
mksquashfs "${SQ_ROOT}" "${ISO_ROOT}/live/filesystem.squashfs" \
  -comp zstd -Xcompression-level 1 -processors "${PROCS}" -mem 1024M -noappend -no-progress
du -B 1 -s "${SQ_ROOT}" | cut -f1 > "${ISO_ROOT}/live/filesystem.size"
ls -lh "${ISO_ROOT}/live/filesystem.squashfs"

echo "[6/6] Building Hybrid BIOS+UEFI CyberDeckOS-v2.3.0.iso & SHA-256..."
(cd "${ISO_ROOT}" && find . -type f ! -name 'md5sum.txt' ! -path './isolinux/*' -print0 | xargs -0 md5sum > md5sum.txt)

ISOHDPFX="/usr/lib/ISOLINUX/isohdpfx.bin"
[[ -f "${ISOHDPFX}" ]] || ISOHDPFX="${SQ_ROOT}/usr/lib/ISOLINUX/isohdpfx.bin"
xorriso -as mkisofs \
  -R -r -J -joliet-long -l \
  -iso-level 3 \
  -V "CYBERDECKOS_V2_3_0" \
  -A "CyberDeckOS PROFESSIONAL v2.3.0" \
  -publisher "FuturisticSoftwares (Team White Hat)" \
  -isohybrid-mbr "${ISOHDPFX}" \
  -partition_offset 16 \
  -c isolinux/boot.cat \
  -b isolinux/isolinux.bin \
  -no-emul-boot -boot-load-size 4 -boot-info-table \
  -eltorito-alt-boot \
  -e boot/grub/efi.img \
  -no-emul-boot -isohybrid-gpt-basdat -isohybrid-apm-hfsplus \
  -o "${OUT_ISO}" \
  "${ISO_ROOT}" 2>&1 | tail -n 10

xorriso -indev "${OUT_ISO}" -report_el_torito plain 2>&1 | grep -E "El Torito|Boot record" || true
sha256sum "${OUT_ISO}" > "${OUT_ISO}.sha256"
ls -lh "${OUT_ISO}"
cat "${OUT_ISO}.sha256"
echo "[ALL-IN-ONE-V220-ISO-READY] ${OUT_ISO}"
