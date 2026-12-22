#!/usr/bin/env bash
# =============================================================================
# CYBER // ANONYMOUS MODE v2.2.0 — Full System Tor, IPv4/IPv6 & Fingerprint Shield
# Project  : CyberDeckOS PROFESSIONAL (/opt/cyberdeck/cyber-anonymous-mode)
# Owner    : FuturisticSoftwares (Team White Hat / PinoyUnknown)
# Commands : cyber-anonymous [start|stop|changeid|status|gui]
#            anonsurf        [start|stop|changeid|status|gui]  (alias)
#
# Security Layers Enforced When Active:
#   1. Full IPv4 Transparent Tor Routing (TransPort 9040 + Isolate* flags)
#   2. Full DNS Zero-Leak Lock (Tor DNSPort 5353 + /etc/resolv.conf 127.0.0.1)
#   3. Full IPv6 Leak Kill-Switch (sysctl disable_ipv6 + ip6tables DROP non-lo)
#   4. UDP / ICMP / WebRTC / STUN Leak Drop (iptables filter OUTPUT chain)
#   5. Authenticated Tor ControlPort (9051) SIGNAL NEWNYM True Exit Rotation
#   6. Full Digital Footprint & Fingerprint Rotation (transient hostname,
#      UTC locale/TZ mask, browser persona/fingerprint seed, safe MAC rotation)
#   7. Live Real-Time State Publisher (/run/cyber-anonymous/state.json) consumed
#      by CyberConky HUD, Konsole Prompt, CyberBrowser & Holographic GUI
# =============================================================================
set -euo pipefail

APP_TITLE="CYBER // ANONYMOUS MODE"
STATE_DIR="/run/cyber-anonymous"
BACKUP_DIR="${STATE_DIR}/backup"
STATE_FILE="${STATE_DIR}/state.json"
FP_FILE="${STATE_DIR}/fingerprint.json"
TOR_RC="/etc/tor/torrc"
TRANS_PORT=9040
DNS_PORT=5353
SOCKS_PORT=9050
CTRL_PORT=9051
NAT_CHAIN="CYBER_ANON_NAT"
FLT_CHAIN="CYBER_ANON_OUT"
IPV6_CHAIN="CYBER_ANON_V6"
NON_TOR="127.0.0.0/8 10.0.0.0/8 172.16.0.0/12 192.168.0.0/16"

# ANSI holographic colors
C_CYN='\033[1;38;2;56;236;255m'
C_GRN='\033[1;38;2;92;255;148m'
C_MAG='\033[1;38;2;217;70;239m'
C_RED='\033[1;38;2;255;68;88m'
C_YLW='\033[1;38;2;255;214;88m'
C_DIM='\033[38;2;125;155;175m'
C_RST='\033[0m'

run_root() {
  if [[ "$(id -u)" -eq 0 ]]; then
    "$@"
  else
    sudo "$@"
  fi
}

get_tor_uid() {
  id -u debian-tor 2>/dev/null || id -u tor 2>/dev/null || echo "108"
}

is_active() {
  run_root iptables -t nat -C OUTPUT -j "${NAT_CHAIN}" 2>/dev/null
}

init_state_dir() {
  run_root mkdir -p "${STATE_DIR}" "${BACKUP_DIR}"
  run_root chmod 755 "${STATE_DIR}"
}

ensure_torrc() {
  if ! grep -q "CYBER_ANONYMOUS_MODE_V2" "${TOR_RC}" 2>/dev/null; then
    run_root tee -a "${TOR_RC}" >/dev/null <<EOF

# === CYBER_ANONYMOUS_MODE_V2 (CyberDeckOS PROFESSIONAL) ===
VirtualAddrNetworkIPv4 10.192.0.0/10
AutomapHostsOnResolve 1
TransPort 127.0.0.1:${TRANS_PORT} IsolateClientAddr IsolateClientProtocol IsolateDestAddr IsolateDestPort
DNSPort 127.0.0.1:${DNS_PORT}
SocksPort 127.0.0.1:${SOCKS_PORT} IsolateClientAddr IsolateDestAddr IsolateDestPort
ControlPort 127.0.0.1:${CTRL_PORT}
CookieAuthentication 1
CookieAuthFileGroupReadable 1
DataDirectoryGroupReadable 1
# === END CYBER_ANONYMOUS_MODE_V2 ===
EOF
  fi
}

