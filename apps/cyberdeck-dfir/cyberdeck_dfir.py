#!/usr/bin/env python3
"""
33 CyberForensics DFIR & CERT Case Builder v1.0.0 — CyberDeckOS PROFESSIONAL
100% Ethical, Lawful, Passive Digital Forensics, Scam/Phishing Triage &
Chain-of-Custody Evidence Packaging for Law Enforcement & CERT Agencies
(PNP-ACG, NBI-CCD, DICT-CERT, FBI IC3, Europol EC3, Hosting/Registrar Abuse Desks).
"""
import hashlib
import json
import os
import re
import socket
import sys
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime, timezone

APP_TITLE = "33 CyberForensics DFIR & CERT Case Builder v1.0 — CyberDeckOS"
LOGO_PATH = "/usr/share/pixmaps/cyberdeckos-logo.png"

IPV4_RE = re.compile(r"\b(?:(?:25[0-5]|2[0-4]\d|1?\d?\d)\.){3}(?:25[0-5]|2[0-4]\d|1?\d?\d)\b")
DOMAIN_RE = re.compile(r"\b(?:[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?\.)+[a-zA-Z]{2,24}\b")
EMAIL_RE = re.compile(r"[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,24}")


def utc_now():
    return datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC")


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def http_json(url: str, timeout: float = 8.0):
    req = urllib.request.Request(
        url,
        headers={"User-Agent": "CyberDeckOS-DFIR/1.0 (+https://futuristicsoftwares.github.io)", "Accept": "application/json"},
    )
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return json.loads(resp.read().decode("utf-8", errors="replace"))


def is_public_ipv4(ip: str) -> bool:
    parts = [int(p) for p in ip.split(".")]
    if parts[0] in (0, 10, 127) or (parts[0] == 169 and parts[1] == 254):
        return False
    if parts[0] == 172 and 16 <= parts[1] <= 31:
        return False
    if parts[0] == 192 and parts[1] == 168:
        return False
    if parts[0] >= 224:
        return False
    return True


def analyze_email_headers(raw_headers: str) -> dict:
    unfolded = re.sub(r"\r?\n[ \t]+", " ", raw_headers or "")
    lines = [ln.strip() for ln in unfolded.splitlines() if ln.strip()]
    from_hdr = return_path = reply_to = subject = auth_res = msg_id = ""
    received = []
    for ln in lines:
        low = ln.lower()
        if low.startswith("from:") and not from_hdr:
            from_hdr = ln.split(":", 1)[1].strip()
        elif low.startswith("return-path:") and not return_path:
            return_path = ln.split(":", 1)[1].strip()
        elif low.startswith("reply-to:") and not reply_to:
            reply_to = ln.split(":", 1)[1].strip()
        elif low.startswith("subject:") and not subject:
            subject = ln.split(":", 1)[1].strip()
        elif low.startswith("message-id:") and not msg_id:
            msg_id = ln.split(":", 1)[1].strip()
        elif low.startswith("authentication-results:"):
            auth_res += (" | " if auth_res else "") + ln.split(":", 1)[1].strip()
        elif low.startswith("received:"):
            received.append(ln.split(":", 1)[1].strip())

    public_ips = []
    for hop in reversed(received):
        for ip in IPV4_RE.findall(hop):
            if is_public_ipv4(ip) and ip not in public_ips:
                public_ips.append(ip)

    from_dom = EMAIL_RE.findall(from_hdr)[0].split("@")[1].lower() if EMAIL_RE.findall(from_hdr) else ""
    rp_dom = EMAIL_RE.findall(return_path)[0].split("@")[1].lower() if EMAIL_RE.findall(return_path) else ""
    rt_dom = EMAIL_RE.findall(reply_to)[0].split("@")[1].lower() if EMAIL_RE.findall(reply_to) else ""

    flags = []
    if from_dom and rp_dom and from_dom != rp_dom:
        flags.append(f"SPOOF INDICATOR: From domain ({from_dom}) != Return-Path domain ({rp_dom})")
    if from_dom and rt_dom and from_dom != rt_dom:
        flags.append(f"REDIRECT INDICATOR: Reply-To domain ({rt_dom}) differs from From ({from_dom})")
    if re.search(r"spf=(fail|softfail|none)", auth_res, re.I):
        flags.append("SPF authentication failed or missing")
    if re.search(r"dkim=(fail|none)", auth_res, re.I):
        flags.append("DKIM cryptographic signature failed or missing")
    if re.search(r"dmarc=(fail|none)", auth_res, re.I):
        flags.append("DMARC alignment policy failed or missing")

    return {
        "from": from_hdr or "(none)",
        "return_path": return_path or "(none)",
        "reply_to": reply_to or "(none)",
        "subject": subject or "(none)",
        "message_id": msg_id or "(none)",
        "auth_results": auth_res or "(not present in pasted headers)",
        "hop_count": len(received),
        "origin_ips": public_ips,
        "flags": flags,
        "evidence_sha256": sha256_bytes((raw_headers or "").encode("utf-8")),
    }


