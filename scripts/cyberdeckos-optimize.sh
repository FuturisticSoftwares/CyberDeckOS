#!/usr/bin/env bash
# =============================================================================
# cyberdeckos-optimize.sh — CyberDeckOS v3.2.0 Master Safe Optimization Script
# Preserves 100% of KDE Plasma design, animations, transitions & HUD effects!
# Usage:
#   ./cyberdeckos-optimize.sh              # Full Master Safe Boost (APT upgrade + BFQ + KWin EGL + Baloo-off + Swappiness=10 + GameMode)
#   ./cyberdeckos-optimize.sh --fast       # Instant tuning without APT upgrade
#   ./cyberdeckos-optimize.sh --steam      # Install Steam (i386 + amd64 + GameMode + Proton Experimental ready)
#   ./cyberdeckos-optimize.sh --boot-audit # Run systemd-analyze blame & critical-chain
# =============================================================================
set -euo pipefail

if [[ -x /usr/local/bin/cyberdeck-optimize ]]; then
  exec sudo /usr/local/bin/cyberdeck-optimize "${1:---master}" "${@:2}"
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ -x "${SCRIPT_DIR}/../backend/cyberdeck-optimize.sh" ]]; then
  exec sudo bash "${SCRIPT_DIR}/../backend/cyberdeck-optimize.sh" "${1:---master}" "${@:2}"
fi

echo "[ERROR] /usr/local/bin/cyberdeck-optimize not found. Run 'cyberdeck-update' first." >&2
exit 1
