#!/usr/bin/env python3
"""
27 CyberSentry — Visitor Fingerprint Correlator, IP Threat Attribution & Tracking Suite v1.0.0
CyberDeckOS PROFESSIONAL v2.4.1 | Built by FuturisticSoftwares (Cabin Castle / Team White Hat)

Lawful White-Hat Cybersecurity & Digital Forensics Tooling:
- Tab 1: Zero-Contact Passive IP + Digital Fingerprint Attribution (Tor-routed when active)
         RFC 5737 / Bogon / Private / CGNAT detection, RIR WHOIS/ASN/BGP, PTR Decoder,
         Shodan InternetDB, Tor Onionoo Relay Check, SANS DShield, Blocklist.de,
         0-100 Risk Score, Signed SHA-256 CERT Dossier & Native CyberDeckOS 3D Map Pin Lock
- Tab 2: Cross-Session Digital Fingerprint Correlator (clusters sessions by FP-... across
         multiple IPs to detect VPN/Proxy/Tor hoppers & recurring devices from visitor logs)
- Tab 3: Live Host Network Connection & Tracking Tool Launchpad (NetWatch, CyberTrace, TShark,
         IFTop, NetHogs, MTR, Nmap, Whois, Dig, SSLScan, Lynis, ExifTool, Mat2)
"""
import argparse
import collections
import concurrent.futures
import hashlib
import ipaddress
import json
import os
import re
import shutil
import socket
import subprocess
import sys
import urllib.parse
from datetime import datetime, timezone

APP_VERSION = "1.0.0"
TOR_SOCKS = "127.0.0.1:9050"
NEUTRAL_UA = "Mozilla/5.0 (compatible; NeutralPassiveOSINT/1.0)"
IPV4_RE = re.compile(r"^(?:\d{1,3}\.){3}\d{1,3}$")


def is_tor_socks_alive() -> bool:
    try:
        sf = "/run/cyber-anonymous/state.json"
        if not os.path.isfile(sf):
            return False
        data = json.loads(open(sf, "r", encoding="utf-8", errors="ignore").read())
        if not data.get("active"):
            return False
        with socket.create_connection(("127.0.0.1", 9050), timeout=0.3):
            return True
    except Exception:
        return False


def classify_ip_range(ip_str: str) -> tuple[str, bool]:
    s = (ip_str or "").strip()
    if not s:
        return ("EMPTY / MISSING IP", True)
    try:
        ip_obj = ipaddress.ip_address(s)
    except ValueError:
        return ("INVALID IP FORMAT", True)
    if ip_obj.version == 4:
        test_nets = [
            ipaddress.ip_network("192.0.2.0/24"),
            ipaddress.ip_network("198.51.100.0/24"),
            ipaddress.ip_network("203.0.113.0/24"),
        ]
        for net in test_nets:
            if ip_obj in net:
                return ("RFC 5737 RESERVED DOCUMENTATION / TEST-NET IP (NOT A REAL PUBLIC PERSON)", True)
        if ip_obj in ipaddress.ip_network("100.64.0.0/10"):
            return ("RFC 6598 CARRIER-GRADE NAT (CGNAT) SHARED ADDRESS", True)
    if ip_obj.is_loopback:
        return ("LOOPBACK / LOCALHOST DEVELOPER MACHINE", True)
    if ip_obj.is_private:
        return ("PRIVATE LAN / RFC 1918 INTERNAL IP", True)
    if ip_obj.is_reserved or ip_obj.is_multicast or ip_obj.is_link_local:
        return ("RESERVED / BOGON / NON-ROUTABLE IP", True)
    return ("PUBLIC ROUTABLE INTERNET IP", False)


def passive_fetch_json(url: str, timeout: int = 7):
    use_tor = is_tor_socks_alive()
    cmd = [
        "curl", "-fsSL",
        "--max-time", str(timeout),
        "--connect-timeout", str(min(5, timeout)),
        "-A", NEUTRAL_UA,
        "-H", "Accept: application/json",
        "-H", "Referer:",
    ]
    if use_tor:
        cmd += ["--socks5-hostname", TOR_SOCKS]
    cmd.append(url)
    try:
        raw = subprocess.check_output(cmd, stderr=subprocess.DEVNULL, text=True, timeout=timeout + 3)
        return json.loads(raw)
    except Exception:
        return None


