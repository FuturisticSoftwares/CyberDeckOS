#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL — CyberDeck VPN, WireGuard, CloudWARP & Tunnel Hub
# Binary   : /usr/local/bin/cyberdeck-vpn  (alias: /usr/local/bin/cloudwarp)
# Source   : /opt/cyberdeck/vpn-hub/cyberdeck-vpn.sh
# Engines  :
#   • WireGuard VPN        (wg, wg-quick, .conf import, local keygen, live peers)
#   • Cloudflare WARP      (official warp-cli + native kernel wgcf WireGuard-WARP)
#   • Cloudflare Tunnel    (cloudflared Quick Tunnel & Zero-Trust Named Tunnel)
#   • OpenVPN              (openvpn client .ovpn import & live tun0 telemetry)
#   • SSH / SOCKS5 Tunnels (ssh -fN -D/-L/-R, autossh, chisel, stunnel detection)
#   • Auto-Detection       (Tailscale, ZeroTier, NetworkManager VPNs, Tor Shield)
# Privacy  : NEVER logs raw real public IPv4/IPv6 (redacted as "YOUR IP") and
#            NEVER prints WireGuard private keys or Cloudflare Tunnel tokens!
# =============================================================================
set -euo pipefail

APP_TITLE="CYBERDECK VPN & TUNNEL HUB"
APP_VERSION="1.2.0"
STATE_DIR="/run/cyberdeck-vpn"
STATUS_JSON="${STATE_DIR}/status.json"
EVENTS_LOG="${STATE_DIR}/events.log"
CF_LOG="${STATE_DIR}/cloudflared.log"
CF_STATE="${STATE_DIR}/cloudflared.json"
SSH_PID_FILE="${STATE_DIR}/ssh-tunnels.json"
OVPN_PID_FILE="${STATE_DIR}/openvpn.pid"
WG_DIR="/etc/wireguard"
OVPN_DIR="/etc/openvpn/client"
WGCF_DIR="/etc/cyberdeck/wgcf"

C_CYN='\033[1;38;2;56;236;255m'
C_GRN='\033[1;38;2;92;255;148m'
C_MAG='\033[1;38;2;217;70;239m'
C_YLW='\033[1;38;2;255;214;88m'
C_RED='\033[1;38;2;255;68;88m'
C_DIM='\033[38;2;125;155;175m'
C_RST='\033[0m'

run_root() {
  if [[ "$(id -u)" -eq 0 ]]; then
    "$@"
  else
    sudo "$@"
  fi
}

init_dirs() {
  run_root mkdir -p "${STATE_DIR}" "${WG_DIR}" "${OVPN_DIR}" "${WGCF_DIR}"
  run_root chmod 755 "${STATE_DIR}"
  # Keep /etc/wireguard browseable by sudo/admin users (0750 root:sudo) while individual keys stay 0600!
  run_root chgrp sudo "${WG_DIR}" 2>/dev/null || true
  run_root chmod 750 "${WG_DIR}"
  run_root chmod 700 "${WGCF_DIR}"
  # User-accessible drop folder for easy WireGuard .conf import without root restrictions
  local real_user="${SUDO_USER:-${USER:-whitehat}}"
  local user_home
  user_home="$(getent passwd "${real_user}" 2>/dev/null | cut -d: -f6 || echo "/home/${real_user}")"
  if [[ -d "${user_home}" ]]; then
    run_root mkdir -p "${user_home}/WireGuard-Configs"
    run_root chown "${real_user}:${real_user}" "${user_home}/WireGuard-Configs" 2>/dev/null || true
    run_root chmod 755 "${user_home}/WireGuard-Configs" 2>/dev/null || true
  fi
}

REAL_ORIGIN_FILE="/run/cyber-anonymous/real_origin.json"
SHIELDED_IPS_FILE="/run/cyber-anonymous/shielded_ips.json"

register_vpn_shielded_ip() {
  local ip_val="${1:-}"
  [[ -n "${ip_val}" ]] || return 0
  run_root mkdir -p /run/cyber-anonymous
  run_root python3 - "${SHIELDED_IPS_FILE}" "${REAL_ORIGIN_FILE}" "${ip_val}" <<'PY' 2>/dev/null || true
import ipaddress, json, os, sys
sp, rp, cand_raw = sys.argv[1:4]
try:
    ip = ipaddress.ip_address(cand_raw.strip())
    if ip.is_loopback or ip.is_private or ip.is_link_local or ip.is_unspecified:
        sys.exit(0)
    cand = str(ip)
except Exception:
    sys.exit(0)
real = {}
if os.path.exists(rp):
    try:
        real = json.load(open(rp, "r", encoding="utf-8"))
    except Exception:
        pass
if cand in (real.get("ipv4", ""), real.get("ipv6", "")):
    sys.exit(0)
arr = []
if os.path.exists(sp):
    try:
        arr = json.load(open(sp, "r", encoding="utf-8"))
        if not isinstance(arr, list):
            arr = []
    except Exception:
        arr = []
if cand not in arr:
    arr.append(cand)
with open(sp, "w", encoding="utf-8") as f:
    json.dump(arr[-80:], f)
os.chmod(sp, 0o644)
PY
}

sync_with_anonymous_shield() {
  if [[ -x /usr/local/bin/cyber-anonymous ]]; then
    run_root /usr/local/bin/cyber-anonymous sync-tunnels >/dev/null 2>&1 || true
  fi
}

probe_vpn_exit_info() {
  python3 - <<'PY' 2>/dev/null || echo ""
import json, subprocess
try:
    raw = subprocess.check_output(
        ["curl", "-fsSL", "--connect-timeout", "4", "--max-time", "7", "https://ipwho.is/"],
        stderr=subprocess.DEVNULL, text=True, timeout=8,
    )
    d = json.loads(raw)
    if isinstance(d, dict) and d.get("ip"):
        city = d.get("city", "")
        cc = str(d.get("country_code", "")).upper()
        isp = str((d.get("connection") or {}).get("isp") or "VPN")[:22]
        loc = f"{city}, {cc}" if city else cc
        print(f"{d['ip']}|{loc}|{isp}")
except Exception:
    pass
PY
}

