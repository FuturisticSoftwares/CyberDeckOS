#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL — Safe Boot MAC Address Privacy Randomizer
# Automatically randomizes physical Wi-Fi/Ethernet MAC addresses on bare metal
# while safely skipping VirtualBox/VMware/KVM virtual NAT adapters!
# =============================================================================
set -euo pipefail

VIRT="$(systemd-detect-virt 2>/dev/null || echo none)"
if [[ "${VIRT}" != "none" ]]; then
  exit 0
fi

IFACE="${IFACE:-${1:-}}"
if [[ -z "${IFACE}" ]]; then
  IFACE="$(ip -o link show | awk -F': ' '/wl|enp|eth/{print $2; exit}' || true)"
fi
[[ -z "${IFACE}" || "${IFACE}" == "lo" ]] && exit 0

# Generate valid locally-administered unicast MAC (x2:xx:xx:xx:xx:xx)
RAND_MAC="$(python3 -c 'import secrets; b=bytearray(secrets.token_bytes(6)); b[0]=(b[0]&0xFE)|0x02; print(":".join(f"{x:02x}" for x in b))' 2>/dev/null || true)"
[[ -z "${RAND_MAC}" ]] && exit 0

ip link set dev "${IFACE}" down 2>/dev/null || true
ip link set dev "${IFACE}" address "${RAND_MAC}" 2>/dev/null || true
ip link set dev "${IFACE}" up 2>/dev/null || true
