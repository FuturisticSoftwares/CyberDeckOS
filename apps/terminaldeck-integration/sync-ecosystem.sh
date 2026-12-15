#!/usr/bin/env bash
# CyberDeckOS v1.0 — Safe Read/Sync Script for FuturisticSoftwares TerminalDeck Ecosystem
# Clones or updates TerminalDeck, TerminalDeck-WebUI & TerminalDeck-Python into ~/.local/share/cyberdeck/
set -euo pipefail

DEST="${HOME}/.local/share/cyberdeck"
mkdir -p "${DEST}"

sync_repo() {
  local name="$1"
  local url="$2"
  if [[ -d "${DEST}/${name}/.git" ]]; then
    echo "[SYNC] Pulling fast-forward updates for ${name}..."
    git -C "${DEST}/${name}" pull --ff-only origin main || true
  else
    echo "[CLONE] Cloning ${name} from ${url}..."
    git clone --depth 1 "${url}" "${DEST}/${name}" || true
  fi
}

sync_repo "TerminalDeck" "https://github.com/FuturisticSoftwares/TerminalDeck.git"
sync_repo "TerminalDeck-WebUI" "https://github.com/FuturisticSoftwares/TerminalDeck-WebUI.git"
sync_repo "TerminalDeck-Python" "https://github.com/FuturisticSoftwares/TerminalDeck-Python.git"

echo "[OK] TerminalDeck ecosystem synced under ${DEST}."
echo "     Enable loopback WebUI: systemctl --user enable --now cyberdeck-webui.service"
