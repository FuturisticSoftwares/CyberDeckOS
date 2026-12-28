#!/usr/bin/env python3
"""
=============================================================================
CyberDeckOS — Separated SpoofingBrowser Holographic Tools Suite v2.2.0
Dedicated Holographic Sci-Fi Applications for EVERY SpoofingBrowser Module:
  • --tool shield     : SpoofingBrowser Privacy & Fingerprint Shield Inspector
  • --tool tracker    : SpoofingBrowser Advance Tracker (OMNI Sentinel Atlas)
  • --tool cctv       : SpoofingBrowser Live Public CCTV Grid
  • --tool commander  : SpoofingBrowser Server Commander
  • --tool messaging  : SpoofingBrowser Free Messaging Hub
  • --tool suite      : Full Holographic SpoofingBrowser Tools Deck
=============================================================================
"""

import json
import os
import sys
from pathlib import Path

if sys.platform.startswith("linux") and not os.environ.get("QT_QPA_PLATFORM"):
    if os.environ.get("DISPLAY"):
        os.environ["QT_QPA_PLATFORM"] = "xcb"

TOOLS = {
    "shield": {
        "title": "SpoofingBrowser // Privacy & Fingerprint Shield",
        "url": "https://spoofingbrowser.vercel.app/",
        "accent": "#38ecff",
    },
    "tracker": {
        "title": "SpoofingBrowser // Advance Tracker (OMNI Sentinel)",
        "url": "https://spoofingbrowser.vercel.app/advance-tracker/",
        "accent": "#6aff9c",
    },
    "cctv": {
        "title": "SpoofingBrowser // Live Public CCTV Monitor",
        "url": "https://spoofingbrowser.vercel.app/live-cctv/",
        "accent": "#ff4d79",
    },
    "commander": {
        "title": "SpoofingBrowser // Server Commander",
        "url": "https://spoofingbrowser.vercel.app/server-commander.html",
        "accent": "#c084fc",
    },
    "messaging": {
        "title": "SpoofingBrowser // Free Messaging Hub",
        "url": "https://spoofingbrowser.vercel.app/free-messaging/",
        "accent": "#fbbf24",
    },
}


def read_anon_banner() -> str:
    p = Path("/run/cyber-anonymous/state.json")
    try:
        if p.exists():
            d = json.loads(p.read_text(encoding="utf-8"))
            if d.get("active"):
                return f"ANON:ACTIVE | EXIT {d.get('ipv4','TOR')} | ID:{d.get('persona','GHOST')}"
    except Exception:
        pass
    return "ANON:STANDBY | DNT+GPC SHIELD ON"