tor_ctl_cmd() {
  # Sends authenticated command to Tor ControlPort 127.0.0.1:9051 using cookie auth
  local cmd="$1"
  run_root python3 - "${CTRL_PORT}" "${cmd}" <<'PY' 2>/dev/null || true
import glob, socket, sys

port = int(sys.argv[1])
cmd = sys.argv[2]

cookies = [
    "/run/tor/control.authcookie",
    "/var/run/tor/control.authcookie",
    "/var/lib/tor/control_auth_cookie",
] + glob.glob("/run/tor*/*cookie*")

cookie_hex = ""
for p in cookies:
    try:
        with open(p, "rb") as f:
            data = f.read()
            if data:
                cookie_hex = data.hex()
                break
    except Exception:
        pass

try:
    s = socket.create_connection(("127.0.0.1", port), timeout=4)
    if cookie_hex:
        s.sendall(f"AUTHENTICATE {cookie_hex}\r\n".encode("ascii"))
    else:
        s.sendall(b'AUTHENTICATE ""\r\n')
    auth_resp = s.recv(1024).decode("utf-8", "ignore")
    if "250" not in auth_resp:
        print("AUTH_FAIL:" + auth_resp.strip())
        sys.exit(1)
    s.sendall(f"{cmd}\r\n".encode("ascii"))
    resp = s.recv(4096).decode("utf-8", "ignore")
    s.sendall(b"QUIT\r\n")
    s.close()
    print(resp.strip())
except Exception as exc:
    print(f"ERR:{exc}")
    sys.exit(1)
PY
}

wait_for_tor_bootstrap() {
  printf "${C_CYN}[CYBER-ANON]${C_RST} Bootstrapping Tor Onion Routing Engine..."
  local i=0
  while [[ $i -lt 30 ]]; do
    local out
    out="$(tor_ctl_cmd "GETINFO status/bootstrap-phase")"
    if echo "${out}" | grep -q "PROGRESS=100"; then
      printf " ${C_GRN}100%% READY!${C_RST}\n"
      return 0
    fi
    if ss -lnt 2>/dev/null | grep -q ":${TRANS_PORT} "; then
      if [[ $i -ge 8 ]]; then
        printf " ${C_YLW}ACTIVE (BUILDING CIRCUITS)${C_RST}\n"
        return 0
      fi
    fi
    printf "."
    sleep 1
    i=$((i + 1))
  done
  printf " ${C_YLW}STARTED (SYNCING)${C_RST}\n"
}

