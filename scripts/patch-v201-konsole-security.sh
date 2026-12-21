#!/usr/bin/env bash
set -euo pipefail

WIN_ROOT="/mnt/c/Project-PinoyUnknown/FuturisticSoftwares.github.io"
WIN_CD="${WIN_ROOT}/CyberDeckOS"
WORK="/tmp/cd-v201-build"
ISO_ROOT="${WORK}/iso-root"
SQ_ROOT="${WORK}/squash-root"
OUT_ISO="${WORK}/CyberDeckOS-v2.0.1.iso"

echo "[1/3] Injecting WHITEHATDEV PowerShell-Style Konsole Glass Theme, Prompt & Extra Kernel Hardening..."
sed -i 's/\r$//' \
  "${WIN_CD}/desktop/terminal/cyberdeck-banner.sh" \
  "${WIN_CD}/desktop/terminal/CyberDeckOS.colorscheme" \
  "${WIN_CD}/desktop/terminal/CyberDeckOS.profile" \
  "${WIN_CD}/scripts/cyberdeck-update.sh"

# Hardened Kernel & Network Security Sysctl + Performance
cat > "${SQ_ROOT}/etc/sysctl.d/99-cyberdeckos-perf.conf" <<'EOF'
# Performance & Desktop Responsiveness
vm.swappiness=20
vm.vfs_cache_pressure=50
vm.dirty_ratio=10
vm.dirty_background_ratio=5
kernel.sched_autogroup_enabled=1
# Zero-Trust Kernel & Network Security Hardening
kernel.kptr_restrict=1
kernel.dmesg_restrict=1
kernel.yama.ptrace_scope=1
fs.protected_hardlinks=1
fs.protected_symlinks=1
fs.suid_dumpable=0
net.ipv4.tcp_syncookies=1
net.ipv4.conf.all.rp_filter=1
net.ipv4.conf.default.rp_filter=1
net.ipv4.conf.all.accept_redirects=0
net.ipv4.conf.default.accept_redirects=0
net.ipv4.conf.all.send_redirects=0
net.ipv6.conf.all.accept_redirects=0
EOF

# WHITEHATDEV PowerShell-Matched Translucent Dark Konsole + Universal Bash Banner
mkdir -p "${SQ_ROOT}/usr/share/konsole" "${SQ_ROOT}/etc/skel/.local/share/konsole" "${SQ_ROOT}/etc/profile.d"
cp -f "${WIN_CD}/desktop/terminal/cyberdeck-banner.sh" "${SQ_ROOT}/etc/profile.d/cyberdeck-banner.sh"
chmod +x "${SQ_ROOT}/etc/profile.d/cyberdeck-banner.sh"
cp -f "${WIN_CD}/desktop/terminal/CyberDeckOS.colorscheme" "${SQ_ROOT}/usr/share/konsole/"
cp -f "${WIN_CD}/desktop/terminal/CyberDeckOS.profile" "${SQ_ROOT}/usr/share/konsole/"
cp -f "${WIN_CD}/desktop/terminal/CyberDeckOS.colorscheme" "${SQ_ROOT}/etc/skel/.local/share/konsole/"
cp -f "${WIN_CD}/desktop/terminal/CyberDeckOS.profile" "${SQ_ROOT}/etc/skel/.local/share/konsole/"
cp -f "${WIN_CD}/scripts/cyberdeck-update.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-update"
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-update"

cat > "${SQ_ROOT}/etc/skel/.config/konsolerc" <<'EOF'
[Desktop Entry]
DefaultProfile=CyberDeckOS.profile

[KonsoleWindow]
ShowMenuBarByDefault=false

[MainWindow]
MenuBar=Disabled
ToolBarsMovable=Disabled

[TabBar]
TabBarVisibility=ShowTabBarWhenNeeded
EOF

# Ensure BOTH login and non-login interactive bash shells load the WHITEHATDEV banner & prompt
grep -q 'cyberdeck-banner.sh' "${SQ_ROOT}/etc/bash.bashrc" 2>/dev/null || \
  echo '[[ -f /etc/profile.d/cyberdeck-banner.sh ]] && source /etc/profile.d/cyberdeck-banner.sh' >> "${SQ_ROOT}/etc/bash.bashrc"
grep -q 'cyberdeck-banner.sh' "${SQ_ROOT}/etc/skel/.bashrc" 2>/dev/null || \
  echo '[[ -f /etc/profile.d/cyberdeck-banner.sh ]] && source /etc/profile.d/cyberdeck-banner.sh' >> "${SQ_ROOT}/etc/skel/.bashrc"

# Desktop Icons = SMALL (iconSize=1, DesktopIcons Size=32) + Left Vertical Column + KScreen 1920x1080 (16:9)
mkdir -p "${SQ_ROOT}/usr/share/plasma/shells/org.kde.plasma.desktop/contents/updates"
cat > "${SQ_ROOT}/usr/share/plasma/shells/org.kde.plasma.desktop/contents/updates/99-cyberdeck-left-icons.js" <<'EOF'
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    var d = allDesktops[i];
    d.currentConfigGroup = ["General"];
    d.writeConfig("arrangement", 1);
    d.writeConfig("alignment", 0);
    d.writeConfig("iconSize", 1);
    d.writeConfig("sortMode", 0);
    d.writeConfig("sortDesc", false);
}
EOF