def extract_rdap_abuse(rdap_obj: dict) -> list:
    emails = []
    def walk(ents):
        for ent in ents or []:
            vcard = ent.get("vcardArray")
            if isinstance(vcard, list) and len(vcard) > 1 and isinstance(vcard[1], list):
                for item in vcard[1]:
                    if isinstance(item, list) and len(item) >= 4 and str(item[0]).lower() == "email":
                        em = str(item[3]).strip()
                        if em and em not in emails:
                            emails.append(em)
            walk(ent.get("entities"))
    walk(rdap_obj.get("entities"))
    return emails


def triage_scam_target(raw_target: str) -> str:
    clean = re.sub(r"^https?://", "", (raw_target or "").strip(), flags=re.I).split("/")[0].split(":")[0].lower()
    if not clean:
        return "[ERROR] Provide a domain name or public IPv4 address."
    out = [f"=== CYBERFORENSICS DFIR PASSIVE TRIAGE: {clean} ({utc_now()}) ==="]
    is_ip = bool(IPV4_RE.fullmatch(clean))

    if not is_ip:
        if "xn--" in clean:
            out.append("[HIGH RISK] Punycode / Internationalized Homoglyph domain detected (xn--).")
        if len(clean.split(".")) >= 4:
            out.append("[NOTICE] Deep subdomain nesting — frequently used in phishing lookalike kits.")
        for qtype in ("A", "MX", "NS", "TXT"):
            try:
                d = http_json(f"https://dns.google/resolve?name={urllib.parse.quote(clean)}&type={qtype}", 6.0)
                ans = [str(a.get("data", "")) for a in (d.get("Answer") or [])][:5]
                out.append(f"DNS {qtype:3s}     : {', '.join(ans) if ans else 'None'}")
                if qtype == "A" and ans:
                    clean_ip = ans[0]
                    is_ip_resolved = clean_ip
            except Exception:
                out.append(f"DNS {qtype:3s}     : Lookup unavailable")
        try:
            rdap = http_json(f"https://rdap.org/domain/{urllib.parse.quote(clean)}", 8.0)
            events = {e.get("eventAction"): e.get("eventDate") for e in (rdap.get("events") or [])}
            abuse = extract_rdap_abuse(rdap)
            out.append(f"REGISTRAR   : {rdap.get('ldhName', clean)} | Status: {', '.join(rdap.get('status') or [])}")
            out.append(f"CREATED     : {events.get('registration', 'Unknown')} | EXPIRES: {events.get('expiration', 'Unknown')}")
            out.append(f"ABUSE DESK  : {', '.join(abuse) if abuse else 'Query registrar WHOIS abuse contact'}")
        except Exception as exc:
            out.append(f"RDAP DOMAIN : Unavailable ({exc})")

    target_ip = clean if is_ip else None
    if not target_ip:
        try:
            target_ip = socket.gethostbyname(clean)
        except Exception:
            target_ip = None

    if target_ip and is_public_ipv4(target_ip):
        out.append(f"RESOLVED IP : {target_ip}")
        try:
            geo = http_json(f"https://ipwho.is/{urllib.parse.quote(target_ip)}", 7.0)
            if geo and geo.get("success") is not False:
                conn = geo.get("connection") or {}
                out.append(f"ISP / ASN   : AS{conn.get('asn', '?')} • {conn.get('isp') or conn.get('org') or 'N/A'}")
                out.append(f"LOCATION    : {geo.get('city', '?')}, {geo.get('region', '?')}, {geo.get('country', '?')} ({geo.get('latitude')}, {geo.get('longitude')})")
        except Exception:
            pass
        try:
            rdap_ip = http_json(f"https://rdap.org/ip/{urllib.parse.quote(target_ip)}", 8.0)
            abuse_ip = extract_rdap_abuse(rdap_ip)
            out.append(f"NET CUSTODIAN: {rdap_ip.get('name', 'N/A')} ({rdap_ip.get('country', '?')})")
            out.append(f"IP ABUSE DESK: {', '.join(abuse_ip) if abuse_ip else 'Use RIR (APNIC/ARIN/RIPE) Abuse Portal'}")
        except Exception:
            pass
    out.append("\n[LAWFUL ACTION] Preserve timestamps & SHA-256 dossier -> submit to ISP Abuse Desk + PNP-ACG / NBI-CCD / CERT.")
    return "\n".join(out)


