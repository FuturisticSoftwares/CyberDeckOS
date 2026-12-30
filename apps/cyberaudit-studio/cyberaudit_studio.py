#!/usr/bin/env python3
"""
=============================================================================
CyberDeckOS v3.4.0 (WhiteHatDev | FuturisticSoftwares) — 32 CyberAudit Studio
Unified Concurrent Web Analysis, Vulnerability Scanner, Web Spider/Crawler,
Network Mapper (Nmap), Nikto, OWASP ZAP, Burp Suite, Server/Gov Defense &
Local Ollama AI Remediation Workbench (100% White-Hat / Authorized Defense)
File : /opt/cyberdeck/cyberaudit-studio/cyberaudit_studio.py
CLI  : cyberdeck-audit [gui | web <url> | spider <url> [max_pages] | net <target>]
=============================================================================
"""

import concurrent.futures
import html.parser
import json
import os
import re
import shutil
import socket
import ssl
import subprocess
import sys
import threading
import time
import urllib.error
import urllib.parse
import urllib.request
from collections import deque
from datetime import datetime, timezone
from pathlib import Path

APP_VERSION = "3.0.0"
OLLAMA_HOST = os.environ.get("OLLAMA_HOST", "http://127.0.0.1:11434").rstrip("/")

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


def _normalize_url(raw: str) -> str:
    u = raw.strip()
    if not u:
        return ""
    if not u.startswith(("http://", "https://")):
        u = "https://" + u
    return u


def _http_fetch(url: str, timeout: int = 10, method: str = "GET"):
    req = urllib.request.Request(
        url, method=method,
        headers={"User-Agent": "CyberDeckOS-CyberAudit/3.0 (Authorized-Defense-Scanner)"},
    )
    ctx = ssl.create_default_context()
    try:
        with urllib.request.urlopen(req, timeout=timeout, context=ctx) as resp:
            body = resp.read(262144).decode("utf-8", "ignore") if method == "GET" else ""
            return resp.status, dict(resp.headers.items()), body, resp.geturl()
    except urllib.error.HTTPError as he:
        hdrs = dict(he.headers.items()) if he.headers else {}
        body = ""
        try:
            body = he.read(65536).decode("utf-8", "ignore")
        except Exception:
            pass
        return he.code, hdrs, body, url
    except Exception as exc:
        return 0, {}, str(exc), url


