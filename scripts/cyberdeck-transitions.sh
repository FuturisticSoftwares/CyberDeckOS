#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v3.0.0 (NEON APEX) — AndroidOS-Style Application
# Transition Animation & Ultra-Responsive Cursor / HUD Compositor Controller
# Binary : /usr/local/bin/cyberdeck-transitions
# Usage  : cyberdeck-transitions [status | set <preset> | cursor-fast | cursor-normal]
# Presets:
#   android-smooth   — Material Scale & Glide (0.45x smooth AndroidOS motion)
#   android-snappy   — AndroidOS Developer 0.5x Ultra-Snappy Scale (0.22x, VM-safe!)
#   android-zoom     — AndroidOS Zoom + Magic Lamp Minimize (0.55x)
#   hud-cyber-glide  — CyberDeckOS Holographic 3D Glide & Slide (0.35x)
#   vm-turbo         — VirtualBox Ultra-Fast Scale (0.12x, blur off, 0-lag)
#   zero-instant     — Instant 0ms Pro Speed (0.00x)
# =============================================================================
set -euo pipefail

STATE_FILE="${HOME}/.config/cyberdeck-transitions.conf"
mkdir -p "${HOME}/.config"

apply_kwin_live() {
  if command -v qdbus6 >/dev/null 2>&1; then
    qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
    qdbus6 org.kde.KGlobalSettings /KGlobalSettings notifyChange 0 0 >/dev/null 2>&1 || true
  elif command -v qdbus >/dev/null 2>&1; then
    qdbus org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
  fi
}

set_kwin_plugin() {
  local key="$1" val="$2"
  command -v kwriteconfig6 >/dev/null 2>&1 || return 0
  kwriteconfig6 --file kwinrc --group Plugins --key "${key}" "${val}" 2>/dev/null || true
}

apply_cursor_tuning() {
  local mode="${1:-fast}"
  command -v kwriteconfig6 >/dev/null 2>&1 || return 0
  if [[ "${mode}" == "fast" ]]; then
    kwriteconfig6 --file kcminputrc --group Mouse --key XLbInptAccelProfileFlat false 2>/dev/null || true
    kwriteconfig6 --file kcminputrc --group Mouse --key XLbInptPointerAcceleration 0.40 2>/dev/null || true
    kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme CyberDeck-Cursor 2>/dev/null || true
    kwriteconfig6 --file kcminputrc --group Mouse --key cursorSize 32 2>/dev/null || true
    kwriteconfig6 --file kwinrc --group Compositing --key LatencyPolicy Low 2>/dev/null || true
    kwriteconfig6 --file kwinrc --group Compositing --key MaxFPS 60 2>/dev/null || true
    apply_kwin_live
    echo "[OK] Hyper-Responsive Cursor & Low-Latency Pointer Profile ACTIVE (accel=+0.40, LatencyPolicy=Low)!"
  else
    kwriteconfig6 --file kcminputrc --group Mouse --key XLbInptPointerAcceleration 0.0 2>/dev/null || true
    apply_kwin_live
    echo "[OK] Standard Pointer Acceleration restored (0.0)."
  fi
}

apply_preset() {
  local preset="${1:-android-snappy}"
  local dur="0.22"
  local label="AndroidOS Developer 0.5x Snappy Scale"

  # Reset conflicting window open/close/minimize effects first
  for eff in scaleEnabled glideEnabled kwin4_effect_fadeEnabled magiclampEnabled kwin4_effect_squashEnabled slideEnabled slidingpopupsEnabled sheetEnabled wobblywindowsEnabled; do
    set_kwin_plugin "${eff}" false
  done

  case "${preset}" in
    android-smooth)
      dur="0.45"; label="AndroidOS Material Scale & Glide (0.45x Smooth)"
      set_kwin_plugin scaleEnabled true
      set_kwin_plugin slideEnabled true
      set_kwin_plugin slidingpopupsEnabled true
      set_kwin_plugin kwin4_effect_squashEnabled true
      ;;
    android-snappy)
      dur="0.22"; label="AndroidOS Developer 0.5x Ultra-Snappy Scale (0.22x)"
      set_kwin_plugin scaleEnabled true
      set_kwin_plugin slideEnabled true
      set_kwin_plugin kwin4_effect_squashEnabled true
      ;;
    android-zoom)
      dur="0.55"; label="AndroidOS Zoom & Magic Lamp Minimize (0.55x)"
      set_kwin_plugin scaleEnabled true
      set_kwin_plugin magiclampEnabled true
      set_kwin_plugin slideEnabled true
      set_kwin_plugin slidingpopupsEnabled true
      ;;
    hud-cyber-glide)
      dur="0.35"; label="CyberDeckOS Holographic 3D Glide & Sheet (0.35x)"
      set_kwin_plugin glideEnabled true
      set_kwin_plugin slideEnabled true
      set_kwin_plugin sheetEnabled true
      set_kwin_plugin slidingpopupsEnabled true
      ;;
    vm-turbo)
      dur="0.12"; label="VirtualBox Hyper-Turbo Scale (0.12x Zero-Lag)"
      set_kwin_plugin scaleEnabled true
      set_kwin_plugin blurEnabled false
      set_kwin_plugin contrastEnabled false
      set_kwin_plugin kwin4_effect_translucencyEnabled false
      ;;
    zero-instant)
      dur="0"; label="Instant 0ms Pro Speed (Zero Animation Delay)"
      ;;
    *)
      echo "[ERROR] Unknown transition preset '${preset}'. Choose: android-smooth | android-snappy | android-zoom | hud-cyber-glide | vm-turbo | zero-instant" >&2
      exit 1
      ;;
  esac

  if command -v kwriteconfig6 >/dev/null 2>&1; then
    kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor "${dur}" 2>/dev/null || true
    kwriteconfig6 --file kwinrc --group Compositing --key LatencyPolicy Low 2>/dev/null || true
    kwriteconfig6 --file kwinrc --group Effect-scale --key Duration 180 2>/dev/null || true
    kwriteconfig6 --file kwinrc --group Effect-scale --key InScale 0.88 2>/dev/null || true
    kwriteconfig6 --file kwinrc --group Effect-scale --key OutScale 0.90 2>/dev/null || true
    kwriteconfig6 --file kwinrc --group Effect-glide --key Duration 200 2>/dev/null || true
  fi

  printf 'PRESET=%s\nLABEL=%s\nDURATION=%s\n' "${preset}" "${label}" "${dur}" > "${STATE_FILE}"
  apply_kwin_live
  echo "[OK] Applied Application Transition Animation: ${label} (factor=${dur}) — KWin reloaded live!"
}

CMD="${1:-status}"
shift || true
case "${CMD}" in
  set)           apply_preset "${1:-android-snappy}" ;;
  cursor-fast)   apply_cursor_tuning fast ;;
  cursor-normal) apply_cursor_tuning normal ;;
  status|*)
    if [[ -f "${STATE_FILE}" ]]; then
      cat "${STATE_FILE}"
    else
      echo "PRESET=android-snappy"
      echo "LABEL=AndroidOS Developer 0.5x Ultra-Snappy Scale (0.22x)"
      echo "DURATION=0.22"
    fi
    ;;
esac
