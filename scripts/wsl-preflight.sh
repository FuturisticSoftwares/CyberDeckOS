#!/usr/bin/env bash
set -euo pipefail

WIN_REPO="/mnt/c/Project-PinoyUnknown/FuturisticSoftwares.github.io/CyberDeckOS"
BUILD_ROOT="/root/cyberdeck-build"

echo "[1/4] Staging CyberDeckOS into ${BUILD_ROOT} (excluding wsl/ vhdx)..."
rm -rf "${BUILD_ROOT}"
mkdir -p "${BUILD_ROOT}"
(cd "${WIN_REPO}" && tar --exclude='./wsl' --exclude='./live-build/work' --exclude='./live-build/out' --exclude='./*.iso' --exclude='./*.iso.sha256' -cf - .) | tar -xf - -C "${BUILD_ROOT}"

chmod +x \
  "${BUILD_ROOT}/desktop/terminal/cyberdeck-banner.sh" \
  "${BUILD_ROOT}/live-build/build-cyberdeckos-iso.sh" \
  "${BUILD_ROOT}/live-build/hooks/"*.hook.chroot \
  "${BUILD_ROOT}/apps/cyberbrowser/build-cyberbrowser-packages.sh" \
  "${BUILD_ROOT}/apps/cyberbrowser/launch-cyberbrowser.sh" \
  "${BUILD_ROOT}/apps/cyberbrowser/cyberbrowser.py" \
  "${BUILD_ROOT}/apps/world-3d/launch-world-3d.sh"

echo "[2/4] Applying WHITEHATDEV HUD banner to WSL CyberDeckOS..."
cp "${BUILD_ROOT}/desktop/terminal/cyberdeck-banner.sh" /etc/profile.d/cyberdeck-banner.sh
chmod +x /etc/profile.d/cyberdeck-banner.sh
if ! grep -q "cyberdeck-banner.sh" /root/.bashrc 2>/dev/null; then
  printf '\n[ -r /etc/profile.d/cyberdeck-banner.sh ] && source /etc/profile.d/cyberdeck-banner.sh\n' >> /root/.bashrc
fi

echo "[3/4] Building downloadable standalone CyberBrowser v1.0.0 packages..."
"${BUILD_ROOT}/apps/cyberbrowser/build-cyberbrowser-packages.sh"
mkdir -p "${WIN_REPO}/apps/cyberbrowser/dist"
cp -f "${BUILD_ROOT}/apps/cyberbrowser/dist/"* "${WIN_REPO}/apps/cyberbrowser/dist/"

echo "[4/4] Simulating Lean Debian 13 package install (--no-install-recommends)..."
PKGS=$(cat \
  "${BUILD_ROOT}/live-build/package-lists/00-base-debian13.list.chroot" \
  "${BUILD_ROOT}/live-build/package-lists/10-kde-plasma-cyberdeck.list.chroot" \
  "${BUILD_ROOT}/live-build/package-lists/20-dev-iot-toolchains.list.chroot" \
  "${BUILD_ROOT}/live-build/package-lists/30-osint-secops-toolkit.list.chroot" \
  "${BUILD_ROOT}/live-build/package-lists/40-vpn-privacy-tunnels.list.chroot" \
  "${BUILD_ROOT}/live-build/package-lists/50-local-ai-agentic.list.chroot" \
  | sed 's/#.*//g' | xargs)
echo "Listed lean packages: $(echo "${PKGS}" | wc -w)"

MISSING=""
for p in ${PKGS}; do
  cand=$(apt-cache policy "$p" 2>/dev/null | awk '/Candidate:/ {print $2}')
  if [[ -z "$cand" || "$cand" == "(none)" ]]; then
    MISSING="${MISSING} ${p}"
  fi
done
echo "Missing packages: ${MISSING:-NONE}"
if [[ -n "${MISSING}" ]]; then
  exit 1
fi

apt-get --no-install-recommends -s install ${PKGS} | grep -E '^(The following|0 upgraded|[0-9]+ upgraded|Need to get|After this operation|E:)' || true
echo "[OK] Preflight complete."