def run_web_vuln_audit(raw_url: str) -> dict:
    """Comprehensive Authorized Web Security, TLS, DNS, Sensitive-Exposure & Hardening Scanner."""
    url = _normalize_url(raw_url)
    if not url:
        return {"ok": False, "error": "Enter a valid authorized target URL."}
    parsed = urllib.parse.urlsplit(url)
    host = parsed.hostname or ""
    port = parsed.port or (443 if parsed.scheme == "https" else 80)

    t0 = time.monotonic()
    status, headers, body, final_url = _http_fetch(url, timeout=12)
    ms = int((time.monotonic() - t0) * 1000)
    hlow = {k.lower(): v for k, v in headers.items()}

    findings = []
    score = 100

    def add_finding(sev: str, title: str, detail: str, fix: str, penalty: int = 0):
        nonlocal score
        score = max(0, score - penalty)
        findings.append({"severity": sev, "title": title, "detail": detail, "fix": fix})

    if status == 0:
        return {"ok": False, "error": f"Target unreachable: {body}"}

    # 1. Security Headers Audit (OWASP ASVS / Mozilla Observatory standard)
    header_checks = [
        ("strict-transport-security", "HIGH", "Missing HSTS Header", "Enable Strict-Transport-Security: max-age=31536000; includeSubDomains; preload", 14),
        ("content-security-policy", "HIGH", "Missing Content-Security-Policy (CSP)", "Deploy strict CSP restricting script-src/object-src to defeat XSS & webshell injection.", 16),
        ("x-frame-options", "MEDIUM", "Missing X-Frame-Options (Clickjacking)", "Set X-Frame-Options: DENY (or CSP frame-ancestors 'none').", 8),
        ("x-content-type-options", "MEDIUM", "Missing X-Content-Type-Options", "Set X-Content-Type-Options: nosniff to prevent MIME confusion.", 7),
        ("referrer-policy", "LOW", "Missing Referrer-Policy", "Set Referrer-Policy: strict-origin-when-cross-origin.", 4),
        ("permissions-policy", "LOW", "Missing Permissions-Policy", "Restrict camera/mic/geolocation APIs via Permissions-Policy.", 4),
    ]
    for hkey, sev, title, fix, pen in header_checks:
        if hkey not in hlow:
            add_finding(sev, title, f"Response from {final_url} omitted '{hkey}'.", fix, pen)

    # 2. Server Banner / Tech Stack Fingerprinting Leak
    for leak_hdr in ("server", "x-powered-by", "x-aspnet-version", "x-generator"):
        if leak_hdr in hlow and hlow[leak_hdr]:
            val = hlow[leak_hdr]
            if re.search(r"\d+\.\d+", val):
                add_finding("MEDIUM", f"Version Banner Exposed ({leak_hdr})", f"{leak_hdr}: {val}", "Suppress version tokens in Nginx (server_tokens off) / Apache (ServerTokens Prod).", 7)

    # 3. CORS Wildcard Check
    acao = hlow.get("access-control-allow-origin", "")
    acac = hlow.get("access-control-allow-credentials", "")
    if acao == "*" and acac.lower() == "true":
        add_finding("CRITICAL", "Insecure CORS (Wildcard + Credentials)", f"ACAO={acao} with ACAC=true", "Never pair Access-Control-Allow-Origin: * with Allow-Credentials: true.", 25)
    elif acao == "*":
        add_finding("INFO", "Open Public CORS (*)", "Access-Control-Allow-Origin: * detected.", "Verify endpoint serves strictly public non-sensitive resources.", 0)

    # 4. Cookie Flag Audit
    sc = hlow.get("set-cookie", "")
    if sc:
        if "httponly" not in sc.lower():
            add_finding("MEDIUM", "Cookie Missing HttpOnly", sc[:100], "Add HttpOnly flag to prevent XSS session theft.", 8)
        if parsed.scheme == "https" and "secure" not in sc.lower():
            add_finding("MEDIUM", "Cookie Missing Secure Flag", sc[:100], "Add Secure flag so cookies never traverse plaintext HTTP.", 8)
        if "samesite" not in sc.lower():
            add_finding("LOW", "Cookie Missing SameSite", sc[:100], "Set SameSite=Lax or Strict for CSRF defense.", 4)

    # 5. TLS Certificate Verification
    tls_info = {"enabled": parsed.scheme == "https", "issuer": "N/A", "expires": "N/A", "proto": "Plaintext"}
    if parsed.scheme == "https" and host:
        try:
            ctx = ssl.create_default_context()
            with socket.create_connection((host, port), timeout=6) as sock:
                with ctx.wrap_socket(sock, server_hostname=host) as ssock:
                    cert = ssock.getpeercert() or {}
                    tls_info["proto"] = ssock.version() or "TLS"
                    iss = dict(x[0] for x in cert.get("issuer", [])) if cert.get("issuer") else {}
                    tls_info["issuer"] = iss.get("organizationName", iss.get("commonName", "Verified CA"))
                    tls_info["expires"] = cert.get("notAfter", "Unknown")
        except Exception as exc:
            add_finding("HIGH", "TLS Handshake / Certificate Warning", str(exc)[:120], "Deploy valid TLS 1.3 cert (Let's Encrypt / Full Strict).", 18)

    # 6. Defensive Exposed-Sensitive-File Check (Strictly Read-Only HEAD/GET on standard audit paths)
    base = f"{parsed.scheme}://{parsed.netloc}"
    sensitive_paths = [
        ("/.env", "CRITICAL", "Exposed .env Secrets File", "Block dot-files in Nginx/Apache immediately and rotate all credentials!", 30),
        ("/.git/HEAD", "CRITICAL", "Exposed .git Repository Metadata", "Deny /.git in web server config so source code cannot be dumped.", 28),
        ("/phpinfo.php", "HIGH", "Exposed phpinfo.php Diagnostics", "Delete phpinfo.php from production webroot.", 15),
        ("/robots.txt", "INFO", "robots.txt Present", "Review robots.txt to ensure admin paths are not listed.", 0),
        ("/.well-known/security.txt", "GOOD", "RFC 9116 security.txt Verified", "Responsible disclosure contact published.", 0),
    ]
    def _chk_path(item):
        pth, sev, ttl, fx, pen = item
        st_c, _h, b_c, _u = _http_fetch(base + pth, timeout=5, method="GET")
        if st_c == 200:
            if pth == "/.env" and "=" in b_c and "<html" not in b_c.lower()[:200]:
                return (sev, ttl, f"HTTP 200 non-HTML content at {pth}", fx, pen)
            if pth == "/.git/HEAD" and "ref:" in b_c[:120]:
                return (sev, ttl, f"HTTP 200 git HEAD exposed at {pth}", fx, pen)
            if pth == "/phpinfo.php" and "php version" in b_c.lower()[:600]:
                return (sev, ttl, f"HTTP 200 phpinfo output at {pth}", fx, pen)
            if pth in ("/robots.txt", "/.well-known/security.txt") and "<html" not in b_c.lower()[:120]:
                return (sev, ttl, f"HTTP 200 ({len(b_c)} bytes)", fx, 0)
        return None

    with concurrent.futures.ThreadPoolExecutor(max_workers=5) as ex:
        for res in ex.map(_chk_path, sensitive_paths):
            if res:
                add_finding(*res)

    # 7. DNS & Email Anti-Spoofing (SPF/DMARC/CDN) via Google DoH (Zero-Contact)
    dns_summary = {"a": [], "spf": False, "dmarc": False, "cdn": "Direct Origin"}
    if host:
        try:
            _, _, a_raw, _ = _http_fetch(f"https://dns.google/resolve?name={urllib.parse.quote(host)}&type=A", timeout=5)
            dns_summary["a"] = [x.get("data") for x in (json.loads(a_raw).get("Answer") or []) if x.get("type") == 1][:6]
            _, _, t_raw, _ = _http_fetch(f"https://dns.google/resolve?name={urllib.parse.quote(host)}&type=TXT", timeout=5)
            txts = [x.get("data", "") for x in (json.loads(t_raw).get("Answer") or [])]
            dns_summary["spf"] = any("v=spf1" in x.lower() for x in txts)
            _, _, d_raw, _ = _http_fetch(f"https://dns.google/resolve?name=_dmarc.{urllib.parse.quote(host)}&type=TXT", timeout=5)
            dtxts = [x.get("data", "") for x in (json.loads(d_raw).get("Answer") or [])]
            dns_summary["dmarc"] = any("v=dmarc1" in x.lower() for x in dtxts)
        except Exception:
            pass
    if "cf-ray" in hlow or "cloudflare" in hlow.get("server", "").lower():
        dns_summary["cdn"] = "Cloudflare Anycast WAF"
    elif "x-amz-cf-id" in hlow:
        dns_summary["cdn"] = "AWS CloudFront CDN"
    elif "x-vercel-id" in hlow:
        dns_summary["cdn"] = "Vercel Edge"
    elif "github" in hlow.get("server", "").lower():
        dns_summary["cdn"] = "GitHub Pages Fastly CDN"
    if not dns_summary["dmarc"]:
        add_finding("LOW", "Missing DMARC Email Anti-Spoofing Record", f"No _dmarc.{host} TXT record found.", "Publish TXT _dmarc: v=DMARC1; p=reject; sp=reject; pct=100;", 3)

    grade = "A+" if score >= 95 else ("A" if score >= 85 else ("B" if score >= 75 else ("C" if score >= 60 else ("D" if score >= 45 else "F"))))
    return {
        "ok": True,
        "url": final_url,
        "host": host,
        "status": status,
        "latency_ms": ms,
        "score": score,
        "grade": grade,
        "server": hlow.get("server", "Hidden"),
        "tls": tls_info,
        "dns": dns_summary,
        "findings": findings,
        "checked_utc": datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC"),
    }