def run_tool(tool_key: str) -> int:
    from PyQt6.QtCore import Qt, QTimer, QUrl
    from PyQt6.QtGui import QIcon, QPixmap
    from PyQt6.QtWebEngineCore import QWebEngineProfile, QWebEngineSettings, QWebEngineUrlRequestInterceptor
    from PyQt6.QtWebEngineWidgets import QWebEngineView
    from PyQt6.QtWidgets import (
        QApplication,
        QFrame,
        QHBoxLayout,
        QLabel,
        QPushButton,
        QVBoxLayout,
        QWidget,
    )

    ICON_SVG = b"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">
      <rect width="64" height="64" rx="12" fill="#050b18"/>
      <polygon points="32,8 54,18 50,44 32,56 14,44 10,18" fill="none" stroke="#38ecff" stroke-width="2.6"/>
      <circle cx="32" cy="31" r="10" fill="none" stroke="#c084fc" stroke-width="2.2"/>
      <circle cx="32" cy="31" r="4" fill="#6aff9c"/>
    </svg>"""

    class PrivacyHeaderGuard(QWebEngineUrlRequestInterceptor):
        def interceptRequest(self, info):
            info.setHttpHeader(b"DNT", b"1")
            info.setHttpHeader(b"Sec-GPC", b"1")

    class SpoofingToolWindow(QWidget):
        def __init__(self, initial_key: str):
            super().__init__()
            self._drag = None
            self.active_key = initial_key if initial_key in TOOLS else "shield"
            spec = TOOLS[self.active_key]

            self.setWindowTitle(spec["title"])
            pm = QPixmap()
            pm.loadFromData(ICON_SVG, "SVG")
            self.setWindowIcon(QIcon(pm))
            self.setAttribute(Qt.WidgetAttribute.WA_TranslucentBackground, True)
            self.setWindowFlags(Qt.WindowType.FramelessWindowHint | Qt.WindowType.Window)
            self.resize(1260, 790)

            outer = QVBoxLayout(self)
            outer.setContentsMargins(6, 6, 6, 6)

            self.frame = QFrame()
            self.frame.setObjectName("holoSpoof")
            self.frame.setStyleSheet(f"""
                QFrame#holoSpoof {{
                    background: rgba(4, 10, 22, 242);
                    border: 1.5px solid {spec['accent']};
                    border-radius: 10px;
                }}
                QLabel {{ color: #dff6ff; font-family: 'JetBrains Mono', monospace; font-size: 10px; font-weight: 700; }}
                QPushButton {{
                    background: rgba(8, 24, 44, 215);
                    color: #8eeeff;
                    border: 1px solid rgba(56, 236, 255, 145);
                    border-radius: 4px;
                    font-family: 'JetBrains Mono', monospace;
                    font-size: 9.5px;
                    font-weight: 700;
                    padding: 4px 9px;
                }}
                QPushButton:hover {{ color: #ffffff; border-color: #6aff9c; background: rgba(14, 46, 74, 240); }}
                QPushButton[active="true"] {{
                    color: #6aff9c; border-color: #2ef2a4; background: rgba(6, 48, 36, 235);
                }}
            """)
            vl = QVBoxLayout(self.frame)
            vl.setContentsMargins(10, 7, 10, 9)
            vl.setSpacing(7)

            hdr = QHBoxLayout()
            hdr.setSpacing(6)
            self.title_lbl = QLabel(f"◈ {spec['title'].upper()}")
            self.title_lbl.setStyleSheet(f"color:{spec['accent']};font-size:10.5px;font-weight:800;")
            hdr.addWidget(self.title_lbl, 1)

            self.anon_lbl = QLabel(read_anon_banner())
            self.anon_lbl.setStyleSheet("color:#6aff9c;font-size:9px;padding:2px 7px;border:1px solid rgba(46,242,164,110);border-radius:4px;")
            hdr.addWidget(self.anon_lbl)

            self.nav_btns = {}
            for k, lbl in (
                ("shield", "SHIELD"),
                ("tracker", "TRACKER"),
                ("cctv", "CCTV"),
                ("commander", "COMMANDER"),
                ("messaging", "MSG"),
            ):
                b = QPushButton(lbl)
                b.clicked.connect(lambda _c=False, key=k: self.load_tool(key))
                hdr.addWidget(b)
                self.nav_btns[k] = b

            btn_rel = QPushButton("↻")
            btn_rel.setFixedWidth(28)
            btn_rel.clicked.connect(lambda: self.web.reload())
            btn_max = QPushButton("□")
            btn_max.setFixedWidth(28)
            btn_max.clicked.connect(self._toggle_max)
            btn_cls = QPushButton("✕")
            btn_cls.setFixedWidth(28)
            btn_cls.setStyleSheet("color:#ff6b8b;border-color:#ff4d6d;")
            btn_cls.clicked.connect(self.close)
            for b in (btn_rel, btn_max, btn_cls):
                hdr.addWidget(b)
            vl.addLayout(hdr)

            self.profile = QWebEngineProfile("SpoofingBrowserTools_v2", self)
            self.guard = PrivacyHeaderGuard()
            self.profile.setUrlRequestInterceptor(self.guard)

            self.web = QWebEngineView()
            from PyQt6.QtWebEngineCore import QWebEnginePage
            self.web.setPage(QWebEnginePage(self.profile, self.web))
            s = self.web.settings()
            s.setAttribute(QWebEngineSettings.WebAttribute.JavascriptEnabled, True)
            s.setAttribute(QWebEngineSettings.WebAttribute.WebGLEnabled, True)
            s.setAttribute(QWebEngineSettings.WebAttribute.LocalStorageEnabled, True)
            s.setAttribute(QWebEngineSettings.WebAttribute.WebRTCPublicInterfacesOnly, True)
            s.setAttribute(QWebEngineSettings.WebAttribute.FullScreenSupportEnabled, True)
            vl.addWidget(self.web, 1)

            outer.addWidget(self.frame)

            self.t_anon = QTimer(self)
            self.t_anon.timeout.connect(lambda: self.anon_lbl.setText(read_anon_banner()))
            self.t_anon.start(3000)

            self.load_tool(self.active_key)

        def load_tool(self, key: str):
            spec = TOOLS.get(key, TOOLS["shield"])
            self.active_key = key
            self.setWindowTitle(spec["title"])
            self.title_lbl.setText(f"◈ {spec['title'].upper()}")
            self.title_lbl.setStyleSheet(f"color:{spec['accent']};font-size:10.5px;font-weight:800;")
            for k, b in self.nav_btns.items():
                b.setProperty("active", "true" if k == key else "false")
                b.style().unpolish(b)
                b.style().polish(b)
            self.web.setUrl(QUrl(spec["url"]))

        def _toggle_max(self):
            if self.isMaximized():
                self.showNormal()
            else:
                self.showMaximized()

        def mousePressEvent(self, e):
            if e.button() == Qt.MouseButton.LeftButton and not self.isMaximized():
                self._drag = e.globalPosition().toPoint() - self.frameGeometry().topLeft()

        def mouseMoveEvent(self, e):
            if self._drag is not None and not self.isMaximized():
                self.move(e.globalPosition().toPoint() - self._drag)

        def mouseReleaseEvent(self, _e):
            self._drag = None

    app = QApplication(sys.argv)
    app.setApplicationName("spoofingbrowser-tools")
    app.setDesktopFileName("spoofingbrowser-tools")
    from PyQt6.QtGui import QIcon
    for _ic in ("/usr/share/pixmaps/cyberdeckos-logo.png", "/usr/share/pixmaps/cyberdeckos-logo.svg"):
        if os.path.isfile(_ic):
            app.setWindowIcon(QIcon(_ic))
            break
    win = SpoofingToolWindow(tool_key)
    if not app.windowIcon().isNull():
        win.setWindowIcon(app.windowIcon())
    win.show()
    return app.exec()


if __name__ == "__main__":
    chosen = "shield"
    if "--tool" in sys.argv:
        idx = sys.argv.index("--tool")
        if idx + 1 < len(sys.argv):
            chosen = sys.argv[idx + 1].strip().lower()
    sys.exit(run_tool(chosen))
