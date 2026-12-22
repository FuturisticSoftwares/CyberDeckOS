#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL — Custom Signed Debian APT Repository Generator
# Builds a standards-compliant APT repository layout for:
#   dists/cyberdeck/main/binary-amd64
#   dists/cyberdeck/main/binary-arm64
#   pool/main/{kernels,gaming,security,tools,cyberdeckos-gui}
#   key/FS-Repo-Key.gpg
# Usage:
#   ./generate-fs-repo.sh [output_dir] [optional_gpg_key_id]
# =============================================================================
set -euo pipefail

OUT_DIR="${1:-./fs-apt-repo}"
GPG_KEY="${2:-}"

mkdir -p \
  "${OUT_DIR}/dists/cyberdeck/main/binary-amd64" \
  "${OUT_DIR}/dists/cyberdeck/main/binary-arm64" \
  "${OUT_DIR}/dists/cyberdeck/main/source" \
  "${OUT_DIR}/pool/main/kernels" \
  "${OUT_DIR}/pool/main/gaming" \
  "${OUT_DIR}/pool/main/security" \
  "${OUT_DIR}/pool/main/tools" \
  "${OUT_DIR}/pool/main/cyberdeckos-gui" \
  "${OUT_DIR}/key"

echo "[1/3] Indexing .deb packages in ${OUT_DIR}/pool/main..."
if command -v dpkg-scanpackages >/dev/null 2>&1; then
  (
    cd "${OUT_DIR}"
    dpkg-scanpackages --arch amd64 pool/main /dev/null > dists/cyberdeck/main/binary-amd64/Packages
    gzip -9kf dists/cyberdeck/main/binary-amd64/Packages
    dpkg-scanpackages --arch arm64 pool/main /dev/null > dists/cyberdeck/main/binary-arm64/Packages
    gzip -9kf dists/cyberdeck/main/binary-arm64/Packages
  )
else
  echo "[WARN] dpkg-scanpackages not installed (install dpkg-dev on Debian to index .deb files)."
  : > "${OUT_DIR}/dists/cyberdeck/main/binary-amd64/Packages"
  : > "${OUT_DIR}/dists/cyberdeck/main/binary-arm64/Packages"
fi

echo "[2/3] Generating APT Release metadata..."
DATE_RFC="$(date -Ru)"
cat > "${OUT_DIR}/dists/cyberdeck/Release" <<EOF
Origin: FuturisticSoftwares
Label: CyberDeckOS PROFESSIONAL
Suite: cyberdeck
Codename: cyberdeck
Version: 2.3
Architectures: amd64 arm64
Components: main
Description: CyberDeckOS Tuned Kernels, Gaming Stack, CyberSec Tools & Control Center
Date: ${DATE_RFC}
EOF

if command -v apt-ftparchive >/dev/null 2>&1; then
  (cd "${OUT_DIR}/dists/cyberdeck" && apt-ftparchive release . >> Release.tmp && mv Release.tmp Release) || true
fi

if [[ -n "${GPG_KEY}" ]] && command -v gpg >/dev/null 2>&1; then
  echo "[3/3] Signing Release with GPG key (${GPG_KEY})..."
  gpg --default-key "${GPG_KEY}" -abs -o "${OUT_DIR}/dists/cyberdeck/Release.gpg" "${OUT_DIR}/dists/cyberdeck/Release"
  gpg --default-key "${GPG_KEY}" --clearsign -o "${OUT_DIR}/dists/cyberdeck/InRelease" "${OUT_DIR}/dists/cyberdeck/Release"
  gpg --export --armor "${GPG_KEY}" > "${OUT_DIR}/key/FS-Repo-Key.gpg"
else
  echo "[3/3] Unsigned repo built (pass GPG key ID as 2nd arg to sign Release.gpg/InRelease)."
fi

echo "[DONE] CyberDeckOS Custom APT Repository ready at: ${OUT_DIR}"