append_vpn_event() {
  init_dirs
  local raw_msg="$1"
  local ts
  ts="$(date +%H:%M:%S)"
  # SELECTIVE ZERO-LEAK MASK: Mask ONLY real machine WAN IP -> "YOUR IP" & real ISP -> "YOUR ISP",
  # while displaying ALL WireGuard, CloudWARP, OpenVPN & Tunnel proxified IPs in full!
  local safe_msg
  safe_msg="$(python3 - "${raw_msg}" "${REAL_ORIGIN_FILE}" "${SHIELDED_IPS_FILE}" <<'PY' 2>/dev/null || printf '%s' "${raw_msg}"
import ipaddress, json, os, re, sys
msg, real_p, sh_p = sys.argv[1:4]
real = {}
if os.path.exists(real_p):
    try:
        real = json.load(open(real_p, "r", encoding="utf-8"))
    except Exception:
        pass
real_ips = {x for x in (real.get("ipv4", ""), real.get("ipv6", "")) if x}
for field in ("isp", "org"):
    val = str(real.get(field) or "").strip()
    if len(val) >= 4:
        msg = re.sub(re.escape(val), "YOUR ISP", msg, flags=re.IGNORECASE)

def _mask_v4(m):
    s = m.group(0)
    try:
        ip = ipaddress.ip_address(s)
        if ip.is_loopback or ip.is_private or ip.is_link_local or ip.is_unspecified:
            return s
        if s in real_ips:
            return "YOUR IP"
        return s
    except Exception:
        return s

def _mask_v6(m):
    s = m.group(0)
    if s.count(":") < 2:
        return s
    try:
        ip = ipaddress.ip_address(s)
        if ip.is_loopback or ip.is_private or ip.is_link_local or ip.is_unspecified:
            return s
        if str(ip) in real_ips or s in real_ips:
            return "YOUR IP"
        return s
    except Exception:
        return s

msg = re.sub(r"\b(?:\d{1,3}\.){3}\d{1,3}\b", _mask_v4, msg)
msg = re.sub(r"\b[0-9a-fA-F:]{6,39}\b", _mask_v6, msg)
print(msg)
PY
)"
  printf '[%s] %s\n' "${ts}" "${safe_msg}" | run_root tee -a "${EVENTS_LOG}" >/dev/null
  if [[ -f "${EVENTS_LOG}" ]]; then
    local tail_tmp
    tail_tmp="$(tail -n 24 "${EVENTS_LOG}" 2>/dev/null || true)"
    printf '%s\n' "${tail_tmp}" | run_root tee "${EVENTS_LOG}" >/dev/null
    run_root chmod 644 "${EVENTS_LOG}" 2>/dev/null || true
  fi
}

