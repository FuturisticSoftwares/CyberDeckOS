#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v2.3.1 — Reproducible Hybrid BIOS+UEFI ISO Remaster
# Bakes ALL latest upgrades directly into CyberDeckOS.iso:
#   • CYBER // ANONYMOUS MODE v3.5.0 (Debian 13 nf_tables 0-Leak + QUIC/WebRTC Block + Auto-Engage Multi-ID)
#   • CyberDeck VPN, WireGuard & CloudWARP Hub v1.1.0 (Import/Paste .conf + 1-Click Free WG-WARP .conf + Verify Live IP)
#   • Full Administrator / Passwordless Root Privilege Profile (NOPASSWD sudo, Polkit Admin, Run-as-Root, 24 Root Terminal)
#   • CyberBrowser v3.0.0 HYPER-TURBO (O(1) 150+ Ad/Tracker Blocker, 256MB Cache, GPU Rasterization, Smart HTTP/3 QUIC)
#   • Universal Hardware Drivers v2.0.0 (Intel/AMD/NVIDIA/VM GPU + Wi-Fi/Realtek/Intel/Broadcom/MediaTek + Bluetooth + SOF Audio + Microcode)
#   • CachyOS-Exceeding Performance Stack v2.0.0 (TCP BBR + FQ + MGLRU + zstd ZRAM 75% + Split-Lock Off + I/O Schedulers)
#   • Latest GOD'S EYE v13.14 3D Earth & Free Public GPS Voice Navigator
#
# Run on Linux / WSL2 Debian or inside CyberDeckOS BuildLab VM:
#   sudo bash scripts/build-cyberdeckos-v2.3.1-iso-remaster.sh
# =============================================================================
set -euo pipefail

if [[ "$(id -u)" -ne 0 ]]; then
  exec sudo bash "$0" "$@"
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CD_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
WORKSPACE_ROOT="$(cd "${CD_ROOT}/.." && pwd)"
SRC_ISO="${1:-${CD_ROOT}/CyberDeckOS.iso}"
WORK="/tmp/cyberdeckos-remaster-v231"
ISO_ROOT="${WORK}/iso-root"
SQ_ROOT="${WORK}/squash-root"
OUT_ISO="${WORK}/CyberDeckOS-v2.3.1.iso"

for tool in xorriso unsquashfs mksquashfs sha256sum; do
  if ! command -v "${tool}" >/dev/null 2>&1; then
    echo "[ERROR] Missing required ISO remaster tool: ${tool}" >&2
    echo "        Install via: sudo apt install -y xorriso squashfs-tools" >&2
    exit 1
  fi
done

if [[ ! -f "${SRC_ISO}" ]]; then
  echo "[ERROR] Base CyberDeckOS.iso not found at: ${SRC_ISO}" >&2
  exit 1
fi

echo "========================================================================"
echo "  CYBERDECK OS v2.3.1 // REPRODUCIBLE HYBRID BIOS+UEFI ISO REMASTER"
echo "  Base ISO : ${SRC_ISO}"
echo "========================================================================"

rm -rf "${WORK}"
mkdir -p "${ISO_ROOT}" "${SQ_ROOT}"

echo "[1/6] Extracting base ISO & SquashFS..."
xorriso -osirrox on -indev "${SRC_ISO}" -extract / "${ISO_ROOT}" 2>&1 | tail -n 5
chmod -R u+w "${ISO_ROOT}"
unsquashfs -f -d "${SQ_ROOT}" "${ISO_ROOT}/live/filesystem.squashfs" | tail -n 5

echo "[2/6] Injecting CyberDeckOS v2.3.1 Core Apps, Anonymous v3.5, WireGuard/WARP v1.1 & CyberBrowser v3.0 Turbo..."
mkdir -p \
  "${SQ_ROOT}/opt/cyberdeck/cyber-anonymous-mode" \
  "${SQ_ROOT}/opt/cyberdeck/vpn-hub" \
  "${SQ_ROOT}/opt/cyberdeck/cyberbrowser" \
  "${SQ_ROOT}/etc/sudoers.d" \
  "${SQ_ROOT}/etc/polkit-1/rules.d" \
  "${SQ_ROOT}/etc/wireguard" \
  "${SQ_ROOT}/etc/sysctl.d" \
  "${SQ_ROOT}/etc/modules-load.d" \
  "${SQ_ROOT}/etc/udev/rules.d" \
  "${SQ_ROOT}/usr/share/kio/servicemenus" \
  "${SQ_ROOT}/usr/share/applications" \
  "${SQ_ROOT}/etc/skel/Desktop"

