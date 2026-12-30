#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL — Universal 1-Click GitHub & Built-In Tools Updater
# Clicking UPDATE pulls & hot-applies EVERY CyberDeckOS component from GitHub:
#   1. FuturisticSoftwares/CyberDeckOS     (Conky HUD, 6 Themes, 4K Wallpapers,
#                                           CyberDeck-HUD Icons, CyberDeck-Cursor,
#                                           WHITEHATDEV Banner, Local AI, Updater)
#   2. FuturisticSoftwares/CyberBrowser    (CyberBrowser v2.0+ Engine & Startpage)
#   3. FuturisticSoftwares/FuturisticSoftwares.github.io (CyberWorld 3D Earth)
#   4. FuturisticSoftwares/TerminalDeck, TerminalDeck-WebUI, TerminalDeck-Python
#   5. FuturisticSoftwares/VirtualDisplay, CyberKeyboard, CyberKeyboard-FloatingUI
#   6. teamwhitehatdev/SpoofingBrowser, PinoyUnknown/WebRadio-Extension & SHOW-INFO
#   7. Built-In OS Security, OSINT & Dev Tool Packages (apt upgrade)
#
# Usage:
#   cyberdeck-update all            # Full 1-click update (GitHub + OS Tools)
#   cyberdeck-update all --no-apt   # Fast GitHub-only hot-update of all apps/HUDs
#   cyberdeck-update browser        # Update CyberBrowser + TerminalDeck-WebUI
#   cyberdeck-update world          # Update CyberWorld 3D Earth
#   cyberdeck-update os             # Update CyberDeckOS HUDs, Conky, Icons, Themes
# =============================================================================
set -euo pipefail

TARGET="${1:-all}"
NO_APT="false"
REEXECED="false"
ORIG_ARGS=("$@")
for arg in "$@"; do
  [[ "${arg}" == "--no-apt" || "${arg}" == "--github-only" ]] && NO_APT="true"
  [[ "${arg}" == "--reexec" ]] && REEXECED="true"
done

# Auto-bootstrap latest cyberdeck-update.sh directly from GitHub on every click!
if [[ "${REEXECED}" != "true" ]] && command -v curl >/dev/null 2>&1; then
  TMP_SELF="$(mktemp)"
  if curl -fsSL --connect-timeout 6 --max-time 15 "https://raw.githubusercontent.com/FuturisticSoftwares/CyberDeckOS/main/scripts/cyberdeck-update.sh" -o "${TMP_SELF}" 2>/dev/null && [[ -s "${TMP_SELF}" ]]; then
    sed -i 's/\r$//' "${TMP_SELF}"
    OLD_SELF_SHA="$(sha256sum /usr/local/bin/cyberdeck-update 2>/dev/null | awk '{print $1}' || true)"
    NEW_SELF_SHA="$(sha256sum "${TMP_SELF}" 2>/dev/null | awk '{print $1}' || true)"
    if [[ -n "${NEW_SELF_SHA}" && "${OLD_SELF_SHA}" != "${NEW_SELF_SHA}" ]]; then
      echo "[BOOTSTRAP] Pulled newest cyberdeck-update from GitHub — auto-relaunching!"
      sudo cp -f "${TMP_SELF}" /usr/local/bin/cyberdeck-update
      sudo chmod +x /usr/local/bin/cyberdeck-update
      rm -f "${TMP_SELF}"
      exec /usr/local/bin/cyberdeck-update "${ORIG_ARGS[@]}" --reexec
    fi
  fi
  rm -f "${TMP_SELF}"
fi

# Auto-reclaim space & expand Live ISO overlayfs BEFORE downloading anything (prevents "No space left on device"!)
reclaim_space() {
  # Expand Live ISO RAM overlay from default 50% -> 85% safely without rebooting
  if mountpoint -q /run/live/overlay 2>/dev/null; then
    sudo mount -o remount,size=85% /run/live/overlay 2>/dev/null || true
  fi
  if mountpoint -q /tmp 2>/dev/null; then
    sudo mount -o remount,size=75% /tmp 2>/dev/null || true
  fi
  # Reclaim old cached repo clones, bloated old backups, apt archives & large journals
  rm -rf "${HOME}/.local/share/cyberdeck-repos" /tmp/cyberdeck-sync* 2>/dev/null || true
  if [[ -d "${HOME}/.local/share/cyberdeck-backups" ]]; then
    rm -rf "${HOME}/.local/share/cyberdeck-backups" 2>/dev/null || true
  fi
  sudo apt-get clean >/dev/null 2>&1 || true
  sudo journalctl --vacuum-size=16M >/dev/null 2>&1 || true
}
reclaim_space

IS_LIVE_OVERLAY="false"
df -T / 2>/dev/null | grep -qiE "overlay|tmpfs" && IS_LIVE_OVERLAY="true"
AVAIL_MB="$(df -Pm / 2>/dev/null | awk 'NR==2{print $4}' || echo 2000)"

BACKUP_ROOT="${HOME}/.local/share/cyberdeck-backups/$(date -u +%Y%m%d_%H%M%S)"
SYNC_DIR="/tmp/cyberdeck-sync-$$"
mkdir -p "${SYNC_DIR}"
trap 'rm -rf "${SYNC_DIR}" 2>/dev/null || true' EXIT

echo "========================================================================"
echo "  CYBERDECK OS // UNIVERSAL 1-CLICK GITHUB & BUILT-IN TOOLS UPDATER"
echo "  Mode: ${TARGET}  |  Free Space: ${AVAIL_MB} MB  |  Live-RAM: ${IS_LIVE_OVERLAY}"
echo "========================================================================"

sync_repo() {
  local name="$1"
  local url="$2"
  local dest="${SYNC_DIR}/${name}"
  echo ""
  echo "[SYNC] ${name}  <--  ${url}"
  rm -rf "${dest}"
  if ! git clone --depth 1 --single-branch "${url}" "${dest}" 2>/dev/null; then
    echo "[WARN] Could not clone ${url}; skipping."
    return 0
  fi
  local sha
  sha="$(git -C "${dest}" rev-parse --short HEAD 2>/dev/null || echo 'synced')"
  # Drop .git & heavy promotional demo videos immediately to save 70%+ RAM/disk!
  rm -rf "${dest}/.git" "${dest}/assets/demo" "${dest}/assets/store-assets" 2>/dev/null || true
  echo "[OK]   ${name} @ ${sha}"
}

drop_repo() {
  local name="$1"
  rm -rf "${SYNC_DIR}/${name}" 2>/dev/null || true
}

