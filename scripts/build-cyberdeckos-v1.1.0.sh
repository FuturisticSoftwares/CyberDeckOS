#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v1.1.0 — Fast Remaster & Full Feature Upgrade Engine
# Preserves v1.0.0 ISO archive, eliminates all visible "Debian" branding,
# installs ultra-modern CyberDeckOS BIOS/UEFI Boot Splash & Menus, custom
# animated CyberDeck-Cursor, locked 38-icon CyberDeck-HUD across 6 themes/4K
# wallpapers, CyberBrowser v2.0.0, CyberWorld + GitHub Updaters, VirtualDisplay,
# CyberKeyboard, SpoofingBrowser, WebRadio, SHOW-INFO, PinoyUnknown Portal,
# speed optimizations (Baloo off, fast KWin, masked slow boot timers), and
# operator credentials whitehat / admin + SDDM Auto-Login!
# =============================================================================
set -euo pipefail

WIN_ROOT="/mnt/c/Project-PinoyUnknown/FuturisticSoftwares.github.io"
WIN_CD="${WIN_ROOT}/CyberDeckOS"
SRC_ISO="${WIN_CD}/versions/v1.0.0/CyberDeckOS-v1.0.0.iso"
FINAL_ISO="${WIN_CD}/CyberDeckOS.iso"
WORK="/tmp/cd-v110-build"
ISO_ROOT="${WORK}/iso-root"
SQ_ROOT="${WORK}/squash-root"
OUT_ISO="${WORK}/CyberDeckOS-v1.1.0.iso"

if [[ ! -f "${SRC_ISO}" ]]; then
  echo "[ERROR] Base archive ISO not found at ${SRC_ISO}" >&2
  exit 1
fi

echo "[1/7] Extracting base CyberDeckOS v1.0.0 ISO & SquashFS..."
rm -rf "${WORK}"
mkdir -p "${ISO_ROOT}" "${SQ_ROOT}"
xorriso -osirrox on -indev "${SRC_ISO}" -extract / "${ISO_ROOT}" 2>&1 | tail -n 6
chmod -R u+w "${ISO_ROOT}"
unsquashfs -f -d "${SQ_ROOT}" "${ISO_ROOT}/live/filesystem.squashfs" | tail -n 6

echo "[2/7] Stripping visible Debian text -> Pure CyberDeckOS PROFESSIONAL v1.1.0 identity..."
cat > "${SQ_ROOT}/etc/os-release" <<'EOF'
PRETTY_NAME="CyberDeckOS PROFESSIONAL v1.1.0"
NAME="CyberDeckOS"
VERSION_ID="1.1.0"
VERSION="1.1.0 (Nexus)"
VERSION_CODENAME=nexus
ID=cyberdeckos
HOME_URL="https://futuristicsoftwares.github.io/"
SUPPORT_URL="https://github.com/FuturisticSoftwares/CyberDeckOS"
BUG_REPORT_URL="https://github.com/FuturisticSoftwares/CyberDeckOS/issues"
ANSI_COLOR="1;36"
LOGO=start-here-kde
EOF
cp -f "${SQ_ROOT}/etc/os-release" "${SQ_ROOT}/usr/lib/os-release"

cat > "${SQ_ROOT}/etc/lsb-release" <<'EOF'
DISTRIB_ID=CyberDeckOS
DISTRIB_RELEASE=1.1.0
DISTRIB_CODENAME=nexus
DISTRIB_DESCRIPTION="CyberDeckOS PROFESSIONAL v1.1.0"
EOF

printf "CyberDeckOS PROFESSIONAL v1.1.0 // FuturisticSoftwares (Team White Hat) \\n \\l\n" > "${SQ_ROOT}/etc/issue"
printf "CyberDeckOS PROFESSIONAL v1.1.0 // Authorized Access Only\n" > "${SQ_ROOT}/etc/issue.net"

cat > "${SQ_ROOT}/etc/motd" <<'EOF'
========================================================================
  CYBERDECK OS PROFESSIONAL v1.1.0  //  FUTURISTICSOFTWARES (WHITE HAT)
  Apps: cyberbrowser | cyberdeck-world | cyberdeck-vdisplay | cyberdeck-update
========================================================================
EOF

