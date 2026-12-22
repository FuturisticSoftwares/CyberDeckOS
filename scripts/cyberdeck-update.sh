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
for arg in "$@"; do
  [[ "${arg}" == "--no-apt" || "${arg}" == "--github-only" ]] && NO_APT="true"
done

BACKUP_ROOT="${HOME}/.local/share/cyberdeck-backups/$(date -u +%Y%m%d_%H%M%S)"
SYNC_DIR="${HOME}/.local/share/cyberdeck-repos"
mkdir -p "${BACKUP_ROOT}" "${SYNC_DIR}"

echo "========================================================================"
echo "  CYBERDECK OS // UNIVERSAL 1-CLICK GITHUB & BUILT-IN TOOLS UPDATER"
echo "  Mode: ${TARGET}  |  Backup: ${BACKUP_ROOT}"
echo "========================================================================"

sync_repo() {
  local name="$1"
  local url="$2"
  local dest="${SYNC_DIR}/${name}"
  echo ""
  echo "[SYNC] ${name}  <--  ${url}"
  if [[ -d "${dest}/.git" ]]; then
    if git -C "${dest}" fetch --depth 1 origin main 2>/dev/null; then
      git -C "${dest}" reset --hard origin/main >/dev/null
    else
      echo "[WARN] Could not fetch ${name} (check internet connection); keeping local copy."
      return 0
    fi
  else
    rm -rf "${dest}"
    if ! git clone --depth 1 "${url}" "${dest}" 2>/dev/null; then
      echo "[WARN] Could not clone ${url}; skipping."
      return 0
    fi
  fi
  echo "[OK]   ${name} @ $(git -C "${dest}" rev-parse --short HEAD 2>/dev/null || echo 'synced')"
}

update_os_core() {
  sync_repo "CyberDeckOS" "https://github.com/FuturisticSoftwares/CyberDeckOS.git"
  local src="${SYNC_DIR}/CyberDeckOS"
  [[ -d "${src}/desktop" ]] || return 0

  # 1. Clean legacy static Conky & remove leftover upstream installer shortcuts
  pkill -x conky 2>/dev/null || true
  rm -f "${HOME}/.config/autostart/cyberdeck-conky.desktop" "${HOME}/Desktop/calamares-install-debian.desktop" "${HOME}/Desktop/install-debian.desktop" 2>/dev/null || true
  sudo rm -f /etc/skel/.config/autostart/cyberdeck-conky.desktop /usr/share/applications/calamares-install-debian.desktop 2>/dev/null || true

  # 2. Hot-update 6-Theme Switcher & 4K Wallpapers
  if [[ -f "${src}/desktop/themes/cyberdeck-theme-switch.sh" ]]; then
    sudo cp -f "${src}/desktop/themes/cyberdeck-theme-switch.sh" /usr/local/bin/cyberdeck-theme
    sudo chmod +x /usr/local/bin/cyberdeck-theme
  fi
  if [[ -d "${src}/desktop/wallpapers" ]]; then
    sudo mkdir -p /usr/share/backgrounds/cyberdeckos
    sudo cp -f "${src}/desktop/wallpapers/"*.jpg /usr/share/backgrounds/cyberdeckos/ 2>/dev/null || true
  fi

  # 3. Hot-update ALL 10 Full-System CyberDeck-HUD* Icon Packs & CyberDeck-Cursor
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
    sudo cp -f "${src}/scripts/cyberdeck-update.sh" /usr/local/bin/cyberdeck-update
    sudo chmod +x /usr/local/bin/cyberdeck-update
  fi
  if [[ -d "${src}/apps/cyber-anonymous-mode" ]]; then
    sudo mkdir -p /opt/cyberdeck/cyber-anonymous-mode
    sudo cp -rf "${src}/apps/cyber-anonymous-mode/." /opt/cyberdeck/cyber-anonymous-mode/
    sudo chmod +x /opt/cyberdeck/cyber-anonymous-mode/cyber-anonymous-mode.sh /opt/cyberdeck/cyber-anonymous-mode/cyber_anonymous_gui.py
    sudo ln -sf /opt/cyberdeck/cyber-anonymous-mode/cyber-anonymous-mode.sh /usr/local/bin/cyber-anonymous
    sudo ln -sf /opt/cyberdeck/cyber-anonymous-mode/cyber-anonymous-mode.sh /usr/local/bin/anonsurf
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
  if [[ -d "${src}/apps/spoofingbrowser-tools" ]]; then
    sudo mkdir -p /opt/cyberdeck/spoofingbrowser-tools
    sudo cp -rf "${src}/apps/spoofingbrowser-tools/." /opt/cyberdeck/spoofingbrowser-tools/
    sudo chmod +x /opt/cyberdeck/spoofingbrowser-tools/spoofing_tools_app.py
  fi
  echo "[APPLIED] CyberDeckOS HUDs, CYBER // ANONYMOUS MODE, WebRadio App, SpoofingBrowser Tools, Themes & AI synced!"
}

