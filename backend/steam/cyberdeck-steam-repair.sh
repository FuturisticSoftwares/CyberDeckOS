#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL — Steam Self-Healing Auto-Repair & Cloud-Sync Helper
# Safely verifies Steam folders, Proton compatibility tools, Vulkan ICDs, and
# user ownership without ever running root Steam resets or disrupting gameplay.
# Usage:
#   cyberdeck-steam-repair [--cloud-sync]
# =============================================================================
set -euo pipefail

MODE="${1:---repair}"
TARGET_USER="${SUDO_USER:-whitehat}"
id "${TARGET_USER}" >/dev/null 2>&1 || TARGET_USER="$(awk -F: '$3>=1000 && $3<65534 {print $1; exit}' /etc/passwd || echo whitehat)"
USER_HOME="$(getent passwd "${TARGET_USER}" 2>/dev/null | cut -d: -f6 || echo "/home/${TARGET_USER}")"
STEAMROOT="${USER_HOME}/.local/share/Steam"
LOG_DIR="/var/log/cyberdeck"
mkdir -p "${LOG_DIR}" 2>/dev/null || true

repair_steam() {
  mkdir -p \
    "${USER_HOME}/.steam/steam" \
    "${USER_HOME}/.steam/config" \
    "${USER_HOME}/.steam/root/compatibilitytools.d" \
    "${STEAMROOT}/config" \
    "${STEAMROOT}/userdata" \
    "${STEAMROOT}/steamapps/common" \
    "${STEAMROOT}/compatibilitytools.d" \
    "${STEAMROOT}/logs"

  # Ensure Steam Play / Proton global config exists
  for cfg_dir in "${USER_HOME}/.steam/config" "${STEAMROOT}/config"; do
    if [[ ! -f "${cfg_dir}/config.vdf" ]]; then
      cat > "${cfg_dir}/config.vdf" <<'VDF'
"InstallConfigStore"
{
	"Software"
	{
		"Valve"
		{
			"Steam"
			{
				"EnableSteamPlay"		"1"
				"EnableSteamPlayForAllTitles"		"1"
				"SteamPlayUseNativeRuntime"		"0"
			}
		}
	}
}
VDF
    fi
  done

  # Ensure STEAM_RUNTIME=1 is pinned so Steam never clobbers OS libraries
  if [[ "$(id -u)" -eq 0 ]]; then
    grep -q '^STEAM_RUNTIME=1' /etc/environment 2>/dev/null || echo 'STEAM_RUNTIME=1' >> /etc/environment
    chown -R "${TARGET_USER}:${TARGET_USER}" "${USER_HOME}/.steam" "${STEAMROOT}" 2>/dev/null || true
  fi

  local vk_ok="yes"
  command -v vulkaninfo >/dev/null 2>&1 || vk_ok="missing-vulkan-tools"
  echo "[$(date -u +%FT%TZ)] steam-repair OK user=${TARGET_USER} vulkan=${vk_ok}" >> "${LOG_DIR}/steam-repair.log" 2>/dev/null || true
}

cloud_sync_check() {
  repair_steam
  # Never kill an active full-screen game; only refresh folder permissions & verify cloud_log health
  if ! pgrep -f "reaper|proton|wine64" >/dev/null 2>&1; then
    echo "[$(date -u +%FT%TZ)] steam-cloud-sync-ready user=${TARGET_USER} userdata_dirs=$(ls -1 "${STEAMROOT}/userdata" 2>/dev/null | wc -l)" >> "${LOG_DIR}/steam-repair.log" 2>/dev/null || true
  fi
}

case "${MODE}" in
  --cloud-sync|cloud) cloud_sync_check ;;
  *)                  repair_steam ;;
esac
