#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v2.0.0 — Full Apex Upgrade ISO Builder
# Features:
#   • Auto 1920x1080 (16:9) Full HD Display Fix + Auto Hardware Drivers & PipeWire Audio
#   • Built-In Chromium (w/ WebRadio Chrome Extension policy) + Steam Linux Gaming
#   • Built-In CyberCloud9 (Linux PyQt6 + NetworkX), CyberConky v2.0 (Collapsible Right
#     Drawer + Analog/Digital Clock + Crypto/Forex + Mesh/GPS + Floating WebRadio),
#     CyberDeck-PUBLIC-CCTV, CyberBrowser v2.1 (Bing default + Partner Rewards + Update),
#     VirtualDisplay, Standalone CyberKeyboard RGB, CyberWorld 3D (login admin <user>)
#   • CyberDeckOS-PlasmaStyle + 8 Color Schemes + Animated QML SplashScreen + Locked
#     38-Icon CyberDeck-HUD (custom Kickoff logo!) + 8-Frame Animated CyberDeck-Cursor
#   • Dedicated CyberDeckOS-Tools Categorized Application Menu & Left-Sorted Desktop Grid
#   • Zero Visible Upstream Distro Branding • Default Login: whitehat / admin (+ Auto-Login)
# =============================================================================
set -euo pipefail

WIN_ROOT="/mnt/c/Project-PinoyUnknown/FuturisticSoftwares.github.io"
WIN_CD="${WIN_ROOT}/CyberDeckOS"
SRC_ISO="${WIN_CD}/CyberDeckOS.iso"
WORK="/tmp/cd-v200-build"
ISO_ROOT="${WORK}/iso-root"
SQ_ROOT="${WORK}/squash-root"
OUT_ISO="${WORK}/CyberDeckOS-v2.0.0.iso"

if [[ ! -f "${SRC_ISO}" ]]; then
  SRC_ISO="${WIN_CD}/versions/v1.0.0/CyberDeckOS-v1.0.0.iso"
fi

echo "[1/8] Extracting current CyberDeckOS ISO & SquashFS..."
rm -rf "${WORK}"
mkdir -p "${ISO_ROOT}" "${SQ_ROOT}"
xorriso -osirrox on -indev "${SRC_ISO}" -extract / "${ISO_ROOT}" 2>&1 | tail -n 6
chmod -R u+w "${ISO_ROOT}"
unsquashfs -f -d "${SQ_ROOT}" "${ISO_ROOT}/live/filesystem.squashfs" | tail -n 6

echo "[2/8] Installing Chromium, Steam (i386 multiarch), PipeWire ALSA Audio, Drivers & NetworkX inside chroot..."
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

cat > "${SQ_ROOT}/etc/apt/sources.list" <<'EOF'
deb http://deb.debian.org/debian/ trixie main contrib non-free non-free-firmware
deb http://deb.debian.org/debian/ trixie-updates main contrib non-free non-free-firmware
deb http://security.debian.org/debian-security trixie-security main contrib non-free non-free-firmware
EOF

chroot "${SQ_ROOT}" /usr/bin/env -i PATH=/usr/sbin:/usr/bin:/sbin:/bin DEBIAN_FRONTEND=noninteractive bash -c "
set -euo pipefail
dpkg --add-architecture i386 || true
apt-get update -qq
# Core hardware drivers, audio, Chromium browser, CyberCloud9 NetworkX & Vulkan/Mesa
apt-get install -y --no-install-recommends \
  chromium pciutils usbutils alsa-utils pipewire-alsa x11-xserver-utils \
  python3-networkx mesa-vulkan-drivers libgl1-mesa-dri firmware-linux-free || true
