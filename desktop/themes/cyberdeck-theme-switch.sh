#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v3.0 — Full-System 16-Theme HUD & LiveFX Engine
# Transforms EVERY visual element simultaneously on every theme switch:
#   • PlasmaStyle Panels, HUD Panels, HUD Border Lines, Dialogs & Tooltips
#     (live-recolored SVGs + colors + cache purge -> instant Plasma 6 repaint!)
#   • BOM-free KDE Plasma 6 Color Scheme + Window Focus Accent
#   • Matching Full-System HUD Icon Pack & HUD Start Logo (CyberDeck-HUD-*)
#   • Unique 1920x1080 Theme Wallpaper OR Live Holographic QML Desktop & Lockscreen
#   • CyberConky v2.6.0 Right-Panel Transparent HUD (live color sync + auto-launch)
#   • Live Wallpaper & Interactive Holographic Screensaver Color Sync
#   • Animated CyberDeck-Cursor ALWAYS preserved
# =============================================================================

set -euo pipefail

CONKY_JSON="${HOME}/.config/cyberconky/config.json"
LIVEFX_JSON="${HOME}/.config/cyberdeck-livefx/config.json"
THEME_STATE="${HOME}/.config/cyberdeck-theme.conf"
WP_DIR="/usr/share/backgrounds/cyberdeckos"
USER_PLASMA_STYLE="${HOME}/.local/share/plasma/desktoptheme/CyberDeckOS-PlasmaStyle"
SYS_PLASMA_STYLE="/usr/share/plasma/desktoptheme/CyberDeckOS-PlasmaStyle"

