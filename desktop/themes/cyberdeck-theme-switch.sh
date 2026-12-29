#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v5.0 (NEON APEX) — Unified Full-System 21-Theme HUD Engine
# Transforms EVERY visual element simultaneously on every theme switch:
#   • KDE Window Title Bars & Window Bars ([WM] + [Colors:Header] in kdeglobals)
#   • Taskbars, Kickoff Application Drawer, HUD Panel Drawers, Cards & Tooltips
#     (live-recolored PlasmaStyle SVGs: panel-background, tasks, dialogs, frame)
#   • Theme-Compatible Font Colors across Windows, Views, Buttons, Menus & Konsole
#   • Matching Full-System HUD Icon Pack & HUD Start Logo (CyberDeck-HUD-*)
#   • Unique 1920x1080 Theme Wallpaper OR Live Holographic QML Desktop & Lockscreen
#   • Universal Live Theme Bus (~/.config/cyberdeck-theme.json & .conf) consumed
#     by CyberConky v2.8, CyberAnonymous v3.0, CyberExplorer, Control Center,
#     CyberBrowser, WebRadio, Ollama AI & LiveFX Studio
#   • Animated CyberDeck-Cursor ALWAYS preserved
# =============================================================================

set -euo pipefail

CONKY_JSON="${HOME}/.config/cyberconky/config.json"
LIVEFX_JSON="${HOME}/.config/cyberdeck-livefx/config.json"
THEME_STATE="${HOME}/.config/cyberdeck-theme.conf"
THEME_JSON="${HOME}/.config/cyberdeck-theme.json"
WP_DIR="/usr/share/backgrounds/cyberdeckos"
USER_PLASMA_STYLE="${HOME}/.local/share/plasma/desktoptheme/CyberDeckOS-PlasmaStyle"
SYS_PLASMA_STYLE="/usr/share/plasma/desktoptheme/CyberDeckOS-PlasmaStyle"

