#!/usr/bin/env python3
"""
=============================================================================
CyberDeckOS PROFESSIONAL v2.4.4 — 29 CyberUnmask (Lawful VPN / Proxy / Tor /
Compromised Router Attribution & Infrastructure Pivot Lab)
File : /opt/cyberdeck/cyberdeck-unmask/cyberdeck_unmask.py
CLI  : cyberdeck-unmask [gui | ip <ipv4> | log <access.log> | dossier <ipv4>]
Desc : Lawful white-hat DFIR attribution suite for investigating attackers
       hiding behind VPNs, proxies, Tor exits, or compromised routers via:
         1. Parallel 8-Registry Zero-Contact Attribution & Infrastructure Pivot
            (ipwho.is, RIPEstat WHOIS/BGP/Upstreams/Abuse, Shodan InternetDB,
             Tor Onionoo, DNS PTR + crt.sh Certificate Transparency, SANS ISC)
         2. Compromised Router / Botnet / Commercial VPN / Tor Exit Classifier
         3. WAF / Web Server Access-Log Timezone Heatmap & VPN-Drop Correlator
         4. SHA-256-Sealed Law-Enforcement Data Preservation & Subpoena Notice
            for PNP-ACG, NBI-CCD, DICT CERT-PH, CISA, FBI IC3 & INTERPOL
       100% LAWFUL — ZERO unauthorized intrusion or "hacking back".
=============================================================================
"""

import concurrent.futures
import hashlib
import json
import os
import re
import socket
import subprocess
import sys
import threading
import urllib.parse
import urllib.request
from collections import Counter, defaultdict
from datetime import datetime, timezone
from pathlib import Path

APP_VERSION = "1.0.0"
IPV4_RE = re.compile(r"\b(\d{1,3}(?:\.\d{1,3}){3})\b")
ROUTER_PORTS = {23, 2323, 5555, 7547, 8080, 8291, 8728, 37215, 52869}
VPN_KEYWORDS = (
    "mullvad", "proton", "nordvpn", "surfshark", "expressvpn", "m247", "datacamp",
    "private internet access", "cyberghost", "ovh", "hetzner", "digitalocean",
    "linode", "vultr", "choopa", "leaseweb", "frantech", "buyvm", "tzulo", "vpn", "proxy"
)

sys.path.insert(0, "/opt/cyberdeck/lib")
try:
    from cyberdeck_theme_live import load_live_theme
except Exception:
    def load_live_theme():
        return {
            "primary": "#38ecff", "secondary": "#6aff9c", "dim": "#174a66",
            "bg": "#040b16", "bg2": "#08172a", "font": "#e8fbff",
            "muted": "#7fb7cf", "title_bg": "#061326", "title_fg": "#38ecff",
        }


def _is_tor_active() -> bool:
    try:
        sf = Path("/run/cyber-anonymous/state.json")
        if sf.exists():
            st = json.loads(sf.read_text(encoding="utf-8", errors="ignore"))
            if not st.get("active"):
                return False
        else:
            return False
        with socket.create_connection(("127.0.0.1", 9050), timeout=0.4):
            return True
    except Exception:
        return False


def _http_json(url: str, timeout: int = 8):
    use_tor = _is_tor_active()
    if use_tor:
        try:
            r = subprocess.run(
                ["curl", "-fsSL", "--max-time", str(timeout), "--socks5-hostname", "127.0.0.1:9050",
                 "-H", "User-Agent: CyberDeckOS-CyberUnmask/1.0", url],
                capture_output=True, text=True, timeout=timeout + 2
            )
            if r.returncode == 0 and r.stdout.strip():
                return json.loads(r.stdout)
        except Exception:
            return None
    try:
        req = urllib.request.Request(url, headers={"User-Agent": "CyberDeckOS-CyberUnmask/1.0", "Accept": "application/json"})
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            return json.loads(resp.read().decode("utf-8", errors="replace"))
    except Exception:
        return None


