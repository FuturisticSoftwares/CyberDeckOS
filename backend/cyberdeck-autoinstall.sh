#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL — FuturisticSoftwares Hardware-Aware Auto-Installer
# Detects CPU vendor/ISA (Intel/AMD/x86-64-v3/v4/Zen4), Handheld (Steam Deck /
# ROG Ally), GPU Drivers, Gaming Stack, CyberSec Suite, Kernel Profile & APT Repo
# while preserving your existing Holographic HUD UI 100% untouched!
# Usage:
#   sudo cyberdeck-autoinstall --interactive
#   sudo cyberdeck-autoinstall --silent --profile=hybrid
# =============================================================================
set -euo pipefail

SILENT="false"
PROFILE="hybrid"
CHANNEL="stable"
for arg in "$@"; do
  case "${arg}" in
    --silent|-y)      SILENT="true" ;;
    --interactive)    SILENT="false" ;;
    --profile=*)      PROFILE="${arg#*=}" ;;
    --channel=*)      CHANNEL="${arg#*=}" ;;
  esac
done

if [[ "$(id -u)" -ne 0 ]]; then
  exec sudo /usr/local/bin/cyberdeck-autoinstall "$@"
fi

LOG_DIR="/var/log/cyberdeck"
mkdir -p "${LOG_DIR}" /etc/cyberdeck
LOG_FILE="${LOG_DIR}/autoinstall-$(date -u +%Y%m%d_%H%M%S).log"
exec > >(tee -a "${LOG_FILE}") 2>&1

echo "========================================================================"
echo "  FUTURISTICSOFTWARES // CYBERDECK OS AUTO-INSTALLER ENGINE"
echo "  Profile: ${PROFILE}  |  Channel: ${CHANNEL}  |  Silent: ${SILENT}"
echo "========================================================================"

if [[ "${SILENT}" != "true" && -t 0 ]]; then
  echo "Select Kernel & Optimization Profile:"
  echo "  1) FS-HybridKernel   (Gaming Performance + KSPP CyberSec Hardening — Recommended)"
  echo "  2) FS-GamingKernel   (Maximum FPS, Low-Latency EEVDF, Hugepages & Handheld Ready)"
  echo "  3) FS-SecurityKernel (Maximum KSPP Lockdown, AppArmor, UFW & Sandbox)"
  read -r -p "Choose [1-3] (default 1): " pick || pick="1"
  case "${pick}" in
    2) PROFILE="gaming" ;;
    3) PROFILE="security" ;;
    *) PROFILE="hybrid" ;;
  esac
fi

echo "[STAGE 1/5] Detecting CPU, ISA & Handheld Hardware Profile..."
[[ -x /usr/local/bin/cyberdeck-cpu-arch ]] && /usr/local/bin/cyberdeck-cpu-arch
[[ -x /usr/local/bin/cyberdeck-cpu-arch ]] && /usr/local/bin/cyberdeck-cpu-arch --write-flags

echo "[STAGE 2/5] Applying Kernel Profile (${PROFILE})..."
[[ -x /usr/local/bin/cyberdeck-kernel ]] && /usr/local/bin/cyberdeck-kernel profile "${PROFILE}"

echo "[STAGE 3/5] Running Hardware GPU Drivers, Gaming Stack & CyberSec Optimization..."
if [[ -x /usr/local/bin/cyberdeck-optimize ]]; then
  case "${PROFILE}" in
    gaming)   /usr/local/bin/cyberdeck-optimize --gaming ;;
    security) /usr/local/bin/cyberdeck-optimize --cybersec ;;
    *)        /usr/local/bin/cyberdeck-optimize --all ;;
  esac
fi

echo "[STAGE 4/5] Configuring FuturisticSoftwares Channel (${CHANNEL})..."
cat > /etc/cyberdeck/repo-channel.conf <<EOF
CYBERDECK_REPO_CHANNEL="${CHANNEL}"
CYBERDECK_GITHUB_ORG="https://github.com/FuturisticSoftwares"
CYBERDECK_UPDATED_UTC="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
EOF
chmod 0644 /etc/cyberdeck/repo-channel.conf

echo "[STAGE 5/5] Sealing Cryptographic SHA-256 Anti-Tamper Baseline..."
[[ -x /usr/local/bin/cyberdeck-harden ]] && /usr/local/bin/cyberdeck-harden --seal || true

echo "========================================================================"
echo "  [DONE] CyberDeckOS FuturisticSoftwares Auto-Install Complete!"
echo "  Log saved to: ${LOG_FILE}"
echo "========================================================================"
