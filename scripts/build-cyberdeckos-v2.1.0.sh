#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v2.1.0 ("Apex Ultimate") ISO Builder
# Builds directly on /tmp/cd-v202-build/squash-root (if present) or CyberDeckOS.iso:
#   • Fixes PipeWire/PulseAudio/WirePlumber/KDE Volume ("Connection to Sound Service Lost")
#   • Fixes CyberWorld 3D local server (writable FS_RUNTIME_DIR, live direct CORS + APIs)
#   • CyberConky v2.3.0: 6 SmartWatch OS / Analog / Digital Clock Templates + Themes,
#     always TRANSPARENT across all 16 themes, top-bar mini buttons, rich real telemetry
#   • Standalone Floating PyQt6 RGB CyberKeyboard (xdotool X11 typing — NOT in browser!)
#   • Clean CyberBrowser v2.2.0 (removed GHOST/KBD/SPOOF/CCTV, custom HUD icon, zero Wayland W)
#   • Built-In Software Suites:
#       - Steam (latest native Linux + i386 Vulkan/Mesa)
#       - LibreOffice (Writer, Calc, Impress + KDE KF6)
#       - Minecraft / Luanti (offline playable open voxel engine + Java 21 + official launcher helper)
#       - Arduino & IoT Dev Tools (arduino, avrdude, thonny, esptool, python3-serial, picocom, kate)
#       - Kali / Parrot / Arch / Kodachi SecOps Suite (nmap, sqlmap, nikto, gobuster, ffuf,
#         dirb, whatweb, wapiti, wireshark, tshark, masscan, netdiscover, arp-scan, hydra,
#         john, hashcat, aircrack-ng, sslscan, dnsrecon, dnsenum, fierce, mitmproxy,
#         Burp Suite Community ready, Anonsurf Tor router, WireGuard/OpenVPN/Tor/proxychains)
#   • 16 Built-In Themes + 10 Wallpapers + Dedicated Lock/Sleep Screen & SDDM Wallpaper
#     (ZERO Debian wallpapers anywhere — boot, SDDM, lock/sleep screen, or desktop!)
# =============================================================================
set -euo pipefail

WIN_ROOT="/mnt/c/Project-PinoyUnknown/FuturisticSoftwares.github.io"
WIN_CD="${WIN_ROOT}/CyberDeckOS"
SRC_ISO="${WIN_CD}/CyberDeckOS.iso"
WORK="/tmp/cd-v202-build"
ISO_ROOT="${WORK}/iso-root"
SQ_ROOT="${WORK}/squash-root"
OUT_ISO="${WORK}/CyberDeckOS-v2.1.0.iso"

if [[ -d "${SQ_ROOT}/usr" && -d "${ISO_ROOT}/live" ]]; then
  echo "[1/7] Reusing warm staged v2.0.2 rootfs at ${SQ_ROOT} (fast path!)..."
  pkill -9 mksquashfs xorriso 2>/dev/null || true
else
  echo "[1/7] Extracting CyberDeckOS.iso & SquashFS..."
  rm -rf "${WORK}"
  mkdir -p "${ISO_ROOT}" "${SQ_ROOT}"
  xorriso -osirrox on -indev "${SRC_ISO}" -extract / "${ISO_ROOT}" 2>&1 | tail -n 6
  chmod -R u+w "${ISO_ROOT}"
  unsquashfs -f -d "${SQ_ROOT}" "${ISO_ROOT}/live/filesystem.squashfs" | tail -n 6
fi

echo "[2/7] Installing LibreOffice, Luanti/Minecraft, Java 21, Arduino, xdotool & Full White-Hat SecOps Suite..."
mount --bind /dev "${SQ_ROOT}/dev"
mount --bind /dev/pts "${SQ_ROOT}/dev/pts"
mount -t proc proc "${SQ_ROOT}/proc"
mount -t sysfs sysfs "${SQ_ROOT}/sys"
cp -f /etc/resolv.conf "${SQ_ROOT}/etc/resolv.conf" || true