# Steam Linux gaming package (pre-accept non-free license cleanly; keep graceful if mirror throttles)
echo 'steam steam/question select I AGREE' | debconf-set-selections || true
echo 'steam steam/license note ' | debconf-set-selections || true
apt-get install -y --no-install-recommends steam-installer libgl1-mesa-dri:i386 mesa-vulkan-drivers:i386 || true
apt-get clean
rm -rf /var/lib/apt/lists/*
"

cleanup_mounts
trap - EXIT

echo "[3/8] Upgrading OS Identity to CyberDeckOS PROFESSIONAL v2.0.0 (Zero Upstream Branding)..."
cat > "${SQ_ROOT}/etc/os-release" <<'EOF'
PRETTY_NAME="CyberDeckOS PROFESSIONAL v2.0.0"
NAME="CyberDeckOS"
VERSION_ID="2.0.0"
VERSION="2.0.0 (Apex)"
VERSION_CODENAME=apex
ID=cyberdeckos
HOME_URL="https://futuristicsoftwares.github.io/cyberdeckos.html"
SUPPORT_URL="https://github.com/FuturisticSoftwares/CyberDeckOS"
BUG_REPORT_URL="https://github.com/FuturisticSoftwares/CyberDeckOS/issues"
ANSI_COLOR="1;36"
LOGO=start-here-kde
EOF
cp -f "${SQ_ROOT}/etc/os-release" "${SQ_ROOT}/usr/lib/os-release"
cat > "${SQ_ROOT}/etc/lsb-release" <<'EOF'
DISTRIB_ID=CyberDeckOS
DISTRIB_RELEASE=2.0.0
DISTRIB_CODENAME=apex
DISTRIB_DESCRIPTION="CyberDeckOS PROFESSIONAL v2.0.0"
EOF
printf "CyberDeckOS PROFESSIONAL v2.0.0 // FuturisticSoftwares (Team White Hat) \\n \\l\n" > "${SQ_ROOT}/etc/issue"
printf "CYBERDECKOS_VERSION=2.0.0\nCYBERDECKOS_PROFILE=apex-full\n" > "${SQ_ROOT}/etc/cyberdeckos-release"
cat > "${SQ_ROOT}/etc/xdg/kcm-about-distrorc" <<'EOF'
[General]
LogoPath=/usr/share/icons/CyberDeck-HUD/scalable/apps/start-here-kde.svg
Website=https://futuristicsoftwares.github.io/cyberdeckos.html
Variant=PROFESSIONAL v2.0.0
UseOSReleaseVersion=true
EOF

echo "[4/8] Installing PlasmaStyle, 8 Color Schemes, Animated SplashScreen, 38 HUD Icons & Animated Cursor..."
mkdir -p \
  "${SQ_ROOT}/usr/share/plasma/desktoptheme/CyberDeckOS-PlasmaStyle" \
  "${SQ_ROOT}/usr/share/color-schemes" \
  "${SQ_ROOT}/usr/share/plasma/look-and-feel/org.futuristicsoftwares.cyberdeckos.splash" \
  "${SQ_ROOT}/usr/share/icons/CyberDeck-HUD" \
  "${SQ_ROOT}/usr/share/icons/CyberDeck-Cursor" \
  "${SQ_ROOT}/usr/share/backgrounds/cyberdeckos/hud-overlays" \
  "${SQ_ROOT}/etc/chromium/policies/managed"

cp -rf "${WIN_ROOT}/CyberDeckOS-PlasmaStyle/." "${SQ_ROOT}/usr/share/plasma/desktoptheme/CyberDeckOS-PlasmaStyle/"
cp -f  "${WIN_ROOT}/CyberDeckOS-ColorScheme/schemes/"*.colors "${SQ_ROOT}/usr/share/color-schemes/"
cp -rf "${WIN_ROOT}/CyberDeckOS-SplashScreen/." "${SQ_ROOT}/usr/share/plasma/look-and-feel/org.futuristicsoftwares.cyberdeckos.splash/"
cp -rf "${WIN_CD}/desktop/icons/CyberDeck-HUD/." "${SQ_ROOT}/usr/share/icons/CyberDeck-HUD/"
cp -rf "${WIN_CD}/desktop/cursors/CyberDeck-Cursor/." "${SQ_ROOT}/usr/share/icons/CyberDeck-Cursor/"
cp -f  "${WIN_CD}/desktop/wallpapers/"*.jpg "${SQ_ROOT}/usr/share/backgrounds/cyberdeckos/"
cp -f  "${WIN_CD}/desktop/hud-overlays/"*.svg "${SQ_ROOT}/usr/share/backgrounds/cyberdeckos/hud-overlays/" 2>/dev/null || true

# Configure Chromium managed policy: Bing search, WebRadio extension & privacy hardening (TOS compliant)
cat > "${SQ_ROOT}/etc/chromium/policies/managed/cyberdeckos-chromium.json" <<'EOF'
{
  "HomepageLocation": "https://futuristicsoftwares.github.io/cyberdeckos.html",
  "DefaultSearchProviderEnabled": true,
  "DefaultSearchProviderName": "Bing",
  "DefaultSearchProviderSearchURL": "https://www.bing.com/search?q={searchTerms}",
  "ExtensionInstallForcelist": [
    "dbadbhphncfamclldknfcphldadobdba;https://clients2.google.com/service/update2/crx"
  ],
  "DnsOverHttpsMode": "automatic",
  "MetricsReportingEnabled": false,
  "PasswordManagerEnabled": false
}
EOF

echo "[5/8] Installing CyberConky v2.0, CyberBrowser v2.1, CyberCloud9, Public-CCTV, VirtualDisplay, CyberKeyboard & CyberWorld..."
mkdir -p \
  "${SQ_ROOT}/opt/cyberdeck/cyberconky" \
  "${SQ_ROOT}/opt/cyberdeck/cyberbrowser" \
  "${SQ_ROOT}/opt/cyberdeck/cybercloud9" \
  "${SQ_ROOT}/opt/cyberdeck/public-cctv" \
  "${SQ_ROOT}/opt/cyberdeck/virtual-display" \
  "${SQ_ROOT}/opt/cyberdeck/cyberkeyboard" \
  "${SQ_ROOT}/opt/cyberdeck/world-3d"

cp -rf "${WIN_ROOT}/CyberConky/." "${SQ_ROOT}/opt/cyberdeck/cyberconky/"
cp -f  "${WIN_CD}/apps/cyberbrowser/cyberbrowser.py" "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/cyberbrowser.py"
cp -rf "${WIN_CD}/apps/cyberbrowser/startpage" "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/"
cp -rf "${WIN_ROOT}/CyberDeck-PUBLIC-CCTV/." "${SQ_ROOT}/opt/cyberdeck/public-cctv/"
cp -rf "${WIN_ROOT}/VirtualDisplay/." "${SQ_ROOT}/opt/cyberdeck/virtual-display/"
cp -rf "${WIN_ROOT}/CyberKeyboard-FloatingUI/." "${SQ_ROOT}/opt/cyberdeck/cyberkeyboard/"
cp -f  "${WIN_CD}/apps/world-3d/bundle/assets/js/source-guard.js" "${SQ_ROOT}/opt/cyberdeck/world-3d/assets/js/source-guard.js"
cp -f  "${WIN_CD}/apps/world-3d/bundle/assets/js/hud-shell.js" "${SQ_ROOT}/opt/cyberdeck/world-3d/assets/js/hud-shell.js"
cp -f  "${WIN_CD}/apps/world-3d/launch-world-3d.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-world"
cp -f  "${WIN_CD}/desktop/themes/cyberdeck-theme-switch.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-theme"
cp -f  "${WIN_CD}/scripts/cyberdeck-update.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-update"

# Copy CyberCloud9 cleanly (strictly excluding OldVersion & __pycache__)
rm -rf "${SQ_ROOT}/opt/cyberdeck/cybercloud9/"*
(cd "${WIN_ROOT}/CyberCloud9/CyberCloud9" && tar --exclude='./OldVersion' --exclude='./__pycache__' --exclude='./*/__pycache__' -cf - .) | tar -xf - -C "${SQ_ROOT}/opt/cyberdeck/cybercloud9/"