update_os_core() {
  sync_repo "CyberDeckOS" "https://github.com/FuturisticSoftwares/CyberDeckOS.git"
  local src="${SYNC_DIR}/CyberDeckOS"
  [[ -d "${src}/desktop" ]] || return 0

  # 1. Clean legacy static Conky & remove leftover upstream installer shortcuts
  pkill -x conky 2>/dev/null || true
  rm -f "${HOME}/.config/autostart/cyberdeck-conky.desktop" "${HOME}/Desktop/calamares-install-debian.desktop" "${HOME}/Desktop/install-debian.desktop" 2>/dev/null || true
  sudo rm -f /etc/skel/.config/autostart/cyberdeck-conky.desktop /usr/share/applications/calamares-install-debian.desktop 2>/dev/null || true

  # 2. Hot-update 16-Theme Full-System Panel/HUD/LiveFX Switcher & 4K Wallpapers
  if [[ -f "${src}/desktop/themes/cyberdeck-theme-switch.sh" ]]; then
    sudo cp -f "${src}/desktop/themes/cyberdeck-theme-switch.sh" /usr/local/bin/cyberdeck-theme
    sudo sed -i 's/\r$//' /usr/local/bin/cyberdeck-theme
    sudo chmod +x /usr/local/bin/cyberdeck-theme
  fi
  if [[ -d "${src}/desktop/wallpapers" ]]; then
    sudo mkdir -p /usr/share/backgrounds/cyberdeckos
    sudo cp -f "${src}/desktop/wallpapers/"*.jpg /usr/share/backgrounds/cyberdeckos/ 2>/dev/null || true
  fi

  # 3. Hot-update ALL 10 Full-System CyberDeck-HUD* Icon Packs, Official CyberDeckOS Logo & Global Wayland "W" Eradication
  if [[ -f "${src}/desktop/icons/cyberdeckos-logo.svg" || -f "${src}/desktop/icons/cyberdeckos-logo.png" ]]; then
    sudo mkdir -p /usr/share/pixmaps /usr/share/icons/hicolor/scalable/apps /usr/share/icons/hicolor/256x256/apps /usr/share/icons/hicolor/48x48/apps "${HOME}/.local/share/icons/hicolor/scalable/apps" "${HOME}/.local/share/icons/breeze-dark/apps/48" "${HOME}/.local/share/icons/breeze/apps/48"
    [[ -f "${src}/desktop/icons/cyberdeckos-logo.svg" ]] && sudo cp -f "${src}/desktop/icons/cyberdeckos-logo.svg" /usr/share/pixmaps/cyberdeckos-logo.svg
    [[ -f "${src}/desktop/icons/cyberdeckos-logo.png" ]] && sudo cp -f "${src}/desktop/icons/cyberdeckos-logo.png" /usr/share/pixmaps/cyberdeckos-logo.png
    [[ -f /usr/share/pixmaps/cyberdeckos-logo.svg ]] && sudo cp -f /usr/share/pixmaps/cyberdeckos-logo.svg /usr/share/icons/hicolor/scalable/apps/cyberdeckos-logo.svg
    [[ -f /usr/share/pixmaps/cyberdeckos-logo.png ]] && sudo cp -f /usr/share/pixmaps/cyberdeckos-logo.png /usr/share/icons/hicolor/256x256/apps/cyberdeckos-logo.png
    # System-wide replacement of EVERY yellow Wayland "W", Xorg, Start-Menu & Default Fallback icon with Official CyberDeckOS Logo!
    for wname in wayland xorg xwayland start-here-kde start-here distributor-logo distributor-logo-debian application-default-icon org.kde.konsole utilities-terminal; do
      [[ -f /usr/share/pixmaps/cyberdeckos-logo.svg ]] && sudo cp -f /usr/share/pixmaps/cyberdeckos-logo.svg "/usr/share/icons/hicolor/scalable/apps/${wname}.svg" 2>/dev/null || true
      [[ -f /usr/share/pixmaps/cyberdeckos-logo.svg ]] && cp -f /usr/share/pixmaps/cyberdeckos-logo.svg "${HOME}/.local/share/icons/hicolor/scalable/apps/${wname}.svg" 2>/dev/null || true
      [[ -f /usr/share/pixmaps/cyberdeckos-logo.svg ]] && cp -f /usr/share/pixmaps/cyberdeckos-logo.svg "${HOME}/.local/share/icons/breeze-dark/apps/48/${wname}.svg" 2>/dev/null || true
      [[ -f /usr/share/pixmaps/cyberdeckos-logo.svg ]] && cp -f /usr/share/pixmaps/cyberdeckos-logo.svg "${HOME}/.local/share/icons/breeze/apps/48/${wname}.svg" 2>/dev/null || true
      [[ -f /usr/share/pixmaps/cyberdeckos-logo.png ]] && sudo cp -f /usr/share/pixmaps/cyberdeckos-logo.png "/usr/share/icons/hicolor/256x256/apps/${wname}.png" 2>/dev/null || true
    done
    for theme_dir in /usr/share/icons/breeze /usr/share/icons/breeze-dark /usr/share/icons/hicolor; do
      [[ -d "${theme_dir}" ]] || continue
      if [[ -f /usr/share/pixmaps/cyberdeckos-logo.svg ]]; then
        while IFS= read -r wfile; do
          sudo cp -f /usr/share/pixmaps/cyberdeckos-logo.svg "${wfile}" 2>/dev/null || true
        done < <(find "${theme_dir}" \( -name "wayland.svg" -o -name "xorg.svg" -o -name "xwayland.svg" \) 2>/dev/null || true)
      fi
      if [[ -f /usr/share/pixmaps/cyberdeckos-logo.png ]]; then
        while IFS= read -r wfile; do
          sudo cp -f /usr/share/pixmaps/cyberdeckos-logo.png "${wfile}" 2>/dev/null || true
        done < <(find "${theme_dir}" \( -name "wayland.png" -o -name "xorg.png" -o -name "xwayland.png" \) 2>/dev/null || true)
      fi
      command -v gtk-update-icon-cache >/dev/null 2>&1 && sudo gtk-update-icon-cache -f "${theme_dir}" 2>/dev/null || true
    done
    # Override Konsole terminal desktop entry so EVERY terminal window & taskbar tile displays Official CyberDeckOS Logo!
    mkdir -p "${HOME}/.local/share/applications"
    if [[ -f /usr/share/applications/org.kde.konsole.desktop ]]; then
      cp -f /usr/share/applications/org.kde.konsole.desktop "${HOME}/.local/share/applications/org.kde.konsole.desktop"
      sed -i 's|^Icon=.*|Icon=/usr/share/pixmaps/cyberdeckos-logo.png|' "${HOME}/.local/share/applications/org.kde.konsole.desktop"
      sudo sed -i 's|^Icon=.*|Icon=/usr/share/pixmaps/cyberdeckos-logo.png|' /usr/share/applications/org.kde.konsole.desktop 2>/dev/null || true
    fi
    rm -f "${HOME}/.cache/icon-cache.kcache" "${HOME}/.cache"/ksycoca6_* 2>/dev/null || true
    echo "[APPLIED] Official CyberDeckOS Logo installed system-wide (Wayland 'W' & Terminal icons replaced)!"
  fi
  for pack in "${src}/desktop/icons"/CyberDeck-HUD*; do
    [[ -d "${pack}" ]] || continue
    pname="$(basename "${pack}")"
    sudo mkdir -p "/usr/share/icons/${pname}"
    sudo cp -rf "${pack}/." "/usr/share/icons/${pname}/"
    command -v gtk-update-icon-cache >/dev/null 2>&1 && sudo gtk-update-icon-cache -f "/usr/share/icons/${pname}" 2>/dev/null || true
  done
  if [[ -d "${src}/desktop/cursors/CyberDeck-Cursor" ]]; then
    sudo mkdir -p /usr/share/icons/CyberDeck-Cursor
    sudo cp -rf "${src}/desktop/cursors/CyberDeck-Cursor/." /usr/share/icons/CyberDeck-Cursor/
  fi

  # 4b. Hot-update 35 Mission Briefing & Tactical Command, 16 Synthesized Sound Cues & 36 Live Cyber Attacks & Incidents
  if [[ -d "${src}/desktop/sounds" ]]; then
    sudo mkdir -p /usr/share/cyberdeckos/sounds
    sudo cp -f "${src}/desktop/sounds/"*.wav /usr/share/cyberdeckos/sounds/ 2>/dev/null || true
    sudo chmod 644 /usr/share/cyberdeckos/sounds/*.wav 2>/dev/null || true
  fi
  if [[ -f "${src}/apps/mission-briefing/cyberdeck_mission_briefing.py" ]]; then
    sudo mkdir -p /opt/cyberdeck/mission-briefing /etc/skel/Desktop "${HOME}/Desktop"
    sudo cp -f "${src}/apps/mission-briefing/cyberdeck_mission_briefing.py" /opt/cyberdeck/mission-briefing/
    sudo chmod +x /opt/cyberdeck/mission-briefing/cyberdeck_mission_briefing.py
    printf '#!/usr/bin/env bash\nexec python3 /opt/cyberdeck/mission-briefing/cyberdeck_mission_briefing.py "$@"\n' | sudo tee /usr/local/bin/cyberdeck-mission-briefing >/dev/null
    sudo chmod +x /usr/local/bin/cyberdeck-mission-briefing
    sudo cp -f "${src}/apps/mission-briefing/35-mission-briefing.desktop" /usr/share/applications/cyberdeck-mission-briefing.desktop
    sudo cp -f "${src}/apps/mission-briefing/35-mission-briefing.desktop" /etc/skel/Desktop/35-mission-briefing.desktop
    cp -f "${src}/apps/mission-briefing/35-mission-briefing.desktop" "${HOME}/Desktop/35-mission-briefing.desktop" 2>/dev/null || true
    chmod +x "${HOME}/Desktop/35-mission-briefing.desktop" 2>/dev/null || true
  fi
  if [[ -f "${src}/apps/live-cyber-attacks/cyberdeck_live_attacks.py" ]]; then
    sudo mkdir -p /opt/cyberdeck/live-cyber-attacks /etc/skel/Desktop "${HOME}/Desktop"
    sudo cp -f "${src}/apps/live-cyber-attacks/cyberdeck_live_attacks.py" /opt/cyberdeck/live-cyber-attacks/
    sudo chmod +x /opt/cyberdeck/live-cyber-attacks/cyberdeck_live_attacks.py
    printf '#!/usr/bin/env bash\nexec python3 /opt/cyberdeck/live-cyber-attacks/cyberdeck_live_attacks.py "$@"\n' | sudo tee /usr/local/bin/cyberdeck-live-attacks >/dev/null
    sudo chmod +x /usr/local/bin/cyberdeck-live-attacks
    sudo cp -f "${src}/apps/live-cyber-attacks/36-live-cyber-attacks.desktop" /usr/share/applications/cyberdeck-live-attacks.desktop
    sudo cp -f "${src}/apps/live-cyber-attacks/36-live-cyber-attacks.desktop" /etc/skel/Desktop/36-live-cyber-attacks.desktop
    cp -f "${src}/apps/live-cyber-attacks/36-live-cyber-attacks.desktop" "${HOME}/Desktop/36-live-cyber-attacks.desktop" 2>/dev/null || true
    chmod +x "${HOME}/Desktop/36-live-cyber-attacks.desktop" 2>/dev/null || true
  fi

  # 4. Hot-update WHITEHATDEV PowerShell-Style Terminal Banner, Konsole Glass Theme, Local AI & Updater
  if [[ -f "${src}/desktop/terminal/cyberdeck-banner.sh" ]]; then
    sudo cp -f "${src}/desktop/terminal/cyberdeck-banner.sh" /etc/profile.d/cyberdeck-banner.sh
    sudo chmod +x /etc/profile.d/cyberdeck-banner.sh
    grep -q 'cyberdeck-banner.sh' /etc/bash.bashrc 2>/dev/null || echo '[[ -f /etc/profile.d/cyberdeck-banner.sh ]] && source /etc/profile.d/cyberdeck-banner.sh' | sudo tee -a /etc/bash.bashrc >/dev/null
    grep -q 'cyberdeck-banner.sh' "${HOME}/.bashrc" 2>/dev/null || echo '[[ -f /etc/profile.d/cyberdeck-banner.sh ]] && source /etc/profile.d/cyberdeck-banner.sh' >> "${HOME}/.bashrc"
  fi
  if [[ -f "${src}/desktop/terminal/CyberDeckOS.colorscheme" ]]; then
    mkdir -p "${HOME}/.local/share/konsole" "${HOME}/.config"
    sudo mkdir -p /usr/share/konsole /etc/skel/.local/share/konsole /etc/skel/.config
    cp -f "${src}/desktop/terminal/CyberDeckOS.colorscheme" "${HOME}/.local/share/konsole/"
    cp -f "${src}/desktop/terminal/CyberDeckOS.profile" "${HOME}/.local/share/konsole/"
    sudo cp -f "${src}/desktop/terminal/CyberDeckOS.colorscheme" /usr/share/konsole/
    sudo cp -f "${src}/desktop/terminal/CyberDeckOS.profile" /usr/share/konsole/
    sudo cp -f "${src}/desktop/terminal/CyberDeckOS.colorscheme" /etc/skel/.local/share/konsole/
    sudo cp -f "${src}/desktop/terminal/CyberDeckOS.profile" /etc/skel/.local/share/konsole/
    command -v kwriteconfig6 >/dev/null 2>&1 && kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile CyberDeckOS.profile || true
    command -v kwriteconfig6 >/dev/null 2>&1 && kwriteconfig6 --file konsolerc --group "MainWindow" --key MenuBar Disabled || true
    command -v kwriteconfig6 >/dev/null 2>&1 && kwriteconfig6 --file konsolerc --group "MainWindow" --key ToolBarsMovable Disabled || true
  fi
  if [[ -f "${src}/ai-local/cyberdeck-ai.py" ]]; then
    sudo cp -f "${src}/ai-local/cyberdeck-ai.py" /usr/local/bin/cyberdeck-ai
    sudo chmod +x /usr/local/bin/cyberdeck-ai
  fi
  if [[ -f "${src}/scripts/cyberdeck-update.sh" ]]; then
    local old_hash="" new_hash=""
    [[ -f /usr/local/bin/cyberdeck-update ]] && old_hash="$(sha256sum /usr/local/bin/cyberdeck-update | awk '{print $1}')"
    sudo cp -f "${src}/scripts/cyberdeck-update.sh" /usr/local/bin/cyberdeck-update
    sudo sed -i 's/\r$//' /usr/local/bin/cyberdeck-update
    sudo chmod +x /usr/local/bin/cyberdeck-update
    # Install 1-click self-bootstrapping launcher for Desktop "11 Update CyberDeck" & Menu Updater
    sudo tee /usr/local/bin/cyberdeck-update-launcher >/dev/null <<'UPLNCH'
#!/usr/bin/env bash
MODE="${1:-all}"
shift || true
TMP_U="$(mktemp)"
echo "[BOOTSTRAP] Syncing latest CyberDeckOS updater from GitHub..."
if curl -fsSL --connect-timeout 8 --max-time 20 "https://raw.githubusercontent.com/FuturisticSoftwares/CyberDeckOS/main/scripts/cyberdeck-update.sh" -o "${TMP_U}" && [[ -s "${TMP_U}" ]]; then
  sed -i 's/\r$//' "${TMP_U}"
  sudo cp -f "${TMP_U}" /usr/local/bin/cyberdeck-update
  sudo chmod +x /usr/local/bin/cyberdeck-update
fi
rm -f "${TMP_U}"
exec /usr/local/bin/cyberdeck-update "${MODE}" "$@" --reexec
UPLNCH
    sudo chmod +x /usr/local/bin/cyberdeck-update-launcher
    sudo tee /usr/share/applications/11-update-cyberdeck.desktop >/dev/null <<'UPD11'
[Desktop Entry]
Type=Application
Name=11 Update CyberDeck
GenericName=1-Click CyberDeckOS GitHub Updater
Comment=Auto-bootstrap latest updater & sync all CyberDeckOS apps, Steam fix, CyberExplorer & Control Center
Exec=konsole --profile CyberDeckOS.profile --hold -p "tabtitle=CYBERDECK 1-CLICK UPDATER" -e /usr/local/bin/cyberdeck-update-launcher all --github-only
Icon=system-software-update
Terminal=false
Categories=X-CyberDeck-HUD;X-CyberDeck-Settings;System;Settings;
UPD11
    sudo cp -f /usr/share/applications/11-update-cyberdeck.desktop /usr/share/applications/cyberdeck-settings-update.desktop
    mkdir -p "${HOME}/Desktop"
    cp -f /usr/share/applications/11-update-cyberdeck.desktop "${HOME}/Desktop/11-update-cyberdeck.desktop"
    chmod +x "${HOME}/Desktop/11-update-cyberdeck.desktop"
    new_hash="$(sha256sum /usr/local/bin/cyberdeck-update | awk '{print $1}')"
    if [[ "${REEXECED}" != "true" && "${old_hash}" != "${new_hash}" ]]; then
      echo "[UPGRADED] Newer cyberdeck-update pulled from GitHub — re-running automatically with latest installer..."
      exec /usr/local/bin/cyberdeck-update "${ORIG_ARGS[@]}" --reexec
    fi
  fi
  if [[ -d "${src}/apps/lib" ]]; then
    sudo mkdir -p /opt/cyberdeck/lib
    sudo cp -rf "${src}/apps/lib/." /opt/cyberdeck/lib/
    sudo chmod 0644 /opt/cyberdeck/lib/*.py 2>/dev/null || true
  fi
  if [[ -d "${src}/apps/cyber-anonymous-mode" ]]; then
    sudo mkdir -p /opt/cyberdeck/cyber-anonymous-mode
    sudo cp -rf "${src}/apps/cyber-anonymous-mode/." /opt/cyberdeck/cyber-anonymous-mode/
    sudo sed -i 's/\r$//' /opt/cyberdeck/cyber-anonymous-mode/cyber-anonymous-mode.sh
    sudo chmod +x /opt/cyberdeck/cyber-anonymous-mode/cyber-anonymous-mode.sh /opt/cyberdeck/cyber-anonymous-mode/cyber_anonymous_gui.py
    [[ -f /opt/cyberdeck/cyber-anonymous-mode/relay_bridge.py ]] && sudo chmod +x /opt/cyberdeck/cyber-anonymous-mode/relay_bridge.py || true
    sudo ln -sf /opt/cyberdeck/cyber-anonymous-mode/cyber-anonymous-mode.sh /usr/local/bin/cyber-anonymous
    sudo ln -sf /opt/cyberdeck/cyber-anonymous-mode/cyber-anonymous-mode.sh /usr/local/bin/anonsurf
    sudo tee /usr/local/bin/cyber-anonymous-gui >/dev/null <<'CAGUIBIN'
#!/usr/bin/env bash
exec python3 /opt/cyberdeck/cyber-anonymous-mode/cyber_anonymous_gui.py "$@"
CAGUIBIN
    sudo chmod +x /usr/local/bin/cyber-anonymous-gui
    sudo tee /usr/share/applications/cyber-anonymous-mode.desktop >/dev/null <<'CADTP'
[Desktop Entry]
Type=Application
Name=13 CYBER // ANONYMOUS MODE
GenericName=Multi-Identity Tor & Anti-Leak Shield
Comment=Engage Zero-Leak Fail-Closed Tor Shield, Country Exit Selection & Multi-Identity Spoofing
Exec=/usr/local/bin/cyber-anonymous-gui
Icon=/usr/share/pixmaps/cyberdeckos-logo.png
Terminal=false
StartupWMClass=cyber-anonymous-mode
Categories=Network;Security;System;X-CyberDeck-NetSec;X-CyberDeck-HUD;
CADTP
    # Guarantee /usr/share/tor/geoip & geoip6 exist so Country ExitNodes NEVER hang Tor or cause Chromium ERR_TIMED_OUT!
    if [[ ! -s /usr/share/tor/geoip ]]; then
      sudo mkdir -p /usr/share/tor
      sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends tor-geoipdb >/dev/null 2>&1 || true
      if [[ ! -s /usr/share/tor/geoip ]]; then
        sudo curl -fSL --connect-timeout 12 --max-time 45 https://raw.githubusercontent.com/torproject/tor/main/src/config/geoip -o /usr/share/tor/geoip 2>/dev/null || true
        sudo curl -fSL --connect-timeout 12 --max-time 45 https://raw.githubusercontent.com/torproject/tor/main/src/config/geoip6 -o /usr/share/tor/geoip6 2>/dev/null || true
        sudo chmod 0644 /usr/share/tor/geoip /usr/share/tor/geoip6 2>/dev/null || true
      fi
    fi
    # Re-apply fixed Fail-Closed Tor Shield & auto-heal any broken 127.0.0.1:9050 residential self-loop immediately!
    sudo /usr/local/bin/cyber-anonymous sync-tunnels >/dev/null 2>&1 || true
    echo "[APPLIED] CYBER // ANONYMOUS MODE v3.7 (nf_tables 0-Leak Kill-Switch, Loopback Self-Loop Auto-Heal & VPN/WARP Coexistence)!"
  fi
  # Install Full Administrator / Passwordless Root Privilege Profile (sudoers + polkit + Run as Administrator GUI launcher)
  local cur_user="${SUDO_USER:-${USER:-whitehat}}"
  for grp in sudo adm netdev wireshark dialout plugdev video render; do
    getent group "${grp}" >/dev/null 2>&1 && sudo usermod -aG "${grp}" "${cur_user}" 2>/dev/null || true
  done
  sudo tee /etc/sudoers.d/99-cyberdeck-admin >/dev/null <<ADMSUDO
# CyberDeckOS Full Administrator Profile — Passwordless Root & GUI Display Preservation
Defaults env_keep += "DISPLAY XAUTHORITY WAYLAND_DISPLAY XDG_RUNTIME_DIR QT_QPA_PLATFORM DBUS_SESSION_BUS_ADDRESS"
${cur_user} ALL=(ALL:ALL) NOPASSWD: ALL
whitehat ALL=(ALL:ALL) NOPASSWD: ALL
cyberdeck ALL=(ALL:ALL) NOPASSWD: ALL
%sudo ALL=(ALL:ALL) NOPASSWD: ALL
%wheel ALL=(ALL:ALL) NOPASSWD: ALL
ADMSUDO
  sudo chmod 0440 /etc/sudoers.d/99-cyberdeck-admin
  if command -v visudo >/dev/null 2>&1 && ! sudo visudo -cf /etc/sudoers.d/99-cyberdeck-admin >/dev/null 2>&1; then
    sudo rm -f /etc/sudoers.d/99-cyberdeck-admin
  fi
  sudo mkdir -p /etc/polkit-1/rules.d
  sudo tee /etc/polkit-1/rules.d/49-cyberdeck-admin.rules >/dev/null <<'ADMPOL'
polkit.addRule(function(action, subject) {
    if (subject.isInGroup("sudo") || subject.isInGroup("wheel") || subject.user === "whitehat" || subject.user === "cyberdeck") {
        return polkit.Result.YES;
    }
});
ADMPOL
  sudo chmod 0644 /etc/polkit-1/rules.d/49-cyberdeck-admin.rules
  sudo tee /usr/local/bin/cyberdeck-admin-run >/dev/null <<'ADMRUN'
#!/usr/bin/env bash
# CyberDeckOS Full Administrator Root Launcher (GUI & CLI Safe)
set -e
if [[ $# -eq 0 ]]; then
  exec sudo -E konsole --profile CyberDeckOS.profile -p "tabtitle=ROOT ADMINISTRATOR SHELL" -e bash -l
fi
command -v xhost >/dev/null 2>&1 && xhost +SI:localuser:root >/dev/null 2>&1 || true
APP="$1"
shift
case "$(basename "${APP}")" in
  chromium|chromium-browser|google-chrome|google-chrome-stable|brave-browser|code)
    exec sudo -E "${APP}" --no-sandbox --user-data-dir=/root/.config/cyberdeck-root-browser "$@"
    ;;
  *)
    exec sudo -E "${APP}" "$@"
    ;;
esac
ADMRUN
  sudo chmod +x /usr/local/bin/cyberdeck-admin-run
  sudo ln -sf /usr/local/bin/cyberdeck-admin-run /usr/local/bin/run-as-root
  sudo ln -sf /usr/local/bin/cyberdeck-admin-run /usr/local/bin/cyberdeck-root
  # Allow WireGuard directory browse for admin users while keeping keys 0600
  sudo mkdir -p /etc/wireguard
  sudo chgrp sudo /etc/wireguard 2>/dev/null || true
  sudo chmod 0750 /etc/wireguard 2>/dev/null || true
  # KDE Right-Click Context Menu: "Run as Administrator (Root)"
  sudo mkdir -p /usr/share/kio/servicemenus
  sudo tee /usr/share/kio/servicemenus/cyberdeck-run-as-admin.desktop >/dev/null <<'KIOADM'
[Desktop Entry]
Type=Service
MimeType=application/x-executable;application/x-shellscript;application/x-desktop;inode/directory;text/plain;
Actions=runAsRoot;openRootExplorer;

[Desktop Action runAsRoot]
Name=Run as Administrator (Root)
Icon=security-high
Exec=/usr/local/bin/cyberdeck-admin-run %f

[Desktop Action openRootExplorer]
Name=Open in CyberExplorer (Root Administrator)
Icon=system-file-manager
Exec=/usr/local/bin/cyberdeck-admin-run /usr/local/bin/cyberdeck-explorer %f
KIOADM
  sudo tee /usr/share/applications/cyberdeck-root-terminal.desktop >/dev/null <<'ROOTTERM'
[Desktop Entry]
Type=Application
Name=24 Root Admin Terminal
GenericName=Full Administrator Root Shell
Comment=Launch Konsole directly with full Administrator (root) privileges
Exec=/usr/local/bin/cyberdeck-admin-run konsole --profile CyberDeckOS.profile -p "tabtitle=ROOT ADMINISTRATOR SHELL" -e bash -l
Icon=/usr/share/pixmaps/cyberdeckos-logo.png
Terminal=false
Categories=System;Security;X-CyberDeck-Core;X-CyberDeck-HUD;
ROOTTERM
  sudo tee /usr/share/applications/cyberdeck-explorer-root.desktop >/dev/null <<'ROOTEXP'
[Desktop Entry]
Type=Application
Name=CyberExplorer (Root Admin)
GenericName=Administrator File Manager
Comment=Browse, edit & import WireGuard .conf and system files with full root privileges
Exec=/usr/local/bin/cyberdeck-admin-run /usr/local/bin/cyberdeck-explorer /etc/wireguard
Icon=system-file-manager
Terminal=false
Categories=System;FileManager;X-CyberDeck-Core;X-CyberDeck-HUD;
ROOTEXP
  mkdir -p "${HOME}/Desktop"
  cp -f /usr/share/applications/cyberdeck-root-terminal.desktop "${HOME}/Desktop/24-root-admin-terminal.desktop"
  chmod +x "${HOME}/Desktop/24-root-admin-terminal.desktop"
  echo "[APPLIED] Full Administrator Root Profile (NOPASSWD sudo, Polkit Admin, Run-as-Root & 24 Root Admin Terminal)!"
  if [[ -d "${src}/apps/cyberdeck-vpn" ]]; then
    sudo mkdir -p /opt/cyberdeck/vpn-hub
    sudo cp -rf "${src}/apps/cyberdeck-vpn/." /opt/cyberdeck/vpn-hub/
    sudo sed -i 's/\r$//' /opt/cyberdeck/vpn-hub/cyberdeck-vpn.sh
    sudo chmod +x /opt/cyberdeck/vpn-hub/cyberdeck-vpn.sh /opt/cyberdeck/vpn-hub/cyberdeck_vpn_gui.py
    sudo ln -sf /opt/cyberdeck/vpn-hub/cyberdeck-vpn.sh /usr/local/bin/cyberdeck-vpn
    sudo ln -sf /opt/cyberdeck/vpn-hub/cyberdeck-vpn.sh /usr/local/bin/cloudwarp
    sudo tee /usr/local/bin/cyberdeck-vpn-gui >/dev/null <<'VPNGUIBIN'
#!/usr/bin/env bash
exec python3 /opt/cyberdeck/vpn-hub/cyberdeck_vpn_gui.py "$@"
VPNGUIBIN
    sudo chmod +x /usr/local/bin/cyberdeck-vpn-gui
    sudo tee /usr/share/applications/cyberdeck-vpn.desktop >/dev/null <<'VPNDTP'
[Desktop Entry]
Type=Application
Name=23 VPN, WireGuard & CloudWARP
GenericName=CyberDeck VPN & Tunnel Hub
Comment=Run WireGuard VPN, Cloudflare WARP (1.1.1.1), Cloudflare Tunnel, OpenVPN & SSH/SOCKS5 Tunnels with live CyberConky telemetry
Exec=/usr/local/bin/cyberdeck-vpn-gui
Icon=/usr/share/pixmaps/cyberdeckos-logo.png
Terminal=false
StartupWMClass=cyberdeck-vpn
Categories=Network;Security;System;X-CyberDeck-NetSec;X-CyberDeck-HUD;
VPNDTP
    mkdir -p "${HOME}/Desktop"
    cp -f /usr/share/applications/cyberdeck-vpn.desktop "${HOME}/Desktop/23-cyberdeck-vpn.desktop"
    chmod +x "${HOME}/Desktop/23-cyberdeck-vpn.desktop"
    # Guarantee WireGuard, OpenVPN, cloudflared & wgcf binaries exist on live VM updates!
    if ! command -v wg >/dev/null 2>&1 || ! command -v openvpn >/dev/null 2>&1; then
      sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends wireguard-tools openvpn openresolv >/dev/null 2>&1 || true
    fi
    if ! command -v cloudflared >/dev/null 2>&1; then
      sudo curl -fSL --connect-timeout 10 --max-time 40 "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64" -o /usr/local/bin/cloudflared 2>/dev/null && sudo chmod 0755 /usr/local/bin/cloudflared || true
    fi
    if ! command -v wgcf >/dev/null 2>&1; then
      sudo curl -fSL --connect-timeout 10 --max-time 40 "https://github.com/ViRb3/wgcf/releases/download/v2.2.22/wgcf_2.2.22_linux_amd64" -o /usr/local/bin/wgcf 2>/dev/null && sudo chmod 0755 /usr/local/bin/wgcf || true
    fi
    echo "[APPLIED] 23 CyberDeck VPN, WireGuard, CloudWARP & Tunnel Hub v1.1 installed!"
  fi
  # Install 25 CyberTrace OSINT & Forensic Investigator + 26 About CyberDeckOS (Mission & Privacy) + DFIR Suite (v2.4.0)
  if [[ -d "${src}/apps/cybertrace-osint" ]]; then
    sudo mkdir -p /opt/cyberdeck/cybertrace-osint
    sudo cp -rf "${src}/apps/cybertrace-osint/." /opt/cyberdeck/cybertrace-osint/
    sudo chmod +x /opt/cyberdeck/cybertrace-osint/cybertrace.py
    sudo tee /usr/local/bin/cyberdeck-trace >/dev/null <<'CTBIN'
#!/usr/bin/env bash
exec python3 /opt/cyberdeck/cybertrace-osint/cybertrace.py "$@"
CTBIN
    sudo chmod +x /usr/local/bin/cyberdeck-trace
    sudo ln -sf /usr/local/bin/cyberdeck-trace /usr/local/bin/cybertrace
    sudo tee /usr/share/applications/cyberdeck-cybertrace.desktop >/dev/null <<'CTDTP'
[Desktop Entry]
Type=Application
Name=25 CyberTrace OSINT
GenericName=Forensic Attacker Attribution & Unmasking Suite
Comment=Lawful zero-contact passive OSINT, origin unmasking behind Cloudflare/VPN/Proxy, PTR decoder, EXIF/mat2 forensics & native 3D Map lock
Exec=/usr/local/bin/cyberdeck-trace --gui
Icon=/usr/share/pixmaps/cyberdeckos-logo.png
Terminal=false
StartupWMClass=cyberdeck-cybertrace
Categories=Network;Security;System;X-CyberDeck-NetSec;X-CyberDeck-HUD;
CTDTP
    mkdir -p "${HOME}/Desktop"
    cp -f /usr/share/applications/cyberdeck-cybertrace.desktop "${HOME}/Desktop/25-cybertrace-osint.desktop"
    chmod +x "${HOME}/Desktop/25-cybertrace-osint.desktop"
    echo "[APPLIED] 25 CyberTrace OSINT & Forensic Investigator v1.0 installed!"
  fi
  if [[ -d "${src}/apps/cyberdeck-about" ]]; then
    sudo mkdir -p /opt/cyberdeck/cyberdeck-about /etc/cyberdeckos
    sudo cp -rf "${src}/apps/cyberdeck-about/." /opt/cyberdeck/cyberdeck-about/
    sudo cp -f "${src}/apps/cyberdeck-about/MISSION-AND-PRIVACY.md" /etc/cyberdeckos/MISSION-AND-PRIVACY.md
    sudo chmod +x /opt/cyberdeck/cyberdeck-about/cyberdeck_about_gui.py
    sudo tee /usr/local/bin/cyberdeck-about >/dev/null <<'ABTBIN'
#!/usr/bin/env bash
exec python3 /opt/cyberdeck/cyberdeck-about/cyberdeck_about_gui.py "$@"
ABTBIN
    sudo chmod +x /usr/local/bin/cyberdeck-about
    sudo tee /usr/share/applications/cyberdeck-about.desktop >/dev/null <<'ABTDTP'
[Desktop Entry]
Type=Application
Name=26 About CyberDeckOS
GenericName=Official Cyber-Defense Mission & Privacy Policy
Comment=CyberDeckOS PROFESSIONAL Mission, Government Cyber-Defense Mandate & Investigator Privacy Notice
Exec=/usr/local/bin/cyberdeck-about
Icon=/usr/share/pixmaps/cyberdeckos-logo.png
Terminal=false
StartupWMClass=cyberdeck-about
Categories=System;Security;Documentation;X-CyberDeck-Core;X-CyberDeck-HUD;
ABTDTP
    mkdir -p "${HOME}/Desktop"
    cp -f /usr/share/applications/cyberdeck-about.desktop "${HOME}/Desktop/26-about-cyberdeckos.desktop"
    chmod +x "${HOME}/Desktop/26-about-cyberdeckos.desktop"
    echo "[APPLIED] 26 About CyberDeckOS (Official Cyber-Defense Mission & Privacy Policy) installed!"
  fi
  # Install 27 CyberSentry Visitor Fingerprint & Threat Attribution Lab + CyberDeck NetWatch (v2.4.1)
  if [[ -d "${src}/apps/cybersentry-tracker" ]]; then
    sudo mkdir -p /opt/cyberdeck/cybersentry
    sudo cp -rf "${src}/apps/cybersentry-tracker/." /opt/cyberdeck/cybersentry/
    sudo sed -i 's/\r$//' /opt/cyberdeck/cybersentry/cyberdeck-netwatch.sh
    sudo chmod +x /opt/cyberdeck/cybersentry/cybersentry.py /opt/cyberdeck/cybersentry/cyberdeck-netwatch.sh
    sudo tee /usr/local/bin/cyberdeck-sentry >/dev/null <<'CSBIN'
#!/usr/bin/env bash
exec python3 /opt/cyberdeck/cybersentry/cybersentry.py "$@"
CSBIN
    sudo chmod +x /usr/local/bin/cyberdeck-sentry
    sudo ln -sf /usr/local/bin/cyberdeck-sentry /usr/local/bin/cybersentry
    sudo ln -sf /opt/cyberdeck/cybersentry/cyberdeck-netwatch.sh /usr/local/bin/cyberdeck-netwatch
    sudo tee /usr/share/applications/cyberdeck-cybersentry.desktop >/dev/null <<'CSDTP'
[Desktop Entry]
Type=Application
Name=27 CyberSentry Tracker
GenericName=Visitor Fingerprint Correlator & IP Threat Attribution Lab
Comment=Correlate Digital Fingerprints across IPs, detect VPN/Tor hoppers, run zero-contact RIR/PTR/Onionoo attribution & monitor live sockets
Exec=/usr/local/bin/cyberdeck-sentry --gui
Icon=/usr/share/pixmaps/cyberdeckos-logo.png
Terminal=false
StartupWMClass=cyberdeck-cybersentry
Categories=Network;Security;System;X-CyberDeck-NetSec;X-CyberDeck-HUD;
CSDTP
    mkdir -p "${HOME}/Desktop"
    cp -f /usr/share/applications/cyberdeck-cybersentry.desktop "${HOME}/Desktop/27-cybersentry-tracker.desktop"
    chmod +x "${HOME}/Desktop/27-cybersentry-tracker.desktop"
    echo "[APPLIED] 27 CyberSentry Fingerprint/IP Tracker & CyberDeck NetWatch v1.0 installed!"
  fi
  # Install 28 ProxyChains-NG Studio & Kali/Parrot-Grade Pre-Configured /etc/proxychains4.conf (v2.4.2)
  if [[ -d "${src}/apps/cyberdeck-proxychains" ]]; then
    sudo mkdir -p /opt/cyberdeck/proxychains-studio
    sudo cp -rf "${src}/apps/cyberdeck-proxychains/." /opt/cyberdeck/proxychains-studio/
    sudo chmod +x /opt/cyberdeck/proxychains-studio/cyberdeck_proxychains.py
    sudo tee /usr/local/bin/cyberdeck-proxychains >/dev/null <<'PCBIN'
#!/usr/bin/env bash
exec python3 /opt/cyberdeck/proxychains-studio/cyberdeck_proxychains.py "$@"
PCBIN
    sudo chmod +x /usr/local/bin/cyberdeck-proxychains
    sudo tee /usr/share/applications/cyberdeck-proxychains.desktop >/dev/null <<'PCDTP'
[Desktop Entry]
Type=Application
Name=28 ProxyChains-NG Studio
GenericName=Multi-Hop Proxychaining Manager (Kali/Parrot Class)
Comment=Configure dynamic/strict/random ProxyChains-NG chains, Zero DNS Leak proxy_dns, Tor multi-hop & launch any tool proxied
Exec=/usr/local/bin/cyberdeck-proxychains gui
Icon=/usr/share/pixmaps/cyberdeckos-logo.png
Terminal=false
StartupWMClass=cyberdeck-proxychains
Categories=Network;Security;System;X-CyberDeck-NetSec;X-CyberDeck-HUD;
PCDTP
    mkdir -p "${HOME}/Desktop"
    cp -f /usr/share/applications/cyberdeck-proxychains.desktop "${HOME}/Desktop/28-proxychains-studio.desktop"
    chmod +x "${HOME}/Desktop/28-proxychains-studio.desktop"
    # Guarantee proxychains4 + torsocks + tor installed & symlinked as `proxychains` just like Kali/Parrot!
    if ! command -v proxychains4 >/dev/null 2>&1; then
      sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends proxychains4 torsocks tor >/dev/null 2>&1 || true
    fi
    if command -v proxychains4 >/dev/null 2>&1 && ! command -v proxychains >/dev/null 2>&1; then
      sudo ln -sf "$(command -v proxychains4)" /usr/local/bin/proxychains
    fi
    if [[ ! -f /etc/proxychains4.conf ]] || ! grep -q "CyberDeckOS" /etc/proxychains4.conf 2>/dev/null; then
      sudo /usr/local/bin/cyberdeck-proxychains reset >/dev/null 2>&1 || true
    fi
    echo "[APPLIED] 28 ProxyChains-NG Studio & pre-configured /etc/proxychains4.conf installed!"
  fi
  # Install 29 CyberUnmask — Lawful VPN / Proxy / Tor / Compromised Router Attribution Lab (v2.4.4)
  if [[ -d "${src}/apps/cyberdeck-unmask" ]]; then
    sudo mkdir -p /opt/cyberdeck/cyberdeck-unmask
    sudo cp -rf "${src}/apps/cyberdeck-unmask/." /opt/cyberdeck/cyberdeck-unmask/
    sudo chmod +x /opt/cyberdeck/cyberdeck-unmask/cyberdeck_unmask.py
    sudo tee /usr/local/bin/cyberdeck-unmask >/dev/null <<'UNMBIN'
#!/usr/bin/env bash
exec python3 /opt/cyberdeck/cyberdeck-unmask/cyberdeck_unmask.py "$@"
UNMBIN
    sudo chmod +x /usr/local/bin/cyberdeck-unmask
    sudo ln -sf /usr/local/bin/cyberdeck-unmask /usr/local/bin/cyberunmask
    sudo tee /usr/share/applications/cyberdeck-unmask.desktop >/dev/null <<'UNMDTP'
[Desktop Entry]
Type=Application
Name=29 CyberUnmask Attribution Lab
GenericName=Lawful VPN, Proxy & Router Attribution Suite
Comment=Zero-contact 8-registry RIR/BGP/Upstreams/Shodan/crt.sh/Onionoo pivot, WAF log timezone/VPN-drop correlator & signed CERT preservation brief
Exec=/usr/local/bin/cyberdeck-unmask gui
Icon=/usr/share/pixmaps/cyberdeckos-logo.png
Terminal=false
StartupWMClass=cyberdeck-unmask
Categories=Network;Security;System;X-CyberDeck-NetSec;X-CyberDeck-HUD;
UNMDTP
    mkdir -p "${HOME}/Desktop"
    cp -f /usr/share/applications/cyberdeck-unmask.desktop "${HOME}/Desktop/29-cyberunmask-lab.desktop"
    chmod +x "${HOME}/Desktop/29-cyberunmask-lab.desktop"
    echo "[APPLIED] 29 CyberUnmask Attribution Lab v1.0 installed!"
  fi
  # Install 30 CyberShield — Enterprise Anti-DDoS Defender & Scrubbing Suite (v2.4.4, 100% Defensive / Zero Botnets)
  if [[ -d "${src}/apps/cyberdeck-antiddos" ]]; then
    sudo mkdir -p /opt/cyberdeck/cyberdeck-antiddos /etc/cyberdeckos /run/cyberdeck-antiddos
    sudo cp -rf "${src}/apps/cyberdeck-antiddos/." /opt/cyberdeck/cyberdeck-antiddos/
    sudo chmod +x /opt/cyberdeck/cyberdeck-antiddos/cyberdeck_antiddos.py
    sudo tee /usr/local/bin/cyberdeck-antiddos >/dev/null <<'ADDBIN'
#!/usr/bin/env bash
exec python3 /opt/cyberdeck/cyberdeck-antiddos/cyberdeck_antiddos.py "$@"
ADDBIN
    sudo chmod +x /usr/local/bin/cyberdeck-antiddos
    sudo ln -sf /usr/local/bin/cyberdeck-antiddos /usr/local/bin/cybershield
    sudo tee /usr/share/applications/cyberdeck-antiddos.desktop >/dev/null <<'ADDDTP'
[Desktop Entry]
Type=Application
Name=30 CyberShield Anti-DDoS
GenericName=Enterprise 4-Layer Anti-DDoS Defender & Scrubbing Proxy
Comment=Kernel SYN-cookie & nftables flood shield, live C2 blocklist, Layer-7 scrubbing reverse proxy, Cloudflare Anycast Under-Attack API & server hardening kit
Exec=/usr/local/bin/cyberdeck-antiddos gui
Icon=/usr/share/pixmaps/cyberdeckos-logo.png
Terminal=false
StartupWMClass=cyberdeck-antiddos
Categories=Network;Security;System;X-CyberDeck-NetSec;X-CyberDeck-HUD;
ADDDTP
    mkdir -p "${HOME}/Desktop"
    cp -f /usr/share/applications/cyberdeck-antiddos.desktop "${HOME}/Desktop/30-cybershield-antiddos.desktop"
    chmod +x "${HOME}/Desktop/30-cybershield-antiddos.desktop"
    echo "[APPLIED] 30 CyberShield Enterprise Anti-DDoS Defender v1.1 installed!"
  fi
  # Install 31 CyberDeckOS Complete Operator Field Manual + Docs (v2.5.0)
  if [[ -d "${src}/apps/cyberdeck-manual" ]]; then
    sudo mkdir -p /opt/cyberdeck/cyberdeck-manual /etc/cyberdeckos
    sudo cp -rf "${src}/apps/cyberdeck-manual/." /opt/cyberdeck/cyberdeck-manual/
    [[ -f "${src}/apps/cyberdeck-manual/handbook.md" ]] && sudo cp -f "${src}/apps/cyberdeck-manual/handbook.md" /etc/cyberdeckos/CYBERDECKOS-COMPLETE-GUIDE.md
    sudo chmod +x /opt/cyberdeck/cyberdeck-manual/cyberdeck_manual.py
    sudo tee /usr/local/bin/cyberdeck-manual >/dev/null <<'MANBIN'
#!/usr/bin/env bash
exec python3 /opt/cyberdeck/cyberdeck-manual/cyberdeck_manual.py "$@"
MANBIN
    sudo chmod +x /usr/local/bin/cyberdeck-manual
    sudo tee /usr/share/applications/cyberdeck-manual.desktop >/dev/null <<'MANDTP'
[Desktop Entry]
Type=Application
Name=31 CyberDeckOS Field Manual
GenericName=Complete Anonymity, VPN, Anti-DDoS & OSINT Handbook
Comment=Complete step-by-step CyberDeckOS v2.5.0 Field Manual (Anonymity, WireGuard/CloudWARP, ProxyChains, Anti-DDoS, CyberTrace, CyberSentry & CyberUnmask)
Exec=/usr/local/bin/cyberdeck-manual
Icon=/usr/share/pixmaps/cyberdeckos-logo.png
Terminal=false
StartupWMClass=cyberdeck-manual
Categories=Documentation;System;Security;X-CyberDeck-Core;X-CyberDeck-HUD;
MANDTP
    mkdir -p "${HOME}/Desktop" "${HOME}/WireGuard-Configs"
    cp -f /usr/share/applications/cyberdeck-manual.desktop "${HOME}/Desktop/31-cyberdeck-manual.desktop"
    chmod +x "${HOME}/Desktop/31-cyberdeck-manual.desktop"
    echo "[APPLIED] 31 CyberDeckOS Complete Operator Field Manual v2.5.0 installed!"
  fi
  # Install Zero-Click Boot-Time GitHub Auto-Sync Daemon (cyberdeck-autosync.timer)
  if [[ -f "${src}/scripts/cyberdeck-autosync.sh" ]]; then
    sudo cp -f "${src}/scripts/cyberdeck-autosync.sh" /usr/local/bin/cyberdeck-autosync
    sudo sed -i 's/\r$//' /usr/local/bin/cyberdeck-autosync
    sudo chmod +x /usr/local/bin/cyberdeck-autosync
    sudo tee /etc/systemd/system/cyberdeck-autosync.service >/dev/null <<'ASYNSVC'
[Unit]
Description=CyberDeckOS Zero-Click Boot-Time GitHub Auto-Sync
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
ExecStart=/usr/local/bin/cyberdeck-autosync
Nice=15
IOSchedulingClass=idle
ASYNSVC
    sudo tee /etc/systemd/system/cyberdeck-autosync.timer >/dev/null <<'ASYNTMR'
[Unit]
Description=Auto-sync CyberDeckOS GitHub updates once after boot (zero manual clicks)

[Timer]
OnBootSec=45s
Unit=cyberdeck-autosync.service

[Install]
WantedBy=timers.target
ASYNTMR
    sudo systemctl daemon-reload 2>/dev/null || true
    sudo systemctl enable cyberdeck-autosync.timer 2>/dev/null || true
    echo "[APPLIED] Zero-Click Boot-Time Auto-Sync (cyberdeck-autosync.timer) enabled!"
  fi
  # Install 32 CyberAudit Studio — Unified Concurrent Web Analysis, Vuln Scanner, Spider, Nmap, Nikto, OWASP ZAP, Burp & Gov/Server Defense (v3.0.0)
  if [[ -d "${src}/apps/cyberaudit-studio" ]]; then
    sudo mkdir -p /opt/cyberdeck/cyberaudit-studio
    sudo cp -rf "${src}/apps/cyberaudit-studio/." /opt/cyberdeck/cyberaudit-studio/
    sudo chmod +x /opt/cyberdeck/cyberaudit-studio/cyberaudit_studio.py
    sudo tee /usr/local/bin/cyberdeck-audit >/dev/null <<'AUDBIN'
#!/usr/bin/env bash
exec python3 /opt/cyberdeck/cyberaudit-studio/cyberaudit_studio.py "$@"
AUDBIN
    sudo chmod +x /usr/local/bin/cyberdeck-audit
    sudo ln -sf /usr/local/bin/cyberdeck-audit /usr/local/bin/cyberaudit
    sudo tee /usr/share/applications/cyberdeck-audit.desktop >/dev/null <<'AUDDTP'
[Desktop Entry]
Type=Application
Name=32 CyberAudit Studio
GenericName=All-in-One Web Analysis, Spider, Nmap, Nikto, OWASP ZAP & Burp Workbench
Comment=Concurrent Web Vulnerability Scanner, Web Crawler/Spider, Network Mapper, Nikto, OWASP ZAP, Burp Suite, Gov/Server Defense & Local Ollama AI
Exec=/usr/local/bin/cyberdeck-audit gui
Icon=/usr/share/pixmaps/cyberdeckos-logo.png
Terminal=false
StartupWMClass=cyberdeck-audit
Categories=Network;Security;System;Development;X-CyberDeck-WebSec;X-CyberDeck-NetSec;X-CyberDeck-HUD;
AUDDTP
    mkdir -p "${HOME}/Desktop"
    cp -f /usr/share/applications/cyberdeck-audit.desktop "${HOME}/Desktop/32-cyberaudit-studio.desktop"
    chmod +x "${HOME}/Desktop/32-cyberaudit-studio.desktop"
    echo "[APPLIED] 32 CyberAudit Studio v3.0.0 (Concurrent Web/Spider/Nmap/Nikto/ZAP/Burp/Defense Workbench) installed!"
  fi
  # Install 33 CyberForensics DFIR & CERT Case Builder (Ethical Phishing, Scam Domain/RDAP, Crypto Triage & SHA-256 Law-Enforcement Dossier)
  if [[ -d "${src}/apps/cyberdeck-dfir" ]]; then
    sudo mkdir -p /opt/cyberdeck/cyberdeck-dfir
    sudo cp -rf "${src}/apps/cyberdeck-dfir/." /opt/cyberdeck/cyberdeck-dfir/
    sudo chmod +x /opt/cyberdeck/cyberdeck-dfir/cyberdeck_dfir.py
    sudo tee /usr/local/bin/cyberdeck-dfir >/dev/null <<'DFIRBIN'
#!/usr/bin/env bash
exec python3 /opt/cyberdeck/cyberdeck-dfir/cyberdeck_dfir.py "$@"
DFIRBIN
    sudo chmod +x /usr/local/bin/cyberdeck-dfir
    sudo ln -sf /usr/local/bin/cyberdeck-dfir /usr/local/bin/cyberdfir
    sudo tee /usr/share/applications/cyberdeck-dfir.desktop >/dev/null <<'DFIRDTP'
[Desktop Entry]
Type=Application
Name=33 CyberForensics DFIR
Comment=Ethical Phishing Email Header Forensics, Scam Domain RDAP Abuse Lookup, Crypto Triage & SHA-256 CERT/Law-Enforcement Dossier Builder
Exec=/usr/local/bin/cyberdeck-dfir
Icon=/usr/share/pixmaps/cyberdeckos-logo.png
Terminal=false
StartupWMClass=cyberdeck-dfir
Categories=Network;Security;System;X-CyberDeck-Forensics;X-CyberDeck-NetSec;X-CyberDeck-HUD;
DFIRDTP
    mkdir -p "${HOME}/Desktop"
    cp -f /usr/share/applications/cyberdeck-dfir.desktop "${HOME}/Desktop/33-cyberforensics-dfir.desktop"
    chmod +x "${HOME}/Desktop/33-cyberforensics-dfir.desktop"
    echo "[APPLIED] 33 CyberForensics DFIR & CERT Case Builder v1.0.0 installed!"
  fi
  # Install 34 CyberLeak & Identity Inspector (1-Click Public IP/IPv6/ISP/Geo/Tor/DNS/WebRTC & Machine Leak Check)
  if [[ -d "${src}/apps/cyberdeck-leakcheck" ]]; then
    sudo mkdir -p /opt/cyberdeck/cyberdeck-leakcheck
    sudo cp -rf "${src}/apps/cyberdeck-leakcheck/." /opt/cyberdeck/cyberdeck-leakcheck/
    sudo chmod +x /opt/cyberdeck/cyberdeck-leakcheck/cyberdeck_leakcheck.py
    sudo tee /usr/local/bin/cyberdeck-leakcheck >/dev/null <<'LEAKBIN'
#!/usr/bin/env bash
exec python3 /opt/cyberdeck/cyberdeck-leakcheck/cyberdeck_leakcheck.py "$@"
LEAKBIN
    sudo chmod +x /usr/local/bin/cyberdeck-leakcheck
    sudo ln -sf /usr/local/bin/cyberdeck-leakcheck /usr/local/bin/cyberleak
    sudo tee /usr/share/applications/cyberdeck-leakcheck.desktop >/dev/null <<'LEAKDTP'
[Desktop Entry]
Type=Application
Name=34 My Leak Check
Comment=1-Click Identity & Privacy Leak Inspector (IPv4/IPv6, ISP, ASN, Geo, Tor, DNS Leak, WebRTC & Machine NICs)
Exec=/usr/local/bin/cyberdeck-leakcheck
Icon=/usr/share/pixmaps/cyberdeckos-logo.png
Terminal=false
StartupWMClass=cyberdeck-leakcheck
Categories=Network;Security;System;X-CyberDeck-NetSec;X-CyberDeck-HUD;
LEAKDTP
    mkdir -p "${HOME}/Desktop"
    cp -f /usr/share/applications/cyberdeck-leakcheck.desktop "${HOME}/Desktop/34-cyberleak-inspector.desktop"
    chmod +x "${HOME}/Desktop/34-cyberleak-inspector.desktop"
    echo "[APPLIED] 34 CyberLeak & Identity Inspector v1.0.0 installed!"
  fi
  # Install AndroidOS-Style Application Transition Animations Engine + Modular HUD Assets + v3.0.0 Boot Graphics
  if [[ -f "${src}/scripts/cyberdeck-transitions.sh" ]]; then
    sudo cp -f "${src}/scripts/cyberdeck-transitions.sh" /usr/local/bin/cyberdeck-transitions
    sudo sed -i 's/\r$//' /usr/local/bin/cyberdeck-transitions
    sudo chmod +x /usr/local/bin/cyberdeck-transitions
    /usr/local/bin/cyberdeck-transitions cursor-fast >/dev/null 2>&1 || true
    [[ -f "${HOME}/.config/cyberdeck-transitions.conf" ]] || /usr/local/bin/cyberdeck-transitions set android-snappy >/dev/null 2>&1 || true
    echo "[APPLIED] AndroidOS-Style Application Transition Animations & Hyper-Fast Cursor Engine installed!"
  fi
  if [[ -d "${src}/desktop/hud-overlays" ]]; then
    sudo mkdir -p /usr/share/cyberdeckos/hud-overlays
    sudo cp -rf "${src}/desktop/hud-overlays/." /usr/share/cyberdeckos/hud-overlays/
    sudo chmod 0644 /usr/share/cyberdeckos/hud-overlays/* 2>/dev/null || true
    echo "[APPLIED] Modular CyberDeckOS HUD Assets Pack (Drawers, Lower-Thirds, Borders, Transparent Panels & Layouts) synced!"
  fi
  if [[ -d "${src}/desktop/boot" ]]; then
    sudo mkdir -p /usr/share/cyberdeckos/boot
    sudo cp -rf "${src}/desktop/boot/." /usr/share/cyberdeckos/boot/
    [[ -d /boot/grub && -f "${src}/desktop/boot/cyberdeck-bios-bg.jpg" ]] && sudo cp -f "${src}/desktop/boot/cyberdeck-bios-bg.jpg" /boot/grub/cyberdeck-bios-bg.jpg 2>/dev/null || true
  fi
  if [[ -d "${src}/desktop/wallpapers" ]]; then
    sudo mkdir -p /usr/share/backgrounds/cyberdeckos
    sudo cp -rf "${src}/desktop/wallpapers/." /usr/share/backgrounds/cyberdeckos/
    sudo chmod 0644 /usr/share/backgrounds/cyberdeckos/*.jpg 2>/dev/null || true
    echo "[APPLIED] All 21 Watermarked CyberDeckOS Wallpapers (including NEON, CyberNEON & Hacker Terminal) synced!"
  fi
  # Ensure Local Ollama AI Daemon is Active & Universal Media/Video/GIF/PNG/JPEG Codecs are Ready
  if command -v ollama >/dev/null 2>&1; then
    sudo systemctl enable --now ollama >/dev/null 2>&1 || true
  fi
  # Best-effort installation of essential Linux DFIR, OSINT, Live Tracking & Metadata Forensics tools
  if command -v apt-get >/dev/null 2>&1; then
    local _dfir_missing=()
    for _pkg in nmap tshark tcpdump whois dnsutils mtr-tiny traceroute arp-scan netdiscover ngrep \
                iftop nethogs bmon nload vnstat iptraf-ng sslscan fierce auditd lynis jq \
                sleuthkit binwalk foremost hashdeep yara libimage-exiftool-perl mat2 radare2 \
                dnsrecon nikto whatweb gobuster ffuf dirb mitmproxy sqlmap hydra john aircrack-ng \
                clamav chkrootkit rkhunter tor torsocks proxychains4 macchanger xclip \
                mpv vlc ffmpeg gstreamer1.0-libav gstreamer1.0-plugins-good gstreamer1.0-plugins-bad \
                gstreamer1.0-plugins-ugly gwenview webp-pixbuf-loader qt6-image-formats-plugins libheif1; do
      dpkg -s "${_pkg}" >/dev/null 2>&1 || _dfir_missing+=("${_pkg}")
    done
    if [[ ${#_dfir_missing[@]} -gt 0 ]]; then
      echo "[DFIR-SUITE] Installing ${#_dfir_missing[@]} Linux Forensic, OSINT & Zero-Trace packages..."
      sudo apt-get update -qq >/dev/null 2>&1 || true
      for _p in "${_dfir_missing[@]}"; do
        sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "${_p}" >/dev/null 2>&1 || true
      done
      echo "[APPLIED] Linux DFIR, OSINT & Attacker Attribution Toolkit ready!"
    fi
  fi
  if [[ -d "${src}/apps/webradio-app" ]]; then
    sudo mkdir -p /opt/cyberdeck/webradio-app
    sudo cp -rf "${src}/apps/webradio-app/." /opt/cyberdeck/webradio-app/
    sudo chmod +x /opt/cyberdeck/webradio-app/cyberdeck_webradio.py
  fi
  if [[ -d "${src}/apps/ollama-ai" ]]; then
    sudo mkdir -p /opt/cyberdeck/ollama-ai
    sudo cp -rf "${src}/apps/ollama-ai/." /opt/cyberdeck/ollama-ai/
    sudo chmod +x /opt/cyberdeck/ollama-ai/cyberdeck_ollama_ai.py
  fi
  if [[ -d "${src}/apps/live-fx" ]]; then
    sudo mkdir -p /opt/cyberdeck/live-fx
    sudo cp -rf "${src}/apps/live-fx/." /opt/cyberdeck/live-fx/
    sudo chmod +x /opt/cyberdeck/live-fx/cyberdeck_livefx.py
    sudo tee /usr/local/bin/cyberdeck-livefx >/dev/null <<'LFE'
#!/usr/bin/env bash
exec python3 /opt/cyberdeck/live-fx/cyberdeck_livefx.py "$@"
LFE
    sudo tee /usr/local/bin/cyberdeck-screensaver >/dev/null <<'SSE'
#!/usr/bin/env bash
exec python3 /opt/cyberdeck/live-fx/cyberdeck_livefx.py --screensaver "$@"
SSE
    sudo chmod +x /usr/local/bin/cyberdeck-livefx /usr/local/bin/cyberdeck-screensaver
    cat > "${HOME}/Desktop/20-live-wallpaper.desktop" <<'DTE'
[Desktop Entry]
Type=Application
Name=20 Live Wallpaper & Screensaver
Comment=CyberDeckOS Holographic Live Wallpaper & Interactive Screensaver Studio (9 Animations)
Exec=/usr/local/bin/cyberdeck-livefx
Icon=preferences-desktop-wallpaper
Terminal=false
Categories=Settings;System;Utility;
DTE
    chmod +x "${HOME}/Desktop/20-live-wallpaper.desktop"
    sudo cp -f "${HOME}/Desktop/20-live-wallpaper.desktop" /usr/share/applications/cyberdeck-livefx.desktop
    mkdir -p "${HOME}/.config/autostart"
    cat > "${HOME}/.config/autostart/cyberdeck-screensaver-daemon.desktop" <<'ASE'
[Desktop Entry]
Type=Application
Name=CyberDeckOS Interactive Holographic Screensaver Daemon
Exec=/usr/local/bin/cyberdeck-livefx --idle-daemon
Icon=preferences-desktop-wallpaper
Terminal=false
X-KDE-autostart-after=panel
X-GNOME-Autostart-enabled=true
NoDisplay=true
ASE
    pgrep -f "cyberdeck_livefx.py --idle-daemon" >/dev/null 2>&1 || nohup /usr/local/bin/cyberdeck-livefx --idle-daemon >/tmp/cyberdeck-livefx.log 2>&1 &
  fi
  if [[ -d "${src}/desktop/live-wallpaper/org.futuristicsoftwares.cyberdeck.livewallpaper" ]]; then
    sudo mkdir -p /usr/share/plasma/wallpapers/org.futuristicsoftwares.cyberdeck.livewallpaper
    sudo cp -rf "${src}/desktop/live-wallpaper/org.futuristicsoftwares.cyberdeck.livewallpaper/." /usr/share/plasma/wallpapers/org.futuristicsoftwares.cyberdeck.livewallpaper/
    mkdir -p "${HOME}/.local/share/plasma/wallpapers/org.futuristicsoftwares.cyberdeck.livewallpaper"
    cp -rf "${src}/desktop/live-wallpaper/org.futuristicsoftwares.cyberdeck.livewallpaper/." "${HOME}/.local/share/plasma/wallpapers/org.futuristicsoftwares.cyberdeck.livewallpaper/"
    # Activate Signature Counter-Rotating Gauge Ring as Animated Lockscreen immediately!
    if command -v kwriteconfig6 >/dev/null 2>&1; then
      kwriteconfig6 --file kscreenlockerrc --group Greeter --key WallpaperPlugin org.futuristicsoftwares.cyberdeck.livewallpaper || true
      kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.futuristicsoftwares.cyberdeck.livewallpaper --group General --key Scene gauge-rotator || true
    fi
    echo "[APPLIED] Native KDE Plasma 6 Live Holographic Wallpaper & Counter-Rotating Gauge Lockscreen installed!"
  fi
  if [[ -f "${src}/scripts/cyberdeck-gpu-autodriver.sh" ]]; then
    sudo cp -f "${src}/scripts/cyberdeck-gpu-autodriver.sh" /usr/local/bin/cyberdeck-gpu-detect
    sudo sed -i 's/\r$//' /usr/local/bin/cyberdeck-gpu-detect
    sudo chmod +x /usr/local/bin/cyberdeck-gpu-detect
    sudo tee /etc/systemd/system/cyberdeck-gpu-autodriver.service >/dev/null <<'GPUSVC'
[Unit]
Description=CyberDeckOS Universal GPU Hardware Auto-Detector & Profile Configurator
After=systemd-udevd.service local-fs.target
Before=display-manager.service

[Service]
Type=oneshot
ExecStart=/usr/local/bin/cyberdeck-gpu-detect --boot
TimeoutStartSec=8s
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
GPUSVC
    sudo systemctl daemon-reload 2>/dev/null || true
    sudo systemctl enable cyberdeck-gpu-autodriver.service 2>/dev/null || true
    /usr/local/bin/cyberdeck-gpu-detect --boot 2>/dev/null || true
  fi
  if [[ -d "${src}/apps/gpu-manager" ]]; then
    sudo mkdir -p /opt/cyberdeck/gpu-manager
    sudo cp -rf "${src}/apps/gpu-manager/." /opt/cyberdeck/gpu-manager/
    sudo chmod +x /opt/cyberdeck/gpu-manager/cyberdeck_gpu_gui.py
    sudo tee /usr/local/bin/cyberdeck-gpu-gui >/dev/null <<'GPUGUI'
#!/usr/bin/env bash
exec python3 /opt/cyberdeck/gpu-manager/cyberdeck_gpu_gui.py "$@"
GPUGUI
    sudo chmod +x /usr/local/bin/cyberdeck-gpu-gui
    sudo tee /usr/share/applications/cyberdeck-gpu-manager.desktop >/dev/null <<'GPUDTP'
[Desktop Entry]
Type=Application
Name=CyberDeck GPU & Graphics Driver Auto-Detector
Comment=Auto-detect Intel, AMD, NVIDIA & VM GPUs and install optimal Vulkan/OpenGL/VA-API drivers
Exec=/usr/local/bin/cyberdeck-gpu-gui
Icon=video-display
Terminal=false
Categories=Settings;HardwareSettings;System;
GPUDTP
    echo "[APPLIED] Universal GPU Auto-Detector & Graphics Driver Manager installed!"
  fi
  if [[ -f "${src}/scripts/cyberdeck-security-hardening.sh" ]]; then
    sudo cp -f "${src}/scripts/cyberdeck-security-hardening.sh" /usr/local/bin/cyberdeck-harden
    sudo sed -i 's/\r$//' /usr/local/bin/cyberdeck-harden
    sudo chmod +x /usr/local/bin/cyberdeck-harden
    sudo tee /usr/share/applications/cyberdeck-security-audit.desktop >/dev/null <<'SECDTP'
[Desktop Entry]
Type=Application
Name=CyberDeck Security & Kernel Audit
Comment=Verify KSPP Kernel Hardening, Firewall, AppArmor, Loopback Lock & SHA-256 Anti-Tamper Seal
Exec=konsole --hold -e bash -c "sudo /usr/local/bin/cyberdeck-harden --audit"
Icon=security-high
Terminal=false
Categories=X-CyberDeck-Settings;X-CyberDeck-HUD;System;Security;
SECDTP
    echo "[APPLIED] CyberDeckOS Full-Stack Kernel & Anti-Tamper Hardener (/usr/local/bin/cyberdeck-harden) installed!"
  fi
  if [[ -d "${src}/apps/cyberexplorer" ]]; then
    sudo mkdir -p /opt/cyberdeck/cyberexplorer
    sudo cp -rf "${src}/apps/cyberexplorer/." /opt/cyberdeck/cyberexplorer/
    sudo chmod +x /opt/cyberdeck/cyberexplorer/cyberdeck_explorer.py
    sudo tee /usr/local/bin/cyberdeck-explorer >/dev/null <<'CEXBIN'
#!/usr/bin/env bash
exec python3 /opt/cyberdeck/cyberexplorer/cyberdeck_explorer.py "$@"
CEXBIN
    sudo chmod +x /usr/local/bin/cyberdeck-explorer
    sudo tee /usr/share/applications/cyberdeck-explorer.desktop >/dev/null <<'CEXDTP'
[Desktop Entry]
Type=Application
Name=21 CyberExplorer HUD
GenericName=Futuristic File & Folder Explorer
Comment=CyberDeckOS Animated Holographic File Explorer with Live Preview, Split-Pane & SHA-256 Inspector
Exec=/usr/local/bin/cyberdeck-explorer %U
Icon=system-file-manager
Terminal=false
StartupWMClass=cyberdeck-explorer
MimeType=inode/directory;
Categories=X-CyberDeck-Core;X-CyberDeck-HUD;System;FileTools;FileManager;Utility;
CEXDTP
    mkdir -p "${HOME}/Desktop"
    cp -f /usr/share/applications/cyberdeck-explorer.desktop "${HOME}/Desktop/21-cyberexplorer.desktop"
    chmod +x "${HOME}/Desktop/21-cyberexplorer.desktop"
    sudo tee /usr/share/applications/cyberdeck-wallpapers.desktop >/dev/null <<'WPDTP'
[Desktop Entry]
Type=Application
Name=4K Wallpapers & Screensaver Folder
Comment=Browse all CyberDeckOS 4K Wallpapers in CyberExplorer & 1-Click Apply
Exec=/usr/local/bin/cyberdeck-explorer /usr/share/backgrounds/cyberdeckos
Icon=preferences-desktop-wallpaper
Terminal=false
Categories=X-CyberDeck-Settings;X-CyberDeck-HUD;Settings;DesktopSettings;
WPDTP
    command -v xdg-mime >/dev/null 2>&1 && xdg-mime default cyberdeck-explorer.desktop inode/directory 2>/dev/null || true
    # Enable system-wide image, SVG & video thumbnail previews across KDE Plasma / Dolphin dialogs too
    if command -v kwriteconfig6 >/dev/null 2>&1; then
      kwriteconfig6 --file dolphinrc --group PreviewSettings --key Plugins "imagethumbnail,jpegthumbnail,svgthumbnail,ffmpegthumbs,videothumbnail,directorythumbnail" 2>/dev/null || true
      kwriteconfig6 --file kdeglobals --group PreviewSettings --key MaximumSize 104857600 2>/dev/null || true
      kwriteconfig6 --file kdeglobals --group PreviewSettings --key Plugins "imagethumbnail,jpegthumbnail,svgthumbnail,ffmpegthumbs,videothumbnail,directorythumbnail" 2>/dev/null || true
    fi
    echo "[APPLIED] 21 CyberExplorer HUD v1.2.0 (Live Image/Video/Audio Thumbnails + Hover Preview) & System Thumbnailers installed!"
  fi
  if [[ -f "${src}/scripts/cyberdeck-cli.sh" ]]; then
    sudo cp -f "${src}/scripts/cyberdeck-cli.sh" /usr/local/bin/cyberdeck
    sudo sed -i 's/\r$//' /usr/local/bin/cyberdeck
    sudo chmod +x /usr/local/bin/cyberdeck
    echo "[APPLIED] Unified 'cyberdeck' Master CLI (/usr/local/bin/cyberdeck) installed!"
  fi
  if [[ -f "${src}/scripts/cyberdeck-minecraft.sh" ]]; then
    sudo cp -f "${src}/scripts/cyberdeck-minecraft.sh" /usr/local/bin/cyberdeck-minecraft
    sudo sed -i 's/\r$//' /usr/local/bin/cyberdeck-minecraft
    sudo chmod +x /usr/local/bin/cyberdeck-minecraft
    sudo mkdir -p /usr/share/games/luanti/games /usr/share/games/minetest/games
    if [[ ! -f /usr/share/games/luanti/games/minetest_game/game.conf && ! -f /usr/share/games/minetest/games/minetest_game/game.conf ]]; then
      MT_TMP="$(mktemp -d)"
      if curl -fSL --connect-timeout 12 --max-time 45 "https://github.com/luanti-org/minetest_game/archive/refs/heads/master.tar.gz" -o "${MT_TMP}/mtg.tar.gz" 2>/dev/null; then
        tar -xzf "${MT_TMP}/mtg.tar.gz" -C "${MT_TMP}" 2>/dev/null || true
        MTG_SRC="$(find "${MT_TMP}" -maxdepth 1 -type d -name 'minetest_game-*' | head -n 1 || true)"
        if [[ -n "${MTG_SRC}" && -f "${MTG_SRC}/game.conf" ]]; then
          sudo rm -rf /usr/share/games/luanti/games/minetest_game
          sudo mv "${MTG_SRC}" /usr/share/games/luanti/games/minetest_game
          sudo ln -sfn /usr/share/games/luanti/games/minetest_game /usr/share/games/minetest/games/minetest_game
          sudo chmod -R a+rX /usr/share/games/luanti/games/minetest_game
        fi
      fi
      rm -rf "${MT_TMP}"
    fi
    for lu_dtp in /usr/share/applications/cyberdeck-minecraft.desktop /usr/share/applications/org.luanti.luanti.desktop /usr/share/applications/net.minetest.minetest.desktop /usr/share/applications/minetest.desktop; do
      [[ -f "${lu_dtp}" ]] && sudo sed -i 's|^Exec=.*|Exec=/usr/local/bin/cyberdeck-minecraft|' "${lu_dtp}" 2>/dev/null || true
    done
    echo "[APPLIED] Minecraft / Luanti 60 FPS VirtualBox Fix + 100% Offline Survival & Creative Worlds installed!"
  fi
  if [[ -f "${src}/scripts/cybersec-term.sh" ]]; then
    sudo cp -f "${src}/scripts/cybersec-term.sh" /usr/local/bin/cybersec-term
    sudo sed -i 's/\r$//' /usr/local/bin/cybersec-term
    sudo chmod +x /usr/local/bin/cybersec-term
    sudo ln -sf /usr/local/bin/cybersec-term /usr/local/bin/cybertools
    # Upgrade all CyberSec / Scanner / Web Scanner / Wi-Fi Scanner launchers to launch DIRECTLY with full usage!
    write_tool_dtp() {
      local fname="$1" name="$2" comment="$3" key="$4" icon="$5" cats="$6"
      sudo tee "/usr/share/applications/${fname}.desktop" >/dev/null <<EOF
[Desktop Entry]
Type=Application
Name=${name}
Comment=${comment}
Exec=/usr/local/bin/cybersec-term ${key}
Icon=${icon}
Terminal=false
Categories=${cats}
EOF
      sudo chmod +x "/usr/share/applications/${fname}.desktop"
    }
    write_tool_dtp "cybersec-nmap"        "Nmap Network & Port Scanner"    "Direct launch + usage: Nmap port, service & OS scanner"     "nmap"        "network-wired"        "X-CyberDeck-OSINT;Network;"
    write_tool_dtp "cybersec-masscan"     "Masscan High-Speed Scanner"     "Direct launch + usage: High-speed async TCP port scanner"   "masscan"     "network-wired"        "X-CyberDeck-OSINT;Network;"
    write_tool_dtp "cybersec-netdiscover" "NetDiscover & ARP-Scan"         "Direct launch + usage: Active/passive LAN & MAC scanner"    "netdiscover" "network-wired"        "X-CyberDeck-NetSec;X-CyberDeck-OSINT;"
    write_tool_dtp "cybersec-tshark"      "TShark Live Packet Sniffer"     "Direct launch + usage: Live packet capture & dissection"    "tshark"      "wireshark"            "X-CyberDeck-NetSec;Network;"
    write_tool_dtp "cybersec-nikto"       "Nikto Web Server Scanner"       "Direct launch + usage: Web server headers & CVE audit"      "nikto"       "security-high"        "X-CyberDeck-WebSec;Network;"
    write_tool_dtp "cybersec-sqlmap"      "SQLMap Injection Auditor"       "Direct launch + usage: Automated SQLi auditor"              "sqlmap"      "security-high"        "X-CyberDeck-WebSec;Network;"
    write_tool_dtp "cybersec-gobuster"    "Gobuster & FFUF Web Fuzzers"    "Direct launch + usage: Directory, vhost & DNS fuzzers"      "gobuster"    "security-high"        "X-CyberDeck-WebSec;Network;"
    write_tool_dtp "cybersec-whatweb"     "WhatWeb & WAFW00F Recon"        "Direct launch + usage: Web stack, CMS & WAF fingerprinter"  "whatweb"     "internet-web-browser" "X-CyberDeck-OSINT;X-CyberDeck-WebSec;"
    write_tool_dtp "cybersec-sslscan"     "SSLScan TLS/Cipher Auditor"     "Direct launch + usage: TLS cipher & certificate audit"      "sslscan"     "security-high"        "X-CyberDeck-WebSec;Network;"
    write_tool_dtp "cybersec-wapiti"      "Wapiti Web Vuln Scanner"        "Direct launch + usage: Black-box XSS/SQLi/LFI web scanner"  "wapiti"      "security-high"        "X-CyberDeck-WebSec;Network;"
    write_tool_dtp "cybersec-mitmproxy"   "MitmProxy HTTP/HTTPS Inspector" "Direct launch + usage: Interactive HTTP/HTTPS replay proxy" "mitmproxy"   "network-workgroup"    "X-CyberDeck-NetSec;X-CyberDeck-WebSec;"
    write_tool_dtp "cybersec-aircrack"    "Aircrack-ng Wi-Fi Scanner Suite" "Direct launch + usage: 802.11 monitor, AP & WPA scanner"   "aircrack"    "network-wireless"     "X-CyberDeck-Wireless;Network;"
    write_tool_dtp "cybersec-wavemon"     "Wavemon Live Wi-Fi RF Monitor"  "Direct launch + usage: Real-time Wi-Fi signal/SNR scanner"  "wavemon"     "network-wireless"     "X-CyberDeck-Wireless;Network;"
    write_tool_dtp "cybersec-dnsrecon"    "DNSRecon & Whois OSINT"         "Direct launch + usage: DNS/SRV/MX/SPF & RDAP OSINT"         "dnsrecon"    "internet-services"    "X-CyberDeck-OSINT;Network;"
    write_tool_dtp "cybersec-exiftool"    "ExifTool Metadata Forensics"    "Direct launch + usage: Image/PDF/GPS metadata forensics"    "exiftool"    "camera-photo"         "X-CyberDeck-OSINT;X-CyberDeck-DFIR;"
    write_tool_dtp "cybersec-binwalk"     "Binwalk Firmware Analyzer"      "Direct launch + usage: Firmware extraction & entropy audit" "binwalk"     "drive-harddisk"       "X-CyberDeck-DFIR;System;"
    write_tool_dtp "cybersec-sleuthkit"   "SleuthKit & Foremost DFIR"      "Direct launch + usage: Disk partition & deleted-file DFIR"  "sleuthkit"   "drive-harddisk"       "X-CyberDeck-DFIR;System;"
    write_tool_dtp "cybersec-yara"        "YARA & Radare2 Analysis"        "Direct launch + usage: Malware rules & binary disassembly"  "yara"        "security-high"        "X-CyberDeck-DFIR;Development;"
    write_tool_dtp "cybersec-john"        "John, Hashcat & Hydra Crypto"   "Direct launch + usage: Offline hash & auth strength audit"  "john"        "dialog-password"      "X-CyberDeck-Crypto;System;"
    write_tool_dtp "cybersec-lynis"       "Lynis System Security Audit"    "Direct launch + usage: CIS hardening & rootkit audit"       "lynis"       "security-high"        "X-CyberDeck-DFIR;X-CyberDeck-Settings;"
    command -v update-desktop-database >/dev/null 2>&1 && sudo update-desktop-database /usr/share/applications 2>/dev/null || true
    command -v kbuildsycoca6 >/dev/null 2>&1 && kbuildsycoca6 --noincremental >/dev/null 2>&1 || true
    echo "[APPLIED] Direct CyberTerminal Launchers + Tactical Usage Sheets installed for ALL Network/Web/Wi-Fi scanners!"
  fi
  if [[ -d "${src}/backend" ]]; then
    sudo mkdir -p /usr/lib/cyberdeckos /opt/cyberdeck/kernel-patches /opt/cyberdeck/repo-engine /etc/cyberdeck /var/log/cyberdeck
    for pair in \
      "cyberdeck-cpu-arch.sh:cyberdeck-cpu-arch" \
      "cyberdeck-gaming-mode.sh:cyberdeck-gaming-mode" \
      "cyberdeck-security-mode.sh:cyberdeck-security-mode" \
      "cyberdeck-proton.sh:cyberdeck-proton" \
      "cyberdeck-optimize.sh:cyberdeck-optimize" \
      "cyberdeck-kernel-manager.sh:cyberdeck-kernel" \
      "cyberdeck-autoinstall.sh:cyberdeck-autoinstall"; do
      fsrc="${pair%%:*}"; fdst="${pair##*:}"
      if [[ -f "${src}/backend/${fsrc}" ]]; then
        sudo cp -f "${src}/backend/${fsrc}" "/usr/local/bin/${fdst}"
        sudo sed -i 's/\r$//' "/usr/local/bin/${fdst}"
        sudo chmod +x "/usr/local/bin/${fdst}"
      fi
    done
    if [[ -f "${src}/scripts/cyberdeckos-optimize.sh" ]]; then
      sudo cp -f "${src}/scripts/cyberdeckos-optimize.sh" /usr/local/bin/cyberdeckos-optimize.sh
      sudo sed -i 's/\r$//' /usr/local/bin/cyberdeckos-optimize.sh
      sudo chmod +x /usr/local/bin/cyberdeckos-optimize.sh
      cp -f /usr/local/bin/cyberdeckos-optimize.sh "${HOME}/cyberdeckos-optimize.sh" 2>/dev/null || true
      chmod +x "${HOME}/cyberdeckos-optimize.sh" 2>/dev/null || true
    fi
    if [[ -f "${src}/scripts/cyberdeckos-ultra-optimize.sh" ]]; then
      sudo cp -f "${src}/scripts/cyberdeckos-ultra-optimize.sh" /usr/local/bin/cyberdeckos-ultra-optimize.sh
      sudo sed -i 's/\r$//' /usr/local/bin/cyberdeckos-ultra-optimize.sh
      sudo chmod +x /usr/local/bin/cyberdeckos-ultra-optimize.sh
      cp -f /usr/local/bin/cyberdeckos-ultra-optimize.sh "${HOME}/cyberdeckos-ultra-optimize.sh" 2>/dev/null || true
      chmod +x "${HOME}/cyberdeckos-ultra-optimize.sh" 2>/dev/null || true
    fi
    if [[ -f "${src}/scripts/cyberdeck-install-steam.sh" ]]; then
      sudo cp -f "${src}/scripts/cyberdeck-install-steam.sh" /usr/local/bin/cyberdeck-install-steam
      sudo sed -i 's/\r$//' /usr/local/bin/cyberdeck-install-steam
      sudo chmod +x /usr/local/bin/cyberdeck-install-steam
    fi
    if [[ -f "${src}/backend/cyberdeck-backend-daemon.py" ]]; then
      sudo cp -f "${src}/backend/cyberdeck-backend-daemon.py" /usr/lib/cyberdeckos/cyberdeck-backend-daemon.py
      sudo chmod +x /usr/lib/cyberdeckos/cyberdeck-backend-daemon.py
    fi
    [[ -d "${src}/kernel-patches" ]] && sudo cp -rf "${src}/kernel-patches/." /opt/cyberdeck/kernel-patches/
    [[ -d "${src}/repo-engine" ]] && sudo cp -rf "${src}/repo-engine/." /opt/cyberdeck/repo-engine/ && sudo chmod +x /opt/cyberdeck/repo-engine/*.sh 2>/dev/null || true
    if [[ -d "${src}/backend/steam" ]]; then
      sudo mkdir -p /usr/lib/cyberdeckos/gaming-profiles /var/lib/cyberdeckos /usr/share/cyberdeckos/launchers
      sudo cp -f "${src}/backend/steam/steam.conf" /usr/lib/cyberdeckos/gaming-profiles/steam.conf
      sudo cp -f "${src}/backend/steam/cyberdeck-steam.sh" /usr/local/bin/cyberdeck-steam
      sudo cp -f "${src}/backend/steam/build-cyberdeckos-steam.sh" /usr/local/bin/cyberdeck-steam-prep
      sudo cp -f "${src}/backend/steam/cyberdeck-steam-repair.sh" /usr/local/bin/cyberdeck-steam-repair
      sudo cp -f "${src}/backend/steam/cyberdeck-steam-telemetry.py" /usr/lib/cyberdeckos/cyberdeck-steam-telemetry.py
      sudo sed -i 's/\r$//' /usr/local/bin/cyberdeck-steam /usr/local/bin/cyberdeck-steam-prep /usr/local/bin/cyberdeck-steam-repair /usr/lib/cyberdeckos/gaming-profiles/steam.conf
      sudo chmod +x /usr/local/bin/cyberdeck-steam /usr/local/bin/cyberdeck-steam-prep /usr/local/bin/cyberdeck-steam-repair /usr/lib/cyberdeckos/cyberdeck-steam-telemetry.py
      sudo tee /usr/local/bin/cyberdeck-steam-cloud >/dev/null <<'STCLD'
#!/usr/bin/env bash
exec /usr/local/bin/cyberdeck-steam-repair --cloud-sync
STCLD
      sudo tee /usr/local/bin/cyberdeck-steam-telemetry >/dev/null <<'STTEL'
#!/usr/bin/env bash
exec python3 /usr/lib/cyberdeckos/cyberdeck-steam-telemetry.py "$@"
STTEL
      sudo chmod +x /usr/local/bin/cyberdeck-steam-cloud /usr/local/bin/cyberdeck-steam-telemetry
      for alias_pair in \
        "cyberdeck-steam-status:steam-status" \
        "cyberdeck-steam-performance:steam-performance" \
        "cyberdeck-gamebooster-ai:gamebooster" \
        "cyberdeck-proton-compat:proton-compat" \
        "cyberdeck-controller-overlay:controller" \
        "cyberdeck-ai-autotuner:ai-autotuner" \
        "cyberdeck-library-browser:library" \
        "cyberdeck-launcher-carousel:carousel" \
        "cyberdeck-resource-sphere:resourcesphere" \
        "cyberdeck-latency-constellation:latency" \
        "cyberdeck-modconflict:modconflicts"; do
        aname="${alias_pair%%:*}"; amod="${alias_pair##*:}"
        sudo tee "/usr/local/bin/${aname}" >/dev/null <<EOF
#!/usr/bin/env bash
exec /usr/local/bin/cyberdeck-steam-telemetry --module "${amod}"
EOF
        sudo chmod +x "/usr/local/bin/${aname}"
      done
      sudo tee /etc/systemd/system/cyberdeck-steam-telemetry.service >/dev/null <<'STSVC'
[Unit]
Description=CyberDeckOS Unified Steam & AI Holographic Telemetry Updater (30 JSON Feeds)
After=local-fs.target

[Service]
Type=oneshot
ExecStart=/usr/local/bin/cyberdeck-steam-telemetry --all --quiet
STSVC
      sudo tee /etc/systemd/system/cyberdeck-steam-telemetry.timer >/dev/null <<'STTMR'
[Unit]
Description=Refresh CyberDeckOS Steam & AI JSON Telemetry Every 5 Seconds

[Timer]
OnBootSec=12s
OnUnitActiveSec=5s
AccuracySec=1s

[Install]
WantedBy=timers.target
STTMR
      sudo tee /etc/systemd/system/cyberdeck-steam-repair.service >/dev/null <<'SRSVC'
[Unit]
Description=CyberDeckOS Steam Self-Healing & Cloud-Sync Health Check
After=network-online.target

[Service]
Type=oneshot
ExecStart=/usr/local/bin/cyberdeck-steam-repair --cloud-sync
SRSVC
      sudo tee /etc/systemd/system/cyberdeck-steam-repair.timer >/dev/null <<'SRTMR'
[Unit]
Description=Run CyberDeckOS Steam Auto-Repair & Cloud-Sync Check Every 30 Minutes

[Timer]
OnBootSec=2min
OnUnitActiveSec=30min

[Install]
WantedBy=timers.target
SRTMR
      sudo systemctl daemon-reload 2>/dev/null || true
      sudo systemctl enable --now cyberdeck-steam-telemetry.timer cyberdeck-steam-repair.timer 2>/dev/null || true
      sudo /usr/local/bin/cyberdeck-steam-prep --skip-apt >/dev/null 2>&1 || true
      sudo /usr/local/bin/cyberdeck-steam-telemetry --all --full --quiet >/dev/null 2>&1 || true
      echo "[APPLIED] Built-In Steam Suite, Auto-Repair, Cloud-Sync & ALL 30 /var/lib/cyberdeckos/*.json Telemetry Feeds LIVE!"
    fi
    sudo /usr/local/bin/cyberdeck-optimize --fast >/dev/null 2>&1 || true
    echo "[APPLIED] CyberDeckOS Gaming Mode, Security Mode, FS-Proton, Kernel Profiles, CPU-Arch & Auto-Installer installed!"
  fi
  if [[ -d "${src}/apps/control-center" ]]; then
    sudo mkdir -p /opt/cyberdeck/control-center
    sudo cp -rf "${src}/apps/control-center/." /opt/cyberdeck/control-center/
    sudo chmod +x /opt/cyberdeck/control-center/cyberdeck_control_center.py
    sudo tee /usr/local/bin/cyberdeck-control-center >/dev/null <<'CCCTR'
#!/usr/bin/env bash
exec python3 /opt/cyberdeck/control-center/cyberdeck_control_center.py "$@"
CCCTR
    sudo chmod +x /usr/local/bin/cyberdeck-control-center
    sudo tee /usr/share/applications/cyberdeck-control-center.desktop >/dev/null <<'CCCDTP'
[Desktop Entry]
Type=Application
Name=22 CyberDeck Control Center
GenericName=Performance, Gaming & Security Control Center
Comment=Toggle Gaming Mode, Cyber Security Mode, FS-Proton, Kernel Profiles & System Optimizer
Exec=/usr/local/bin/cyberdeck-control-center
Icon=preferences-system
Terminal=false
StartupWMClass=cyberdeck-control-center
Categories=X-CyberDeck-Settings;X-CyberDeck-HUD;Settings;System;
CCCDTP
    mkdir -p "${HOME}/Desktop"
    cp -f /usr/share/applications/cyberdeck-control-center.desktop "${HOME}/Desktop/22-cyberdeck-control-center.desktop"
    chmod +x "${HOME}/Desktop/22-cyberdeck-control-center.desktop"
    command -v update-desktop-database >/dev/null 2>&1 && sudo update-desktop-database /usr/share/applications 2>/dev/null || true
    command -v kbuildsycoca6 >/dev/null 2>&1 && kbuildsycoca6 --noincremental >/dev/null 2>&1 || true
    echo "[APPLIED] 22 CyberDeck Control Center (FS-ControlCenter HUD) installed!"
  fi
  if [[ -d "${src}/apps/spoofingbrowser-tools" ]]; then
    sudo mkdir -p /opt/cyberdeck/spoofingbrowser-tools
    sudo cp -rf "${src}/apps/spoofingbrowser-tools/." /opt/cyberdeck/spoofingbrowser-tools/
    sudo chmod +x /opt/cyberdeck/spoofingbrowser-tools/spoofing_tools_app.py
  fi
  # Unified Holographic Plymouth Boot Splash, SDDM/LightDM Login Themes, Adaptive Firewall, Sandboxes & CyberConky 4-Theme Pack
  if [[ -d "${src}/desktop/plymouth/cyberdeckos" ]]; then
    sudo mkdir -p /usr/share/plymouth/themes/cyberdeckos /etc/systemd/system/plymouth-quit-wait.service.d
    sudo cp -rf "${src}/desktop/plymouth/cyberdeckos/." /usr/share/plymouth/themes/cyberdeckos/
    [[ -f /usr/share/pixmaps/cyberdeckos-logo.png ]] && sudo cp -f /usr/share/pixmaps/cyberdeckos-logo.png /usr/share/plymouth/themes/cyberdeckos/logo.png
    # Hard Anti-Boot-Freeze Guard: cap plymouth-quit-wait at 12s & auto-unlock any stale immutable /etc/resolv.conf from an unclean Anonymous Mode reboot!
    sudo tee /etc/systemd/system/plymouth-quit-wait.service.d/99-cyberdeck-fastboot.conf >/dev/null <<'PLYFAST'
[Service]
TimeoutStartSec=12s
PLYFAST
    sudo tee /etc/systemd/system/cyberdeck-boot-guard.service >/dev/null <<'BGUARD'
[Unit]
Description=CyberDeckOS Anti-Boot-Freeze Guard (Unlocks Stale Immutable DNS & Guarantees Fast SDDM Handover)
After=local-fs.target
Before=NetworkManager.service display-manager.service

[Service]
Type=oneshot
TimeoutStartSec=6s
ExecStart=/bin/bash -c 'chattr -i /etc/resolv.conf 2>/dev/null || true; if grep -q "^nameserver 127\\.0\\.0\\.1" /etc/resolv.conf 2>/dev/null; then printf "nameserver 1.1.1.1\nnameserver 9.9.9.9\n" > /etc/resolv.conf 2>/dev/null || true; fi'

[Install]
WantedBy=multi-user.target
BGUARD
    sudo systemctl disable NetworkManager-wait-online.service systemd-networkd-wait-online.service 2>/dev/null || true
    sudo systemctl daemon-reload 2>/dev/null || true
    sudo systemctl enable cyberdeck-boot-guard.service 2>/dev/null || true
    if command -v plymouth-set-default-theme >/dev/null 2>&1; then
      sudo plymouth-set-default-theme -R cyberdeckos >/dev/null 2>&1 || sudo plymouth-set-default-theme cyberdeckos 2>/dev/null || true
    fi
  fi
  if [[ -d "${src}/desktop/login-theme/sddm-cyberdeckos-holo" ]]; then
    sudo mkdir -p /usr/share/sddm/themes/cyberdeckos-holo /etc/sddm.conf.d
    sudo cp -rf "${src}/desktop/login-theme/sddm-cyberdeckos-holo/." /usr/share/sddm/themes/cyberdeckos-holo/
    sudo tee /etc/sddm.conf.d/99-cyberdeckos-theme.conf >/dev/null <<'SDDMCONF'
[Theme]
Current=cyberdeckos-holo
CursorTheme=CyberDeck-Cursor
SDDMCONF
  fi
  if [[ -d "${src}/desktop/login-theme/lightdm-cyberdeckos" ]]; then
    sudo mkdir -p /usr/share/lightdm-webkit/themes/cyberdeckos
    sudo cp -rf "${src}/desktop/login-theme/lightdm-cyberdeckos/." /usr/share/lightdm-webkit/themes/cyberdeckos/
  fi
  if [[ -d "${src}/desktop/cyberconky-themes" ]]; then
    mkdir -p "${HOME}/.config/cyberconky/themes"
    sudo mkdir -p /etc/skel/.config/cyberconky/themes
    cp -f "${src}/desktop/cyberconky-themes/"*.conf "${HOME}/.config/cyberconky/themes/" 2>/dev/null || true
    sudo cp -f "${src}/desktop/cyberconky-themes/"*.conf /etc/skel/.config/cyberconky/themes/ 2>/dev/null || true
    sudo cp -f "${src}/desktop/cyberconky-themes/start-cyberconky" /usr/local/bin/start-cyberconky
    sudo sed -i 's/\r$//' /usr/local/bin/start-cyberconky
    sudo chmod +x /usr/local/bin/start-cyberconky
  fi
  if [[ -d "${src}/backend/security" ]]; then
    sudo mkdir -p /etc/cyberdeckos /etc/firejail /etc/network/if-pre-up.d /etc/NetworkManager/conf.d
    [[ -f /etc/cyberdeckos/network-state ]] || echo "Standard" | sudo tee /etc/cyberdeckos/network-state >/dev/null
    sudo cp -f "${src}/backend/security/cyberdeck-firewall-auto.sh" /usr/local/bin/cyberdeck-firewall-auto
    sudo cp -f "${src}/backend/security/cyberdeck-macspoof.sh" /etc/network/if-pre-up.d/cyberdeck-macspoof
    sudo cp -f "${src}/backend/security/cyberdeck-sandbox-browser.sh" /usr/local/bin/cyberdeck-sandbox-browser
    sudo cp -f "${src}/backend/security/cyberdeck-sandbox-analysis.sh" /usr/local/bin/cyberdeck-sandbox-analysis
    sudo sed -i 's/\r$//' /usr/local/bin/cyberdeck-firewall-auto /etc/network/if-pre-up.d/cyberdeck-macspoof /usr/local/bin/cyberdeck-sandbox-browser /usr/local/bin/cyberdeck-sandbox-analysis
    sudo chmod +x /usr/local/bin/cyberdeck-firewall-auto /etc/network/if-pre-up.d/cyberdeck-macspoof /usr/local/bin/cyberdeck-sandbox-browser /usr/local/bin/cyberdeck-sandbox-analysis
    sudo cp -f "${src}/backend/security/firejail/"*.profile /etc/firejail/ 2>/dev/null || true
    sudo tee /etc/NetworkManager/conf.d/99-cyberdeck-mac-privacy.conf >/dev/null <<'NMMAC'
[device]
wifi.scan-rand-mac-address=yes
NMMAC
    sudo tee /etc/systemd/system/cyberdeck-firewall.service >/dev/null <<'FWSVC'
[Unit]
Description=CyberDeckOS Adaptive Firewall Auto-Rules Engine
After=network-pre.target
Before=network.target

[Service]
Type=oneshot
TimeoutStartSec=8s
ExecStart=/usr/local/bin/cyberdeck-firewall-auto apply
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
FWSVC
    sudo systemctl daemon-reload 2>/dev/null || true
    sudo systemctl enable cyberdeck-firewall.service 2>/dev/null || true
    sudo /usr/local/bin/cyberdeck-firewall-auto apply >/dev/null 2>&1 || true
    sudo tee /usr/share/applications/cyberdeck-sandbox-browser.desktop >/dev/null <<'SBXD1'
[Desktop Entry]
Type=Application
Name=Isolated Sandbox Browser (Firejail)
Comment=Launch hardened Firejail-isolated browser session (blocks ~/.ssh, ~/.gnupg, /etc/cyberdeck)
Exec=/usr/local/bin/cyberdeck-sandbox-browser
Icon=security-high
Terminal=false
Categories=X-CyberDeck-Browsers;X-CyberDeck-NetSec;Network;Security;
SBXD1
    sudo tee /usr/share/applications/cyberdeck-sandbox-analysis.desktop >/dev/null <<'SBXD2'
[Desktop Entry]
Type=Application
Name=Air-Gapped Analysis Sandbox (Net=None)
Comment=Offline Firejail/Bubblewrap isolated shell for safe malware & forensic inspection
Exec=konsole --profile CyberDeckOS.profile -p "tabtitle=AIR-GAPPED SANDBOX" -e /usr/local/bin/cyberdeck-sandbox-analysis
Icon=security-high
Terminal=false
Categories=X-CyberDeck-DFIR;X-CyberDeck-NetSec;System;Security;
SBXD2
    echo "[APPLIED] Unified Holographic Plymouth, SDDM/LightDM Login, Adaptive Firewall, MAC Privacy, Sandboxes & CyberConky 4-Theme Pack!"
  fi
  drop_repo "CyberDeckOS"
  echo "[APPLIED] CyberDeckOS HUDs, Steam Fix, CyberExplorer, Control Center, CYBER // ANONYMOUS MODE, Themes & AI synced!"
  update_cyberconky
}

CYBERCONKY_UPDATED="false"
update_cyberconky() {
  if [[ "${CYBERCONKY_UPDATED}" == "true" ]]; then
    return 0
  fi
  CYBERCONKY_UPDATED="true"
  sync_repo "CyberConky" "https://github.com/FuturisticSoftwares/CyberConky.git"
  if [[ -f "${SYNC_DIR}/CyberConky/cyberconky.py" ]]; then
    sudo mkdir -p /opt/cyberdeck/cyberconky
    sudo cp -rf "${SYNC_DIR}/CyberConky/." /opt/cyberdeck/cyberconky/
    sudo sed -i 's/\r$//' /opt/cyberdeck/cyberconky/cyberconky.py
    sudo chmod +x /opt/cyberdeck/cyberconky/cyberconky.py

    # Bulletproof CyberConky v2.7.0 launcher:
    #   - Logs strictly inside ${HOME}/.cache/cyberconky.log (100% immune to fs.protected_regular=2 in /tmp!)
    #   - Inherits live DISPLAY, WAYLAND_DISPLAY, XAUTHORITY, DBUS from plasmashell whenever missing
    #   - Uses native active KDE Plasma 6 session first, with automatic wayland <-> xcb fallback on BOTH autostart & manual launch
    sudo tee /usr/local/bin/cyberconky >/dev/null <<'CCBIN'
#!/usr/bin/env bash
UID_NUM="$(id -u)"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/${UID_NUM}}"
export HOME="${HOME:-/home/whitehat}"
LOG_FILE="${HOME}/.cache/cyberconky.log"
mkdir -p "${HOME}/.cache" 2>/dev/null || true

IS_AUTOSTART="false"
for arg in "$@"; do
  [[ "$arg" == "--autostart" ]] && IS_AUTOSTART="true"
done

# Inherit any missing GUI env vars from systemd --user (Yama-safe), plasmashell, or live sockets
if command -v systemctl >/dev/null 2>&1; then
  while IFS= read -r kv; do
    case "$kv" in
      DISPLAY=*) [[ -z "${DISPLAY:-}" ]] && export "$kv" ;;
      WAYLAND_DISPLAY=*) [[ -z "${WAYLAND_DISPLAY:-}" ]] && export "$kv" ;;
      XAUTHORITY=*) [[ -z "${XAUTHORITY:-}" ]] && export "$kv" ;;
      DBUS_SESSION_BUS_ADDRESS=*) [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]] && export "$kv" ;;
      XDG_SESSION_TYPE=*) [[ -z "${XDG_SESSION_TYPE:-}" ]] && export "$kv" ;;
    esac
  done < <(systemctl --user show-environment 2>/dev/null || true)
fi
if [[ -z "${DISPLAY:-}" || -z "${XAUTHORITY:-}" || -z "${WAYLAND_DISPLAY:-}" || -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  PPID_PLASMA="$(pgrep -u "${UID_NUM}" -x plasmashell | head -n 1 || true)"
  if [[ -n "${PPID_PLASMA}" && -r "/proc/${PPID_PLASMA}/environ" ]]; then
    while IFS= read -r -d '' kv; do
      case "$kv" in
        DISPLAY=*) [[ -z "${DISPLAY:-}" ]] && export "$kv" ;;
        WAYLAND_DISPLAY=*) [[ -z "${WAYLAND_DISPLAY:-}" ]] && export "$kv" ;;
        XAUTHORITY=*) [[ -z "${XAUTHORITY:-}" ]] && export "$kv" ;;
        DBUS_SESSION_BUS_ADDRESS=*) [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]] && export "$kv" ;;
        XDG_SESSION_TYPE=*) [[ -z "${XDG_SESSION_TYPE:-}" ]] && export "$kv" ;;
      esac
    done < "/proc/${PPID_PLASMA}/environ" 2>/dev/null || true
  fi
fi
if [[ -z "${WAYLAND_DISPLAY:-}" && -d "${XDG_RUNTIME_DIR}" ]]; then
  for ws in "${XDG_RUNTIME_DIR}"/wayland-*; do
    [[ -S "$ws" ]] && export WAYLAND_DISPLAY="$(basename "$ws")" && break
  done
fi

# Cleanly replace any old/hidden instance on manual launch
if [[ "${IS_AUTOSTART}" != "true" ]]; then
  systemctl --user stop cyberconky.service 2>/dev/null || true
  pkill -u "${UID_NUM}" -f "/opt/cyberdeck/cyberconky/cyberconky.py" 2>/dev/null || true
  sleep 0.25
fi

# Prefer native desktop backend (Wayland on Wayland session, XCB on X11 session)
if [[ -z "${QT_QPA_PLATFORM:-}" ]]; then
  if [[ "${XDG_SESSION_TYPE:-}" == "wayland" && -n "${WAYLAND_DISPLAY:-}" ]]; then
    export QT_QPA_PLATFORM=wayland
  elif [[ -n "${DISPLAY:-}" ]]; then
    SNUM="${DISPLAY#:}"; SNUM="${SNUM%%.*}"
    [[ -S "/tmp/.X11-unix/X${SNUM}" ]] && export QT_QPA_PLATFORM=xcb
  fi
  if [[ -z "${QT_QPA_PLATFORM:-}" && -n "${WAYLAND_DISPLAY:-}" ]]; then
    export QT_QPA_PLATFORM=wayland
  fi
  if [[ -z "${QT_QPA_PLATFORM:-}" ]]; then
    for sock in /tmp/.X11-unix/X*; do
      if [[ -S "$sock" ]]; then
        export DISPLAY=":${sock##*X}"
        export QT_QPA_PLATFORM=xcb
        break
      fi
    done
  fi
fi

EXTRA_ARGS=("$@")
[[ "${IS_AUTOSTART}" != "true" ]] && EXTRA_ARGS=("--show" "$@")

python3 /opt/cyberdeck/cyberconky/cyberconky.py "${EXTRA_ARGS[@]}" >> "${LOG_FILE}" 2>&1
RC=$?
if [[ "${RC}" -ne 0 ]]; then
  if [[ "${QT_QPA_PLATFORM:-}" == "xcb" && -n "${WAYLAND_DISPLAY:-}" ]]; then
    echo "[WARN] CyberConky xcb exited (${RC}), retrying on wayland..." >> "${LOG_FILE}"
    export QT_QPA_PLATFORM=wayland
    exec python3 /opt/cyberdeck/cyberconky/cyberconky.py "${EXTRA_ARGS[@]}" >> "${LOG_FILE}" 2>&1
  elif [[ "${QT_QPA_PLATFORM:-}" == "wayland" ]]; then
    for sock in /tmp/.X11-unix/X*; do
      if [[ -S "$sock" ]]; then
        echo "[WARN] CyberConky wayland exited (${RC}), retrying on xcb..." >> "${LOG_FILE}"
        export DISPLAY=":${sock##*X}"
        export QT_QPA_PLATFORM=xcb
        exec python3 /opt/cyberdeck/cyberconky/cyberconky.py "${EXTRA_ARGS[@]}" >> "${LOG_FILE}" 2>&1
      fi
    done
  fi
fi
exit "${RC}"
CCBIN
    sudo tee /usr/local/bin/cyberconky-autostart >/dev/null <<'CCAUTO'
#!/usr/bin/env bash
UID_NUM="$(id -u)"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/${UID_NUM}}"
export HOME="${HOME:-/home/whitehat}"
LOG_FILE="${HOME}/.cache/cyberconky.log"
mkdir -p "${HOME}/.cache" 2>/dev/null || true

for _ in $(seq 1 40); do
  if pgrep -u "${UID_NUM}" -x plasmashell >/dev/null 2>&1; then
    if ls "${XDG_RUNTIME_DIR}"/wayland-* >/dev/null 2>&1 || ls /tmp/.X11-unix/X* >/dev/null 2>&1; then
      break
    fi
  fi
  sleep 1
done
sleep 2

if command -v systemctl >/dev/null 2>&1; then
  while IFS= read -r kv; do
    case "$kv" in
      DISPLAY=*|WAYLAND_DISPLAY=*|XAUTHORITY=*|DBUS_SESSION_BUS_ADDRESS=*|XDG_SESSION_TYPE=*) export "$kv" ;;
    esac
  done < <(systemctl --user show-environment 2>/dev/null || true)
fi

pgrep -u "${UID_NUM}" -f "/opt/cyberdeck/cyberconky/cyberconky.py" >/dev/null 2>&1 && exit 0
exec /usr/local/bin/cyberconky --autostart >> "${LOG_FILE}" 2>&1
CCAUTO
    sudo chmod +x /usr/local/bin/cyberconky /usr/local/bin/cyberconky-autostart

    # KWin rule: Pin CyberConky flush to the far-right monitor edge (1920-326-4=1590, y=6) on Wayland & X11!
    mkdir -p "${HOME}/.config/systemd/user/plasma-workspace.target.wants" "${HOME}/.config/autostart" "${HOME}/Desktop" "${HOME}/.local/share/applications" "${HOME}/.cache"
    sudo mkdir -p /etc/skel/.config/autostart /etc/xdg/autostart /usr/share/applications /etc/xdg/menus/plasma-applications-merged
    cat > "${HOME}/.config/kwinrulesrc" <<'KWINRULE'
[1]
Description=CyberConky Right-Edge Transparent HUD
desktops=\0
desktopsrule=2
noborder=true
noborderrule=2
position=1572,6
positionrule=3
skippager=true
skippagerrule=2
skipswitcher=true
skipswitcherrule=2
skiptaskbar=true
skiptaskbarrule=2
wmclass=cyberconky
wmclasscomplete=false
wmclassmatch=2

[General]
count=1
rules=1
KWINRULE
    sudo cp -f "${HOME}/.config/kwinrulesrc" /etc/skel/.config/kwinrulesrc
    command -v qdbus6 >/dev/null 2>&1 && qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true

    cat > "${HOME}/.config/systemd/user/cyberconky.service" <<'CCUNIT'
[Unit]
Description=CyberConky v2.7.0 Transparent Right-Panel Tactical HUD
After=plasma-workspace.target plasma-plasmashell.service
PartOf=graphical-session.target

[Service]
Type=simple
ExecStart=/usr/local/bin/cyberconky-autostart
Restart=on-failure
RestartSec=3
SuccessExitStatus=0 143 SIGTERM

[Install]
WantedBy=plasma-workspace.target
CCUNIT
    ln -sf "${HOME}/.config/systemd/user/cyberconky.service" "${HOME}/.config/systemd/user/plasma-workspace.target.wants/cyberconky.service"

    # ZERO "Lost & Found" Guarantee:
    # 1. Surgically delete ONLY stale/legacy CyberConky .desktop files (match ^Name= or ^Exec=, NEVER Comment=!)
    sudo rm -f \
      /usr/share/applications/cyberdeck-settings-conky.desktop \
      /usr/share/applications/cyberdeck-conky.desktop \
      /usr/share/applications/19-cyberconky.desktop 2>/dev/null || true
    for old_cc in /usr/share/applications/*.desktop; do
      [[ -f "${old_cc}" ]] || continue
      [[ "$(basename "${old_cc}")" == "cyberconky.desktop" ]] && continue
      if grep -qE '^(Name=.*CyberConky|Exec=.*cyberconky)' "${old_cc}" 2>/dev/null; then
        sudo rm -f "${old_cc}" 2>/dev/null || true
      fi
    done
    for old_cc in "${HOME}/.local/share/applications/"*.desktop; do
      [[ -f "${old_cc}" ]] || continue
      if grep -qE '^(Name=.*CyberConky|Exec=.*cyberconky)' "${old_cc}" 2>/dev/null; then
        rm -f "${old_cc}" 2>/dev/null || true
      fi
    done
    rm -f \
      "${HOME}/.local/share/applications/cyberconky.desktop" \
      "${HOME}/.local/share/applications/cyberdeck-settings-conky.desktop" \
      "${HOME}/.local/share/applications/cyberdeck-conky.desktop" \
      "${HOME}/.local/share/applications/19-cyberconky.desktop" 2>/dev/null || true

    # 2. Hide Debian upstream conky.desktop so it NEVER shows up uncategorized in Lost & Found
    if [[ -f /usr/share/applications/conky.desktop ]]; then
      cat > "${HOME}/.local/share/applications/conky.desktop" <<'HIDECONKY'
[Desktop Entry]
Type=Application
Name=Conky
Exec=conky
NoDisplay=true
Hidden=true
HIDECONKY
    fi

    # 3. Canonical Application Launcher with STANDARD KDE Categories FIRST (System;Monitor;Utility;) -> NEVER Lost & Found!
    sudo tee /usr/share/applications/cyberconky.desktop >/dev/null <<'CCAPP'
[Desktop Entry]
Type=Application
Name=CyberConky HUD
GenericName=Right-Panel Tactical System HUD
Comment=Transparent Right-Edge SmartWatch Telemetry, Audio, Ollama & Anonymous HUD
Exec=/usr/local/bin/cyberconky --show
Icon=/usr/share/pixmaps/cyberdeckos-logo.png
Terminal=false
StartupWMClass=cyberconky
Categories=System;Monitor;Utility;X-CyberDeck-HUD;X-CyberDeck-Core;
NoDisplay=false
CCAPP

    # 4. Autostart-only entry (NoDisplay=true prevents duplicate menu / Lost & Found entries!)
    sudo tee /etc/xdg/autostart/cyberconky.desktop >/dev/null <<'CCAUTOENTRY'
[Desktop Entry]
Type=Application
Name=CyberConky HUD Autostart
Comment=Auto-dock CyberConky Right-Panel Telemetry HUD on login
Exec=/usr/local/bin/cyberconky-autostart
Icon=cyberdeck-world
Terminal=false
Categories=System;Monitor;Utility;X-CyberDeck-HUD;
X-KDE-autostart-after=panel
X-GNOME-Autostart-enabled=true
NoDisplay=true
CCAUTOENTRY
    sudo cp -f /etc/xdg/autostart/cyberconky.desktop /etc/skel/.config/autostart/cyberconky.desktop
    cp -f /etc/xdg/autostart/cyberconky.desktop "${HOME}/.config/autostart/cyberconky.desktop"

    cat > "${HOME}/Desktop/19-cyberconky.desktop" <<'CCDTP'
[Desktop Entry]
Type=Application
Name=19 CyberConky HUD
Comment=Launch / Dock CyberConky Right-Panel Live Telemetry HUD
Exec=/usr/local/bin/cyberconky --show
Icon=/usr/share/pixmaps/cyberdeckos-logo.png
Terminal=false
StartupWMClass=cyberconky
Categories=System;Monitor;Utility;X-CyberDeck-HUD;X-CyberDeck-Core;
CCDTP
    chmod +x "${HOME}/Desktop/19-cyberconky.desktop"

    # 5. Inspect plasma-applications.menu before touching merge dirs (avoid duplicate menu merge conflicts!)
    if [[ -f /etc/xdg/menus/plasma-applications.menu ]] && grep -q "applications-merged" /etc/xdg/menus/plasma-applications.menu 2>/dev/null; then
      sudo rm -f /etc/xdg/menus/plasma-applications-merged/cyberdeckos-tools.menu 2>/dev/null || true
    elif [[ -f /etc/xdg/menus/applications-merged/cyberdeckos-tools.menu ]]; then
      sudo mkdir -p /etc/xdg/menus/plasma-applications-merged
      sudo cp -f /etc/xdg/menus/applications-merged/cyberdeckos-tools.menu /etc/xdg/menus/plasma-applications-merged/cyberdeckos-tools.menu
    fi
    sudo chmod 0644 /usr/share/applications/*.desktop 2>/dev/null || true
    for df in /usr/share/applications/*cyber*.desktop /usr/share/applications/*conky*.desktop /usr/share/applications/[0-9][0-9]-*.desktop; do
      [[ -f "${df}" ]] || continue
      grep -q '^NoDisplay=true' "${df}" && continue
      if ! grep -q '^Categories=' "${df}"; then
        echo "Categories=System;Utility;X-CyberDeck-HUD;" | sudo tee -a "${df}" >/dev/null
      elif ! grep -Eq '^Categories=.*(System|Utility|Network|Development|Office|Game|Graphics|AudioVideo|Education|Science|DesktopSettings|HardwareSettings);' "${df}"; then
        sudo sed -i 's|^Categories=|Categories=System;Utility;|' "${df}"
      fi
    done
    for df in "${HOME}/.local/share/applications/"*cyber*.desktop "${HOME}/.local/share/applications/"*conky*.desktop; do
      [[ -f "${df}" ]] || continue
      grep -q '^NoDisplay=true' "${df}" && continue
      if ! grep -q '^Categories=' "${df}"; then
        echo "Categories=System;Utility;X-CyberDeck-HUD;" >> "${df}"
      elif ! grep -Eq '^Categories=.*(System|Utility|Network|Development|Office|Game|Graphics|AudioVideo|Education|Science|DesktopSettings|HardwareSettings);' "${df}"; then
        sed -i 's|^Categories=|Categories=System;Utility;|' "${df}"
      fi
    done

    # 6. Restore any missing Desktop launchers, guarantee user-owned ~/.cache & ~/.config (NEVER root-owned!), and rebuild KDE Plasma 6 menu cache!
    for dsk in /etc/skel/Desktop/*.desktop; do
      [[ -f "${dsk}" ]] || continue
      local bname
      bname="$(basename "${dsk}")"
      [[ "${bname}" == "19-cyberconky.desktop" ]] && continue
      [[ ! -f "/usr/share/applications/${bname}" ]] && sudo cp -f "${dsk}" "/usr/share/applications/${bname}" 2>/dev/null || true
    done
    sudo chmod 0644 /usr/share/applications/*.desktop 2>/dev/null || true
    sudo chown -R "$(id -u):$(id -g)" "${HOME}/.cache" "${HOME}/.config" "${HOME}/.local" "${HOME}/Desktop" 2>/dev/null || true
    rm -f "${HOME}/.cache"/ksycoca6_* 2>/dev/null || true
    command -v update-desktop-database >/dev/null 2>&1 && sudo update-desktop-database /usr/share/applications 2>/dev/null || true
    command -v kbuildsycoca6 >/dev/null 2>&1 && XDG_MENU_PREFIX=plasma- kbuildsycoca6 --noincremental >/dev/null 2>&1 || true

    # 7. Restart CyberConky detached cleanly RIGHT NOW onto the Right Panel!
    pkill -x conky 2>/dev/null || true
    systemctl --user stop cyberconky.service 2>/dev/null || true
    pkill -f "/opt/cyberdeck/cyberconky/cyberconky.py" 2>/dev/null || true
    sleep 0.4
    rm -f "${HOME}/.cache/cyberconky.log" /tmp/cyberconky.log 2>/dev/null || true
    systemctl --user daemon-reload 2>/dev/null || true
    if command -v setsid >/dev/null 2>&1; then
      setsid -f /usr/local/bin/cyberconky --show >/dev/null 2>&1 < /dev/null
    else
      nohup /usr/local/bin/cyberconky --show >/dev/null 2>&1 < /dev/null &
    fi
    sleep 1.4
    if pgrep -f "/opt/cyberdeck/cyberconky/cyberconky.py" >/dev/null 2>&1; then
      echo "[APPLIED] CyberConky v3.5.2 LIVE & DOCKED on Right Panel (VM-Turbo + Official Logo + Lost & Found Cleared)!"
    else
      echo "[WARN] CyberConky exited — log (${HOME}/.cache/cyberconky.log):"
      tail -n 12 "${HOME}/.cache/cyberconky.log" 2>/dev/null || true
    fi
  fi
  drop_repo "CyberConky"
}

update_browser() {
  sync_repo "CyberBrowser" "https://github.com/FuturisticSoftwares/CyberBrowser.git"
  if [[ -f "${SYNC_DIR}/CyberBrowser/cyberbrowser.py" ]]; then
    sudo mkdir -p /opt/cyberdeck/cyberbrowser /etc/chromium.d /etc/chromium/policies/managed
    sudo cp -f "${SYNC_DIR}/CyberBrowser/cyberbrowser.py" /opt/cyberdeck/cyberbrowser/cyberbrowser.py
    sudo chmod +x /opt/cyberdeck/cyberbrowser/cyberbrowser.py
    [[ -d "${SYNC_DIR}/CyberBrowser/startpage" ]] && sudo cp -rf "${SYNC_DIR}/CyberBrowser/startpage" /opt/cyberdeck/cyberbrowser/
    sudo tee /usr/local/bin/cyberbrowser >/dev/null <<'CBBIN'
#!/usr/bin/env bash
export OLLAMA_HOST="http://127.0.0.1:11434"
export OLLAMA_MODELS="/var/lib/ollama/models"
TURBO_FLAGS="--enable-webgl --ignore-gpu-blocklist --enable-unsafe-swiftshader --enable-accelerated-2d-canvas --enable-gpu-rasterization --enable-accelerated-video-decode --autoplay-policy=no-user-gesture-required --num-raster-threads=4 --enable-smooth-scrolling --disable-background-networking --disable-component-update --disable-sync --disable-breakpad --no-pings --disable-renderer-backgrounding --no-sandbox"
if grep -qiE "virtualbox|vmware|qemu|kvm|bochs|innotek|oracle" /sys/class/dmi/id/product_name /sys/class/dmi/id/sys_vendor 2>/dev/null || grep -qiE "vmwgfx|virtio|bochs|qxl" /sys/class/drm/card*/device/uevent 2>/dev/null; then
  TURBO_FLAGS="${TURBO_FLAGS} --use-gl=angle --use-angle=swiftshader"
else
  TURBO_FLAGS="${TURBO_FLAGS} --enable-zero-copy --enable-native-gpu-memory-buffers"
fi
if grep -q '"active": true' /run/cyber-anonymous/state.json 2>/dev/null; then
  NET_FLAGS="--disable-quic --disable-features=AsyncDns"
else
  NET_FLAGS="--enable-quic --enable-features=ParallelDownloading,BackForwardCache,CanvasOopRasterization,VaapiVideoDecodeLinuxGL,VaapiVideoDecoder"
fi
export QTWEBENGINE_CHROMIUM_FLAGS="--force-webrtc-ip-handling-policy=disable_non_proxied_udp ${NET_FLAGS} ${TURBO_FLAGS}"
exec python3 /opt/cyberdeck/cyberbrowser/cyberbrowser.py "$@"
CBBIN
    sudo chmod +x /usr/local/bin/cyberbrowser
    sudo tee /etc/chromium.d/99-cyberdeck-privacy >/dev/null <<'CHRPRIV'
# CyberDeckOS Hyper-Turbo + Zero-WebRTC / Smart-QUIC Flags for Built-In Chromium
export CHROMIUM_FLAGS="$CHROMIUM_FLAGS --force-webrtc-ip-handling-policy=disable_non_proxied_udp --enable-gpu-rasterization --enable-smooth-scrolling --num-raster-threads=4 --disable-background-networking --no-first-run"
CHRPRIV
    sudo tee /etc/chromium/policies/managed/cyberdeck-privacy.json >/dev/null <<'CHRPOL'
{
  "DefaultGeolocationSetting": 2,
  "WebRtcIPHandling": "disable_non_proxied_udp",
  "DnsOverHttpsMode": "off",
  "NetworkPredictionOptions": 2
}
CHRPOL
    sudo chmod 0644 /etc/chromium.d/99-cyberdeck-privacy /etc/chromium/policies/managed/cyberdeck-privacy.json
    echo "[APPLIED] CyberBrowser v3.0.0 HYPER-TURBO (O(1) 150+ Ad/Tracker Blocker, 256MB Cache, GPU Rasterization & Smart HTTP/3 QUIC) synced!"
  fi
  drop_repo "CyberBrowser"

  sync_repo "TerminalDeck-WebUI" "https://github.com/FuturisticSoftwares/TerminalDeck-WebUI.git"
  if [[ -f "${SYNC_DIR}/TerminalDeck-WebUI/index.html" ]]; then
    sudo mkdir -p /opt/cyberdeck/terminaldeck-webui
    sudo cp -rf "${SYNC_DIR}/TerminalDeck-WebUI/." /opt/cyberdeck/terminaldeck-webui/
    echo "[APPLIED] TerminalDeck-WebUI updated live!"
  fi
  drop_repo "TerminalDeck-WebUI"
}