class _LinkParser(html.parser.HTMLParser):
    def __init__(self):
        super().__init__()
        self.links = []
        self.scripts = []
        self.forms = []

    def handle_starttag(self, tag, attrs):
        ad = dict(attrs)
        if tag in ("a", "link") and ad.get("href"):
            self.links.append(ad["href"])
        elif tag == "script" and ad.get("src"):
            self.scripts.append(ad["src"])
        elif tag == "form":
            self.forms.append({"action": ad.get("action", ""), "method": (ad.get("method") or "GET").upper()})


def run_web_spider(raw_url: str, max_pages: int = 35, progress_cb=None, stop_ev: threading.Event | None = None) -> dict:
    """Fast Polite Same-Origin Web Crawler & Asset/Form/Route Spider."""
    start = _normalize_url(raw_url)
    if not start:
        return {"ok": False, "error": "Enter a valid authorized URL to crawl."}
    base_host = urllib.parse.urlsplit(start).netloc.lower()
    queue = deque([(start, 0)])
    visited = set()
    pages = []
    scripts = set()
    externals = set()
    forms = []
    api_hints = set()

    while queue and len(visited) < max_pages:
        if stop_ev and stop_ev.is_set():
            break
        cur, depth = queue.popleft()
        cur = cur.split("#", 1)[0]
        if cur in visited or depth > 3:
            continue
        visited.add(cur)
        st, hdrs, body, _final = _http_fetch(cur, timeout=8)
        ctype = {k.lower(): v for k, v in hdrs.items()}.get("content-type", "")
        pages.append({"url": cur, "status": st, "depth": depth, "bytes": len(body), "type": ctype.split(";")[0]})
        if progress_cb:
            progress_cb(f"[SPIDER {len(visited)}/{max_pages}] HTTP {st} (d={depth}) {cur}")
        if st == 200 and ("html" in ctype.lower() or "<html" in body[:300].lower()):
            lp = _LinkParser()
            try:
                lp.feed(body)
            except Exception:
                pass
            for sc in lp.scripts:
                scripts.add(urllib.parse.urljoin(cur, sc))
            for fm in lp.forms:
                forms.append({"page": cur, "action": urllib.parse.urljoin(cur, fm["action"]), "method": fm["method"]})
            for m in re.findall(r"""['"](/api/[a-zA-Z0-9_./-]+)['"]""", body):
                api_hints.add(m)
            for lnk in lp.links:
                if lnk.startswith(("mailto:", "tel:", "javascript:", "data:")):
                    continue
                ab = urllib.parse.urljoin(cur, lnk).split("#", 1)[0]
                sp = urllib.parse.urlsplit(ab)
                if sp.scheme not in ("http", "https"):
                    continue
                if sp.netloc.lower() == base_host:
                    if ab not in visited and not re.search(r"\.(png|jpg|jpeg|gif|svg|webp|ico|woff2?|ttf|pdf|zip|mp4|iso)$", sp.path, re.I):
                        queue.append((ab, depth + 1))
                else:
                    externals.add(sp.netloc.lower())

    return {
        "ok": True,
        "root": start,
        "pages": pages,
        "scripts": sorted(scripts)[:80],
        "externals": sorted(externals)[:80],
        "forms": forms[:60],
        "api_hints": sorted(api_hints)[:60],
    }


def format_web_audit(r: dict) -> str:
    if not r.get("ok"):
        return f"[ERROR] {r.get('error')}"
    lines = [
        "=" * 78,
        f"  32 CYBERAUDIT STUDIO // AUTHORIZED WEB VULNERABILITY & DEFENSE REPORT v{APP_VERSION}",
        f"  Timestamp : {r['checked_utc']}   |   Security Grade: {r['grade']} ({r['score']}/100)",
        "=" * 78,
        f"  TARGET URL : {r['url']}  (HTTP {r['status']} • {r['latency_ms']}ms)",
        f"  SERVER/CDN : {r['server']}  |  Edge/WAF: {r['dns']['cdn']}",
        f"  DNS / MAIL : A={', '.join(r['dns']['a']) or 'N/A'}  |  SPF={'PASS' if r['dns']['spf'] else 'MISSING'}  |  DMARC={'PASS' if r['dns']['dmarc'] else 'MISSING'}",
        f"  TLS / SSL  : {r['tls']['proto']}  |  Issuer: {r['tls']['issuer']}  |  Expires: {r['tls']['expires']}",
        "",
        f"--- FINDINGS & DEFENSIVE REMEDIATIONS ({len(r['findings'])}) ---",
    ]
    if not r["findings"]:
        lines.append("  [EXCELLENT] Zero high/medium misconfigurations detected!")
    for idx, f in enumerate(r["findings"], 1):
        lines.append(f"  [{idx:02d}] [{f['severity']:8s}] {f['title']}")
        lines.append(f"       Detail : {f['detail']}")
        lines.append(f"       Fix    : {f['fix']}")
    return "\n".join(lines)