recolor_plasma_style() {
  local p_hex="$1" s_hex="$2" d_hex="$3" bg_hex="$4" bg2_hex="$5"
  local p_rgb="$6" s_rgb="$7" bg_rgb="$8" bg2_rgb="$9" fg_rgb="${10}" muted_rgb="${11}" tbg_rgb="${12}" scheme="${13}"

  mkdir -p "${USER_PLASMA_STYLE}/widgets" "${USER_PLASMA_STYLE}/dialogs"
  [[ -f "${SYS_PLASMA_STYLE}/metadata.json" ]] && cp -f "${SYS_PLASMA_STYLE}/metadata.json" "${USER_PLASMA_STYLE}/metadata.json"

  cat > "${USER_PLASMA_STYLE}/colors" <<EOF
[Colors:Window]
BackgroundNormal=${bg_rgb}
BackgroundAlternate=${bg2_rgb}
ForegroundNormal=${fg_rgb}
ForegroundInactive=${muted_rgb}
ForegroundActive=${p_rgb}
DecorationFocus=${p_rgb}
DecorationHover=${s_rgb}

[Colors:View]
BackgroundNormal=${bg_rgb}
BackgroundAlternate=${bg2_rgb}
ForegroundNormal=${fg_rgb}
ForegroundInactive=${muted_rgb}
ForegroundActive=${p_rgb}
DecorationFocus=${p_rgb}
DecorationHover=${s_rgb}

[Colors:Button]
BackgroundNormal=${bg2_rgb}
BackgroundAlternate=${tbg_rgb}
ForegroundNormal=${fg_rgb}
ForegroundInactive=${muted_rgb}
ForegroundActive=${p_rgb}
DecorationFocus=${p_rgb}
DecorationHover=${s_rgb}

[Colors:Selection]
BackgroundNormal=${p_rgb}
BackgroundAlternate=${p_rgb}
ForegroundNormal=${bg_rgb}
ForegroundActive=${bg_rgb}

[Colors:Header]
BackgroundNormal=${tbg_rgb}
BackgroundAlternate=${bg2_rgb}
ForegroundNormal=${p_rgb}
ForegroundInactive=${muted_rgb}
ForegroundActive=${s_rgb}

[Colors:Header][Inactive]
BackgroundNormal=${bg_rgb}
BackgroundAlternate=${bg2_rgb}
ForegroundNormal=${muted_rgb}
ForegroundInactive=${muted_rgb}

[Colors:Tooltip]
BackgroundNormal=${bg2_rgb}
ForegroundNormal=${fg_rgb}
DecorationFocus=${p_rgb}

[WM]
activeBackground=${tbg_rgb}
activeBlend=${p_rgb}
activeForeground=${p_rgb}
frame=${p_rgb}
inactiveBackground=${bg_rgb}
inactiveBlend=${bg2_rgb}
inactiveForeground=${muted_rgb}
inactiveFrame=${bg2_rgb}

[General]
ColorScheme=${scheme}
Name=CyberDeckOS PlasmaStyle
shadeSortColumn=true
EOF

  # 1. Taskbar / Panel Background SVG
  cat > "${USER_PLASMA_STYLE}/widgets/panel-background.svg" <<EOF
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64">
  <g id="center"><rect x="12" y="12" width="40" height="40" fill="${bg_hex}" fill-opacity="0.92"/></g>
  <g id="top">
    <rect x="12" y="8" width="40" height="4" fill="${bg_hex}" fill-opacity="0.94"/>
    <rect x="12" y="8" width="40" height="2" fill="${p_hex}" fill-opacity="0.96"/>
  </g>
  <g id="bottom">
    <rect x="12" y="52" width="40" height="4" fill="${bg_hex}" fill-opacity="0.94"/>
    <rect x="12" y="54" width="40" height="2" fill="${d_hex}" fill-opacity="0.94"/>
  </g>
  <g id="left">
    <rect x="8" y="12" width="4" height="40" fill="${bg_hex}" fill-opacity="0.94"/>
    <rect x="8" y="12" width="2" height="40" fill="${d_hex}" fill-opacity="0.94"/>
  </g>
  <g id="right">
    <rect x="52" y="12" width="4" height="40" fill="${bg_hex}" fill-opacity="0.94"/>
    <rect x="54" y="12" width="2" height="40" fill="${d_hex}" fill-opacity="0.94"/>
  </g>
  <g id="topleft"><rect x="8" y="8" width="4" height="4" fill="${s_hex}" fill-opacity="0.98"/></g>
  <g id="topright"><rect x="52" y="8" width="4" height="4" fill="${s_hex}" fill-opacity="0.98"/></g>
  <g id="bottomleft"><rect x="8" y="52" width="4" height="4" fill="${p_hex}" fill-opacity="0.96"/></g>
  <g id="bottomright"><rect x="52" y="52" width="4" height="4" fill="${p_hex}" fill-opacity="0.96"/></g>
</svg>
EOF

  # 2. Taskbar Active/Hover Task Indicator SVG
  cat > "${USER_PLASMA_STYLE}/widgets/tasks.svg" <<EOF
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64">
  <g id="focus-center"><rect x="12" y="12" width="40" height="40" fill="${p_hex}" fill-opacity="0.22"/></g>
  <g id="focus-top"><rect x="12" y="8" width="40" height="4" fill="${p_hex}" fill-opacity="0.95"/></g>
  <g id="focus-bottom"><rect x="12" y="52" width="40" height="4" fill="${s_hex}" fill-opacity="0.95"/></g>
  <g id="focus-left"><rect x="8" y="12" width="4" height="40" fill="${p_hex}" fill-opacity="0.65"/></g>
  <g id="focus-right"><rect x="52" y="12" width="4" height="40" fill="${p_hex}" fill-opacity="0.65"/></g>
  <g id="hover-center"><rect x="12" y="12" width="40" height="40" fill="${s_hex}" fill-opacity="0.18"/></g>
  <g id="hover-top"><rect x="12" y="8" width="40" height="4" fill="${s_hex}" fill-opacity="0.85"/></g>
  <g id="hover-bottom"><rect x="12" y="52" width="40" height="4" fill="${p_hex}" fill-opacity="0.85"/></g>
  <g id="normal-center"><rect x="12" y="12" width="40" height="40" fill="${bg2_hex}" fill-opacity="0.35"/></g>
  <g id="normal-top"><rect x="12" y="8" width="40" height="2" fill="${d_hex}" fill-opacity="0.70"/></g>
</svg>
EOF

  # 3. Kickoff Application Drawer / System Tray / Notification Dialog SVG
  cat > "${USER_PLASMA_STYLE}/dialogs/background.svg" <<EOF
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64">
  <g id="center"><rect x="12" y="12" width="40" height="40" fill="${bg_hex}" fill-opacity="0.95"/></g>
  <g id="top"><rect x="12" y="8" width="40" height="4" fill="${bg_hex}" fill-opacity="0.95"/><rect x="12" y="8" width="40" height="2" fill="${p_hex}" fill-opacity="0.96"/></g>
  <g id="bottom"><rect x="12" y="52" width="40" height="4" fill="${bg_hex}" fill-opacity="0.95"/><rect x="12" y="54" width="40" height="2" fill="${p_hex}" fill-opacity="0.85"/></g>
  <g id="left"><rect x="8" y="12" width="4" height="40" fill="${bg_hex}" fill-opacity="0.95"/><rect x="8" y="12" width="2" height="40" fill="${p_hex}" fill-opacity="0.85"/></g>
  <g id="right"><rect x="52" y="12" width="4" height="40" fill="${bg_hex}" fill-opacity="0.95"/><rect x="54" y="12" width="2" height="40" fill="${p_hex}" fill-opacity="0.85"/></g>
  <g id="topleft"><rect x="8" y="8" width="4" height="4" fill="${s_hex}" fill-opacity="0.98"/></g>
  <g id="topright"><rect x="52" y="8" width="4" height="4" fill="${s_hex}" fill-opacity="0.98"/></g>
  <g id="bottomleft"><rect x="8" y="52" width="4" height="4" fill="${p_hex}" fill-opacity="0.94"/></g>
  <g id="bottomright"><rect x="52" y="52" width="4" height="4" fill="${p_hex}" fill-opacity="0.94"/></g>
</svg>
EOF

  # 4. HUD Panel Frame SVG
  cat > "${USER_PLASMA_STYLE}/widgets/frame.svg" <<EOF
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64">
  <g id="plain-center"><rect x="12" y="12" width="40" height="40" fill="${bg2_hex}" fill-opacity="0.82"/></g>
  <g id="plain-top"><rect x="12" y="8" width="40" height="4" fill="${p_hex}" fill-opacity="0.88"/></g>
  <g id="plain-bottom"><rect x="12" y="52" width="40" height="4" fill="${d_hex}" fill-opacity="0.88"/></g>
  <g id="plain-left"><rect x="8" y="12" width="4" height="40" fill="${d_hex}" fill-opacity="0.88"/></g>
  <g id="plain-right"><rect x="52" y="12" width="4" height="40" fill="${d_hex}" fill-opacity="0.88"/></g>
  <g id="plain-topleft"><rect x="8" y="8" width="4" height="4" fill="${s_hex}" fill-opacity="0.98"/></g>
  <g id="plain-topright"><rect x="52" y="8" width="4" height="4" fill="${s_hex}" fill-opacity="0.98"/></g>
  <g id="plain-bottomleft"><rect x="8" y="52" width="4" height="4" fill="${p_hex}" fill-opacity="0.92"/></g>
  <g id="plain-bottomright"><rect x="52" y="52" width="4" height="4" fill="${p_hex}" fill-opacity="0.92"/></g>
</svg>
EOF

  cp -f "${USER_PLASMA_STYLE}/dialogs/background.svg" "${USER_PLASMA_STYLE}/widgets/tooltip.svg"
  rm -rf "${HOME}/.cache/plasma_theme_"* "${HOME}/.cache/plasma-svgelements-"* "${HOME}/.cache/icon-cache.kcache" 2>/dev/null || true
}

