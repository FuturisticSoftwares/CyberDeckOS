#!/usr/bin/env bash
# =============================================================================
# CyberBrowser v1.0.0 — Standalone Package Builder (.deb + Portable .zip)
# Builds downloadable packages inside CyberDeckOS/apps/cyberbrowser/dist/
# =============================================================================
set -euo pipefail

VERSION="2.1.0"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
DIST_DIR="${SCRIPT_DIR}/dist"
STAGE_DEB="/tmp/cyberbrowser-deb-${VERSION}"
STAGE_ZIP="/tmp/cyberbrowser-portable-${VERSION}"

mkdir -p "${DIST_DIR}"
rm -rf "${STAGE_DEB}" "${STAGE_ZIP}"

# 1. Build Debian/Ubuntu/CyberDeckOS .deb installer package
mkdir -p \
  "${STAGE_DEB}/DEBIAN" \
  "${STAGE_DEB}/opt/cyberdeck/cyberbrowser" \
  "${STAGE_DEB}/usr/local/bin" \
  "${STAGE_DEB}/usr/share/applications" \
  "${STAGE_DEB}/usr/share/icons/hicolor/256x256/apps"

cp "${SCRIPT_DIR}/cyberbrowser.py" "${STAGE_DEB}/opt/cyberdeck/cyberbrowser/cyberbrowser.py"
cp -r "${SCRIPT_DIR}/startpage" "${STAGE_DEB}/opt/cyberdeck/cyberbrowser/"
cp "${SCRIPT_DIR}/launch-cyberbrowser.sh" "${STAGE_DEB}/usr/local/bin/cyberbrowser"
chmod 755 "${STAGE_DEB}/opt/cyberdeck/cyberbrowser/cyberbrowser.py" "${STAGE_DEB}/usr/local/bin/cyberbrowser"
cp "${SCRIPT_DIR}/cyberbrowser.desktop" "${STAGE_DEB}/usr/share/applications/cyberbrowser.desktop"
if [[ -f "${REPO_ROOT}/assets/icons-logos/hud-png/hud-world-3d.png" ]]; then
  cp "${REPO_ROOT}/assets/icons-logos/hud-png/hud-world-3d.png" "${STAGE_DEB}/usr/share/icons/hicolor/256x256/apps/cyberbrowser.png"
fi

cat > "${STAGE_DEB}/DEBIAN/control" <<EOF
Package: cyberbrowser
Version: ${VERSION}
Section: web
Priority: optional
Architecture: all
Depends: python3 (>= 3.11), python3-pyqt6, python3-pyqt6.qtwebengine
Maintainer: FuturisticSoftwares (Team White Hat) <security@futuristicsoftwares.github.io>
Homepage: https://github.com/FuturisticSoftwares/CyberDeckOS
Description: CyberBrowser v${VERSION} — Custom Tactical OSINT & Privacy Browser
 Standalone PyQt6 WebEngine browser built for CyberDeckOS PROFESSIONAL.
 Features custom HUD chrome, multi-tab zero-trace Ghost mode, real-time
 tracker shield, User-Agent cloak, and a passive DNS/TLS/HTTP OSINT dock.
EOF

dpkg-deb --build --root-owner-group "${STAGE_DEB}" "${DIST_DIR}/CyberBrowser-v${VERSION}-all.deb"

# 2. Build Cross-Platform Portable ZIP (Windows + Linux)
mkdir -p "${STAGE_ZIP}/CyberBrowser-v${VERSION}"
cp "${SCRIPT_DIR}/cyberbrowser.py" "${STAGE_ZIP}/CyberBrowser-v${VERSION}/"
cp "${SCRIPT_DIR}/launch-cyberbrowser.sh" "${STAGE_ZIP}/CyberBrowser-v${VERSION}/"
cp "${SCRIPT_DIR}/launch-cyberbrowser.ps1" "${STAGE_ZIP}/CyberBrowser-v${VERSION}/"
cp -r "${SCRIPT_DIR}/startpage" "${STAGE_ZIP}/CyberBrowser-v${VERSION}/"
cat > "${STAGE_ZIP}/CyberBrowser-v${VERSION}/README-CYBERBROWSER.txt" <<EOF
CyberBrowser v${VERSION} — Standalone Tactical OSINT & Privacy Browser
By FuturisticSoftwares (Team White Hat / PinoyUnknown)

LINUX / DEBIAN / UBUNTU / CYBERDECKOS:
  sudo apt install -y ./CyberBrowser-v${VERSION}-all.deb
  cyberbrowser

WINDOWS (Native HUD Engine):
  powershell -ExecutionPolicy Bypass -File .\launch-cyberbrowser.ps1 -InstallDeps
  powershell -ExecutionPolicy Bypass -File .\launch-cyberbrowser.ps1
EOF

if command -v python3 >/dev/null 2>&1; then
  (cd "${STAGE_ZIP}" && python3 -m zipfile -c "${DIST_DIR}/CyberBrowser-v${VERSION}-portable.zip" "CyberBrowser-v${VERSION}")
elif command -v zip >/dev/null 2>&1; then
  (cd "${STAGE_ZIP}" && zip -qr "${DIST_DIR}/CyberBrowser-v${VERSION}-portable.zip" "CyberBrowser-v${VERSION}")
fi
(cd "${STAGE_ZIP}" && tar -czf "${DIST_DIR}/CyberBrowser-v${VERSION}-portable.tar.gz" "CyberBrowser-v${VERSION}")
(cd "${DIST_DIR}" && sha256sum CyberBrowser-v${VERSION}-*.deb CyberBrowser-v${VERSION}-portable.* > "CyberBrowser-v${VERSION}.sha256")

rm -rf "${STAGE_DEB}" "${STAGE_ZIP}"
echo "[OK] Built CyberBrowser v${VERSION} downloadable packages in ${DIST_DIR}:"
ls -lh "${DIST_DIR}"