def ask_local_ollama(report_text: str) -> str:
    payload = json.dumps({
        "model": "qwen2.5:0.5b",
        "stream": False,
        "prompt": (
            "You are CyberDeckOS Local Defensive Cyber Security AI. Summarize the top 5 defensive "
            "priorities and exact hardening steps for this authorized audit report:\n\n" + report_text[:3500]
        ),
    }).encode("utf-8")
    try:
        req = urllib.request.Request(f"{OLLAMA_HOST}/api/generate", data=payload, headers={"Content-Type": "application/json"})
        with urllib.request.urlopen(req, timeout=40) as resp:
            d = json.loads(resp.read().decode("utf-8", "ignore"))
            return d.get("response", "").strip() or "[Ollama] Empty response."
    except Exception as exc:
        return f"[Local Ollama Offline] Start Ollama via '18 Ollama Local AI' or run 'ollama serve &' ({exc})"


def run_gui() -> int:
    from PyQt6.QtCore import QObject, Qt, pyqtSignal
    from PyQt6.QtGui import QIcon
    from PyQt6.QtWidgets import (
        QApplication, QCheckBox, QComboBox, QFileDialog, QHBoxLayout, QLabel,
        QLineEdit, QMainWindow, QPushButton, QSpinBox, QTabWidget, QTextEdit,
        QVBoxLayout, QWidget,
    )

    class Sig(QObject):
        log_web = pyqtSignal(str)
        log_spider = pyqtSignal(str)
        log_net = pyqtSignal(str)
        log_cli = pyqtSignal(str)
        log_def = pyqtSignal(str)
        log_ai = pyqtSignal(str)
        job_upd = pyqtSignal()

    class CyberAuditWindow(QMainWindow):
        def __init__(self):
            super().__init__()
            pal = load_live_theme()
            self.setWindowTitle(f"32 CyberAudit Studio v{APP_VERSION} — Unified Web, Spider, Network Mapper, OWASP ZAP, Burp & Defense Workbench")
            self.resize(1220, 780)
            self.sig = Sig()
            self.sig.log_web.connect(self.out_web.append if hasattr(self, "out_web") else (lambda _s: None))
            self.active_procs = {}
            self.stop_events = {}
            self.last_report = ""

            cw = QWidget()
            self.setCentralWidget(cw)
            root = QVBoxLayout(cw)
            root.setContentsMargins(10, 8, 10, 8)
            root.setSpacing(6)

            hdr = QLabel(f"◈ 32 CYBERAUDIT STUDIO v{APP_VERSION} // ALL-IN-ONE CONCURRENT WEB ANALYSIS • SPIDER • NMAP • NIKTO • OWASP ZAP • BURP • GOV/SERVER DEFENSE")
            hdr.setStyleSheet(f"color:{pal['primary']};font-weight:900;font-size:12px;")
            root.addWidget(hdr)

            # Master Target & Authorization Bar (shared across all parallel tabs!)
            tbar = QHBoxLayout()
            self.target_in = QLineEdit("https://futuristicsoftwares.github.io")
            self.target_in.setPlaceholderText("Authorized Target URL, Domain, IPv4, or LAN CIDR (e.g. https://yourdomain.dev or 192.168.1.0/24)")
            self.chk_auth = QCheckBox("I confirm written authorization / ownership for this target")
            self.chk_auth.setChecked(True)
            self.chk_tor = QCheckBox("Route CLI Scans via ProxyChains/Tor")
            btn_all = QPushButton("⚡ RUN ALL PARALLEL SCANS (WEB + SPIDER + NMAP + NIKTO)")
            btn_all.setObjectName("ok")
            btn_all.clicked.connect(self._run_all_parallel)
            btn_stop_all = QPushButton("⏹ STOP ALL")
            btn_stop_all.setObjectName("danger")
            btn_stop_all.clicked.connect(self._stop_all)
            tbar.addWidget(QLabel("Target:"))
            tbar.addWidget(self.target_in, 2)
            tbar.addWidget(self.chk_auth)
            tbar.addWidget(self.chk_tor)
            tbar.addWidget(btn_all)
            tbar.addWidget(btn_stop_all)
            root.addLayout(tbar)

            self.tabs = QTabWidget()
            root.addWidget(self.tabs, 1)

            # --- TAB 1: Web Vulnerability & Header Scanner + Nikto / SSLScan / WhatWeb ---
            t1 = QWidget(); l1 = QVBoxLayout(t1)
            r1 = QHBoxLayout()
            b_wscan = QPushButton("🔍 BUILT-IN WEB VULN & HEADER AUDIT")
            b_wscan.setObjectName("ok")
            b_wscan.clicked.connect(self._start_web_audit)
            b_nikto = QPushButton("🧪 RUN NIKTO SCANNER")
            b_nikto.clicked.connect(lambda: self._spawn_cli_job("Nikto", self._build_nikto_cmd(), self.sig.log_web))
            b_whatweb = QPushButton("🧬 WHATWEB / STACK")
            b_whatweb.clicked.connect(lambda: self._spawn_cli_job("WhatWeb", self._build_whatweb_cmd(), self.sig.log_web))
            b_ssl = QPushButton("🔐 SSLSCAN TLS AUDIT")
            b_ssl.clicked.connect(lambda: self._spawn_cli_job("SSLScan", self._build_sslscan_cmd(), self.sig.log_web))
            b_save = QPushButton("💾 EXPORT REPORT")
            b_save.clicked.connect(self._export_report)
            for b in (b_wscan, b_nikto, b_whatweb, b_ssl, b_save):
                r1.addWidget(b)
            l1.addLayout(r1)
            self.out_web = QTextEdit(); self.out_web.setReadOnly(True)
            self.out_web.setPlainText("Ready. Run Built-In Web Vulnerability & Header Audit, Nikto, WhatWeb, and SSLScan concurrently with zero UI freeze.")
            l1.addWidget(self.out_web, 1)
            self.tabs.addTab(t1, "01 // Web Vuln & Nikto")

            # --- TAB 2: Web Crawler & Spider ---
            t2 = QWidget(); l2 = QVBoxLayout(t2)
            r2 = QHBoxLayout()
            r2.addWidget(QLabel("Max Pages:"))
            self.sp_max = QSpinBox(); self.sp_max.setRange(5, 250); self.sp_max.setValue(40)
            b_sp = QPushButton("🕷 START WEB SPIDER / CRAWLER")
            b_sp.setObjectName("ok")
            b_sp.clicked.connect(self._start_spider)
            b_gob = QPushButton("📂 GOBUSTER / FFUF DIR AUDIT")
            b_gob.clicked.connect(lambda: self._spawn_cli_job("Gobuster", self._build_gobuster_cmd(), self.sig.log_spider))
            r2.addWidget(self.sp_max); r2.addWidget(b_sp); r2.addWidget(b_gob); r2.addStretch(1)
            l2.addLayout(r2)
            self.out_spider = QTextEdit(); self.out_spider.setReadOnly(True)
            self.out_spider.setPlainText("Same-origin Web Spider discovers routes, forms, JS bundles, API endpoints & external hosts concurrently.")
            l2.addWidget(self.out_spider, 1)
            self.tabs.addTab(t2, "02 // Web Crawler & Spider")

            # --- TAB 3: Network Mapper (Nmap Topology) ---
            t3 = QWidget(); l3 = QVBoxLayout(t3)
            r3 = QHBoxLayout()
            self.nmap_mode = QComboBox()
            self.nmap_mode.addItems([
                "Fast Top-100 Service Map (-sT -sV -Pn --top-ports 100)",
                "Web & TLS Ports Audit (-sT -sV -Pn -p 80,443,8080,8443 --script http-headers,ssl-cert)",
                "Authorized Full Top-1000 (-sT -sV -Pn -T4)",
                "Local LAN Asset Discovery (-sn 192.168.1.0/24)",
            ])
            b_nmap = QPushButton("🗺 RUN NETWORK MAPPER (NMAP)")
            b_nmap.setObjectName("ok")
            b_nmap.clicked.connect(self._start_nmap)
            b_mtr = QPushButton("📡 ROUTE TRACE (MTR)")
            b_mtr.clicked.connect(lambda: self._spawn_cli_job("MTR", ["mtr", "-r", "-c", "5", self._target_host()], self.sig.log_net))
            r3.addWidget(self.nmap_mode, 2); r3.addWidget(b_nmap); r3.addWidget(b_mtr)
            l3.addLayout(r3)
            self.out_net = QTextEdit(); self.out_net.setReadOnly(True)
            self.out_net.setPlainText("Network Mapper visualizes open ports, services, TLS certs & routes without blocking other scans.")
            l3.addWidget(self.out_net, 1)
            self.tabs.addTab(t3, "03 // Network Mapper (Nmap)")

            # --- TAB 4: OWASP ZAP, Burp Suite & MitmProxy Hub ---
            t4 = QWidget(); l4 = QVBoxLayout(t4)
            r4 = QHBoxLayout()
            b_zap = QPushButton("⚡ LAUNCH OWASP ZAP")
            b_zap.setObjectName("ok")
            b_zap.clicked.connect(lambda: self._launch_suite("zaproxy", ["zaproxy", "owasp-zap", "/usr/share/zaproxy/zap.sh"], "OWASP ZAP"))
            b_burp = QPushButton("🔥 LAUNCH BURP SUITE")
            b_burp.clicked.connect(lambda: self._launch_suite("burpsuite", ["burpsuite", "/usr/local/bin/burpsuite"], "Burp Suite Community"))
            b_mitm = QPushButton("🔎 MITMPROXY WEB (:8081)")
            b_mitm.clicked.connect(lambda: self._launch_suite("mitmweb", ["mitmweb", "mitmproxy"], "MitmProxy Web"))
            b_cbpx = QPushButton("🌐 CYBERBROWSER -> PROXY :8080")
            b_cbpx.clicked.connect(self._launch_browser_proxy8080)
            b_inst = QPushButton("⬇ INSTALL / VERIFY ALL WEBSEC TOOLS")
            b_inst.clicked.connect(self._install_missing_tools)
            for b in (b_zap, b_burp, b_mitm, b_cbpx, b_inst):
                r4.addWidget(b)
            l4.addLayout(r4)
            self.out_cli = QTextEdit(); self.out_cli.setReadOnly(True)
            l4.addWidget(self.out_cli, 1)
            self.tabs.addTab(t4, "04 // OWASP ZAP & Burp Hub")

            # --- TAB 5: Website, Server, Datacenter & Government Defense + Attacker Tracing ---
            t5 = QWidget(); l5 = QVBoxLayout(t5)
            r5 = QHBoxLayout()
            for lbl, cmd in (
                ("🔥 30 CYBERSHIELD ANTI-DDOS", ["/usr/local/bin/cyberdeck-antiddos", "gui"]),
                ("🔍 25 CYBERTRACE OSINT", ["/usr/local/bin/cyberdeck-trace", "--gui"]),
                ("🎯 27 CYBERSENTRY TRACKER", ["/usr/local/bin/cyberdeck-sentry", "--gui"]),
                ("🧩 29 CYBERUNMASK LAB", ["/usr/local/bin/cyberdeck-unmask", "gui"]),
                ("🛡 13 ANONYMOUS SHIELD", ["/usr/local/bin/cyber-anonymous-gui"]),
            ):
                bb = QPushButton(lbl)
                bb.clicked.connect(lambda _c=False, c=cmd: self._open_app(c))
                r5.addWidget(bb)
            l5.addLayout(r5)
            self.out_def = QTextEdit(); self.out_def.setReadOnly(True)
            self.out_def.setPlainText(
                "CYBERDECK OS // NATIONAL, GOVERNMENT, DATACENTER & WEBSITE DEFENSE COMMAND CENTER\n"
                "=================================================================================\n"
                "Built by FuturisticSoftwares to protect people, businesses, servers, datacenters,\n"
                "and government infrastructure against cyber criminals, DDoS & ransomware groups:\n"
                "  1. Audit & Harden Websites/Servers -> Tab 01 (Vuln/Headers/TLS) + Tab 02 (Spider)\n"
                "  2. Map Authorized Infrastructure    -> Tab 03 (Nmap) + Tab 04 (OWASP ZAP / Burp)\n"
                "  3. Defend Against Active DDoS       -> 30 CyberShield Anti-DDoS (4-Layer Kit)\n"
                "  4. Lawfully Trace & Back-Track      -> 25 CyberTrace + 27 CyberSentry + 29 CyberUnmask\n"
                "  5. Zero-Trace Investigator OPSEC    -> 13 CYBER // ANONYMOUS MODE + 'cyberdeck wipe'\n"
            )
            l5.addWidget(self.out_def, 1)
            self.tabs.addTab(t5, "05 // Server & Gov Defense")

            # --- TAB 6: Concurrent Jobs & Local Ollama AI Remediation Analyst ---
            t6 = QWidget(); l6 = QVBoxLayout(t6)
            r6 = QHBoxLayout()
            b_ai = QPushButton("🤖 ANALYZE LATEST AUDIT WITH LOCAL OLLAMA AI (100% OFFLINE)")
            b_ai.setObjectName("ok")
            b_ai.clicked.connect(self._ask_ollama)
            self.jobs_lbl = QLabel("Active Concurrent Jobs: 0")
            r6.addWidget(b_ai); r6.addStretch(1); r6.addWidget(self.jobs_lbl)
            l6.addLayout(r6)
            self.out_ai = QTextEdit(); self.out_ai.setReadOnly(True)
            self.out_ai.setPlainText("Run any Web Audit or Network scan, then click above to generate 100% offline remediation guidance from Local Ollama AI.")
            l6.addWidget(self.out_ai, 1)
            self.tabs.addTab(t6, "06 // Live Jobs & Local AI")

            # Wire signals now that all widgets exist
            self.sig.log_web.connect(self.out_web.append)
            self.sig.log_spider.connect(self.out_spider.append)
            self.sig.log_net.connect(self.out_net.append)
            self.sig.log_cli.connect(self.out_cli.append)
            self.sig.log_def.connect(self.out_def.append)
            self.sig.log_ai.connect(self.out_ai.append)
            self.sig.job_upd.connect(self._refresh_jobs)

            self._probe_installed_tools()
            self.setStyleSheet(f"""
                QMainWindow, QWidget {{ background: {pal['bg']}; color: {pal['font']}; font-family: 'JetBrains Mono', monospace; font-size: 11px; }}
                QLineEdit, QComboBox, QSpinBox, QTextEdit {{ background: {pal['bg2']}; color: {pal['font']}; border: 1px solid {pal['dim']}; border-radius: 5px; padding: 6px; }}
                QPushButton {{ background: {pal['title_bg']}; color: {pal['primary']}; border: 1px solid {pal['primary']}; border-radius: 5px; padding: 6px 10px; font-weight: 700; font-size: 10px; }}
                QPushButton:hover {{ background: {pal['dim']}; color: #ffffff; }}
                QPushButton#ok {{ border-color: {pal['secondary']}; color: {pal['secondary']}; }}
                QPushButton#danger {{ border-color: #ff4d6d; color: #ff9eb0; background: #260914; }}
                QTabWidget::pane {{ border: 1px solid {pal['dim']}; }}
                QTabBar::tab {{ background: {pal['bg2']}; color: {pal['muted']}; padding: 6px 10px; border: 1px solid {pal['dim']}; font-size: 10px; }}
                QTabBar::tab:selected {{ background: {pal['title_bg']}; color: {pal['secondary']}; border-bottom: 2px solid {pal['secondary']}; font-weight: 800; }}
            """)

        def _require_auth(self) -> bool:
            if not self.chk_auth.isChecked():
                self.out_web.append("[GUARD] Check the target authorization box before starting any active audit.")
                return False
            return True

        def _target_host(self) -> str:
            raw = self.target_in.text().strip()
            if raw.startswith(("http://", "https://")):
                return urllib.parse.urlsplit(raw).hostname or raw
            return raw.split("/")[0].split(":")[0]

        def _maybe_pc(self, cmd: list[str]) -> list[str]:
            if self.chk_tor.isChecked():
                pc = shutil.which("proxychains4") or shutil.which("proxychains")
                if pc:
                    return [pc, "-q", *cmd]
            return cmd

        def _refresh_jobs(self):
            names = [k for k, p in self.active_procs.items() if p and p.poll() is None]
            self.jobs_lbl.setText(f"Active Concurrent Jobs: {len(names)}" + (f" ({', '.join(names)})" if names else ""))

        def _spawn_cli_job(self, name: str, cmd: list[str], sig_out):
            if not self._require_auth():
                return
            full_cmd = self._maybe_pc(cmd)
            if not shutil.which(full_cmd[0]) and not os.path.exists(full_cmd[0]):
                sig_out.emit(f"[MISSING TOOL] '{full_cmd[0]}' not installed yet — click 'INSTALL / VERIFY ALL WEBSEC TOOLS' in Tab 04.")
                return
            sig_out.emit(f"\n>>> [{name}] Launching concurrently: {' '.join(full_cmd)}")
            def _worker():
                try:
                    p = subprocess.Popen(full_cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
                    self.active_procs[name] = p
                    self.sig.job_upd.emit()
                    for ln in p.stdout:
                        sig_out.emit(ln.rstrip())
                    p.wait()
                    sig_out.emit(f"<<< [{name}] Finished (exit={p.returncode})")
                except Exception as exc:
                    sig_out.emit(f"[ERROR {name}] {exc}")
                finally:
                    self.active_procs.pop(name, None)
                    self.sig.job_upd.emit()
            threading.Thread(target=_worker, daemon=True).start()

        def _build_nikto_cmd(self):
            return ["nikto", "-h", _normalize_url(self.target_in.text()), "-maxtime", "90s", "-Tuning", "123b"]

        def _build_whatweb_cmd(self):
            return ["whatweb", "-a", "1", _normalize_url(self.target_in.text())]

        def _build_sslscan_cmd(self):
            return ["sslscan", "--no-colour", self._target_host()]

        def _build_gobuster_cmd(self):
            wl = next((p for p in ("/usr/share/wordlists/dirb/common.txt", "/usr/share/dirb/wordlists/common.txt") if os.path.isfile(p)), "")
            if wl:
                return ["gobuster", "dir", "-u", _normalize_url(self.target_in.text()), "-w", wl, "-t", "16", "--no-error"]
            return ["whatweb", "-v", _normalize_url(self.target_in.text())]

        def _start_web_audit(self):
            if not self._require_auth():
                return
            u = self.target_in.text().strip()
            self.sig.log_web.emit(f"\n[AUDIT] Scanning {u} (Headers, CSP, HSTS, Cookies, TLS, DNS/SPF/DMARC & Exposed Files)...")
            def _w():
                rep = format_web_audit(run_web_vuln_audit(u))
                self.last_report = rep
                self.sig.log_web.emit(rep)
            threading.Thread(target=_w, daemon=True).start()

        def _start_spider(self):
            if not self._require_auth():
                return
            u = self.target_in.text().strip()
            lim = self.sp_max.value()
            ev = threading.Event()
            self.stop_events["spider"] = ev
            self.sig.log_spider.emit(f"\n[SPIDER] Crawling {u} (max {lim} pages, same-origin safe)...")
            def _w():
                res = run_web_spider(u, max_pages=lim, progress_cb=lambda m: self.sig.log_spider.emit(m), stop_ev=ev)
                if res.get("ok"):
                    summary = (
                        f"\n[SPIDER COMPLETE] Pages: {len(res['pages'])} | Scripts: {len(res['scripts'])} | "
                        f"Forms: {len(res['forms'])} | API Hints: {len(res['api_hints'])} | External Hosts: {len(res['externals'])}\n"
                        f"  API Routes : {', '.join(res['api_hints'][:20]) or 'None'}\n"
                        f"  Externals  : {', '.join(res['externals'][:20]) or 'None'}"
                    )
                    self.sig.log_spider.emit(summary)
                else:
                    self.sig.log_spider.emit(f"[SPIDER ERROR] {res.get('error')}")
            threading.Thread(target=_w, daemon=True).start()

        def _start_nmap(self):
            idx = self.nmap_mode.currentIndex()
            host = self._target_host()
            if idx == 0:
                cmd = ["nmap", "-sT", "-sV", "-Pn", "--top-ports", "100", host]
            elif idx == 1:
                cmd = ["nmap", "-sT", "-sV", "-Pn", "-p", "80,443,8080,8443", "--script", "http-headers,ssl-cert", host]
            elif idx == 2:
                cmd = ["nmap", "-sT", "-sV", "-Pn", "-T4", host]
            else:
                cidr = host if "/" in host else "192.168.1.0/24"
                cmd = ["nmap", "-sn", cidr]
            self._spawn_cli_job("Nmap", cmd, self.sig.log_net)

        def _run_all_parallel(self):
            if not self._require_auth():
                return
            self._start_web_audit()
            self._start_spider()
            self._start_nmap()
            if shutil.which("nikto"):
                self._spawn_cli_job("Nikto", self._build_nikto_cmd(), self.sig.log_web)

        def _stop_all(self):
            for ev in self.stop_events.values():
                ev.set()
            for name, p in list(self.active_procs.items()):
                try:
                    p.terminate()
                except Exception:
                    pass
            self.active_procs.clear()
            self._refresh_jobs()
            self.out_web.append("[STOPPED] All active concurrent jobs terminated cleanly.")

        def _probe_installed_tools(self):
            tools = ["nmap", "nikto", "whatweb", "sslscan", "gobuster", "ffuf", "sqlmap", "zaproxy", "burpsuite", "mitmweb", "tshark"]
            lines = ["TOOL AVAILABILITY MATRIX (Click 'INSTALL / VERIFY ALL WEBSEC TOOLS' to auto-install missing tools):"]
            for t in tools:
                ok = bool(shutil.which(t))
                lines.append(f"  [{'READY ' if ok else 'AVAIL '}] {t:14s} -> {shutil.which(t) or 'Not yet installed (1-click install available)'}")
            lines.append("\nProxy Intercept Workflow: Launch OWASP ZAP or Burp Suite on 127.0.0.1:8080, then click 'CYBERBROWSER -> PROXY :8080'.")
            self.out_cli.setPlainText("\n".join(lines))

        def _launch_suite(self, key: str, bins: list[str], title: str):
            found = next((b for b in bins if shutil.which(b) or os.path.isfile(b)), "")
            if not found:
                self.sig.log_cli.emit(f"[{title}] Not installed yet. Click 'INSTALL / VERIFY ALL WEBSEC TOOLS' or run: sudo apt install -y {key}")
                return
            subprocess.Popen([found], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
            self.sig.log_cli.emit(f"[LAUNCHED] {title} ({found}) running concurrently!")

        def _launch_browser_proxy8080(self):
            env = os.environ.copy()
            env["QTWEBENGINE_CHROMIUM_FLAGS"] = (env.get("QTWEBENGINE_CHROMIUM_FLAGS", "") + " --proxy-server=http://127.0.0.1:8080 --ignore-certificate-errors").strip()
            subprocess.Popen(["/usr/local/bin/cyberbrowser", _normalize_url(self.target_in.text())], env=env, start_new_session=True)
            self.sig.log_cli.emit("[LAUNCHED] CyberBrowser routed through 127.0.0.1:8080 (OWASP ZAP / Burp Suite Intercept Proxy)!")

        def _install_missing_tools(self):
            cmd = [
                "sudo", "-n", "bash", "-c",
                "DEBIAN_FRONTEND=noninteractive apt-get update -qq && "
                "DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "
                "nmap nikto whatweb sslscan gobuster ffuf sqlmap mitmproxy zaproxy dirb tshark 2>&1 || true"
            ]
            self._spawn_cli_job("Apt-Install", cmd, self.sig.log_cli)

        def _open_app(self, cmd: list[str]):
            if os.path.exists(cmd[0]):
                subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
                self.sig.log_def.emit(f"[OPENED] {' '.join(cmd)}")

        def _ask_ollama(self):
            txt = self.last_report or self.out_web.toPlainText()
            self.sig.log_ai.emit("\n[OLLAMA] Analyzing audit findings locally (100% offline)...")
            threading.Thread(target=lambda: self.sig.log_ai.emit(ask_local_ollama(txt)), daemon=True).start()

        def _export_report(self):
            fp, _ = QFileDialog.getSaveFileName(self, "Save CyberAudit Report", str(Path.home() / "cyberaudit-report.txt"), "Text (*.txt)")
            if fp:
                Path(fp).write_text(self.out_web.toPlainText() + "\n\n" + self.out_spider.toPlainText() + "\n\n" + self.out_net.toPlainText(), encoding="utf-8")

    app = QApplication(sys.argv)
    app.setApplicationName("cyberdeck-audit")
    app.setDesktopFileName("cyberdeck-audit")
    for _ic in ("/usr/share/pixmaps/cyberdeckos-logo.png", "/usr/share/pixmaps/cyberdeckos-logo.svg"):
        if os.path.isfile(_ic):
            app.setWindowIcon(QIcon(_ic))
            break
    win = CyberAuditWindow()
    if not app.windowIcon().isNull():
        win.setWindowIcon(app.windowIcon())
    win.show()
    return app.exec()


def main() -> int:
    args = sys.argv[1:]
    if not args or args[0] in ("gui", "--gui"):
        return run_gui()
    if args[0] == "web" and len(args) >= 2:
        print(format_web_audit(run_web_vuln_audit(args[1])))
        return 0
    if args[0] == "spider" and len(args) >= 2:
        lim = int(args[2]) if len(args) >= 3 and args[2].isdigit() else 25
        print(json.dumps(run_web_spider(args[1], max_pages=lim), indent=2))
        return 0
    if args[0] == "net" and len(args) >= 2:
        return subprocess.call(["nmap", "-sT", "-sV", "-Pn", "--top-ports", "100", args[1]])
    print("Usage: cyberdeck-audit [gui | web <url> | spider <url> [max_pages] | net <host>]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
