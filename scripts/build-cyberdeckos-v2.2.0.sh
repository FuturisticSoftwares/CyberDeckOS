#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v2.2.0 ("HoloNova") Fast Overlay ISO Builder
# Builds directly from verified v2.1.0 CyberDeckOS.iso (zero slow apt installs!)
# Upgrades & Adds:
#   • Bulletproof CyberConky v2.5.0 auto-launch (all 3 XDG/skel/home autostart
#     paths + self-healing X11/Plasma wait + live CYBER // ANONYMOUS MODE HUD
#     telemetry & 1-click [🛡] Control Center + [↻] Identity Rotate buttons!)
#   • CYBER // ANONYMOUS MODE (dedicated /opt/cyberdeck/cyber-anonymous-mode):
#     real IPv4 Tor TransPort + IPv6 Zero-Leak Kill-Switch + Tor DNS 5353 +
#     WebRTC/UDP drop + Tor ControlPort 9051 authenticated SIGNAL NEWNYM +
#     Digital Footprint/Fingerprint rotation + Holographic PyQt6 GUI + CLI
#     (alias: anonsurf) + live Konsole prompt badge!
#   • Clean Holographic CyberBrowser v2.4.0 (RADIO removed from browser rail,
#     zero UTF-8 mojibake, clean SVG HUD icon)
#   • Dedicated Separated International WebRadio Stream HUD App (real bundled
#     SpoofingBrowser/PinoyUnknown WebRadio-Extension in Desktop, Applications
#     -> Utilities, and Chromium --load-extension auto-install!)
#   • Separated SpoofingBrowser Holographic Tools Suite (Privacy Shield,
#     Advance Tracker, Live Public CCTV, Server Commander, Free Messaging)
#   • VirtualDisplay v2.0.0 + Latest CyberWorld 3D (Auto OpenFreeMap 3D Nav
#     Full-View, Mobile Full-Screen Map, Website HQ/DC Locator, Calibrated ETA)
#   • KWin Holographic Blur + Translucency Sci-Fi Compositor Polish
# =============================================================================
set -euo pipefail

WIN_ROOT="/mnt/c/Project-PinoyUnknown/FuturisticSoftwares.github.io"
WIN_CD="${WIN_ROOT}/CyberDeckOS"
SRC_ISO="${WIN_CD}/CyberDeckOS.iso"
WORK="/tmp/cd-v220-build"
ISO_ROOT="${WORK}/iso-root"
SQ_ROOT="${WORK}/squash-root"
OUT_ISO="${WORK}/CyberDeckOS-v2.2.0.iso"

echo "[1/7] Extracting CyberDeckOS.iso (v2.1.0 base) & SquashFS..."
rm -rf "${WORK}"
mkdir -p "${ISO_ROOT}" "${SQ_ROOT}"
xorriso -osirrox on -indev "${SRC_ISO}" -extract / "${ISO_ROOT}" 2>&1 | tail -n 6
chmod -R u+w "${ISO_ROOT}"
unsquashfs -f -d "${SQ_ROOT}" "${ISO_ROOT}/live/filesystem.squashfs" | tail -n 6

echo "[2/7] Installing CYBER // ANONYMOUS MODE (Dedicated Project + Tor ControlPort + Holographic GUI)..."
mkdir -p "${SQ_ROOT}/opt/cyberdeck/cyber-anonymous-mode"
cp -rf "${WIN_CD}/apps/cyber-anonymous-mode/." "${SQ_ROOT}/opt/cyberdeck/cyber-anonymous-mode/"
sed -i 's/\r$//' "${SQ_ROOT}/opt/cyberdeck/cyber-anonymous-mode/cyber-anonymous-mode.sh"

ln -sf /opt/cyberdeck/cyber-anonymous-mode/cyber-anonymous-mode.sh "${SQ_ROOT}/usr/local/bin/cyber-anonymous"
ln -sf /opt/cyberdeck/cyber-anonymous-mode/cyber-anonymous-mode.sh "${SQ_ROOT}/usr/local/bin/anonsurf"