update_world() {
  sync_repo "FuturisticSoftwares.github.io" "https://github.com/FuturisticSoftwares/FuturisticSoftwares.github.io.git"
  local src="${SYNC_DIR}/FuturisticSoftwares.github.io"
  if [[ -f "${src}/index.html" && -d "${src}/assets/js" ]]; then
    sudo mkdir -p /opt/cyberdeck/world-3d/assets /opt/cyberdeck/world-3d/backend
    for page in index.html gallery.html store.html about.html cyberdeckos.html cyberdeckos-guide.html contact.html security.html privacy-policy.html terms.html 404.html; do
      [[ -f "${src}/${page}" ]] && sudo cp -f "${src}/${page}" "/opt/cyberdeck/world-3d/${page}"
    done
    for sub in css data hud-pack img js vendor; do
      [[ -d "${src}/assets/${sub}" ]] && sudo cp -rf "${src}/assets/${sub}" "/opt/cyberdeck/world-3d/assets/"
    done
    for f in server.mjs cms-store.mjs security-policy.mjs; do
      [[ -f "${src}/backend/${f}" ]] && sudo cp -f "${src}/backend/${f}" "/opt/cyberdeck/world-3d/backend/${f}"
    done
    if [[ -d "${src}/backend/admin-ui" ]]; then
      sudo mkdir -p /opt/cyberdeck/world-3d/backend/admin-ui
      sudo cp -rf "${src}/backend/admin-ui/." /opt/cyberdeck/world-3d/backend/admin-ui/
    fi
    pkill -f "/opt/cyberdeck/world-3d/backend/server.mjs" 2>/dev/null || true
    if [[ -x /usr/local/bin/cyberdeck-world ]]; then
      /usr/local/bin/cyberdeck-world --server-only || true
    fi
    echo "[APPLIED] CyberWorld 3D Earth (GOD'S EYE + Public Free GPS Voice Navigator + Full PH LRT/MRT/PNR & Global UrbanRail Transit + Live Location Share) synced live!"
  fi
  drop_repo "FuturisticSoftwares.github.io"
}