recolor_plasma_style() {
  local p_hex="$1" s_hex="$2" d_hex="$3" bg_hex="$4" p_rgb="$5" s_rgb="$6" bg_rgb="$7" scheme="$8"
  mkdir -p "${USER_PLASMA_STYLE}/widgets" "${USER_PLASMA_STYLE}/dialogs"
  [[ -f "${SYS_PLASMA_STYLE}/metadata.json" ]] && cp -f "${SYS_PLASMA_STYLE}/metadata.json" "${USER_PLASMA_STYLE}/metadata.json"

  cat > "${USER_PLASMA_STYLE}/colors" <<EOF
[Colors:Window]
BackgroundNormal=${bg_rgb}
BackgroundAlternate=8,19,35
ForegroundNormal=228,248,255
ForegroundInactive=130,175,200
ForegroundActive=${p_rgb}
DecorationFocus=${p_rgb}
DecorationHover=${s_rgb}

[Colors:View]
BackgroundNormal=${bg_rgb}
BackgroundAlternate=7,16,30
ForegroundNormal=234,250,255
ForegroundActive=${p_rgb}

[Colors:Button]
BackgroundNormal=9,24,42
BackgroundAlternate=14,34,58
ForegroundNormal=225,246,255
DecorationFocus=${p_rgb}
DecorationHover=${s_rgb}

[Colors:Selection]
BackgroundNormal=${p_rgb}
ForegroundNormal=2,8,18

[Colors:Header]
BackgroundNormal=${bg_rgb}
ForegroundNormal=${p_rgb}

[General]
ColorScheme=${scheme}
Name=CyberDeckOS PlasmaStyle
shadeSortColumn=true
EOF

  # Recolor Panel Background, Dialog Background, HUD Frame & Tooltip SVGs
  cat > "${USER_PLASMA_STYLE}/widgets/panel-background.svg" <<EOF
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64">
  <g id="center"><rect x="12" y="12" width="40" height="40" fill="${bg_hex}" fill-opacity="0.90"/></g>
  <g id="top">
    <rect x="12" y="8" width="40" height="4" fill="${bg_hex}" fill-opacity="0.92"/>
    <rect x="12" y="8" width="40" height="2" fill="${p_hex}" fill-opacity="0.95"/>
  </g>
  <g id="bottom">
    <rect x="12" y="52" width="40" height="4" fill="${bg_hex}" fill-opacity="0.92"/>
    <rect x="12" y="54" width="40" height="2" fill="${d_hex}" fill-opacity="0.92"/>
  </g>
  <g id="left">
    <rect x="8" y="12" width="4" height="40" fill="${bg_hex}" fill-opacity="0.92"/>
    <rect x="8" y="12" width="2" height="40" fill="${d_hex}" fill-opacity="0.92"/>
  </g>
  <g id="right">
    <rect x="52" y="12" width="4" height="40" fill="${bg_hex}" fill-opacity="0.92"/>
    <rect x="54" y="12" width="2" height="40" fill="${d_hex}" fill-opacity="0.92"/>
  </g>
  <g id="topleft"><rect x="8" y="8" width="4" height="4" fill="${s_hex}" fill-opacity="0.98"/></g>
  <g id="topright"><rect x="52" y="8" width="4" height="4" fill="${s_hex}" fill-opacity="0.98"/></g>
  <g id="bottomleft"><rect x="8" y="52" width="4" height="4" fill="${p_hex}" fill-opacity="0.95"/></g>
  <g id="bottomright"><rect x="52" y="52" width="4" height="4" fill="${p_hex}" fill-opacity="0.95"/></g>
</svg>
EOF

  cat > "${USER_PLASMA_STYLE}/dialogs/background.svg" <<EOF
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64">
  <g id="center"><rect x="12" y="12" width="40" height="40" fill="${bg_hex}" fill-opacity="0.94"/></g>
  <g id="top"><rect x="12" y="8" width="40" height="4" fill="${bg_hex}" fill-opacity="0.94"/><rect x="12" y="8" width="40" height="1.8" fill="${p_hex}" fill-opacity="0.95"/></g>
  <g id="bottom"><rect x="12" y="52" width="40" height="4" fill="${bg_hex}" fill-opacity="0.94"/><rect x="12" y="54.2" width="40" height="1.8" fill="${p_hex}" fill-opacity="0.80"/></g>
  <g id="left"><rect x="8" y="12" width="4" height="40" fill="${bg_hex}" fill-opacity="0.94"/><rect x="8" y="12" width="1.8" height="40" fill="${p_hex}" fill-opacity="0.80"/></g>
  <g id="right"><rect x="52" y="12" width="4" height="40" fill="${bg_hex}" fill-opacity="0.94"/><rect x="54.2" y="12" width="1.8" height="40" fill="${p_hex}" fill-opacity="0.80"/></g>
  <g id="topleft"><rect x="8" y="8" width="4" height="4" fill="${s_hex}" fill-opacity="0.98"/></g>
  <g id="topright"><rect x="52" y="8" width="4" height="4" fill="${s_hex}" fill-opacity="0.98"/></g>
  <g id="bottomleft"><rect x="8" y="52" width="4" height="4" fill="${p_hex}" fill-opacity="0.92"/></g>
  <g id="bottomright"><rect x="52" y="52" width="4" height="4" fill="${p_hex}" fill-opacity="0.92"/></g>
</svg>
EOF

  cat > "${USER_PLASMA_STYLE}/widgets/frame.svg" <<EOF
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64">
  <g id="plain-center"><rect x="12" y="12" width="40" height="40" fill="${bg_hex}" fill-opacity="0.80"/></g>
  <g id="plain-top"><rect x="12" y="8" width="40" height="4" fill="${p_hex}" fill-opacity="0.85"/></g>
  <g id="plain-bottom"><rect x="12" y="52" width="40" height="4" fill="${d_hex}" fill-opacity="0.85"/></g>
  <g id="plain-left"><rect x="8" y="12" width="4" height="40" fill="${d_hex}" fill-opacity="0.85"/></g>
  <g id="plain-right"><rect x="52" y="12" width="4" height="40" fill="${d_hex}" fill-opacity="0.85"/></g>
  <g id="plain-topleft"><rect x="8" y="8" width="4" height="4" fill="${s_hex}" fill-opacity="0.98"/></g>
  <g id="plain-topright"><rect x="52" y="8" width="4" height="4" fill="${s_hex}" fill-opacity="0.98"/></g>
  <g id="plain-bottomleft"><rect x="8" y="52" width="4" height="4" fill="${p_hex}" fill-opacity="0.90"/></g>
  <g id="plain-bottomright"><rect x="52" y="52" width="4" height="4" fill="${p_hex}" fill-opacity="0.90"/></g>
</svg>
EOF

  cp -f "${USER_PLASMA_STYLE}/dialogs/background.svg" "${USER_PLASMA_STYLE}/widgets/tooltip.svg"
  rm -rf "${HOME}/.cache/plasma_theme_"* "${HOME}/.cache/plasma-svgelements-"* "${HOME}/.cache/icon-cache.kcache" 2>/dev/null || true
}