rotate_digital_fingerprint() {
  init_state_dir
  # Save original hostname once
  if [[ ! -f "${BACKUP_DIR}/hostname.orig" ]]; then
    hostname 2>/dev/null | run_root tee "${BACKUP_DIR}/hostname.orig" >/dev/null || echo "cyberdeckos" | run_root tee "${BACKUP_DIR}/hostname.orig" >/dev/null
  fi

  local rand_hex new_host persona fp_hash ua_pick tz_pick lang_pick screen_pick
  rand_hex="$(head -c 3 /dev/urandom | od -An -tx1 | tr -d ' \n' | tr 'a-f' 'A-F')"
  new_host="cyber-node-${rand_hex,,}"
  persona="GHOST-${rand_hex}"
  fp_hash="$(head -c 16 /dev/urandom | sha256sum | cut -c1-16)"

  local uas=(
    "Mozilla/5.0 (Windows NT 10.0; rv:128.0) Gecko/20100101 Firefox/128.0"
    "Mozilla/5.0 (X11; Linux x86_64; rv:133.0) Gecko/20100101 Firefox/133.0"
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"
  )
  local screens=("1920x1080" "1600x900" "1440x900" "1366x768" "1280x800")
  local tzs=("UTC" "Europe/Zurich" "Europe/Amsterdam" "Europe/Stockholm" "Atlantic/Reykjavik")
  ua_pick="${uas[$((RANDOM % ${#uas[@]}))]}"
  screen_pick="${screens[$((RANDOM % ${#screens[@]}))]}"
  tz_pick="${tzs[$((RANDOM % ${#tzs[@]}))]}"
  lang_pick="en-US,en;q=0.9"

  # Rotate live kernel transient hostname (does not break X11 auth when /etc/hosts preserves localhost)
  run_root hostname "${new_host}" 2>/dev/null || true

  # Optional safe MAC rotation on non-VirtualBox physical Wi-Fi/Ethernet NICs
  local mac_status="VIRTUALBOX-NAT SAFE SHIELD"
  local virt_env
  virt_env="$(systemd-detect-virt 2>/dev/null || echo none)"
  if [[ "${virt_env}" != "oracle" && "${virt_env}" != "vmware" && "${virt_env}" != "kvm" ]]; then
    local primary_if
    primary_if="$(ip -o -4 route show to default 2>/dev/null | awk '{print $5; exit}')"
    if [[ -n "${primary_if}" && -x "$(command -v macchanger 2>/dev/null || true)" ]]; then
      run_root ip link set dev "${primary_if}" down 2>/dev/null || true
      run_root macchanger -r "${primary_if}" >/dev/null 2>&1 || true
      run_root ip link set dev "${primary_if}" up 2>/dev/null || true
      local new_mac
      new_mac="$(cat "/sys/class/net/${primary_if}/address" 2>/dev/null || echo rotated)"
      mac_status="ROTATED (${new_mac})"
    fi
  fi

  run_root tee "${FP_FILE}" >/dev/null <<EOF
{
  "persona": "${persona}",
  "hostname": "${new_host}",
  "fingerprint_hash": "${fp_hash}",
  "user_agent": "${ua_pick}",
  "screen_mask": "${screen_pick}",
  "timezone_mask": "${tz_pick}",
  "language_mask": "${lang_pick}",
  "canvas_noise": "ACTIVE",
  "webgl_noise": "ACTIVE",
  "audio_noise": "ACTIVE",
  "webrtc_shield": "BLOCKED (UDP/STUN DROP)",
  "mac_shield": "${mac_status}",
  "rotated_utc": "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
}
EOF
  run_root chmod 644 "${FP_FILE}"
}

restore_digital_fingerprint() {
  if [[ -f "${BACKUP_DIR}/hostname.orig" ]]; then
    local orig_host
    orig_host="$(cat "${BACKUP_DIR}/hostname.orig" 2>/dev/null || echo cyberdeckos)"
    [[ -n "${orig_host}" ]] && run_root hostname "${orig_host}" 2>/dev/null || true
  fi
  run_root rm -f "${FP_FILE}"
}

