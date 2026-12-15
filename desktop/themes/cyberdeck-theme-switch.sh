#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v1.1.0 — 6-Theme & 4K Wallpaper Switcher
# ALWAYS preserves CyberDeck-HUD Icon Theme & CyberDeck-Cursor across ALL themes!
# Themes: cryo-cyan | emerald-matrix | ultraviolet | titanium-light | obsidian-gold | cyber-crimson
# =============================================================================

set -euo pipefail

CONKY_CFG="${HOME}/.config/conky/cyberdeck-hud.conkyrc"
THEME_STATE="${HOME}/.config/cyberdeck-theme.conf"
WP_DIR="/usr/share/backgrounds/cyberdeckos"

enforce_hud_icons_and_cursor() {
  # Lock CyberDeck-HUD icons & CyberDeck-Cursor so switching themes NEVER resets them!
  if command -v kwriteconfig6 >/dev/null 2>&1; then
    kwriteconfig6 --file kdeglobals --group Icons --key Theme CyberDeck-HUD || true
    kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme CyberDeck-Cursor || true
    kwriteconfig6 --file kcminputrc --group Mouse --key cursorSize 32 || true
  fi
  if command -v plasma-apply-cursortheme >/dev/null 2>&1; then
    plasma-apply-cursortheme CyberDeck-Cursor || true
  fi
  # Ensure kdeglobals Icons section explicitly uses CyberDeck-HUD
  mkdir -p "${HOME}/.config"
  if [[ -f "${HOME}/.config/kdeglobals" ]]; then
    if grep -q '^Theme=' "${HOME}/.config/kdeglobals"; then
      sed -i 's/^Theme=.*/Theme=CyberDeck-HUD/' "${HOME}/.config/kdeglobals" || true
    fi
  fi
}