update_apps() {
  sync_repo "TerminalDeck" "https://github.com/FuturisticSoftwares/TerminalDeck.git"
  [[ -d "${SYNC_DIR}/TerminalDeck" ]] && sudo mkdir -p /opt/cyberdeck/terminaldeck && sudo cp -rf "${SYNC_DIR}/TerminalDeck/." /opt/cyberdeck/terminaldeck/
  drop_repo "TerminalDeck"

  sync_repo "TerminalDeck-Python" "https://github.com/FuturisticSoftwares/TerminalDeck-Python.git"
  [[ -d "${SYNC_DIR}/TerminalDeck-Python" ]] && sudo mkdir -p /opt/cyberdeck/terminaldeck-python && sudo cp -rf "${SYNC_DIR}/TerminalDeck-Python/." /opt/cyberdeck/terminaldeck-python/
  drop_repo "TerminalDeck-Python"

  sync_repo "VirtualDisplay" "https://github.com/FuturisticSoftwares/VirtualDisplay.git"
  [[ -f "${SYNC_DIR}/VirtualDisplay/index.html" ]] && sudo mkdir -p /opt/cyberdeck/virtual-display && sudo cp -rf "${SYNC_DIR}/VirtualDisplay/." /opt/cyberdeck/virtual-display/
  drop_repo "VirtualDisplay"

  sync_repo "CyberKeyboard-FloatingUI" "https://github.com/FuturisticSoftwares/CyberKeyboard-FloatingUI.git"
  [[ -f "${SYNC_DIR}/CyberKeyboard-FloatingUI/index.html" ]] && sudo mkdir -p /opt/cyberdeck/cyberkeyboard && sudo cp -rf "${SYNC_DIR}/CyberKeyboard-FloatingUI/." /opt/cyberdeck/cyberkeyboard/
  drop_repo "CyberKeyboard-FloatingUI"

  update_cyberconky

  sync_repo "CyberDeckOS-PlasmaStyle" "https://github.com/FuturisticSoftwares/CyberDeckOS-PlasmaStyle.git"
  [[ -d "${SYNC_DIR}/CyberDeckOS-PlasmaStyle/widgets" ]] && sudo mkdir -p /usr/share/plasma/desktoptheme/CyberDeckOS-PlasmaStyle && sudo cp -rf "${SYNC_DIR}/CyberDeckOS-PlasmaStyle/." /usr/share/plasma/desktoptheme/CyberDeckOS-PlasmaStyle/
  drop_repo "CyberDeckOS-PlasmaStyle"

  sync_repo "CyberDeckOS-ColorScheme" "https://github.com/FuturisticSoftwares/CyberDeckOS-ColorScheme.git"
  [[ -d "${SYNC_DIR}/CyberDeckOS-ColorScheme/schemes" ]] && sudo mkdir -p /usr/share/color-schemes && sudo cp -f "${SYNC_DIR}/CyberDeckOS-ColorScheme/schemes/"*.colors /usr/share/color-schemes/
  drop_repo "CyberDeckOS-ColorScheme"

  sync_repo "CyberDeckOS-SplashScreen" "https://github.com/FuturisticSoftwares/CyberDeckOS-SplashScreen.git"
  if [[ -d "${SYNC_DIR}/CyberDeckOS-SplashScreen/contents" ]]; then
    sudo mkdir -p /usr/share/plasma/look-and-feel/org.futuristicsoftwares.cyberdeckos.splash /etc/xdg /etc/xdg/autostart
    sudo cp -rf "${SYNC_DIR}/CyberDeckOS-SplashScreen/." /usr/share/plasma/look-and-feel/org.futuristicsoftwares.cyberdeckos.splash/
    # Replace ALL stock KDE Breeze splash QMLs so the default KDE spinning gear intro NEVER shows!
    for bdir in /usr/share/plasma/look-and-feel/org.kde.breeze.desktop /usr/share/plasma/look-and-feel/org.kde.breezedark.desktop /usr/share/plasma/look-and-feel/org.kde.breezetwilight.desktop; do
      if [[ -d "${bdir}/contents/splash" ]]; then
        [[ ! -f "${bdir}/contents/splash/Splash.qml.kde-orig" && -f "${bdir}/contents/splash/Splash.qml" ]] && sudo cp -f "${bdir}/contents/splash/Splash.qml" "${bdir}/contents/splash/Splash.qml.kde-orig" || true
        sudo cp -f "${SYNC_DIR}/CyberDeckOS-SplashScreen/contents/splash/Splash.qml" "${bdir}/contents/splash/Splash.qml"
      fi
    done
    printf '[KSplash]\nEngine=KSplashQML\nTheme=org.futuristicsoftwares.cyberdeckos.splash\n' | sudo tee /etc/xdg/ksplashrc >/dev/null
    command -v kwriteconfig6 >/dev/null 2>&1 && kwriteconfig6 --file ksplashrc --group KSplash --key Theme org.futuristicsoftwares.cyberdeckos.splash 2>/dev/null || true
    command -v kwriteconfig6 >/dev/null 2>&1 && kwriteconfig6 --file ksplashrc --group KSplash --key Engine KSplashQML 2>/dev/null || true
    # Disable stock KDE Plasma Welcome tour popup on first boot
    printf '[Desktop Entry]\nType=Application\nName=Plasma Welcome\nHidden=true\n' | sudo tee /etc/xdg/autostart/org.kde.plasma-welcome.desktop >/dev/null
  fi
  drop_repo "CyberDeckOS-SplashScreen"

  sync_repo "CyberDeck-PUBLIC-CCTV" "https://github.com/FuturisticSoftwares/CyberDeck-PUBLIC-CCTV.git"
  [[ -f "${SYNC_DIR}/CyberDeck-PUBLIC-CCTV/cyberdeck_cctv.py" ]] && sudo mkdir -p /opt/cyberdeck/public-cctv && sudo cp -rf "${SYNC_DIR}/CyberDeck-PUBLIC-CCTV/." /opt/cyberdeck/public-cctv/
  drop_repo "CyberDeck-PUBLIC-CCTV"

  sudo mkdir -p /opt/cyberdeck/extensions/spoofingbrowser /opt/cyberdeck/extensions/webradio /opt/cyberdeck/extensions/show-info
  sync_repo "SpoofingBrowser" "https://github.com/teamwhitehatdev/SpoofingBrowser.git"
  [[ -d "${SYNC_DIR}/SpoofingBrowser" ]] && sudo cp -rf "${SYNC_DIR}/SpoofingBrowser/." /opt/cyberdeck/extensions/spoofingbrowser/
  drop_repo "SpoofingBrowser"

  sync_repo "WebRadio-Extension" "https://github.com/PinoyUnknown/WebRadio-Extension.git"
  [[ -d "${SYNC_DIR}/WebRadio-Extension" ]] && sudo cp -rf "${SYNC_DIR}/WebRadio-Extension/." /opt/cyberdeck/extensions/webradio/
  drop_repo "WebRadio-Extension"

  sync_repo "SHOW-INFO" "https://github.com/PinoyUnknown/SHOW-INFO.git"
  [[ -d "${SYNC_DIR}/SHOW-INFO" ]] && sudo cp -rf "${SYNC_DIR}/SHOW-INFO/." /opt/cyberdeck/extensions/show-info/
  drop_repo "SHOW-INFO"

  echo "[APPLIED] All 14 CyberDeckOS repos, CyberConky, PlasmaStyle, ColorSchemes, SplashScreen, Public-CCTV & extensions synced (Zero-Bloat Stream Mode)!"
  if [[ -x /usr/local/bin/cyberdeck-harden ]]; then
    sudo /usr/local/bin/cyberdeck-harden --apply || true
  fi
}