cat > "${SQ_ROOT}/usr/local/bin/cyber-anonymous-gui" <<'EOF'
#!/usr/bin/env bash
export QT_QPA_PLATFORM=xcb
exec python3 /opt/cyberdeck/cyber-anonymous-mode/cyber_anonymous_gui.py "$@"
EOF

# Pre-configure /etc/tor/torrc so TransPort 9040, DNSPort 5353 & ControlPort 9051 are ready on first boot
if [[ -f "${SQ_ROOT}/etc/tor/torrc" ]] && ! grep -q "CYBER_ANONYMOUS_MODE_V2" "${SQ_ROOT}/etc/tor/torrc"; then
  cat >> "${SQ_ROOT}/etc/tor/torrc" <<'EOF'

# === CYBER_ANONYMOUS_MODE_V2 (CyberDeckOS PROFESSIONAL) ===
VirtualAddrNetworkIPv4 10.192.0.0/10
AutomapHostsOnResolve 1
TransPort 127.0.0.1:9040 IsolateClientAddr IsolateClientProtocol IsolateDestAddr IsolateDestPort
DNSPort 127.0.0.1:5353
SocksPort 127.0.0.1:9050 IsolateClientAddr IsolateDestAddr IsolateDestPort
ControlPort 127.0.0.1:9051
CookieAuthentication 1
CookieAuthFileGroupReadable 1
DataDirectoryGroupReadable 1
# === END CYBER_ANONYMOUS_MODE_V2 ===
EOF
fi

# Ensure passwordless sudo for whitehat so Holographic GUI & CyberConky 1-click rotate run seamlessly
mkdir -p "${SQ_ROOT}/etc/sudoers.d"
cat > "${SQ_ROOT}/etc/sudoers.d/whitehat-cyberdeck" <<'EOF'
whitehat ALL=(ALL) NOPASSWD: ALL
EOF
chmod 440 "${SQ_ROOT}/etc/sudoers.d/whitehat-cyberdeck"

# Update WHITEHATDEV Konsole Banner with live CYBER // ANONYMOUS MODE prompt & status badge
cp -f "${WIN_CD}/desktop/terminal/cyberdeck-banner.sh" "${SQ_ROOT}/etc/profile.d/cyberdeck-banner.sh"
sed -i 's/\r$//' "${SQ_ROOT}/etc/profile.d/cyberdeck-banner.sh"

echo "[3/7] Installing Clean CyberBrowser v2.4, Separated Intl WebRadio App, WebRadio-Extension & SpoofingBrowser Tools..."
mkdir -p \
  "${SQ_ROOT}/opt/cyberdeck/cyberbrowser" \
  "${SQ_ROOT}/opt/cyberdeck/cyberconky" \
  "${SQ_ROOT}/opt/cyberdeck/extensions/webradio" \
  "${SQ_ROOT}/opt/cyberdeck/webradio-app" \
  "${SQ_ROOT}/opt/cyberdeck/spoofingbrowser-tools" \
  "${SQ_ROOT}/opt/cyberdeck/virtual-display" \
  "${SQ_ROOT}/opt/cyberdeck/world-3d/assets/js" \
  "${SQ_ROOT}/opt/cyberdeck/world-3d/assets/css" \
  "${SQ_ROOT}/opt/cyberdeck/world-3d/assets/data" \
  "${SQ_ROOT}/opt/cyberdeck/world-3d/backend"

# 3a. Clean CyberBrowser v2.4.0 (RADIO removed from browser rail, crisp UTF-8 HUD glyphs!)
cp -f "${WIN_ROOT}/CyberBrowser/cyberbrowser.py" "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/cyberbrowser.py"

