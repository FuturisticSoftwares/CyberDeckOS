#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v2.1.0 — 16-Theme, PlasmaStyle & 10-Wallpaper Engine
# • ALWAYS preserves CyberDeck-HUD Icon Theme (custom Kickoff logo!)
# • ALWAYS preserves Animated CyberDeck-Cursor
# • ALWAYS keeps CyberConky background TRANSPARENT (never opaque white!)
# • Custom Lock / Sleep Screen wallpaper (cyberdeck-lockscreen-sleep.jpg) stays set!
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

  case "${theme}" in
    cryo-cyan)       scheme="CyberDeckCryoCyan";       wp="${WP_DIR}/cyberdeck-cryo-earth.jpg";          cc_acc="cryo-cyan" ;;
    emerald-matrix)  scheme="CyberDeckEmeraldMatrix";  wp="${WP_DIR}/cyberdeck-emerald-matrix.jpg";      cc_acc="emerald" ;;
    ultraviolet)     scheme="CyberDeckUltraviolet";    wp="${WP_DIR}/cyberdeck-crimson-ultraviolet.jpg"; cc_acc="ultraviolet" ;;
    obsidian-gold)   scheme="CyberDeckObsidianGold";   wp="${WP_DIR}/cyberdeck-obsidian-gold.jpg";       cc_acc="gold" ;;
    cyber-crimson)   scheme="CyberDeckCyberCrimson";   wp="${WP_DIR}/cyberdeck-cyber-crimson.jpg";       cc_acc="crimson" ;;
    stealth-carbon)  scheme="CyberDeckStealthCarbon";  wp="${WP_DIR}/cyberdeck-lockscreen-sleep.jpg";    cc_acc="cryo-cyan" ;;
    neon-tokyo)      scheme="CyberDeckNeonTokyo";      wp="${WP_DIR}/cyberdeck-neon-tokyo.jpg";          cc_acc="neon-pink" ;;
    cobalt-horizon)  scheme="CyberDeckCobaltHorizon";  wp="${WP_DIR}/cyberdeck-cobalt-orbital.jpg";      cc_acc="cobalt" ;;
    solar-amber)     scheme="CyberDeckSolarAmber";     wp="${WP_DIR}/cyberdeck-solar-amber.jpg";         cc_acc="amber" ;;
    phantom-violet)  scheme="CyberDeckPhantomViolet";  wp="${WP_DIR}/cyberdeck-crimson-ultraviolet.jpg"; cc_acc="ultraviolet" ;;
    blood-moon)      scheme="CyberDeckBloodMoon";      wp="${WP_DIR}/cyberdeck-cyber-crimson.jpg";       cc_acc="crimson" ;;
    midnight-jade)   scheme="CyberDeckMidnightJade";   wp="${WP_DIR}/cyberdeck-emerald-matrix.jpg";      cc_acc="emerald" ;;
    deep-ocean)      scheme="CyberDeckDeepOcean";      wp="${WP_DIR}/cyberdeck-cobalt-orbital.jpg";      cc_acc="cobalt" ;;
    orbital-sleep)   scheme="CyberDeckCryoCyan";       wp="${WP_DIR}/cyberdeck-lockscreen-sleep.jpg";    cc_acc="cryo-cyan" ;;
    titanium-light)  scheme="CyberDeckTitaniumLight";  wp="${WP_DIR}/cyberdeck-titanium-light.jpg";      cc_acc="titanium" ;;
    arctic-frost)    scheme="CyberDeckArcticFrost";    wp="${WP_DIR}/cyberdeck-titanium-light.jpg";      cc_acc="titanium" ;;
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

  # Sync CyberConky accent & watch theme live while ALWAYS keeping background TRANSPARENT!
  python3 -c "
import json, pathlib
p = pathlib.Path('${CONKY_JSON}')
d = json.loads(p.read_text()) if p.exists() else {}
d['accent'] = '${cc_acc}'
d['clock_theme'] = '${cc_acc}'
d['bg_mode'] = 'transparent'
p.parent.mkdir(parents=True, exist_ok=True)
p.write_text(json.dumps(d, indent=2))
" 2>/dev/null || true
  if pgrep -f cyberconky.py >/dev/null 2>&1; then
    pkill -f cyberconky.py || true
    sleep 0.25
    nohup /usr/local/bin/cyberconky >/dev/null 2>&1 &
  fi

  echo "[OK] Applied CyberDeckOS Theme: ${theme} (Scheme: ${scheme} | CyberConky: TRANSPARENT | HUD Icons & Cursor LOCKED)"
}

if [[ $# -ge 1 ]]; then
  apply_theme "$1"
  exit 0
fi

echo "=========================================================================="
echo "  CYBERDECK OS v2.1.0 // 16-THEME & 10-WALLPAPER TACTICAL THEME ENGINE"
echo "  (CyberConky Stays TRANSPARENT | HUD Icons & Cursor Stay Locked!)"
echo "=========================================================================="
echo "   1) cryo-cyan        (3D Orbital Earth + Cryo Cyan & Emerald)"
echo "   2) emerald-matrix   (Radar Matrix Globe + Neon Emerald)"
echo "   3) ultraviolet      (Neural Polyhedron + Crimson Ultraviolet)"
echo "   4) obsidian-gold    (Carbon-Hex Stealth + Champagne Gold)"
echo "   5) cyber-crimson    (Planetary Defense Horizon + Neon Crimson)"
echo "   6) stealth-carbon   (Orbital Shield Void + Dark Carbon)"
echo "   7) neon-tokyo       (Neon Tokyo Cyber Skyline + Electric Pink/Cyan)"
echo "   8) cobalt-horizon   (Cobalt Orbital Station + Aerospace Blue)"
echo "   9) solar-amber      (Solar Amber Desert Orbit + Warm Gold)"
echo "  10) phantom-violet   (Deep Shadow Purple + Lavender HUD)"
echo "  11) blood-moon       (Tactical Blood Red Ops + Obsidian)"
echo "  12) midnight-jade    (Deep Forest Jade + Mint Matrix)"
echo "  13) deep-ocean       (Deep Sapphire Cobalt Space HUD)"
echo "  14) orbital-sleep    (Minimalist Orbital Sleep Shield Wallpaper)"
echo "  15) titanium-light   (Aerospace Titanium Daylight Lab)"
echo "  16) arctic-frost     (Bright Ice Frost Daylight Studio)"
echo "=========================================================================="
read -rp "Select theme [1-16]: " choice
case "${choice}" in
  1)  apply_theme "cryo-cyan" ;;
  2)  apply_theme "emerald-matrix" ;;
  3)  apply_theme "ultraviolet" ;;
  4)  apply_theme "obsidian-gold" ;;
  5)  apply_theme "cyber-crimson" ;;
  6)  apply_theme "stealth-carbon" ;;
  7)  apply_theme "neon-tokyo" ;;
  8)  apply_theme "cobalt-horizon" ;;
  9)  apply_theme "solar-amber" ;;
  10) apply_theme "phantom-violet" ;;
  11) apply_theme "blood-moon" ;;
  12) apply_theme "midnight-jade" ;;
  13) apply_theme "deep-ocean" ;;
  14) apply_theme "orbital-sleep" ;;
  15) apply_theme "titanium-light" ;;
  16) apply_theme "arctic-frost" ;;
  *) echo "Cancelled." ;;
esac