def doh_ptr(ip_str: str) -> str:
    if not IPV4_RE.match(ip_str):
        return "No Reverse PTR Record"
    arpa = ".".join(reversed(ip_str.split("."))) + ".in-addr.arpa"
    d = passive_fetch_json(f"https://dns.google/resolve?name={urllib.parse.quote(arpa)}&type=PTR", 5)
    ans = (d or {}).get("Answer") or []
    for a in ans:
        if a.get("type") == 12 and a.get("data"):
            return str(a["data"]).rstrip(".")
    return "No Reverse PTR Record"


def analyze_visitor_ip_fp(ip_str: str, fp_str: str = "") -> dict:
    ip_clean = (ip_str or "").strip()
    fp_clean = (fp_str or "").strip().upper()
    ip_class, is_non_public = classify_ip_range(ip_clean)
    tor_routed = is_tor_socks_alive()

    geo = shodan = ripe_abuse = ripe_net = onionoo = sans = blocklist = None
    ptr = "No Reverse PTR Record"
    if not is_non_public:
        with concurrent.futures.ThreadPoolExecutor(max_workers=8) as ex:
            f_geo = ex.submit(passive_fetch_json, f"https://ipwho.is/{urllib.parse.quote(ip_clean)}", 5)
            f_sho = ex.submit(passive_fetch_json, f"https://internetdb.shodan.io/{urllib.parse.quote(ip_clean)}", 5)
            f_rab = ex.submit(passive_fetch_json, f"https://stat.ripe.net/data/abuse-contact-finder/data.json?resource={urllib.parse.quote(ip_clean)}", 5)
            f_rne = ex.submit(passive_fetch_json, f"https://stat.ripe.net/data/network-info/data.json?resource={urllib.parse.quote(ip_clean)}", 5)
            f_oni = ex.submit(passive_fetch_json, f"https://onionoo.torproject.org/details?search={urllib.parse.quote(ip_clean)}", 4)
            f_san = ex.submit(passive_fetch_json, f"https://isc.sans.edu/api/ip/{urllib.parse.quote(ip_clean)}?json", 5)
            f_blk = ex.submit(passive_fetch_json, f"https://api.blocklist.de/api.php?ip={urllib.parse.quote(ip_clean)}&format=json", 4)
            f_ptr = ex.submit(doh_ptr, ip_clean)
            geo, shodan, ripe_abuse, ripe_net, onionoo, sans, blocklist, ptr = (
                f_geo.result(), f_sho.result(), f_rab.result(), f_rne.result(),
                f_oni.result(), f_san.result(), f_blk.result(), f_ptr.result()
            )

    conn = (geo or {}).get("connection") or {}
    isp = str(conn.get("isp") or conn.get("org") or ("Non-Public / Test" if is_non_public else "Unknown ISP"))
    org = str(conn.get("org") or isp)
    asn_num = conn.get("asn") or (((ripe_net or {}).get("data") or {}).get("asns") or [""])[0]
    asn = f"AS{asn_num}" if asn_num and not str(asn_num).startswith("AS") else str(asn_num or "N/A")
    bgp_prefix = str(((ripe_net or {}).get("data") or {}).get("prefix") or "N/A")
    rir = str(((ripe_abuse or {}).get("data") or {}).get("authoritative_rir") or "GLOBAL").upper()
    abuse = ((ripe_abuse or {}).get("data") or {}).get("abuse_contacts") or []
    relays = (onionoo or {}).get("relays") or []
    tor_relay = relays[0] if relays else None
    sh_ports = (shodan or {}).get("ports") or []
    sh_hosts = (shodan or {}).get("hostnames") or []
    sh_cpes = (shodan or {}).get("cpes") or []
    sh_vulns = (shodan or {}).get("vulns") or []
    sans_atks = int(((sans or {}).get("ip") or {}).get("attacks") or 0)
    bl_atks = int((blocklist or {}).get("attacks") or 0)

    hay = f"{isp} {org} {ptr}".lower()
    is_vpn = bool(tor_relay) or any(k in hay for k in ("vpn", "proxy", "mullvad", "proton", "nord", "m247", "datacamp", "cdn77", "packethub"))
    is_cloud = any(k in hay for k in ("amazon", "aws", "google", "microsoft", "azure", "digitalocean", "hetzner", "ovh", "vultr", "linode", "contabo", "oracle"))
    infra = (
        "Tor Anonymity Exit Relay (Verified Onionoo)" if tor_relay
        else ("Commercial VPN / Proxy / Anonymizer" if is_vpn
        else ("Cloud VPS / Data-Center Hosting" if is_cloud
        else ("Test / Non-Routable Range" if is_non_public else "Commercial / Residential Broadband ISP")))
    )

    risk = 0 if is_non_public else 10
    if not is_non_public:
        if tor_relay:
            risk += 25
        elif is_vpn:
            risk += 15
        if ptr == "No Reverse PTR Record":
            risk += 10
        if sans_atks > 0 or bl_atks > 0:
            risk += 40
        if sh_vulns:
            risk += 10
    risk = min(100, risk)

    lat = (geo or {}).get("latitude")
    lon = (geo or {}).get("longitude")
    loc_label = ", ".join([x for x in ((geo or {}).get("city"), (geo or {}).get("region"), (geo or {}).get("country")) if x]) or ("Reserved / Non-Public" if is_non_public else "GeoIP Undisclosed")

    report = {
        "tool": f"27 CyberSentry Visitor Fingerprint & Threat Attribution Lab v{APP_VERSION}",
        "generated_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "opsec_mode": "TOR-ROUTED ZERO-CONTACT" if tor_routed else "PASSIVE ZERO-CONTACT (Engage Anonymous Mode for Tor)",
        "ip": ip_clean,
        "fingerprint": fp_clean or "Not Provided",
        "ip_classification": ip_class,
        "is_non_public_or_test": is_non_public,
        "risk_score": risk,
        "risk_level": "HIGH" if risk >= 60 else ("MODERATE" if risk >= 30 else "LOW / BENIGN"),
        "infrastructure_class": infra,
        "location": {"label": loc_label, "lat": lat, "lon": lon},
        "isp": isp,
        "org": org,
        "asn": asn,
        "bgp_prefix": bgp_prefix,
        "rir": rir,
        "abuse_contacts": abuse,
        "ptr": ptr,
        "ptr_meaning": (
            "No Reverse PTR Record: IP lacks a verified reverse domain — common on residential routers, IoT bots, unmanaged VPSs, or residential proxies."
            if ptr == "No Reverse PTR Record"
            else f"Reverse DNS resolves to '{ptr}'."
        ),
        "tor_onionoo": {
            "nickname": tor_relay.get("nickname"),
            "fingerprint": tor_relay.get("fingerprint"),
            "contact": tor_relay.get("contact"),
            "flags": tor_relay.get("flags", []),
        } if tor_relay else None,
        "shodan": {"ports": sh_ports, "hostnames": sh_hosts, "cpes": sh_cpes, "vulns": sh_vulns},
        "threat_feeds": {"sans_attacks": sans_atks, "blocklist_attacks": bl_atks},
        "lawful_identity_notice": (
            "RFC 5737 / Non-Public IP: Not an external internet visitor."
            if is_non_public else
            "Digital fingerprints (FP-...) are anonymous device-trait hashes and public IPs resolve only to ISP/ASN infrastructure — never a private individual's legal name or street address. For confirmed cybercrimes/intrusions, preserve UTC logs & submit this SHA-256 dossier to Cybercrime Authorities (CERT-PH / PNP-ACG / NBI-CCD / FBI IC3) to issue a formal Preservation Order / Subpoena (WDCD) to the ISP/VPN Abuse Desk."
        ),
    }
    report["chain_of_custody_sha256"] = hashlib.sha256(json.dumps(report, sort_keys=True).encode("utf-8")).hexdigest()
    return report