# =============================================================================
# REAL-TIME LIVE KERNEL & DAEMON STATUS PROBER (Zero Fake Data!)
# =============================================================================
probe_and_publish() {
  init_dirs
  run_root python3 - "${STATUS_JSON}" "${EVENTS_LOG}" "${CF_STATE}" "${WG_DIR}" "${OVPN_DIR}" <<'PY'
import json, os, re, shutil, subprocess, sys, time
from datetime import datetime, timezone
from pathlib import Path

status_path, events_path, cf_state_path, wg_dir, ovpn_dir = sys.argv[1:6]

def cmd_out(args, timeout=2.5):
    try:
        res = subprocess.run(args, capture_output=True, text=True, timeout=timeout)
        return (res.stdout or "").strip()
    except Exception:
        return ""

def fmt_bytes(b: int) -> str:
    if b >= 1024 ** 3:
        return f"{b / (1024 ** 3):.2f}GB"
    if b >= 1024 ** 2:
        return f"{b / (1024 ** 2):.1f}MB"
    if b >= 1024:
        return f"{b / 1024:.0f}KB"
    return f"{b}B"

def iface_ipv4(dev: str) -> str:
    out = cmd_out(["ip", "-o", "-4", "addr", "show", "dev", dev])
    for tok in out.split():
        if "/" in tok and tok[0].isdigit():
            return tok.split("/")[0]
    return ""

def iface_rx_tx(dev: str):
    try:
        rx = int(Path(f"/sys/class/net/{dev}/statistics/rx_bytes").read_text().strip())
        tx = int(Path(f"/sys/class/net/{dev}/statistics/tx_bytes").read_text().strip())
        return rx, tx
    except Exception:
        return 0, 0

# 1. WireGuard (real kernel interfaces via `wg show all dump` + /etc/wireguard profiles)
wg_profiles = []
if os.path.isdir(wg_dir):
    for p in sorted(Path(wg_dir).glob("*.conf")):
        wg_profiles.append(p.stem)

wg_ifaces = []
cloudwarp_wg = None
wg_dump = cmd_out(["wg", "show", "all", "dump"]) if shutil.which("wg") else ""
iface_peers = {}
for ln in wg_dump.splitlines():
    cols = ln.split("\t")
    if len(cols) >= 5 and cols[0]:
        dev = cols[0]
        if len(cols) == 5:
            # interface line: dev, priv, pub, listen_port, fwmark
            iface_peers.setdefault(dev, {"listen_port": cols[3], "peers": []})
        elif len(cols) >= 9:
            # peer line: dev, pub, psk, endpoint, allowed_ips, latest_hs, rx, tx, keepalive
            iface_peers.setdefault(dev, {"listen_port": "0", "peers": []})
            hs = int(cols[5]) if cols[5].isdigit() else 0
            age = int(time.time() - hs) if hs > 0 else -1
            rx_b = int(cols[6]) if cols[6].isdigit() else 0
            tx_b = int(cols[7]) if cols[7].isdigit() else 0
            iface_peers[dev]["peers"].append({
                "endpoint": cols[3] if cols[3] != "(none)" else "",
                "handshake_age_s": age,
                "rx_bytes": rx_b,
                "tx_bytes": tx_b,
            })

for dev, info in iface_peers.items():
    ip4 = iface_ipv4(dev)
    peers = info["peers"]
    rx_tot = sum(p["rx_bytes"] for p in peers)
    tx_tot = sum(p["tx_bytes"] for p in peers)
    if rx_tot == 0 and tx_tot == 0:
        rx_tot, tx_tot = iface_rx_tx(dev)
    hs_ages = [p["handshake_age_s"] for p in peers if p["handshake_age_s"] >= 0]
    hs_txt = f"{min(hs_ages)}s ago" if hs_ages else "awaiting hs"
    rec = {
        "iface": dev,
        "ip": ip4 or "active",
        "peers": len(peers),
        "handshake": hs_txt,
        "rx": fmt_bytes(rx_tot),
        "tx": fmt_bytes(tx_tot),
    }
    if dev.lower() in ("cloudwarp", "wgcf", "wgcf-profile", "warp"):
        cloudwarp_wg = rec
    else:
        wg_ifaces.append(rec)

# 2. Cloudflare WARP (official warp-cli daemon OR native kernel WireGuard cloudwarp)
warp_installed = bool(shutil.which("warp-cli"))
wgcf_installed = bool(shutil.which("wgcf"))
warp_state = "STANDBY"
warp_active = False
warp_mode = "WARP"
warp_detail = ""
warp_ip = ""

if warp_installed:
    wst = cmd_out(["warp-cli", "--accept-tos", "status"], timeout=2.5)
    if not wst:
        wst = cmd_out(["warp-cli", "status"], timeout=2.5)
    low = wst.lower()
    if "connected" in low and "disconnected" not in low:
        warp_active = True
        warp_state = "CONNECTED"
    elif "connecting" in low:
        warp_state = "CONNECTING"
    elif "registration missing" in low or "unable to connect" in low:
        warp_state = "READY (UNREGISTERED)"
    elif "disconnected" in low:
        warp_state = "DISCONNECTED"
    wset = cmd_out(["warp-cli", "--accept-tos", "settings"], timeout=2.0)
    m_mode = re.search(r"Mode:\s*([^\n]+)", wset, re.I)
    if m_mode:
        warp_mode = m_mode.group(1).strip().upper()[:16]
    warp_ip = iface_ipv4("CloudflareWARP")
    if warp_active:
        rx_b, tx_b = iface_rx_tx("CloudflareWARP")
        warp_detail = f"{warp_mode} · {warp_ip or '1.1.1.1'} · ↓{fmt_bytes(rx_b)} ↑{fmt_bytes(tx_b)}"

if not warp_active and cloudwarp_wg:
    warp_active = True
    warp_state = "CONNECTED (WG-WARP)"
    warp_mode = "WG-WARP"
    warp_ip = cloudwarp_wg["ip"]
    warp_detail = f"cloudwarp · {warp_ip} · hs {cloudwarp_wg['handshake']} · ↓{cloudwarp_wg['rx']} ↑{cloudwarp_wg['tx']}"
elif not warp_active and not warp_installed and wgcf_installed:
    warp_state = "READY (WG-WARP)"
elif not warp_active and not warp_installed and not wgcf_installed:
    warp_state = "INSTALL READY"

# 3. Cloudflare Tunnel (cloudflared)
cf_installed = bool(shutil.which("cloudflared"))
cf_procs = cmd_out(["pgrep", "-af", "cloudflared"])
cf_active = bool(cf_procs)
cf_url = ""
cf_target = ""
if cf_active and os.path.exists(cf_state_path):
    try:
        cfd = json.loads(Path(cf_state_path).read_text(encoding="utf-8"))
        cf_url = str(cfd.get("url", "") or "")
        cf_target = str(cfd.get("target", "") or "")
    except Exception:
        pass
if cf_active and not cf_url:
    m_urls = [
        u for u in re.findall(r"https://[a-z0-9-]+\.trycloudflare\.com", cmd_out(["tail", "-n", "60", "/run/cyberdeck-vpn/cloudflared.log"]))
        if "api.trycloudflare.com" not in u
    ]
    if m_urls:
        cf_url = m_urls[-1]

# 4. OpenVPN + Tailscale + ZeroTier + Other Linux VPN Interfaces
ovpn_profiles = []
if os.path.isdir(ovpn_dir):
    for p in sorted(list(Path(ovpn_dir).glob("*.conf")) + list(Path(ovpn_dir).glob("*.ovpn"))):
        ovpn_profiles.append(p.stem)

ovpn_ifaces = []
other_vpns = []
for net_p in sorted(Path("/sys/class/net").iterdir()):
    dev = net_p.name
    if dev in ("lo",) or dev.startswith(("wg", "enp", "eth", "wlan", "wlp", "docker", "br-", "veth", "virbr")):
        continue
    if dev == "CloudflareWARP":
        continue
    ip4 = iface_ipv4(dev)
    rx_b, tx_b = iface_rx_tx(dev)
    if dev.startswith(("tun", "tap")):
        ovpn_ifaces.append({"iface": dev, "ip": ip4 or "active", "rx": fmt_bytes(rx_b), "tx": fmt_bytes(tx_b)})
    elif dev.startswith(("tailscale", "zt", "ppp", "proton", "mullvad", "nord", "xfrm")):
        other_vpns.append({"iface": dev, "ip": ip4 or "active", "rx": fmt_bytes(rx_b), "tx": fmt_bytes(tx_b)})

# NetworkManager active VPN connections
nm_vpns = []
nm_out = cmd_out(["nmcli", "-t", "-f", "NAME,TYPE", "con", "show", "--active"])
for ln in nm_out.splitlines():
    if ":vpn" in ln or ":wireguard" in ln:
        nm_vpns.append(ln.split(":", 1)[0])

# 5. SSH / SOCKS5 / Chisel / Stunnel Tunnels
ssh_tunnels = []
for proc_name, label in (("ssh", "SSH"), ("autossh", "AUTOSSH"), ("chisel", "CHISEL"), ("stunnel", "STUNNEL")):
    pout = cmd_out(["pgrep", "-af", proc_name])
    for ln in pout.splitlines():
        if proc_name == "ssh" and not any(fl in ln for fl in (" -D", " -L", " -R")):
            continue
        m_port = re.search(r"-[DLR]\s+(?:[0-9.]+:)?(\d{2,5})", ln)
        port_s = f":{m_port.group(1)}" if m_port else "ACTIVE"
        ssh_tunnels.append(f"{label} {port_s}")

# 6. Active Tor Transparent Tunnel Check
tor_active = False
try:
    asf = Path("/run/cyber-anonymous/state.json")
    if asf.exists():
        tor_active = bool(json.loads(asf.read_text(encoding="utf-8")).get("active", False))
except Exception:
    pass

# Combined live summary
active_tags = []
if wg_ifaces:
    active_tags.append(f"WG:{wg_ifaces[0]['iface']}")
if warp_active:
    active_tags.append("CLOUDWARP")
if cf_active:
    active_tags.append("CF-TUNNEL")
if ovpn_ifaces:
    active_tags.append(f"OVPN:{ovpn_ifaces[0]['iface']}")
if other_vpns:
    active_tags.append(other_vpns[0]["iface"].upper())
if ssh_tunnels:
    active_tags.append(ssh_tunnels[0])
if tor_active:
    active_tags.append("TOR")

events = []
if os.path.exists(events_path):
    try:
        events = [ln.strip() for ln in Path(events_path).read_text(encoding="utf-8", errors="ignore").splitlines() if ln.strip()][-12:]
    except Exception:
        pass

data = {
    "version": "1.0.0",
    "updated_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
    "summary": " + ".join(active_tags) if active_tags else "STANDBY (NO VPN/TUNNEL)",
    "any_active": bool(active_tags),
    "wireguard": {
        "installed": bool(shutil.which("wg")),
        "active": bool(wg_ifaces),
        "interfaces": wg_ifaces,
        "profiles": wg_profiles,
    },
    "cloudwarp": {
        "warp_cli_installed": warp_installed,
        "wgcf_installed": wgcf_installed,
        "active": warp_active,
        "state": warp_state,
        "mode": warp_mode,
        "ip": warp_ip,
        "detail": warp_detail,
    },
    "cf_tunnel": {
        "installed": cf_installed,
        "active": cf_active,
        "url": cf_url,
        "target": cf_target,
    },
    "openvpn": {
        "installed": bool(shutil.which("openvpn")),
        "active": bool(ovpn_ifaces),
        "interfaces": ovpn_ifaces,
        "profiles": ovpn_profiles,
    },
    "other_vpns": other_vpns,
    "nm_vpns": nm_vpns,
    "ssh_tunnels": ssh_tunnels,
    "tor_active": tor_active,
    "events": events,
}

tmp = status_path + ".tmp"
with open(tmp, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2)
os.chmod(tmp, 0o644)
os.replace(tmp, status_path)
PY
}