apply_theme() {
  local theme="$1"
  local live_flag="${2:-}"
  local scheme="CyberDeckCryoCyan"
  local wp="${WP_DIR}/cyberdeck-cryo-earth.jpg"
  local cc_acc="cryo-cyan"
  local icon_pack="CyberDeck-HUD"
  local p_hex="#38ecff" s_hex="#6aff9c" d_hex="#174a66" bg_hex="#040b16"
  local p_rgb="56,236,255" s_rgb="106,255,156" bg_rgb="4,11,22"

  case "${theme}" in
    cryo-cyan)       scheme="CyberDeckCryoCyan";       wp="${WP_DIR}/cyberdeck-cryo-earth.jpg";          cc_acc="cryo-cyan";   icon_pack="CyberDeck-HUD";             p_hex="#38ecff"; s_hex="#6aff9c"; d_hex="#174a66"; bg_hex="#040b16"; p_rgb="56,236,255";  s_rgb="106,255,156"; bg_rgb="4,11,22" ;;
    emerald-matrix)  scheme="CyberDeckEmeraldMatrix";  wp="${WP_DIR}/cyberdeck-emerald-matrix.jpg";      cc_acc="emerald";     icon_pack="CyberDeck-HUD-Emerald";     p_hex="#2ef2a4"; s_hex="#6aff9c"; d_hex="#0f4c36"; bg_hex="#03110c"; p_rgb="46,242,164";  s_rgb="106,255,156"; bg_rgb="3,17,12" ;;
    ultraviolet)     scheme="CyberDeckUltraviolet";    wp="${WP_DIR}/cyberdeck-crimson-ultraviolet.jpg"; cc_acc="ultraviolet"; icon_pack="CyberDeck-HUD-Ultraviolet"; p_hex="#c58aff"; s_hex="#ff4d79"; d_hex="#4b216e"; bg_hex="#0c0518"; p_rgb="197,138,255"; s_rgb="255,77,121";  bg_rgb="12,5,24" ;;
    obsidian-gold)   scheme="CyberDeckObsidianGold";   wp="${WP_DIR}/cyberdeck-obsidian-gold.jpg";       cc_acc="gold";        icon_pack="CyberDeck-HUD-Gold";        p_hex="#f5c542"; s_hex="#ffe58f"; d_hex="#6b5114"; bg_hex="#120d04"; p_rgb="245,197,66";  s_rgb="255,229,143"; bg_rgb="18,13,4" ;;
    cyber-crimson)   scheme="CyberDeckCyberCrimson";   wp="${WP_DIR}/cyberdeck-cyber-crimson.jpg";       cc_acc="crimson";     icon_pack="CyberDeck-HUD-Crimson";     p_hex="#ff2a5f"; s_hex="#ff7aa0"; d_hex="#6b1029"; bg_hex="#14040a"; p_rgb="255,42,95";   s_rgb="255,122,160"; bg_rgb="20,4,10" ;;
    stealth-carbon)  scheme="CyberDeckStealthCarbon";  wp="${WP_DIR}/cyberdeck-stealth-carbon.jpg";      cc_acc="carbon";      icon_pack="CyberDeck-HUD-Carbon";      p_hex="#94e2ff"; s_hex="#cbd5e1"; d_hex="#334155"; bg_hex="#090c12"; p_rgb="148,226,255"; s_rgb="203,213,225"; bg_rgb="9,12,18" ;;
    neon-tokyo)      scheme="CyberDeckNeonTokyo";      wp="${WP_DIR}/cyberdeck-neon-tokyo.jpg";          cc_acc="neon-pink";   icon_pack="CyberDeck-HUD-NeonTokyo";   p_hex="#ff3eb5"; s_hex="#38ecff"; d_hex="#6e1650"; bg_hex="#130516"; p_rgb="255,62,181";  s_rgb="56,236,255";  bg_rgb="19,5,22" ;;
    cobalt-horizon)  scheme="CyberDeckCobaltHorizon";  wp="${WP_DIR}/cyberdeck-cobalt-orbital.jpg";      cc_acc="cobalt";      icon_pack="CyberDeck-HUD-Cobalt";      p_hex="#4ea1ff"; s_hex="#38ecff"; d_hex="#163c6e"; bg_hex="#040c1a"; p_rgb="78,161,255";  s_rgb="56,236,255";  bg_rgb="4,12,26" ;;
    solar-amber)     scheme="CyberDeckSolarAmber";     wp="${WP_DIR}/cyberdeck-solar-amber.jpg";         cc_acc="amber";       icon_pack="CyberDeck-HUD-Amber";       p_hex="#ffb830"; s_hex="#ffd670"; d_hex="#6e4b0e"; bg_hex="#140c03"; p_rgb="255,184,48";  s_rgb="255,214,112"; bg_rgb="20,12,3" ;;
    phantom-violet)  scheme="CyberDeckPhantomViolet";  wp="${WP_DIR}/cyberdeck-phantom-violet.jpg";      cc_acc="ultraviolet"; icon_pack="CyberDeck-HUD-Ultraviolet"; p_hex="#b46cff"; s_hex="#38ecff"; d_hex="#431c6e"; bg_hex="#0b0518"; p_rgb="180,108,255"; s_rgb="56,236,255";  bg_rgb="11,5,24" ;;
    blood-moon)      scheme="CyberDeckBloodMoon";      wp="${WP_DIR}/cyberdeck-blood-moon.jpg";          cc_acc="crimson";     icon_pack="CyberDeck-HUD-Crimson";     p_hex="#eb2644"; s_hex="#ff8093"; d_hex="#66101e"; bg_hex="#140307"; p_rgb="235,38,68";   s_rgb="255,128,147"; bg_rgb="20,3,7" ;;
    midnight-jade)   scheme="CyberDeckMidnightJade";   wp="${WP_DIR}/cyberdeck-midnight-jade.jpg";       cc_acc="emerald";     icon_pack="CyberDeck-HUD-Emerald";     p_hex="#22d399"; s_hex="#6aff9c"; d_hex="#0d4a36"; bg_hex="#03110d"; p_rgb="34,211,153";  s_rgb="106,255,156"; bg_rgb="3,17,13" ;;
    deep-ocean)      scheme="CyberDeckDeepOcean";      wp="${WP_DIR}/cyberdeck-deep-ocean.jpg";         cc_acc="cobalt";      icon_pack="CyberDeck-HUD-Cobalt";      p_hex="#26a4ff"; s_hex="#38ecff"; d_hex="#103d66"; bg_hex="#030b16"; p_rgb="38,164,255";  s_rgb="56,236,255";  bg_rgb="3,11,22" ;;
    orbital-sleep)   scheme="CyberDeckCryoCyan";       wp="${WP_DIR}/cyberdeck-lockscreen-sleep.jpg";    cc_acc="cryo-cyan";   icon_pack="CyberDeck-HUD";             p_hex="#38ecff"; s_hex="#6aff9c"; d_hex="#174a66"; bg_hex="#040b16"; p_rgb="56,236,255";  s_rgb="106,255,156"; bg_rgb="4,11,22" ;;
    titanium-light)  scheme="CyberDeckTitaniumLight";  wp="${WP_DIR}/cyberdeck-titanium-light.jpg";      cc_acc="titanium";    icon_pack="CyberDeck-HUD-Titanium";    p_hex="#0284c7"; s_hex="#0d9488"; d_hex="#38bdf8"; bg_hex="#0d1b2a"; p_rgb="2,132,199";   s_rgb="13,148,136";  bg_rgb="13,27,42" ;;
    arctic-frost)    scheme="CyberDeckArcticFrost";    wp="${WP_DIR}/cyberdeck-arctic-frost.jpg";        cc_acc="titanium";    icon_pack="CyberDeck-HUD-Titanium";    p_hex="#0ea5e9"; s_hex="#38ecff"; d_hex="#0284c7"; bg_hex="#0b1929"; p_rgb="14,165,233";  s_rgb="56,236,255";  bg_rgb="11,25,41" ;;
    *)
      echo "[ERROR] Unknown theme '${theme}'." >&2
      exit 1
      ;;
  esac

  [[ -d "/usr/share/icons/${icon_pack}" ]] || icon_pack="CyberDeck-HUD"
  [[ -f "${wp}" ]] || wp="${WP_DIR}/cyberdeck-cryo-earth.jpg"

  mkdir -p "${HOME}/.config/cyberconky" "${HOME}/.config/cyberdeck-livefx"
  cat > "${THEME_STATE}" <<EOF