apply_kde_titlebar_and_fonts() {
  local p_rgb="$1" s_rgb="$2" bg_rgb="$3" bg2_rgb="$4" fg_rgb="$5" muted_rgb="$6" tbg_rgb="$7" scheme="$8" icon_pack="$9"
  if ! command -v kwriteconfig6 >/dev/null 2>&1; then
    return 0
  fi
  # Window Title Bars (Active & Inactive), Window Frames & Header Bars
  kwriteconfig6 --file kdeglobals --group WM --key activeBackground "${tbg_rgb}" || true
  kwriteconfig6 --file kdeglobals --group WM --key activeForeground "${p_rgb}" || true
  kwriteconfig6 --file kdeglobals --group WM --key activeBlend "${p_rgb}" || true
  kwriteconfig6 --file kdeglobals --group WM --key frame "${p_rgb}" || true
  kwriteconfig6 --file kdeglobals --group WM --key inactiveBackground "${bg_rgb}" || true
  kwriteconfig6 --file kdeglobals --group WM --key inactiveForeground "${muted_rgb}" || true
  kwriteconfig6 --file kdeglobals --group WM --key inactiveBlend "${bg2_rgb}" || true
  kwriteconfig6 --file kdeglobals --group WM --key inactiveFrame "${bg2_rgb}" || true

  # Application Header / Toolbar / Menubar Colors
  kwriteconfig6 --file kdeglobals --group Colors:Header --key BackgroundNormal "${tbg_rgb}" || true
  kwriteconfig6 --file kdeglobals --group Colors:Header --key BackgroundAlternate "${bg2_rgb}" || true
  kwriteconfig6 --file kdeglobals --group Colors:Header --key ForegroundNormal "${p_rgb}" || true
  kwriteconfig6 --file kdeglobals --group Colors:Header --key ForegroundInactive "${muted_rgb}" || true
  kwriteconfig6 --file kdeglobals --group Colors:Header --key DecorationFocus "${p_rgb}" || true
  kwriteconfig6 --file kdeglobals --group Colors:Header --key DecorationHover "${s_rgb}" || true

  # Compatible Theme Font & Background Colors for Windows, Views, Buttons, Selections & Tooltips
  for grp in Colors:Window Colors:View Colors:Button Colors:Tooltip; do
    kwriteconfig6 --file kdeglobals --group "${grp}" --key BackgroundNormal "$( [[ "${grp}" == "Colors:Button" || "${grp}" == "Colors:Tooltip" ]] && echo "${bg2_rgb}" || echo "${bg_rgb}" )" || true
    kwriteconfig6 --file kdeglobals --group "${grp}" --key BackgroundAlternate "${bg2_rgb}" || true
    kwriteconfig6 --file kdeglobals --group "${grp}" --key ForegroundNormal "${fg_rgb}" || true
    kwriteconfig6 --file kdeglobals --group "${grp}" --key ForegroundInactive "${muted_rgb}" || true
    kwriteconfig6 --file kdeglobals --group "${grp}" --key ForegroundActive "${p_rgb}" || true
    kwriteconfig6 --file kdeglobals --group "${grp}" --key ForegroundLink "${p_rgb}" || true
    kwriteconfig6 --file kdeglobals --group "${grp}" --key DecorationFocus "${p_rgb}" || true
    kwriteconfig6 --file kdeglobals --group "${grp}" --key DecorationHover "${s_rgb}" || true
  done
  kwriteconfig6 --file kdeglobals --group Colors:Selection --key BackgroundNormal "${p_rgb}" || true
  kwriteconfig6 --file kdeglobals --group Colors:Selection --key ForegroundNormal "${bg_rgb}" || true

  # General Accent, Scheme, Icon Theme & Animated Cursor
  kwriteconfig6 --file kdeglobals --group General --key ColorScheme "${scheme}" || true
  kwriteconfig6 --file kdeglobals --group General --key AccentColor "${p_rgb}" || true
  kwriteconfig6 --file kdeglobals --group General --key accentColorFromWallpaper false || true
  kwriteconfig6 --file kdeglobals --group Icons --key Theme "${icon_pack}" || true
  kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme CyberDeck-Cursor || true
  kwriteconfig6 --file kcminputrc --group Mouse --key cursorSize 32 || true
}

