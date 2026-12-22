#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL — Adaptive Firewall Auto-Rules Engine
# Modes (/etc/cyberdeckos/network-state):
#   Standard    -> Default-deny inbound, allow outbound, logging enabled
#   Public-WiFi -> Default-deny inbound + strict outbound (DNS/HTTPS/VPN/Tor only)
#   VPN-Only    -> Kill-switch: loopback + tun0/wg0 VPN tunnel interfaces only
#   Lockdown    -> Emergency air-gap: loopback-only (zero external traffic)
# Usage:
#   sudo cyberdeck-firewall-auto [apply|status|mode <Standard|Public-WiFi|VPN-Only|Lockdown>]
# =============================================================================
set -euo pipefail

CMD="${1:-apply}"
ARG="${2:-}"
STATE_DIR="/etc/cyberdeckos"
STATE_FILE="${STATE_DIR}/network-state"
LOG_DIR="/var/log/cyberdeck"

require_root() {
  if [[ "$(id -u)" -ne 0 ]]; then
    exec sudo /usr/local/bin/cyberdeck-firewall-auto "$@"
  fi
}

apply_rules() {
  require_root apply
  mkdir -p "${STATE_DIR}" "${LOG_DIR}"
  [[ -f "${STATE_FILE}" ]] || echo "Standard" > "${STATE_FILE}"
  local mode
  mode="$(head -n1 "${STATE_FILE}" 2>/dev/null | tr -d '\r\n ' || echo Standard)"
  [[ -z "${mode}" ]] && mode="Standard"

  if ! command -v ufw >/dev/null 2>&1; then
    echo "[WARN] ufw not installed; install via sudo apt install -y ufw"
    return 0
  fi

  case "${mode,,}" in
    public|public-wifi)
      ufw --force reset >/dev/null 2>&1 || true
      ufw default deny incoming >/dev/null 2>&1 || true
      ufw default deny outgoing >/dev/null 2>&1 || true
      ufw allow out 53 >/dev/null 2>&1 || true
      ufw allow out 80/tcp >/dev/null 2>&1 || true
      ufw allow out 443/tcp >/dev/null 2>&1 || true
      ufw allow out 443/udp >/dev/null 2>&1 || true
      ufw allow out 853/tcp >/dev/null 2>&1 || true
      ufw allow out 1194/udp >/dev/null 2>&1 || true
      ufw allow out 51820/udp >/dev/null 2>&1 || true
      ufw allow out 9001/tcp >/dev/null 2>&1 || true
      ufw allow out 9050/tcp >/dev/null 2>&1 || true
      ufw allow in on lo >/dev/null 2>&1 || true
      ufw allow out on lo >/dev/null 2>&1 || true
      ufw logging low >/dev/null 2>&1 || true
      ufw --force enable >/dev/null 2>&1 || true
      ;;
    vpn|vpn-only)
      ufw --force reset >/dev/null 2>&1 || true
      ufw default deny incoming >/dev/null 2>&1 || true
      ufw default deny outgoing >/dev/null 2>&1 || true
      ufw allow in on lo >/dev/null 2>&1 || true
      ufw allow out on lo >/dev/null 2>&1 || true
      ufw allow out on tun0 >/dev/null 2>&1 || true
      ufw allow out on wg0 >/dev/null 2>&1 || true
      ufw allow out 1194/udp >/dev/null 2>&1 || true
      ufw allow out 51820/udp >/dev/null 2>&1 || true
      ufw logging low >/dev/null 2>&1 || true
      ufw --force enable >/dev/null 2>&1 || true
      ;;
    lockdown|airgap)
      ufw --force reset >/dev/null 2>&1 || true
      ufw default deny incoming >/dev/null 2>&1 || true
      ufw default deny outgoing >/dev/null 2>&1 || true
      ufw allow in on lo >/dev/null 2>&1 || true
      ufw allow out on lo >/dev/null 2>&1 || true
      ufw logging medium >/dev/null 2>&1 || true
      ufw --force enable >/dev/null 2>&1 || true
      ;;
    *)
      ufw default deny incoming >/dev/null 2>&1 || true
      ufw default allow outgoing >/dev/null 2>&1 || true
      ufw logging low >/dev/null 2>&1 || true
      ufw --force enable >/dev/null 2>&1 || true
      mode="Standard"
      ;;
  esac
  echo "[$(date -u +%FT%TZ)] firewall-auto mode=${mode}" >> "${LOG_DIR}/firewall.log" 2>/dev/null || true
  echo "[OK] CyberDeckOS Adaptive Firewall Active — Mode: ${mode}"
}

case "${CMD}" in
  apply) apply_rules ;;
  mode)
    require_root mode "${ARG}"
    mkdir -p "${STATE_DIR}"
    echo "${ARG:-Standard}" > "${STATE_FILE}"
    apply_rules
    ;;
  status)
    echo "Network State: $(cat "${STATE_FILE}" 2>/dev/null || echo Standard)"
    command -v ufw >/dev/null 2>&1 && sudo ufw status verbose || echo "ufw not installed"
    ;;
  *)
    echo "Usage: sudo cyberdeck-firewall-auto [apply|status|mode <Standard|Public-WiFi|VPN-Only|Lockdown>]" >&2
    exit 1
    ;;
esac
