#!/usr/bin/env bash
set -euo pipefail

WORK_DIR="/root/cyberdeck-build/live-build/work"
OUT_DIR="/root/cyberdeck-build/live-build/out"
VERSION="1.0.0"

echo "[1/5] Inspecting Debian 13 live-build binary_rootfs squashfs handler..."
tail -n +256 /usr/lib/live/build/binary_rootfs | head -n 95 || true

cd "${WORK_DIR}"
pkill -9 mksquashfs 2>/dev/null || true

echo "[2/5] Configuring low-RAM zstd SquashFS compression (2 threads, 256MB RAM cap)..."
# Check exact variable name used by live-build for squashfs compression
for cfg in config/binary config/chroot config/common; do
  if [[ -f "${cfg}" ]]; then
    sed -i 's/^LB_CHROOT_SQUASHFS_COMPRESSION_TYPE=.*/LB_CHROOT_SQUASHFS_COMPRESSION_TYPE="zstd"/' "${cfg}"
    sed -i 's/^LB_CHROOT_SQUASHFS_COMPRESSION_LEVEL=.*/LB_CHROOT_SQUASHFS_COMPRESSION_LEVEL="1"/' "${cfg}"
  fi
done
if ! grep -q '^LB_CHROOT_SQUASHFS_COMPRESSION_TYPE=' config/binary config/chroot config/common 2>/dev/null; then
  echo 'LB_CHROOT_SQUASHFS_COMPRESSION_TYPE="zstd"' >> config/binary
  echo 'LB_CHROOT_SQUASHFS_COMPRESSION_LEVEL="1"' >> config/binary
fi
# Reset LB_COMPRESSION in config/common back to none so live-build doesn't complain
sed -i 's/^LB_COMPRESSION=.*/LB_COMPRESSION="none"/' config/common 2>/dev/null || true

# Note: NO -comp here so it never conflicts with live-build's own -comp argument!
export MKSQUASHFS_OPTIONS="-processors 2 -mem 256M"
export DEBIAN_FRONTEND=noninteractive

# If binary_rootfs still hardcodes -comp xz (without LB_CHROOT_SQUASHFS_COMPRESSION_TYPE),
# pre-build binary/live/filesystem.squashfs directly with zstd and let lb binary finish bootloaders + ISO!
rm -f .build/binary_rootfs .build/binary_iso .build/binary_grub-efi .build/binary_syslinux .build/binary_disk .build/binary_checksums
rm -f binary/live/filesystem.squashfs live-image-*.hybrid.iso

if ! grep -q "LB_CHROOT_SQUASHFS_COMPRESSION_TYPE" /usr/lib/live/build/binary_rootfs; then
  echo "[3/5] Pre-building zstd filesystem.squashfs directly (low RAM, 2 cores)..."
  mkdir -p binary/live
  SRC_DIR="chroot"
  if [[ -d chroot/chroot/etc ]]; then
    SRC_DIR="chroot/chroot"
  fi
  mksquashfs "${SRC_DIR}" binary/live/filesystem.squashfs \
    -comp zstd -Xcompression-level 1 -processors 2 -mem 256M \
    -noappend -wildcards -e "boot/*" || true
  du -B 1 -s "${SRC_DIR}" | cut -f1 > binary/live/filesystem.size
  if [[ "${SRC_DIR}" == "chroot/chroot" ]]; then
    # Restore chroot cleanly just like live-build binary_rootfs does after squashfs
    lb chroot_prep remove all mode-archives-binary || true
    mv chroot/chroot chroot.tmp
    rm -rf chroot
    mv chroot.tmp chroot
  fi
  touch .build/binary_rootfs
  echo "[OK] Pre-built zstd SquashFS: $(ls -lh binary/live/filesystem.squashfs)"
else
  echo "[3/5] live-build natively supports LB_CHROOT_SQUASHFS_COMPRESSION_TYPE=zstd!"
fi

echo "[4/5] Running lb binary (kernel/initrd, BIOS syslinux, UEFI grub-efi, xorriso ISO)..."
mkdir -p "${OUT_DIR}"
lb binary 2>&1 | tee -a "${OUT_DIR}/build-${VERSION}-full-binary.log"

BUILT_ISO="$(ls -1 live-image-*.hybrid.iso 2>/dev/null | head -n 1 || true)"
if [[ -z "${BUILT_ISO}" || ! -f "${BUILT_ISO}" ]]; then
  echo "[ERROR] lb binary finished without producing live-image-*.hybrid.iso" >&2
  exit 1
fi

echo "[5/5] Finalizing CyberDeckOS.iso + SHA-256 checksum..."
mv -f "${BUILT_ISO}" "${OUT_DIR}/CyberDeckOS.iso"
(cd "${OUT_DIR}" && sha256sum "CyberDeckOS.iso" > "CyberDeckOS.iso.sha256")
ls -lh "${OUT_DIR}/CyberDeckOS.iso"
cat "${OUT_DIR}/CyberDeckOS.iso.sha256"