def triage_crypto_wallet(addr: str) -> str:
    w = (addr or "").strip()
    if not w:
        return "[ERROR] Enter a public cryptocurrency address (BTC, ETH/ERC-20, TRON, SOL)."
    out = [f"=== PUBLIC BLOCKCHAIN FRAUD WALLET TRIAGE ({utc_now()}) ===", f"ADDRESS     : {w}"]
    if re.fullmatch(r"(bc1[a-z0-9]{25,62}|[13][a-km-zA-HJ-NP-Z1-9]{25,34})", w):
        out.append("CHAIN       : Bitcoin (BTC)")
        out.append(f"EXPLORER    : https://blockstream.info/address/{w}")
        try:
            d = http_json(f"https://blockstream.info/api/address/{urllib.parse.quote(w)}", 7.0)
            cs = d.get("chain_stats") or {}
            funded = (cs.get("funded_txo_sum") or 0) / 1e8
            spent = (cs.get("spent_txo_sum") or 0) / 1e8
            out.append(f"TX COUNT    : {cs.get('tx_count', 0)} confirmed transactions")
            out.append(f"TOTAL IN    : {funded:.8f} BTC | TOTAL OUT: {spent:.8f} BTC | BALANCE: {(funded - spent):.8f} BTC")
        except Exception:
            out.append("LIVE LEDGER : Open explorer link above (offline or rate-limited).")
    elif re.fullmatch(r"0x[a-fA-F0-9]{40}", w):
        out.append("CHAIN       : Ethereum / EVM (ETH / BSC / Polygon / Arbitrum)")
        out.append(f"EXPLORER    : https://etherscan.io/address/{w}")
    elif re.fullmatch(r"T[1-9A-HJ-NP-Za-km-z]{33}", w):
        out.append("CHAIN       : TRON (TRX / USDT-TRC20)")
        out.append(f"EXPLORER    : https://tronscan.org/#/address/{w}")
    elif re.fullmatch(r"[1-9A-HJ-NP-Za-km-z]{32,44}", w):
        out.append("CHAIN       : Solana (SOL)")
        out.append(f"EXPLORER    : https://solscan.io/account/{w}")
    else:
        out.append("CHAIN       : Unrecognized wallet address format — double-check characters.")
    out.append("\n[EXCHANGE FREEZE GUIDANCE] Trace hops to centralized exchange deposit addresses & submit Police/CERT Report with TXIDs.")
    return "\n".join(out)


def build_cert_dossier(case_title: str, reporter: str, incident_type: str, indicators: str, notes: str) -> str:
    ts = utc_now()
    raw_blob = f"{ts}\n{case_title}\n{reporter}\n{incident_type}\n{indicators}\n{notes}".encode("utf-8")
    digest = sha256_bytes(raw_blob)
    ips = sorted({ip for ip in IPV4_RE.findall(indicators or "") if is_public_ipv4(ip)})
    doms = sorted(set(DOMAIN_RE.findall(indicators or "")))
    return "\n".join([
        "========================================================================",
        "  CYBERDECK OS DFIR // LAW ENFORCEMENT & CERT INCIDENT REFERRAL DOSSIER",
        "========================================================================",
        f"CASE ID           : FS-DFIR-{digest[:12].upper()}",
        f"GENERATED UTC     : {ts}",
        f"INCIDENT CATEGORY : {incident_type}",
        f"CASE TITLE        : {case_title or 'Cyber Incident Investigation'}",
        f"INVESTIGATOR      : {reporter or 'White Hat Responder'}",
        f"EVIDENCE SHA-256  : {digest}",
        "------------------------------------------------------------------------",
        "EXTRACTED TECHNICAL INDICATORS OF COMPROMISE (IOCs)",
        f"  Public IPv4s    : {', '.join(ips) if ips else 'None extracted'}",
        f"  Domains / Hosts : {', '.join(doms[:20]) if doms else 'None extracted'}",
        "------------------------------------------------------------------------",
        "RAW EVIDENCE & INDICATORS:",
        (indicators or "(none)").strip(),
        "------------------------------------------------------------------------",
        "ANALYST NOTES & CHAIN-OF-CUSTODY:",
        (notes or "(none)").strip(),
        "------------------------------------------------------------------------",
        "OFFICIAL REPORTING & TAKEDOWN CHANNELS:",
        "  • Philippines PNP-ACG  : https://acg.pnp.gov.ph/ (Cybercrime Complaint Desk)",
        "  • Philippines NBI-CCD  : ccd@nbi.gov.ph",
        "  • Philippines DICT-CERT: cert-ph@dict.gov.ph",
        "  • USA FBI IC3          : https://www.ic3.gov/",
        "  • Global Abuse/Phish   : Registrar / Hosting RDAP Abuse Contact + https://safebrowsing.google.com/safebrowsing/report_phish/",
        "========================================================================",
    ])