recolor_konsole_scheme() {
  local bg_rgb="$1" fg_rgb="$2" p_rgb="$3" s_rgb="$4"
  local kdir="${HOME}/.local/share/konsole"
  local kfile="${kdir}/CyberDeckOS.colorscheme"
  mkdir -p "${kdir}"
  if [[ -f "${kfile}" ]]; then
    python3 - "${kfile}" "${bg_rgb}" "${fg_rgb}" "${p_rgb}" "${s_rgb}" <<'PY' 2>/dev/null || true
import re, sys
path, bg, fg, p1, p2 = sys.argv[1:6]
txt = open(path, "r", encoding="utf-8", errors="ignore").read()
def set_sec(t, sec, col):
    pat = rf"(\[{re.escape(sec)}\][^\[]*?Color=)[^\n]+"
    return re.sub(pat, rf"\g<1>{col}", t, count=1)
txt = set_sec(txt, "Background", bg)
txt = set_sec(txt, "BackgroundIntense", bg)
txt = set_sec(txt, "Foreground", fg)
txt = set_sec(txt, "ForegroundIntense", p1)
txt = set_sec(txt, "Color6", p1)
txt = set_sec(txt, "Color6Intense", p1)
txt = set_sec(txt, "Color2", p2)
txt = set_sec(txt, "Color2Intense", p2)
open(path, "w", encoding="utf-8").write(txt)
PY
  fi
}