cp -rf "${CD_ROOT}/apps/cyber-anonymous-mode/." "${SQ_ROOT}/opt/cyberdeck/cyber-anonymous-mode/"
sed -i 's/\r$//' "${SQ_ROOT}/opt/cyberdeck/cyber-anonymous-mode/cyber-anonymous-mode.sh"
chmod +x "${SQ_ROOT}/opt/cyberdeck/cyber-anonymous-mode/cyber-anonymous-mode.sh" "${SQ_ROOT}/opt/cyberdeck/cyber-anonymous-mode/cyber_anonymous_gui.py"
ln -sf /opt/cyberdeck/cyber-anonymous-mode/cyber-anonymous-mode.sh "${SQ_ROOT}/usr/local/bin/cyber-anonymous"

cp -rf "${CD_ROOT}/apps/cyberdeck-vpn/." "${SQ_ROOT}/opt/cyberdeck/vpn-hub/"
sed -i 's/\r$//' "${SQ_ROOT}/opt/cyberdeck/vpn-hub/cyberdeck-vpn.sh"
chmod +x "${SQ_ROOT}/opt/cyberdeck/vpn-hub/cyberdeck-vpn.sh" "${SQ_ROOT}/opt/cyberdeck/vpn-hub/cyberdeck_vpn_gui.py"
ln -sf /opt/cyberdeck/vpn-hub/cyberdeck-vpn.sh "${SQ_ROOT}/usr/local/bin/cyberdeck-vpn"
ln -sf /opt/cyberdeck/vpn-hub/cyberdeck-vpn.sh "${SQ_ROOT}/usr/local/bin/cloudwarp"

cp -f "${CD_ROOT}/scripts/cyberdeck-update.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-update"
cp -f "${CD_ROOT}/scripts/cyberdeck-gpu-autodriver.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-gpu-detect"
cp -f "${CD_ROOT}/backend/cyberdeck-optimize.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-optimize"
sed -i 's/\r$//' "${SQ_ROOT}/usr/local/bin/cyberdeck-update" "${SQ_ROOT}/usr/local/bin/cyberdeck-gpu-detect" "${SQ_ROOT}/usr/local/bin/cyberdeck-optimize"
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-update" "${SQ_ROOT}/usr/local/bin/cyberdeck-gpu-detect" "${SQ_ROOT}/usr/local/bin/cyberdeck-optimize"

if [[ -f "${WORKSPACE_ROOT}/CyberBrowser/cyberbrowser.py" ]]; then
  cp -f "${WORKSPACE_ROOT}/CyberBrowser/cyberbrowser.py" "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/cyberbrowser.py"
  chmod +x "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/cyberbrowser.py"
  [[ -d "${WORKSPACE_ROOT}/CyberBrowser/startpage" ]] && cp -rf "${WORKSPACE_ROOT}/CyberBrowser/startpage" "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/"
fi

echo "[3/6] Baking Full Administrator Root Profile, BBR+FQ+MGLRU+zstd-ZRAM & Drivers into SquashFS..."
cat > "${SQ_ROOT}/etc/sudoers.d/99-cyberdeck-admin" <<'EOF'
Defaults env_keep += "DISPLAY XAUTHORITY WAYLAND_DISPLAY XDG_RUNTIME_DIR QT_QPA_PLATFORM DBUS_SESSION_BUS_ADDRESS"
whitehat ALL=(ALL:ALL) NOPASSWD: ALL
cyberdeck ALL=(ALL:ALL) NOPASSWD: ALL
%sudo ALL=(ALL:ALL) NOPASSWD: ALL
%wheel ALL=(ALL:ALL) NOPASSWD: ALL
EOF
chmod 0440 "${SQ_ROOT}/etc/sudoers.d/99-cyberdeck-admin"

