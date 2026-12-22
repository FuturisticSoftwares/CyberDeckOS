#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v2.2.0 ("HoloNova") Final Fast Warm-RootFS Upgrade
# Reuses /tmp/cd-v220-build/squash-root directly (ZERO 5-minute extraction!)
# Adds:
#   • Built-In Visual Studio Code (official Microsoft .deb — ZERO install needed!)
#   • Pre-Installed Native Linux Steam (ready out of the box!)
#   • Built-In Latest Python 3.13 Full Suite (python3-full, pip, venv, idle3,
#     ipython3, numpy, requests, flask, bs4, psutil, scapy, cryptography, pillow)
#   • Upgraded CyberKeyboard RGB v2.1 (reliable xdotool type floating keyboard)
#   • Upgraded CyberWorld 3D + Terminal Deck + VirtualDisplay (WHITEHATDEV
#     PowerShell banner, draggable/resizable/snappable DOCK + cards + RAIL,
#     deep passive DNS/CDN/MX/SPF/Subdomain/HQ server locator, auto-boot :8765!)
#   • Disabled KDE Wallet popup (kwalletrc Enabled=false)
# =============================================================================
set -euo pipefail

WIN_ROOT="/mnt/c/Project-PinoyUnknown/FuturisticSoftwares.github.io"
WIN_CD="${WIN_ROOT}/CyberDeckOS"
WORK="/tmp/cd-v220-build"
ISO_ROOT="${WORK}/iso-root"
SQ_ROOT="${WORK}/squash-root"
OUT_ISO="${WORK}/CyberDeckOS-v2.2.0.iso"

if [[ ! -d "${SQ_ROOT}/usr" || ! -d "${ISO_ROOT}/live" ]]; then
  echo "[ERR] Warm rootfs not found at ${SQ_ROOT}; run build-cyberdeckos-v2.2.0.sh first!" >&2
  exit 1
fi

echo "[1/5] Installing Built-In Visual Studio Code, Steam & Full Latest Python 3.13 Suite inside chroot..."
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

# 1. Full Latest Python 3.13 Built-In Application & Dev Runtime (run ANY Python program immediately!)
apt-get install -y --no-install-recommends \
  python3 python3-full python3-pip python3-venv python3-tk idle3 ipython3 \
  python3-numpy python3-requests python3-flask python3-bs4 python3-psutil \
  python3-cryptography python3-pil python3-yaml python3-aiohttp python3-scapy || true

# 2. Pre-Install Native Linux Steam + 32-bit Vulkan/Mesa graphics libraries cleanly
dpkg --add-architecture i386 || true
apt-get update -qq || true
echo 'steam steam/question select I AGREE' | debconf-set-selections || true
echo 'steam steam/license note ' | debconf-set-selections || true
apt-get install -y --no-install-recommends \
  steam-installer steam-devices libgl1-mesa-dri:i386 libglx-mesa0:i386 mesa-vulkan-drivers:i386 || true

# 3. Pre-Install Official Microsoft Visual Studio Code (.deb) — Ready Out of the Box!
if ! command -v code >/dev/null 2>&1; then
  echo 'code code/add-microsoft-repo boolean true' | debconf-set-selections || true
  curl -fsSL --max-time 180 -L 'https://code.visualstudio.com/sha/download?build=stable&os=linux-deb-x64' -o /tmp/vscode.deb
  apt-get install -y --no-install-recommends /tmp/vscode.deb || (apt-get -f install -y --no-install-recommends && dpkg -i /tmp/vscode.deb)
  rm -f /tmp/vscode.deb
fi

