#!/usr/bin/env python3
"""
=============================================================================
CyberBrowser v2.0.0 â€” Next-Gen Tactical Privacy, OSINT & Agentic AI Browser
Unique Vertical Command-Rail HUD Architecture (Non-Chrome / Non-Firefox UI)
Platform : CyberDeckOS PROFESSIONAL & Cross-Platform (Linux / Windows)
Repos    : https://github.com/FuturisticSoftwares/CyberBrowser
           https://github.com/FuturisticSoftwares/TerminalDeck-WebUI
Author   : FuturisticSoftwares (Team White Hat / PinoyUnknown)
=============================================================================
"""

import json
import os
import shutil
import socket
import ssl
import subprocess
import sys
import threading
import urllib.parse
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

APP_NAME = "CyberBrowser"
APP_VERSION = "2.2.0"
BING_REWARDS_URL = "https://rewards.bing.com/welcome?rh=KUrBj-Lpxm4&ref=rafsrchae"
WEBRADIO_CWS_URL = "https://chromewebstore.google.com/detail/dbadbhphncfamclldknfcphldadobdba"

REPO_CYBERBROWSER = "https://github.com/FuturisticSoftwares/CyberBrowser"
REPO_TERMINALDECK_UI = "https://github.com/FuturisticSoftwares/TerminalDeck-WebUI"
REPO_CYBERWORLD = "https://github.com/FuturisticSoftwares/FuturisticSoftwares.github.io"
REPO_CCTV = "https://github.com/FuturisticSoftwares/CyberDeck-PUBLIC-CCTV"
REPO_SPOOFING = "https://github.com/teamwhitehatdev/SpoofingBrowser"
REPO_WEBRADIO = "https://github.com/PinoyUnknown/WebRadio-Extension"
REPO_SHOWINFO = "https://github.com/PinoyUnknown/SHOW-INFO"

UA_PROFILES = {
    "CYBER": "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) CyberBrowser/2.0.0 Safari/537.36",
    "STEALTH": "Mozilla/5.0 (X11; Linux x86_64; rv:133.0) Gecko/20100101 Firefox/133.0",
    "HARDENED": "Mozilla/5.0 (Windows NT 10.0; rv:128.0) Gecko/20100101 Firefox/128.0",
    "MOBILE": "Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) CyberBrowser/2.0.0 Mobile Safari/537.36",
}

TRACKER_DOMAINS = (
    "doubleclick.net", "googlesyndication.com", "google-analytics.com",
    "googletagmanager.com", "googleadservices.com", "adservice.google.com",
    "scorecardresearch.com", "adnxs.com", "taboola.com", "outbrain.com",
    "hotjar.com", "mixpanel.com", "segment.io", "connect.facebook.net",
    "ads-twitter.com", "analytics.tiktok.com", "criteo.com", "pubmatic.com",
    "rubiconproject.com", "quantserve.com", "clarity.ms", "bat.bing.com",
    "amplitude.com", "fullstory.com", "newrelic.com", "nr-data.net",
    "demdex.net", "omtrdc.net", "chartbeat.com", "optimizely.com",
    "branch.io", "appsflyer.com", "adjust.com", "amazon-adsystem.com",
    "moatads.com", "adsrvr.org", "casalemedia.com", "openx.net",
    "smartadserver.com", "zedo.com", "revcontent.com", "mgid.com",
)

HUD_QSS = """
QMainWindow, QWidget {
    background-color: #030711;
    color: #dff6ff;
    font-family: "JetBrains Mono", "Fira Code", "DejaVu Sans Mono", monospace;
    font-size: 12px;
}
QFrame#leftRail {
    background-color: #050c19;
    border-right: 1px solid #16415c;
    min-width: 72px;
    max-width: 72px;
}
QToolBar {
    background-color: #060f1e;
    border-bottom: 1px solid #174663;
    spacing: 4px;
    padding: 4px 8px;
}
QPushButton {
    background-color: #091829;
    color: #9be8ff;
    border: 1px solid #184a66;
    border-radius: 3px;
    padding: 4px 8px;
    font-weight: 600;
}
QPushButton:hover {
    background-color: #102d47;
    border-color: #38ecff;
    color: #ffffff;
}
QPushButton:checked {
    background-color: #093b34;
    border-color: #2ef2a4;
    color: #6aff9c;
}
QPushButton#railBtn {
    background-color: #071425;
    border: 1px solid #13384f;
    color: #8adfff;
    padding: 6px 2px;
    font-size: 10px;
    min-height: 40px;
}
QPushButton#railBtn:hover {
    background-color: #0f2c46;
    border-color: #38ecff;
    color: #ffffff;
}
QPushButton#railBtnOk {
    background-color: #062825;
    border: 1px solid #2ef2a4;
    color: #6aff9c;
    padding: 6px 2px;
    font-size: 10px;
    min-height: 40px;
}
QPushButton#railBtnGhost {
    background-color: #1e0d33;
    border: 1px solid #a855f7;
    color: #d8b4fe;
    padding: 6px 2px;
    font-size: 10px;
    min-height: 40px;
}
QPushButton#updateBtn {
    background-color: #072a23;
    border: 1px solid #2ef2a4;
    color: #6aff9c;
    font-weight: 700;
}
QLineEdit#urlBar, QLineEdit#aiInput {
    background-color: #02060e;
    color: #e6fbff;
    border: 1px solid #1d5b7a;
    border-radius: 3px;
    padding: 5px 10px;
}
QLineEdit#urlBar:focus, QLineEdit#aiInput:focus {
    border: 1px solid #38ecff;
}
QTabWidget::pane {
    border-top: 1px solid #163b52;
    background: #030710;
}
QTabBar::tab {
    background: #071222;
    color: #7ea8c4;
    border: 1px solid #132d42;
    border-bottom: none;
    padding: 6px 12px;
    margin-right: 2px;
    min-width: 100px;
    max-width: 220px;
}
QTabBar::tab:selected {
    background: #0c2238;
    color: #38ecff;
    border-top: 2px solid #38ecff;
    font-weight: 700;
}
QTextEdit {
    background-color: #02060d;
    color: #8df5d2;
    border: 1px solid #18445c;
    font-size: 11px;
    padding: 6px;
}
QStatusBar {
    background-color: #040b16;
    color: #6ab5cf;
    border-top: 1px solid #143347;
    font-size: 11px;
}
QLabel#secBadge {
    padding: 3px 8px;
    border-radius: 3px;
    font-weight: 700;
    font-size: 10px;
}
"""