def _parse_ripe_whois(w: dict) -> dict:
    out = {
        "rir": "GLOBAL RIR", "org": "", "netname": "", "country": "",
        "address": [], "phone": "", "emails": [], "maintainers": [], "descr": []
    }
    if not isinstance(w, dict):
        return out
    data = w.get("data") or {}
    auths = data.get("authorities") or []
    if auths:
        out["rir"] = str(auths[0]).upper()
    for grp in (data.get("records") or []) + (data.get("irr_records") or []):
        if not isinstance(grp, list):
            continue
        for kv in grp:
            k = str((kv or {}).get("key", "")).lower()
            v = str((kv or {}).get("value", "")).strip()
            if not v:
                continue
            if not out["netname"] and k in ("netname", "net-name"):
                out["netname"] = v
            elif not out["org"] and k in ("org-name", "orgname", "organization"):
                out["org"] = v
            elif k == "descr" and v not in out["descr"] and len(out["descr"]) < 3:
                out["descr"].append(v)
            elif k in ("address", "city", "stateprov") and v not in out["address"] and len(out["address"]) < 4:
                out["address"].append(v)
            elif not out["country"] and k == "country":
                out["country"] = v.upper()
            elif not out["phone"] and k in ("phone", "orgabusephone"):
                out["phone"] = v
            elif k in ("abuse-mailbox", "orgabuseemail", "e-mail") and v not in out["emails"]:
                out["emails"].append(v)
            elif k == "mnt-by" and v not in out["maintainers"] and len(out["maintainers"]) < 3:
                out["maintainers"].append(v)
    if not out["org"] and out["descr"]:
        out["org"] = out["descr"][0]
    return out