# Executable CLI Launchers
cat > "${SQ_ROOT}/usr/local/bin/cyberconky" <<'EOF'
#!/usr/bin/env bash
export QTWEBENGINE_CHROMIUM_FLAGS="--no-sandbox --disable-background-networking"
exec python3 /opt/cyberdeck/cyberconky/cyberconky.py "$@"
EOF
cat > "${SQ_ROOT}/usr/local/bin/cybercloud9" <<'EOF'
#!/usr/bin/env bash
cd /opt/cyberdeck/cybercloud9
exec python3 /opt/cyberdeck/cybercloud9/main.py "$@"
EOF
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-cctv" <<'EOF'
#!/usr/bin/env bash
export QTWEBENGINE_CHROMIUM_FLAGS="--no-sandbox --disable-background-networking"
exec python3 /opt/cyberdeck/public-cctv/cyberdeck_cctv.py "$@"
EOF

# Auto 1920x1080 (16:9) Full HD Display Fix + Auto Hardware Drivers & Unmuted PipeWire/ALSA Audio!
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-auto-init" <<'EOF'
#!/usr/bin/env bash
# 1. Auto-fix display resolution to 1920x1080 (16:9) on VirtualBox / HDMI / DP / eDP
if command -v xrandr >/dev/null 2>&1 && [[ -n "${DISPLAY:-}" ]]; then
  OUT="$(xrandr --query 2>/dev/null | awk '/ connected/{print $1; exit}')"
  if [[ -n "${OUT}" ]]; then
    if ! xrandr --query 2>/dev/null | grep -q "1920x1080"; then
      MODELINE="$(cvt 1920 1080 60 2>/dev/null | awk '/Modeline/{$1=""; print}' | sed 's/^ //')"
      MODE_NAME="$(echo "${MODELINE}" | awk '{print $1}' | tr -d '"')"
      [[ -n "${MODE_NAME}" ]] && xrandr --newmode ${MODELINE} 2>/dev/null || true
      [[ -n "${MODE_NAME}" ]] && xrandr --addmode "${OUT}" "${MODE_NAME}" 2>/dev/null || true
      xrandr --output "${OUT}" --mode "${MODE_NAME:-1920x1080}" 2>/dev/null || true
    else
      xrandr --output "${OUT}" --mode 1920x1080 2>/dev/null || true
    fi
  fi