mkdir -p "${SQ_ROOT}/etc/xdg"
cat > "${SQ_ROOT}/etc/xdg/kcm-about-distrorc" <<'EOF'
[General]
LogoPath=/usr/share/icons/CyberDeck-HUD/scalable/apps/start-here-kde.svg
Website=https://futuristicsoftwares.github.io/
Variant=PROFESSIONAL v1.1.0
UseOSReleaseVersion=true
EOF

printf "CYBERDECKOS_VERSION=1.1.0\nCYBERDECKOS_PROFILE=full-turbo\n" > "${SQ_ROOT}/etc/cyberdeckos-release"

# Point Calamares installer to CyberDeckOS branding (zero Debian branding in installer)
if [[ -f "${SQ_ROOT}/etc/calamares/settings.conf" ]]; then
  sed -i 's/^branding:.*/branding: cyberdeckos/' "${SQ_ROOT}/etc/calamares/settings.conf" || true
fi

echo "[3/7] Installing 6 4K Wallpapers, 38 CyberDeck-HUD Icons, Animated CyberDeck-Cursor & Speed Tuning..."
mkdir -p \
  "${SQ_ROOT}/usr/share/backgrounds/cyberdeckos" \
  "${SQ_ROOT}/usr/share/icons/CyberDeck-HUD" \
  "${SQ_ROOT}/usr/share/icons/CyberDeck-Cursor" \
  "${SQ_ROOT}/usr/share/icons/default" \
  "${SQ_ROOT}/opt/cyberdeck/cyberbrowser" \
  "${SQ_ROOT}/opt/cyberdeck/virtual-display" \
  "${SQ_ROOT}/opt/cyberdeck/cyberkeyboard" \
  "${SQ_ROOT}/opt/cyberdeck/terminaldeck-webui" \
  "${SQ_ROOT}/usr/local/bin" \
  "${SQ_ROOT}/usr/share/applications"

# 6 High-Res Wallpapers
cp -f "${WIN_CD}/desktop/wallpapers/"*.jpg "${SQ_ROOT}/usr/share/backgrounds/cyberdeckos/"

# Expanded 38-icon CyberDeck-HUD Icon Theme
rm -rf "${SQ_ROOT}/usr/share/icons/CyberDeck-HUD/"*
cp -r "${WIN_CD}/desktop/icons/CyberDeck-HUD/." "${SQ_ROOT}/usr/share/icons/CyberDeck-HUD/"

# Unique Custom Animated Mouse Cursor Theme (CyberDeck-Cursor)
rm -rf "${SQ_ROOT}/usr/share/icons/CyberDeck-Cursor/"*
cp -r "${WIN_CD}/desktop/cursors/CyberDeck-Cursor/." "${SQ_ROOT}/usr/share/icons/CyberDeck-Cursor/"
cat > "${SQ_ROOT}/usr/share/icons/default/index.theme" <<'EOF'
[Icon Theme]
Name=Default
Comment=CyberDeckOS Default Tactical Cursor Theme
Inherits=CyberDeck-Cursor
EOF

# Speed tuning: Disable KDE Baloo file indexer (massive speed boost in VMs & 4GB RAM!), fast KWin animations, ZRAM 60%
cat > "${SQ_ROOT}/etc/skel/.config/baloofilerc" <<'EOF'
[Basic Settings]
Indexing-Enabled=false
EOF

cat > "${SQ_ROOT}/etc/skel/.config/kcminputrc" <<'EOF'
[Mouse]
cursorSize=32
cursorTheme=CyberDeck-Cursor
EOF

cat > "${SQ_ROOT}/etc/skel/.config/kdeglobals" <<'EOF'
[General]
ColorScheme=BreezeDark
font=Noto Sans,10,-1,5,50,0,0,0,0,0
fixed=JetBrains Mono,10,-1,5,50,0,0,0,0,0

[Icons]
Theme=CyberDeck-HUD

[KDE]
AnimationDurationFactor=0.5
LookAndFeelPackage=org.kde.breezedark.desktop
SingleClick=false
EOF

cat > "${SQ_ROOT}/etc/skel/.config/kwinrc" <<'EOF'
[Compositing]
AnimationSpeed=3
GLCore=true
LatencyPolicy=Low
OpenGLIsUnsafe=false
WindowsBlockCompositing=true