def resolve_local_file(*candidates: Path, fallback: str = "https://duckduckgo.com") -> str:
    for p in candidates:
        if p.exists():
            return p.as_uri()
    return fallback


def resolve_startpage_url() -> str:
    here = Path(__file__).resolve().parent
    return resolve_local_file(
        Path("/opt/cyberdeck/cyberbrowser/startpage/index.html"),
        here / "startpage" / "index.html",
    )


def resolve_cctv_url() -> str:
    return resolve_local_file(
        Path("/opt/cyberdeck/public-cctv/index.html"),
        Path(__file__).resolve().parents[2] / "CyberDeck-PUBLIC-CCTV" / "index.html",
        fallback=REPO_CCTV,
    )


def resolve_world_url() -> str:
    os_user = os.environ.get("USER") or os.environ.get("USERNAME") or "whitehat"
    for port in (8765, 7777):
        try:
            with socket.create_connection(("127.0.0.1", port), timeout=0.25):
                return f"http://127.0.0.1:{port}/index.html?osuser={urllib.parse.quote(os_user)}"
        except OSError:
            pass
    # Auto-start local CyberWorld 3D server on CyberDeckOS if installed
    launcher = Path("/usr/local/bin/cyberdeck-world")
    if launcher.exists():
        try:
            subprocess.run([str(launcher), "--server-only"], timeout=8, check=False)
            with socket.create_connection(("127.0.0.1", 8765), timeout=0.6):
                return f"http://127.0.0.1:8765/index.html?osuser={urllib.parse.quote(os_user)}"
        except Exception:
            pass
    return "https://futuristicsoftwares.github.io/"


def resolve_vdisplay_url() -> str:
    return resolve_local_file(
        Path("/opt/cyberdeck/virtual-display/index.html"),
        Path(__file__).resolve().parents[2] / "VirtualDisplay" / "index.html",
        fallback="https://github.com/FuturisticSoftwares/VirtualDisplay",
    )


CYBERBROWSER_FALLBACK_SVG = b"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">
  <rect width="64" height="64" rx="12" fill="#050d1a"/>
  <circle cx="32" cy="32" r="22" fill="none" stroke="#38ecff" stroke-width="2.6"/>
  <ellipse cx="32" cy="32" rx="11" ry="22" fill="none" stroke="#6aff9c" stroke-width="1.8"/>
  <line x1="10" y1="32" x2="54" y2="32" stroke="#38ecff" stroke-width="1.8"/>
  <circle cx="32" cy="32" r="4.5" fill="#6aff9c"/>