CYBERDECK_THEME=${theme}
COLOR_SCHEME=${scheme}
WALLPAPER=${wp}
ICONS=${icon_pack}
ACCENT=${p_rgb}
PRIMARY_HEX=${p_hex}
SECONDARY_HEX=${s_hex}
BG_HEX=${bg_hex}
CURSOR=CyberDeck-Cursor
EOF

  # 1. Dynamically Recolor PlasmaStyle Panels, HUD Border Lines, Dialogs & Tooltips!
  recolor_plasma_style "${p_hex}" "${s_hex}" "${d_hex}" "${bg_hex}" "${p_rgb}" "${s_rgb}" "${bg_rgb}" "${scheme}"

  # 2. Apply Color Scheme, AccentColor, Full HUD Icon Pack + HUD Logo & Animated Cursor
  command -v plasma-apply-colorscheme >/dev/null 2>&1 && plasma-apply-colorscheme "${scheme}" >/dev/null 2>&1 || true
  if command -v kwriteconfig6 >/dev/null 2>&1; then
    kwriteconfig6 --file kdeglobals --group General --key AccentColor "${p_rgb}" || true
    kwriteconfig6 --file kdeglobals --group General --key accentColorFromWallpaper false || true
    kwriteconfig6 --file kdeglobals --group Icons --key Theme "${icon_pack}" || true
    kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme CyberDeck-Cursor || true
    kwriteconfig6 --file kcminputrc --group Mouse --key cursorSize 32 || true
  fi

  # Toggle Plasma desktoptheme to force IMMEDIATE repaint of ALL panel borders, Kickoff menu & HUD frames!
  if command -v plasma-apply-desktoptheme >/dev/null 2>&1; then
    plasma-apply-desktoptheme breeze-dark >/dev/null 2>&1 || true
    plasma-apply-desktoptheme CyberDeckOS-PlasmaStyle >/dev/null 2>&1 || true
  fi
  command -v plasma-apply-cursortheme >/dev/null 2>&1 && plasma-apply-cursortheme CyberDeck-Cursor >/dev/null 2>&1 || true

  # 3. Sync Wallpaper OR Live Holographic Desktop & Lockscreen Wallpaper
  python3 -c "