def unmask_ip_leads(ip: str) -> dict:
    ip = ip.strip()
    if not IPV4_RE.fullmatch(ip):
        return {"ok": False, "error": f"Invalid IPv4 address: {ip}"}

    rev_arpa = ".".join(reversed(ip.split("."))) + ".in-addr.arpa"
    urls = {
        "geo": f"https://ipwho.is/{ip}",
        "ptr": f"https://dns.google/resolve?name={rev_arpa}&type=PTR",
        "net": f"https://stat.ripe.net/data/network-info/data.json?resource={ip}",
        "abuse": f"https://stat.ripe.net/data/abuse-contact-finder/data.json?resource={ip}",
        "whois": f"https://stat.ripe.net/data/whois/data.json?resource={ip}",
        "shodan": f"https://internetdb.shodan.io/{ip}",
        "onionoo": f"https://onionoo.torproject.org/summary?search={ip}",
        "sans": f"https://isc.sans.edu/api/ip/{ip}?json",
    }

    res = {}
    with concurrent.futures.ThreadPoolExecutor(max_workers=8) as ex:
        futs = {ex.submit(_http_json, u, 8): k for k, u in urls.items()}
        for f in concurrent.futures.as_completed(futs):
            res[futs[f]] = f.result()

    geo = res.get("geo") or {}
    conn = geo.get("connection") or {}
    net = (res.get("net") or {}).get("data") or {}
    whois = _parse_ripe_whois(res.get("whois") or {})
    shodan = res.get("shodan") or {}
    onion = res.get("onionoo") or {}
    sans = (res.get("sans") or {}).get("ip") or {}

    ptr = "No Reverse PTR Record"
    for ans in (res.get("ptr") or {}).get("Answer") or []:
        if ans.get("type") == 12 and ans.get("data"):
            ptr = str(ans["data"]).rstrip(".")
            break

    asn_num = conn.get("asn") or ((net.get("asns") or [""])[0])
    upstreams = []
    if asn_num:
        nb = _http_json(f"https://stat.ripe.net/data/asn-neighbours/data.json?resource=AS{asn_num}", 6) or {}
        upstreams = [f"AS{n['asn']}" for n in ((nb.get("data") or {}).get("neighbours") or []) if n.get("type") == "left"][:5]

    # Secondary pivot: Certificate Transparency SANs if PTR or Shodan exposes a hostname!
    hostnames = list(shodan.get("hostnames") or [])
    if ptr != "No Reverse PTR Record" and "." in ptr and ptr not in hostnames:
        hostnames.insert(0, ptr)
    ct_pivots = []
    if hostnames:
        pivot_dom = ".".join(hostnames[0].split(".")[-2:])
        ct_raw = _http_json(f"https://crt.sh/?q=%25.{urllib.parse.quote(pivot_dom)}&output=json", 7)
        if isinstance(ct_raw, list):
            seen_ct = set()
            for row in ct_raw[:40]:
                for nm in str(row.get("name_value", "")).splitlines():
                    nm = nm.strip().lstrip("*.")
                    if nm and nm not in seen_ct:
                        seen_ct.add(nm)
                        ct_pivots.append(nm)
                if len(ct_pivots) >= 10:
                    break

    isp = conn.get("isp") or conn.get("org") or whois["org"] or "Unknown ISP"
    ports = list(shodan.get("ports") or [])
    cpes = list(shodan.get("cpes") or [])
    tags = list(shodan.get("tags") or [])
    vulns = list(shodan.get("vulns") or [])
    tor_relays = onion.get("relays") or []
    abuse_emails = list(dict.fromkeys(
        list(((res.get("abuse") or {}).get("data") or {}).get("abuse_contacts") or []) + whois["emails"]
    ))

    # Classify obfuscation layer honestly & accurately
    low_meta = f"{isp} {whois['org']} {whois['netname']} {ptr} {' '.join(tags)} {' '.join(cpes)}".lower()
    is_tor = bool(tor_relays)
    exposed_router_ports = sorted(set(ports).intersection(ROUTER_PORTS))
    is_vpn_or_vps = any(k in low_meta for k in VPN_KEYWORDS) or ("cloud" in tags) or ("vpn" in tags)
    is_compromised_router = bool(exposed_router_ports) or any(k in low_meta for k in ("mikrotik", "routeros", "openwrt", "huawei", "zte", "tp-link", "d-link", "dsl", "cable", "pppoe", "dynamic"))

    if is_tor:
        obf_class = "TOR ANONYMIZER EXIT RELAY (Last-Hop Exit — Real Origin Hidden Inside Tor Circuit)"
        unmask_strategy = [
            "1. Tor onion routing cannot be decrypted externally; NEVER attempt unauthorized relay intrusion.",
            "2. Pivot on application-layer artifacts: TLS JA3/JA4 fingerprints, HTTP header order, cookies, account reuse, and timezone activity bursts.",
            "3. Correlate server logs across non-Tor sessions (VPN/Tor-drop moments) using Tab 2 (WAF Log Correlator).",
            f"4. Document Tor Relay '{tor_relays[0].get('n', 'Relay')}' (FP {tor_relays[0].get('f', '')[:16]}) & exact UTC timestamps for CERT/INTERPOL."
        ]
    elif is_compromised_router and not is_vpn_or_vps:
        obf_class = f"LIKELY COMPROMISED ROUTER / RESIDENTIAL BOTNET NODE (Exposed Router Ports: {exposed_router_ports or 'Dynamic Broadband'})"
        unmask_strategy = [
            "1. This IP belongs to a residential/broadband subscriber whose router/IoT device may be hijacked as a botnet proxy.",
            "2. Do NOT counter-attack this IP (the owner is likely an innocent victim!).",
            f"3. Notify ISP Abuse Desk ({', '.join(abuse_emails) or whois['rir']}) to inspect compromised CPE/router & notify the subscriber.",
            "4. Check Shodan CVEs/hostnames and correlate C2 callback IPs from target firewall/PCAP captures to find the true botnet controller."
        ]
    elif is_vpn_or_vps:
        obf_class = "COMMERCIAL VPN / CLOUD VPS / BULLETPROOF PROXY INFRASTRUCTURE"
        unmask_strategy = [
            f"1. Confirmed commercial hosting/VPN custodian: {whois['org'] or isp} (AS{asn_num or '?'} / BGP {net.get('prefix') or 'CIDR'}).",
            f"2. Issue an immediate Lawful Data Preservation Request to {', '.join(abuse_emails) or whois['rir']} citing exact UTC timestamps to freeze VPS billing, KYC, crypto/card payment logs, and SSH/API management login IPs.",
            f"3. Pivot across exposed Shodan Hostnames ({', '.join(hostnames[:4]) or 'none'}) & CT SANs ({', '.join(ct_pivots[:4]) or 'none'}) to find un-masked staging domains owned by the same operator.",
            f"4. Escalate upstream via BGP Transit Carriers ({', '.join(upstreams) or 'RIR Upstream'}) if the local VPS host is non-responsive."
        ]
    else:
        obf_class = "DIRECT ROUTED ISP / ENTERPRISE / BROADBAND ORIGIN"
        unmask_strategy = [
            f"1. Direct routed origin under {whois['org'] or isp} ({whois['rir']}, AS{asn_num or '?'}).",
            f"2. Preserve exact UTC attack timestamps & source TCP/UDP ports, then file formal Law-Enforcement Subpoena / WDCD to {', '.join(abuse_emails) or whois['rir']} for CGNAT/DHCP subscriber attribution.",
            "3. Cross-reference reverse PTR, Shodan ports/CVEs, and passive DNS history for linked domains."
        ]

    return {
        "ok": True,
        "ip": ip,
        "timestamp_utc": datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC"),
        "tor_opsec_shield": _is_tor_active(),
        "classification": obf_class,
        "is_tor": is_tor,
        "is_vpn_or_vps": is_vpn_or_vps,
        "is_compromised_router": is_compromised_router,
        "location": {
            "city": geo.get("city", ""),
            "region": geo.get("region", ""),
            "country": geo.get("country", "") or whois["country"],
            "timezone": (geo.get("timezone") or {}).get("id", ""),
            "lat": geo.get("latitude"),
            "lon": geo.get("longitude"),
        },
        "isp": isp,
        "asn": f"AS{asn_num}" if asn_num else "N/A",
        "bgp_prefix": net.get("prefix") or "N/A",
        "upstreams": upstreams,
        "whois": whois,
        "abuse_emails": abuse_emails,
        "ptr": ptr,
        "shodan": {"ports": ports, "cpes": cpes, "tags": tags, "vulns": vulns, "hostnames": hostnames},
        "tor_relay": tor_relays[0] if tor_relays else None,
        "ct_pivots": ct_pivots,
        "sans": {"attacks": sans.get("attacks") or 0, "packets": sans.get("count") or 0, "asname": sans.get("asname") or ""},
        "unmask_strategy": unmask_strategy,
    }


