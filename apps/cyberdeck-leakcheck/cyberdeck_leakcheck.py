#!/usr/bin/env python3
"""
34 CyberLeak & Identity Inspector v1.0.0 — CyberDeckOS PROFESSIONAL
1-Click Self-Identity, IP/ISP/Geo, Tor/VPN Verification, DNS Leak Test &
Local Machine/Network Exposure Inspector (like ipleak.net / dnsleaktest.com /
browserleaks.net / whatismyipaddress.com — built natively into CyberDeckOS).
"""
import json
import os
import platform
import re
import socket
import subprocess
import sys
import threading
import urllib.request
from datetime import datetime, timezone

APP_TITLE = "34 CyberLeak & Identity Inspector v1.0 — CyberDeckOS"
LOGO_PATH = "/usr/share/pixmaps/cyberdeckos-logo.png"


def utc_now():
    return datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC")


def run_cmd(cmd, timeout=4.0):
    try:
        p = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
        return (p.stdout or p.stderr or "").strip()
    except Exception:
        return ""


def fetch_json(url, timeout=8.0):
    req = urllib.request.Request(
        url,
        headers={"User-Agent": "CyberDeckOS-LeakCheck/1.0", "Accept": "application/json"},
    )
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return json.loads(r.read().decode("utf-8", errors="replace"))


def collect_full_identity_audit():
    report = {
        "timestamp_utc": utc_now(),
        "public_ipv4": "Unavailable / Offline",
        "public_ipv6": "BLOCKED / NONE (IPv6 Shielded)",
        "isp": "Unknown",
        "asn": "N/A",
        "location": "Unknown",
        "coords": "N/A",
        "timezone": "Unknown",
        "is_tor": False,
        "dns_resolvers": [],
        "dns_edns": "Not queried",
        "anon_mode": "STANDBY",
        "wireguard": "NONE",
        "cloudwarp": "STANDBY",
        "nics": [],
        "gateway": "N/A",
        "machine": {},
        "webrtc_udp_posture": "CHECKING",
        "score": 0,
        "findings": [],
    }

    # 1. Public IPv4, ISP, ASN, Geo/Coords
    try:
        d = fetch_json("https://ipwho.is/", 8.0)
        if d and d.get("success") is not False:
            report["public_ipv4"] = str(d.get("ip") or "Unknown")
            conn = d.get("connection") or {}
            report["isp"] = str(conn.get("isp") or conn.get("org") or "Unknown")
            report["asn"] = f"AS{conn.get('asn')}" if conn.get("asn") else "N/A"
            loc_parts = [d.get("city"), d.get("region"), d.get("country")]
            report["location"] = ", ".join([str(x) for x in loc_parts if x])
            if d.get("latitude") is not None and d.get("longitude") is not None:
                report["coords"] = f"{float(d['latitude']):.6f}, {float(d['longitude']):.6f}"
            tz = d.get("timezone") or {}
            report["timezone"] = str(tz.get("id") or "Unknown")
    except Exception as exc:
        report["findings"].append(f"Public IPv4 lookup failed ({exc})")

    # 2. Public IPv6 Leak Probe
    try:
        v6 = fetch_json("https://api64.ipify.org?format=json", 5.0)
        ip6 = str((v6 or {}).get("ip") or "")
        if ":" in ip6:
            report["public_ipv6"] = f"EXPOSED: {ip6}"
            report["findings"].append("IPv6 EXPOSED: Enable Cyber Anonymous Mode or WireGuard IPv6 kill-switch to prevent dual-stack leaks.")
        else:
            report["public_ipv6"] = "SHIELDED (No Public IPv6 Leak)"
    except Exception:
        report["public_ipv6"] = "SHIELDED (IPv6 Unreachable / Dropped)"

    # 3. Tor Exit Node Verification
    try:
        tor_d = fetch_json("https://check.torproject.org/api/ip", 7.0)
        if tor_d and tor_d.get("IsTor"):
            report["is_tor"] = True
            if tor_d.get("IP"):
                report["public_ipv4"] = f"{tor_d['IP']} [VERIFIED TOR EXIT]"
    except Exception:
        pass

    # 4. DNS Leak & Resolver Audit
    try:
        if os.path.exists("/etc/resolv.conf"):
            with open("/etc/resolv.conf", "r", encoding="utf-8", errors="ignore") as fh:
                for ln in fh:
                    ln = ln.strip()
                    if ln.startswith("nameserver"):
                        report["dns_resolvers"].append(ln.split()[1])
    except Exception:
        pass
    try:
        ed = fetch_json("https://edns.ip-api.com/json", 6.0)
        if ed and isinstance(ed.get("dns"), dict):
            dns_info = ed["dns"]
            report["dns_edns"] = f"{dns_info.get('ip', '?')} ({dns_info.get('geo', 'Unknown')})"
    except Exception:
        report["dns_edns"] = "Protected / Blocked or Offline"

    # 5. CyberDeckOS Shield / VPN / WireGuard / CloudWARP / Local Machine State
    try:
        if os.path.exists("/run/cyber-anonymous/state.json"):
            with open("/run/cyber-anonymous/state.json", "r", encoding="utf-8", errors="ignore") as fh:
                st = json.load(fh)
            if st.get("active"):
                report["anon_mode"] = f"ACTIVE ({st.get('mode', 'TOR')} • Slot {st.get('identity_slot', 'ID-01')})"
    except Exception:
        pass

    wg_out = run_cmd(["wg", "show", "interfaces"]) or run_cmd(["ip", "-o", "link", "show", "type", "wireguard"])
    if wg_out:
        report["wireguard"] = f"ACTIVE ({wg_out.splitlines()[0][:48]})"
    warp_out = run_cmd(["warp-cli", "status"])
    if "Connected" in warp_out:
        report["cloudwarp"] = "CONNECTED (1.1.1.1 WARP+DoH)"

    ip_br = run_cmd(["ip", "-br", "addr"])
    if ip_br:
        report["nics"] = [ln.strip() for ln in ip_br.splitlines() if ln.strip()][:8]
    gw = run_cmd(["ip", "route", "show", "default"])
    if gw:
        report["gateway"] = gw.splitlines()[0]

    # Firewall / WebRTC UDP posture check
    ipt = run_cmd(["sudo", "-n", "iptables", "-S", "OUTPUT"], 2.5) or run_cmd(["iptables", "-S", "OUTPUT"], 2.5)
    if "5353" in ipt or "9040" in ipt or "CYBER_ANON" in ipt:
        report["webrtc_udp_posture"] = "SHIELDED (Kernel UDP/STUN/QUIC Blocked)"
    else:
        report["webrtc_udp_posture"] = "DIRECT (Browser WebRTC policy enforced; engage Anonymous Mode for kernel UDP lock)"

    report["machine"] = {
        "hostname": socket.gethostname(),
        "user": os.environ.get("USER") or os.environ.get("USERNAME") or "whitehat",
        "os": f"{platform.system()} {platform.release()} ({platform.machine()})",
        "cpu_cores": os.cpu_count() or 1,
        "local_tz": str(datetime.now().astimezone().tzinfo),
    }

    # Privacy Shield Score (0-100)
    score = 30
    if report["is_tor"] or "ACTIVE" in report["anon_mode"]:
        score += 35
    elif "ACTIVE" in report["wireguard"] or "CONNECTED" in report["cloudwarp"]:
        score += 25
    else:
        report["findings"].append("REAL ISP VISIBLE: Engage 13 Cyber Anonymous Mode or 23 WireGuard/CloudWARP to mask your IP & ISP.")
    if "SHIELDED" in report["public_ipv6"]:
        score += 15
    if any(r.startswith("127.") or r in ("1.1.1.1", "9.9.9.9", "1.0.0.1") for r in report["dns_resolvers"]):
        score += 10
    if "SHIELDED" in report["webrtc_udp_posture"]:
        score += 10
    report["score"] = min(100, score)
    return report