fi

# 2. Auto-detect & unmute PipeWire / PulseAudio / ALSA audio devices
systemctl --user start pipewire pipewire-pulse wireplumber 2>/dev/null || true
sleep 1
command -v wpctl >/dev/null 2>&1 && wpctl set-mute @DEFAULT_AUDIO_SINK@ 0 2>/dev/null || true
command -v wpctl >/dev/null 2>&1 && wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.85 2>/dev/null || true
command -v amixer >/dev/null 2>&1 && amixer -q sset Master unmute 85% 2>/dev/null || true
command -v amixer >/dev/null 2>&1 && amixer -q sset PCM unmute 85% 2>/dev/null || true

# 3. Apply CyberDeckOS PlasmaStyle, ColorScheme, 4K Wallpaper, Locked HUD Icons & Animated Cursor once
FLAG="${HOME}/.config/.cyberdeck-v200-applied"
if [[ ! -f "${FLAG}" ]]; then
  sleep 2
  command -v plasma-apply-desktoptheme >/dev/null 2>&1 && plasma-apply-desktoptheme CyberDeckOS-PlasmaStyle || true
  command -v plasma-apply-colorscheme >/dev/null 2>&1 && plasma-apply-colorscheme CyberDeckCryoCyan || true
  command -v plasma-apply-wallpaperimage >/dev/null 2>&1 && plasma-apply-wallpaperimage /usr/share/backgrounds/cyberdeckos/cyberdeck-cryo-earth.jpg || true
  command -v plasma-apply-cursortheme >/dev/null 2>&1 && plasma-apply-cursortheme CyberDeck-Cursor || true
  command -v kwriteconfig6 >/dev/null 2>&1 && kwriteconfig6 --file kdeglobals --group Icons --key Theme CyberDeck-HUD || true
  mkdir -p "${HOME}/.config"
  touch "${FLAG}"