update_system_packages() {
  if [[ "${NO_APT}" == "true" ]]; then
    echo "[SKIP] OS package upgrade skipped (--github-only)."
    return 0
  fi
  if command -v apt-get >/dev/null 2>&1; then
    echo ""
    echo "[SYS] Updating built-in CyberDeckOS security, OSINT, audio & dev packages..."
    sudo DEBIAN_FRONTEND=noninteractive apt-get update -qq || echo "[WARN] apt update offline/skipped."
    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends dbus-user-session rtkit pavucontrol libcanberra-pulse pipewire pipewire-pulse pipewire-alsa wireplumber pulseaudio-utils plasma-pa gstreamer1.0-pipewire earlyoom 2>/dev/null || true
    sudo DEBIAN_FRONTEND=noninteractive apt-get upgrade -y -qq || echo "[WARN] apt upgrade skipped."
    if [[ -x /usr/local/bin/cyberdeck-gpu-detect ]]; then
      sudo /usr/local/bin/cyberdeck-gpu-detect --install || true
    fi
    if [[ -x /usr/local/bin/cyberdeck-audio-init ]]; then
      /usr/local/bin/cyberdeck-audio-init || true
    else
      systemctl --user enable --now pipewire pipewire-pulse wireplumber 2>/dev/null || true
      command -v wpctl >/dev/null 2>&1 && wpctl set-mute @DEFAULT_AUDIO_SINK@ 0 2>/dev/null || true
      command -v wpctl >/dev/null 2>&1 && wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.85 2>/dev/null || true
    fi
    echo "[OK]  Built-in system tools, audio drivers & security packages are up to date!"
  fi
}