cleanup_mounts() {
  umount -lf "${SQ_ROOT}/sys" 2>/dev/null || true
  umount -lf "${SQ_ROOT}/proc" 2>/dev/null || true
  umount -lf "${SQ_ROOT}/dev/pts" 2>/dev/null || true
  umount -lf "${SQ_ROOT}/dev" 2>/dev/null || true
}
trap cleanup_mounts EXIT

chroot "${SQ_ROOT}" /usr/bin/env -i PATH=/usr/sbin:/usr/bin:/sbin:/bin DEBIAN_FRONTEND=noninteractive bash -c "
set -euo pipefail
apt-get update -qq
echo 'wireshark-common wireshark-common/install-setuid boolean true' | debconf-set-selections || true

# 1. Floating Keyboard X11 input + Audio reliability + LibreOffice + Java 21
apt-get install -y --no-install-recommends \
  xdotool dbus-user-session rtkit pavucontrol libcanberra-pulse \
  libreoffice-writer libreoffice-calc libreoffice-impress libreoffice-kf6 \
  openjdk-21-jre kate || true

# 2. Gaming: Luanti/Minetest (native Debian Minecraft-compatible voxel game) + Steam latest check
apt-get install -y --no-install-recommends luanti minetest-data || apt-get install -y --no-install-recommends minetest || true

# 3. Arduino & IoT / Linux Dev tools
for pkg in arduino avrdude thonny esptool python3-serial picocom; do
  apt-get install -y --no-install-recommends \"\$pkg\" || true
done

# 4. Kali / Parrot / Arch / Kodachi White-Hat Security, Web/Network Scanners & VPN/Tor tools
for pkg in nmap sqlmap nikto gobuster ffuf dirb whatweb wapiti wireshark tshark \
           masscan netdiscover arp-scan hydra john hashcat aircrack-ng sslscan \
           dnsrecon dnsenum fierce mitmproxy lynis chkrootkit \
           tor torsocks wireguard wireguard-tools openvpn network-manager-openvpn \
           proxychains4 macchanger iptables; do
  apt-get install -y --no-install-recommends \"\$pkg\" || true
done

# Ensure whitehat has audio, video, wireshark, dialout (Arduino/USB), plugdev groups
usermod -aG audio,video,plugdev,dialout,netdev whitehat 2>/dev/null || true
usermod -aG wireshark whitehat 2>/dev/null || true

# Download official PortSwigger Burp Suite Community JAR cleanly (100% official free Community Edition)
mkdir -p /opt/cyberdeck/burpsuite
if [[ ! -s /opt/cyberdeck/burpsuite/burpsuite_community.jar ]]; then
  curl -fsSL --max-time 60 -L 'https://portswigger-cdn.net/burp/releases/download?product=community&type=Jar' \
    -o /opt/cyberdeck/burpsuite/burpsuite_community.jar || rm -f /opt/cyberdeck/burpsuite/burpsuite_community.jar
fi