echo '[VERIFY] Python:' \$(python3 --version) '| VS Code:' \$(command -v code || echo missing) '| Steam:' \$(command -v steam || echo missing)
apt-get clean
rm -rf /var/lib/apt/lists/*
"

cleanup_mounts
trap - EXIT

echo "[2/5] Syncing Latest CyberWorld 3D, TerminalDeck (WHITEHATDEV + Dock/Rail Snap), VirtualDisplay & CyberKeyboard RGB v2.1..."
cp -f "${WIN_ROOT}/assets/js/hud-shell.js" "${SQ_ROOT}/opt/cyberdeck/world-3d/assets/js/hud-shell.js"
cp -f "${WIN_ROOT}/assets/js/world-ops.js" "${SQ_ROOT}/opt/cyberdeck/world-3d/assets/js/world-ops.js"
cp -f "${WIN_ROOT}/assets/css/hud-widgets.css" "${SQ_ROOT}/opt/cyberdeck/world-3d/assets/css/hud-widgets.css"
cp -f "${WIN_ROOT}/assets/css/components.css" "${SQ_ROOT}/opt/cyberdeck/world-3d/assets/css/components.css"
cp -f "${WIN_ROOT}/backend/server.mjs" "${SQ_ROOT}/opt/cyberdeck/world-3d/backend/server.mjs"
cp -rf "${WIN_ROOT}/VirtualDisplay/." "${SQ_ROOT}/opt/cyberdeck/virtual-display/"
cp -rf "${WIN_ROOT}/CyberKeyboard-FloatingUI/." "${SQ_ROOT}/opt/cyberdeck/cyberkeyboard/"
cp -f "${WIN_CD}/apps/world-3d/launch-world-3d.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-world"
sed -i 's/\r$//' "${SQ_ROOT}/usr/local/bin/cyberdeck-world"
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-world" "${SQ_ROOT}/opt/cyberdeck/cyberkeyboard/cyberkeyboard_app.py"

echo "[3/5] Auto-Starting CyberWorld 3D Local Server (:8765) on Boot + Disabling KDE Wallet Popup + Adding VS Code / Steam / Python Shortcuts..."
# Auto-start CyberWorld 3D server on boot so 127.0.0.1:8765 is ALWAYS live (never falls back to file://!)
cat > "${SQ_ROOT}/etc/xdg/autostart/cyberworld-daemon.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=CyberWorld 3D Local OSINT & Map Engine
Exec=/usr/local/bin/cyberdeck-world --server-only
Terminal=false
NoDisplay=true
X-KDE-autostart-phase=1
EOF
cp -f "${SQ_ROOT}/etc/xdg/autostart/cyberworld-daemon.desktop" "${SQ_ROOT}/etc/skel/.config/autostart/cyberworld-daemon.desktop"

# Disable KDE Wallet Service popups permanently so browsers/VS Code never trigger wallet prompts!
cat > "${SQ_ROOT}/etc/skel/.config/kwalletrc" <<'EOF'
[Wallet]
Enabled=false
First Use=false
EOF

# Built-In VS Code, Python 3 IDE & Steam Desktop + Menu Launchers
cat > "${SQ_ROOT}/etc/skel/Desktop/15-vscode.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=15 Visual Studio Code
Comment=Built-In VS Code IDE Editor (Ready Out of the Box — Zero Install Needed!)
Exec=/usr/bin/code --no-sandbox %F
Icon=vscode
Terminal=false
Categories=X-CyberDeck-Dev;Development;IDE;
EOF

cat > "${SQ_ROOT}/etc/skel/Desktop/16-python-ide.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=16 Python 3.13 IDE
Comment=Built-In Latest Python 3.13 IDLE & Full Dev Runtime
Exec=idle3
Icon=utilities-terminal
Terminal=false
Categories=X-CyberDeck-Dev;Development;IDE;
EOF

cat > "${SQ_ROOT}/etc/skel/Desktop/17-steam.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=17 Steam Gaming
Comment=Pre-Installed Native Linux Steam Gaming Platform
Exec=/usr/games/steam %U
Icon=applications-games
Terminal=false
Categories=X-CyberDeck-OfficeGame;Game;
EOF

chmod +x "${SQ_ROOT}/etc/skel/Desktop/"*.desktop
cp -f "${SQ_ROOT}/etc/skel/Desktop/15-vscode.desktop" "${SQ_ROOT}/etc/skel/Desktop/16-python-ide.desktop" "${SQ_ROOT}/etc/skel/Desktop/17-steam.desktop" "${SQ_ROOT}/usr/share/applications/"

# Sync /etc/skel -> /home/whitehat cleanly
chroot "${SQ_ROOT}" /usr/bin/env -i PATH=/usr/sbin:/usr/bin:/sbin:/bin bash -c "
set -euo pipefail
chown -R whitehat:whitehat /opt/cyberdeck/world-3d
cp -a /etc/skel/. /home/whitehat/
chown -R whitehat:whitehat /home/whitehat
chmod +x /home/whitehat/Desktop/*.desktop /home/whitehat/.config/autostart/*.desktop 2>/dev/null || true
update-desktop-database /usr/share/applications 2>/dev/null || true
"

echo "[4/5] Repacking Fast zstd SquashFS..."
rm -f "${ISO_ROOT}/live/filesystem.squashfs"
mksquashfs "${SQ_ROOT}" "${ISO_ROOT}/live/filesystem.squashfs" \
  -comp zstd -Xcompression-level 1 -processors 2 -mem 256M -noappend -no-progress
du -B 1 -s "${SQ_ROOT}" | cut -f1 > "${ISO_ROOT}/live/filesystem.size"
ls -lh "${ISO_ROOT}/live/filesystem.squashfs"

echo "[5/5] Producing Final Hybrid BIOS+UEFI CyberDeckOS-v2.2.0.iso & SHA-256..."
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
echo "[FINAL-v220-ULTIMATE-READY] ${OUT_ISO}"