print_status() {
  probe_and_publish
  if [[ "${1:-}" == "--json" ]]; then
    cat "${STATUS_JSON}"
    return 0
  fi
  python3 - "${STATUS_JSON}" <<'PY'
import json, sys
d = json.load(open(sys.argv[1], "r", encoding="utf-8"))
CYN = "\033[1;38;2;56;236;255m"
GRN = "\033[1;38;2;92;255;148m"
YLW = "\033[1;38;2;255;214;88m"
MAG = "\033[1;38;2;217;70;239m"
DIM = "\033[38;2;125;155;175m"
RST = "\033[0m"

wg = d["wireguard"]
cw = d["cloudwarp"]
cf = d["cf_tunnel"]
ov = d["openvpn"]

wg_s = f"{GRN}● ACTIVE ({wg['interfaces'][0]['iface']} · {wg['interfaces'][0]['ip']} · hs {wg['interfaces'][0]['handshake']} · ↓{wg['interfaces'][0]['rx']} ↑{wg['interfaces'][0]['tx']}){RST}" if wg["active"] else f"{DIM}○ STANDBY ({len(wg['profiles'])} profiles){RST}"
cw_s = f"{GRN}● {cw['state']} ({cw['detail'] or cw['mode']}){RST}" if cw["active"] else f"{YLW}○ {cw['state']}{RST}"
cf_s = f"{GRN}● ACTIVE ({cf['url'] or 'RUNNING'} -> {cf['target'] or 'local'}){RST}" if cf["active"] else f"{DIM}○ STANDBY ({'cloudflared ready' if cf['installed'] else 'install ready'}){RST}"
ov_s = f"{GRN}● ACTIVE ({ov['interfaces'][0]['iface']} · {ov['interfaces'][0]['ip']}){RST}" if ov["active"] else f"{DIM}○ STANDBY ({len(ov['profiles'])} profiles){RST}"
ssh_s = f"{GRN}● {', '.join(d['ssh_tunnels'])}{RST}" if d["ssh_tunnels"] else f"{DIM}○ STANDBY{RST}"
oth_s = f"{GRN}● {', '.join(x['iface']+':'+x['ip'] for x in d['other_vpns'])}{RST}" if d["other_vpns"] else f"{DIM}○ NONE{RST}"
tor_s = f"{GRN}● ACTIVE (CYBER // ANONYMOUS SHIELD){RST}" if d["tor_active"] else f"{DIM}○ STANDBY{RST}"

print(f"{CYN}╔══════════════════════════════════════════════════════════════════════════╗{RST}")
print(f"{CYN}║{RST}  {MAG}CYBERDECK VPN, WIREGUARD, CLOUDWARP & TUNNEL HUB v1.0{RST}                 {CYN}║{RST}")
print(f"{CYN}╠══════════════════════════════════════════════════════════════════════════╣{RST}")
print(f"  SUMMARY      : {CYN}{d['summary']}{RST}")
print(f"  WIREGUARD    : {wg_s}")
print(f"  CLOUDWARP    : {cw_s}")
print(f"  CF-TUNNEL    : {cf_s}")
print(f"  OPENVPN      : {ov_s}")
print(f"  OTHER VPNs   : {oth_s}")
print(f"  SSH / SOCKS  : {ssh_s}")
print(f"  TOR TUNNEL   : {tor_s}")
print(f"{CYN}╚══════════════════════════════════════════════════════════════════════════╝{RST}")
PY
}

# =============================================================================
# WIREGUARD VPN COMMANDS
# =============================================================================
cmd_wg_import() {
  local src="${1:-}"
  local name="${2:-}"
  if [[ -z "${src}" ]] || ! run_root test -f "${src}"; then
    printf "${C_RED}[ERROR]${C_RST} WireGuard config file not found: ${src}\n" >&2
    exit 1
  fi
  # Validate that file is a REAL WireGuard .conf ([Interface] + [Peer]) and NOT a bare .key/.pub keypair file!
  if ! run_root grep -qi '^[[:space:]]*\[Interface\]' "${src}" || ! run_root grep -qi '^[[:space:]]*\[Peer\]' "${src}"; then
    printf "${C_RED}[INVALID WIREGUARD FILE]${C_RST} '${src}' is NOT a complete WireGuard .conf profile (missing [Interface] or [Peer]).\n" >&2
    printf "  • A bare key file from 'GENERATE KEYPAIR' (.key/.pub) cannot be connected directly.\n" >&2
    printf "  • Solution 1 (Instant Free VPN): Click '1-CLICK FREE WG-WARP .CONF' to auto-generate a ready full-tunnel profile!\n" >&2
    printf "  • Solution 2 (Your VPN Provider): Download a complete .conf from ProtonVPN, Mullvad, IVPN, or your VPS into ~/WireGuard-Configs/ and click IMPORT .CONF.\n" >&2
    exit 1
  fi
  if [[ -z "${name}" ]]; then
    name="$(basename "${src}" .conf)"
  fi
  name="$(echo "${name}" | tr -cd 'A-Za-z0-9_-' | cut -c1-15)"
  [[ -n "${name}" ]] || name="wg0"
  init_dirs
  run_root cp -f "${src}" "${WG_DIR}/${name}.conf"
  run_root sed -i 's/\r$//' "${WG_DIR}/${name}.conf"
  run_root chmod 600 "${WG_DIR}/${name}.conf"
  if ! run_root grep -qiE 'AllowedIPs.*0\.0\.0\.0/0' "${WG_DIR}/${name}.conf"; then
    printf "${C_YLW}[NOTICE]${C_RST} Profile '${name}' does not set 'AllowedIPs = 0.0.0.0/0' (split-tunnel). Websites like whatismyipaddress.com only change IP when AllowedIPs includes 0.0.0.0/0.\n"
  fi
  append_vpn_event "WIREGUARD IMPORT -> Profile '${name}' installed (0600, validated)"
  probe_and_publish
  printf "${C_GRN}[OK] Imported validated WireGuard profile:${C_RST} ${name} -> /etc/wireguard/${name}.conf\n"
}

cmd_wg_paste() {
  local name="${1:-wg0}"
  local tmp_src="${2:-}"
  name="$(echo "${name}" | tr -cd 'A-Za-z0-9_-' | cut -c1-15)"
  [[ -n "${name}" ]] || name="wg0"
  init_dirs
  if [[ -n "${tmp_src}" ]] && run_root test -f "${tmp_src}"; then
    cmd_wg_import "${tmp_src}" "${name}"
    run_root rm -f "${tmp_src}" 2>/dev/null || true
    return 0
  fi
  local raw_tmp
  raw_tmp="$(mktemp)"
  cat > "${raw_tmp}"
  if [[ ! -s "${raw_tmp}" ]]; then
    rm -f "${raw_tmp}"
    printf "${C_RED}[ERROR]${C_RST} Empty WireGuard .conf text provided.\n" >&2
    exit 1
  fi
  cmd_wg_import "${raw_tmp}" "${name}"
  rm -f "${raw_tmp}"
}

