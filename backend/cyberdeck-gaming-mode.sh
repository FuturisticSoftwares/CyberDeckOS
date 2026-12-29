#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL — Toggleable Gaming Mode & Handheld Engine
# Runs underneath your existing Holographic HUD without modifying any UI pixel!
# Commands:
#   sudo cyberdeck-gaming-mode on         # Activate high-FPS low-latency mode
#   sudo cyberdeck-gaming-mode off        # Restore balanced desktop mode
#   sudo cyberdeck-gaming-mode handheld   # Steam Deck / ROG Ally tuned mode
#   cyberdeck-gaming-mode status          # Print live status JSON / summary
# =============================================================================
set -euo pipefail

ACTION="${1:-status}"
STATE_DIR="/run/cyberdeck-modes"
STATE_JSON="${STATE_DIR}/gaming.json"
SUSP_LIST="${STATE_DIR}/suspended-services.list"
LOG_DIR="/var/log/cyberdeck"

require_root() {
  if [[ "$(id -u)" -ne 0 ]]; then
    exec sudo /usr/local/bin/cyberdeck-gaming-mode "$@"
  fi
}

set_cpu_governor() {
  local gov="$1"
  if command -v cpupower >/dev/null 2>&1; then
    cpupower frequency-set -g "${gov}" >/dev/null 2>&1 || true
  fi
  for f in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do
    [[ -w "${f}" ]] && echo "${gov}" > "${f}" 2>/dev/null || true
  done
  local epp="balance_performance"
  [[ "${gov}" == "performance" ]] && epp="performance"
  for f in /sys/devices/system/cpu/cpu*/cpufreq/energy_performance_preference; do
    [[ -w "${f}" ]] && echo "${epp}" > "${f}" 2>/dev/null || true
  done
}

set_gpu_profile() {
  local mode="$1" # high | auto
  # AMD Radeon DPM performance level
  for card in /sys/class/drm/card*/device/power_dpm_force_performance_level; do
    [[ -w "${card}" ]] && echo "${mode}" > "${card}" 2>/dev/null || true
  done
  # NVIDIA PowerMizer boost (if nvidia-smi present)
  if command -v nvidia-smi >/dev/null 2>&1; then
    if [[ "${mode}" == "high" ]]; then
      nvidia-smi -pm 1 >/dev/null 2>&1 || true
    fi
  fi
}

set_pipewire_quantum() {
  local q="$1" # 128 for ~2.6ms low-latency gaming, 0 for auto
  local user_name="${SUDO_USER:-whitehat}"
  local uid_num
  uid_num="$(id -u "${user_name}" 2>/dev/null || echo 1000)"
  if command -v pw-metadata >/dev/null 2>&1; then
    su - "${user_name}" -c "XDG_RUNTIME_DIR=/run/user/${uid_num} pw-metadata -n settings 0 clock.force-quantum ${q}" >/dev/null 2>&1 || true
  fi
}

set_io_schedulers() {
  for dev in /sys/block/nvme* /sys/block/sd* /sys/block/vd*; do
    [[ -f "${dev}/queue/scheduler" ]] || continue
    local rot="1"
    [[ -f "${dev}/queue/rotational" ]] && rot="$(cat "${dev}/queue/rotational" 2>/dev/null || echo 1)"
    if [[ "${rot}" == "0" ]]; then
      if grep -qw "none" "${dev}/queue/scheduler"; then
        echo "none" > "${dev}/queue/scheduler" 2>/dev/null || true
      elif grep -qw "mq-deadline" "${dev}/queue/scheduler"; then
        echo "mq-deadline" > "${dev}/queue/scheduler" 2>/dev/null || true
      fi
    else
      grep -qw "bfq" "${dev}/queue/scheduler" && echo "bfq" > "${dev}/queue/scheduler" 2>/dev/null || true
    fi
  done
}

write_state() {
  local active="$1" profile="$2" gov="$3"
  mkdir -p "${STATE_DIR}" "${LOG_DIR}"
  chmod 0755 "${STATE_DIR}"
  local hp_n mm_n gm_s
  hp_n="$(sysctl -n vm.nr_hugepages 2>/dev/null | head -n1 | tr -cd '0-9' || true)"; hp_n="${hp_n:-0}"
  mm_n="$(sysctl -n vm.max_map_count 2>/dev/null | head -n1 | tr -cd '0-9' || true)"; mm_n="${mm_n:-65530}"
  gm_s="$(systemctl is-active gamemoded 2>/dev/null || true)"
  gm_s="$(printf '%s' "${gm_s:-standby}" | head -n1 | tr -d '\r\n"')"
  [[ -z "${gm_s}" ]] && gm_s="standby"
  cat > "${STATE_JSON}" <<EOF
{
  "active": ${active},
  "profile": "${profile}",
  "governor": "${gov}",
  "hugepages": ${hp_n},
  "max_map_count": ${mm_n},
  "gamemoded": "${gm_s}",
  "updated_utc": "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
}
EOF
  chmod 0644 "${STATE_JSON}"
  echo "[$(date -u +%FT%TZ)] gaming-mode=${active} profile=${profile} gov=${gov}" >> "${LOG_DIR}/modes.log" 2>/dev/null || true
}