apply_theme() {
  local theme="$1"
  local live_flag="${2:-}"
  local scheme="CyberDeckCryoCyan"
  local wp="${WP_DIR}/cyberdeck-cryo-earth.jpg"
  local cc_acc="cryo-cyan"
  local icon_pack="CyberDeck-HUD"
  local p_hex="#38ecff" s_hex="#6aff9c" d_hex="#174a66" bg_hex="#040b16" bg2_hex="#08172a"
  local fg_hex="#e8fbff" muted_hex="#7fb7cf" tbg_hex="#061326"
  local p_rgb="56,236,255" s_rgb="106,255,156" bg_rgb="4,11,22" bg2_rgb="8,23,42"
  local fg_rgb="232,251,255" muted_rgb="127,183,207" tbg_rgb="6,19,38"

  case "${theme}" in
    cryo-cyan)
      scheme="CyberDeckCryoCyan"; wp="${WP_DIR}/cyberdeck-cryo-earth.jpg"; cc_acc="cryo-cyan"; icon_pack="CyberDeck-HUD"
      p_hex="#38ecff"; s_hex="#6aff9c"; d_hex="#174a66"; bg_hex="#040b16"; bg2_hex="#08172a"; fg_hex="#e8fbff"; muted_hex="#7fb7cf"; tbg_hex="#061428"
      p_rgb="56,236,255"; s_rgb="106,255,156"; bg_rgb="4,11,22"; bg2_rgb="8,23,42"; fg_rgb="232,251,255"; muted_rgb="127,183,207"; tbg_rgb="6,20,40" ;;
    emerald-matrix)
      scheme="CyberDeckEmeraldMatrix"; wp="${WP_DIR}/cyberdeck-emerald-matrix.jpg"; cc_acc="emerald"; icon_pack="CyberDeck-HUD-Emerald"
      p_hex="#2ef2a4"; s_hex="#6aff9c"; d_hex="#0f4c36"; bg_hex="#03110c"; bg2_hex="#072218"; fg_hex="#dcffe9"; muted_hex="#6bc79c"; tbg_hex="#051c14"
      p_rgb="46,242,164"; s_rgb="106,255,156"; bg_rgb="3,17,12"; bg2_rgb="7,34,24"; fg_rgb="220,255,233"; muted_rgb="107,199,156"; tbg_rgb="5,28,20" ;;
    ultraviolet)
      scheme="CyberDeckUltraviolet"; wp="${WP_DIR}/cyberdeck-crimson-ultraviolet.jpg"; cc_acc="ultraviolet"; icon_pack="CyberDeck-HUD-Ultraviolet"
      p_hex="#c58aff"; s_hex="#ff4d79"; d_hex="#4b216e"; bg_hex="#0c0518"; bg2_hex="#190c30"; fg_hex="#f2e5ff"; muted_hex="#ad87cf"; tbg_hex="#150829"
      p_rgb="197,138,255"; s_rgb="255,77,121"; bg_rgb="12,5,24"; bg2_rgb="25,12,48"; fg_rgb="242,229,255"; muted_rgb="173,135,207"; tbg_rgb="21,8,41" ;;
    obsidian-gold)
      scheme="CyberDeckObsidianGold"; wp="${WP_DIR}/cyberdeck-obsidian-gold.jpg"; cc_acc="gold"; icon_pack="CyberDeck-HUD-Gold"
      p_hex="#f5c542"; s_hex="#ffe58f"; d_hex="#6b5114"; bg_hex="#120d04"; bg2_hex="#241a08"; fg_hex="#fff5d9"; muted_hex="#cfb176"; tbg_hex="#1e1506"
      p_rgb="245,197,66"; s_rgb="255,229,143"; bg_rgb="18,13,4"; bg2_rgb="36,26,8"; fg_rgb="255,245,217"; muted_rgb="207,177,118"; tbg_rgb="30,21,6" ;;
    cyber-crimson)
      scheme="CyberDeckCyberCrimson"; wp="${WP_DIR}/cyberdeck-cyber-crimson.jpg"; cc_acc="crimson"; icon_pack="CyberDeck-HUD-Crimson"
      p_hex="#ff2a5f"; s_hex="#ff7aa0"; d_hex="#6b1029"; bg_hex="#14040a"; bg2_hex="#280914"; fg_hex="#ffe5ec"; muted_hex="#d48399"; tbg_hex="#220710"
      p_rgb="255,42,95"; s_rgb="255,122,160"; bg_rgb="20,4,10"; bg2_rgb="40,9,20"; fg_rgb="255,229,236"; muted_rgb="212,131,153"; tbg_rgb="34,7,16" ;;
    stealth-carbon)
      scheme="CyberDeckStealthCarbon"; wp="${WP_DIR}/cyberdeck-stealth-carbon.jpg"; cc_acc="carbon"; icon_pack="CyberDeck-HUD-Carbon"
      p_hex="#94e2ff"; s_hex="#cbd5e1"; d_hex="#334155"; bg_hex="#090c12"; bg2_hex="#141a24"; fg_hex="#e8eef5"; muted_hex="#94a3b8"; tbg_hex="#101620"
      p_rgb="148,226,255"; s_rgb="203,213,225"; bg_rgb="9,12,18"; bg2_rgb="20,26,36"; fg_rgb="232,238,245"; muted_rgb="148,163,184"; tbg_rgb="16,22,32" ;;
    neon-tokyo)
      scheme="CyberDeckNeonTokyo"; wp="${WP_DIR}/cyberdeck-neon-tokyo.jpg"; cc_acc="neon-pink"; icon_pack="CyberDeck-HUD-NeonTokyo"
      p_hex="#ff3eb5"; s_hex="#38ecff"; d_hex="#6e1650"; bg_hex="#130516"; bg2_hex="#260b2c"; fg_hex="#ffe8f7"; muted_hex="#d48cbf"; tbg_hex="#210826"
      p_rgb="255,62,181"; s_rgb="56,236,255"; bg_rgb="19,5,22"; bg2_rgb="38,11,44"; fg_rgb="255,232,247"; muted_rgb="212,140,191"; tbg_rgb="33,8,38" ;;
    cobalt-horizon)
      scheme="CyberDeckCobaltHorizon"; wp="${WP_DIR}/cyberdeck-cobalt-orbital.jpg"; cc_acc="cobalt"; icon_pack="CyberDeck-HUD-Cobalt"
      p_hex="#4ea1ff"; s_hex="#38ecff"; d_hex="#163c6e"; bg_hex="#040c1a"; bg2_hex="#091a36"; fg_hex="#e5f2ff"; muted_hex="#7eaad4"; tbg_hex="#07152e"
      p_rgb="78,161,255"; s_rgb="56,236,255"; bg_rgb="4,12,26"; bg2_rgb="9,26,54"; fg_rgb="229,242,255"; muted_rgb="126,170,212"; tbg_rgb="7,21,46" ;;
    solar-amber)
      scheme="CyberDeckSolarAmber"; wp="${WP_DIR}/cyberdeck-solar-amber.jpg"; cc_acc="amber"; icon_pack="CyberDeck-HUD-Amber"
      p_hex="#ffb830"; s_hex="#ffd670"; d_hex="#6e4b0e"; bg_hex="#140c03"; bg2_hex="#291907"; fg_hex="#fff4d6"; muted_hex="#d6b072"; tbg_hex="#221405"
      p_rgb="255,184,48"; s_rgb="255,214,112"; bg_rgb="20,12,3"; bg2_rgb="41,25,7"; fg_rgb="255,244,214"; muted_rgb="214,176,114"; tbg_rgb="34,20,5" ;;
    phantom-violet)
      scheme="CyberDeckPhantomViolet"; wp="${WP_DIR}/cyberdeck-phantom-violet.jpg"; cc_acc="ultraviolet"; icon_pack="CyberDeck-HUD-Ultraviolet"
      p_hex="#b46cff"; s_hex="#38ecff"; d_hex="#431c6e"; bg_hex="#0b0518"; bg2_hex="#170b30"; fg_hex="#efe3ff"; muted_hex="#a582cc"; tbg_hex="#130829"
      p_rgb="180,108,255"; s_rgb="56,236,255"; bg_rgb="11,5,24"; bg2_rgb="23,11,48"; fg_rgb="239,227,255"; muted_rgb="165,130,204"; tbg_rgb="19,8,41" ;;
    blood-moon)
      scheme="CyberDeckBloodMoon"; wp="${WP_DIR}/cyberdeck-blood-moon.jpg"; cc_acc="crimson"; icon_pack="CyberDeck-HUD-Crimson"
      p_hex="#eb2644"; s_hex="#ff8093"; d_hex="#66101e"; bg_hex="#140307"; bg2_hex="#28070f"; fg_hex="#ffe4e8"; muted_hex="#d17f8d"; tbg_hex="#21050c"
      p_rgb="235,38,68"; s_rgb="255,128,147"; bg_rgb="20,3,7"; bg2_rgb="40,7,15"; fg_rgb="255,228,232"; muted_rgb="209,127,141"; tbg_rgb="33,5,12" ;;
    midnight-jade)
      scheme="CyberDeckMidnightJade"; wp="${WP_DIR}/cyberdeck-midnight-jade.jpg"; cc_acc="emerald"; icon_pack="CyberDeck-HUD-Emerald"
      p_hex="#22d399"; s_hex="#6aff9c"; d_hex="#0d4a36"; bg_hex="#03110d"; bg2_hex="#07221a"; fg_hex="#dcffef"; muted_hex="#6bc2a3"; tbg_hex="#051c15"
      p_rgb="34,211,153"; s_rgb="106,255,156"; bg_rgb="3,17,13"; bg2_rgb="7,34,26"; fg_rgb="220,255,239"; muted_rgb="107,194,163"; tbg_rgb="5,28,21" ;;
    deep-ocean)
      scheme="CyberDeckDeepOcean"; wp="${WP_DIR}/cyberdeck-deep-ocean.jpg"; cc_acc="cobalt"; icon_pack="CyberDeck-HUD-Cobalt"
      p_hex="#26a4ff"; s_hex="#38ecff"; d_hex="#103d66"; bg_hex="#030b16"; bg2_hex="#07192e"; fg_hex="#e3f4ff"; muted_hex="#76a8cc"; tbg_hex="#051426"
      p_rgb="38,164,255"; s_rgb="56,236,255"; bg_rgb="3,11,22"; bg2_rgb="7,25,46"; fg_rgb="227,244,255"; muted_rgb="118,168,204"; tbg_rgb="5,20,38" ;;
    orbital-sleep)
      scheme="CyberDeckCryoCyan"; wp="${WP_DIR}/cyberdeck-lockscreen-sleep.jpg"; cc_acc="cryo-cyan"; icon_pack="CyberDeck-HUD"
      p_hex="#38ecff"; s_hex="#6aff9c"; d_hex="#174a66"; bg_hex="#040b16"; bg2_hex="#08172a"; fg_hex="#e8fbff"; muted_hex="#7fb7cf"; tbg_hex="#061428"
      p_rgb="56,236,255"; s_rgb="106,255,156"; bg_rgb="4,11,22"; bg2_rgb="8,23,42"; fg_rgb="232,251,255"; muted_rgb="127,183,207"; tbg_rgb="6,20,40" ;;
    titanium-light)
      scheme="CyberDeckTitaniumLight"; wp="${WP_DIR}/cyberdeck-titanium-light.jpg"; cc_acc="titanium"; icon_pack="CyberDeck-HUD-Titanium"
      p_hex="#38bdf8"; s_hex="#2dd4bf"; d_hex="#0284c7"; bg_hex="#0d1b2a"; bg2_hex="#152a40"; fg_hex="#f0f9ff"; muted_hex="#93c5fd"; tbg_hex="#112438"
      p_rgb="56,189,248"; s_rgb="45,212,191"; bg_rgb="13,27,42"; bg2_rgb="21,42,64"; fg_rgb="240,249,255"; muted_rgb="147,197,253"; tbg_rgb="17,36,56" ;;
    arctic-frost)
      scheme="CyberDeckArcticFrost"; wp="${WP_DIR}/cyberdeck-arctic-frost.jpg"; cc_acc="titanium"; icon_pack="CyberDeck-HUD-Titanium"
      p_hex="#0ea5e9"; s_hex="#38ecff"; d_hex="#0284c7"; bg_hex="#0b1929"; bg2_hex="#122740"; fg_hex="#ecf8ff"; muted_hex="#8bc4e8"; tbg_hex="#0f2238"
      p_rgb="14,165,233"; s_rgb="56,236,255"; bg_rgb="11,25,41"; bg2_rgb="18,39,64"; fg_rgb="236,248,255"; muted_rgb="139,196,232"; tbg_rgb="15,34,56" ;;
    neon|neon-pulse)
      scheme="CyberDeckNeonTokyo"; wp="${WP_DIR}/cyberdeck-neon-pulse.jpg"; cc_acc="cryo-cyan"; icon_pack="CyberDeck-HUD-NeonTokyo"
      p_hex="#00f5ff"; s_hex="#ff2cf5"; d_hex="#184d78"; bg_hex="#050616"; bg2_hex="#0c0e2b"; fg_hex="#ecfbff"; muted_hex="#92b9e8"; tbg_hex="#080a22"
      p_rgb="0,245,255"; s_rgb="255,44,245"; bg_rgb="5,6,22"; bg2_rgb="12,14,43"; fg_rgb="236,251,255"; muted_rgb="146,185,232"; tbg_rgb="8,10,34" ;;
    cyber-neon|cyberneon)
      scheme="CyberDeckNeonTokyo"; wp="${WP_DIR}/cyberdeck-cyber-neon.jpg"; cc_acc="neon-pink"; icon_pack="CyberDeck-HUD-NeonTokyo"
      p_hex="#ff2cf5"; s_hex="#00f5ff"; d_hex="#6e1170"; bg_hex="#0d0318"; bg2_hex="#1b0730"; fg_hex="#ffe8ff"; muted_hex="#d18ce0"; tbg_hex="#160526"
      p_rgb="255,44,245"; s_rgb="0,245,255"; bg_rgb="13,3,24"; bg2_rgb="27,7,48"; fg_rgb="255,232,255"; muted_rgb="209,140,224"; tbg_rgb="22,5,38" ;;
    hacker|hacker-terminal)
      scheme="CyberDeckEmeraldMatrix"; wp="${WP_DIR}/cyberdeck-hacker-terminal.jpg"; cc_acc="emerald"; icon_pack="CyberDeck-HUD-Emerald"
      p_hex="#00ff66"; s_hex="#38ffb4"; d_hex="#094a22"; bg_hex="#020a04"; bg2_hex="#05180a"; fg_hex="#d8ffe6"; muted_hex="#5ec484"; tbg_hex="#041208"
      p_rgb="0,255,102"; s_rgb="56,255,180"; bg_rgb="2,10,4"; bg2_rgb="5,24,10"; fg_rgb="216,255,230"; muted_rgb="94,196,132"; tbg_rgb="4,18,8" ;;
    synthwave|synthwave-plasma)
      scheme="CyberDeckUltraviolet"; wp="${WP_DIR}/cyberdeck-synthwave-plasma.jpg"; cc_acc="ultraviolet"; icon_pack="CyberDeck-HUD-Ultraviolet"
      p_hex="#ff66c4"; s_hex="#ffce46"; d_hex="#631b5e"; bg_hex="#11041f"; bg2_hex="#22093d"; fg_hex="#ffebf8"; muted_hex="#d493c5"; tbg_hex="#1a0630"
      p_rgb="255,102,196"; s_rgb="255,206,70"; bg_rgb="17,4,31"; bg2_rgb="34,9,61"; fg_rgb="255,235,248"; muted_rgb="212,147,197"; tbg_rgb="26,6,48" ;;
    zeroday|zeroday-ghost)
      scheme="CyberDeckStealthCarbon"; wp="${WP_DIR}/cyberdeck-zeroday-ghost.jpg"; cc_acc="carbon"; icon_pack="CyberDeck-HUD-Carbon"
      p_hex="#a0f8ff"; s_hex="#6aff9c"; d_hex="#1b3a4b"; bg_hex="#04070d"; bg2_hex="#09111c"; fg_hex="#edfaff"; muted_hex="#7ea4b8"; tbg_hex="#070d17"
      p_rgb="160,248,255"; s_rgb="106,255,156"; bg_rgb="4,7,13"; bg2_rgb="9,17,28"; fg_rgb="237,250,255"; muted_rgb="126,164,184"; tbg_rgb="7,13,23" ;;
    *)
      echo "[ERROR] Unknown theme '${theme}'." >&2
      exit 1
      ;;
  esac

  [[ -d "/usr/share/icons/${icon_pack}" ]] || icon_pack="CyberDeck-HUD"
  [[ -f "${wp}" ]] || wp="${WP_DIR}/cyberdeck-cryo-earth.jpg"

  mkdir -p "${HOME}/.config/cyberconky" "${HOME}/.config/cyberdeck-livefx"

  # Publish Universal Live Theme State (.conf + .json) for ALL CyberDeckOS HUD Windows & Drawers!
  cat > "${THEME_STATE}" <<EOF
