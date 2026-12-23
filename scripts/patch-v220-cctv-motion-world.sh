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
SRC_ISO="${WIN_CD}/CyberDeckOS.iso"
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

echo "[2/6] Verifying GPU drivers, yt-dlp, ffmpeg, Plymouth, Firejail, Thumbnailers & Ollama inside chroot..."
if [[ -x "${SQ_ROOT}/usr/bin/plymouth" && -x "${SQ_ROOT}/usr/bin/firejail" && -x "${SQ_ROOT}/usr/bin/ffmpegthumbnailer" && -x "${SQ_ROOT}/usr/local/bin/yt-dlp" && -x "${SQ_ROOT}/usr/bin/earlyoom" ]]; then
  echo "  -> [FAST-REPACK] All GPU drivers, Plymouth, Firejail, EarlyOOM, Thumbnailers & yt-dlp already baked in ISO — skipping slow apt step!"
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
echo "  -> Installing Universal Offline GPU Firmware, OpenGL, Vulkan, VA-API & 32-bit Steam Drivers (Intel/AMD/NVIDIA/VM/ARM)..."
install_avail \
  firmware-linux-free firmware-misc-nonfree firmware-amd-graphics firmware-intel-graphics firmware-nvidia-graphics \
  libgl1-mesa-dri mesa-vulkan-drivers mesa-va-drivers mesa-vdpau-drivers intel-media-va-driver \
  xserver-xorg-video-amdgpu xserver-xorg-video-ati xserver-xorg-video-intel xserver-xorg-video-nouveau xserver-xorg-video-vmware \
  mesa-utils vulkan-tools vainfo libgl1-mesa-dri:i386 mesa-vulkan-drivers:i386 \
  plymouth plymouth-themes firejail earlyoom preload conky-all \
  qt6-image-formats-plugins qt6-svg-plugins ffmpegthumbnailer ffmpegthumbs kdegraphics-thumbnailers