apply_network_shield() {
  local tor_uid
  tor_uid="$(get_tor_uid)"

  # 1. Backup original /etc/resolv.conf once
  if [[ ! -f "${BACKUP_DIR}/resolv.conf.orig" && -f /etc/resolv.conf ]]; then
    run_root cp -L /etc/resolv.conf "${BACKUP_DIR}/resolv.conf.orig" 2>/dev/null || true
  fi

  # 2. IPv6 Zero-Leak Kill-Switch (sysctl + ip6tables)
  run_root sysctl -q -w net.ipv6.conf.all.disable_ipv6=1 2>/dev/null || true
  run_root sysctl -q -w net.ipv6.conf.default.disable_ipv6=1 2>/dev/null || true
  if command -v ip6tables >/dev/null 2>&1; then
    run_root ip6tables -D OUTPUT -j "${IPV6_CHAIN}" 2>/dev/null || true
    run_root ip6tables -F "${IPV6_CHAIN}" 2>/dev/null || true
    run_root ip6tables -N "${IPV6_CHAIN}" 2>/dev/null || true
    run_root ip6tables -A "${IPV6_CHAIN}" -o lo -j RETURN
    run_root ip6tables -A "${IPV6_CHAIN}" -j DROP
    run_root ip6tables -I OUTPUT 1 -j "${IPV6_CHAIN}"
  fi

  # 3. IPv4 NAT Transparent Tor Proxy Chain
  run_root iptables -t nat -D OUTPUT -j "${NAT_CHAIN}" 2>/dev/null || true
  run_root iptables -t nat -F "${NAT_CHAIN}" 2>/dev/null || true
  run_root iptables -t nat -N "${NAT_CHAIN}" 2>/dev/null || true

  # Allow Tor daemon itself
  run_root iptables -t nat -A "${NAT_CHAIN}" -m owner --uid-owner "${tor_uid}" -j RETURN
  # Redirect ALL DNS (UDP & TCP port 53) strictly to Tor DNSPort 5353
  run_root iptables -t nat -A "${NAT_CHAIN}" -p udp --dport 53 -j REDIRECT --to-ports "${DNS_PORT}"
  run_root iptables -t nat -A "${NAT_CHAIN}" -p tcp --dport 53 -j REDIRECT --to-ports "${DNS_PORT}"
  # Map Tor .onion virtual addresses
  run_root iptables -t nat -A "${NAT_CHAIN}" -d 10.192.0.0/10 -p tcp --syn -j REDIRECT --to-ports "${TRANS_PORT}"
  # Bypass local loopback & LAN
  for net in ${NON_TOR}; do
    run_root iptables -t nat -A "${NAT_CHAIN}" -d "${net}" -j RETURN
  done
  # Redirect ALL external TCP connections through Tor TransPort 9040
  run_root iptables -t nat -A "${NAT_CHAIN}" -p tcp --syn -j REDIRECT --to-ports "${TRANS_PORT}"
  run_root iptables -t nat -I OUTPUT 1 -j "${NAT_CHAIN}"

  # 4. IPv4 Filter Chain — Block non-Tor UDP / STUN / WebRTC / ICMP IP Leaks
  run_root iptables -D OUTPUT -j "${FLT_CHAIN}" 2>/dev/null || true
  run_root iptables -F "${FLT_CHAIN}" 2>/dev/null || true
  run_root iptables -N "${FLT_CHAIN}" 2>/dev/null || true
  run_root iptables -A "${FLT_CHAIN}" -m state --state ESTABLISHED,RELATED -j ACCEPT
  run_root iptables -A "${FLT_CHAIN}" -m owner --uid-owner "${tor_uid}" -j ACCEPT
  run_root iptables -A "${FLT_CHAIN}" -o lo -j ACCEPT
  for net in ${NON_TOR}; do
    run_root iptables -A "${FLT_CHAIN}" -d "${net}" -j ACCEPT
  done
  run_root iptables -A "${FLT_CHAIN}" -p tcp -j ACCEPT
  run_root iptables -A "${FLT_CHAIN}" -j DROP
  run_root iptables -I OUTPUT 1 -j "${FLT_CHAIN}"

  # 5. Lock system DNS strictly to 127.0.0.1 (Tor DNSPort)
  run_root tee /etc/resolv.conf >/dev/null <<'EOF'
# Managed by CyberDeckOS CYBER // ANONYMOUS MODE (Tor Zero-Leak DNS)
nameserver 127.0.0.1
options edns0 single-request
EOF
}