def correlate_access_log(log_path: str) -> str:
    """Analyze Apache/Nginx/Cloudflare/JSON access logs for UTC timezone heatmap & multi-IP VPN-drop session leads."""
    p = Path(log_path)
    if not p.is_file():
        return f"[ERROR] File not found: {log_path}"
    ip_counts = Counter()
    hour_counts = Counter()
    ua_to_ips = defaultdict(set)
    ip_paths = defaultdict(Counter)
    ts_re = re.compile(r"(\d{2}):\d{2}:\d{2}")
    ua_re = re.compile(r'"([^"]{12,180})"\s*$')
    lines_read = 0
    with p.open("r", encoding="utf-8", errors="ignore") as f:
        for ln in f:
            lines_read += 1
            if lines_read > 50000:
                break
            m_ip = IPV4_RE.search(ln)
            if not m_ip:
                continue
            ip = m_ip.group(1)
            ip_counts[ip] += 1
            m_hr = ts_re.search(ln)
            if m_hr:
                hour_counts[int(m_hr.group(1))] += 1
            m_ua = ua_re.search(ln.strip())
            if m_ua:
                ua_to_ips[m_ua.group(1)[:90]].add(ip)
            m_req = re.search(r'"(?:GET|POST|PUT|HEAD)\s+([^\s"]{1,80})', ln)
            if m_req:
                ip_paths[ip][m_req.group(1)] += 1

    out = [
        "========================================================================",
        f"  CYBERUNMASK // LOG TIMEZONE & VPN-DROP CORRELATION ({p.name})",
        f"  Lines Analyzed: {lines_read:,}  |  Unique IPs: {len(ip_counts):,}",
        "========================================================================",
        "\n[01] TOP ACTIVE SOURCE IPs:",
    ]
    for ip, cnt in ip_counts.most_common(12):
        top_p = ", ".join(k for k, _ in ip_paths[ip].most_common(3))
        out.append(f"  • {ip:<16} {cnt:>6} reqs  |  Targets: {top_p or '/'}")

    out.append("\n[02] UTC ACTIVITY-HOUR HEATMAP (Estimates Attacker Real Local Working Timezone):")
    peak_hr = hour_counts.most_common(1)[0][0] if hour_counts else None
    max_v = max(hour_counts.values()) if hour_counts else 1
    for hr in range(24):
        c = hour_counts.get(hr, 0)
        bar = "█" * int((c / max_v) * 24) if c else "·"
        out.append(f"  {hr:02d}:00 UTC | {bar:<24} ({c})")
    if peak_hr is not None:
        est_offset = (14 - peak_hr) % 24
        if est_offset > 12:
            est_offset -= 24
        out.append(f"  => Peak UTC Activity: {peak_hr:02d}:00 UTC -> Estimated Operator Local Timezone around UTC{est_offset:+d} (assuming 14:00 peak work hour).")

    out.append("\n[03] POTENTIAL VPN-DROP / MULTI-IP SAME-FINGERPRINT LEADS (Same Rare User-Agent Across Multiple IPs):")
    leads = [(ua, sorted(ips)) for ua, ips in ua_to_ips.items() if 2 <= len(ips) <= 8]
    if leads:
        for ua, ips in leads[:10]:
            out.append(f"  ⚠ {len(ips)} IPs share exact UA -> {', '.join(ips)}")
            out.append(f"     UA: {ua}")
    else:
        out.append("  No multi-IP User-Agent correlation clusters detected in this log slice.")
    return "\n".join(out)