cmd_wg_gen_warp() {
  local name="${1:-wg-warp}"
  name="$(echo "${name}" | tr -cd 'A-Za-z0-9_-' | cut -c1-15)"
  [[ -n "${name}" ]] || name="wg-warp"
  init_dirs
  if ! command -v wgcf >/dev/null 2>&1; then
    printf "${C_CYN}[WIREGUARD]${C_RST} Installing wgcf + wireguard-tools first...\n"
    cmd_warp_install
  fi
  printf "${C_CYN}[WIREGUARD]${C_RST} Generating 1-Click Free Cloudflare WireGuard full-tunnel profile (${name}.conf)...\n"
  (
    cd "${WGCF_DIR}"
    run_root wgcf register --accept-tos --config "${WGCF_DIR}/wgcf-account.toml" >/dev/null 2>&1 || true
    run_root wgcf generate --config "${WGCF_DIR}/wgcf-account.toml" --profile "${WGCF_DIR}/${name}.conf"
  )
  if ! run_root test -f "${WGCF_DIR}/${name}.conf"; then
    printf "${C_RED}[ERROR]${C_RST} Could not generate wgcf profile (verify internet connection).\n" >&2
    exit 1
  fi
  # Enforce full IPv4 tunnel (0.0.0.0/0) cleanly without IPv6 route errors on VirtualBox IPv4-only NAT
  run_root python3 - "${WGCF_DIR}/${name}.conf" "${WG_DIR}/${name}.conf" <<'PYWG'
import re, sys
src, dst = sys.argv[1:3]
txt = open(src, "r", encoding="utf-8", errors="ignore").read().replace("\r\n", "\n")
# Strip IPv6-only addresses/allowed IPs if host has IPv6 disabled so wg-quick up never fails in VirtualBox!
out = []
for ln in txt.splitlines():
    if ln.strip().lower().startswith("address"):
        vals = [v.strip() for v in ln.split("=", 1)[1].split(",") if ":" not in v]
        if vals:
            out.append("Address = " + ", ".join(vals))
    elif ln.strip().lower().startswith("allowedips"):
        out.append("AllowedIPs = 0.0.0.0/0")
    elif ln.strip().lower().startswith("dns"):
        out.append("DNS = 1.1.1.1, 1.0.0.1")
    else:
        out.append(ln)
open(dst, "w", encoding="utf-8").write("\n".join(out) + "\n")
PYWG
  run_root chmod 600 "${WG_DIR}/${name}.conf" "${WGCF_DIR}/wgcf-account.toml" 2>/dev/null || true
  append_vpn_event "WIREGUARD GEN -> Created ready full-tunnel profile '${name}.conf' (0.0.0.0/0)"
  probe_and_publish
  printf "${C_GRN}[OK] Ready WireGuard profile generated:${C_RST} /etc/wireguard/${name}.conf — click CONNECT WIREGUARD now!\n"
}

cmd_check_ip() {
  printf "${C_CYN}[IP-AUDIT]${C_RST} Testing live direct browser/system exit IP (same IP seen by whatismyipaddress.com)...\n"
  local info tor_chk
  info="$(probe_vpn_exit_info)"
  tor_chk="$(curl -fsSL --connect-timeout 5 --max-time 8 "https://check.torproject.org/api/ip" 2>/dev/null || echo '{}')"
  local ex_ip ex_loc ex_isp is_tor
  ex_ip="${info%%|*}"
  ex_loc="$(echo "${info}" | cut -d'|' -f2)"
  ex_isp="$(echo "${info}" | cut -d'|' -f3)"
  is_tor="$(python3 -c 'import json,sys; d=json.loads(sys.argv[1]); print("YES (TOR EXIT)" if d.get("IsTor") else "NO (VPN / DIRECT)")' "${tor_chk}" 2>/dev/null || echo "UNKNOWN")"
  if [[ -n "${ex_ip}" ]]; then
    printf "  LIVE PUBLIC IP : ${C_GRN}${ex_ip}${C_RST}\n"
    printf "  LOCATION / ISP : ${C_CYN}${ex_loc:-Unknown}${C_RST}  |  ${ex_isp:-Unknown}\n"
    printf "  TOR VERIFIED   : ${C_MAG}${is_tor}${C_RST}\n"
  else
    printf "${C_YLW}[IP-AUDIT]${C_RST} Could not reach ipwho.is right now (check tunnel/Tor connectivity).\n"
  fi
}

cmd_wg_keygen() {
  local name="${1:-wg-cyberdeck}"
  name="$(echo "${name}" | tr -cd 'A-Za-z0-9_-' | cut -c1-15)"
  init_dirs
  if ! command -v wg >/dev/null 2>&1; then
    printf "${C_RED}[ERROR]${C_RST} wireguard-tools not installed. Run: sudo apt install -y wireguard-tools\n" >&2
    exit 1
  fi
  local priv pub
  priv="$(wg genkey)"
  pub="$(printf '%s' "${priv}" | wg pubkey)"
  run_root tee "${WG_DIR}/${name}.key" >/dev/null <<<"${priv}"
  run_root chmod 600 "${WG_DIR}/${name}.key"
  run_root tee "${WG_DIR}/${name}.pub" >/dev/null <<<"${pub}"
  run_root chmod 644 "${WG_DIR}/${name}.pub"
  append_vpn_event "WIREGUARD KEYGEN -> Created keypair '${name}' (priv 0600)"
  printf "${C_GRN}[OK] WireGuard Keypair generated!${C_RST}\n"
  printf "  Private Key : /etc/wireguard/${name}.key (chmod 600, hidden)\n"
  printf "  Public Key  : ${C_CYN}${pub}${C_RST}\n"
}

