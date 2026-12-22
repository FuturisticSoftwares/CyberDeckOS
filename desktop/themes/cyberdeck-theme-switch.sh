#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v2.2.0 — 16-Theme Full-System Visual Engine
# Truly transforms EVERYTHING in complete visual harmony on every switch:
#   • BOM-free validated KDE Plasma 6 Color Scheme (ZERO KConfigIni warnings!)
#   • 16 Dedicated Unique Generated High-Resolution Wallpapers (1 per theme!)
#   • 10 Matching Generated Full-System HUD Icon Packages (CyberDeck-HUD-*)
#     (ALL system/desktop/folder/app/Kickoff icons re-color cleanly to match!)
#   • Live Plasma 6 AccentColor + Window Decoration + Panel + Icon Reload
#   • Animated CyberDeck-Cursor ALWAYS preserved
#   • CyberConky v2.5 Accent & SmartWatch Theme synced while ALWAYS TRANSPARENT!
# =============================================================================

set -euo pipefail

CONKY_JSON="${HOME}/.config/cyberconky/config.json"
THEME_STATE="${HOME}/.config/cyberdeck-theme.conf"
WP_DIR="/usr/share/backgrounds/cyberdeckos"

apply_theme() {
  local theme="$1"
  local scheme="CyberDeckCryoCyan"
  local wp="${WP_DIR}/cyberdeck-cryo-earth.jpg"
  local cc_acc="cryo-cyan"
  local icon_pack="CyberDeck-HUD"
  local accent_rgb="56,236,255"

  case "${theme}" in
    cryo-cyan)       scheme="CyberDeckCryoCyan";       wp="${WP_DIR}/cyberdeck-cryo-earth.jpg";          cc_acc="cryo-cyan";   icon_pack="CyberDeck-HUD";             accent_rgb="56,236,255" ;;
    emerald-matrix)  scheme="CyberDeckEmeraldMatrix";  wp="${WP_DIR}/cyberdeck-emerald-matrix.jpg";      cc_acc="emerald";     icon_pack="CyberDeck-HUD-Emerald";     accent_rgb="46,242,164" ;;
    ultraviolet)     scheme="CyberDeckUltraviolet";    wp="${WP_DIR}/cyberdeck-crimson-ultraviolet.jpg"; cc_acc="ultraviolet"; icon_pack="CyberDeck-HUD-Ultraviolet"; accent_rgb="197,138,255" ;;
    obsidian-gold)   scheme="CyberDeckObsidianGold";   wp="${WP_DIR}/cyberdeck-obsidian-gold.jpg";       cc_acc="gold";        icon_pack="CyberDeck-HUD-Gold";        accent_rgb="245,197,66" ;;
    cyber-crimson)   scheme="CyberDeckCyberCrimson";   wp="${WP_DIR}/cyberdeck-cyber-crimson.jpg";       cc_acc="crimson";     icon_pack="CyberDeck-HUD-Crimson";     accent_rgb="255,42,95" ;;
    stealth-carbon)  scheme="CyberDeckStealthCarbon";  wp="${WP_DIR}/cyberdeck-stealth-carbon.jpg";      cc_acc="cryo-cyan";   icon_pack="CyberDeck-HUD-Carbon";      accent_rgb="148,226,255" ;;
    neon-tokyo)      scheme="CyberDeckNeonTokyo";      wp="${WP_DIR}/cyberdeck-neon-tokyo.jpg";          cc_acc="neon-pink";   icon_pack="CyberDeck-HUD-NeonTokyo";   accent_rgb="255,62,181" ;;
    cobalt-horizon)  scheme="CyberDeckCobaltHorizon";  wp="${WP_DIR}/cyberdeck-cobalt-orbital.jpg";      cc_acc="cobalt";      icon_pack="CyberDeck-HUD-Cobalt";      accent_rgb="78,161,255" ;;
    solar-amber)     scheme="CyberDeckSolarAmber";     wp="${WP_DIR}/cyberdeck-solar-amber.jpg";         cc_acc="amber";       icon_pack="CyberDeck-HUD-Amber";       accent_rgb="255,184,48" ;;
    phantom-violet)  scheme="CyberDeckPhantomViolet";  wp="${WP_DIR}/cyberdeck-phantom-violet.jpg";      cc_acc="ultraviolet"; icon_pack="CyberDeck-HUD-Ultraviolet"; accent_rgb="180,108,255" ;;
    blood-moon)      scheme="CyberDeckBloodMoon";      wp="${WP_DIR}/cyberdeck-blood-moon.jpg";          cc_acc="crimson";     icon_pack="CyberDeck-HUD-Crimson";     accent_rgb="235,38,68" ;;
    midnight-jade)   scheme="CyberDeckMidnightJade";   wp="${WP_DIR}/cyberdeck-midnight-jade.jpg";       cc_acc="emerald";     icon_pack="CyberDeck-HUD-Emerald";     accent_rgb="34,211,153" ;;
    deep-ocean)      scheme="CyberDeckDeepOcean";      wp="${WP_DIR}/cyberdeck-deep-ocean.jpg";         cc_acc="cobalt";      icon_pack="CyberDeck-HUD-Cobalt";      accent_rgb="38,164,255" ;;
    orbital-sleep)   scheme="CyberDeckCryoCyan";       wp="${WP_DIR}/cyberdeck-lockscreen-sleep.jpg";    cc_acc="cryo-cyan";   icon_pack="CyberDeck-HUD";             accent_rgb="56,236,255" ;;
    titanium-light)  scheme="CyberDeckTitaniumLight";  wp="${WP_DIR}/cyberdeck-titanium-light.jpg";      cc_acc="titanium";    icon_pack="CyberDeck-HUD-Titanium";    accent_rgb="2,132,199" ;;
    arctic-frost)    scheme="CyberDeckArcticFrost";    wp="${WP_DIR}/cyberdeck-arctic-frost.jpg";        cc_acc="titanium";    icon_pack="CyberDeck-HUD-Titanium";    accent_rgb="14,165,233" ;;
    *)
      echo "[ERROR] Unknown theme '${theme}'." >&2
      exit 1
      ;;
  esac

  # Fallback to base CyberDeck-HUD if variant not installed yet
  [[ -d "/usr/share/icons/${icon_pack}" ]] || icon_pack="CyberDeck-HUD"
  [[ -f "${wp}" ]] || wp="${WP_DIR}/cyberdeck-cryo-earth.jpg"

  mkdir -p "${HOME}/.config/cyberconky"
  printf "CYBERDECK_THEME=%s\nCOLOR_SCHEME=%s\nWALLPAPER=%s\nICONS=%s\nACCENT=%s\nCURSOR=CyberDeck-Cursor\n" \
    "${theme}" "${scheme}" "${wp}" "${icon_pack}" "${accent_rgb}" > "${THEME_STATE}"

  # 1. Apply Plasma Color Scheme + Explicit AccentColor (forces live Plasma 6 panel/window/menu color refresh!)
  command -v plasma-apply-colorscheme >/dev/null 2>&1 && plasma-apply-colorscheme "${scheme}" || true
  if command -v kwriteconfig6 >/dev/null 2>&1; then
    kwriteconfig6 --file kdeglobals --group General --key AccentColor "${accent_rgb}" || true
    kwriteconfig6 --file kdeglobals --group General --key accentColorFromWallpaper false || true
    kwriteconfig6 --file kdeglobals --group Icons --key Theme "${icon_pack}" || true
    kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme CyberDeck-Cursor || true
    kwriteconfig6 --file kcminputrc --group Mouse --key cursorSize 32 || true
  fi
  command -v plasma-apply-desktoptheme >/dev/null 2>&1 && plasma-apply-desktoptheme CyberDeckOS-PlasmaStyle || true
  command -v plasma-apply-cursortheme >/dev/null 2>&1 && plasma-apply-cursortheme CyberDeck-Cursor || true

  # 2. Apply Dedicated High-Res Theme Wallpaper across all screens/activities
  [[ -f "${wp}" ]] && command -v plasma-apply-wallpaperimage >/dev/null 2>&1 && plasma-apply-wallpaperimage "${wp}" || true

  # 3. Notify KWin, Plasma & KIconLoader live over D-Bus so ALL icons, panels & window accents update IMMEDIATELY!
  if command -v qdbus6 >/dev/null 2>&1; then
    qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
    qdbus6 org.kde.KGlobalSettings /KGlobalSettings notifyChange 0 0 >/dev/null 2>&1 || true
    qdbus6 org.kde.KGlobalSettings /KGlobalSettings notifyChange 4 0 >/dev/null 2>&1 || true
  elif command -v qdbus >/dev/null 2>&1; then
    qdbus org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
  fi
  command -v kbuildsycoca6 >/dev/null 2>&1 && kbuildsycoca6 >/dev/null 2>&1 || true

  # 4. Sync CyberConky v2.5 Accent & SmartWatch Face live while ALWAYS keeping TRANSPARENT background!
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

  echo "[OK] Applied CyberDeckOS Theme: ${theme}"
  echo "     Color Scheme : ${scheme} (Accent RGB: ${accent_rgb})"
  echo "     HUD Icons    : ${icon_pack} (Full System Package)"
  echo "     Wallpaper    : $(basename "${wp}")"
  echo "     CyberConky   : TRANSPARENT + ${cc_acc} SmartWatch HUD"
}