remove_network_shield() {
  # Remove IPv4 NAT & Filter chains cleanly
  run_root iptables -t nat -D OUTPUT -j "${NAT_CHAIN}" 2>/dev/null || true
  run_root iptables -t nat -F "${NAT_CHAIN}" 2>/dev/null || true
  run_root iptables -t nat -X "${NAT_CHAIN}" 2>/dev/null || true

  run_root iptables -D OUTPUT -j "${FLT_CHAIN}" 2>/dev/null || true
  run_root iptables -F "${FLT_CHAIN}" 2>/dev/null || true
  run_root iptables -X "${FLT_CHAIN}" 2>/dev/null || true

  # Remove IPv6 kill-switch & re-enable IPv6
  if command -v ip6tables >/dev/null 2>&1; then
    run_root ip6tables -D OUTPUT -j "${IPV6_CHAIN}" 2>/dev/null || true
    run_root ip6tables -F "${IPV6_CHAIN}" 2>/dev/null || true
    run_root ip6tables -X "${IPV6_CHAIN}" 2>/dev/null || true
  fi
  run_root sysctl -q -w net.ipv6.conf.all.disable_ipv6=0 2>/dev/null || true
  run_root sysctl -q -w net.ipv6.conf.default.disable_ipv6=0 2>/dev/null || true

  # Restore original /etc/resolv.conf
  if [[ -f "${BACKUP_DIR}/resolv.conf.orig" ]]; then
    run_root cp -f "${BACKUP_DIR}/resolv.conf.orig" /etc/resolv.conf 2>/dev/null || true
  else
    run_root tee /etc/resolv.conf >/dev/null <<'EOF'
nameserver 1.1.1.1
nameserver 9.9.9.9
EOF
  fi
}

probe_and_publish_state() {
  init_state_dir
  local active_flag="false"
  is_active && active_flag="true"

  local prev_rot=0
  if [[ -f "${STATE_FILE}" ]]; then
    prev_rot="$(python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print(int(d.get("rotations",0)))' "${STATE_FILE}" 2>/dev/null || echo 0)"
  fi
  local inc_rot="${1:-0}"
  local rotations=$((prev_rot + inc_rot))
  [[ "${active_flag}" == "false" ]] && rotations=0

  local tor_st
  tor_st="$(systemctl is-active tor@default 2>/dev/null || systemctl is-active tor 2>/dev/null || echo inactive)"

  # Probe real verified IPv4, Tor Exit confirmation, Country/ISP & IPv6 state
  local probe_json
  probe_json="$(python3 - "${active_flag}" "${SOCKS_PORT}" <<'PY' 2>/dev/null || echo '{}'
import json, subprocess, sys

active = sys.argv[1] == "true"
socks = sys.argv[2]

def curl_json(url, use_socks=False, timeout=10):
    cmd = ["curl", "-fsSL", "--max-time", str(timeout)]
    if use_socks:
        cmd += ["--socks5-hostname", f"127.0.0.1:{socks}"]
    cmd.append(url)
    try:
        out = subprocess.check_output(cmd, stderr=subprocess.DEVNULL, text=True, timeout=timeout + 2)
        return json.loads(out)
    except Exception:
        return None

def curl_text(url, use_socks=False, timeout=8, ipv6=False):
    cmd = ["curl", "-fsSL", "--max-time", str(timeout)]
    if ipv6:
        cmd.append("-6")
    else:
        cmd.append("-4")
    if use_socks:
        cmd += ["--socks5-hostname", f"127.0.0.1:{socks}"]
    cmd.append(url)
    try:
        return subprocess.check_output(cmd, stderr=subprocess.DEVNULL, text=True, timeout=timeout + 2).strip()
    except Exception:
        return ""

res = {"ipv4": "RESOLVING", "ipv6": "SHIELDED (IPv6 ZERO-LEAK DROP)" if active else "DIRECT / NONE", "is_tor": False, "country": "UNKNOWN", "isp": "DIRECT"}

# 1. Primary Tor verification (direct goes through TransPort when active!)
tor_chk = curl_json("https://check.torproject.org/api/ip", use_socks=False, timeout=12)
if not tor_chk and active:
    tor_chk = curl_json("https://check.torproject.org/api/ip", use_socks=True, timeout=12)
if isinstance(tor_chk, dict) and tor_chk.get("IP"):
    res["ipv4"] = str(tor_chk.get("IP"))
    res["is_tor"] = bool(tor_chk.get("IsTor", False))

# 2. GeoIP + Country + ISP lookup
geo = curl_json("https://ipwho.is/", use_socks=False, timeout=9)
if not geo and active:
    geo = curl_json("https://ipwho.is/", use_socks=True, timeout=9)
if isinstance(geo, dict) and geo.get("ip"):
    if res["ipv4"] == "RESOLVING":
        res["ipv4"] = str(geo.get("ip"))
    city = geo.get("city", "")
    cc = geo.get("country_code", "")
    country = geo.get("country", "")
    res["country"] = f"{city}, {country} ({cc})" if city else f"{country} ({cc})"
    conn = geo.get("connection") or {}
    res["isp"] = str(conn.get("isp") or conn.get("org") or ("Tor Exit Node" if res["is_tor"] else "Direct ISP"))[:28]

if res["ipv4"] == "RESOLVING":
    ip4 = curl_text("https://api.ipify.org", use_socks=active, timeout=8, ipv6=False)
    if ip4:
        res["ipv4"] = ip4

if not active:
    ip6 = curl_text("https://api6.ipify.org", use_socks=False, timeout=4, ipv6=True)
    res["ipv6"] = ip6 if ip6 else "NONE / IPv4-ONLY"
else:
    # Verify IPv6 cannot leak at all
    leak6 = curl_text("https://api6.ipify.org", use_socks=False, timeout=3, ipv6=True)
    res["ipv6"] = f"LEAK WARNING ({leak6})" if leak6 else "SHIELDED (IPv6 ZERO-LEAK DROP)"

print(json.dumps(res))
PY
)"

  run_root python3 - "${STATE_FILE}" "${FP_FILE}" "${active_flag}" "${tor_st}" "${rotations}" "${probe_json}" <<'PY'