fi
EOF

chmod +x \
  "${SQ_ROOT}/usr/local/bin/cyberconky" \
  "${SQ_ROOT}/usr/local/bin/cybercloud9" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-cctv" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-world" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-theme" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-update" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-auto-init" \
  "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/cyberbrowser.py"

echo "[6/8] Creating Dedicated 'CyberDeckOS-Tools' Categorized Menu, Animated Splash, Autostart & Left-Sorted Icons..."
# X11 default 1920x1080 preferred hint
mkdir -p "${SQ_ROOT}/etc/X11/xorg.conf.d"
cat > "${SQ_ROOT}/etc/X11/xorg.conf.d/10-cyberdeck-1080p.conf" <<'EOF'
Section "Screen"
    Identifier "CyberDeckScreen"
    DefaultDepth 24
    SubSection "Display"
        Depth 24
        Modes "1920x1080" "1600x900" "1366x768" "1280x720"
    EndSubSection
EndSection
EOF

# Animated SplashScreen & Plasma defaults in /etc/skel/.config
cat > "${SQ_ROOT}/etc/skel/.config/ksplashrc" <<'EOF'
[KSplash]
Engine=KSplashQML
Theme=org.futuristicsoftwares.cyberdeckos.splash
EOF

cat > "${SQ_ROOT}/etc/skel/.config/plasmarc" <<'EOF'
[Theme]
name=CyberDeckOS-PlasmaStyle
EOF

cat > "${SQ_ROOT}/etc/skel/.config/kdeglobals" <<'EOF'
[General]
ColorScheme=CyberDeckCryoCyan
font=Noto Sans,10,-1,5,50,0,0,0,0,0
fixed=JetBrains Mono,10,-1,5,50,0,0,0,0,0

[Icons]
Theme=CyberDeck-HUD

[KDE]
AnimationDurationFactor=0.5
SingleClick=false
EOF

# Autostart: 1080p + Audio + CyberConky v2.0 Collapsible Right-Side HUD (replace static conky autostart)
rm -f "${SQ_ROOT}/etc/skel/.config/autostart/cyberdeck-conky.desktop" "${SQ_ROOT}/etc/skel/.config/autostart/cyberdeck-firstboot.desktop"
cat > "${SQ_ROOT}/etc/skel/.config/autostart/cyberdeck-auto-init.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=CyberDeckOS 1080p Display, Drivers & Audio Init
Exec=/usr/local/bin/cyberdeck-auto-init
X-KDE-autostart-phase=1
NoDisplay=true
EOF
cat > "${SQ_ROOT}/etc/skel/.config/autostart/cyberconky.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=CyberConky v2.0 Collapsible HUD & Floating WebRadio
Exec=sh -c "sleep 5 && /usr/local/bin/cyberconky"
X-KDE-autostart-phase=2
NoDisplay=false
EOF

# Dedicated FreeDesktop Categorized Application Menu: CyberDeckOS-Tools
mkdir -p "${SQ_ROOT}/usr/share/desktop-directories" "${SQ_ROOT}/etc/xdg/menus/applications-merged"
cat > "${SQ_ROOT}/usr/share/desktop-directories/CyberDeckOS-Tools.directory" <<'EOF'
[Desktop Entry]
Type=Directory
Name=CyberDeckOS-Tools
Comment=Official FuturisticSoftwares Built-In Applications & Security Suite
Icon=start-here-kde
EOF
cat > "${SQ_ROOT}/usr/share/desktop-directories/CyberDeck-Browsers.directory" <<'EOF'
[Desktop Entry]
Type=Directory
Name=01 // Browsers & Web
Icon=cyberbrowser
EOF
cat > "${SQ_ROOT}/usr/share/desktop-directories/CyberDeck-OSINT.directory" <<'EOF'
[Desktop Entry]
Type=Directory
Name=02 // OSINT & Cyber Intel
Icon=cyberdeck-world
EOF
cat > "${SQ_ROOT}/usr/share/desktop-directories/CyberDeck-HUD.directory" <<'EOF'
[Desktop Entry]
Type=Directory
Name=03 // HUD, Display & Utilities
Icon=virtualdisplay
EOF
cat > "${SQ_ROOT}/etc/xdg/menus/applications-merged/cyberdeckos-tools.menu" <<'EOF'
<!DOCTYPE Menu PUBLIC "-//freedesktop//DTD Menu 1.0//EN" "http://www.freedesktop.org/standards/menu-spec/menu-1.0.dtd">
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
      <Name>CyberDeck-HUD</Name>
      <Directory>CyberDeck-HUD.directory</Directory>
      <Include><Category>X-CyberDeck-HUD</Category></Include>
    </Menu>
  </Menu>