def format_attribution_report(d: dict) -> str:
    if not d.get("ok"):
        return f"[ERROR] {d.get('error', 'Unknown error')}"
    w = d["whois"]
    loc = d["location"]
    sh = d["shodan"]
    lines = [
        "========================================================================",
        f"  29 CYBERUNMASK // LAWFUL VPN, PROXY & ROUTER ATTRIBUTION REPORT v{APP_VERSION}",
        f"  Generated : {d['timestamp_utc']}  |  Investigator OPSEC: {'TOR MASKED' if d['tor_opsec_shield'] else 'PASSIVE ZERO-CONTACT'}",
        "========================================================================",
        f"TARGET IP      : {d['ip']}",
        f"OBFUSCATION    : {d['classification']}",
        f"REVERSE PTR    : {d['ptr']}",
        f"REAL GEO/GPS   : {', '.join(x for x in (loc['city'], loc['region'], loc['country']) if x) or 'Global'} | GPS: {loc['lat']}, {loc['lon']} ({loc['timezone'] or 'UTC'})",
        f"ISP / ASN      : {d['isp']} ({d['asn']})",
        f"RIR CUSTODIAN  : {w['org'] or d['isp']} [{w['netname'] or 'CIDR'}] ({w['rir']})",
        f"CORP ADDRESS   : {', '.join(w['address']) or w['country'] or 'Registered in RIR'}",
        f"MAINTAINERS    : {', '.join(w['maintainers']) or 'N/A'}",
        f"BGP / TRANSITS : {d['bgp_prefix']}  |  Upstreams: {', '.join(d['upstreams']) or 'Direct Peer'}",
        f"ABUSE CONTACTS : {', '.join(d['abuse_emails']) or 'Query RIR Abuse Desk'}  |  Phone: {w['phone'] or 'Use Abuse Email'}",
        f"SHODAN PORTS   : {', '.join(map(str, sh['ports'])) or 'None exposed (Firewalled / Egress-only)'}",
        f"SHODAN HOSTS   : {', '.join(sh['hostnames'][:6]) or 'None'}",
        f"SHODAN CPE/CVE : CPEs: {', '.join(sh['cpes'][:4]) or 'None'} | CVEs: {', '.join(sh['vulns'][:6]) or '0'}",
        f"CT LOG PIVOTS  : {', '.join(d['ct_pivots'][:8]) or 'None discovered via PTR domain'}",
        f"SANS DSHIELD   : {d['sans']['attacks']} attacks / {d['sans']['packets']} packets ({d['sans']['asname'] or d['isp']})",
    ]
    if d.get("tor_relay"):
        tr = d["tor_relay"]
        lines.append(f"TOR ONIONOO    : Relay '{tr.get('n')}' | FP: {tr.get('f')} | Running: {tr.get('r')}")
    lines.append("\n--- LAWFUL UNMASKING & PIVOT STRATEGY ---")
    lines.extend(d["unmask_strategy"])
    raw = "\n".join(lines)
    digest = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    return raw + f"\n\n[CHAIN-OF-CUSTODY SHA-256] {digest}\n"