# 3b. Real WebRadio-Extension (from SpoofingBrowser\WebRadio-Extension\src) + Separated Standalone App
rm -rf "${SQ_ROOT}/opt/cyberdeck/extensions/webradio/"*
cp -rf "${WIN_CD}/apps/webradio-extension/." "${SQ_ROOT}/opt/cyberdeck/extensions/webradio/"
cp -rf "${WIN_CD}/apps/webradio-app/." "${SQ_ROOT}/opt/cyberdeck/webradio-app/"

cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-webradio" <<'EOF'
#!/usr/bin/env bash
export QT_QPA_PLATFORM=xcb
export QTWEBENGINE_CHROMIUM_FLAGS="--no-sandbox --autoplay-policy=no-user-gesture-required"
exec python3 /opt/cyberdeck/webradio-app/cyberdeck_webradio.py "$@"
EOF

# Chromium wrapper auto-loading the bundled WebRadio-Extension out of the box
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-chromium" <<'EOF'
#!/usr/bin/env bash
EXT_DIR="/opt/cyberdeck/extensions/webradio"
if [[ -f "${EXT_DIR}/manifest.json" ]]; then
  exec /usr/bin/chromium --no-first-run --load-extension="${EXT_DIR}" "$@"
else
  exec /usr/bin/chromium --no-first-run "$@"
fi
EOF

# 3c. Separated SpoofingBrowser Holographic Tools Suite
cp -rf "${WIN_CD}/apps/spoofingbrowser-tools/." "${SQ_ROOT}/opt/cyberdeck/spoofingbrowser-tools/"
for pair in \
  "cyberdeck-spoofing:shield" \
  "spoofing-shield:shield" \
  "spoofing-tracker:tracker" \
  "spoofing-commander:commander" \
  "spoofing-messaging:messaging"; do
  bin_name="${pair%%:*}"
  tool_key="${pair##*:}"
  cat > "${SQ_ROOT}/usr/local/bin/${bin_name}" <<EOF
#!/usr/bin/env bash
export QT_QPA_PLATFORM=xcb
export QTWEBENGINE_CHROMIUM_FLAGS="--no-sandbox --autoplay-policy=no-user-gesture-required"
exec python3 /opt/cyberdeck/spoofingbrowser-tools/spoofing_tools_app.py --tool "${tool_key}" "\$@"
EOF
  chmod +x "${SQ_ROOT}/usr/local/bin/${bin_name}"
done

# 3d. VirtualDisplay v2.0.0 + Latest CyberWorld 3D (Auto OpenFreeMap 3D Nav Full-View & Mobile Full-Map!)
rm -rf "${SQ_ROOT}/opt/cyberdeck/virtual-display/"*
cp -rf "${WIN_ROOT}/VirtualDisplay/." "${SQ_ROOT}/opt/cyberdeck/virtual-display/"

cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-vdisplay" <<'EOF'
#!/usr/bin/env bash
# Auto-start CyberWorld 3D backend so WORLD 3D inside VirtualDisplay connects immediately!
if [[ -x /usr/local/bin/cyberdeck-world ]]; then
  /usr/local/bin/cyberdeck-world --server-only >/dev/null 2>&1 &
fi
exec /usr/local/bin/cyberbrowser "file:///opt/cyberdeck/virtual-display/index.html" "$@"
EOF