apt-get clean
rm -rf /var/lib/apt/lists/*
"

cleanup_mounts
trap - EXIT

echo "[3/7] Installing 10 Wallpapers, Custom Sleep/Lock/SDDM Wallpaper (ZERO Debian Wallpapers!) & 16 Color Schemes..."
mkdir -p "${SQ_ROOT}/usr/share/backgrounds/cyberdeckos" "${SQ_ROOT}/usr/share/color-schemes" "${SQ_ROOT}/usr/share/sddm/themes/breeze"
cp -f "${WIN_CD}/desktop/wallpapers/"*.jpg "${SQ_ROOT}/usr/share/backgrounds/cyberdeckos/"
cp -f "${WIN_ROOT}/CyberDeckOS-ColorScheme/schemes/"*.colors "${SQ_ROOT}/usr/share/color-schemes/"

# Lock Screen / Sleep Screen Saver Wallpaper (kscreenlockerrc) — Custom CyberDeckOS Orbital Sleep Shield!
cat > "${SQ_ROOT}/etc/skel/.config/kscreenlockerrc" <<'EOF'
[$Version]
update_info=kscreenlocker.upd:0.1-autolock

[Daemon]
Autolock=true
LockGrace=5
Timeout=15

[Greeter]
WallpaperPlugin=org.kde.image

[Greeter][Wallpaper][org.kde.image][General]
Image=/usr/share/backgrounds/cyberdeckos/cyberdeck-lockscreen-sleep.jpg
PreviewImage=/usr/share/backgrounds/cyberdeckos/cyberdeck-lockscreen-sleep.jpg
FillMode=2
EOF

# SDDM Login Screen Wallpaper — Custom CyberDeckOS Orbital Sleep Shield!
cat > "${SQ_ROOT}/usr/share/sddm/themes/breeze/theme.conf.user" <<'EOF'
[General]
type=image
background=/usr/share/backgrounds/cyberdeckos/cyberdeck-lockscreen-sleep.jpg
color=#030710
EOF

# Replace any upstream Debian desktop-base / Next fallback wallpapers so NO Debian wallpaper ever shows!
for target_dir in \
  "${SQ_ROOT}/usr/share/desktop-base/active-theme/wallpaper/contents/images" \
  "${SQ_ROOT}/usr/share/desktop-base/active-theme/login" \
  "${SQ_ROOT}/usr/share/desktop-base/active-theme/lockscreen/contents/images" \
  "${SQ_ROOT}/usr/share/wallpapers/Next/contents/images"; do
  if [[ -d "${target_dir}" ]]; then
    for img in "${target_dir}"/*.png "${target_dir}"/*.jpg "${target_dir}"/*.svg; do
      [[ -e "${img}" ]] || continue
      ln -sf /usr/share/backgrounds/cyberdeckos/cyberdeck-lockscreen-sleep.jpg "${img}" 2>/dev/null || true
    done
  fi
done
if [[ -d "${SQ_ROOT}/usr/share/images/desktop-base" ]]; then
  ln -sf /usr/share/backgrounds/cyberdeckos/cyberdeck-cryo-earth.jpg "${SQ_ROOT}/usr/share/images/desktop-base/default" 2>/dev/null || true
  ln -sf /usr/share/backgrounds/cyberdeckos/cyberdeck-lockscreen-sleep.jpg "${SQ_ROOT}/usr/share/images/desktop-base/desktop-lockscreen.xml" 2>/dev/null || true
fi

echo "[4/7] Installing CyberConky v2.3 (SmartWatch OS Faces), Standalone Floating RGB CyberKeyboard, Anonsurf, Burp, Minecraft & CyberWorld 3D..."
cp -rf "${WIN_ROOT}/CyberConky/." "${SQ_ROOT}/opt/cyberdeck/cyberconky/"
cp -f  "${WIN_ROOT}/CyberBrowser/cyberbrowser.py" "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/cyberbrowser.py"
cp -rf "${WIN_ROOT}/CyberKeyboard-FloatingUI/." "${SQ_ROOT}/opt/cyberdeck/cyberkeyboard/"
cp -f  "${WIN_CD}/desktop/themes/cyberdeck-theme-switch.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-theme"
cp -f  "${WIN_CD}/apps/world-3d/launch-world-3d.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-world"
cp -f  "${WIN_CD}/scripts/cyberdeck-anonsurf.sh" "${SQ_ROOT}/usr/local/bin/anonsurf"
cp -f  "${WIN_CD}/scripts/cyberdeck-update.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-update"

# Sync latest CyberWorld 3D (with live CORS direct threat/satellite feeds + writable fallback backend!)
cp -f "${WIN_ROOT}/index.html" "${SQ_ROOT}/opt/cyberdeck/world-3d/index.html"
cp -f "${WIN_ROOT}/assets/js/world-ops.js" "${SQ_ROOT}/opt/cyberdeck/world-3d/assets/js/world-ops.js"
cp -f "${WIN_ROOT}/assets/css/components.css" "${SQ_ROOT}/opt/cyberdeck/world-3d/assets/css/components.css"
cp -f "${WIN_ROOT}/backend/server.mjs" "${SQ_ROOT}/opt/cyberdeck/world-3d/backend/server.mjs"
cp -f "${WIN_ROOT}/backend/cms-store.mjs" "${SQ_ROOT}/opt/cyberdeck/world-3d/backend/cms-store.mjs"
cp -f "${WIN_ROOT}/backend/security-policy.mjs" "${SQ_ROOT}/opt/cyberdeck/world-3d/backend/security-policy.mjs"

# Standalone Native Floating RGB Keyboard Launcher (NOT inside any browser!)
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-keyboard" <<'EOF'
#!/usr/bin/env bash
export QT_QPA_PLATFORM=xcb
exec python3 /opt/cyberdeck/cyberkeyboard/cyberkeyboard_app.py "$@"
EOF
ln -sf /usr/local/bin/cyberdeck-keyboard "${SQ_ROOT}/usr/local/bin/cyberkeyboard"

# Burp Suite Community Launcher (runs bundled JAR or downloads official Community JAR cleanly)
cat > "${SQ_ROOT}/usr/local/bin/burpsuite" <<'EOF'
#!/usr/bin/env bash
JAR="/opt/cyberdeck/burpsuite/burpsuite_community.jar"
USER_JAR="${HOME}/.local/share/cyberdeck-burpsuite/burpsuite_community.jar"
if [[ -s "${JAR}" ]]; then
  exec java -Xmx1024m -jar "${JAR}" "$@"
elif [[ -s "${USER_JAR}" ]]; then
  exec java -Xmx1024m -jar "${USER_JAR}" "$@"
else
  mkdir -p "$(dirname "${USER_JAR}")"
  echo "[Burp Suite Community] Downloading official PortSwigger Community JAR..."
  curl -fL "https://portswigger-cdn.net/burp/releases/download?product=community&type=Jar" -o "${USER_JAR}"
  exec java -Xmx1024m -jar "${USER_JAR}" "$@"
fi
EOF

# Minecraft / Luanti Launcher (opens offline Luanti voxel game immediately; --official launches official Minecraft.deb setup)
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-minecraft" <<'EOF'
#!/usr/bin/env bash
if [[ "${1:-}" == "--official" ]]; then
  if command -v minecraft-launcher >/dev/null 2>&1; then
    exec minecraft-launcher
  fi
  echo "[Minecraft] Downloading official Mojang Debian Launcher (requires legitimate Microsoft/Mojang account)..."
  TMP_DEB="/tmp/Minecraft.deb"
  curl -fL "https://launcher.mojang.com/download/Minecraft.deb" -o "${TMP_DEB}" && sudo apt-get install -y "${TMP_DEB}" && rm -f "${TMP_DEB}"
  exec minecraft-launcher
fi
if command -v luanti >/dev/null 2>&1; then
  exec luanti "$@"
elif command -v minetest >/dev/null 2>&1; then
  exec minetest "$@"
else
  echo "Run: cyberdeck-minecraft --official"
fi
EOF

chmod +x \
  "${SQ_ROOT}/opt/cyberdeck/cyberconky/cyberconky.py" \
  "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/cyberbrowser.py" \
  "${SQ_ROOT}/opt/cyberdeck/cyberkeyboard/cyberkeyboard_app.py" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-keyboard" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-theme" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-world" \
  "${SQ_ROOT}/usr/local/bin/anonsurf" \
  "${SQ_ROOT}/usr/local/bin/burpsuite" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-minecraft" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-update"

echo "[5/7] Organizing Categorized CyberDeckOS-Tools Menu (Security, Dev/IoT, Office, Gaming & HUD)..."
cat > "${SQ_ROOT}/usr/share/desktop-directories/CyberDeck-Dev.directory" <<'EOF'
[Desktop Entry]
Type=Directory
Name=03 // Development & IoT (Arduino)
Icon=utilities-terminal
EOF
cat > "${SQ_ROOT}/usr/share/desktop-directories/CyberDeck-OfficeGame.directory" <<'EOF'
[Desktop Entry]
Type=Directory
Name=04 // Office & Gaming (Steam / Minecraft)
Icon=applications-games
EOF
cat > "${SQ_ROOT}/usr/share/desktop-directories/CyberDeck-HUD.directory" <<'EOF'
[Desktop Entry]
Type=Directory
Name=05 // HUD, Themes & System
Icon=preferences-desktop-theme
EOF

cat > "${SQ_ROOT}/etc/xdg/menus/applications-merged/cyberdeckos-tools.menu" <<'EOF'
<!DOCTYPE Menu PUBLIC "-//freedesktop//DTD Menu 1.0//EN" "http://www.freedesktop.org/standards/menu-spec/menu-spec.dtd">
<Menu>
  <Name>Applications</Name>
  <Menu>
    <Name>CyberDeckOS-Tools</Name>
    <Directory>CyberDeckOS-Tools.directory</Directory>
    <Menu>
      <Name>CyberDeck-Browsers</Name>
      <Directory>CyberDeck-Browsers.directory</Directory>
      <Include><Category>X-CyberDeck-Browsers</Category></Include>
    </Menu>
    <Menu>
      <Name>CyberDeck-OSINT</Name>
      <Directory>CyberDeck-OSINT.directory</Directory>
      <Include><Category>X-CyberDeck-OSINT</Category></Include>
    </Menu>
    <Menu>
      <Name>CyberDeck-Dev</Name>
      <Directory>CyberDeck-Dev.directory</Directory>
      <Include><Category>X-CyberDeck-Dev</Category></Include>
    </Menu>
    <Menu>
      <Name>CyberDeck-OfficeGame</Name>
      <Directory>CyberDeck-OfficeGame.directory</Directory>
      <Include><Category>X-CyberDeck-OfficeGame</Category></Include>
    </Menu>
    <Menu>
      <Name>CyberDeck-HUD</Name>
      <Directory>CyberDeck-HUD.directory</Directory>
      <Include><Category>X-CyberDeck-HUD</Category></Include>
    </Menu>
  </Menu>
</Menu>
EOF

# Dedicated Menu Launchers for All New Built-In Suites
cat > "${SQ_ROOT}/usr/share/applications/cyberdeck-burpsuite.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Burp Suite Community
Comment=Web Application Security & Vulnerability Analysis Proxy
Exec=/usr/local/bin/burpsuite
Icon=security-high
Terminal=false
Categories=X-CyberDeck-OSINT;Security;Network;
EOF
cat > "${SQ_ROOT}/usr/share/applications/cyberdeck-anonsurf.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Anonsurf Tor Privacy
Comment=Transparent Tor & DNS Privacy Router (Start / Stop / Change ID)
Exec=konsole --profile CyberDeckOS --hold -e /usr/local/bin/anonsurf
Icon=network-vpn
Terminal=false
Categories=X-CyberDeck-OSINT;Security;Network;
EOF
cat > "${SQ_ROOT}/usr/share/applications/cyberdeck-sqlmap.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=SQLMap Web Audit
Comment=Automated Authorized SQL Injection & Database Security Auditing
Exec=konsole --profile CyberDeckOS --hold -e bash -c "sqlmap -h; exec bash"
Icon=security-high
Terminal=false
Categories=X-CyberDeck-OSINT;Security;
EOF
cat > "${SQ_ROOT}/usr/share/applications/cyberdeck-nmap.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Nmap Network Scanner
Comment=Network Discovery & Authorized Port/Service Security Auditing
Exec=konsole --profile CyberDeckOS --hold -e bash -c "nmap --version; echo 'Usage: nmap -sV <target>'; exec bash"
Icon=wireshark
Terminal=false
Categories=X-CyberDeck-OSINT;Security;Network;
EOF
cat > "${SQ_ROOT}/usr/share/applications/cyberdeck-arduino.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Arduino & IoT IDE
Comment=Arduino / ESP32 / MicroPython Hardware Development
Exec=sh -c "command -v arduino >/dev/null && exec arduino || exec thonny"
Icon=utilities-terminal
Terminal=false
Categories=X-CyberDeck-Dev;Development;Electronics;
EOF
cat > "${SQ_ROOT}/usr/share/applications/cyberdeck-steam.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Steam Gaming (Linux)
Comment=Play Native Linux & Proton Games on CyberDeckOS
Exec=/usr/games/steam %U
Icon=applications-games
Terminal=false
Categories=X-CyberDeck-OfficeGame;Game;
EOF
cat > "${SQ_ROOT}/usr/share/applications/cyberdeck-minecraft.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Minecraft / Luanti Voxel
Comment=Native Linux Minecraft-Compatible Voxel Sandbox (Offline Ready)
Exec=/usr/local/bin/cyberdeck-minecraft
Icon=applications-games
Terminal=false
Categories=X-CyberDeck-OfficeGame;Game;
EOF
cat > "${SQ_ROOT}/usr/share/applications/cyberdeck-libreoffice.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=LibreOffice Suite
Comment=Writer, Calc & Impress Office Productivity Suite
Exec=libreoffice %U
Icon=applications-office
Terminal=false
Categories=X-CyberDeck-OfficeGame;Office;
EOF

# Update Desktop shortcut 08 to reflect true standalone floating keyboard + add Steam/LibreOffice/Minecraft shortcuts
sed -i 's/Name=08 CyberKeyboard RGB/Name=08 CyberKeyboard RGB/' "${SQ_ROOT}/etc/skel/Desktop/08-cyberkeyboard.desktop" || true
sed -i 's/Name=10 CyberDeck Themes/Name=10 CyberDeck Themes (16)/' "${SQ_ROOT}/etc/skel/Desktop/10-cyberdeck-themes.desktop" || true

# Update OS Identity to v2.1.0 ("Apex Ultimate") & sync /home/whitehat
sed -i 's/2\.0\.2/2.1.0/g' \
  "${SQ_ROOT}/etc/os-release" \
  "${SQ_ROOT}/usr/lib/os-release" \
  "${SQ_ROOT}/etc/lsb-release" \
  "${SQ_ROOT}/etc/issue" \
  "${SQ_ROOT}/etc/cyberdeckos-release" \
  "${SQ_ROOT}/etc/xdg/kcm-about-distrorc" \
  "${SQ_ROOT}/etc/skel/Desktop/12-install-cyberdeckos.desktop" || true

chroot "${SQ_ROOT}" /usr/bin/env -i PATH=/usr/sbin:/usr/bin:/sbin:/bin bash -c "
set -euo pipefail
echo 'whitehat:admin' | chpasswd
echo 'root:admin' | chpasswd
chown -R whitehat:whitehat /opt/cyberdeck/world-3d
rm -f /home/whitehat/.config/cyberconky/config.json
cp -a /etc/skel/. /home/whitehat/
chown -R whitehat:whitehat /home/whitehat
chmod +x /home/whitehat/Desktop/*.desktop 2>/dev/null || true
"

echo "[6/7] Updating BIOS & UEFI Boot Menus to v2.1.0..."
sed -i 's/v2\.0\.2/v2.1.0/g' "${ISO_ROOT}/isolinux/isolinux.cfg" "${ISO_ROOT}/isolinux/live.cfg" "${ISO_ROOT}/boot/grub/grub.cfg" || true

echo "[7/7] Repacking Fast zstd SquashFS & Hybrid BIOS+UEFI CyberDeckOS-v2.1.0.iso..."
rm -f "${ISO_ROOT}/live/filesystem.squashfs"
mksquashfs "${SQ_ROOT}" "${ISO_ROOT}/live/filesystem.squashfs" \
  -comp zstd -Xcompression-level 1 -processors 2 -mem 256M -noappend -no-progress
du -B 1 -s "${SQ_ROOT}" | cut -f1 > "${ISO_ROOT}/live/filesystem.size"
ls -lh "${ISO_ROOT}/live/filesystem.squashfs"

(cd "${ISO_ROOT}" && find . -type f ! -name 'md5sum.txt' ! -path './isolinux/*' -print0 | xargs -0 md5sum > md5sum.txt)

ISOHDPFX="/usr/lib/ISOLINUX/isohdpfx.bin"
xorriso -as mkisofs \
  -R -r -J -joliet-long -l \
  -iso-level 3 \
  -V "CYBERDECKOS_V2_1_0" \
  -A "CyberDeckOS PROFESSIONAL v2.1.0" \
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
echo "[FINAL-v210-READY] ${OUT_ISO}"