CYBERDECK_THEME=${theme}
COLOR_SCHEME=${scheme}
WALLPAPER=${wp}
ICONS=${icon_pack}
ACCENT=${p_rgb}
PRIMARY_HEX=${p_hex}
SECONDARY_HEX=${s_hex}
DIM_HEX=${d_hex}
BG_HEX=${bg_hex}
BG2_HEX=${bg2_hex}
FONT_HEX=${fg_hex}
MUTED_HEX=${muted_hex}
TITLE_BG_HEX=${tbg_hex}
TITLE_FG_HEX=${p_hex}
CURSOR=CyberDeck-Cursor
EOF

  cat > "${THEME_JSON}" <<EOF
{
  "theme": "${theme}",
  "scheme": "${scheme}",
  "wallpaper": "${wp}",
  "icons": "${icon_pack}",
  "primary": "${p_hex}",
  "secondary": "${s_hex}",
  "dim": "${d_hex}",
  "bg": "${bg_hex}",
  "bg2": "${bg2_hex}",
  "font": "${fg_hex}",
  "muted": "${muted_hex}",
  "title_bg": "${tbg_hex}",
  "title_fg": "${p_hex}",
  "cursor": "CyberDeck-Cursor"
}
EOF

  # 1. Recolor PlasmaStyle Taskbar, Kickoff Drawer, Task Indicators, HUD Frames & Tooltips
  recolor_plasma_style \
    "${p_hex}" "${s_hex}" "${d_hex}" "${bg_hex}" "${bg2_hex}" \
    "${p_rgb}" "${s_rgb}" "${bg_rgb}" "${bg2_rgb}" "${fg_rgb}" "${muted_rgb}" "${tbg_rgb}" "${scheme}"

  # 2. Apply KDE ColorScheme + Full Window Title Bar Colors ([WM]) + Compatible Font Colors + HUD Icon Pack
  command -v plasma-apply-colorscheme >/dev/null 2>&1 && plasma-apply-colorscheme "${scheme}" >/dev/null 2>&1 || true
  apply_kde_titlebar_and_fonts \
    "${p_rgb}" "${s_rgb}" "${bg_rgb}" "${bg2_rgb}" "${fg_rgb}" "${muted_rgb}" "${tbg_rgb}" "${scheme}" "${icon_pack}"
  recolor_konsole_scheme "${bg_rgb}" "${fg_rgb}" "${p_rgb}" "${s_rgb}"

  # Toggle Plasma desktoptheme to force IMMEDIATE repaint of Taskbars, Kickoff Drawer & HUD Borders!
  if command -v plasma-apply-desktoptheme >/dev/null 2>&1; then
    plasma-apply-desktoptheme breeze-dark >/dev/null 2>&1 || true
    plasma-apply-desktoptheme CyberDeckOS-PlasmaStyle >/dev/null 2>&1 || true
  fi
  command -v plasma-apply-cursortheme >/dev/null 2>&1 && plasma-apply-cursortheme CyberDeck-Cursor >/dev/null 2>&1 || true

  # 3. Sync Wallpaper OR Live Holographic Desktop & Lockscreen Wallpaper
  python3 - "${LIVEFX_JSON}" "${p_hex}" "${s_hex}" "${bg_hex}" <<'PY' 2>/dev/null || true