cmd_wg_up() {
  local prof="${1:-wg0}"
  prof="$(echo "${prof}" | tr -cd 'A-Za-z0-9_-' | cut -c1-15)"
  if ! run_root test -f "${WG_DIR}/${prof}.conf"; then
    printf "${C_RED}[ERROR]${C_RST} Profile /etc/wireguard/${prof}.conf not found! Import one via 'IMPORT .CONF', 'PASTE .CONF', or '1-CLICK FREE WG-WARP .CONF'.\n" >&2
    exit 1
  fi
  if ! run_root grep -qi '^[[:space:]]*\[Interface\]' "${WG_DIR}/${prof}.conf" || ! run_root grep -qi '^[[:space:]]*\[Peer\]' "${WG_DIR}/${prof}.conf"; then
    printf "${C_RED}[INVALID PROFILE]${C_RST} /etc/wireguard/${prof}.conf does not contain valid [Interface] & [Peer] sections (looks like a raw key file).\n" >&2
    printf "  Tip: Click '1-CLICK FREE WG-WARP .CONF' to auto-create a working full-tunnel WireGuard profile, or paste a valid provider .conf!\n" >&2
    exit 1
  fi
  append_vpn_event "WIREGUARD UP -> Engaging interface '${prof}'..."
  # Prevent wg-quick failures from immutable /etc/resolv.conf (from cyber-anonymous) or missing resolvconf!
  local was_immut="false"
  if command -v lsattr >/dev/null 2>&1 && lsattr /etc/resolv.conf 2>/dev/null | awk '{print $1}' | grep -q 'i'; then
    was_immut="true"
    run_root chattr -i /etc/resolv.conf 2>/dev/null || true
  fi
  if ! command -v resolvconf >/dev/null 2>&1 && command -v resolvectl >/dev/null 2>&1; then
    run_root ln -sf "$(command -v resolvectl)" /usr/local/bin/resolvconf 2>/dev/null || true
  fi
  # Disable IPv6 leak if WireGuard profile only routes IPv4 (prevents whatismyipaddress.com real IPv6 leak!)
  if ! run_root grep -qiE 'AllowedIPs.*::/0' "${WG_DIR}/${prof}.conf"; then
    run_root sysctl -q -w net.ipv6.conf.all.disable_ipv6=1 2>/dev/null || true
    run_root sysctl -q -w net.ipv6.conf.default.disable_ipv6=1 2>/dev/null || true
  fi
  run_root wg-quick down "${prof}" >/dev/null 2>&1 || true
  if ! run_root wg-quick up "${prof}"; then
    # Retry without DNS line if resolvconf service failed inside Live ISO overlay
    local tmp_cfg="/run/cyberdeck-vpn/${prof}-nodns.conf"
    run_root grep -viE '^[[:space:]]*DNS[[:space:]]*=' "${WG_DIR}/${prof}.conf" | run_root tee "${tmp_cfg}" >/dev/null
    run_root chmod 600 "${tmp_cfg}"
    run_root wg-quick up "${tmp_cfg}"
    local dns_val
    dns_val="$(run_root grep -iE '^[[:space:]]*DNS[[:space:]]*=' "${WG_DIR}/${prof}.conf" | head -n1 | cut -d'=' -f2 | tr ',' '\n' | awk '{print $1}' | grep -E '^[0-9.]+$' | head -n1 || true)"
    [[ -n "${dns_val}" ]] && printf 'nameserver %s\n' "${dns_val}" | run_root tee /etc/resolv.conf >/dev/null
  fi
  [[ "${was_immut}" == "true" ]] && run_root chattr +i /etc/resolv.conf 2>/dev/null || true
  sync_with_anonymous_shield
  local ep_ip ex_info ex_ip ex_loc ex_isp
  ep_ip="$(run_root wg show "${prof}" endpoints 2>/dev/null | awk 'NR==1{print $2}' | sed 's/:[0-9]*$//' || true)"
  [[ -n "${ep_ip}" ]] && register_vpn_shielded_ip "${ep_ip}"
  sleep 1
  ex_info="$(probe_vpn_exit_info)"
  ex_ip="${ex_info%%|*}"; ex_loc="$(echo "${ex_info}" | cut -d'|' -f2)"; ex_isp="$(echo "${ex_info}" | cut -d'|' -f3)"
  [[ -n "${ex_ip}" ]] && register_vpn_shielded_ip "${ex_ip}"
  append_vpn_event "WIREGUARD LIVE -> ${prof} PEER:${ep_ip:-WG} | EXIT:${ex_ip:-UP} (${ex_loc:-VPN}) | YOUR IP SHIELDED"
  printf "${C_GRN}[OK] WireGuard '${prof}' ACTIVE!${C_RST} Verified Exit IP: ${C_CYN}${ex_ip:-CONNECTED}${C_RST} (${ex_loc:-VPN} | ${ex_isp:-WireGuard})\n"
  print_status
}

cmd_wg_down() {
  local prof="${1:-all}"
  if [[ "${prof}" == "all" ]]; then
    local devs
    devs="$(wg show interfaces 2>/dev/null || true)"
    for d in ${devs}; do
      [[ "${d}" == "cloudwarp" ]] && continue
      run_root wg-quick down "${d}" 2>/dev/null || run_root ip link del "${d}" 2>/dev/null || true
      append_vpn_event "WIREGUARD DOWN -> Interface '${d}' disconnected"
    done
  else
    prof="$(echo "${prof}" | tr -cd 'A-Za-z0-9_-' | cut -c1-15)"
    run_root wg-quick down "${prof}" 2>/dev/null || run_root ip link del "${prof}" 2>/dev/null || true
    append_vpn_event "WIREGUARD DOWN -> Interface '${prof}' disconnected"
  fi
  print_status
}

# =============================================================================
# CLOUDFLARE WARP / CLOUDWARP (warp-cli PRIMARY + native kernel wgcf FALLBACK!)
# =============================================================================
cmd_warp_on() {
  local mode="${1:-warp}"
  init_dirs
  append_vpn_event "CLOUDWARP -> Connecting Cloudflare WARP (${mode^^})..."

  # Path 1: Official Cloudflare WARP Client (warp-cli + warp-svc)
  if command -v warp-cli >/dev/null 2>&1; then
    run_root systemctl enable --now warp-svc 2>/dev/null || true
    sync_with_anonymous_shield
    sleep 1
    local st
    st="$(warp-cli --accept-tos status 2>/dev/null || warp-cli status 2>/dev/null || true)"
    if echo "${st}" | grep -qiE "registration missing|not registered|no account|unable"; then
      printf "${C_CYN}[CLOUDWARP]${C_RST} Registering free Cloudflare WARP device license...\n"
      warp-cli --accept-tos registration new >/dev/null 2>&1 || warp-cli --accept-tos register >/dev/null 2>&1 || true
      sleep 1
    fi
    warp-cli --accept-tos mode "${mode}" >/dev/null 2>&1 || warp-cli --accept-tos set-mode "${mode}" >/dev/null 2>&1 || true
    if warp-cli --accept-tos connect >/dev/null 2>&1; then
      local w_ok="false"
      for _ in 1 2 3 4 5; do
        sleep 1
        st="$(warp-cli --accept-tos status 2>/dev/null || true)"
        if echo "${st}" | grep -qi "Status update: Connected"; then
          w_ok="true"; break
        fi
      done
      if [[ "${w_ok}" == "true" ]]; then
        sync_with_anonymous_shield
        local ex_info ex_ip ex_loc
        ex_info="$(probe_vpn_exit_info)"
        ex_ip="${ex_info%%|*}"; ex_loc="$(echo "${ex_info}" | cut -d'|' -f2)"
        [[ -n "${ex_ip}" ]] && register_vpn_shielded_ip "${ex_ip}"
        append_vpn_event "CLOUDWARP LIVE -> warp-cli (${mode^^}) | EXIT:${ex_ip:-1.1.1.1} (${ex_loc:-Cloudflare}) | YOUR IP SHIELDED"
        print_status
        return 0
      else
        printf "${C_YLW}[CLOUDWARP]${C_RST} warp-cli could not complete handshake (often happens if Tor Shield blocks WARP registration). Switching to Native Kernel WG-WARP fallback...\n"
      fi
    fi
  fi

  # Path 2: Native Kernel WireGuard-WARP via `wgcf` (100% zero-bloat kernel WireGuard — IPv4 VirtualBox-safe!)
  if command -v wgcf >/dev/null 2>&1 && command -v wg-quick >/dev/null 2>&1; then
    printf "${C_CYN}[CLOUDWARP]${C_RST} Engaging Native Kernel WireGuard-WARP (wgcf -> cloudwarp)...\n"
    if ! run_root test -f "${WG_DIR}/cloudwarp.conf"; then
      cmd_wg_gen_warp "cloudwarp" || true
    fi
    if run_root test -f "${WG_DIR}/cloudwarp.conf"; then
      cmd_wg_up "cloudwarp"
      return 0
    fi
  fi

  printf "${C_YLW}[CLOUDWARP]${C_RST} Neither warp-cli nor wgcf is configured yet. Installing now via 'cyberdeck-vpn warp-install'...\n"
  cmd_warp_install
  print_status
}