cp -f "${WIN_ROOT}/index.html" "${SQ_ROOT}/opt/cyberdeck/world-3d/index.html"
cp -f "${WIN_ROOT}/assets/js/world-ops.js" "${SQ_ROOT}/opt/cyberdeck/world-3d/assets/js/world-ops.js"
cp -f "${WIN_ROOT}/assets/css/hud-widgets.css" "${SQ_ROOT}/opt/cyberdeck/world-3d/assets/css/hud-widgets.css"
cp -f "${WIN_ROOT}/assets/css/components.css" "${SQ_ROOT}/opt/cyberdeck/world-3d/assets/css/components.css"
cp -f "${WIN_ROOT}/assets/data/website-infra-registry.js" "${SQ_ROOT}/opt/cyberdeck/world-3d/assets/data/website-infra-registry.js"
cp -f "${WIN_ROOT}/assets/data/live-cyber-snapshot.json" "${SQ_ROOT}/opt/cyberdeck/world-3d/assets/data/live-cyber-snapshot.json"
cp -f "${WIN_ROOT}/backend/server.mjs" "${SQ_ROOT}/opt/cyberdeck/world-3d/backend/server.mjs"
cp -f "${WIN_ROOT}/backend/cms-store.mjs" "${SQ_ROOT}/opt/cyberdeck/world-3d/backend/cms-store.mjs"
cp -f "${WIN_ROOT}/backend/security-policy.mjs" "${SQ_ROOT}/opt/cyberdeck/world-3d/backend/security-policy.mjs"

# 3e. CyberConky v2.5.0 + Bulletproof 3-Path Auto-Launch on Boot + Universal Updater
cp -rf "${WIN_ROOT}/CyberConky/." "${SQ_ROOT}/opt/cyberdeck/cyberconky/"
cp -f  "${WIN_CD}/scripts/cyberdeck-update.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-update"
sed -i 's/\r$//' "${SQ_ROOT}/usr/local/bin/cyberdeck-update"

cat > "${SQ_ROOT}/usr/local/bin/cyberconky" <<'EOF'
#!/usr/bin/env bash
export QT_QPA_PLATFORM=xcb
export QTWEBENGINE_CHROMIUM_FLAGS="--no-sandbox --disable-background-networking --autoplay-policy=no-user-gesture-required"
exec python3 /opt/cyberdeck/cyberconky/cyberconky.py "$@"
EOF

cat > "${SQ_ROOT}/usr/local/bin/cyberconky-autostart" <<'EOF'
#!/usr/bin/env bash
# Bulletproof CyberConky v2.5.0 Auto-Launcher (waits for X11 + Plasma 6 ready!)
export DISPLAY="${DISPLAY:-:0}"
export QT_QPA_PLATFORM=xcb
export QTWEBENGINE_CHROMIUM_FLAGS="--no-sandbox --disable-background-networking --autoplay-policy=no-user-gesture-required"

# Wait up to 35s for X11 & plasmashell to finish startup
for _ in $(seq 1 35); do
  if command -v xdpyinfo >/dev/null 2>&1; then
    xdpyinfo -display "${DISPLAY}" >/dev/null 2>&1 && pgrep -x plasmashell >/dev/null 2>&1 && break
  else
    pgrep -x plasmashell >/dev/null 2>&1 && break
  fi
  sleep 1
done
sleep 2

# Prevent duplicates
if pgrep -f "/opt/cyberdeck/cyberconky/cyberconky.py" >/dev/null 2>&1; then
  exit 0
fi

nohup /usr/local/bin/cyberconky >> /tmp/cyberconky.log 2>&1 &
EOF

chmod +x \
  "${SQ_ROOT}/opt/cyberdeck/cyber-anonymous-mode/cyber-anonymous-mode.sh" \
  "${SQ_ROOT}/opt/cyberdeck/cyber-anonymous-mode/cyber_anonymous_gui.py" \
  "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/cyberbrowser.py" \
  "${SQ_ROOT}/opt/cyberdeck/cyberconky/cyberconky.py" \
  "${SQ_ROOT}/opt/cyberdeck/webradio-app/cyberdeck_webradio.py" \
  "${SQ_ROOT}/opt/cyberdeck/spoofingbrowser-tools/spoofing_tools_app.py" \
  "${SQ_ROOT}/usr/local/bin/cyber-anonymous-gui" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-webradio" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-chromium" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-vdisplay" \
  "${SQ_ROOT}/usr/local/bin/cyberconky" \
  "${SQ_ROOT}/usr/local/bin/cyberconky-autostart" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-update" \
  "${SQ_ROOT}/etc/profile.d/cyberdeck-banner.sh"