def run_gui():
    from PyQt6.QtGui import QFont, QIcon
    from PyQt6.QtWidgets import (
        QApplication, QComboBox, QFileDialog, QHBoxLayout, QLabel,
        QLineEdit, QMainWindow, QPushButton, QTabWidget, QTextEdit,
        QVBoxLayout, QWidget,
    )

    app = QApplication(sys.argv)
    if os.path.exists(LOGO_PATH):
        app.setWindowIcon(QIcon(LOGO_PATH))
    app.setStyleSheet("""
        QMainWindow, QWidget { background: #040914; color: #e2f6ff; font-family: "JetBrains Mono", monospace; font-size: 11px; }
        QTabWidget::pane { border: 1px solid #1a4b6e; background: #061020; border-radius: 6px; }
        QTabBar::tab { background: #08182e; color: #8ad6f0; padding: 8px 14px; border: 1px solid #153e5c; margin-right: 4px; border-top-left-radius: 5px; border-top-right-radius: 5px; }
        QTabBar::tab:selected { background: #0e2c4a; color: #6aff9c; border-color: #38ecff; font-weight: bold; }
        QLineEdit, QTextEdit, QComboBox { background: #02060f; border: 1px solid #1f5578; border-radius: 5px; padding: 6px; color: #dff8ff; }
        QPushButton { background: #0b243d; border: 1px solid #38ecff; border-radius: 5px; padding: 7px 12px; color: #ffffff; font-weight: bold; }
        QPushButton:hover { background: #143f66; border-color: #6aff9c; color: #6aff9c; }
    """)

    win = QMainWindow()
    win.setWindowTitle(APP_TITLE)
    win.resize(980, 680)
    if os.path.exists(LOGO_PATH):
        win.setWindowIcon(QIcon(LOGO_PATH))

    tabs = QTabWidget()

    # Tab 1: Email Header Forensics
    t1 = QWidget()
    l1 = QVBoxLayout(t1)
    l1.addWidget(QLabel("PASTE RAW PHISHING / SCAM EMAIL HEADERS (100% LOCAL PASSIVE ANALYSIS):"))
    eh_in = QTextEdit()
    eh_in.setPlaceholderText("Paste full raw email headers (Received:, From:, Return-Path:, Authentication-Results:)...")
    eh_out = QTextEdit()
    eh_out.setReadOnly(True)
    eh_btn = QPushButton("ANALYZE EMAIL HEADERS & EXTRACT RELAY IPs")
    def do_email():
        r = analyze_email_headers(eh_in.toPlainText())
        lines = [
            f"=== EMAIL HEADER FORENSICS ({utc_now()}) ===",
            f"FROM            : {r['from']}",
            f"RETURN-PATH     : {r['return_path']}",
            f"REPLY-TO        : {r['reply_to']}",
            f"SUBJECT         : {r['subject']}",
            f"MESSAGE-ID      : {r['message_id']}",
            f"AUTH RESULTS    : {r['auth_results']}",
            f"SMTP HOPS       : {r['hop_count']}",
            f"PUBLIC RELAY IPs: {', '.join(r['origin_ips']) if r['origin_ips'] else 'None detected'}",
            f"EVIDENCE SHA-256: {r['evidence_sha256']}",
            "\nSPOOFING / AUTH FLAGS:",
            *([f"  [!] {f}" for f in r["flags"]] if r["flags"] else ["  [OK] No obvious From/Return-Path mismatch detected."]),
        ]
        eh_out.setPlainText("\n".join(lines))
    eh_btn.clicked.connect(do_email)
    l1.addWidget(eh_in, 2)
    l1.addWidget(eh_btn)
    l1.addWidget(eh_out, 3)
    tabs.addTab(t1, "01 // Email Header Forensics")

    # Tab 2: Scam Domain & RDAP Abuse Desk
    t2 = QWidget()
    l2 = QVBoxLayout(t2)
    row2 = QHBoxLayout()
    dom_in = QLineEdit()
    dom_in.setPlaceholderText("Suspicious domain or public IPv4 (e.g. suspicious-site.example or 1.1.1.1)...")
    dom_btn = QPushButton("TRIAGE DOMAIN / IP & RDAP ABUSE DESK")
    dom_out = QTextEdit()
    dom_out.setReadOnly(True)
    dom_btn.clicked.connect(lambda: dom_out.setPlainText(triage_scam_target(dom_in.text())))
    row2.addWidget(dom_in)
    row2.addWidget(dom_btn)
    l2.addLayout(row2)
    l2.addWidget(dom_out)
    tabs.addTab(t2, "02 // Scam Domain & RDAP Abuse")

    # Tab 3: Fraud Crypto Wallet Triage
    t3 = QWidget()
    l3 = QVBoxLayout(t3)
    row3 = QHBoxLayout()
    cry_in = QLineEdit()
    cry_in.setPlaceholderText("Public BTC / ETH / TRON / SOL scam wallet address...")
    cry_btn = QPushButton("INSPECT PUBLIC WALLET & EXPLORER")
    cry_out = QTextEdit()
    cry_out.setReadOnly(True)
    cry_btn.clicked.connect(lambda: cry_out.setPlainText(triage_crypto_wallet(cry_in.text())))
    row3.addWidget(cry_in)
    row3.addWidget(cry_btn)
    l3.addLayout(row3)
    l3.addWidget(cry_out)
    tabs.addTab(t3, "03 // Crypto Fraud Triage")

    # Tab 4: Law-Enforcement & CERT Case Report Builder
    t4 = QWidget()
    l4 = QVBoxLayout(t4)
    c_title = QLineEdit()
    c_title.setPlaceholderText("Case Title (e.g. Phishing Campaign Targeting Customers)")
    c_rep = QLineEdit("White Hat Responder — FuturisticSoftwares")
    c_type = QComboBox()
    c_type.addItems(["Phishing / Credential Theft", "Online Financial / Crypto Scam", "Website Attack / Defacement", "Ransomware / Extortion", "Impersonation / Social Fraud"])
    c_iocs = QTextEdit()
    c_iocs.setPlaceholderText("Paste all evidence IOCs (URLs, IPs, Domains, Email Headers, Wallet Addresses, TXIDs)...")
    c_notes = QTextEdit()
    c_notes.setPlaceholderText("Timeline, impact summary, and chain-of-custody notes...")
    c_out = QTextEdit()
    c_out.setReadOnly(True)
    c_out.setFont(QFont("JetBrains Mono", 9))

    row4 = QHBoxLayout()
    b_gen = QPushButton("GENERATE SHA-256 CERT / POLICE DOSSIER")
    b_hash = QPushButton("HASH EVIDENCE FILE (SHA-256)")
    b_save = QPushButton("EXPORT DOSSIER (.TXT)")
    b_gen.clicked.connect(lambda: c_out.setPlainText(build_cert_dossier(c_title.text(), c_rep.text(), c_type.currentText(), c_iocs.toPlainText(), c_notes.toPlainText())))
    def hash_file():
        fp, _ = QFileDialog.getOpenFileName(win, "Select Evidence File to Hash (Read-Only)")
        if fp:
            with open(fp, "rb") as fh:
                h = sha256_bytes(fh.read())
            c_iocs.append(f"[FILE SHA-256] {os.path.basename(fp)} = {h}")
    def save_dossier():
        txt = c_out.toPlainText().strip()
        if not txt:
            txt = build_cert_dossier(c_title.text(), c_rep.text(), c_type.currentText(), c_iocs.toPlainText(), c_notes.toPlainText())
            c_out.setPlainText(txt)
        fp, _ = QFileDialog.getSaveFileName(win, "Save CERT Incident Dossier", os.path.expanduser("~/CyberDeckOS-DFIR-Dossier.txt"), "Text Files (*.txt)")
        if fp:
            with open(fp, "w", encoding="utf-8") as fh:
                fh.write(txt)
    b_hash.clicked.connect(hash_file)
    b_save.clicked.connect(save_dossier)
    row4.addWidget(b_gen)
    row4.addWidget(b_hash)
    row4.addWidget(b_save)

    l4.addWidget(c_title)
    l4.addWidget(c_rep)
    l4.addWidget(c_type)
    l4.addWidget(c_iocs, 2)
    l4.addWidget(c_notes, 1)
    l4.addLayout(row4)
    l4.addWidget(c_out, 3)
    tabs.addTab(t4, "04 // CERT & Police Dossier Builder")

    win.setCentralWidget(tabs)
    win.show()
    sys.exit(app.exec())


if __name__ == "__main__":
    if len(sys.argv) >= 3 and sys.argv[1] == "domain":
        print(triage_scam_target(sys.argv[2]))
    elif len(sys.argv) >= 3 and sys.argv[1] == "wallet":
        print(triage_crypto_wallet(sys.argv[2]))
    else:
        run_gui()