</Menu>
EOF

# Clean Left-Sorted Desktop Shortcuts (01..12) + Categorized Menu Entries
rm -f "${SQ_ROOT}/etc/skel/Desktop/"*.desktop
cat > "${SQ_ROOT}/etc/skel/Desktop/01-cyberbrowser.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=01 CyberBrowser v2.1
Comment=Tactical Privacy Browser (Bing, WebRadio, SHOW-INFO, Local AI & Update)
Exec=/usr/local/bin/cyberbrowser
Icon=cyberbrowser
Terminal=false
Categories=X-CyberDeck-Browsers;Network;WebBrowser;
EOF
cat > "${SQ_ROOT}/etc/skel/Desktop/02-chromium.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=02 Chromium Browser
Comment=Built-In Chromium with WebRadio Extension & Bing Default
Exec=/usr/bin/chromium --no-first-run %U
Icon=internet-web-browser
Terminal=false
Categories=X-CyberDeck-Browsers;Network;WebBrowser;
EOF
cat > "${SQ_ROOT}/etc/skel/Desktop/03-cyberworld.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=03 CyberWorld 3D
Comment=3D Earth & OSINT Suite (Unlock via login admin <user> in TerminalDeck)
Exec=/usr/local/bin/cyberdeck-world
Icon=cyberdeck-world
Terminal=false
Categories=X-CyberDeck-OSINT;Network;Science;
EOF
cat > "${SQ_ROOT}/etc/skel/Desktop/04-cybercloud9.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=04 CyberCloud9 Suite
Comment=Defensive Network Topology & 38-Point IP Intelligence Suite
Exec=/usr/local/bin/cybercloud9
Icon=security-high
Terminal=false
Categories=X-CyberDeck-OSINT;Network;Security;
EOF
cat > "${SQ_ROOT}/etc/skel/Desktop/05-public-cctv.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=05 Public CCTV Live
Comment=Legal Open DOT & Municipal Live Traffic Cameras
Exec=/usr/local/bin/cyberdeck-cctv
Icon=wireshark
Terminal=false
Categories=X-CyberDeck-OSINT;Network;
EOF
cat > "${SQ_ROOT}/etc/skel/Desktop/06-spoofingbrowser.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=06 SpoofingBrowser
Comment=SpoofingBrowser Privacy & Anti-Fingerprint Portal
Exec=/usr/local/bin/cyberdeck-spoofing
Icon=spoofingbrowser
Terminal=false
Categories=X-CyberDeck-Browsers;Network;Security;
EOF
cat > "${SQ_ROOT}/etc/skel/Desktop/07-virtual-display.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=07 Virtual Display
Comment=CyberDeckOS Virtual Screen Display Monitor-01
Exec=/usr/local/bin/cyberdeck-vdisplay
Icon=virtualdisplay
Terminal=false
Categories=X-CyberDeck-HUD;System;Utility;
EOF
cat > "${SQ_ROOT}/etc/skel/Desktop/08-cyberkeyboard.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=08 CyberKeyboard RGB
Comment=Standalone Mechanical Gaming RGB Floating Keyboard Utility
Exec=/usr/local/bin/cyberdeck-keyboard
Icon=cyberkeyboard
Terminal=false
Categories=X-CyberDeck-HUD;Utility;
EOF
cat > "${SQ_ROOT}/etc/skel/Desktop/09-terminaldeck.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=09 TerminalDeck
Comment=WHITEHATDEV Tactical Terminal HUD
Exec=konsole --profile CyberDeckOS
Icon=utilities-terminal
Terminal=false
Categories=X-CyberDeck-HUD;System;TerminalEmulator;
EOF
cat > "${SQ_ROOT}/etc/skel/Desktop/10-cyberdeck-themes.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=10 CyberDeck Themes
Comment=Switch 8 Color Schemes & 6 4K Wallpapers (Locks HUD Icons & Cursor)
Exec=konsole --profile CyberDeckOS -e /usr/local/bin/cyberdeck-theme
Icon=preferences-desktop-theme
Terminal=false
Categories=X-CyberDeck-HUD;Settings;
EOF
cat > "${SQ_ROOT}/etc/skel/Desktop/11-update-cyberdeck.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=11 Update CyberDeck
Comment=1-Click Pull ALL Built-In Tools, CyberConky, Themes & Apps from GitHub
Exec=konsole --profile CyberDeckOS --hold -e /usr/local/bin/cyberdeck-update all
Icon=cyberdeck-update
Terminal=false
Categories=X-CyberDeck-HUD;System;
EOF
cat > "${SQ_ROOT}/etc/skel/Desktop/12-install-cyberdeckos.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=12 Install CyberDeckOS
Comment=Install CyberDeckOS PROFESSIONAL v2.0.0 to Hard Disk
Exec=pkexec calamares
Icon=calamares
Terminal=false
Categories=X-CyberDeck-HUD;System;
EOF
chmod +x "${SQ_ROOT}/etc/skel/Desktop/"*.desktop
cp -f "${SQ_ROOT}/etc/skel/Desktop/"*.desktop "${SQ_ROOT}/usr/share/applications/"