import json, pathlib, sys
p = pathlib.Path(sys.argv[1])
d = json.loads(p.read_text()) if p.exists() else {}
d["primary"], d["secondary"], d["bg"] = sys.argv[2], sys.argv[3], sys.argv[4]
p.parent.mkdir(parents=True, exist_ok=True)
p.write_text(json.dumps(d, indent=2))
PY

  if [[ "${live_flag}" == "--live" ]] && [[ -x /usr/local/bin/cyberdeck-livefx ]]; then
    /usr/local/bin/cyberdeck-livefx --apply-wallpaper >/dev/null 2>&1 || true
  elif [[ -f "${wp}" ]]; then
    command -v plasma-apply-wallpaperimage >/dev/null 2>&1 && plasma-apply-wallpaperimage "${wp}" >/dev/null 2>&1 || true
  fi

  # 4. Broadcast Live KWin Title Bar, Palette, Font & Icon Repaint over D-Bus!
  if command -v qdbus6 >/dev/null 2>&1; then
    qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
    qdbus6 org.kde.KGlobalSettings /KGlobalSettings notifyChange 0 0 >/dev/null 2>&1 || true
    qdbus6 org.kde.KGlobalSettings /KGlobalSettings notifyChange 2 0 >/dev/null 2>&1 || true
    qdbus6 org.kde.KGlobalSettings /KGlobalSettings notifyChange 4 0 >/dev/null 2>&1 || true
  elif command -v qdbus >/dev/null 2>&1; then
    qdbus org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
  fi
  command -v kbuildsycoca6 >/dev/null 2>&1 && XDG_MENU_PREFIX=plasma- kbuildsycoca6 >/dev/null 2>&1 || true

  # 5. Sync CyberConky v2.8 Right-Panel HUD Accent, Panel Fill Color & Compatible Font Color!
  python3 - "${CONKY_JSON}" "${cc_acc}" "${p_hex}" "${s_hex}" "${bg_hex}" "${fg_hex}" <<'PY' 2>/dev/null || true