def generate_preservation_notice(d: dict, target_site: str = "") -> str:
    w = d["whois"]
    abuse_to = ", ".join(d["abuse_emails"]) or f"{w['rir']} Abuse Desk"
    body = f"""========================================================================
URGENT LAWFUL DATA PRESERVATION & SUBPOENA ESCALATION BRIEF
Generated by CyberDeckOS PROFESSIONAL // 29 CyberUnmask v{APP_VERSION}
========================================================================
TO CUSTODIAN / ABUSE DESK : {w['org'] or d['isp']} ({abuse_to})
RIR AUTHORITY / BGP CIDR  : {w['rir']} | {d['asn']} | {d['bgp_prefix']}
UPSTREAM TRANSIT CARRIERS : {', '.join(d['upstreams']) or 'Verify BGP Peers'}
SUBJECT SOURCE IP         : {d['ip']} (PTR: {d['ptr']})
CLASSIFICATION            : {d['classification']}
AFFECTED TARGET WEBSITE   : {target_site or 'Specify Protected Website / Incident Ref'}
UTC INCIDENT TIMESTAMP    : {d['timestamp_utc']}

LEGAL PRESERVATION REQUEST (7-90 DAY EPHEMERAL LOG FREEZE):
Under applicable cybercrime laws (Budapest Convention Art. 16, Philippines
RA 10175 Cybercrime Prevention Act, 18 U.S.C. 2703(f), EU NIS2), please
immediately preserve all subscriber KYC, billing/payment records, DHCP/CGNAT
port translations, VPN/VPS session assignment logs, and management SSH/API
login IPs associated with {d['ip']} around {d['timestamp_utc']}, pending formal
law-enforcement subpoena / Warrant to Disclose Computer Data (WDCD) / MLAT.

AUTHORITY SUBMISSION CHANNELS:
  • DICT CERT-PH : cert.gov.ph / report@cert.gov.ph
  • PNP-ACG      : acg.pnp.gov.ph
  • NBI-CCD      : nbi.gov.ph
  • CISA / IC3   : cisa.gov/report / ic3.gov
  • INTERPOL     : National Central Bureau Cybercrime Desk
========================================================================
"""
    sha = hashlib.sha256(body.encode("utf-8")).hexdigest()
    return body + f"EVIDENCE SHA-256 SEAL: {sha}\n"