update_browser() {
  sync_repo "CyberBrowser" "https://github.com/FuturisticSoftwares/CyberBrowser.git"
  sync_repo "TerminalDeck-WebUI" "https://github.com/FuturisticSoftwares/TerminalDeck-WebUI.git"
  if [[ -f "${SYNC_DIR}/CyberBrowser/cyberbrowser.py" ]]; then
    mkdir -p "${BACKUP_ROOT}/cyberbrowser"
    cp -a /opt/cyberdeck/cyberbrowser/. "${BACKUP_ROOT}/cyberbrowser/" 2>/dev/null || true
    sudo mkdir -p /opt/cyberdeck/cyberbrowser
    sudo cp -f "${SYNC_DIR}/CyberBrowser/cyberbrowser.py" /opt/cyberdeck/cyberbrowser/cyberbrowser.py
    sudo chmod +x /opt/cyberdeck/cyberbrowser/cyberbrowser.py
    [[ -d "${SYNC_DIR}/CyberBrowser/startpage" ]] && sudo cp -rf "${SYNC_DIR}/CyberBrowser/startpage" /opt/cyberdeck/cyberbrowser/
    echo "[APPLIED] CyberBrowser updated live from FuturisticSoftwares/CyberBrowser!"
  fi
  if [[ -f "${SYNC_DIR}/TerminalDeck-WebUI/index.html" ]]; then
    sudo mkdir -p /opt/cyberdeck/terminaldeck-webui
    sudo cp -rf "${SYNC_DIR}/TerminalDeck-WebUI/." /opt/cyberdeck/terminaldeck-webui/
    echo "[APPLIED] TerminalDeck-WebUI updated live!"
  fi
}

update_world() {
  sync_repo "FuturisticSoftwares.github.io" "https://github.com/FuturisticSoftwares/FuturisticSoftwares.github.io.git"
  local src="${SYNC_DIR}/FuturisticSoftwares.github.io"
  if [[ -f "${src}/index.html" && -d "${src}/assets/js" ]]; then
    mkdir -p "${BACKUP_ROOT}/world-3d"
    cp -a /opt/cyberdeck/world-3d/. "${BACKUP_ROOT}/world-3d/" 2>/dev/null || true
    sudo mkdir -p /opt/cyberdeck/world-3d/assets /opt/cyberdeck/world-3d/backend
    sudo cp -f "${src}/index.html" /opt/cyberdeck/world-3d/index.html
    for sub in css data hud-pack img js vendor; do
      [[ -d "${src}/assets/${sub}" ]] && sudo cp -rf "${src}/assets/${sub}" "/opt/cyberdeck/world-3d/assets/"
    done
    for f in server.mjs cms-store.mjs security-policy.mjs; do
      [[ -f "${src}/backend/${f}" ]] && sudo cp -f "${src}/backend/${f}" "/opt/cyberdeck/world-3d/backend/${f}"
    done
    sudo chown -R "$(whoami):$(whoami)" /opt/cyberdeck/world-3d 2>/dev/null || true
    pkill -f "/opt/cyberdeck/world-3d/backend/server.mjs" 2>/dev/null || true
    if [[ -x /usr/local/bin/cyberdeck-world ]]; then
      /usr/local/bin/cyberdeck-world --server-only || true
    fi
    echo "[APPLIED] CyberWorld 3D Earth synced live from FuturisticSoftwares/FuturisticSoftwares.github.io & server restarted!"
  fi
}