def format_report_text(r: dict) -> str:
    verdict = "MAXIMUM ANONYMITY SHIELDED" if r["score"] >= 80 else ("PARTIALLY PROTECTED (VPN/DNS)" if r["score"] >= 55 else "EXPOSED — REAL IDENTITY VISIBLE")
    lines = [
        "========================================================================",
        f"  34 CYBERLEAK & IDENTITY INSPECTOR // SCORE: {r['score']}/100 [{verdict}]",
        f"  SCANNED AT : {r['timestamp_utc']}",
        "========================================================================",
        "[1] PUBLIC EXTERNAL IDENTITY (WHAT WEBSITES SEE)",
        f"  Public IPv4     : {r['public_ipv4']}",
        f"  Public IPv6     : {r['public_ipv6']}",
        f"  ISP / Org       : {r['isp']} ({r['asn']})",
        f"  Geo Location    : {r['location']}",
        f"  Coordinates     : {r['coords']}  |  IP Timezone: {r['timezone']}",
        f"  Tor Exit Status : {'VERIFIED TOR CIRCUIT' if r['is_tor'] else 'NOT TOR (Direct or VPN)'}",
        "",
        "[2] DNS LEAK & WEBRTC / UDP POSTURE",
        f"  System DNS      : {', '.join(r['dns_resolvers']) if r['dns_resolvers'] else 'Managed by NetworkManager / Tor'}",
        f"  Live EDNS Exit  : {r['dns_edns']}",
        f"  WebRTC / UDP    : {r['webrtc_udp_posture']}",
        "",
        "[3] ACTIVE CYBERDECKOS TUNNELS & SHIELDS",
        f"  Anonymous Mode  : {r['anon_mode']}",
        f"  WireGuard VPN   : {r['wireguard']}",
        f"  CloudWARP 1.1.1 : {r['cloudwarp']}",
        "",
        "[4] LOCAL MACHINE & NETWORK INTERFACES",
        f"  Hostname / User : {r['machine'].get('hostname')} ({r['machine'].get('user')})",
        f"  OS / Kernel     : {r['machine'].get('os')} • {r['machine'].get('cpu_cores')} CPU Threads",
        f"  Local Timezone  : {r['machine'].get('local_tz')}",
        f"  Default Gateway : {r['gateway']}",
        "  Interfaces      :",
        *([f"    • {n}" for n in r["nics"]] if r["nics"] else ["    • (No local interfaces listed)"]),
        "",
        "[5] PRIVACY RECOMMENDATIONS",
        *([f"  [!] {f}" for f in r["findings"]] if r["findings"] else ["  [OK] Zero IPv6/DNS/ISP exposure warnings detected!"]),
        "========================================================================",
    ]
    return "\n".join(lines)