import json, pathlib
p = pathlib.Path('${LIVEFX_JSON}')
d = json.loads(p.read_text()) if p.exists() else {}
d['primary'] = '${p_hex}'
d['secondary'] = '${s_hex}'
d['bg'] = '${bg_hex}'
p.parent.mkdir(parents=True, exist_ok=True)
p.write_text(json.dumps(d, indent=2))
" 2>/dev/null || true

  if [[ "${live_flag}" == "--live" ]] && [[ -x /usr/local/bin/cyberdeck-livefx ]]; then
    /usr/local/bin/cyberdeck-livefx --apply-wallpaper >/dev/null 2>&1 || true
  elif [[ -f "${wp}" ]]; then
    command -v plasma-apply-wallpaperimage >/dev/null 2>&1 && plasma-apply-wallpaperimage "${wp}" >/dev/null 2>&1 || true
  fi

  # 4. Notify KWin, Plasma & KIconLoader live over D-Bus so ALL icons, logos, panels & borders refresh immediately!
  if command -v qdbus6 >/dev/null 2>&1; then
    qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
    qdbus6 org.kde.KGlobalSettings /KGlobalSettings notifyChange 0 0 >/dev/null 2>&1 || true
    qdbus6 org.kde.KGlobalSettings /KGlobalSettings notifyChange 4 0 >/dev/null 2>&1 || true
  elif command -v qdbus >/dev/null 2>&1; then
    qdbus org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
  fi
  command -v kbuildsycoca6 >/dev/null 2>&1 && kbuildsycoca6 >/dev/null 2>&1 || true

  # 5. Sync CyberConky v2.6 Right-Panel HUD Colors & Ensure It Is Running!
  python3 -c "