import json, pathlib, sys
p = pathlib.Path(sys.argv[1])
d = json.loads(p.read_text()) if p.exists() else {}
d["accent"] = sys.argv[2]
d["clock_theme"] = sys.argv[2]
d["custom_accent"] = sys.argv[3]
d["custom_accent2"] = sys.argv[4]
d["panel_color"] = sys.argv[5]
d["font_color_preset"] = "custom"
d["font_color"] = sys.argv[6]
d["user_custom_theme"] = False
d["bg_mode"] = "transparent"
d["pinned_right"] = True
p.parent.mkdir(parents=True, exist_ok=True)
p.write_text(json.dumps(d, indent=2))
PY
  if ! pgrep -f "/opt/cyberdeck/cyberconky/cyberconky.py" >/dev/null 2>&1; then
    mkdir -p "${HOME}/.cache" 2>/dev/null || true
    if command -v setsid >/dev/null 2>&1; then
      setsid -f /usr/local/bin/cyberconky --show >/dev/null 2>&1 < /dev/null
    else
      nohup /usr/local/bin/cyberconky --show >> "${HOME}/.cache/cyberconky.log" 2>&1 < /dev/null &
    fi
  fi

  echo "[OK] Applied Unified Full-System CyberDeckOS Theme: ${theme}"
  echo "     Title Bars & Taskbar : Recolored (${tbg_hex} / ${p_hex} / ${s_hex})"
  echo "     Compatible Font Color: ${fg_hex} (Muted: ${muted_hex})"
  echo "     HUD Icons & Logo     : ${icon_pack}"
  echo "     Color Scheme         : ${scheme} (RGB ${p_rgb})"
  echo "     Wallpaper / LiveFX   : $( [[ "${live_flag}" == "--live" ]] && echo 'Live Holographic QML' || basename "${wp}" )"
  echo "     All Built-In HUD Apps: Live-Synced (CyberConky, Anonymous, Explorer, Control Center, Browser, Radio, AI)"
}

if [[ $# -ge 1 ]]; then
  apply_theme "$1" "${2:-}"
  exit 0
fi

echo "=========================================================================="
echo "  CYBERDECK OS v5.0 // UNIFIED 21-THEME FULL-SYSTEM NEON & HACKER HUD ENGINE"
echo "  (Recolors Title Bars, Taskbars, Drawers, Fonts, Icons, Logos & All Apps!)"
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
echo "  17) neon-pulse       (NEON Electric Cyan & Magenta)"
echo "  18) cyber-neon       (CyberNEON Hyper-Magenta & Cyan)"
echo "  19) hacker-terminal  (Hacker Matrix Neon Green)"
echo "  20) synthwave-plasma (Synthwave Neon Pink & Gold)"
echo "  21) zeroday-ghost    (Zero-Day Ghost Stealth Ice)"
echo "=========================================================================="
read -rp "Select theme [1-21]: " choice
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
  17) apply_theme "neon-pulse" "${lf}" ;;
  18) apply_theme "cyber-neon" "${lf}" ;;
  19) apply_theme "hacker-terminal" "${lf}" ;;
  20) apply_theme "synthwave-plasma" "${lf}" ;;
  21) apply_theme "zeroday-ghost" "${lf}" ;;
  *) echo "Cancelled." ;;
esac