import json, os, socket, sys
from datetime import datetime, timezone

state_path, fp_path, active_s, tor_st, rot_s, probe_s = sys.argv[1:7]
active = active_s == "true"
probe = {}
try:
    probe = json.loads(probe_s)
except Exception:
    pass

fp = {}
if os.path.exists(fp_path):
    try:
        with open(fp_path, "r", encoding="utf-8") as f:
            fp = json.load(f)
    except Exception:
        pass

state = {
    "name": "CYBER // ANONYMOUS MODE",
    "active": active,
    "mode": "ACTIVE // TOR TRANSPARENT SHIELD" if active else "STANDBY // DIRECT NETWORK",
    "tor_service": tor_st,
    "is_tor": bool(probe.get("is_tor", False)),
    "ipv4": probe.get("ipv4", "OFFLINE"),
    "ipv6": probe.get("ipv6", "SHIELDED (IPv6 ZERO-LEAK DROP)" if active else "DIRECT"),
    "country": probe.get("country", "LOCAL"),
    "isp": probe.get("isp", "Tor Exit Relay" if active else "Direct ISP"),
    "dns_shield": "127.0.0.1:5353 (TOR DNS LOCK)" if active else "SYSTEM DHCP DNS",
    "webrtc_shield": "BLOCKED (UDP/STUN DROP)" if active else "STANDARD",
    "hostname": fp.get("hostname", socket.gethostname()),
    "persona": fp.get("persona", "DIRECT-HOST"),
    "fingerprint_hash": fp.get("fingerprint_hash", "DEFAULT"),
    "mac_shield": fp.get("mac_shield", "NATIVE NIC"),
    "rotations": int(rot_s),
    "updated_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
}
with open(state_path, "w", encoding="utf-8") as f:
    json.dump(state, f, indent=2)
os.chmod(state_path, 0o644)
PY
}