update_apps() {
  sync_repo "TerminalDeck" "https://github.com/FuturisticSoftwares/TerminalDeck.git"
  sync_repo "TerminalDeck-Python" "https://github.com/FuturisticSoftwares/TerminalDeck-Python.git"
  sync_repo "VirtualDisplay" "https://github.com/FuturisticSoftwares/VirtualDisplay.git"
  sync_repo "CyberKeyboard" "https://github.com/FuturisticSoftwares/CyberKeyboard.git"
  sync_repo "CyberKeyboard-FloatingUI" "https://github.com/FuturisticSoftwares/CyberKeyboard-FloatingUI.git"
  sync_repo "CyberConky" "https://github.com/FuturisticSoftwares/CyberConky.git"
  sync_repo "CyberDeckOS-PlasmaStyle" "https://github.com/FuturisticSoftwares/CyberDeckOS-PlasmaStyle.git"
  sync_repo "CyberDeckOS-ColorScheme" "https://github.com/FuturisticSoftwares/CyberDeckOS-ColorScheme.git"
  sync_repo "CyberDeckOS-SplashScreen" "https://github.com/FuturisticSoftwares/CyberDeckOS-SplashScreen.git"
  sync_repo "CyberDeck-PUBLIC-CCTV" "https://github.com/FuturisticSoftwares/CyberDeck-PUBLIC-CCTV.git"
  sync_repo "SpoofingBrowser" "https://github.com/teamwhitehatdev/SpoofingBrowser.git"
  sync_repo "WebRadio-Extension" "https://github.com/PinoyUnknown/WebRadio-Extension.git"
  sync_repo "SHOW-INFO" "https://github.com/PinoyUnknown/SHOW-INFO.git"

  [[ -d "${SYNC_DIR}/TerminalDeck" ]] && sudo mkdir -p /opt/cyberdeck/terminaldeck && sudo cp -rf "${SYNC_DIR}/TerminalDeck/." /opt/cyberdeck/terminaldeck/
  [[ -d "${SYNC_DIR}/TerminalDeck-Python" ]] && sudo mkdir -p /opt/cyberdeck/terminaldeck-python && sudo cp -rf "${SYNC_DIR}/TerminalDeck-Python/." /opt/cyberdeck/terminaldeck-python/
  [[ -f "${SYNC_DIR}/VirtualDisplay/index.html" ]] && sudo mkdir -p /opt/cyberdeck/virtual-display && sudo cp -rf "${SYNC_DIR}/VirtualDisplay/." /opt/cyberdeck/virtual-display/
  [[ -f "${SYNC_DIR}/CyberKeyboard-FloatingUI/index.html" ]] && sudo mkdir -p /opt/cyberdeck/cyberkeyboard && sudo cp -rf "${SYNC_DIR}/CyberKeyboard-FloatingUI/." /opt/cyberdeck/cyberkeyboard/
  if [[ -f "${SYNC_DIR}/CyberConky/cyberconky.py" ]]; then
    sudo mkdir -p /opt/cyberdeck/cyberconky
    sudo cp -rf "${SYNC_DIR}/CyberConky/." /opt/cyberdeck/cyberconky/
    sudo chmod +x /opt/cyberdeck/cyberconky/cyberconky.py
    if [[ -n "${DISPLAY:-}" ]]; then
      pkill -x conky 2>/dev/null || true
      pkill -f cyberconky.py 2>/dev/null || true
      sleep 0.4
      QT_QPA_PLATFORM=xcb nohup /usr/local/bin/cyberconky >/dev/null 2>&1 &
    fi
    echo "[APPLIED] CyberConky v2.1 (Auto Right-Docked, Draggable & Mini HUD Buttons) live-reloaded!"
  fi
  [[ -d "${SYNC_DIR}/CyberDeckOS-PlasmaStyle/widgets" ]] && sudo mkdir -p /usr/share/plasma/desktoptheme/CyberDeckOS-PlasmaStyle && sudo cp -rf "${SYNC_DIR}/CyberDeckOS-PlasmaStyle/." /usr/share/plasma/desktoptheme/CyberDeckOS-PlasmaStyle/
  [[ -d "${SYNC_DIR}/CyberDeckOS-ColorScheme/schemes" ]] && sudo mkdir -p /usr/share/color-schemes && sudo cp -f "${SYNC_DIR}/CyberDeckOS-ColorScheme/schemes/"*.colors /usr/share/color-schemes/
  [[ -d "${SYNC_DIR}/CyberDeckOS-SplashScreen/contents" ]] && sudo mkdir -p /usr/share/plasma/look-and-feel/org.futuristicsoftwares.cyberdeckos.splash && sudo cp -rf "${SYNC_DIR}/CyberDeckOS-SplashScreen/." /usr/share/plasma/look-and-feel/org.futuristicsoftwares.cyberdeckos.splash/
  [[ -f "${SYNC_DIR}/CyberDeck-PUBLIC-CCTV/cyberdeck_cctv.py" ]] && sudo mkdir -p /opt/cyberdeck/public-cctv && sudo cp -rf "${SYNC_DIR}/CyberDeck-PUBLIC-CCTV/." /opt/cyberdeck/public-cctv/
  sudo mkdir -p /opt/cyberdeck/extensions/spoofingbrowser /opt/cyberdeck/extensions/webradio /opt/cyberdeck/extensions/show-info
  [[ -d "${SYNC_DIR}/SpoofingBrowser" ]] && sudo cp -rf "${SYNC_DIR}/SpoofingBrowser/." /opt/cyberdeck/extensions/spoofingbrowser/
  [[ -d "${SYNC_DIR}/WebRadio-Extension" ]] && sudo cp -rf "${SYNC_DIR}/WebRadio-Extension/." /opt/cyberdeck/extensions/webradio/
  [[ -d "${SYNC_DIR}/SHOW-INFO" ]] && sudo cp -rf "${SYNC_DIR}/SHOW-INFO/." /opt/cyberdeck/extensions/show-info/
  echo "[APPLIED] All 14 CyberDeckOS repos, CyberConky, PlasmaStyle, ColorSchemes, SplashScreen, Public-CCTV & extensions synced!"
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

case "${TARGET}" in
  os)      update_os_core ;;
  browser) update_browser ;;
  world)   update_world ;;
  apps)    update_apps ;;
  all)     update_os_core; update_browser; update_world; update_apps; update_system_packages ;;
  *)       echo "Usage: cyberdeck-update [all|os|browser|world|apps] [--github-only]" >&2; exit 1 ;;
esac

echo ""
echo "========================================================================"
echo "  [DONE] CyberDeckOS Universal Update Complete!"
echo "  Rollback Backup: ${BACKUP_ROOT}"
echo "========================================================================"