[Plugins]
blurEnabled=false
contrastEnabled=false
EOF

if [[ -f "${SQ_ROOT}/etc/default/zramswap" ]]; then
  cat > "${SQ_ROOT}/etc/default/zramswap" <<'EOF'
ALGO=zstd
PERCENT=60
PRIORITY=100
EOF
fi
cat > "${SQ_ROOT}/etc/sysctl.d/99-cyberdeckos-perf.conf" <<'EOF'
vm.swappiness=15
vm.vfs_cache_pressure=50
kernel.kptr_restrict=1
net.ipv4.conf.all.rp_filter=1
net.ipv4.conf.default.rp_filter=1
EOF

echo "[4/7] Installing Obsidian-Glass Conky HUD, CyberBrowser v2.0.0, VirtualDisplay, CyberKeyboard & Universal GitHub Updaters..."
# Updated Obsidian-Glass Conky HUD & KDE Plasma 6 compositor-safe autostart
mkdir -p "${SQ_ROOT}/etc/skel/.config/conky" "${SQ_ROOT}/etc/skel/.config/autostart"
cp -f "${WIN_CD}/desktop/conky/cyberdeck-hud-dynamic.conkyrc" "${SQ_ROOT}/etc/skel/.config/conky/cyberdeck-hud.conkyrc"
cp -f "${WIN_CD}/desktop/autostart/cyberdeck-conky.desktop" "${SQ_ROOT}/etc/skel/.config/autostart/cyberdeck-conky.desktop"

# Updated WHITEHATDEV banner & 6-theme switcher (locks HUD icons, cursor & light/dark Conky!)
cp -f "${WIN_CD}/desktop/terminal/cyberdeck-banner.sh" "${SQ_ROOT}/etc/profile.d/cyberdeck-banner.sh"
chmod +x "${SQ_ROOT}/etc/profile.d/cyberdeck-banner.sh"
cp -f "${WIN_CD}/desktop/themes/cyberdeck-theme-switch.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-theme"
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-theme"

# CyberBrowser v2.0.0
cp -f "${WIN_CD}/apps/cyberbrowser/cyberbrowser.py" "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/cyberbrowser.py"
chmod +x "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/cyberbrowser.py"
cp -rf "${WIN_CD}/apps/cyberbrowser/startpage" "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/"
cp -f "${WIN_CD}/apps/cyberbrowser/launch-cyberbrowser.sh" "${SQ_ROOT}/usr/local/bin/cyberbrowser"
chmod +x "${SQ_ROOT}/usr/local/bin/cyberbrowser"

# Unified GitHub Update Engine
cp -f "${WIN_CD}/scripts/cyberdeck-update.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-update"
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-update"

# Bundled VirtualDisplay, CyberKeyboard & TerminalDeck-WebUI
cp -rf "${WIN_ROOT}/VirtualDisplay/." "${SQ_ROOT}/opt/cyberdeck/virtual-display/"
cp -rf "${WIN_ROOT}/CyberKeyboard-FloatingUI/." "${SQ_ROOT}/opt/cyberdeck/cyberkeyboard/"
cp -rf "${WIN_ROOT}/TerminalDeck-WebUI/." "${SQ_ROOT}/opt/cyberdeck/terminaldeck-webui/"

# App Launcher Wrappers
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-vdisplay" <<'EOF'
#!/usr/bin/env bash
exec /usr/local/bin/cyberbrowser "file:///opt/cyberdeck/virtual-display/index.html"
EOF
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-keyboard" <<'EOF'
#!/usr/bin/env bash
exec /usr/local/bin/cyberbrowser "file:///opt/cyberdeck/cyberkeyboard/index.html"
EOF
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-spoofing" <<'EOF'
#!/usr/bin/env bash
exec /usr/local/bin/cyberbrowser "https://spoofingbrowser.vercel.app/"
EOF
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-pinoy" <<'EOF'
#!/usr/bin/env bash
exec /usr/local/bin/cyberbrowser "https://pinoyunknown.github.io/"
EOF
chmod +x \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-vdisplay" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-keyboard" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-spoofing" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-pinoy"