import json, pathlib
p = pathlib.Path('${CONKY_JSON}')
d = json.loads(p.read_text()) if p.exists() else {}
d['accent'] = '${cc_acc}'
d['clock_theme'] = '${cc_acc}'
d['bg_mode'] = 'transparent'
d['pinned_right'] = True
p.parent.mkdir(parents=True, exist_ok=True)
p.write_text(json.dumps(d, indent=2))
" 2>/dev/null || true
  if ! pgrep -f "/opt/cyberdeck/cyberconky/cyberconky.py" >/dev/null 2>&1; then
    mkdir -p "${HOME}/.cache" 2>/dev/null || true
    if command -v setsid >/dev/null 2>&1; then
      setsid -f /usr/local/bin/cyberconky --show >/dev/null 2>&1 < /dev/null
    else
      nohup /usr/local/bin/cyberconky --show >> "${HOME}/.cache/cyberconky.log" 2>&1 < /dev/null &
    fi
  fi

  echo "[OK] Applied Full-System CyberDeckOS Theme: ${theme}"
  echo "     Panels & HUD Borders : Recolored (${p_hex} / ${s_hex})"
  echo "     HUD Icons & Logo     : ${icon_pack}"
  echo "     Color Scheme         : ${scheme} (RGB ${p_rgb})"
  echo "     Wallpaper / LiveFX   : $( [[ "${live_flag}" == "--live" ]] && echo 'Live Holographic QML' || basename "${wp}" )"
  echo "     CyberConky Right HUD : TRANSPARENT + ${cc_acc} (Live Synced)"
}

if [[ $# -ge 1 ]]; then
  apply_theme "$1" "${2:-}"
  exit 0
fi

echo "=========================================================================="
echo "  CYBERDECK OS v3.0 // 16-THEME FULL-SYSTEM PANEL, BORDER & HUD ENGINE"
echo "  (Recolors ALL Panels, HUD Borders, Icons, Logos, CyberConky & LiveFX!)"
echo "=========================================================================="
echo "   1) cryo-cyan        (Cryo Cyan & Emerald)"
echo "   2) emerald-matrix   (Emerald Matrix Green)"
echo "   3) ultraviolet      (Ultraviolet & Neon Crimson)"
echo "   4) obsidian-gold    (Obsidian Stealth & Gold)"
echo "   5) cyber-crimson    (Tactical Cyber Crimson)"
echo "   6) stealth-carbon   (Hex Carbon & Ice Silver)"
echo "   7) neon-tokyo       (Electric Pink & Cyan)"
echo "   8) cobalt-horizon   (Cobalt Orbital Blue)"
echo "   9) solar-amber      (Solar Amber & Gold)"
echo "  10) phantom-violet   (Phantom Amethyst Violet)"
echo "  11) blood-moon       (Blood Moon Tactical Red)"
echo "  12) midnight-jade    (Midnight Jade Emerald)"
echo "  13) deep-ocean       (Abyssal Sapphire Blue)"
echo "  14) orbital-sleep    (Orbital Ring Cyan)"
echo "  15) titanium-light   (Titanium Daylight Blue)"
echo "  16) arctic-frost     (Arctic Frost Daylight)"
echo "=========================================================================="
read -rp "Select theme [1-16]: " choice
read -rp "Keep Live Holographic Animated Wallpaper? [y/N]: " keep_live
lf=""
[[ "${keep_live,,}" == "y" || "${keep_live,,}" == "yes" ]] && lf="--live"
case "${choice}" in
  1)  apply_theme "cryo-cyan" "${lf}" ;;
  2)  apply_theme "emerald-matrix" "${lf}" ;;
  3)  apply_theme "ultraviolet" "${lf}" ;;
  4)  apply_theme "obsidian-gold" "${lf}" ;;
  5)  apply_theme "cyber-crimson" "${lf}" ;;
  6)  apply_theme "stealth-carbon" "${lf}" ;;
  7)  apply_theme "neon-tokyo" "${lf}" ;;
  8)  apply_theme "cobalt-horizon" "${lf}" ;;
  9)  apply_theme "solar-amber" "${lf}" ;;
  10) apply_theme "phantom-violet" "${lf}" ;;
  11) apply_theme "blood-moon" "${lf}" ;;
  12) apply_theme "midnight-jade" "${lf}" ;;
  13) apply_theme "deep-ocean" "${lf}" ;;
  14) apply_theme "orbital-sleep" "${lf}" ;;
  15) apply_theme "titanium-light" "${lf}" ;;
  16) apply_theme "arctic-frost" "${lf}" ;;
  *) echo "Cancelled." ;;
esac