</svg>"""


def resolve_icon_path() -> str:
    for p in (
        Path("/usr/share/icons/CyberDeck-HUD/scalable/apps/cyberbrowser.svg"),
        Path("/usr/share/icons/hicolor/256x256/apps/cyberbrowser.png"),
        Path("/usr/share/icons/CyberDeck-HUD/scalable/apps/start-here-kde.svg"),
        Path("/usr/share/icons/cyberdeck-hud/png/hud-world-3d.png"),
    ):
        if p.exists():
            return str(p)
    return ""


def show_info_inspect(url_str: str, active_ua: str) -> dict:
    """SHOW-INFO passive DNS, TLS, Security Header & Fingerprint telemetry snapshot."""
    parsed = urllib.parse.urlparse(url_str)
    host = parsed.hostname or ""
    scheme = parsed.scheme or ""
    port = parsed.port or (443 if scheme == "https" else 80)
    report = {
        "module": "CyberBrowser v2.0 // SHOW-INFO Inspector",
        "repo": REPO_SHOWINFO,
        "timestamp_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "target_url": url_str,
        "hostname": host,
        "scheme": scheme,
        "port": port,
        "active_user_agent": active_ua,
        "resolved_ips": [],
        "tls": None,
        "http_status": None,
        "security_headers": {},
    }
    if not host:
        report["note"] = "Local HUD application document."
        return report

    try:
        infos = socket.getaddrinfo(host, port, type=socket.SOCK_STREAM)
        report["resolved_ips"] = sorted({info[4][0] for info in infos})
    except OSError as exc:
        report["dns_error"] = str(exc)

    if scheme == "https":
        try:
            ctx = ssl.create_default_context()
            with socket.create_connection((host, port), timeout=4) as sock:
                with ctx.wrap_socket(sock, server_hostname=host) as ssock:
                    cert = ssock.getpeercert()
                    issuer = dict(x[0] for x in cert.get("issuer", ()))
                    subject = dict(x[0] for x in cert.get("subject", ()))
                    report["tls"] = {
                        "protocol": ssock.version(),
                        "cipher": ssock.cipher()[0] if ssock.cipher() else "unknown",
                        "subject_cn": subject.get("commonName", ""),
                        "issuer_org": issuer.get("organizationName", issuer.get("commonName", "")),
                        "not_after": cert.get("notAfter", ""),
                    }
        except Exception as exc:
            report["tls"] = {"error": str(exc)}

    if scheme in ("http", "https"):
        try:
            req = urllib.request.Request(url_str, method="HEAD", headers={"User-Agent": active_ua})
            with urllib.request.urlopen(req, timeout=4) as resp:
                report["http_status"] = resp.status
                for hdr in (
                    "Server", "Content-Security-Policy", "Strict-Transport-Security",
                    "X-Frame-Options", "X-Content-Type-Options", "Referrer-Policy",
                    "Permissions-Policy", "Cross-Origin-Opener-Policy",
                ):
                    val = resp.headers.get(hdr)
                    report["security_headers"][hdr] = val if val else "MISSING"
        except Exception as exc:
            report["http_error"] = str(exc)

    return report


def run_github_self_update() -> str:
    """Universal 1-click CyberDeckOS GitHub + Built-In Tools updater."""
    lines = [
        f"[UPDATE] CyberDeckOS & CyberBrowser v{APP_VERSION} Universal GitHub Sync",
        "  â€¢ CyberDeckOS Core   : https://github.com/FuturisticSoftwares/CyberDeckOS",
        f"  â€¢ CyberBrowser       : {REPO_CYBERBROWSER}",
        f"  â€¢ TerminalDeck Suite : {REPO_TERMINALDECK_UI}",
        f"  â€¢ CyberWorld 3D      : {REPO_CYBERWORLD}",
        "  â€¢ Built-In Apps      : VirtualDisplay, CyberKeyboard, SpoofingBrowser, WebRadio, SHOW-INFO",
    ]
    helper = Path("/usr/local/bin/cyberdeck-update")
    if helper.exists():
        try:
            proc = subprocess.run(
                [str(helper), "all", "--github-only"],
                capture_output=True,
                text=True,
                timeout=180,
            )
            lines.append(proc.stdout.strip() or "(no stdout)")
            if proc.stderr.strip():
                lines.append("[STDERR] " + proc.stderr.strip())
            lines.append(f"[EXIT] {proc.returncode} â€” Restart CyberBrowser to load any new browser UI.")
            return "\n".join(lines)
        except Exception as exc:
            lines.append(f"[WARN] Helper error: {exc}")

    # Direct GitHub API commit check fallback
    for slug in (
        "FuturisticSoftwares/CyberDeckOS",
        "FuturisticSoftwares/CyberBrowser",
        "FuturisticSoftwares/TerminalDeck-WebUI",
        "FuturisticSoftwares/FuturisticSoftwares.github.io",
        "FuturisticSoftwares/VirtualDisplay",
        "FuturisticSoftwares/CyberKeyboard-FloatingUI",
    ):
        try:
            req = urllib.request.Request(
                f"https://api.github.com/repos/{slug}/commits?per_page=1",
                headers={"User-Agent": f"CyberBrowser/{APP_VERSION}"},
            )
            with urllib.request.urlopen(req, timeout=8) as r:
                data = json.loads(r.read().decode("utf-8"))
                top = data[0] if isinstance(data, list) and data else {}
                sha = (top.get("sha") or "empty")[:8]
                msg = (top.get("commit", {}).get("message") or "").splitlines()[0]
                lines.append(f"[GITHUB OK] {slug} -> {sha}: {msg}")
        except Exception as exc:
            lines.append(f"[GITHUB CHECK] {slug}: {exc}")
    return "\n".join(lines)


def query_local_ollama(prompt: str, context_url: str) -> str:
    payload = json.dumps({
        "model": os.environ.get("CYBERDECK_AI_MODEL", "llama3.2"),
        "prompt": (
            f"You are CyberBrowser v{APP_VERSION} Local Agentic AI Assistant on CyberDeckOS.\n"
            f"Active URL: {context_url}\nUser request: {prompt}\n"
            "Reply concisely with defensive security, OSINT, or engineering guidance."
        ),
        "stream": False,
    }).encode("utf-8")
    req = urllib.request.Request(
        "http://127.0.0.1:11434/api/generate",
        data=payload,
        headers={"Content-Type": "application/json"},
        method="POST",
    )
    try:
        with urllib.request.urlopen(req, timeout=20) as resp:
            data = json.loads(resp.read().decode("utf-8"))
            return data.get("response", "(empty local AI response)")
    except Exception as exc:
        return (
            f"[LOCAL AI OFFLINE] Could not reach local Ollama at 127.0.0.1:11434 ({exc}).\n"
            "Start local AI in TerminalDeck:\n"
            "  bash /opt/cyberdeck/ai-local/install-ollama-local.sh\n"
            "  ollama run llama3.2"
        )


def run_browser(initial_urls: list[str]) -> int:
    try:
        from PyQt6.QtCore import QObject, QSize, Qt, QUrl, pyqtSignal
        from PyQt6.QtGui import QAction, QIcon, QKeySequence
        from PyQt6.QtWebEngineCore import (
            QWebEngineDownloadRequest,
            QWebEnginePage,
            QWebEngineProfile,
            QWebEngineSettings,
            QWebEngineUrlRequestInterceptor,
        )
        from PyQt6.QtWebEngineWidgets import QWebEngineView
        from PyQt6.QtWidgets import (
            QApplication,
            QComboBox,
            QDockWidget,
            QFrame,
            QHBoxLayout,
            QLabel,
            QLineEdit,
            QMainWindow,
            QPushButton,
            QStatusBar,
            QTabWidget,
            QTextEdit,
            QToolBar,
            QVBoxLayout,
            QWidget,
        )
    except ImportError as exc:
        print(
            f"[CyberBrowser v{APP_VERSION}] PyQt6 WebEngine missing: {exc}\n"
            "Debian/CyberDeckOS: sudo apt install -y python3-pyqt6 python3-pyqt6.qtwebengine\n"
            "Windows           : pip install PyQt6 PyQt6-WebEngine",
            file=sys.stderr,
        )
        return 2

    class PrivacyShieldInterceptor(QWebEngineUrlRequestInterceptor):
        def __init__(self, on_block):
            super().__init__()
            self.enabled = True
            self.blocked_count = 0
            self.blocked_hosts = []
            self.on_block = on_block

        def interceptRequest(self, info):
            # Enforce DNT & Privacy headers on every outbound request
            info.setHttpHeader(b"DNT", b"1")
            info.setHttpHeader(b"Sec-GPC", b"1")
            if not self.enabled:
                return
            host = info.requestUrl().host().lower()
            for domain in TRACKER_DOMAINS:
                if host == domain or host.endswith("." + domain):
                    info.block(True)
                    self.blocked_count += 1
                    self.blocked_hosts.append(host)
                    if len(self.blocked_hosts) > 60:
                        self.blocked_hosts = self.blocked_hosts[-60:]
                    self.on_block(self.blocked_count, host)
                    return

    class AsyncSignals(QObject):
        text_ready = pyqtSignal(str)
        ai_ready = pyqtSignal(str)

    class CyberBrowserV2(QMainWindow):
        def __init__(self, urls: list[str]):
            super().__init__()
            self.setWindowTitle(f"{APP_NAME} v{APP_VERSION} // CyberDeckOS Tactical Privacy & Agentic AI Engine")
            self.resize(1380, 860)
            from PyQt6.QtGui import QPixmap
            icon_path = resolve_icon_path()
            if icon_path:
                self._app_icon = QIcon(icon_path)
            else:
                pm = QPixmap()
                pm.loadFromData(CYBERBROWSER_FALLBACK_SVG, "SVG")
                self._app_icon = QIcon(pm)
            self.setWindowIcon(self._app_icon)

            self.active_ua_key = "CYBER"
            self.signals = AsyncSignals()
            self.signals.text_ready.connect(self._set_inspector_text)
            self.signals.ai_ready.connect(self._append_ai_text)

            data_dir = Path.home() / ".local" / "share" / "cyberbrowser"
            cache_dir = Path.home() / ".cache" / "cyberbrowser"
            data_dir.mkdir(parents=True, exist_ok=True)
            cache_dir.mkdir(parents=True, exist_ok=True)

            self.profile = QWebEngineProfile("CyberBrowser_v2", self)
            self.profile.setPersistentStoragePath(str(data_dir))
            self.profile.setCachePath(str(cache_dir))
            self.profile.setHttpUserAgent(UA_PROFILES["CYBER"])
            self.profile.downloadRequested.connect(self._handle_download)

            self.shield = PrivacyShieldInterceptor(self._on_tracker_blocked)
            self.profile.setUrlRequestInterceptor(self.shield)

            # Ephemeral RAM-only Ghost profile (zero cookies/history saved to disk)
            self.ghost_profile = QWebEngineProfile(self)
            self.ghost_profile.setHttpUserAgent(UA_PROFILES["STEALTH"])
            self.ghost_profile.setUrlRequestInterceptor(self.shield)
            self.ghost_profile.downloadRequested.connect(self._handle_download)

            # Unique CyberBrowser Shell: Left Vertical Tactical Command Rail + Central Tab Stage
            root = QWidget()
            root_layout = QHBoxLayout(root)
            root_layout.setContentsMargins(0, 0, 0, 0)
            root_layout.setSpacing(0)

            self._build_left_rail(root_layout)

            self.tabs = QTabWidget()
            self.tabs.setDocumentMode(True)
            self.tabs.setTabsClosable(True)
            self.tabs.setMovable(True)
            self.tabs.tabCloseRequested.connect(self._close_tab)
            self.tabs.currentChanged.connect(self._sync_current_tab)
            root_layout.addWidget(self.tabs, 1)
            self.setCentralWidget(root)

            self._build_topbar()
            self._build_side_docks()

            self.status = QStatusBar()
            self.setStatusBar(self.status)
            self.status.showMessage(
                f"CYBERBROWSER v{APP_VERSION} ACTIVE // DNT + SEC-GPC + TRACKER SHIELD ENFORCED // ZERO TELEMETRY"
            )

            if urls:
                for u in urls:
                    self.open_tab(u)
            else:
                self.open_tab(resolve_startpage_url(), "CYBERDECK HOME")

        def _build_left_rail(self, parent_layout):
            rail = QFrame()
            rail.setObjectName("leftRail")
            vl = QVBoxLayout(rail)
            vl.setContentsMargins(4, 6, 4, 6)
            vl.setSpacing(5)

            rail_items = [
                ("âŒ‚\nHOME", "railBtn", "CyberBrowser Home (Bing Search & Tools)", lambda: self.navigate_current(resolve_startpage_url())),
                ("â—Ž\nWORLD", "railBtnOk", "Launch CyberWorld 3D (GOD'S EYE // OSINT & Real 3D Earth)", lambda: self.open_tab(resolve_world_url(), "CYBERWORLD 3D")),
                ("âœ¦\nPINOY", "railBtn", "PinoyUnknown Portal (pinoyunknown.github.io)", lambda: self.open_tab("https://pinoyunknown.github.io/", "PINOYUNKNOWN")),
                ("â–£\nV-DISP", "railBtn", "CyberDeckOS Virtual Screen Display", lambda: self.open_tab(resolve_vdisplay_url(), "VIRTUAL DISPLAY")),
                ("â™ª\nRADIO", "railBtn", "WebRadio Global FM & Tuner (Chrome Store dbadbhphncfamclldknfcphldadobdba)", self._toggle_radio_dock),
                ("â“˜\nINFO", "railBtn", "SHOW-INFO Passive DNS/TLS/Header Inspector", self._toggle_info_dock),
                ("â˜…\nAI", "railBtnOk", "Local Agentic AI Sidekick (Ollama 127.0.0.1)", self._toggle_ai_dock),
                ("â—†\nREWARD", "railBtnOk", "Join Microsoft Bing Rewards (Official Partner Referral Invite)", lambda: self.open_tab(BING_REWARDS_URL, "BING REWARDS")),
            ]
            for label, obj, tip, cb in rail_items:
                b = QPushButton(label)
                b.setObjectName(obj)
                b.setToolTip(tip)
                b.clicked.connect(cb)
                vl.addWidget(b)
            vl.addStretch(1)
            parent_layout.addWidget(rail)

        def _build_topbar(self):
            tb = QToolBar("CyberBrowser Command Bar")
            tb.setMovable(False)
            tb.setIconSize(QSize(16, 16))
            self.addToolBar(tb)

            for txt, tip, fn in (
                ("â—„", "Back", lambda: self.current_view() and self.current_view().back()),
                ("â–º", "Forward", lambda: self.current_view() and self.current_view().forward()),
                ("â†»", "Reload", lambda: self.current_view() and self.current_view().reload()),
            ):
                b = QPushButton(txt)
                b.setToolTip(tip)
                b.clicked.connect(fn)
                tb.addWidget(b)

            self.sec_badge = QLabel("LOCAL HUD")
            self.sec_badge.setObjectName("secBadge")
            tb.addWidget(self.sec_badge)

            self.url_bar = QLineEdit()
            self.url_bar.setObjectName("urlBar")
            self.url_bar.setPlaceholderText("Enter URL or private zero-telemetry search...")
            self.url_bar.returnPressed.connect(self._on_url_entered)
            tb.addWidget(self.url_bar)

            new_tab = QPushButton("+ TAB")
            new_tab.clicked.connect(lambda: self.open_tab(resolve_startpage_url(), "NEW TAB"))
            tb.addWidget(new_tab)

            self.shield_btn = QPushButton("SHIELD: 0")
            self.shield_btn.setCheckable(True)
            self.shield_btn.setChecked(True)
            self.shield_btn.setToolTip("Multi-Layer Ad, Tracker & Fingerprinting Request Blocker")
            self.shield_btn.clicked.connect(self._toggle_shield)
            tb.addWidget(self.shield_btn)

            self.ua_combo = QComboBox()
            self.ua_combo.addItems(["UA: CYBER", "UA: STEALTH", "UA: HARDENED", "UA: MOBILE"])
            self.ua_combo.currentTextChanged.connect(self._on_ua_changed)
            tb.addWidget(self.ua_combo)

            upd_btn = QPushButton("â†» UPDATE")
            upd_btn.setObjectName("updateBtn")
            upd_btn.setToolTip("Pull latest CyberBrowser & TerminalDeck-WebUI updates from GitHub")
            upd_btn.clicked.connect(self._trigger_update)
            tb.addWidget(upd_btn)

            for seq, fn in (
                ("Ctrl+T", lambda: self.open_tab(resolve_startpage_url(), "NEW TAB")),
                ("Ctrl+W", lambda: self._close_tab(self.tabs.currentIndex())),
                ("Ctrl+L", lambda: (self.url_bar.setFocus(), self.url_bar.selectAll())),
                ("Ctrl+R", lambda: self.current_view() and self.current_view().reload()),
            ):
                act = QAction(self)
                act.setShortcut(QKeySequence(seq))
                act.triggered.connect(fn)
                self.addAction(act)

        def _build_side_docks(self):
            # 1. SHOW-INFO & Update Inspector Dock
            self.info_dock = QDockWidget("SHOW-INFO // OSINT & GITHUB SYNC", self)
            w_info = QWidget()
            l_info = QVBoxLayout(w_info)
            r1 = QHBoxLayout()
            b_scan = QPushButton("SCAN ACTIVE TAB")
            b_scan.clicked.connect(self._run_show_info)
            b_upd_world = QPushButton("â†» UPDATE WORLD")
            b_upd_world.clicked.connect(self._trigger_world_update)
            r1.addWidget(b_scan)
            r1.addWidget(b_upd_world)
            l_info.addLayout(r1)
            self.info_out = QTextEdit()
            self.info_out.setReadOnly(True)
            self.info_out.setPlainText(
                f"CyberBrowser v{APP_VERSION} // SHOW-INFO Ready.\n"
                f"â€¢ CyberBrowser Repo : {REPO_CYBERBROWSER}\n"
                f"â€¢ World Repo        : {REPO_CYBERWORLD}\n"
                f"â€¢ SHOW-INFO Repo    : {REPO_SHOWINFO}\n"
                "Click 'SCAN ACTIVE TAB' or 'â†» UPDATE' to inspect or sync."
            )
            l_info.addWidget(self.info_out)
            self.info_dock.setWidget(w_info)
            self.addDockWidget(Qt.DockWidgetArea.RightDockWidgetArea, self.info_dock)
            self.info_dock.hide()

            # 2. Local Agentic AI Sidekick Dock
            self.ai_dock = QDockWidget("CYBERBROWSER // LOCAL AGENTIC AI", self)
            w_ai = QWidget()
            l_ai = QVBoxLayout(w_ai)
            self.ai_log = QTextEdit()
            self.ai_log.setReadOnly(True)
            self.ai_log.setPlainText(
                "Local-First Agentic AI Ready (127.0.0.1:11434 Ollama â€” Zero Cloud Leaks).\n"
                "Ask a security, OSINT, or coding question about the active page below."
            )
            l_ai.addWidget(self.ai_log)
            r_ai = QHBoxLayout()
            self.ai_input = QLineEdit()
            self.ai_input.setObjectName("aiInput")
            self.ai_input.setPlaceholderText("Ask local CyberDeck AI...")
            self.ai_input.returnPressed.connect(self._send_ai_prompt)
            b_ask = QPushButton("ASK AI")
            b_ask.clicked.connect(self._send_ai_prompt)
            r_ai.addWidget(self.ai_input, 1)
            r_ai.addWidget(b_ask)
            l_ai.addLayout(r_ai)
            self.ai_dock.setWidget(w_ai)
            self.addDockWidget(Qt.DockWidgetArea.RightDockWidgetArea, self.ai_dock)
            self.ai_dock.hide()

            # 3. WebRadio Built-In Extension Dock (PinoyUnknown/WebRadio-Extension)
            self.radio_dock = QDockWidget("WEBRADIO // CYBERDECK TUNER", self)
            w_rad = QWidget()
            l_rad = QVBoxLayout(w_rad)
            l_rad.addWidget(QLabel(f"WebRadio Extension // {REPO_WEBRADIO}"))
            self.radio_view = QWebEngineView()
            radio_html = """<!doctype html><html><body style="margin:0;padding:12px;background:#030814;color:#dff6ff;font-family:monospace">
            <div style="color:#38ecff;font-weight:700;margin-bottom:8px">â™ª CYBERDECK WEBRADIO TUNER</div>
            <div style="font-size:11px;color:#6aff9c;margin-bottom:10px">Direct Audio Streams (Zero Trackers)</div>
            <button onclick="p('https://ice2.somafm.com/defcon-128-mp3','DEF CON Radio')" style="width:100%;margin:4px 0;padding:6px;background:#091d32;color:#38ecff;border:1px solid #1e5778;cursor:pointer">â–¶ DEF CON Radio (SomaFM)</button>
            <button onclick="p('https://ice2.somafm.com/groovesalad-128-mp3','Groove Salad')" style="width:100%;margin:4px 0;padding:6px;background:#091d32;color:#6aff9c;border:1px solid #1e5778;cursor:pointer">â–¶ Groove Salad Ambient</button>
            <button onclick="p('https://ice2.somafm.com/vaporwaves-128-mp3','Vaporwaves')" style="width:100%;margin:4px 0;padding:6px;background:#091d32;color:#c58aff;border:1px solid #1e5778;cursor:pointer">â–¶ Vaporwaves Synth</button>
            <button onclick="p('https://ice2.somafm.com/dronezone-128-mp3','Drone Zone')" style="width:100%;margin:4px 0;padding:6px;background:#091d32;color:#ffd166;border:1px solid #1e5778;cursor:pointer">â–¶ Drone Zone Deep Space</button>
            <div id="st" style="margin:10px 0 6px;font-size:11px;color:#8ccae0">Select a station above</div>
            <audio id="au" controls style="width:100%"></audio>
            <script>function p(u,n){var a=document.getElementById('au');a.src=u;a.play();document.getElementById('st').textContent='PLAYING: '+n;}</script>
            </body></html>"""
            self.radio_view.setHtml(radio_html)
            l_rad.addWidget(self.radio_view)
            self.radio_dock.setWidget(w_rad)
            self.addDockWidget(Qt.DockWidgetArea.RightDockWidgetArea, self.radio_dock)
            self.radio_dock.hide()

        def current_view(self):
            return self.tabs.currentWidget()

        def open_tab(self, url_str: str, label: str = "Loading...", ghost: bool = False):
            view = QWebEngineView()
            prof = self.ghost_profile if ghost else self.profile
            page = QWebEnginePage(prof, view)
            view.setPage(page)

            s = view.settings()
            s.setAttribute(QWebEngineSettings.WebAttribute.JavascriptEnabled, True)
            s.setAttribute(QWebEngineSettings.WebAttribute.WebGLEnabled, True)
            s.setAttribute(QWebEngineSettings.WebAttribute.Accelerated2dCanvasEnabled, True)
            s.setAttribute(QWebEngineSettings.WebAttribute.LocalStorageEnabled, not ghost)
            s.setAttribute(QWebEngineSettings.WebAttribute.FullScreenSupportEnabled, True)
            s.setAttribute(QWebEngineSettings.WebAttribute.WebRTCPublicInterfacesOnly, True)

            idx = self.tabs.addTab(view, ("â—ˆ " + label) if ghost else label)
            self.tabs.setCurrentIndex(idx)

            view.urlChanged.connect(lambda qurl, v=view: self._on_view_url_changed(v, qurl))
            view.titleChanged.connect(lambda t, v=view, g=ghost: self._on_title_changed(v, t, g))
            view.loadProgress.connect(
                lambda prog: self.status.showMessage(
                    f"LOADING {prog}%..." if prog < 100 else f"CYBERBROWSER v{APP_VERSION} READY // SHIELD BLOCKED: {self.shield.blocked_count}"
                )
            )
            view.setUrl(QUrl(url_str))
            return view

        def _close_tab(self, index: int):
            if self.tabs.count() <= 1:
                self.navigate_current(resolve_startpage_url())
                return
            w = self.tabs.widget(index)
            self.tabs.removeTab(index)
            if w:
                w.deleteLater()

        def _sync_current_tab(self, _idx: int):
            v = self.current_view()
            if v:
                self._update_url_and_badge(v.url())

        def _on_view_url_changed(self, view, qurl: QUrl):
            if view == self.current_view():
                self._update_url_and_badge(qurl)

        def _on_title_changed(self, view, title: str, ghost: bool):
            idx = self.tabs.indexOf(view)
            if idx >= 0:
                short = (title or APP_NAME)[:22]
                self.tabs.setTabText(idx, f"â—ˆ {short}" if ghost else short)

        def _update_url_and_badge(self, qurl: QUrl):
            u = qurl.toString()
            self.url_bar.setText(u)
            sc = qurl.scheme().lower()
            host = qurl.host().lower()
            if sc == "https":
                self.sec_badge.setText("TLS VERIFIED")
                self.sec_badge.setStyleSheet("background:#073324;color:#6aff9c;border:1px solid #2ef2a4;")
            elif sc == "file" or host in ("127.0.0.1", "localhost"):
                self.sec_badge.setText("LOCAL HUD")
                self.sec_badge.setStyleSheet("background:#08263a;color:#38ecff;border:1px solid #38ecff;")
            else:
                self.sec_badge.setText("HTTP WARN")
                self.sec_badge.setStyleSheet("background:#3b1f08;color:#ffb86c;border:1px solid #ff9f43;")

        def _on_url_entered(self):
            raw = self.url_bar.text().strip()
            if not raw:
                return
            if " " in raw or ("." not in raw and not raw.startswith(("http://", "https://", "file://", "localhost"))):
                target = "https://www.bing.com/search?q=" + urllib.parse.quote_plus(raw)
            elif "://" not in raw:
                target = ("http://" if raw.startswith(("127.0.0.1", "localhost")) else "https://") + raw
            else:
                target = raw
            self.navigate_current(target)

        def navigate_current(self, url_str: str):
            v = self.current_view()
            if v:
                v.setUrl(QUrl(url_str))

        def _toggle_shield(self):
            self.shield.enabled = self.shield_btn.isChecked()
            self.shield_btn.setText(f"SHIELD: {self.shield.blocked_count}" if self.shield.enabled else "SHIELD: OFF")

        def _on_tracker_blocked(self, count: int, host: str):
            if self.shield.enabled:
                self.shield_btn.setText(f"SHIELD: {count}")
            self.status.showMessage(f"[SHIELD] Blocked tracker: {host} (Total: {count})")

        def _on_ua_changed(self, text: str):
            key = text.replace("UA:", "").strip()
            if key in UA_PROFILES:
                self.active_ua_key = key
                self.profile.setHttpUserAgent(UA_PROFILES[key])
                self.status.showMessage(f"User-Agent Cloak -> {key}: {UA_PROFILES[key]}")

        def _toggle_info_dock(self):
            if self.info_dock.isVisible():
                self.info_dock.hide()
            else:
                self.info_dock.show()
                self._run_show_info()

        def _toggle_ai_dock(self):
            self.ai_dock.setVisible(not self.ai_dock.isVisible())

        def _toggle_radio_dock(self):
            self.radio_dock.setVisible(not self.radio_dock.isVisible())

        def _run_show_info(self):
            v = self.current_view()
            if not v:
                return
            url = v.url().toString()
            ua = UA_PROFILES.get(self.active_ua_key, UA_PROFILES["CYBER"])
            self.info_out.setPlainText(f"[SHOW-INFO] Inspecting {url} ...")

            def worker():
                res = show_info_inspect(url, ua)
                res["shield_blocked_session"] = self.shield.blocked_count
                res["recent_blocked_trackers"] = self.shield.blocked_hosts[-12:]
                self.signals.text_ready.emit(json.dumps(res, indent=2))

            threading.Thread(target=worker, daemon=True).start()

        def _trigger_update(self):
            self.info_dock.show()
            self.info_out.setPlainText("[UPDATE] Pulling latest CyberBrowser & TerminalDeck-WebUI from GitHub...")
            threading.Thread(target=lambda: self.signals.text_ready.emit(run_github_self_update()), daemon=True).start()

        def _trigger_world_update(self):
            self.info_dock.show()
            self.info_out.setPlainText(f"[UPDATE WORLD] Pulling latest CyberWorld from {REPO_CYBERWORLD} ...")

            def worker():
                helper = Path("/usr/local/bin/cyberdeck-update")
                if helper.exists():
                    proc = subprocess.run([str(helper), "world"], capture_output=True, text=True, timeout=120)
                    out = (proc.stdout + "\n" + proc.stderr).strip()
                    self.signals.text_ready.emit(out or f"Exit {proc.returncode}")
                else:
                    self.signals.text_ready.emit(
                        f"[INFO] Run 'cyberdeck-update world' inside CyberDeckOS to pull latest updates from {REPO_CYBERWORLD}"
                    )

            threading.Thread(target=worker, daemon=True).start()

        def _send_ai_prompt(self):
            prompt = self.ai_input.text().strip()
            if not prompt:
                return
            self.ai_input.clear()
            v = self.current_view()
            url = v.url().toString() if v else ""
            self.ai_log.append(f"\n[YOU] {prompt}\n[AI] Thinking locally...")
            threading.Thread(
                target=lambda: self.signals.ai_ready.emit(query_local_ollama(prompt, url)),
                daemon=True,
            ).start()

        def _set_inspector_text(self, text: str):
            self.info_out.setPlainText(text)

        def _append_ai_text(self, text: str):
            self.ai_log.append(f"[CYBERDECK AI]\n{text}\n")

        def _handle_download(self, dl: QWebEngineDownloadRequest):
            dl_dir = Path.home() / "Downloads"
            dl_dir.mkdir(parents=True, exist_ok=True)
            fname = dl.downloadFileName() or "cyberbrowser-download.bin"
            dl.setDownloadDirectory(str(dl_dir))
            dl.setDownloadFileName(fname)
            dl.accept()
            self.status.showMessage(f"[DOWNLOADING] {fname} -> {dl_dir}")

    app = QApplication(sys.argv)
    app.setApplicationName(APP_NAME)
    app.setApplicationVersion(APP_VERSION)
    app.setDesktopFileName("01-cyberbrowser")
    app.setStyleSheet(HUD_QSS)
    win = CyberBrowserV2(initial_urls)
    app.setWindowIcon(win._app_icon)
    win.show()
    return app.exec()


if __name__ == "__main__":
    urls = [arg for arg in sys.argv[1:] if not arg.startswith("--")]
    if "--version" in sys.argv:
        print(f"{APP_NAME} v{APP_VERSION} (CyberDeckOS PROFESSIONAL â€” Tactical Privacy & Agentic AI Browser)")
        sys.exit(0)
    sys.exit(run_browser(urls))