cat > "${SQ_ROOT}/etc/polkit-1/rules.d/49-cyberdeck-admin.rules" <<'EOF'
polkit.addRule(function(action, subject) {
    if (subject.isInGroup("sudo") || subject.isInGroup("wheel") || subject.user === "whitehat" || subject.user === "cyberdeck") {
        return polkit.Result.YES;
    }
});
EOF
chmod 0644 "${SQ_ROOT}/etc/polkit-1/rules.d/49-cyberdeck-admin.rules"

printf 'tcp_bbr\nzram\n' > "${SQ_ROOT}/etc/modules-load.d/99-cyberdeck-turbo.conf"

mount --bind /dev "${SQ_ROOT}/dev"
mount --bind /dev/pts "${SQ_ROOT}/dev/pts"
mount -t proc proc "${SQ_ROOT}/proc"
mount -t sysfs sysfs "${SQ_ROOT}/sys"
cp -f /etc/resolv.conf "${SQ_ROOT}/etc/resolv.conf" || true
trap 'umount -lf "${SQ_ROOT}/sys" "${SQ_ROOT}/proc" "${SQ_ROOT}/dev/pts" "${SQ_ROOT}/dev" 2>/dev/null || true' EXIT

echo "[4/6] Updating Hardware Drivers, Firmware & Performance Packages inside Chroot..."
chroot "${SQ_ROOT}" /usr/bin/env -i HOME=/root PATH=/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin DEBIAN_FRONTEND=noninteractive bash -c '
set -euo pipefail
/usr/local/bin/cyberdeck-optimize --fast || true
apt-get update -qq || true
for pkg in firmware-linux firmware-iwlwifi firmware-realtek firmware-atheros firmware-brcm80211 firmware-mediatek firmware-sof-signed bluez-firmware intel-microcode amd64-microcode irqbalance earlyoom preload wireguard-tools openvpn openresolv tor-geoipdb; do
  apt-cache show "$pkg" >/dev/null 2>&1 && apt-get install -y --no-install-recommends "$pkg" || true
done
apt-get clean
rm -rf /var/lib/apt/lists/*
'
umount -lf "${SQ_ROOT}/sys" "${SQ_ROOT}/proc" "${SQ_ROOT}/dev/pts" "${SQ_ROOT}/dev" 2>/dev/null || true
trap - EXIT

echo "[5/6] Repacking zstd SquashFS & Hybrid BIOS+UEFI Bootable CyberDeckOS.iso..."
rm -f "${ISO_ROOT}/live/filesystem.squashfs"
mksquashfs "${SQ_ROOT}" "${ISO_ROOT}/live/filesystem.squashfs" -comp zstd -Xcompression-level 12 -b 1M -noappend

xorriso -as mkisofs \
  -iso-level 3 \
  -full-iso9660-filenames \
  -volid "CYBERDECKOS_231" \
  -eltorito-boot isolinux/isolinux.bin \
  -eltorito-catalog isolinux/boot.cat \
  -no-emul-boot -boot-load-size 4 -boot-info-table \
  -isohybrid-mbr /usr/lib/ISOLINUX/isohdpfx.bin \
  -eltorito-alt-boot \
  -e boot/grub/efi.img \
  -no-emul-boot -isohybrid-gpt-basdat \
  -output "${OUT_ISO}" \
  "${ISO_ROOT}"

echo "[6/6] Writing CyberDeckOS.iso + Verified SHA-256..."
cp -f "${OUT_ISO}" "${CD_ROOT}/CyberDeckOS.iso"
(cd "${CD_ROOT}" && sha256sum CyberDeckOS.iso > CyberDeckOS.iso.sha256)
rm -rf "${WORK}"
cat "${CD_ROOT}/CyberDeckOS.iso.sha256"
echo "[DONE] CyberDeckOS v2.3.1 ISO Remaster Complete!"