grep -q '^\[DesktopIcons\]' "${SQ_ROOT}/etc/skel/.config/kdeglobals" 2>/dev/null || cat >> "${SQ_ROOT}/etc/skel/.config/kdeglobals" <<'EOF'

[DesktopIcons]
Size=32
EOF

# Persist 1920x1080 (16:9) in BOTH xrandr & KDE Display Configuration (kscreen-doctor)
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-auto-init" <<'EOF'
#!/usr/bin/env bash
rm -f "${HOME}/Desktop/calamares-install-debian.desktop" "${HOME}/Desktop/install-debian.desktop" 2>/dev/null || true

apply_1080p() {
  local out=""
  if command -v xrandr >/dev/null 2>&1 && [[ -n "${DISPLAY:-}" ]]; then
    out="$(xrandr --query 2>/dev/null | awk '/ connected/{print $1; exit}')"
    if [[ -n "${out}" ]]; then
      if ! xrandr --query 2>/dev/null | grep -q "1920x1080"; then
        MODELINE="$(cvt 1920 1080 60 2>/dev/null | awk '/Modeline/{$1=""; print}' | sed 's/^ //')"
        MODE_NAME="$(echo "${MODELINE}" | awk '{print $1}' | tr -d '"')"
        [[ -n "${MODE_NAME}" ]] && xrandr --newmode ${MODELINE} 2>/dev/null || true
        [[ -n "${MODE_NAME}" ]] && xrandr --addmode "${out}" "${MODE_NAME}" 2>/dev/null || true
        xrandr --output "${out}" --mode "${MODE_NAME:-1920x1080}" --primary 2>/dev/null || true
      else
        xrandr --output "${out}" --mode 1920x1080 --primary 2>/dev/null || true
      fi
    fi
  fi
  if command -v kscreen-doctor >/dev/null 2>&1; then
    [[ -n "${out}" ]] && kscreen-doctor "output.${out}.mode.1920x1080@60" 2>/dev/null || true
    kscreen-doctor output.1.mode.1920x1080@60 2>/dev/null || true
  fi
}

apply_1080p
(sleep 3 && apply_1080p) &

# Auto-detect & unmute PipeWire / PulseAudio / ALSA Audio Drivers (85% vol)
/usr/local/bin/cyberdeck-audio-init || true

# Apply CyberDeckOS PlasmaStyle, ColorScheme, 4K Wallpaper, Small Desktop Icons, Locked HUD Icons & Cursor once
FLAG="${HOME}/.config/.cyberdeck-v201-applied"
if [[ ! -f "${FLAG}" ]]; then
  sleep 1.5
  command -v plasma-apply-desktoptheme >/dev/null 2>&1 && plasma-apply-desktoptheme CyberDeckOS-PlasmaStyle || true
  command -v plasma-apply-colorscheme >/dev/null 2>&1 && plasma-apply-colorscheme CyberDeckCryoCyan || true
  command -v plasma-apply-wallpaperimage >/dev/null 2>&1 && plasma-apply-wallpaperimage /usr/share/backgrounds/cyberdeckos/cyberdeck-cryo-earth.jpg || true
  command -v plasma-apply-cursortheme >/dev/null 2>&1 && plasma-apply-cursortheme CyberDeck-Cursor || true
  if command -v kwriteconfig6 >/dev/null 2>&1; then
    kwriteconfig6 --file kdeglobals --group Icons --key Theme CyberDeck-HUD || true
    kwriteconfig6 --file kdeglobals --group DesktopIcons --key Size 32 || true
  fi
  mkdir -p "${HOME}/.config"
  touch "${FLAG}"
fi
EOF
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-auto-init"

# Sync cleanly into /home/whitehat inside chroot
chroot "${SQ_ROOT}" /usr/bin/env -i PATH=/usr/sbin:/usr/bin:/sbin:/bin bash -c "
set -euo pipefail
cp -a /etc/skel/. /home/whitehat/
chown -R whitehat:whitehat /home/whitehat
chmod +x /home/whitehat/Desktop/*.desktop 2>/dev/null || true
"

echo "[2/3] Repacking Fast zstd SquashFS..."
rm -f "${ISO_ROOT}/live/filesystem.squashfs"
mksquashfs "${SQ_ROOT}" "${ISO_ROOT}/live/filesystem.squashfs" \
  -comp zstd -Xcompression-level 1 -processors 2 -mem 256M -noappend -no-progress
du -B 1 -s "${SQ_ROOT}" | cut -f1 > "${ISO_ROOT}/live/filesystem.size"
ls -lh "${ISO_ROOT}/live/filesystem.squashfs"

echo "[3/3] Building Final Hybrid BIOS+UEFI CyberDeckOS-v2.0.1.iso..."
(cd "${ISO_ROOT}" && find . -type f ! -name 'md5sum.txt' ! -path './isolinux/*' -print0 | xargs -0 md5sum > md5sum.txt)

ISOHDPFX="/usr/lib/ISOLINUX/isohdpfx.bin"
xorriso -as mkisofs \
  -R -r -J -joliet-long -l \
  -iso-level 3 \
  -V "CYBERDECKOS_V2_0_1" \
  -A "CyberDeckOS PROFESSIONAL v2.0.1" \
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
echo "[FINAL-READY] ${OUT_ISO}"
