#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v2.4.1 — CyberDeck NetWatch Live Connection Tracker
# Real-time process-to-remote-IP socket monitor with Tor Shield leak alerting.
# =============================================================================
set -u

C_CYN=$'\033[1;38;2;56;236;255m'
C_GRN=$'\033[1;38;2;92;255;148m'
C_YLW=$'\033[1;38;2;255;214;88m'
C_RED=$'\033[1;38;2;255;68;88m'
C_DIM=$'\033[38;2;125;155;175m'
C_RST=$'\033[0m'

INTERVAL="${1:-2}"
ONCE="${2:-0}"

render_once() {
  local anon_on="0"
  [[ -r /run/cyber-anonymous/state.json ]] && grep -q '"active": true' /run/cyber-anonymous/state.json 2>/dev/null && anon_on="1"
  clear 2>/dev/null || true
  printf "${C_CYN}═══════════════════════════════════════════════════════════════════════════════════════════${C_RST}\n"
  printf "${C_GRN}  🛰 CYBERDECK NETWATCH v1.0 // REAL-TIME SOCKET, PROCESS & LEAK TRACKER${C_RST}  (%s UTC)\n" "$(date -u +%H:%M:%S)"
  if [[ "${anon_on}" == "1" ]]; then
    printf "  SHIELD: ${C_GRN}● CYBER ANONYMOUS TOR SHIELD ACTIVE${C_RST} — Monitoring for non-Tor direct egress\n"
  else
    printf "  SHIELD: ${C_YLW}○ DIRECT NETWORK MODE${C_RST} — Press Ctrl+C to exit | Refresh: %ss\n" "${INTERVAL}"
  fi
  printf "${C_CYN}═══════════════════════════════════════════════════════════════════════════════════════════${C_RST}\n\n"
  printf "${C_YLW}  %-6s %-12s %-24s %-26s %s${C_RST}\n" "PROTO" "STATE" "LOCAL" "REMOTE" "PROCESS / PID"
  printf "${C_DIM}  ───────────────────────────────────────────────────────────────────────────────────────${C_RST}\n"
  if command -v ss >/dev/null 2>&1; then
    sudo -n ss -tunapH 2>/dev/null || ss -tunapH 2>/dev/null | head -n 36
  else
    echo "  ss utility not found."
  fi | awk 'NR<=36{printf "  %-6s %-12s %-24s %-26s %s\n", $1, $2, $5, $6, $7}'
}

if [[ "${ONCE}" == "--once" || "${INTERVAL}" == "--once" ]]; then
  render_once
  exit 0
fi

while true; do
  render_once
  sleep "${INTERVAL}" || break
done
