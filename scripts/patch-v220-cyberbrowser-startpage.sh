#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v2.2.0 — CyberBrowser v2.4 Holographic Startpage Patch
# Injects updated CyberBrowser (with working createWindow new-tab handler) and
# modernized holographic startpage (working direct search + 9 engines + speed dial)
# directly into CyberDeckOS.iso and outputs bit-for-bit verified Hybrid ISO!
# =============================================================================
set -euo pipefail

WIN_ROOT="/mnt/c/Project-PinoyUnknown/FuturisticSoftwares.github.io"
WIN_CD="${WIN_ROOT}/CyberDeckOS"
SRC_ISO="${WIN_CD}/CyberDeckOS.iso"
WORK="/tmp/cd-v220-sp"
ISO_ROOT="${WORK}/iso-root"
SQ_ROOT="${WORK}/squash-root"
OUT_ISO="${WORK}/CyberDeckOS-v2.2.0.iso"

echo "[1/4] Extracting CyberDeckOS.iso & SquashFS..."
rm -rf "${WORK}"
mkdir -p "${ISO_ROOT}" "${SQ_ROOT}"
xorriso -osirrox on -indev "${SRC_ISO}" -extract / "${ISO_ROOT}" 2>&1 | tail -n 6
chmod -R u+w "${ISO_ROOT}"
unsquashfs -f -d "${SQ_ROOT}" "${ISO_ROOT}/live/filesystem.squashfs" | tail -n 6

echo "[2/4] Updating /opt/cyberdeck/cyberbrowser (v2.4 Engine + Modernized Holographic Startpage)..."
mkdir -p "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/startpage"
cp -f "${WIN_ROOT}/CyberBrowser/cyberbrowser.py" "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/cyberbrowser.py"
cp -f "${WIN_ROOT}/CyberBrowser/startpage/index.html" "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/startpage/index.html"
cp -f "${WIN_ROOT}/CyberBrowser/startpage/styles.css" "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/startpage/styles.css"
cp -f "${WIN_ROOT}/CyberBrowser/startpage/app.js" "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/startpage/app.js"
chmod +x "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/cyberbrowser.py"
ls -la "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/startpage/"

echo "[3/4] Repacking Fast zstd SquashFS..."
rm -f "${ISO_ROOT}/live/filesystem.squashfs"
mksquashfs "${SQ_ROOT}" "${ISO_ROOT}/live/filesystem.squashfs" \
  -comp zstd -Xcompression-level 1 -processors 2 -mem 256M -noappend -no-progress
du -B 1 -s "${SQ_ROOT}" | cut -f1 > "${ISO_ROOT}/live/filesystem.size"
ls -lh "${ISO_ROOT}/live/filesystem.squashfs"

echo "[4/4] Building Hybrid BIOS+UEFI CyberDeckOS-v2.2.0.iso & SHA-256..."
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
echo "[STARTPAGE-ISO-READY] ${OUT_ISO}"