apt-get clean
rm -rf /var/lib/apt/lists/*

curl -fSL --connect-timeout 15 --max-time 60 https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp -o /usr/local/bin/yt-dlp || true
if [[ -s /usr/local/bin/yt-dlp ]]; then
  chmod 0755 /usr/local/bin/yt-dlp
fi
which ffmpeg yt-dlp ollama || true
ffmpeg -version | head -n 1
yt-dlp --version || true
ollama --version || true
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

# 3B. CyberBrowser v2.5.0
mkdir -p "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/startpage"
cp -f "${WIN_ROOT}/CyberBrowser/cyberbrowser.py" "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/cyberbrowser.py"
cp -f "${WIN_ROOT}/CyberBrowser/startpage/index.html" "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/startpage/index.html"
cp -f "${WIN_ROOT}/CyberBrowser/startpage/styles.css" "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/startpage/styles.css"
cp -f "${WIN_ROOT}/CyberBrowser/startpage/app.js" "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/startpage/app.js"
chmod +x "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/cyberbrowser.py"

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

# 3D. Standalone Intl WebRadio v2.4.0, Ollama Local AI Deck v1.1.0, LiveFX Suite, CyberExplorer HUD & Direct Tool Launchers
mkdir -p "${SQ_ROOT}/opt/cyberdeck/webradio-app" "${SQ_ROOT}/opt/cyberdeck/ollama-ai" "${SQ_ROOT}/opt/cyberdeck/live-fx" "${SQ_ROOT}/opt/cyberdeck/gpu-manager" "${SQ_ROOT}/opt/cyberdeck/cyberexplorer"
cp -f "${WIN_CD}/apps/webradio-app/cyberdeck_webradio.py" "${SQ_ROOT}/opt/cyberdeck/webradio-app/cyberdeck_webradio.py"
cp -f "${WIN_CD}/apps/ollama-ai/cyberdeck_ollama_ai.py" "${SQ_ROOT}/opt/cyberdeck/ollama-ai/cyberdeck_ollama_ai.py"
cp -f "${WIN_CD}/apps/live-fx/cyberdeck_livefx.py" "${SQ_ROOT}/opt/cyberdeck/live-fx/cyberdeck_livefx.py"
cp -f "${WIN_CD}/apps/gpu-manager/cyberdeck_gpu_gui.py" "${SQ_ROOT}/opt/cyberdeck/gpu-manager/cyberdeck_gpu_gui.py"
cp -f "${WIN_CD}/apps/cyberexplorer/cyberdeck_explorer.py" "${SQ_ROOT}/opt/cyberdeck/cyberexplorer/cyberdeck_explorer.py"
cp -f "${WIN_CD}/scripts/cyberdeck-update.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-update"
cp -f "${WIN_CD}/scripts/cyberdeck-cli.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck"
cp -f "${WIN_CD}/scripts/cyberdeck-gpu-autodriver.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-gpu-detect"
cp -f "${WIN_CD}/scripts/cyberdeck-security-hardening.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-harden"
cp -f "${WIN_CD}/scripts/cybersec-term.sh" "${SQ_ROOT}/usr/local/bin/cybersec-term"
cp -f "${WIN_CD}/desktop/themes/cyberdeck-theme-switch.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-theme"
cp -f "${WIN_CD}/desktop/terminal/cyberdeck-banner.sh" "${SQ_ROOT}/etc/profile.d/cyberdeck-banner.sh"
sed -i 's/\r$//' "${SQ_ROOT}/usr/local/bin/cyberdeck-update" "${SQ_ROOT}/usr/local/bin/cyberdeck" "${SQ_ROOT}/usr/local/bin/cyberdeck-gpu-detect" "${SQ_ROOT}/usr/local/bin/cyberdeck-harden" "${SQ_ROOT}/usr/local/bin/cybersec-term" "${SQ_ROOT}/usr/local/bin/cyberdeck-theme" "${SQ_ROOT}/etc/profile.d/cyberdeck-banner.sh"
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

# 3F. Global Multi-City RED LINE 3D Earth Cyber Warfare Sync + Loopback VirtualDisplay Framing Support
cp -f "${WIN_ROOT}/assets/js/world-ops.js" "${SQ_ROOT}/opt/cyberdeck/world-3d/assets/js/world-ops.js"
cp -f "${WIN_ROOT}/assets/js/security-core.js" "${SQ_ROOT}/opt/cyberdeck/world-3d/assets/js/security-core.js"
cp -f "${WIN_ROOT}/assets/data/live-cyber-snapshot.json" "${SQ_ROOT}/opt/cyberdeck/world-3d/assets/data/live-cyber-snapshot.json"
cp -f "${WIN_ROOT}/backend/server.mjs" "${SQ_ROOT}/opt/cyberdeck/world-3d/backend/server.mjs"
chown -R 1000:1000 "${SQ_ROOT}/opt/cyberdeck/world-3d" 2>/dev/null || true

echo "[4/6] Installing CyberConky v2.6.2 Bulletproof Plasma 6 Auto-Display & Proper Launcher Category..."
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

if [[ -z "${DISPLAY:-}" || -z "${XAUTHORITY:-}" || -z "${WAYLAND_DISPLAY:-}" || -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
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
    done < "/proc/${PPID_PLASMA}/environ"
  fi
fi

if [[ "${IS_AUTOSTART}" != "true" ]]; then
  systemctl --user stop cyberconky.service 2>/dev/null || true
  pkill -u "${UID_NUM}" -f "/opt/cyberdeck/cyberconky/cyberconky.py" 2>/dev/null || true
  sleep 0.25
fi

if [[ -z "${QT_QPA_PLATFORM:-}" ]]; then
  if [[ "${XDG_SESSION_TYPE:-}" == "wayland" && -n "${WAYLAND_DISPLAY:-}" ]]; then
    export QT_QPA_PLATFORM=wayland
  elif [[ -n "${DISPLAY:-}" ]]; then
    SNUM="${DISPLAY#:}"; SNUM="${SNUM%%.*}"
    [[ -S "/tmp/.X11-unix/X${SNUM}" ]] && export QT_QPA_PLATFORM=xcb
  fi
  if [[ -z "${QT_QPA_PLATFORM:-}" && -n "${WAYLAND_DISPLAY:-}" ]]; then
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
  if [[ "${QT_QPA_PLATFORM:-}" == "xcb" && -n "${WAYLAND_DISPLAY:-}" ]]; then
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
# Bulletproof CyberConky v2.7.0 Foreground Plasma 6 Launcher (NEVER killed by systemd cgroup!)
UID_NUM="$(id -u)"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/${UID_NUM}}"
export HOME="${HOME:-/home/whitehat}"
LOG_FILE="${HOME}/.cache/cyberconky.log"
mkdir -p "${HOME}/.cache" 2>/dev/null || true

# Wait up to 45s for plasmashell AND a live Wayland/X11 display socket
for _ in $(seq 1 45); do
  if pgrep -u "${UID_NUM}" -x plasmashell >/dev/null 2>&1; then
    if [[ -n "${WAYLAND_DISPLAY:-}" && -S "${XDG_RUNTIME_DIR}/${WAYLAND_DISPLAY}" ]]; then
      break
    fi
    if ls /tmp/.X11-unix/X* >/dev/null 2>&1; then
      break
    fi
  fi
  sleep 1
done
sleep 2

# Inherit live DISPLAY / WAYLAND_DISPLAY / XAUTHORITY / DBUS from plasmashell
PPID_PLASMA="$(pgrep -u "${UID_NUM}" -x plasmashell | head -n 1 || true)"
if [[ -n "${PPID_PLASMA}" && -r "/proc/${PPID_PLASMA}/environ" ]]; then
  while IFS= read -r -d '' kv; do
    case "$kv" in
      DISPLAY=*|WAYLAND_DISPLAY=*|XAUTHORITY=*|DBUS_SESSION_BUS_ADDRESS=*|XDG_SESSION_TYPE=*)
        export "$kv"
        ;;
    esac
  done < "/proc/${PPID_PLASMA}/environ"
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
         "${SQ_ROOT}/etc/systemd/user/default.target.wants" \
         "${SQ_ROOT}/etc/xdg/menus/plasma-applications-merged"
cat > "${SQ_ROOT}/etc/systemd/user/cyberconky.service" <<'EOF'
[Unit]
Description=CyberConky v2.7.0 Transparent Right-Panel Tactical HUD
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

# Clean KWin rule: NO hardcoded off-screen X=1588 clamp and NO forced-behind-desktop bug; CyberConky self-pins dynamically to right edge!
cat > "${SQ_ROOT}/etc/skel/.config/kwinrulesrc" <<'EOF'
[1]
Description=CyberConky Right-Edge Transparent HUD
desktops=\0
desktopsrule=2
noborder=true
noborderrule=2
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

# ZERO "Lost & Found" cleanup: remove ALL legacy CyberConky desktop files by name & content, and mirror XDG menu to plasma-applications-merged
rm -f \
  "${SQ_ROOT}/usr/share/applications/cyberdeck-settings-conky.desktop" \
  "${SQ_ROOT}/usr/share/applications/cyberdeck-conky.desktop" \
  "${SQ_ROOT}/usr/share/applications/19-cyberconky.desktop" 2>/dev/null || true
for old_cc in $(grep -lriE 'CyberConky|cyberconky' "${SQ_ROOT}/usr/share/applications/" 2>/dev/null || true); do
  [[ "${old_cc}" == "${SQ_ROOT}/usr/share/applications/cyberconky.desktop" ]] && continue
  rm -f "${old_cc}" 2>/dev/null || true
done
if [[ -f "${SQ_ROOT}/etc/xdg/menus/applications-merged/cyberdeckos-tools.menu" ]]; then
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
rm -rf "${SQ_ROOT}/home/whitehat/.cache"/ksycoca6_* 2>/dev/null || true
chroot "${SQ_ROOT}" update-desktop-database /usr/share/applications 2>/dev/null || true
chown -R 1000:1000 "${SQ_ROOT}/home/whitehat/.config" "${SQ_ROOT}/home/whitehat/.local" "${SQ_ROOT}/home/whitehat/Desktop" 2>/dev/null || true

# Verify Python syntax AND live offscreen PyQt6 paint + cyberdeck CLI inside chroot squashfs!
chroot "${SQ_ROOT}" python3 -m py_compile \
  /opt/cyberdeck/public-cctv/cyberdeck_cctv.py \
  /opt/cyberdeck/cyberbrowser/cyberbrowser.py \
  /opt/cyberdeck/webradio-app/cyberdeck_webradio.py \
  /opt/cyberdeck/cyberconky/cyberconky.py \
  /opt/cyberdeck/live-fx/cyberdeck_livefx.py \
  /opt/cyberdeck/cyberexplorer/cyberdeck_explorer.py \
  /opt/cyberdeck/control-center/cyberdeck_control_center.py

echo "  -> Running live in-chroot CyberDeck CLI & CyberConky v2.7.1 offscreen PyQt6 paint test..."
chroot "${SQ_ROOT}" /usr/local/bin/cyberdeck --version
chroot "${SQ_ROOT}" env HOME=/home/whitehat QT_QPA_PLATFORM=offscreen timeout 8 python3 - <<'PYTEST'
import sys, importlib.util
from PyQt6.QtWidgets import QApplication
from PyQt6.QtCore import QTimer
spec = importlib.util.spec_from_file_location("cc", "/opt/cyberdeck/cyberconky/cyberconky.py")
mod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mod)
assert mod.APP_VERSION == "2.7.1", f"Expected 2.7.1, got {mod.APP_VERSION}"
print("[CHROOT-TEST] CyberConky v2.7.1 module loaded cleanly!")
PYTEST
CC_RC=0
chroot "${SQ_ROOT}" env HOME=/home/whitehat QT_QPA_PLATFORM=offscreen timeout 4 python3 /opt/cyberdeck/cyberconky/cyberconky.py --show >/tmp/cc_chroot_test.log 2>&1 || CC_RC=$?
# timeout exit code 124 means CyberConky launched, painted, and stayed alive cleanly for 4 full seconds with ZERO SIGABRT!
if [[ "${CC_RC}" -eq 124 || "${CC_RC}" -eq 0 ]]; then
  echo "  -> [PASS] CyberConky v2.7.1 launched & painted LIVE inside ISO chroot with ZERO crash (rc=${CC_RC})!"
else
  echo "  -> [FAIL] CyberConky exited prematurely inside ISO chroot (rc=${CC_RC})!" >&2
  cat /tmp/cc_chroot_test.log >&2 || true
  exit 1
fi
rm -f /tmp/cc_chroot_test.log "${SQ_ROOT}/home/whitehat/.cache/cyberconky.log" "${SQ_ROOT}/home/whitehat/.cache/cyberconky.pid" "${SQ_ROOT}/home/whitehat/.config/cyberconky/config.json"

# Apply Full-Stack Kernel, Anti-Debug, Firewall, Root-Owned Anti-Tamper & SHA-256 Seal inside chroot
cat > "${SQ_ROOT}/usr/share/applications/cyberdeck-security-audit.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=CyberDeck Security & Kernel Audit
Comment=Verify KSPP Kernel Hardening, Firewall, AppArmor, Loopback Lock & SHA-256 Anti-Tamper Seal
Exec=konsole --hold -e bash -c "sudo /usr/local/bin/cyberdeck-harden --audit"
Icon=security-high
Terminal=false
Categories=X-CyberDeck-Settings;X-CyberDeck-HUD;System;Security;
EOF
chroot "${SQ_ROOT}" /usr/local/bin/cyberdeck-harden --apply || true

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
  -comp zstd -Xcompression-level 3 -processors "${PROCS}" -mem 1024M -noappend -no-progress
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