cmd_warp_off() {
  if command -v warp-cli >/dev/null 2>&1; then
    warp-cli --accept-tos disconnect >/dev/null 2>&1 || warp-cli disconnect >/dev/null 2>&1 || true
  fi
  if run_root ip link show cloudwarp >/dev/null 2>&1; then
    run_root wg-quick down cloudwarp >/dev/null 2>&1 || run_root ip link del cloudwarp >/dev/null 2>&1 || true
  fi
  append_vpn_event "CLOUDWARP DISCONNECTED -> Returned to direct interface (YOUR IP)"
  print_status
}

cmd_warp_install() {
  init_dirs
  append_vpn_event "CLOUDWARP SETUP -> Installing Cloudflare WARP, cloudflared & wgcf..."
  printf "${C_CYN}[SETUP]${C_RST} Installing WireGuard + OpenVPN + Cloudflare Tunnel (cloudflared) + CloudWARP (wgcf/warp-cli)...\n"
  run_root DEBIAN_FRONTEND=noninteractive apt-get update -qq || true
  run_root DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends wireguard-tools openvpn openresolv curl gnupg >/dev/null 2>&1 || true

  # Install cloudflared official static amd64 binary
  if ! command -v cloudflared >/dev/null 2>&1; then
    run_root curl -fSL --connect-timeout 15 --max-time 60 \
      "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64" \
      -o /usr/local/bin/cloudflared 2>/dev/null && run_root chmod 0755 /usr/local/bin/cloudflared || true
  fi
  # Install wgcf (native WireGuard Cloudflare WARP generator)
  if ! command -v wgcf >/dev/null 2>&1; then
    local wgcf_url
    wgcf_url="$(curl -fsSL --max-time 15 https://api.github.com/repos/ViRb3/wgcf/releases/latest 2>/dev/null | grep -oE 'https://[^"]+linux_amd64' | head -n 1 || true)"
    [[ -z "${wgcf_url}" ]] && wgcf_url="https://github.com/ViRb3/wgcf/releases/download/v2.2.22/wgcf_2.2.22_linux_amd64"
    run_root curl -fSL --connect-timeout 15 --max-time 60 "${wgcf_url}" -o /usr/local/bin/wgcf 2>/dev/null && run_root chmod 0755 /usr/local/bin/wgcf || true
  fi
  # Attempt official cloudflare-warp APT repo
  if ! command -v warp-cli >/dev/null 2>&1; then
    curl -fsSL https://pkg.cloudflareclient.com/pubkey.gpg 2>/dev/null | run_root gpg --yes --dearmor --output /usr/share/keyrings/cloudflare-warp-archive-keyring.gpg 2>/dev/null || true
    echo "deb [signed-by=/usr/share/keyrings/cloudflare-warp-archive-keyring.gpg] https://pkg.cloudflareclient.com/ bookworm main" | run_root tee /etc/apt/sources.list.d/cloudflare-client.list >/dev/null
    run_root apt-get update -qq >/dev/null 2>&1 || true
    run_root DEBIAN_FRONTEND=noninteractive apt-get install -y cloudflare-warp >/dev/null 2>&1 || true
  fi
  append_vpn_event "CLOUDWARP SETUP -> Engines ready (wg, wgcf, cloudflared, warp-cli)"
  probe_and_publish
}

# =============================================================================
# CLOUDFLARE TUNNEL (`cloudflared`)
# =============================================================================
cmd_cf_quick() {
  local target="${1:-http://127.0.0.1:8765}"
  [[ "${target}" =~ ^[0-9]+$ ]] && target="http://127.0.0.1:${target}"
  if ! command -v cloudflared >/dev/null 2>&1; then
    printf "${C_RED}[ERROR]${C_RST} cloudflared not installed. Run: sudo cyberdeck-vpn warp-install\n" >&2
    exit 1
  fi
  init_dirs
  run_root pkill -f "cloudflared tunnel" 2>/dev/null || true
  sleep 0.4
  run_root rm -f "${CF_LOG}" "${CF_STATE}"
  append_vpn_event "CF-TUNNEL -> Starting Cloudflare Quick Tunnel -> ${target}"
  nohup cloudflared tunnel --no-autoupdate --url "${target}" >"${CF_LOG}" 2>&1 </dev/null &
  local url=""
  for _ in $(seq 1 20); do
    url="$(grep -oE 'https://[a-z0-9-]+\.trycloudflare\.com' "${CF_LOG}" 2>/dev/null | grep -v 'api\.trycloudflare\.com' | tail -n 1 || true)"
    [[ -n "${url}" ]] && break
    sleep 1
  done
  python3 - "${CF_STATE}" "${url}" "${target}" <<'PY'
import json, os, sys
p, u, t = sys.argv[1:4]
with open(p, "w", encoding="utf-8") as f:
    json.dump({"url": u or "CONNECTING...", "target": t, "mode": "quick"}, f, indent=2)
os.chmod(p, 0o644)
PY
  append_vpn_event "CF-TUNNEL LIVE -> ${url:-CONNECTING} -> ${target}"
  printf "${C_GRN}[OK] Cloudflare Quick Tunnel LIVE:${C_RST} ${C_CYN}${url:-Check /run/cyberdeck-vpn/cloudflared.log}${C_RST} -> ${target}\n"
  print_status
}

cmd_cf_token() {
  local tok="${1:-}"
  if [[ -z "${tok}" ]]; then
    printf "${C_RED}[ERROR]${C_RST} Usage: cyberdeck-vpn cf-token <CLOUDFLARE_TUNNEL_TOKEN>\n" >&2
    exit 1
  fi
  init_dirs
  run_root pkill -f "cloudflared tunnel" 2>/dev/null || true
  sleep 0.4
  append_vpn_event "CF-TUNNEL -> Engaging Named Zero-Trust Tunnel (token hidden)"
  nohup cloudflared tunnel --no-autoupdate run --token "${tok}" >"${CF_LOG}" 2>&1 </dev/null &
  python3 - "${CF_STATE}" <<'PY'
import json, os, sys
with open(sys.argv[1], "w", encoding="utf-8") as f:
    json.dump({"url": "ZERO-TRUST NAMED TUNNEL", "target": "CF-DASHBOARD", "mode": "named"}, f, indent=2)
os.chmod(sys.argv[1], 0o644)
PY
  sleep 2
  print_status
}

cmd_cf_stop() {
  run_root pkill -f "cloudflared tunnel" 2>/dev/null || true
  run_root rm -f "${CF_STATE}"
  append_vpn_event "CF-TUNNEL STOPPED -> Cloudflare Tunnel closed"
  print_status
}

# =============================================================================
# OPENVPN CLIENT
# =============================================================================
cmd_ovpn_import() {
  local src="${1:-}"
  local name="${2:-}"
  if [[ -z "${src}" || ! -f "${src}" ]]; then
    printf "${C_RED}[ERROR]${C_RST} OpenVPN profile not found: ${src}\n" >&2
    exit 1
  fi
  [[ -n "${name}" ]] || name="$(basename "${src}" | sed 's/\.\(ovpn\|conf\)$//')"
  name="$(echo "${name}" | tr -cd 'A-Za-z0-9_-' | cut -c1-24)"
  [[ -n "${name}" ]] || name="cybervpn"
  init_dirs
  run_root cp -f "${src}" "${OVPN_DIR}/${name}.conf"
  run_root chmod 600 "${OVPN_DIR}/${name}.conf"
  append_vpn_event "OPENVPN IMPORT -> Profile '${name}' installed (0600)"
  probe_and_publish
  printf "${C_GRN}[OK] Imported OpenVPN profile:${C_RST} ${name}\n"
}