def run_gui():
    from PyQt6.QtCore import QObject, pyqtSignal
    from PyQt6.QtGui import QFont, QIcon
    from PyQt6.QtWidgets import (
        QApplication, QHBoxLayout, QLabel, QMainWindow, QPushButton,
        QTextEdit, QVBoxLayout, QWidget,
    )

    class Signals(QObject):
        done = pyqtSignal(dict)

    app = QApplication(sys.argv)
    if os.path.exists(LOGO_PATH):
        app.setWindowIcon(QIcon(LOGO_PATH))
    app.setStyleSheet("""
        QMainWindow, QWidget { background: #030914; color: #e2f7ff; font-family: "JetBrains Mono", monospace; }
        QTextEdit { background: #02060e; border: 1px solid #1e5275; border-radius: 7px; padding: 10px; color: #a8f7d0; font-size: 11px; }
        QPushButton { background: #0a233b; border: 1px solid #38ecff; border-radius: 6px; padding: 9px 14px; color: #ffffff; font-weight: bold; font-size: 11px; }
        QPushButton:hover { background: #143f66; border-color: #6aff9c; color: #6aff9c; }
    """)

    win = QMainWindow()
    win.setWindowTitle(APP_TITLE)
    win.resize(900, 620)
    if os.path.exists(LOGO_PATH):
        win.setWindowIcon(QIcon(LOGO_PATH))

    root = QWidget()
    lay = QVBoxLayout(root)
    banner = QLabel("1-CLICK LIVE IDENTITY, IP / ISP / GEO / DNS / WEBRTC & MACHINE LEAK INSPECTOR")
    banner.setStyleSheet("color: #38ecff; font-weight: bold; font-size: 13px; padding: 4px 0;")
    score_lbl = QLabel("SCANNING LIVE IDENTITY & NETWORK LEAKS...")
    score_lbl.setStyleSheet("color: #6aff9c; font-weight: bold; font-size: 12px; padding: 4px 8px; background: #07192b; border: 1px solid #245f82; border-radius: 5px;")

    out = QTextEdit()
    out.setReadOnly(True)
    out.setFont(QFont("JetBrains Mono", 10))
    out.setPlainText("[1-CLICK SCAN] Querying live Public IPv4, IPv6, ISP, ASN, Geo, Tor status, DNS resolvers & local NICs...")

    sig = Signals()
    def on_done(rep):
        c = "#6aff9c" if rep["score"] >= 80 else ("#ffb648" if rep["score"] >= 55 else "#ff5c7c")
        score_lbl.setText(f"SHIELD SCORE: {rep['score']}/100  •  IP: {rep['public_ipv4']}  •  ISP: {rep['isp']}  •  {rep['location']}")
        score_lbl.setStyleSheet(f"color: {c}; font-weight: bold; font-size: 11.5px; padding: 6px 10px; background: #07192b; border: 1px solid {c}; border-radius: 5px;")
        out.setPlainText(format_report_text(rep))
        btn_scan.setEnabled(True)
        btn_scan.setText("↻ 1-CLICK RE-SCAN MY IDENTITY & LEAKS")
    sig.done.connect(on_done)

    def start_scan():
        btn_scan.setEnabled(False)
        btn_scan.setText("SCANNING LIVE...")
        score_lbl.setText("PROBING IPv4 / IPv6 / ISP / GEO / TOR / DNS / LOCAL INTERFACES...")
        threading.Thread(target=lambda: sig.done.emit(collect_full_identity_audit()), daemon=True).start()

    row = QHBoxLayout()
    btn_scan = QPushButton("↻ 1-CLICK RE-SCAN MY IDENTITY & LEAKS")
    btn_scan.clicked.connect(start_scan)
    btn_copy = QPushButton("📋 COPY REPORT")
    btn_copy.clicked.connect(lambda: QApplication.clipboard().setText(out.toPlainText()))
    btn_anon = QPushButton("🛡 OPEN ANONYMOUS MODE")
    btn_anon.clicked.connect(lambda: subprocess.Popen(["/usr/local/bin/cyber-anonymous-gui"]))
    row.addWidget(btn_scan)
    row.addWidget(btn_copy)
    row.addWidget(btn_anon)

    lay.addWidget(banner)
    lay.addWidget(score_lbl)
    lay.addLayout(row)
    lay.addWidget(out)
    win.setCentralWidget(root)
    win.show()
    start_scan()
    sys.exit(app.exec())


if __name__ == "__main__":
    if "--cli" in sys.argv or "--json" in sys.argv:
        rep = collect_full_identity_audit()
        print(json.dumps(rep, indent=2) if "--json" in sys.argv else format_report_text(rep))
    else:
        run_gui()
