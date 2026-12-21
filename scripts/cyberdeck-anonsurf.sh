#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL — Anonsurf Privacy & Transparent Tor Router
# Parrot/Kodachi-inspired Tor + DNS anonymization utility (ToS-safe local tool)
# Usage: anonsurf [start|stop|status|changeid]
# =============================================================================
set -euo pipefail

TOR_UID="$(id -u debian-tor 2>/dev/null || echo 108)"
TRANS_PORT=9040
DNS_PORT=5353
NON_TOR="127.0.0.0/8 10.0.0.0/8 172.16.0.0/12 192.168.0.0/16"

ensure_torrc() {
  if ! grep -q "CyberDeckOS Anonsurf" /etc/tor/torrc 2>/dev/null; then
    sudo tee -a /etc/tor/torrc >/dev/null <<EOF

# CyberDeckOS Anonsurf Transparent Proxy Config
VirtualAddrNetworkIPv4 10.192.0.0/10
AutomapHostsOnResolve 1
TransPort 127.0.0.1:${TRANS_PORT}
DNSPort 127.0.0.1:${DNS_PORT}
EOF
  fi
}

do_start() {
  echo "[ANONSURF] Configuring transparent Tor + DNS privacy shield..."
  ensure_torrc
  sudo systemctl restart tor@default 2>/dev/null || sudo systemctl restart tor 2>/dev/null || true
  sleep 2
  sudo iptables -t nat -F OUTPUT
  sudo iptables -t nat -A OUTPUT -m owner --uid-owner "${TOR_UID}" -j RETURN
  sudo iptables -t nat -A OUTPUT -p udp --dport 53 -j REDIRECT --to-ports "${DNS_PORT}"
  for net in ${NON_TOR}; do
    sudo iptables -t nat -A OUTPUT -d "${net}" -j RETURN
  done
  sudo iptables -t nat -A OUTPUT -p tcp --syn -j REDIRECT --to-ports "${TRANS_PORT}"
  echo "[OK] Anonsurf ACTIVE! Traffic routed through Tor network."
  do_status
}

do_stop() {
  echo "[ANONSURF] Restoring direct networking..."
  sudo iptables -t nat -F OUTPUT
  echo "[OK] Anonsurf STOPPED. Normal network routing restored."
}

do_changeid() {
  echo "[ANONSURF] Requesting fresh Tor exit circuit..."
  sudo systemctl reload tor@default 2>/dev/null || sudo systemctl reload tor 2>/dev/null || true
  sleep 2
  do_status
}

do_status() {
  echo "============================================================"
  echo "  CYBERDECK OS // ANONSURF PRIVACY & TOR ROUTER STATUS"
  echo "============================================================"
  if sudo iptables -t nat -L OUTPUT -n 2>/dev/null | grep -q "${TRANS_PORT}"; then
    echo "  STATUS : ACTIVE (TOR TRANSPARENT PROXY ON)"
  else
    echo "  STATUS : STANDBY (DIRECT NETWORK)"
  fi
  TOR_ST="$(systemctl is-active tor@default 2>/dev/null || systemctl is-active tor 2>/dev/null || echo inactive)"
  echo "  TOR    : ${TOR_ST}"
  echo "  IP     : $(curl -s --max-time 6 https://api.ipify.org 2>/dev/null || echo 'offline / resolving')"
  echo "============================================================"
}

case "${1:-menu}" in
  start)    do_start ;;
  stop)     do_stop ;;
  changeid) do_changeid ;;
  status)   do_status ;;
  *)
    do_status
    echo "  1) Start Anonsurf (Route through Tor)"
    echo "  2) Stop Anonsurf  (Restore Direct Network)"
    echo "  3) Change Identity (New Tor Exit Node)"
    echo "  4) Check Status"
    read -rp "Select [1-4]: " ch
    case "${ch}" in
      1) do_start ;;
      2) do_stop ;;
      3) do_changeid ;;
      4) do_status ;;
      *) echo "Cancelled." ;;
    esac
    ;;
esac