gaming_on() {
  local profile="${1:-desktop-max}"
  require_root "${ACTION}"
  mkdir -p "${STATE_DIR}" "${LOG_DIR}"
  local steam_detected="false"
  if pgrep -x "steam" >/dev/null 2>&1 || pgrep -f "steamwebhelper" >/dev/null 2>&1; then
    steam_detected="true"
    if [[ -r /usr/lib/cyberdeckos/gaming-profiles/steam.conf ]]; then
      # shellcheck disable=SC1091
      source /usr/lib/cyberdeckos/gaming-profiles/steam.conf
      [[ "${profile}" == "desktop-max" ]] && profile="steam-optimized"
    fi
  fi
  echo "========================================================================"
  echo "  CYBERDECK OS // ACTIVATING GAMING MODE (${profile^^} | STEAM=${steam_detected})"
  echo "========================================================================"

  local gov="performance"
  [[ "${profile}" == "handheld" ]] && gov="schedutil"
  set_cpu_governor "${gov}"
  set_gpu_profile "high"
  set_io_schedulers

  # Suspend non-essential background services (remember only those actually running!)
  : > "${SUSP_LIST}"
  for svc in bluetooth.service cups.service cups-browsed.service avahi-daemon.service ModemManager.service; do
    if systemctl is-active --quiet "${svc}" 2>/dev/null; then
      echo "${svc}" >> "${SUSP_LIST}"
      systemctl stop "${svc}" >/dev/null 2>&1 || true
    fi
  done

  # Gaming Memory, Smart Hugepages (only on >=8GB RAM so 4GB VMs never starve Steam/CEF!) & Low-Latency Network Sysctl
  local total_kb hp_val=0
  total_kb="$(awk '/MemTotal/{print $2; exit}' /proc/meminfo 2>/dev/null || echo 4000000)"
  if [[ "${total_kb}" -ge 7500000 ]]; then
    hp_val=128
  fi
  sysctl -q -w vm.swappiness=10 2>/dev/null || true
  sysctl -q -w vm.max_map_count=2147483642 2>/dev/null || true
  sysctl -q -w vm.nr_hugepages="${hp_val}" 2>/dev/null || true
  sysctl -q -w net.core.netdev_max_backlog=5000 2>/dev/null || true
  sysctl -q -w net.ipv4.tcp_fastopen=3 2>/dev/null || true
  [[ -w /sys/kernel/mm/transparent_hugepage/enabled ]] && echo "madvise" > /sys/kernel/mm/transparent_hugepage/enabled 2>/dev/null || true

  # Activate GameMode daemon & Low-Latency PipeWire (128 samples ~2.6ms)
  systemctl start gamemoded >/dev/null 2>&1 || true
  set_pipewire_quantum 128

  write_state "true" "${profile}" "${gov}"
  echo "[OK] Gaming Mode ACTIVE! CPU=${gov}, GPU=HIGH, Hugepages=${hp_val}, PipeWire=128q, GameMode=ON"
}

gaming_off() {
  require_root off
  echo "========================================================================"
  echo "  CYBERDECK OS // RESTORING BALANCED DESKTOP MODE"
  echo "========================================================================"

  local gov="schedutil"
  grep -qw "schedutil" /sys/devices/system/cpu/cpu0/cpufreq/scaling_available_governors 2>/dev/null || gov="powersave"
  set_cpu_governor "${gov}"
  set_gpu_profile "auto"
  sysctl -q -w vm.nr_hugepages=0 2>/dev/null || true
  sysctl -q -w vm.swappiness=20 2>/dev/null || true
  set_pipewire_quantum 0

  if [[ -f "${SUSP_LIST}" ]]; then
    while IFS= read -r svc; do
      [[ -n "${svc}" ]] && systemctl start "${svc}" >/dev/null 2>&1 || true
    done < "${SUSP_LIST}"
    rm -f "${SUSP_LIST}"
  fi

  write_state "false" "balanced" "${gov}"
  echo "[OK] Gaming Mode OFF — restored balanced governor (${gov}), PipeWire auto, and background services."
}

case "${ACTION}" in
  on)       gaming_on "desktop-max" ;;
  handheld) gaming_on "handheld" ;;
  off)      gaming_off ;;
  status)
    if [[ -f "${STATE_JSON}" ]]; then
      cat "${STATE_JSON}"
    else
      echo '{"active": false, "profile": "balanced", "governor": "auto"}'
    fi
    ;;
  *)
    echo "Usage: cyberdeck-gaming-mode [on|off|handheld|status]" >&2
    exit 1
    ;;
esac