echo "[4/7] Installing Bulletproof CyberConky Autostart (All 3 XDG/Skel/Home Paths) & Holographic KWin Polish..."
mkdir -p "${SQ_ROOT}/etc/xdg/autostart" "${SQ_ROOT}/etc/skel/.config/autostart"
cat > "${SQ_ROOT}/etc/xdg/autostart/cyberconky.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=CyberConky v2.5 Holographic HUD & Live Anonymous Monitor
Comment=Transparent Right-Edge SmartWatch Telemetry & CYBER // ANONYMOUS HUD
Exec=/usr/local/bin/cyberconky-autostart
Icon=cyberdeck-world
Terminal=false
X-KDE-autostart-after=panel
X-GNOME-Autostart-enabled=true
NoDisplay=false
EOF
cp -f "${SQ_ROOT}/etc/xdg/autostart/cyberconky.desktop" "${SQ_ROOT}/etc/skel/.config/autostart/cyberconky.desktop"

# Also append backup CyberConky launch to cyberdeck-auto-init so it NEVER misses
if [[ -f "${SQ_ROOT}/usr/local/bin/cyberdeck-auto-init" ]] && ! grep -q "cyberconky-autostart" "${SQ_ROOT}/usr/local/bin/cyberdeck-auto-init"; then
  cat >> "${SQ_ROOT}/usr/local/bin/cyberdeck-auto-init" <<'EOF'

# 4. Ensure CyberConky v2.5 Holographic HUD is running
/usr/local/bin/cyberconky-autostart >/dev/null 2>&1 &
EOF
fi

# Holographic KWin Sci-Fi Compositor Blur & Smooth Glass Polish
cat > "${SQ_ROOT}/etc/skel/.config/kwinrc" <<'EOF'
[Compositing]
AnimationSpeed=2
Backend=OpenGL
Enabled=true
LatencyPolicy=Low
OpenGLIsUnsafe=false

[Effect-blur]
BlurStrength=7
NoiseStrength=2

[Plugins]
blurEnabled=true
contrastEnabled=true
translucencyEnabled=true
slideEnabled=true
fadeEnabled=true
EOF

echo "[5/7] Organizing Desktop Shortcuts, Utilities, Window Panel & Separated SpoofingBrowser Tools Menu..."
# Add Dedicated SpoofingBrowser Tools Submenu inside CyberDeckOS-Tools
cat > "${SQ_ROOT}/usr/share/desktop-directories/CyberDeck-Spoofing.directory" <<'EOF'
[Desktop Entry]
Type=Directory
Name=06 // SpoofingBrowser Tools
Icon=spoofingbrowser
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
    <Menu>
      <Name>CyberDeck-Spoofing</Name>
      <Directory>CyberDeck-Spoofing.directory</Directory>
      <Include><Category>X-CyberDeck-Spoofing</Category></Include>
    </Menu>
  </Menu>
</Menu>
EOF

# Remove legacy Anonsurf desktop entry — replaced by CYBER // ANONYMOUS MODE!
rm -f "${SQ_ROOT}/usr/share/applications/cyberdeck-anonsurf.desktop"

# Update 01 CyberBrowser & 02 Chromium Desktop shortcuts
cat > "${SQ_ROOT}/etc/skel/Desktop/01-cyberbrowser.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=01 CyberBrowser v2.4
Comment=Holographic Tactical Privacy Browser (Bing, CyberWorld, SHOW-INFO, Local AI & Update)
Exec=/usr/local/bin/cyberbrowser
Icon=cyberbrowser
StartupWMClass=CyberBrowser
Terminal=false
Categories=X-CyberDeck-Browsers;Network;WebBrowser;
EOF