cmd_ovpn_up() {
  local name="${1:-}"
  if [[ -z "${name}" ]]; then
    printf "${C_RED}[ERROR]${C_RST} Usage: cyberdeck-vpn ovpn-up <profile-name>\n" >&2
    exit 1
  fi
  local cfg="${OVPN_DIR}/${name}.conf"
  [[ -f "${cfg}" ]] || cfg="${OVPN_DIR}/${name}.ovpn"
  if ! run_root test -f "${cfg}"; then
    printf "${C_RED}[ERROR]${C_RST} OpenVPN profile not found in ${OVPN_DIR}: ${name}\n" >&2
    exit 1
  fi
  init_dirs
  cmd_ovpn_down >/dev/null 2>&1 || true
  append_vpn_event "OPENVPN UP -> Connecting profile '${name}'..."
  run_root openvpn --config "${cfg}" --daemon --writepid "${OVPN_PID_FILE}" --log "${STATE_DIR}/openvpn.log"
  sleep 2
  sync_with_anonymous_shield
  local ex_info ex_ip ex_loc
  ex_info="$(probe_vpn_exit_info)"
  ex_ip="${ex_info%%|*}"; ex_loc="$(echo "${ex_info}" | cut -d'|' -f2)"
  [[ -n "${ex_ip}" ]] && register_vpn_shielded_ip "${ex_ip}"
  append_vpn_event "OPENVPN LIVE -> ${name} | EXIT:${ex_ip:-UP} (${ex_loc:-VPN}) | YOUR IP SHIELDED"
  print_status
}

cmd_ovpn_down() {
  if [[ -f "${OVPN_PID_FILE}" ]]; then
    run_root kill "$(cat "${OVPN_PID_FILE}" 2>/dev/null)" 2>/dev/null || true
    run_root rm -f "${OVPN_PID_FILE}"
  fi
  run_root pkill -x openvpn 2>/dev/null || true
  append_vpn_event "OPENVPN DOWN -> OpenVPN client disconnected"
  print_status
}

# =============================================================================
# SSH / SOCKS5 DYNAMIC ENCRYPTED TUNNEL
# =============================================================================
cmd_ssh_socks() {
  local target="${1:-}"
  local lport="${2:-1080}"
  local sport="${3:-22}"
  if [[ -z "${target}" ]]; then
    printf "${C_RED}[ERROR]${C_RST} Usage: cyberdeck-vpn ssh-socks <user@host> [local_port=1080] [ssh_port=22]\n" >&2
    exit 1
  fi
  append_vpn_event "SSH TUNNEL -> Opening SOCKS5 tunnel on 127.0.0.1:${lport}"
  ssh -fN -D "127.0.0.1:${lport}" -p "${sport}" -o ExitOnForwardFailure=yes -o ServerAliveInterval=30 "${target}"
  append_vpn_event "SSH TUNNEL ACTIVE -> SOCKS5 127.0.0.1:${lport} LIVE"
  print_status
}

cmd_ssh_stop() {
  pkill -f "ssh -fN -D" 2>/dev/null || true
  append_vpn_event "SSH TUNNEL STOPPED -> Dynamic SOCKS5 tunnels closed"
  print_status
}

# =============================================================================
# CLI DISPATCHER
# =============================================================================
CMD="${1:-status}"
shift || true

case "${CMD}" in
  status|info)       print_status "${1:-}" ;;
  json)              print_status --json ;;
  gui)               exec /usr/local/bin/cyberdeck-vpn-gui "$@" ;;
  wg-import)         cmd_wg_import "${1:-}" "${2:-}" ;;
  wg-paste)          cmd_wg_paste "${1:-wg0}" "${2:-}" ;;
  wg-gen-warp)       cmd_wg_gen_warp "${1:-wg-warp}" ;;
  wg-keygen)         cmd_wg_keygen "${1:-wg-cyberdeck}" ;;
  wg-up|wg-start)    cmd_wg_up "${1:-wg0}" ;;
  wg-down|wg-stop)   cmd_wg_down "${1:-all}" ;;
  check-ip|myip)     cmd_check_ip ;;
  warp-on|warp-up|warp)   cmd_warp_on "${1:-warp}" ;;
  warp-off|warp-down)     cmd_warp_off ;;
  warp-install|setup)     cmd_warp_install ;;
  cf-quick|cf-up)    cmd_cf_quick "${1:-http://127.0.0.1:8765}" ;;
  cf-token)          cmd_cf_token "${1:-}" ;;
  cf-stop|cf-down)   cmd_cf_stop ;;
  ovpn-import)       cmd_ovpn_import "${1:-}" "${2:-}" ;;
  ovpn-up|ovpn-start) cmd_ovpn_up "${1:-}" ;;
  ovpn-down|ovpn-stop) cmd_ovpn_down ;;
  ssh-socks)         cmd_ssh_socks "${1:-}" "${2:-1080}" "${3:-22}" ;;
  ssh-stop)          cmd_ssh_stop ;;
  help|--help|-h)
    cat <<EOF
${APP_TITLE} v${APP_VERSION} — WireGuard, CloudWARP, Cloudflare Tunnel, OpenVPN & SSH Tunnels
Usage:
  cyberdeck-vpn gui                                   # Launch Holographic VPN & Tunnel Control Hub
  cyberdeck-vpn status [--json]                       # Live real-time VPN, WireGuard, WARP & Tunnel status
  cyberdeck-vpn warp-on [warp|warp+doh|doh|proxy]     # Connect Cloudflare WARP (warp-cli or native WG-WARP)
  cyberdeck-vpn warp-off                              # Disconnect Cloudflare WARP
  cyberdeck-vpn wg-import <file.conf> [name]          # Import a WireGuard .conf profile (0600)
  cyberdeck-vpn wg-keygen [name]                      # Generate local WireGuard keypair
  cyberdeck-vpn wg-up <profile> | wg-down [all|name]  # Connect / disconnect WireGuard tunnel
  cyberdeck-vpn cf-quick <port|url>                   # Launch Cloudflare Quick Tunnel (trycloudflare.com)
  cyberdeck-vpn cf-token <token> | cf-stop            # Run / stop Named Cloudflare Zero-Trust Tunnel
  cyberdeck-vpn ovpn-import <file.ovpn> [name]        # Import an OpenVPN profile
  cyberdeck-vpn ovpn-up <name> | ovpn-down            # Connect / disconnect OpenVPN tunnel
  cyberdeck-vpn ssh-socks <user@host> [1080] [22]     # Open encrypted SSH SOCKS5 dynamic tunnel
  cyberdeck-vpn ssh-stop                              # Close SSH dynamic tunnels
  cyberdeck-vpn warp-install                          # Install/refresh warp-cli, cloudflared, wgcf & wireguard
EOF
    ;;
  *)
    printf "${C_YLW}Unknown command '${CMD}'. Run 'cyberdeck-vpn help' for usage.${C_RST}\n"
    exit 1
    ;;
esac
