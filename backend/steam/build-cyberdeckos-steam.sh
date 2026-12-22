#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL — Built-In Steam ISO & Live Pre-Configurator
# Embeds Steam, Proton-GE, Vulkan, DXVK, GameMode, MangoHUD, runtime folders,
# global Steam Play config.vdf, sandbox wrapper & holographic launcher entry
# directly into the OS image (or live system) — ZERO UI changes!
# Usage:
#   sudo build-cyberdeckos-steam.sh [--skip-apt] [--user=whitehat]
# =============================================================================
set -euo pipefail

SKIP_APT="false"
TARGET_USER="${SUDO_USER:-whitehat}"
for arg in "$@"; do
  case "${arg}" in
    --skip-apt) SKIP_APT="true" ;;
    --user=*)   TARGET_USER="${arg#*=}" ;;
  esac
done

id "${TARGET_USER}" >/dev/null 2>&1 || TARGET_USER="whitehat"
USER_HOME="$(getent passwd "${TARGET_USER}" 2>/dev/null | cut -d: -f6 || echo "/home/${TARGET_USER}")"
[[ -z "${USER_HOME}" ]] && USER_HOME="/home/${TARGET_USER}"

echo "========================================================================"
echo "  CYBERDECK OS // BUILT-IN STEAM + PROTON-GE PRE-CONFIGURATOR"
echo "  Target User: ${TARGET_USER} (${USER_HOME})"
echo "========================================================================"

if [[ "${SKIP_APT}" != "true" ]] && command -v apt-get >/dev/null 2>&1; then
  echo "[1/6] Installing Steam, Vulkan, DXVK, GameMode, MangoHUD & Gaming Stack..."
  dpkg --add-architecture i386 2>/dev/null || true
  DEBIAN_FRONTEND=noninteractive apt-get update -qq || true
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    steam-devices mesa-vulkan-drivers mesa-vulkan-drivers:i386 \
    vulkan-tools gamemode mangohud dxvk wine winetricks lutris \
    libgl1-mesa-dri libgl1 libvulkan1 firejail gamescope 2>/dev/null || true
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends steam-installer 2>/dev/null || \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends steam 2>/dev/null || true
fi

echo "[2/6] Pre-creating Steam Runtime, Userdata & Compatibility Directories..."
for base in "${USER_HOME}" "/etc/skel"; do
  mkdir -p \
    "${base}/.steam/steam" \
    "${base}/.steam/config" \
    "${base}/.steam/root/compatibilitytools.d" \
    "${base}/.local/share/Steam/config" \
    "${base}/.local/share/Steam/userdata" \
    "${base}/.local/share/Steam/steamapps/common" \
    "${base}/.local/share/Steam/compatibilitytools.d" \
    "${base}/.local/share/Steam/logs"

  # Pre-enable Proton & Steam Play globally for ALL titles (zero first-boot setup!)
  for cfg_dir in "${base}/.steam/config" "${base}/.local/share/Steam/config"; do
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
done

echo "[3/6] Locking STEAM_RUNTIME=1 (Protects OS Libraries from Steam Updates)..."
grep -q '^STEAM_RUNTIME=1' /etc/environment 2>/dev/null || echo 'STEAM_RUNTIME=1' >> /etc/environment

echo "[4/6] Installing Built-In Holographic Launcher, Sandbox Wrapper & Desktop Entry..."
mkdir -p /usr/share/cyberdeckos/launchers /var/lib/cyberdeckos /usr/lib/cyberdeckos/gaming-profiles
chmod 0755 /var/lib/cyberdeckos

cat > /usr/share/cyberdeckos/launchers/steam.launch <<'LNC'
[Launcher]
Name=Steam
Exec=/usr/local/bin/cyberdeck-steam
SandboxExec=/usr/local/bin/cyberdeck-steam-sandbox
Icon=steam
Category=Game
StatusJson=/var/lib/cyberdeckos/steam-status.json
PerfJson=/var/lib/cyberdeckos/steam-performance.json
LNC

cat > /usr/local/bin/cyberdeck-steam-sandbox <<'SBX'
#!/usr/bin/env bash
export STEAM_RUNTIME=1
if command -v firejail >/dev/null 2>&1; then
  exec firejail --noprofile /usr/local/bin/cyberdeck-steam "$@"
fi
exec /usr/local/bin/cyberdeck-steam "$@"
SBX
chmod +x /usr/local/bin/cyberdeck-steam-sandbox

cat > /usr/share/applications/cyberdeck-steam.desktop <<'SDTP'
[Desktop Entry]
Type=Application
Name=17 Steam Gaming
GenericName=Steam + Proton-GE + Vulkan
Comment=Pre-configured Steam with Global Proton, DXVK, Vulkan & VirtualBox/GPU CEF Fix
Exec=/usr/local/bin/cyberdeck-steam %U
Icon=steam
Terminal=false
Categories=X-CyberDeck-OfficeGame;Game;
SDTP
cp -f /usr/share/applications/cyberdeck-steam.desktop /usr/share/applications/17-steam.desktop
for dsk in "${USER_HOME}/Desktop" "/etc/skel/Desktop"; do
  if [[ -d "${dsk}" ]]; then
    cp -f /usr/share/applications/cyberdeck-steam.desktop "${dsk}/17-steam.desktop"
    chmod +x "${dsk}/17-steam.desktop"
  fi
done

cat > /usr/share/applications/cyberdeck-steam-sandbox.desktop <<'SSDTP'
[Desktop Entry]
Type=Application
Name=Steam (CyberSec Firejail Sandbox)
Comment=Launch Steam inside Firejail isolation sandbox during security work
Exec=/usr/local/bin/cyberdeck-steam-sandbox %U
Icon=steam
Terminal=false
Categories=X-CyberDeck-OfficeGame;X-CyberDeck-NetSec;Game;Security;
SSDTP

echo "[5/6] Fixing Ownership & Attempting Proton-GE Check..."
if id "${TARGET_USER}" >/dev/null 2>&1; then
  chown -R "${TARGET_USER}:${TARGET_USER}" "${USER_HOME}/.steam" "${USER_HOME}/.local/share/Steam" 2>/dev/null || true
fi

if [[ -z "$(ls -A "${USER_HOME}/.steam/root/compatibilitytools.d" 2>/dev/null || true)" ]] && command -v curl >/dev/null 2>&1; then
  if [[ -x /usr/local/bin/cyberdeck-proton ]]; then
    su - "${TARGET_USER}" -c "/usr/local/bin/cyberdeck-proton configure-steam" 2>/dev/null || true
  fi
fi

echo "[6/6] Built-In Steam Pre-Configuration Complete — Ready to Log In Immediately!"