if [[ $# -ge 1 ]]; then
  apply_theme "$1"
  exit 0
fi

echo "=========================================================================="
echo "  CYBERDECK OS v2.2.0 // 16-THEME FULL-SYSTEM VISUAL & HUD ICON ENGINE"
echo "  (Unique Wallpapers + Theme-Matched HUD Icons + Transparent CyberConky)"
echo "=========================================================================="
echo "   1) cryo-cyan        (3D Orbital Earth + Cryo Cyan & Emerald HUD Icons)"
echo "   2) emerald-matrix   (Radar Matrix Globe + Emerald Matrix HUD Icons)"
echo "   3) ultraviolet      (Neural Polyhedron + Ultraviolet HUD Icons)"
echo "   4) obsidian-gold    (Carbon-Hex Stealth + Obsidian Gold HUD Icons)"
echo "   5) cyber-crimson    (Planetary Defense + Cyber Crimson HUD Icons)"
echo "   6) stealth-carbon   (Hex Carbon Chamber + Stealth Carbon HUD Icons)"
echo "   7) neon-tokyo       (Neon Tokyo Skyline + Electric Pink/Cyan HUD Icons)"
echo "   8) cobalt-horizon   (Cobalt Orbital Station + Cobalt Blue HUD Icons)"
echo "   9) solar-amber      (Solar Amber Orbit + Warm Gold HUD Icons)"
echo "  10) phantom-violet   (Phantom Amethyst Cosmos + Violet HUD Icons)"
echo "  11) blood-moon       (Tactical Blood Moon Eclipse + Crimson HUD Icons)"
echo "  12) midnight-jade    (Midnight Forest Jade Grid + Emerald HUD Icons)"
echo "  13) deep-ocean       (Abyssal Sapphire Sonar + Cobalt HUD Icons)"
echo "  14) orbital-sleep    (Minimalist Orbital Shield + Cryo Cyan HUD Icons)"
echo "  15) titanium-light   (Aerospace Titanium Daylight + Titanium HUD Icons)"
echo "  16) arctic-frost     (Glacial Arctic Frost Daylight + Titanium HUD Icons)"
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