def correlate_visitor_log(log_path: str) -> list[dict]:
    if not os.path.isfile(log_path):
        return []
    with open(log_path, "r", encoding="utf-8", errors="ignore") as fh:
        raw = fh.read().strip()
    rows = []
    if raw.startswith("{"):
        parsed = json.loads(raw)
        rows = parsed.get("recentVisitors") or parsed.get("visitors") or []
    elif raw.startswith("["):
        rows = json.loads(raw)
    else:
        for line in raw.splitlines():
            line = line.strip()
            if line:
                try:
                    rows.append(json.loads(line))
                except Exception:
                    pass

    clusters = collections.defaultdict(lambda: {
        "fingerprint": "",
        "sessions": 0,
        "ips": set(),
        "countries": set(),
        "isps": set(),
        "pages": set(),
        "devices": set(),
        "first_seen": "",
        "last_seen": "",
    })
    for r in rows:
        if not isinstance(r, dict):
            continue
        fp = str(r.get("fingerprint") or r.get("fp") or "FP-LEGACY").upper()
        c = clusters[fp]
        c["fingerprint"] = fp
        c["sessions"] += 1
        if r.get("ip"):
            c["ips"].add(str(r["ip"]))
        if r.get("country"):
            c["countries"].add(str(r["country"]))
        if r.get("isp"):
            c["isps"].add(str(r["isp"]))
        if r.get("page"):
            c["pages"].add(str(r["page"]))
        dev = " / ".join([x for x in (str(r.get("os") or ""), str(r.get("browser") or ""), str(r.get("screen") or "")) if x])
        if dev:
            c["devices"].add(dev)
        ts = str(r.get("ts") or "")
        if ts:
            if not c["first_seen"] or ts < c["first_seen"]:
                c["first_seen"] = ts
            if not c["last_seen"] or ts > c["last_seen"]:
                c["last_seen"] = ts

    out = []
    for fp, c in clusters.items():
        ips = sorted(c["ips"])
        pub_ips = [x for x in ips if not classify_ip_range(x)[1]]
        out.append({
            "fingerprint": fp,
            "sessions": c["sessions"],
            "unique_ips": len(ips),
            "multi_ip_vpn_hop": len(pub_ips) > 1,
            "ips": ips,
            "countries": sorted(c["countries"]),
            "isps": sorted(c["isps"]),
            "pages": sorted(c["pages"]),
            "devices": sorted(c["devices"])[:4],
            "first_seen": c["first_seen"],
            "last_seen": c["last_seen"],
        })
    out.sort(key=lambda x: (int(x["multi_ip_vpn_hop"]), x["sessions"]), reverse=True)
    return out