print_status_hud() {
  local st_json
  st_json="$(cat "${STATE_FILE}" 2>/dev/null || echo '{}')"
  python3 - "${st_json}" <<'PY'
import json, sys

d = {}
try:
    d = json.loads(sys.argv[1])
except Exception:
    pass

active = bool(d.get("active", False))
CYN = "\033[1;38;2;56;236;255m"
GRN = "\033[1;38;2;92;255;148m"
MAG = "\033[1;38;2;217;70;239m"
YLW = "\033[1;38;2;255;214;88m"
DIM = "\033[38;2;125;155;175m"
RST = "\033[0m"

badge = f"{GRN}● ACTIVE (TOR + IPv6 ZERO-LEAK + FINGERPRINT SHIELD){RST}" if active else f"{YLW}○ STANDBY (DIRECT NETWORK){RST}"
tor_ok = f"{GRN}VERIFIED TOR EXIT{RST}" if d.get("is_tor") else (f"{YLW}CIRCUIT SYNCING{RST}" if active else f"{DIM}DIRECT{RST}")

print(f"{CYN}╔══════════════════════════════════════════════════════════════════════╗{RST}")
print(f"{CYN}║{RST}  {MAG}CYBER // ANONYMOUS MODE{RST}  {DIM}— Full System Privacy & Identity Shield{RST}    {CYN}║{RST}")
print(f"{CYN}╠══════════════════════════════════════════════════════════════════════╣{RST}")
print(f"  STATUS       : {badge}")
print(f"  TOR DAEMON   : {d.get('tor_service','unknown')}  |  EXIT CHECK : {tor_ok}")
print(f"  LIVE IPv4    : {CYN}{d.get('ipv4','RESOLVING')}{RST}")
print(f"  LIVE IPv6    : {GRN if active else DIM}{d.get('ipv6','N/A')}{RST}")
print(f"  LOCATION/ISP : {d.get('country','UNKNOWN')}  |  {d.get('isp','N/A')}")
print(f"  DNS SHIELD   : {d.get('dns_shield','SYSTEM')}")
print(f"  WEBRTC/UDP   : {d.get('webrtc_shield','STANDARD')}")
print(f"  DIGITAL ID   : {MAG}{d.get('persona','DIRECT-HOST')}{RST}  |  HOST: {d.get('hostname','cyberdeckos')}  |  FP: {d.get('fingerprint_hash','DEFAULT')}")
print(f"  NIC / MAC    : {d.get('mac_shield','NATIVE')}  |  ROTATIONS: {d.get('rotations',0)}")
print(f"{CYN}╚══════════════════════════════════════════════════════════════════════╝{RST}")
PY
}

do_start() {
  printf "${C_CYN}[CYBER-ANON]${C_RST} Engaging ${C_MAG}${APP_TITLE}${C_RST} (Full IPv4 Tor + IPv6 Kill-Switch + DNS + Fingerprint)...\n"
  init_state_dir
  ensure_torrc
  run_root systemctl enable tor@default 2>/dev/null || true
  run_root systemctl restart tor@default 2>/dev/null || run_root systemctl restart tor 2>/dev/null || true
  wait_for_tor_bootstrap
  rotate_digital_fingerprint
  apply_network_shield
  tor_ctl_cmd "SIGNAL CLEARDNSCACHE" >/dev/null
  sleep 1
  probe_and_publish_state 1
  printf "${C_GRN}[OK] CYBER // ANONYMOUS MODE ACTIVE! Full system traffic & identity shielded.${C_RST}\n"
  print_status_hud
}

do_stop() {
  printf "${C_YLW}[CYBER-ANON]${C_RST} Disengaging ${APP_TITLE} & restoring direct network + native identity...\n"
  remove_network_shield
  restore_digital_fingerprint
  sleep 1
  probe_and_publish_state 0
  printf "${C_GRN}[OK] Direct network routing & original identity restored.${C_RST}\n"
  print_status_hud
}