cat > "${SQ_ROOT}/etc/skel/Desktop/02-chromium.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=02 Chromium Browser
Comment=Built-In Chromium with Auto-Loaded WebRadio Extension & Bing Default
Exec=/usr/local/bin/cyberdeck-chromium %U
Icon=internet-web-browser
Terminal=false
Categories=X-CyberDeck-Browsers;Network;WebBrowser;
EOF

cat > "${SQ_ROOT}/etc/skel/Desktop/06-spoofingbrowser.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=06 SpoofingBrowser Tools
Comment=Holographic SpoofingBrowser Privacy Shield, Tracker, CCTV & Commander Suite
Exec=/usr/local/bin/cyberdeck-spoofing
Icon=spoofingbrowser
Terminal=false
Categories=X-CyberDeck-Spoofing;X-CyberDeck-Browsers;Network;Security;
EOF

# NEW Desktop + Utilities/Security Shortcuts: 13 CYBER // ANONYMOUS MODE & 14 Intl WebRadio Stream!
cat > "${SQ_ROOT}/etc/skel/Desktop/13-cyber-anonymous-mode.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=13 CYBER // ANONYMOUS
Comment=Full System Tor IPv4 Proxy, IPv6 Zero-Leak Shield, DNS Lock & Fingerprint Rotation
Exec=/usr/local/bin/cyber-anonymous-gui
Icon=network-vpn
Terminal=false
Categories=X-CyberDeck-OSINT;Security;Network;Utility;
EOF

cat > "${SQ_ROOT}/etc/skel/Desktop/14-cyberdeck-webradio.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=14 Intl WebRadio
Comment=Standalone Holographic International WebRadio Stream (250 Countries Extension HUD)
Exec=/usr/local/bin/cyberdeck-webradio
Icon=audio-x-generic
StartupWMClass=cyberdeck-webradio
Terminal=false
Categories=Utility;AudioVideo;X-CyberDeck-HUD;
EOF

# Dedicated Separated Applications in ALL APPLICATIONS -> Utilities & CyberDeckOS-Tools -> SpoofingBrowser Tools!
cat > "${SQ_ROOT}/usr/share/applications/cyber-anonymous-mode.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=CYBER // ANONYMOUS MODE (Holographic GUI)
Comment=Full System Tor IPv4, IPv6 Zero-Leak Shield, DNS Lock & Digital Footprint Rotation
Exec=/usr/local/bin/cyber-anonymous-gui
Icon=network-vpn
Terminal=false
Categories=X-CyberDeck-OSINT;Security;Network;Utility;
EOF

cat > "${SQ_ROOT}/usr/share/applications/cyber-anonymous-cli.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=CYBER // ANONYMOUS MODE (Terminal CLI)
Comment=Interactive Terminal [1-4] Tor + IPv4/IPv6 + Identity Rotation Engine
Exec=konsole --profile CyberDeckOS --hold -e /usr/local/bin/cyber-anonymous
Icon=utilities-terminal
Terminal=false
Categories=X-CyberDeck-OSINT;Security;Network;
EOF

cat > "${SQ_ROOT}/usr/share/applications/cyberdeck-webradio.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Intl WebRadio Stream (250 Countries)
Comment=Standalone Holographic Lower-Third International WebRadio Extension App
Exec=/usr/local/bin/cyberdeck-webradio
Icon=audio-x-generic
StartupWMClass=cyberdeck-webradio
Terminal=false
Categories=Utility;AudioVideo;X-CyberDeck-HUD;
EOF

cat > "${SQ_ROOT}/usr/share/applications/spoofingbrowser-shield.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=SpoofingBrowser — Privacy & Fingerprint Shield
Comment=Holographic Anti-Fingerprinting, WebRTC & Privacy Shield Portal
Exec=/usr/local/bin/spoofing-shield
Icon=spoofingbrowser
Terminal=false
Categories=X-CyberDeck-Spoofing;Security;Network;Utility;
EOF