# Sync /home/whitehat + keep whitehat / admin credentials & icon cache fresh
chroot "${SQ_ROOT}" /usr/bin/env -i PATH=/usr/sbin:/usr/bin:/sbin:/bin bash -c "
set -euo pipefail
echo 'whitehat:admin' | chpasswd
echo 'root:admin' | chpasswd
rm -rf /home/whitehat/Desktop/*.desktop /home/whitehat/.config/autostart/cyberdeck-conky.desktop
cp -a /etc/skel/. /home/whitehat/
chown -R whitehat:whitehat /home/whitehat
chmod +x /home/whitehat/Desktop/*.desktop 2>/dev/null || true
command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache -f /usr/share/icons/CyberDeck-HUD || true
"

echo "[7/8] Updating BIOS & UEFI Boot Menus to CyberDeckOS PROFESSIONAL v2.0.0..."
sed -i 's/v1\.1\.0/v2.0.0/g' "${ISO_ROOT}/isolinux/isolinux.cfg" "${ISO_ROOT}/isolinux/live.cfg" "${ISO_ROOT}/boot/grub/grub.cfg" || true

echo "[8/8] Repacking zstd SquashFS & Hybrid BIOS+UEFI CyberDeckOS-v2.0.0.iso..."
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
  -V "CYBERDECKOS_V2_0_0" \
  -A "CyberDeckOS PROFESSIONAL v2.0.0" \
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
  "${ISO_ROOT}" 2>&1 | tail -n 12

xorriso -indev "${OUT_ISO}" -report_el_torito plain 2>&1 | grep -E "El Torito|Boot record" || true
sha256sum "${OUT_ISO}" > "${OUT_ISO}.sha256"
ls -lh "${OUT_ISO}"
cat "${OUT_ISO}.sha256"
echo "[DONE] CyberDeckOS PROFESSIONAL v2.0.0 staged cleanly at ${OUT_ISO}!"