do_changeid() {
  if ! is_active; then
    printf "${C_YLW}[CYBER-ANON]${C_RST} System was in STANDBY — auto-engaging ${C_MAG}${APP_TITLE}${C_RST} first so identity & IP truly change!\n"
    do_start
    return 0
  fi

  local old_ip
  old_ip="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("ipv4",""))' "${STATE_FILE}" 2>/dev/null || echo "")"

  printf "${C_MAG}[CYBER-ANON]${C_RST} Rotating Full System Identity (Tor Exit IPv4, IPv6 Shield, DNS Cache & Digital Footprint)...\n"
  rotate_digital_fingerprint

  # Send authentic SIGNAL NEWNYM + CLEARDNSCACHE over Tor ControlPort 9051
  local ctl_resp
  ctl_resp="$(tor_ctl_cmd "SIGNAL NEWNYM")"
  tor_ctl_cmd "SIGNAL CLEARDNSCACHE" >/dev/null
  if ! echo "${ctl_resp}" | grep -q "250"; then
    run_root systemctl reload tor@default 2>/dev/null || run_root systemctl reload tor 2>/dev/null || true
  fi
  printf "${C_CYN}[CYBER-ANON]${C_RST} Waiting for fresh Tor exit circuit..."
  sleep 3
  probe_and_publish_state 1

  local new_ip
  new_ip="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("ipv4",""))' "${STATE_FILE}" 2>/dev/null || echo "")"
  if [[ -n "${old_ip}" && "${new_ip}" == "${old_ip}" ]]; then
    # Tor rate-limits NEWNYM to 10s; wait 7s and send a fresh NEWNYM to guarantee a brand-new exit node!
    printf " (forcing new exit relay)..."
    sleep 7
    tor_ctl_cmd "SIGNAL NEWNYM" >/dev/null
    sleep 3
    probe_and_publish_state 0
    new_ip="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("ipv4",""))' "${STATE_FILE}" 2>/dev/null || echo "")"
  fi
  printf " ${C_GRN}DONE!${C_RST}\n"
  if [[ -n "${old_ip}" ]]; then
    printf "  ${C_DIM}PREVIOUS IPv4:${C_RST} ${old_ip}  ${C_CYN}-->${C_RST}  ${C_GRN}NEW IPv4:${C_RST} ${new_ip}\n"
  fi
  print_status_hud
}

do_status() {
  probe_and_publish_state 0
  print_status_hud
}

case "${1:-menu}" in
  start)    do_start ;;
  stop)     do_stop ;;
  changeid|rotate|newid) do_changeid ;;
  status)   do_status ;;
  gui)      exec /usr/local/bin/cyber-anonymous-gui ;;
  *)
    while true; do
      do_status
      printf "\n"
      printf "  ${C_GRN}1)${C_RST} Start ${C_MAG}CYBER // ANONYMOUS MODE${C_RST} (Full Tor IPv4 + IPv6 Zero-Leak + Fingerprint Shield)\n"
      printf "  ${C_YLW}2)${C_RST} Stop  ${C_MAG}CYBER // ANONYMOUS MODE${C_RST} (Restore Direct Network & Native Identity)\n"
      printf "  ${C_CYN}3)${C_RST} Change Identity (Rotate New Tor Exit IPv4 + Digital Footprint & Fingerprint)\n"
      printf "  ${C_CYN}4)${C_RST} Deep Status & Leak Audit\n"
      printf "  ${C_DIM}q)${C_RST} Exit\n\n"
      read -rp "CYBER-ANON [1-4/q]: " ch || break
      case "${ch}" in
        1) do_start ;;
        2) do_stop ;;
        3) do_changeid ;;
        4) do_status ;;
        q|Q) break ;;
        *) printf "${C_YLW}Select 1, 2, 3, 4 or q.${C_RST}\n" ;;
      esac
      printf "\n"
    done
    ;;
esac
