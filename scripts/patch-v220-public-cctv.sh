#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v2.2.0 — CyberDeck-PUBLIC-CCTV v2.0 (SpoofingBrowser
# Multi-Grid 1x1 to 13x13 Live International CCTV & Traffic HUD) ISO Patch
# =============================================================================
set -euo pipefail

WIN_ROOT="/mnt/c/Project-PinoyUnknown/FuturisticSoftwares.github.io"
WIN_CD="${WIN_ROOT}/CyberDeckOS"
SRC_ISO="${WIN_CD}/CyberDeckOS.iso"
WORK="/tmp/cd-v220-cctv"
ISO_ROOT="${WORK}/iso-root"
SQ_ROOT="${WORK}/squash-root"
OUT_ISO="${WORK}/CyberDeckOS-v2.2.0.iso"

echo "[1/4] Extracting CyberDeckOS.iso & SquashFS..."
rm -rf "${WORK}"
mkdir -p "${ISO_ROOT}" "${SQ_ROOT}"
xorriso -osirrox on -indev "${SRC_ISO}" -extract / "${ISO_ROOT}" 2>&1 | tail -n 6
chmod -R u+w "${ISO_ROOT}"
unsquashfs -f -d "${SQ_ROOT}" "${ISO_ROOT}/live/filesystem.squashfs" | tail -n 6

echo "[2/4] Installing CyberDeck-PUBLIC-CCTV v2.0 (SpoofingBrowser 13x13 Multi-Grid + Circuit HUD)..."
rm -rf "${SQ_ROOT}/opt/cyberdeck/public-cctv"
mkdir -p "${SQ_ROOT}/opt/cyberdeck/public-cctv/assets/hud"
cp -f "${WIN_ROOT}/CyberDeck-PUBLIC-CCTV/cyberdeck_cctv.py" "${SQ_ROOT}/opt/cyberdeck/public-cctv/cyberdeck_cctv.py"
cp -f "${WIN_ROOT}/CyberDeck-PUBLIC-CCTV/index.html" "${SQ_ROOT}/opt/cyberdeck/public-cctv/index.html"
cp -f "${WIN_ROOT}/CyberDeck-PUBLIC-CCTV/README.md" "${SQ_ROOT}/opt/cyberdeck/public-cctv/README.md"
cp -f "${WIN_ROOT}/CyberDeck-PUBLIC-CCTV/assets/hud/fs-square-frame.png" "${SQ_ROOT}/opt/cyberdeck/public-cctv/assets/hud/fs-square-frame.png"
chmod +x "${SQ_ROOT}/opt/cyberdeck/public-cctv/cyberdeck_cctv.py"

cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-cctv" <<'EOF'
#!/usr/bin/env bash
export QT_QPA_PLATFORM=xcb
export QTWEBENGINE_CHROMIUM_FLAGS="--no-sandbox --autoplay-policy=no-user-gesture-required"
exec python3 /opt/cyberdeck/public-cctv/cyberdeck_cctv.py "$@"
EOF
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-cctv"

# Update Desktop & Menu description to reflect 13x13 Multi-Grid Live International CCTV HUD
cat > "${SQ_ROOT}/etc/skel/Desktop/05-public-cctv.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=05 Public CCTV Live
Comment=Live International Multi-Grid 1x1–13x13 Traffic, Public Webcam & Space CCTV HUD
Exec=/usr/local/bin/cyberdeck-cctv
Icon=wireshark
StartupWMClass=05-public-cctv
Terminal=false
Categories=X-CyberDeck-OSINT;X-CyberDeck-Spoofing;Network;Utility;
EOF
chmod +x "${SQ_ROOT}/etc/skel/Desktop/05-public-cctv.desktop"
cp -f "${SQ_ROOT}/etc/skel/Desktop/05-public-cctv.desktop" "${SQ_ROOT}/home/whitehat/Desktop/05-public-cctv.desktop"
cp -f "${SQ_ROOT}/etc/skel/Desktop/05-public-cctv.desktop" "${SQ_ROOT}/usr/share/applications/05-public-cctv.desktop"
chown -R 1000:1000 "${SQ_ROOT}/home/whitehat/Desktop/05-public-cctv.desktop" 2>/dev/null || true
ls -la "${SQ_ROOT}/opt/cyberdeck/public-cctv/" "${SQ_ROOT}/opt/cyberdeck/public-cctv/assets/hud/"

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
echo "[CCTV-ISO-READY] ${OUT_ISO}"
