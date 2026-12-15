#!/usr/bin/env bash
# CyberDeckOS — Reproducible Debian KDE Plasma Live ISO Prototype Builder
# Repo: https://github.com/FuturisticSoftwares/CyberDeckOS
# Run on a Debian 12/13 (amd64) build host with `live-build` installed.

set -euo pipefail

BUILD_DIR="${1:-./build-iso}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROTO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

echo "=================================================================="
echo "  FUTURISTIC SOFTWARES // CYBERDECK OS (DEBIAN KDE PROTOTYPE)"
echo "=================================================================="

mkdir -p "${BUILD_DIR}"
cd "${BUILD_DIR}"

lb clean --purge || true
lb config \
  --distribution bookworm \
  --architectures amd64 \
  --archive-areas "main contrib non-free non-free-firmware" \
  --debian-installer live \
  --iso-application "CyberDeckOS" \
  --iso-publisher "FuturisticSoftwares (Team White Hat)" \
  --iso-volume "CYBERDECKOS_LIVE" \
  --bootappend-live "boot=live components quiet splash hostname=cyberdeckos username=whitehat"

mkdir -p config/package-lists config/includes.chroot/etc/skel/.config/conky
cp "${PROTO_DIR}/packages.list" config/package-lists/cyberdeckos.list.chroot
cp "${PROTO_DIR}/conky/cyberdeck-hud.conkyrc" config/includes.chroot/etc/skel/.config/conky/cyberdeck-hud.conkyrc

echo "[OK] Configuration prepared in ${BUILD_DIR}."
echo "[INFO] Starting Debian live-build ISO assembly..."
lb build
echo "[DONE] CyberDeckOS Live ISO build completed."