# Update first-boot desktop defaults script to enforce 4K wallpaper + CyberDeck-HUD + CyberDeck-Cursor
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-apply-defaults" <<'EOF'
#!/usr/bin/env bash
FLAG="${HOME}/.config/.cyberdeck-v110-applied"
if [[ -f "${FLAG}" ]]; then exit 0; fi
sleep 2
command -v plasma-apply-wallpaperimage >/dev/null 2>&1 && plasma-apply-wallpaperimage /usr/share/backgrounds/cyberdeckos/cyberdeck-cryo-earth.jpg || true
command -v plasma-apply-colorscheme >/dev/null 2>&1 && plasma-apply-colorscheme BreezeDark || true
command -v plasma-apply-cursortheme >/dev/null 2>&1 && plasma-apply-cursortheme CyberDeck-Cursor || true
command -v kwriteconfig6 >/dev/null 2>&1 && kwriteconfig6 --file kdeglobals --group Icons --key Theme CyberDeck-HUD || true
mkdir -p "${HOME}/.config"
touch "${FLAG}"
EOF
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-apply-defaults"

# Desktop & App Menu Shortcuts with CyberDeck-HUD Vector Icons
rm -f "${SQ_ROOT}/etc/skel/Desktop/"*.desktop
cat > "${SQ_ROOT}/etc/skel/Desktop/cyberbrowser.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=CyberBrowser v2.0
Comment=Tactical Privacy, OSINT, WebRadio, SHOW-INFO & Local AI Browser
Exec=/usr/local/bin/cyberbrowser
Icon=cyberbrowser
Terminal=false
Categories=Network;WebBrowser;
EOF
cat > "${SQ_ROOT}/etc/skel/Desktop/cyberdeck-world.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=CyberWorld 3D
Comment=3D Earth, Orbital Satellites & Cyber Threat Map (Syncs w/ FuturisticSoftwares.github.io)
Exec=/usr/local/bin/cyberdeck-world
Icon=cyberdeck-world
Terminal=false
Categories=Network;Science;
EOF
cat > "${SQ_ROOT}/etc/skel/Desktop/virtual-display.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Virtual Display
Comment=CyberDeckOS Virtual Screen Display HUD
Exec=/usr/local/bin/cyberdeck-vdisplay
Icon=virtualdisplay
Terminal=false
Categories=System;Utility;
EOF
cat > "${SQ_ROOT}/etc/skel/Desktop/cyberkeyboard.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=CyberKeyboard RGB
Comment=Mechanical Gaming RGB Floating Touch Keyboard
Exec=/usr/local/bin/cyberdeck-keyboard
Icon=cyberkeyboard
Terminal=false
Categories=Utility;
EOF
cat > "${SQ_ROOT}/etc/skel/Desktop/spoofingbrowser.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=SpoofingBrowser
Comment=TeamWhiteHatDev SpoofingBrowser & Advance Tracker
Exec=/usr/local/bin/cyberdeck-spoofing
Icon=spoofingbrowser
Terminal=false
Categories=Network;Security;
EOF
cat > "${SQ_ROOT}/etc/skel/Desktop/pinoyunknown.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=PinoyUnknown
Comment=PinoyUnknown Portal (pinoyunknown.github.io)
Exec=/usr/local/bin/cyberdeck-pinoy
Icon=pinoyunknown
Terminal=false
Categories=Network;
EOF
cat > "${SQ_ROOT}/etc/skel/Desktop/terminaldeck.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=TerminalDeck
Comment=WHITEHATDEV Tactical Terminal HUD
Exec=konsole --profile CyberDeckOS
Icon=utilities-terminal
Terminal=false
Categories=System;TerminalEmulator;
EOF
cat > "${SQ_ROOT}/etc/skel/Desktop/cyberdeck-theme.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=CyberDeck Themes
Comment=Switch 6 Themes & 4K Wallpapers (Locks HUD Icons & Cursor)
Exec=konsole --profile CyberDeckOS -e /usr/local/bin/cyberdeck-theme
Icon=preferences-desktop-theme
Terminal=false
Categories=Settings;
EOF
cat > "${SQ_ROOT}/etc/skel/Desktop/cyberdeck-update.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Update CyberDeck
Comment=Pull Latest CyberBrowser, CyberWorld & Apps from GitHub
Exec=konsole --profile CyberDeckOS --hold -e /usr/local/bin/cyberdeck-update all
Icon=cyberdeck-update
Terminal=false
Categories=System;
EOF
cat > "${SQ_ROOT}/etc/skel/Desktop/cyberdeck-ai.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=CyberDeck AI
Comment=Local-First Agentic AI Console
Exec=konsole --profile CyberDeckOS -e /usr/local/bin/cyberdeck-ai
Icon=cyberdeck-ai
Terminal=false
Categories=Development;
EOF
cat > "${SQ_ROOT}/etc/skel/Desktop/install-cyberdeckos.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Install CyberDeckOS
Comment=Install CyberDeckOS PROFESSIONAL v1.1.0 to Disk
Exec=pkexec calamares
Icon=calamares
Terminal=false
Categories=System;
EOF
chmod +x "${SQ_ROOT}/etc/skel/Desktop/"*.desktop
cp -f "${SQ_ROOT}/etc/skel/Desktop/"*.desktop "${SQ_ROOT}/usr/share/applications/"

