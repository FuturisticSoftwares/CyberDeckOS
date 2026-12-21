#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v2.0 — 8-Theme, PlasmaStyle & 4K Wallpaper Engine
# ALWAYS preserves CyberDeck-HUD Icon Theme (custom Kickoff logo!) &
# CyberDeck-Cursor across ALL theme switches unless manually overridden.
# =============================================================================

set -euo pipefail

CONKY_JSON="${HOME}/.config/cyberconky/config.json"
THEME_STATE="${HOME}/.config/cyberdeck-theme.conf"
WP_DIR="/usr/share/backgrounds/cyberdeckos"

enforce_hud_icons_and_cursor() {
  if command -v kwriteconfig6 >/dev/null 2>&1; then
    kwriteconfig6 --file kdeglobals --group Icons --key Theme CyberDeck-HUD || true
    kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme CyberDeck-Cursor || true
    kwriteconfig6 --file kcminputrc --group Mouse --key cursorSize 32 || true
  fi
  command -v plasma-apply-desktoptheme >/dev/null 2>&1 && plasma-apply-desktoptheme CyberDeckOS-PlasmaStyle || true
  command -v plasma-apply-cursortheme >/dev/null 2>&1 && plasma-apply-cursortheme CyberDeck-Cursor || true
}

apply_theme() {
  local theme="$1"
  local scheme="CyberDeckCryoCyan"
  local wp="${WP_DIR}/cyberdeck-cryo-earth.jpg"
  local cc_acc="cryo-cyan"
  local cc_bg="glass"

  case "${theme}" in
    cryo-cyan)       scheme="CyberDeckCryoCyan";       wp="${WP_DIR}/cyberdeck-cryo-earth.jpg";         cc_acc="cryo-cyan";   cc_bg="glass" ;;
    emerald-matrix)  scheme="CyberDeckEmeraldMatrix";  wp="${WP_DIR}/cyberdeck-emerald-matrix.jpg";     cc_acc="emerald";     cc_bg="glass" ;;
    ultraviolet)     scheme="CyberDeckUltraviolet";    wp="${WP_DIR}/cyberdeck-crimson-ultraviolet.jpg";cc_acc="ultraviolet"; cc_bg="glass" ;;
    obsidian-gold)   scheme="CyberDeckObsidianGold";   wp="${WP_DIR}/cyberdeck-obsidian-gold.jpg";      cc_acc="gold";        cc_bg="glass" ;;
    cyber-crimson)   scheme="CyberDeckCyberCrimson";   wp="${WP_DIR}/cyberdeck-cyber-crimson.jpg";      cc_acc="crimson";     cc_bg="glass" ;;
    stealth-carbon)  scheme="CyberDeckStealthCarbon";  wp="${WP_DIR}/cyberdeck-cryo-earth.jpg";         cc_acc="cryo-cyan";   cc_bg="solid" ;;
    titanium-light)  scheme="CyberDeckTitaniumLight";  wp="${WP_DIR}/cyberdeck-titanium-light.jpg";     cc_acc="titanium";    cc_bg="light" ;;
    arctic-frost)    scheme="CyberDeckArcticFrost";    wp="${WP_DIR}/cyberdeck-titanium-light.jpg";     cc_acc="titanium";    cc_bg="light" ;;
    *)
      echo "[ERROR] Unknown theme '${theme}'." >&2
      exit 1
      ;;
  esac

  mkdir -p "${HOME}/.config/cyberconky"
  printf "CYBERDECK_THEME=%s\nCOLOR_SCHEME=%s\nWALLPAPER=%s\nICONS=CyberDeck-HUD\nCURSOR=CyberDeck-Cursor\n" \
    "${theme}" "${scheme}" "${wp}" > "${THEME_STATE}"

  command -v plasma-apply-colorscheme >/dev/null 2>&1 && plasma-apply-colorscheme "${scheme}" || true
  enforce_hud_icons_and_cursor
  [[ -f "${wp}" ]] && command -v plasma-apply-wallpaperimage >/dev/null 2>&1 && plasma-apply-wallpaperimage "${wp}" || true

  # Sync CyberConky accent & background mode live
  python3 -c "
import json, pathlib
p = pathlib.Path('${CONKY_JSON}')
d = json.loads(p.read_text()) if p.exists() else {}
d['accent'] = '${cc_acc}'
d['bg_mode'] = '${cc_bg}'
p.parent.mkdir(parents=True, exist_ok=True)
p.write_text(json.dumps(d, indent=2))
" 2>/dev/null || true
  if pgrep -f cyberconky.py >/dev/null 2>&1; then
    pkill -f cyberconky.py || true
    nohup /usr/local/bin/cyberconky >/dev/null 2>&1 &
  fi

  echo "[OK] Applied CyberDeckOS Theme: ${theme} (Scheme: ${scheme} | HUD Icons & Cursor LOCKED)"
}

if [[ $# -ge 1 ]]; then
  apply_theme "$1"
  exit 0
fi

echo "========================================================================"
echo "  CYBERDECK OS v2.0 // 8-THEME, PLASMASTYLE & 4K WALLPAPER ENGINE"
echo "  (CyberDeck-HUD Icons & Animated CyberDeck-Cursor Stay Locked!)"
echo "========================================================================"
echo "  1) cryo-cyan        (3D Orbital Earth + Cryo Cyan & Emerald)"
echo "  2) emerald-matrix   (Radar Matrix Globe + Neon Emerald)"
echo "  3) ultraviolet      (Neural Polyhedron + Crimson Ultraviolet)"
echo "  4) obsidian-gold    (Carbon-Hex Stealth + Champagne Gold)"
echo "  5) cyber-crimson    (Planetary Defense Horizon + Neon Crimson)"
echo "  6) stealth-carbon   (Ultra-Dark Solid Carbon Tactical)"
echo "  7) titanium-light   (Aerospace Titanium Daylight Lab)"
echo "  8) arctic-frost     (Bright Ice Frost Daylight Studio)"
echo "========================================================================"
read -rp "Select theme [1-8]: " choice
case "${choice}" in
  1) apply_theme "cryo-cyan" ;;
  2) apply_theme "emerald-matrix" ;;
  3) apply_theme "ultraviolet" ;;
  4) apply_theme "obsidian-gold" ;;
  5) apply_theme "cyber-crimson" ;;
  6) apply_theme "stealth-carbon" ;;
  7) apply_theme "titanium-light" ;;
  8) apply_theme "arctic-frost" ;;
  *) echo "Cancelled." ;;
esac