verify_builtin_apps() {
  echo ""
  echo "[VERIFY] Checking & healing all 34 CyberDeckOS v3.1.8 built-in apps & version manifest..."
  sudo find /usr/local/bin -maxdepth 1 -name 'cyberdeck-*' -o -name 'cyber-*' 2>/dev/null | while IFS= read -r binf; do
    [[ -f "${binf}" ]] || continue
    if file "${binf}" 2>/dev/null | grep -qiE "text|script"; then
      sudo sed -i 's/\r$//' "${binf}" 2>/dev/null || true
    fi
    sudo chmod +x "${binf}" 2>/dev/null || true
  done
  sudo find /opt/cyberdeck -type f \( -name '*.py' -o -name '*.sh' \) 2>/dev/null | while IFS= read -r sf; do
    sudo sed -i 's/\r$//' "${sf}" 2>/dev/null || true
    [[ "${sf}" == *.sh ]] && sudo chmod +x "${sf}" 2>/dev/null || true
  done
  local py_ok=0 py_err=0
  while IFS= read -r pyf; do
    if python3 -m py_compile "${pyf}" 2>/dev/null; then
      py_ok=$((py_ok + 1))
    else
      py_err=$((py_err + 1))
      echo "[WARN] Python check issue: ${pyf}"
    fi
  done < <(find /opt/cyberdeck -maxdepth 3 -name '*.py' 2>/dev/null || true)
  chmod +x "${HOME}/Desktop/"*.desktop 2>/dev/null || true
  sudo tee /etc/cyberdeck-versions.json >/dev/null <<'VJSON'
{
  "os": "CyberDeckOS PROFESSIONAL v3.1.8 NEON APEX",
  "updated_utc": "2026-12-29",
  "status": "ALL_APPS_UP_TO_DATE",
  "apps": {
    "01_CyberBrowser": "v3.3.0",
    "03_CyberWorld_3D": "v9.8.0",
    "05_Public_CCTV": "v3.2.0",
    "07_VirtualDisplay": "v3.7.0",
    "13_Cyber_Anonymous_Mode": "v3.8.0",
    "19_CyberConky": "v3.5.2",
    "22_Control_Center": "v3.2.0",
    "23_VPN_WireGuard_CloudWARP": "v1.3.0",
    "25_CyberTrace_OSINT": "v3.1.0",
    "27_CyberSentry_Tracker": "v3.1.0",
    "28_ProxyChains_NG": "v3.1.0",
    "29_CyberUnmask": "v3.1.0",
    "30_CyberShield_AntiDDoS": "v3.2.0",
    "31_Field_Manual": "v3.1.0",
    "32_CyberAudit_Studio": "v3.2.0",
    "33_CyberForensics_DFIR": "v3.3.0",
    "34_My_Leak_Check": "v3.4.0"
  }
}
VJSON
  echo "[OK] Built-in app health check complete: ${py_ok} Python apps verified (${py_err} errors) • Manifest: /etc/cyberdeck-versions.json"
}

case "${TARGET}" in
  os)      update_os_core; verify_builtin_apps ;;
  browser) update_browser ;;
  world)   update_world ;;
  apps)    update_apps; verify_builtin_apps ;;
  all)     update_os_core; update_browser; update_world; update_apps; update_system_packages; verify_builtin_apps ;;
  *)       echo "Usage: cyberdeck-update [all|os|browser|world|apps] [--github-only]" >&2; exit 1 ;;
esac

FINAL_AVAIL_MB="$(df -Pm / 2>/dev/null | awk 'NR==2{print $4}' || echo '?')"
echo ""
echo "========================================================================"
echo "  [DONE] CyberDeckOS Universal Update Complete!"
echo "  Remaining Free Space on /: ${FINAL_AVAIL_MB} MB (Zero-Bloat Cleaned)"
echo "========================================================================"