echo "[5/7] Setting Credentials (whitehat / admin) + SDDM Auto-Login + Masking Slow Boot Units..."
chroot "${SQ_ROOT}" /usr/bin/env -i PATH=/usr/sbin:/usr/bin:/sbin:/bin bash -c "
set -euo pipefail
echo 'whitehat:admin' | chpasswd
echo 'root:admin' | chpasswd
rm -rf /home/whitehat/Desktop/*.desktop
cp -a /etc/skel/. /home/whitehat/
chown -R whitehat:whitehat /home/whitehat
chmod +x /home/whitehat/Desktop/*.desktop 2>/dev/null || true

# Mask slow background boot timers for blazing-fast VM boot
for unit in systemd-networkd-wait-online.service apt-daily.timer apt-daily-upgrade.timer man-db.timer e2scrub_reap.timer; do
  systemctl mask \"\${unit}\" 2>/dev/null || true
done
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -f /usr/share/icons/CyberDeck-HUD || true
fi
"

cat > "${SQ_ROOT}/etc/sddm.conf.d/cyberdeckos.conf" <<'EOF'
[Theme]
Current=breeze
CursorTheme=CyberDeck-Cursor

[Autologin]
User=whitehat
Session=plasmax11
Relogin=false
EOF

echo "[6/7] Installing Ultra-Modern CyberDeckOS BIOS (ISOLINUX) & UEFI (GRUB2) Boot UI (Zero Debian Text)..."
# Detect exact kernel & initrd filenames in ISO_ROOT/live
VMLINUZ_NAME="$(basename "$(ls -1 "${ISO_ROOT}/live/vmlinuz-"* | head -n 1)")"
INITRD_NAME="$(basename "$(ls -1 "${ISO_ROOT}/live/initrd.img-"* | head -n 1)")"
echo "Detected boot kernel: /live/${VMLINUZ_NAME} + /live/${INITRD_NAME}"

# Custom BIOS ISOLINUX Splash (640x480 PNG) & Modern Tactical Menu
cp -f "${WIN_CD}/desktop/boot/splash-bios-640x480.png" "${ISO_ROOT}/isolinux/splash.png"
cat > "${ISO_ROOT}/isolinux/isolinux.cfg" <<'EOF'
DEFAULT vesamenu.c32
PROMPT 0
TIMEOUT 50
MENU RESOLUTION 640 480
MENU BACKGROUND splash.png
MENU TITLE CYBERDECK OS // PROFESSIONAL v1.1.0 [BIOS TACTICAL BOOT]
MENU COLOR border       30;44   #4038ecff #00000000 std
MENU COLOR title        1;36;44 #ff38ecff #00000000 std
MENU COLOR sel          7;37;40 #ff030a14 #ff38ecff all
MENU COLOR unsel        37;44   #ffdff6ff #00000000 std
MENU COLOR help         36;40   #ff6aff9c #00000000 std
MENU COLOR timeout_msg  36;40   #ff6aff9c #00000000 std
MENU COLOR timeout      1;32;40 #ff6aff9c #00000000 std
MENU COLOR tabmsg       36;40   #ff8ccae0 #00000000 std
MENU VSHIFT 6
MENU ROWS 6
MENU TABMSGROW 18
MENU CMDLINEROW 19
MENU TIMEOUTROW 16
MENU HELPMSGROW 21
MENU TABMSG Press [TAB] to edit kernel parameters — User: whitehat / Pass: admin

INCLUDE live.cfg
EOF

cat > "${ISO_ROOT}/isolinux/live.cfg" <<EOF
LABEL cyberdeck-live
  MENU LABEL ^1. BOOT CYBERDECK OS v1.1.0 [FAST LIVE SESSION]
  MENU DEFAULT
  LINUX /live/${VMLINUZ_NAME}
  INITRD /live/${INITRD_NAME}
  APPEND boot=live components quiet splash fastboot hostname=cyberdeckos username=whitehat locales=en_US.UTF-8 keyboard-layouts=us

LABEL cyberdeck-toram
  MENU LABEL ^2. BOOT CYBERDECK OS v1.1.0 [TURBO RAM-ONLY MODE]
  LINUX /live/${VMLINUZ_NAME}
  INITRD /live/${INITRD_NAME}
  APPEND boot=live components toram quiet splash fastboot hostname=cyberdeckos username=whitehat locales=en_US.UTF-8 keyboard-layouts=us

LABEL cyberdeck-safe
  MENU LABEL ^3. BOOT CYBERDECK OS v1.1.0 [SAFE GRAPHICS MODE]
  LINUX /live/${VMLINUZ_NAME}
  INITRD /live/${INITRD_NAME}
  APPEND boot=live components nomodeset hostname=cyberdeckos username=whitehat locales=en_US.UTF-8 keyboard-layouts=us
EOF

# Custom UEFI GRUB2 Splash (1024x768 PNG) & Modern Tactical Menu (ZERO Debian text!)
cp -f "${WIN_CD}/desktop/boot/splash-uefi-1024x768.png" "${ISO_ROOT}/boot/grub/splash.png"
cat > "${ISO_ROOT}/boot/grub/grub.cfg" <<EOF
set default=0
set timeout=5
insmod all_video
insmod gfxterm
insmod png
set gfxmode=1024x768,auto
set gfxpayload=keep
terminal_output gfxterm
background_image /boot/grub/splash.png

set menu_color_normal=light-cyan/black
set menu_color_highlight=black/light-cyan
set color_normal=light-cyan/black
set color_highlight=black/light-cyan

menuentry "  > CYBERDECK OS PROFESSIONAL v1.1.0  [FAST LIVE SESSION]" {
  linux /live/${VMLINUZ_NAME} boot=live components quiet splash fastboot hostname=cyberdeckos username=whitehat locales=en_US.UTF-8 keyboard-layouts=us
  initrd /live/${INITRD_NAME}
}

menuentry "  > CYBERDECK OS PROFESSIONAL v1.1.0  [TURBO RAM-ONLY MODE]" {
  linux /live/${VMLINUZ_NAME} boot=live components toram quiet splash fastboot hostname=cyberdeckos username=whitehat locales=en_US.UTF-8 keyboard-layouts=us
  initrd /live/${INITRD_NAME}
}

menuentry "  > CYBERDECK OS PROFESSIONAL v1.1.0  [SAFE GRAPHICS / NOMODESET]" {
  linux /live/${VMLINUZ_NAME} boot=live components nomodeset hostname=cyberdeckos username=whitehat locales=en_US.UTF-8 keyboard-layouts=us
  initrd /live/${INITRD_NAME}
}

menuentry "  > SYSTEM REBOOT" {
  reboot
}

menuentry "  > SYSTEM SHUTDOWN" {
  halt
}
EOF

echo "[7/7] Repacking zstd SquashFS & Rebuilding Hybrid BIOS+UEFI CyberDeckOS.iso v1.1.0..."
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
  -V "CYBERDECKOS_V1_1_0" \
  -A "CyberDeckOS PROFESSIONAL v1.1.0" \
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
echo "[DONE] CyberDeckOS PROFESSIONAL v1.1.1 staged at ${OUT_ISO} (ready for Windows copy via \\wsl.localhost\\CyberDeckOS)"
