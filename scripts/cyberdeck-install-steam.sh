#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS v3.2.0 — 1-Click Steam + Feral GameMode + i386 Multiarch Installer
# Automatically enables Debian contrib/non-free + i386 architecture, installs
# Steam, 32-bit & 64-bit Mesa Vulkan drivers, DXVK & Feral GameMode.
# =============================================================================
set -euo pipefail

if [[ "$(id -u)" -ne 0 ]]; then
  exec sudo "$0" "$@"
fi

echo "========================================================================"
echo "  CYBERDECK OS // STEAM + FERAL GAMEMODE + PROTON INSTALLER (DEBIAN 13)"
echo "========================================================================"
exec /usr/local/bin/cyberdeck-optimize --steam
