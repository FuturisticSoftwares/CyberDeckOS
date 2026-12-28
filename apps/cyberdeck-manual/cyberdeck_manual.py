#!/usr/bin/env python3
"""
=============================================================================
CyberDeckOS PROFESSIONAL v2.5.0 — 31 CyberDeckOS Complete Operator Field Manual
File : /opt/cyberdeck/cyberdeck-manual/cyberdeck_manual.py
CLI  : cyberdeck-manual [--cli]  |  cyberdeck manual
Desc : Interactive Holographic Tabbed Documentation Reader & 1-Click Launchpad
       for Anonymity, WireGuard/CloudWARP, ProxyChains-NG, CyberShield Anti-DDoS,
       CyberTrace OSINT, CyberSentry Tracker & CyberUnmask Attribution Lab.
=============================================================================
"""

import os
import re
import subprocess
import sys
from pathlib import Path

APP_VERSION = "2.5.0"
GUIDE_CANDIDATES = (
    Path("/etc/cyberdeckos/CYBERDECKOS-COMPLETE-GUIDE.md"),
    Path("/opt/cyberdeck/cyberdeck-manual/CYBERDECKOS-COMPLETE-GUIDE.md"),
    Path(__file__).resolve().parent / "CYBERDECKOS-COMPLETE-GUIDE.md",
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


def load_guide_text() -> str:
    for p in GUIDE_CANDIDATES:
        if p.is_file():
            return p.read_text(encoding="utf-8", errors="ignore")
    return "# CyberDeckOS Field Manual\nGuide file missing — run `cyberdeck --update` to sync."


def split_sections(md_text: str) -> list[tuple[str, str]]:
    parts = re.split(r"(?m)^(?=## SECTION )", md_text)
    out = []
    if parts:
        out.append(("00 // Overview", parts[0].strip()))
    for sec in parts[1:]:
        first = sec.splitlines()[0].replace("## ", "").strip()
        short = first.replace("SECTION ", "").split("—")
        tab_lbl = f"{short[0].strip()} // {short[1].strip()[:18]}" if len(short) > 1 else first[:24]
        out.append((tab_lbl, sec.strip()))
    return out


def run_gui() -> int:
    from PyQt6.QtGui import QIcon
    from PyQt6.QtWidgets import (
        QApplication, QHBoxLayout, QLabel, QLineEdit, QMainWindow,
        QPushButton, QTabWidget, QTextBrowser, QVBoxLayout, QWidget,
    )

    pal = load_live_theme()
    md_full = load_guide_text()
    sections = split_sections(md_full)

    class FieldManualWin(QMainWindow):
        def __init__(self):
            super().__init__()
            self.setWindowTitle(f"31 CyberDeckOS Complete Operator Field Manual v{APP_VERSION}")
            self.resize(1100, 740)

            cw = QWidget()
            self.setCentralWidget(cw)
            root = QVBoxLayout(cw)
            root.setContentsMargins(12, 10, 12, 10)
            root.setSpacing(8)

            hdr = QLabel("◈ 31 CYBERDECKOS PROFESSIONAL v2.5.0 // COMPLETE OPERATOR FIELD MANUAL & SECURITY PLAYBOOK")
            hdr.setStyleSheet(f"color:{pal['primary']};font-weight:900;font-size:13px;")
            root.addWidget(hdr)

            # Quick-Launch Bar for Core Security & Forensic Suites
            bar = QHBoxLayout()
            for lbl, cmd in (
                ("🛡 Anonymous Mode", ["/usr/local/bin/cyber-anonymous-gui"]),
                ("⚡ VPN / WireGuard", ["/usr/local/bin/cyberdeck-vpn-gui"]),
                ("⛓ ProxyChains", ["/usr/local/bin/cyberdeck-proxychains", "gui"]),
                ("🔥 CyberShield Anti-DDoS", ["/usr/local/bin/cyberdeck-antiddos", "gui"]),
                ("🔍 CyberTrace OSINT", ["/usr/local/bin/cyberdeck-trace", "--gui"]),
                ("🎯 CyberSentry", ["/usr/local/bin/cyberdeck-sentry", "--gui"]),
                ("🧩 CyberUnmask", ["/usr/local/bin/cyberdeck-unmask", "gui"]),
            ):
                b = QPushButton(lbl)
                b.clicked.connect(lambda _c=False, c=cmd: self._launch(c))
                bar.addWidget(b)
            root.addLayout(bar)

            # Instant Search Filter across all sections
            srow = QHBoxLayout()
            self.search_in = QLineEdit()
            self.search_in.setPlaceholderText("Search guide (e.g. wireguard, proxychains, anti-ddos, cloudwarp, ptr, vpn-drop, wipe)...")
            self.search_in.textChanged.connect(self._filter)
            srow.addWidget(QLabel("Filter:"))
            srow.addWidget(self.search_in, 1)
            root.addLayout(srow)

            self.tabs = QTabWidget()
            self.browsers = []
            for title, body in sections:
                tb = QTextBrowser()
                tb.setOpenExternalLinks(True)
                tb.setMarkdown(body)
                self.tabs.addTab(tb, title)
                self.browsers.append((title, body, tb))

            tb_all = QTextBrowser()
            tb_all.setOpenExternalLinks(True)
            tb_all.setMarkdown(md_full)
            self.tabs.addTab(tb_all, "Full Manual")
            self.full_browser = tb_all

            root.addWidget(self.tabs, 1)
            self.setStyleSheet(f"""
                QMainWindow, QWidget {{ background: {pal['bg']}; color: {pal['font']}; font-family: 'JetBrains Mono', monospace; font-size: 11px; }}
                QLineEdit, QTextBrowser {{ background: {pal['bg2']}; color: {pal['font']}; border: 1px solid {pal['dim']}; border-radius: 6px; padding: 8px; }}
                QPushButton {{ background: {pal['title_bg']}; color: {pal['primary']}; border: 1px solid {pal['primary']}; border-radius: 5px; padding: 5px 9px; font-weight: 700; font-size: 10px; }}
                QPushButton:hover {{ background: {pal['dim']}; color: #ffffff; }}
                QTabWidget::pane {{ border: 1px solid {pal['dim']}; }}
                QTabBar::tab {{ background: {pal['bg2']}; color: {pal['muted']}; padding: 6px 10px; border: 1px solid {pal['dim']}; font-size: 10px; }}
                QTabBar::tab:selected {{ background: {pal['title_bg']}; color: {pal['secondary']}; border-bottom: 2px solid {pal['secondary']}; font-weight: 800; }}
            """)

        def _launch(self, cmd: list[str]):
            if os.path.exists(cmd[0]):
                subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)

        def _filter(self, q: str):
            q = q.strip().lower()
            if not q:
                self.full_browser.setMarkdown(md_full)
                return
            hits = [ln for ln in md_full.splitlines() if q in ln.lower() or ln.startswith("#")]
            self.full_browser.setMarkdown("\n".join(hits) if hits else f"No matches for `{q}`.")
            self.tabs.setCurrentWidget(self.full_browser)

    app = QApplication(sys.argv)
    app.setApplicationName("cyberdeck-manual")
    app.setDesktopFileName("cyberdeck-manual")
    for _ic in ("/usr/share/pixmaps/cyberdeckos-logo.png", "/usr/share/pixmaps/cyberdeckos-logo.svg"):
        if os.path.isfile(_ic):
            app.setWindowIcon(QIcon(_ic))
            break
    win = FieldManualWin()
    if not app.windowIcon().isNull():
        win.setWindowIcon(app.windowIcon())
    win.show()
    return app.exec()


def main() -> int:
    if "--cli" in sys.argv or not (os.environ.get("DISPLAY") or os.environ.get("WAYLAND_DISPLAY")):
        print(load_guide_text())
        return 0
    return run_gui()


if __name__ == "__main__":
    sys.exit(main())
