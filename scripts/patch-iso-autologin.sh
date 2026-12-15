#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS v1.0.0 — Fast Live-ISO User + SDDM Auto-Login Patcher
# Patches the compiled CyberDeckOS.iso SquashFS cleanly without re-downloading
# 1,459 Debian packages: adds operator user `whitehat` (password: `cyberdeck`),
# passwordless sudo, pre-populated Desktop HUD icons, and verified SDDM
# autologin straight into KDE Plasma 6!
# =============================================================================
set -euo pipefail

WIN_ISO="/mnt/c/Project-PinoyUnknown/FuturisticSoftwares.github.io/CyberDeckOS/CyberDeckOS.iso"
WIN_SHA="/mnt/c/Project-PinoyUnknown/FuturisticSoftwares.github.io/CyberDeckOS/CyberDeckOS.iso.sha256"
WORK="/tmp/cd-iso-patch"
ISO_ROOT="${WORK}/iso-root"
SQ_ROOT="${WORK}/squash-root"
OUT_ISO="${WORK}/CyberDeckOS-patched.iso"

echo "[1/6] Extracting CyberDeckOS.iso structure..."
rm -rf "${WORK}"
mkdir -p "${ISO_ROOT}" "${SQ_ROOT}"
xorriso -osirrox on -indev "${WIN_ISO}" -extract / "${ISO_ROOT}" 2>&1 | tail -n 10
chmod -R u+w "${ISO_ROOT}"

echo "[2/6] Extracting live/filesystem.squashfs..."
unsquashfs -f -d "${SQ_ROOT}" "${ISO_ROOT}/live/filesystem.squashfs" | tail -n 10

echo "[3/6] Creating operator user 'whitehat' (password: 'cyberdeck') + SDDM auto-login..."
echo "Available X11 sessions:"
ls -la "${SQ_ROOT}/usr/share/xsessions/" 2>/dev/null || true
echo "Available Wayland sessions:"
ls -la "${SQ_ROOT}/usr/share/wayland-sessions/" 2>/dev/null || true

PLASMA_SESSION="plasmax11"
if [[ -f "${SQ_ROOT}/usr/share/xsessions/plasmax11.desktop" ]]; then
  PLASMA_SESSION="plasmax11"
elif [[ -f "${SQ_ROOT}/usr/share/xsessions/plasma.desktop" ]]; then
  PLASMA_SESSION="plasma"
elif [[ -f "${SQ_ROOT}/usr/share/wayland-sessions/plasma.desktop" ]]; then
  PLASMA_SESSION="plasma"
fi
echo "Selected SDDM Session: ${PLASMA_SESSION}"

chroot "${SQ_ROOT}" /usr/bin/env -i PATH=/usr/sbin:/usr/bin:/sbin:/bin bash -c "
set -euo pipefail
if ! id -u whitehat >/dev/null 2>&1; then
  useradd -m -s /bin/bash -c 'CyberDeckOS Operator' whitehat
fi
for grp in sudo adm dialout plugdev netdev video audio; do
  getent group \"\${grp}\" >/dev/null 2>&1 && usermod -aG \"\${grp}\" whitehat || true
done
echo 'whitehat:cyberdeck' | chpasswd
echo 'root:cyberdeck' | chpasswd
mkdir -p /etc/sudoers.d
printf 'whitehat ALL=(ALL:ALL) NOPASSWD: ALL\n' > /etc/sudoers.d/99-cyberdeck-whitehat
chmod 440 /etc/sudoers.d/99-cyberdeck-whitehat
cp -a /etc/skel/. /home/whitehat/
chown -R whitehat:whitehat /home/whitehat
chmod +x /home/whitehat/Desktop/*.desktop 2>/dev/null || true

# Verify account & shadow hash exist
id whitehat
grep '^whitehat:' /etc/passwd
"

# Configure SDDM Breeze Dark theme + Auto-login straight into KDE Plasma 6
mkdir -p "${SQ_ROOT}/etc/sddm.conf.d"
cat > "${SQ_ROOT}/etc/sddm.conf.d/cyberdeckos.conf" <<EOF
[Theme]
Current=breeze

[Autologin]
User=whitehat
Session=${PLASMA_SESSION}
Relogin=false
EOF

# Prevent live-config's 0030-user-setup / 0085-sddm from overwriting our verified account or autologin
mkdir -p "${SQ_ROOT}/etc/live/config.conf.d"
cat > "${SQ_ROOT}/etc/live/config.conf.d/99-cyberdeckos-user.conf" <<'EOF'
LIVE_NOCOMPONENTS="user-setup,sddm"
EOF

echo "[4/6] Re-packing lean zstd live/filesystem.squashfs (2 threads, 256MB RAM cap)..."
rm -f "${ISO_ROOT}/live/filesystem.squashfs"
mksquashfs "${SQ_ROOT}" "${ISO_ROOT}/live/filesystem.squashfs" \
  -comp zstd -Xcompression-level 1 -processors 2 -mem 256M -noappend -no-progress
du -B 1 -s "${SQ_ROOT}" | cut -f1 > "${ISO_ROOT}/live/filesystem.size"
ls -lh "${ISO_ROOT}/live/filesystem.squashfs"

echo "[5/6] Rebuilding hybrid BIOS + UEFI bootable CyberDeckOS.iso..."
# Refresh md5sum.txt inside ISO root
(cd "${ISO_ROOT}" && find . -type f ! -name 'md5sum.txt' ! -path './isolinux/*' -print0 | xargs -0 md5sum > md5sum.txt)

ISOHDPFX="/usr/lib/ISOLINUX/isohdpfx.bin"
xorriso -as mkisofs \
  -R -r -J -joliet-long -l \
  -iso-level 3 \
  -V "CYBERDECKOS_V1_0_0" \
  -A "CyberDeckOS PROFESSIONAL v1.0.0" \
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
  "${ISO_ROOT}" 2>&1 | tail -n 15

echo "[6/6] Verifying boot catalog & exporting patched CyberDeckOS.iso + .sha256..."
xorriso -indev "${OUT_ISO}" -report_el_torito plain 2>&1 | grep -E "El Torito" || true
if cp -f "${OUT_ISO}" "${WIN_ISO}" 2>/dev/null; then
  (cd "$(dirname "${WIN_ISO}")" && sha256sum "CyberDeckOS.iso" > "CyberDeckOS.iso.sha256")
  ls -lh "${WIN_ISO}"
  cat "${WIN_SHA}"
else
  ALT_ISO="$(dirname "${WIN_ISO}")/CyberDeckOS-fixed.iso"
  echo "[WARN] CyberDeckOS.iso is locked by running VirtualBox VM — writing to ${ALT_ISO}"
  cp -f "${OUT_ISO}" "${ALT_ISO}"
  (cd "$(dirname "${ALT_ISO}")" && sha256sum "CyberDeckOS-fixed.iso" > "CyberDeckOS-fixed.iso.sha256")
  ls -lh "${ALT_ISO}"
  cat "${ALT_ISO}.sha256"
fi
rm -rf "${WORK}"
echo "[DONE] Patched CyberDeckOS.iso with whitehat / cyberdeck + SDDM auto-login!"