def format_report_text(r: dict) -> str:
    loc = r.get("location") or {}
    sh = r.get("shodan") or {}
    tf = r.get("threat_feeds") or {}
    lines = [
        "==============================================================================",
        f"  27 CYBERSENTRY — VISITOR FINGERPRINT & THREAT ATTRIBUTION DOSSIER v{APP_VERSION}",
        "==============================================================================",
        f"  GENERATED UTC  : {r.get('generated_utc')}",
        f"  OPSEC MODE     : {r.get('opsec_mode')}",
        f"  IP ADDRESS     : {r.get('ip')}  [{r.get('ip_classification')}]",
        f"  FINGERPRINT    : {r.get('fingerprint')}",
        f"  RISK SCORE     : {r.get('risk_score')}/100 ({r.get('risk_level')})",
        f"  INFRA CLASS    : {r.get('infrastructure_class')}",
        f"  LOCATION       : {loc.get('label')} ({loc.get('lat')}, {loc.get('lon')})",
        f"  ISP / ORG / AS : {r.get('isp')} | {r.get('org')} ({r.get('asn')})",
        f"  BGP / RIR      : {r.get('bgp_prefix')} [{r.get('rir')}]",
        f"  ABUSE DESK     : {', '.join(r.get('abuse_contacts') or []) or 'Query RIR WHOIS'}",
        f"  REVERSE PTR    : {r.get('ptr')}",
        f"  PTR DECODER    : {r.get('ptr_meaning')}",
    ]
    if r.get("tor_onionoo"):
        t = r["tor_onionoo"]
        lines.append(f"  TOR ONIONOO    : Relay '{t['nickname']}' | Contact: {t['contact']} | Flags: {', '.join(t['flags'])}")
    if sh.get("ports") or sh.get("hostnames") or sh.get("vulns"):
        lines.append(f"  SHODAN PASSIVE : Ports={sh.get('ports')} | Hosts={sh.get('hostnames')} | CPEs={sh.get('cpes')} | CVEs={sh.get('vulns')}")
    lines += [
        f"  ABUSE FEEDS    : SANS DShield {tf.get('sans_attacks', 0)} atks | Blocklist.de {tf.get('blocklist_attacks', 0)} atks",
        f"  LAWFUL SCOPE   : {r.get('lawful_identity_notice')}",
        f"  CUSTODY SHA256 : {r.get('chain_of_custody_sha256')}",
        "==============================================================================",
    ]
    return "\n".join(lines)