def run_gui() -> int:
    from PyQt6.QtCore import QObject, Qt, pyqtSignal
    from PyQt6.QtGui import QIcon
    from PyQt6.QtWidgets import (
        QApplication, QFileDialog, QHBoxLayout, QLabel, QLineEdit,
        QMainWindow, QPushButton, QTabWidget, QTextEdit, QVBoxLayout, QWidget,
    )

    class Sig(QObject):
        done_ip = pyqtSignal(dict)
        done_log = pyqtSignal(str)

    class CyberUnmaskWin(QMainWindow):
        def __init__(self):
            super().__init__()
            pal = load_live_theme()
            self.setWindowTitle(f"29 CyberUnmask — Lawful VPN / Proxy / Router Attribution Lab v{APP_VERSION}")
            self.resize(1020, 690)
            self.sig = Sig()
            self.sig.done_ip.connect(self._on_ip)
            self.sig.done_log.connect(self._on_log)
            self.last_data = None

            cw = QWidget()
            self.setCentralWidget(cw)
            root = QVBoxLayout(cw)
            root.setContentsMargins(12, 10, 12, 10)
            root.setSpacing(8)

            hdr = QLabel("◈ 29 CYBERUNMASK // LAWFUL VPN, PROXY, TOR & COMPROMISED ROUTER ATTRIBUTION LAB")
            hdr.setStyleSheet(f"color:{pal['primary']};font-weight:800;font-size:13px;")
            sub = QLabel("Zero-Contact Multi-Registry Pivot (RIPEstat WHOIS/BGP/Upstreams • Shodan • Tor Onionoo • crt.sh • SANS) + Log Timezone/VPN-Drop Correlator")
            sub.setStyleSheet(f"color:{pal['secondary']};font-size:11px;")
            root.addWidget(hdr)
            root.addWidget(sub)

            tabs = QTabWidget()
            root.addWidget(tabs, 1)

            # Tab 1: IP Pivot & Obfuscation Unmasker
            t1 = QWidget()
            l1 = QVBoxLayout(t1)
            r1 = QHBoxLayout()
            self.ip_in = QLineEdit()
            self.ip_in.setPlaceholderText("Enter Attacker / VPN / Proxy / Router IPv4 (e.g. 79.124.59.78)")
            self.tgt_in = QLineEdit()
            self.tgt_in.setPlaceholderText("Target Website (optional, for CERT notice)")
            btn_go = QPushButton("🔍 ANALYZE & PIVOT")
            btn_go.clicked.connect(self._run_ip)
            self.ip_in.returnPressed.connect(self._run_ip)
            r1.addWidget(self.ip_in, 2)
            r1.addWidget(self.tgt_in, 1)
            r1.addWidget(btn_go)
            l1.addLayout(r1)

            self.out_ip = QTextEdit()
            self.out_ip.setReadOnly(True)
            self.out_ip.setPlainText("Enter any live attacking IPv4 address to classify VPN / Tor / Compromised Router infrastructure, pivot across RIR WHOIS, BGP Upstreams, Shodan & Certificate Transparency SANs, and generate a Lawful Preservation Notice.")
            l1.addWidget(self.out_ip, 1)
            tabs.addTab(t1, "01 // VPN & Proxy Pivot")

            # Tab 2: Log Timezone & VPN-Drop Correlator
            t2 = QWidget()
            l2 = QVBoxLayout(t2)
            r2 = QHBoxLayout()
            btn_pick = QPushButton("📂 LOAD APACHE / NGINX / CLOUDFLARE ACCESS LOG")
            btn_pick.clicked.connect(self._pick_log)
            r2.addWidget(btn_pick)
            r2.addStretch(1)
            l2.addLayout(r2)
            self.out_log = QTextEdit()
            self.out_log.setReadOnly(True)
            self.out_log.setPlainText("Load a web server or WAF access log to build a 24-hour UTC activity heatmap (estimating operator local timezone) and detect VPN-drop / multi-IP fingerprint clusters.")
            l2.addWidget(self.out_log, 1)
            tabs.addTab(t2, "02 // Log & VPN-Drop Correlator")

            # Tab 3: Lawful Preservation & Subpoena Notice
            t3 = QWidget()
            l3 = QVBoxLayout(t3)
            r3 = QHBoxLayout()
            btn_save = QPushButton("💾 EXPORT SIGNED CERT / SUBPOENA DOSSIER (.TXT)")
            btn_save.clicked.connect(self._export_notice)
            r3.addWidget(btn_save)
            r3.addStretch(1)
            l3.addLayout(r3)
            self.out_notice = QTextEdit()
            self.out_notice.setReadOnly(True)
            self.out_notice.setPlainText("Run an IP analysis in Tab 01 first to auto-populate a SHA-256-sealed Law-Enforcement Data Preservation & Subpoena Brief.")
            l3.addWidget(self.out_notice, 1)
            tabs.addTab(t3, "03 // CERT Preservation Notice")

            self.setStyleSheet(f"""
                QMainWindow, QWidget {{ background: {pal['bg']}; color: {pal['font']}; font-family: 'JetBrains Mono', monospace; font-size: 11px; }}
                QLineEdit, QTextEdit {{ background: {pal['bg2']}; color: {pal['font']}; border: 1px solid {pal['dim']}; border-radius: 5px; padding: 6px; }}
                QPushButton {{ background: {pal['title_bg']}; color: {pal['primary']}; border: 1px solid {pal['primary']}; border-radius: 5px; padding: 6px 12px; font-weight: 700; }}
                QPushButton:hover {{ background: {pal['dim']}; color: #ffffff; }}
                QTabWidget::pane {{ border: 1px solid {pal['dim']}; }}
                QTabBar::tab {{ background: {pal['bg2']}; color: {pal['muted']}; padding: 6px 12px; border: 1px solid {pal['dim']}; }}
                QTabBar::tab:selected {{ background: {pal['title_bg']}; color: {pal['secondary']}; border-bottom: 2px solid {pal['secondary']}; }}
            """)

        def _run_ip(self):
            ip = self.ip_in.text().strip()
            if not ip:
                return
            self.out_ip.setPlainText(f"[PIVOTING] Querying 8 authoritative OSINT registries in parallel for {ip} ...")
            threading.Thread(target=lambda: self.sig.done_ip.emit(unmask_ip_leads(ip)), daemon=True).start()

        def _on_ip(self, data: dict):
            self.last_data = data
            self.out_ip.setPlainText(format_attribution_report(data))
            if data.get("ok"):
                self.out_notice.setPlainText(generate_preservation_notice(data, self.tgt_in.text().strip()))

        def _pick_log(self):
            fp, _ = QFileDialog.getOpenFileName(self, "Select Web / WAF Access Log", str(Path.home()), "Logs (*.log *.txt *.json);;All (*)")
            if not fp:
                return
            self.out_log.setPlainText(f"[CORRELATING] Parsing {fp} ...")
            threading.Thread(target=lambda: self.sig.done_log.emit(correlate_access_log(fp)), daemon=True).start()

        def _on_log(self, txt: str):
            self.out_log.setPlainText(txt)

        def _export_notice(self):
            if not self.last_data or not self.last_data.get("ok"):
                return
            fp, _ = QFileDialog.getSaveFileName(
                self, "Save Signed CERT Preservation Notice",
                str(Path.home() / f"cyberunmask-cert-{self.last_data['ip']}.txt"), "Text (*.txt)"
            )
            if fp:
                Path(fp).write_text(self.out_notice.toPlainText(), encoding="utf-8")

    app = QApplication(sys.argv)
    app.setApplicationName("cyberdeck-unmask")
    app.setDesktopFileName("cyberdeck-unmask")
    for _ic in ("/usr/share/pixmaps/cyberdeckos-logo.png", "/usr/share/pixmaps/cyberdeckos-logo.svg"):
        if os.path.isfile(_ic):
            app.setWindowIcon(QIcon(_ic))
            break
    win = CyberUnmaskWin()
    if not app.windowIcon().isNull():
        win.setWindowIcon(app.windowIcon())
    win.show()
    return app.exec()


def main() -> int:
    args = sys.argv[1:]
    if not args or args[0] in ("gui", "--gui"):
        return run_gui()
    if args[0] == "ip" and len(args) >= 2:
        print(format_attribution_report(unmask_ip_leads(args[1])))
        return 0
    if args[0] == "log" and len(args) >= 2:
        print(correlate_access_log(args[1]))
        return 0
    if args[0] == "dossier" and len(args) >= 2:
        d = unmask_ip_leads(args[1])
        print(generate_preservation_notice(d, args[2] if len(args) >= 3 else ""))
        return 0
    print("Usage: cyberdeck-unmask [gui | ip <ipv4> | log <access.log> | dossier <ipv4> [target-domain]]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