apply_theme() {
  local theme="$1"
  local c1="38ecff"
  local c2="6aff9c"
  local kde_scheme="BreezeDark"
  local kde_lnf="org.kde.breezedark.desktop"
  local wp="${WP_DIR}/cyberdeck-cryo-earth.jpg"

  case "${theme}" in
    cryo-cyan)
      c1="38ecff"; c2="6aff9c"; kde_scheme="BreezeDark"; kde_lnf="org.kde.breezedark.desktop"
      wp="${WP_DIR}/cyberdeck-cryo-earth.jpg"
      ;;
    emerald-matrix)
      c1="2ef2a4"; c2="6aff9c"; kde_scheme="BreezeDark"; kde_lnf="org.kde.breezedark.desktop"
      wp="${WP_DIR}/cyberdeck-emerald-matrix.jpg"
      ;;
    ultraviolet)
      c1="ff2a6d"; c2="c58aff"; kde_scheme="BreezeDark"; kde_lnf="org.kde.breezedark.desktop"
      wp="${WP_DIR}/cyberdeck-crimson-ultraviolet.jpg"
      ;;
    titanium-light)
      c1="0077b6"; c2="0a9396"; kde_scheme="BreezeLight"; kde_lnf="org.kde.breeze.desktop"
      wp="${WP_DIR}/cyberdeck-titanium-light.jpg"
      ;;
    obsidian-gold)
      c1="f5c542"; c2="38ecff"; kde_scheme="BreezeDark"; kde_lnf="org.kde.breezedark.desktop"
      wp="${WP_DIR}/cyberdeck-obsidian-gold.jpg"
      ;;
    cyber-crimson)
      c1="ff2a5f"; c2="38ecff"; kde_scheme="BreezeDark"; kde_lnf="org.kde.breezedark.desktop"
      wp="${WP_DIR}/cyberdeck-cyber-crimson.jpg"
      ;;
    *)
      echo "[ERROR] Unknown theme '${theme}'. Choose: cryo-cyan | emerald-matrix | ultraviolet | titanium-light | obsidian-gold | cyber-crimson" >&2
      exit 1
      ;;
  esac

  mkdir -p "${HOME}/.config"
  printf "CYBERDECK_THEME=%s\nACCENT_PRIMARY=#%s\nACCENT_SECONDARY=#%s\nWALLPAPER=%s\nICONS=CyberDeck-HUD\nCURSOR=CyberDeck-Cursor\n" \
    "${theme}" "${c1}" "${c2}" "${wp}" > "${THEME_STATE}"

  if command -v plasma-apply-colorscheme >/dev/null 2>&1; then
    plasma-apply-colorscheme "${kde_scheme}" || true
  fi
  if command -v plasma-apply-lookandfeel >/dev/null 2>&1; then
    plasma-apply-lookandfeel -a "${kde_lnf}" || true
  fi
  # Immediately re-lock CyberDeck-HUD Icons & CyberDeck-Cursor AFTER Look-and-Feel switch!
  enforce_hud_icons_and_cursor

  if [[ -f "${wp}" ]] && command -v plasma-apply-wallpaperimage >/dev/null 2>&1; then
    plasma-apply-wallpaperimage "${wp}" || true
  fi
  if [[ -f "${CONKY_CFG}" ]]; then
    if [[ "${theme}" == "titanium-light" ]]; then
      sed -i -E "s/own_window_colour = '[0-9a-fA-F]{6}'/own_window_colour = 'e6eef6'/; s/default_color = '[0-9a-fA-F]{6}'/default_color = '0d1b2a'/; s/color0 = '[0-9a-fA-F]{6}'/color0 = '334e68'/; s/color1 = '[0-9a-fA-F]{6}'/color1 = '${c1}'/; s/color2 = '[0-9a-fA-F]{6}'/color2 = '${c2}'/" "${CONKY_CFG}" || true
    else
      sed -i -E "s/own_window_colour = '[0-9a-fA-F]{6}'/own_window_colour = '050b16'/; s/default_color = '[0-9a-fA-F]{6}'/default_color = 'd8f3ff'/; s/color0 = '[0-9a-fA-F]{6}'/color0 = '7bb8d4'/; s/color1 = '[0-9a-fA-F]{6}'/color1 = '${c1}'/; s/color2 = '[0-9a-fA-F]{6}'/color2 = '${c2}'/" "${CONKY_CFG}" || true
    fi
    pkill -x conky 2>/dev/null || true
    nohup conky -d -c "${CONKY_CFG}" >/dev/null 2>&1 &
  fi

  echo "[OK] Applied CyberDeckOS Theme: ${theme} (Icons: CyberDeck-HUD LOCKED | Cursor: CyberDeck-Cursor LOCKED)"
}

if [[ $# -ge 1 ]]; then
  apply_theme "$1"
  exit 0
fi

echo "======================================================================"
echo "  CYBERDECK OS // 6-THEME & 4K WALLPAPER ENGINE (HUD ICONS LOCKED)"
echo "======================================================================"
echo "  1) cryo-cyan       (3D Orbital Earth + Cryo Cyan & Emerald)"
echo "  2) emerald-matrix  (Radar Matrix Globe + Neon Emerald)"
echo "  3) ultraviolet     (Neural Polyhedron + Crimson Ultraviolet)"
echo "  4) titanium-light  (Aerospace Titanium Daylight Lab)"
echo "  5) obsidian-gold   (Carbon-Hex Stealth + Champagne Gold & Cyan)"
echo "  6) cyber-crimson   (Planetary Defense Horizon + Neon Crimson)"
echo "======================================================================"
read -rp "Select theme [1-6]: " choice
case "${choice}" in
  1) apply_theme "cryo-cyan" ;;
  2) apply_theme "emerald-matrix" ;;
  3) apply_theme "ultraviolet" ;;
  4) apply_theme "titanium-light" ;;
  5) apply_theme "obsidian-gold" ;;
  6) apply_theme "cyber-crimson" ;;
  *) echo "Cancelled." ;;
esac