def open_in_cyberdeck_3d_map(lat, lon, label: str):
    launcher = "/opt/cyberdeck/world-3d/launch-world-3d.sh"
    if not os.path.isfile(launcher):
        launcher = shutil.which("cyberdeck-world") or ""
    if launcher:
        subprocess.Popen([launcher, "--pin", str(lat), str(lon), label, "openfreemap3d"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        return True
    return False


def launch_gui():
    from PyQt6.QtCore import QThread, pyqtSignal
    from PyQt6.QtGui import QIcon
    from PyQt6.QtWidgets import (
        QApplication, QFileDialog, QHBoxLayout, QLabel, QLineEdit,
        QMainWindow, QPushButton, QTabWidget, QTextEdit, QVBoxLayout, QWidget,
    )

    class TraceThread(QThread):
        done = pyqtSignal(dict)
        def __init__(self, ip: str, fp: str):
            super().__init__()
            self.ip = ip
            self.fp = fp
        def run(self):
            self.done.emit(analyze_visitor_ip_fp(self.ip, self.fp))

    class CyberSentryWindow(QMainWindow):
        def __init__(self):
            super().__init__()
            self.setWindowTitle(f"27 CyberSentry — Visitor Fingerprint & Threat Attribution Lab v{APP_VERSION}")
            self.resize(1060, 730)
            self.last_report = None
            self.setStyleSheet("""
                QMainWindow, QWidget { background: #040b14; color: #dcf6ff; font-family: 'JetBrains Mono', monospace; }
                QTabWidget::pane { border: 1px solid #1b5e78; border-radius: 6px; padding: 8px; }
                QTabBar::tab { background: #071726; color: #90cce0; padding: 8px 16px; border: 1px solid #144960; margin-right: 4px; border-top-left-radius: 6px; border-top-right-radius: 6px; }
                QTabBar::tab:selected { background: #0e2e44; color: #7effc6; border-color: #2ef2a4; font-weight: bold; }
                QLineEdit { background: #081526; border: 1px solid #1e6c88; border-radius: 6px; padding: 8px; color: #e8fcff; font-size: 13px; }
                QPushButton { background: #0b2438; border: 1px solid #2cd8ff; border-radius: 6px; padding: 8px 13px; color: #8af4ff; font-weight: bold; }
                QPushButton:hover { background: #143d5c; }
                QPushButton#ok { border-color: #2ef2a4; color: #8dffcf; background: #092c22; }
                QTextEdit { background: #020810; border: 1px solid #164961; border-radius: 8px; padding: 10px; color: #c7f0ff; font-size: 12px; }
            """)

            root = QWidget()
            lay = QVBoxLayout(root)
            tor_on = is_tor_socks_alive()
            hdr = QLabel(
                "🛡 CYBERSENTRY OPSEC: TOR ZERO-TRACE SHIELD ACTIVE (127.0.0.1:9050)"
                if tor_on else
                "🛡 CYBERSENTRY OPSEC: PASSIVE ZERO-CONTACT MODE (Start CYBER // ANONYMOUS MODE for Tor Routing)"
            )
            hdr.setStyleSheet(
                "padding: 8px; border-radius: 6px; font-weight: bold; "
                + ("background: #083024; border: 1px solid #2ef2a4; color: #7effc6;" if tor_on else "background: #2b2108; border: 1px solid #ffb648; color: #ffd98e;")
            )
            lay.addWidget(hdr)

            tabs = QTabWidget()
            lay.addWidget(tabs, 1)

            # TAB 1: IP + Fingerprint Passive Attribution
            t1 = QWidget()
            l1 = QVBoxLayout(t1)
            r1 = QHBoxLayout()
            self.ip_in = QLineEdit()
            self.ip_in.setPlaceholderText("Visitor / Attacker IP (e.g. 1.234.27.159 or 203.0.113.55)")
            self.fp_in = QLineEdit()
            self.fp_in.setPlaceholderText("Optional Fingerprint ID (e.g. FP-45CA31C3315A)")
            btn_go = QPushButton("🔍 ANALYZE IP & FP")
            btn_go.setObjectName("ok")
            btn_go.clicked.connect(self.run_ip_fp)
            r1.addWidget(self.ip_in, 2)
            r1.addWidget(self.fp_in, 2)
            r1.addWidget(btn_go)
            l1.addLayout(r1)

            r1b = QHBoxLayout()
            self.btn_map = QPushButton("🏙 OPEN IN CYBERDECK 3D MAP")
            self.btn_map.setObjectName("ok")
            self.btn_map.setEnabled(False)
            self.btn_map.clicked.connect(self.open_3d)
            self.btn_exp = QPushButton("📄 EXPORT SIGNED CERT BRIEF")
            self.btn_exp.setEnabled(False)
            self.btn_exp.clicked.connect(self.export_brief)
            r1b.addWidget(self.btn_map)
            r1b.addWidget(self.btn_exp)
            r1b.addStretch(1)
            l1.addLayout(r1b)

            self.t1_out = QTextEdit()
            self.t1_out.setReadOnly(True)
            self.t1_out.setPlainText(
                "Enter any Visitor IP and/or Digital Fingerprint (FP-...) to run lawful passive attribution:\n"
                "• Instant RFC 5737 / Bogon / Private / CGNAT check\n"
                "• RIR WHOIS, ASN, BGP, Abuse Desk, PTR Decoder, Tor Onionoo, Shodan InternetDB, SANS DShield & Blocklist.de\n"
                "• Zero direct contact with the target IP; opens coordinates strictly in CyberDeckOS 3D Maps.\n"
            )
            l1.addWidget(self.t1_out, 1)
            tabs.addTab(t1, "🔍 IP + Fingerprint Attribution")

            # TAB 2: Cross-Session Fingerprint Correlator
            t2 = QWidget()
            l2 = QVBoxLayout(t2)
            r2 = QHBoxLayout()
            btn_load = QPushButton("📂 LOAD VISITOR TELEMETRY LOG (.json / .jsonl)")
            btn_load.setObjectName("ok")
            btn_load.clicked.connect(self.load_log)
            r2.addWidget(btn_load)
            r2.addStretch(1)
            l2.addLayout(r2)
            self.t2_out = QTextEdit()
            self.t2_out.setReadOnly(True)
            self.t2_out.setPlainText("Load your visitor-telemetry.json (from FS-VAULT Studio) to cluster repeat visitors by Digital Fingerprint (FP-...) and automatically spot multi-IP VPN/Tor hoppers.")
            l2.addWidget(self.t2_out, 1)
            tabs.addTab(t2, "🧬 Fingerprint Correlator (VPN-Hop Detector)")

            # TAB 3: Live Host Connection & Tracking Launchpad
            t3 = QWidget()
            l3 = QVBoxLayout(t3)
            r3 = QHBoxLayout()
            for lbl, cmd in [
                ("🛰 Refresh Live Sockets", None),
                ("⚡ Launch NetWatch", ["konsole", "-e", "/usr/local/bin/cyberdeck-netwatch"]),
                ("🔍 Launch CyberTrace OSINT", ["/usr/local/bin/cyberdeck-trace", "--gui"]),
                ("📡 Launch TShark", ["konsole", "-e", "sudo", "tshark"]),
                ("🌐 Launch IFTop", ["konsole", "-e", "sudo", "iftop"]),
                ("🔥 Launch NetHogs", ["konsole", "-e", "sudo", "nethogs"]),
            ]:
                b = QPushButton(lbl)
                if cmd is None:
                    b.setObjectName("ok")
                    b.clicked.connect(self.refresh_sockets)
                else:
                    b.clicked.connect(lambda _c=False, c=cmd: subprocess.Popen(c, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL))
                r3.addWidget(b)
            l3.addLayout(r3)
            self.t3_out = QTextEdit()
            self.t3_out.setReadOnly(True)
            l3.addWidget(self.t3_out, 1)
            tabs.addTab(t3, "🛰 Live Connections & Tracking Suite")

            self.refresh_sockets()
            self.setCentralWidget(root)

        def run_ip_fp(self):
            ip_v = self.ip_in.text().strip()
            fp_v = self.fp_in.text().strip()
            if not ip_v:
                return
            self.t1_out.setPlainText(f"[CYBERSENTRY] Running passive zero-contact attribution for {ip_v} ({fp_v or 'no FP'})...")
            self.worker = TraceThread(ip_v, fp_v)
            self.worker.done.connect(self.on_trace_done)
            self.worker.start()

        def on_trace_done(self, r: dict):
            self.last_report = r
            self.t1_out.setPlainText(format_report_text(r))
            loc = r.get("location") or {}
            self.btn_map.setEnabled(loc.get("lat") is not None and loc.get("lon") is not None)
            self.btn_exp.setEnabled(True)

        def open_3d(self):
            if not self.last_report:
                return
            loc = self.last_report.get("location") or {}
            open_in_cyberdeck_3d_map(loc.get("lat"), loc.get("lon"), f"VISITOR: {self.last_report.get('ip')} ({self.last_report.get('fingerprint')})")

        def export_brief(self):
            if not self.last_report:
                return
            out_dir = "/tmp/cyberdeck-opsec-ram" if os.path.isdir("/tmp/cyberdeck-opsec-ram") else os.path.expanduser("~/CyberSentry-Reports")
            os.makedirs(out_dir, exist_ok=True)
            ts = datetime.now(timezone.utc).strftime("%Y%m%d-%H%M%S")
            p = os.path.join(out_dir, f"cybersentry-{self.last_report.get('ip', 'ip').replace(':', '_')}-{ts}.txt")
            with open(p, "w", encoding="utf-8") as fh:
                fh.write(format_report_text(self.last_report) + "\n")
            self.t1_out.append(f"\n[SAVED] Signed CERT Brief -> {p}")

        def load_log(self):
            fp, _ = QFileDialog.getOpenFileName(self, "Select Visitor Telemetry Log (.json / .jsonl)")
            if not fp:
                return
            clusters = correlate_visitor_log(fp)
            lines = [f"Loaded {len(clusters)} unique digital fingerprint clusters from {fp}:\n"]
            for c in clusters[:80]:
                hop = "  [⚠ MULTI-IP / VPN HOPPER!]" if c["multi_ip_vpn_hop"] else ""
                lines.append(
                    f"• {c['fingerprint']} | {c['sessions']} visits | {c['unique_ips']} IP(s){hop}\n"
                    f"  IPs      : {', '.join(c['ips'][:8])}\n"
                    f"  Countries: {', '.join(c['countries'][:5])} | ISPs: {', '.join(c['isps'][:4])}\n"
                    f"  Devices  : {' ; '.join(c['devices'][:2])}\n"
                    f"  Pages    : {', '.join(c['pages'][:6])}\n"
                )
            self.t2_out.setPlainText("\n".join(lines))

        def refresh_sockets(self):
            try:
                out = subprocess.check_output(["ss", "-tunap"], stderr=subprocess.DEVNULL, text=True, timeout=4)
            except Exception:
                out = "Run inside CyberDeckOS Linux to inspect live TCP/UDP sockets & owning PIDs."
            self.t3_out.setPlainText(out)

    app = QApplication(sys.argv)
    app.setDesktopFileName("cyberdeck-cybersentry")
    for _ic in ("/usr/share/pixmaps/cyberdeckos-logo.png", "/usr/share/icons/hicolor/scalable/apps/cyberdeckos-logo.svg"):
        if os.path.isfile(_ic):
            app.setWindowIcon(QIcon(_ic))
            break
    win = CyberSentryWindow()
    win.setWindowIcon(app.windowIcon())
    win.show()
    sys.exit(app.exec())


def main():
    parser = argparse.ArgumentParser(description="27 CyberSentry — Visitor Fingerprint & IP Threat Attribution Lab")
    parser.add_argument("--ip", help="IP address to passively analyze")
    parser.add_argument("--fp", default="", help="Digital fingerprint ID (e.g. FP-45CA31C3315A)")
    parser.add_argument("--correlate", help="Path to visitor-telemetry.json/.jsonl log to cluster by fingerprint")
    parser.add_argument("--gui", action="store_true", help="Launch PyQt6 Holographic GUI")
    parser.add_argument("--json", action="store_true", help="Print JSON output")
    args = parser.parse_args()

    if args.gui or (not args.ip and not args.correlate and os.environ.get("DISPLAY")):
        launch_gui()
        return
    if args.correlate:
        print(json.dumps(correlate_visitor_log(args.correlate), indent=2))
        return
    if args.ip:
        res = analyze_visitor_ip_fp(args.ip, args.fp)
        print(json.dumps(res, indent=2) if args.json else format_report_text(res))
        return
    parser.print_help()


if __name__ == "__main__":
    main()