cat > "${SQ_ROOT}/usr/share/applications/spoofingbrowser-tracker.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=SpoofingBrowser — Advance Tracker (OMNI)
Comment=Holographic OMNI Sentinel Global Advance Tracker
Exec=/usr/local/bin/spoofing-tracker
Icon=cyberdeck-world
Terminal=false
Categories=X-CyberDeck-Spoofing;X-CyberDeck-OSINT;Network;Utility;
EOF

cat > "${SQ_ROOT}/usr/share/applications/spoofingbrowser-cctv.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=SpoofingBrowser — Live Public CCTV
Comment=Holographic Global Public DOT & Traffic Camera Monitor
Exec=/usr/local/bin/cyberdeck-cctv
Icon=wireshark
Terminal=false
Categories=X-CyberDeck-Spoofing;X-CyberDeck-OSINT;Network;Utility;
EOF

cat > "${SQ_ROOT}/usr/share/applications/spoofingbrowser-commander.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=SpoofingBrowser — Server Commander
Comment=Holographic Server Diagnostics & Remote Operations Commander
Exec=/usr/local/bin/spoofing-commander
Icon=utilities-terminal
Terminal=false
Categories=X-CyberDeck-Spoofing;Network;System;Utility;
EOF

cat > "${SQ_ROOT}/usr/share/applications/spoofingbrowser-messaging.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=SpoofingBrowser — Free Messaging Hub
Comment=Holographic Encrypted Web Communications Utility
Exec=/usr/local/bin/spoofing-messaging
Icon=mail-message
Terminal=false
Categories=X-CyberDeck-Spoofing;Network;Utility;
EOF

chmod +x "${SQ_ROOT}/etc/skel/Desktop/"*.desktop
cp -f "${SQ_ROOT}/etc/skel/Desktop/"*.desktop "${SQ_ROOT}/usr/share/applications/"

# Pin Intl WebRadio & CYBER // ANONYMOUS MODE on the bottom KDE Window Panel (icontasks) if configured
for rc in "${SQ_ROOT}/etc/skel/.config/plasma-org.kde.plasma.desktop-appletsrc" "${SQ_ROOT}/home/whitehat/.config/plasma-org.kde.plasma.desktop-appletsrc"; do
  if [[ -f "${rc}" ]] && grep -q "launchers=" "${rc}"; then
    grep -q "cyberdeck-webradio.desktop" "${rc}" || sed -i 's|^\(launchers=.*\)$|\1,applications:cyberdeck-webradio.desktop,applications:cyber-anonymous-mode.desktop|' "${rc}"
  fi
done

# Update OS Identity to v2.2.0 ("HoloNova") & Sync /home/whitehat Cleanly
sed -i 's/2\.1\.0/2.2.0/g' \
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
rm -f /home/whitehat/.config/autostart/cyberdeck-conky.desktop
cp -a /etc/skel/. /home/whitehat/
chown -R whitehat:whitehat /home/whitehat
chmod +x /home/whitehat/Desktop/*.desktop 2>/dev/null || true
chmod +x /home/whitehat/.config/autostart/*.desktop 2>/dev/null || true
update-desktop-database /usr/share/applications 2>/dev/null || true
"

echo "[6/7] Updating BIOS & UEFI Boot Menus to CyberDeckOS PROFESSIONAL v2.2.0..."
sed -i 's/v2\.1\.0/v2.2.0/g' "${ISO_ROOT}/isolinux/isolinux.cfg" "${ISO_ROOT}/isolinux/live.cfg" "${ISO_ROOT}/boot/grub/grub.cfg" || true

echo "[7/7] Repacking Fast zstd SquashFS & Hybrid BIOS+UEFI CyberDeckOS-v2.2.0.iso..."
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
  -V "CYBERDECKOS_V2_2_0" \
  -A "CyberDeckOS PROFESSIONAL v2.2.0" \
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
echo "[FINAL-v220-READY] ${OUT_ISO}"
