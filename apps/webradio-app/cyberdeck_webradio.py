#!/usr/bin/env python3
"""
=============================================================================
CyberDeckOS — Standalone International WebRadio Stream HUD App v2.2.0
Powered by PinoyUnknown / SpoofingBrowser WebRadio-Extension (250 Countries!)
Features:
  • Completely separated standalone Desktop & Utilities app (NOT inside CyberBrowser)
  • Holographic Sci-Fi HUD with Lower-Third Collapsible/Expandable Bar + Full Tuner
  • Direct live streaming via bundled /opt/cyberdeck/extensions/webradio/player.html
  • Draggable anywhere + Lower-Third Bottom Dock + Always-On-Top Toggle
=============================================================================
"""

import os
import sys
from pathlib import Path

if sys.platform.startswith("linux") and not os.environ.get("QT_QPA_PLATFORM"):
    if os.environ.get("DISPLAY"):
        os.environ["QT_QPA_PLATFORM"] = "xcb"


def resolve_extension_html() -> Path | None:
    here = Path(__file__).resolve().parent
    candidates = [
        Path("/opt/cyberdeck/extensions/webradio/player.html"),
        here.parent / "webradio-extension" / "player.html",
        here.parent.parent / "apps" / "webradio-extension" / "player.html",
    ]
    for p in candidates:
        if p.exists():
            return p
    return None


def run_app() -> int:
    from PyQt6.QtCore import Qt, QUrl
    from PyQt6.QtGui import QIcon, QPixmap
    from PyQt6.QtWebEngineCore import QWebEngineSettings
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
      <rect width="64" height="64" rx="12" fill="#040d1a"/>
      <circle cx="32" cy="34" r="18" fill="none" stroke="#38ecff" stroke-width="2.4"/>
      <circle cx="32" cy="34" r="10" fill="none" stroke="#6aff9c" stroke-width="2"/>
      <circle cx="32" cy="34" r="4" fill="#6aff9c"/>
      <path d="M18 14 L32 22 L46 14" fill="none" stroke="#38ecff" stroke-width="2.4" stroke-linecap="round"/>
    </svg>"""

    class HolographicWebRadioApp(QWidget):
        COMPACT_W, COMPACT_H = 540, 152
        FULL_W, FULL_H = 540, 620

        def __init__(self):
            super().__init__()
            self._drag = None
            self._compact = False
            self._pinned_top = False

            self.setWindowTitle("CyberDeckOS // International WebRadio Stream (250 Countries)")
            pm = QPixmap()
            pm.loadFromData(ICON_SVG, "SVG")
            self.setWindowIcon(QIcon(pm))
            self.setAttribute(Qt.WidgetAttribute.WA_TranslucentBackground, True)
            self.setWindowFlags(Qt.WindowType.FramelessWindowHint | Qt.WindowType.Window)
            self.resize(self.FULL_W, self.FULL_H)

            outer = QVBoxLayout(self)
            outer.setContentsMargins(5, 5, 5, 5)

            frame = QFrame()
            frame.setObjectName("holoRadio")
            frame.setStyleSheet("""
                QFrame#holoRadio {
                    background: rgba(4, 11, 22, 240);
                    border: 1.5px solid rgba(56, 236, 255, 220);
                    border-radius: 10px;
                }
                QLabel { color: #38ecff; font-family: 'JetBrains Mono', monospace; font-size: 10px; font-weight: 800; }
                QPushButton {
                    background: rgba(8, 26, 46, 210);
                    color: #8ceeff;
                    border: 1px solid rgba(56, 236, 255, 160);
                    border-radius: 4px;
                    font-family: 'JetBrains Mono', monospace;
                    font-size: 9px;
                    font-weight: 700;
                    padding: 2px 7px;
                }
                QPushButton:hover { color: #ffffff; border-color: #6aff9c; background: rgba(14, 48, 76, 240); }
                QPushButton:checked { color: #6aff9c; border-color: #2ef2a4; background: rgba(6, 46, 36, 230); }
            """)
            vl = QVBoxLayout(frame)
            vl.setContentsMargins(8, 6, 8, 8)
            vl.setSpacing(6)

            hdr = QHBoxLayout()
            hdr.setSpacing(5)
            lbl = QLabel("◈ INTL WEBRADIO STREAM // 250 COUNTRIES HUD")
            hdr.addWidget(lbl, 1)

            self.mode_btn = QPushButton("▾ LOWER-THIRD")
            self.mode_btn.setToolTip("Toggle Compact Lower-Third Bar / Full 250-Country Tuner")
            self.mode_btn.clicked.connect(self._toggle_compact)

            self.pin_btn = QPushButton("PIN")
            self.pin_btn.setCheckable(True)
            self.pin_btn.setToolTip("Keep Holographic WebRadio Always On Top")
            self.pin_btn.clicked.connect(self._toggle_pin)

            dock_btn = QPushButton("↙ DOCK")
            dock_btn.setToolTip("Dock to Lower-Third Bottom-Left")
            dock_btn.clicked.connect(self.dock_lower_third)

            min_btn = QPushButton("—")
            min_btn.setFixedWidth(24)
            min_btn.clicked.connect(self.showMinimized)

            cls_btn = QPushButton("✕")
            cls_btn.setFixedWidth(24)
            cls_btn.setStyleSheet("color:#ff6b8b;border-color:#ff4d6d;")
            cls_btn.clicked.connect(self.close)

            for b in (self.mode_btn, self.pin_btn, dock_btn, min_btn, cls_btn):
                hdr.addWidget(b)
            vl.addLayout(hdr)

            self.web = QWebEngineView()
            s = self.web.settings()
            s.setAttribute(QWebEngineSettings.WebAttribute.JavascriptEnabled, True)
            s.setAttribute(QWebEngineSettings.WebAttribute.LocalStorageEnabled, True)
            s.setAttribute(QWebEngineSettings.WebAttribute.LocalContentCanAccessRemoteUrls, True)
            s.setAttribute(QWebEngineSettings.WebAttribute.LocalContentCanAccessFileUrls, True)
            s.setAttribute(QWebEngineSettings.WebAttribute.PlaybackRequiresUserGesture, False)

            ext_html = resolve_extension_html()
            if ext_html:
                q = QUrl.fromLocalFile(str(ext_html))
                q.setQuery("mode=sidepanel")
                self.web.setUrl(q)
            else:
                self.web.setUrl(QUrl("https://spoofingbrowser.vercel.app/advance-tracker"))

            vl.addWidget(self.web, 1)
            outer.addWidget(frame)

        def _toggle_compact(self):
            self._compact = not self._compact
            old_bottom = self.y() + self.height()
            w, h = (self.COMPACT_W, self.COMPACT_H) if self._compact else (self.FULL_W, self.FULL_H)
            self.resize(w, h)
            scr = QApplication.primaryScreen()
            if scr:
                g = scr.availableGeometry()
                ny = max(g.top() + 8, min(old_bottom - h, g.bottom() - h - 12))
                self.move(self.x(), ny)
            self.mode_btn.setText("▴ FULL TUNER" if self._compact else "▾ LOWER-THIRD")

        def _toggle_pin(self):
            self._pinned_top = self.pin_btn.isChecked()
            flags = Qt.WindowType.FramelessWindowHint | Qt.WindowType.Window
            if self._pinned_top:
                flags |= Qt.WindowType.WindowStaysOnTopHint
            pos = self.pos()
            self.setWindowFlags(flags)
            self.move(pos)
            self.show()

        def dock_lower_third(self):
            scr = QApplication.primaryScreen()
            if not scr:
                return
            g = scr.availableGeometry()
            self.move(g.left() + 14, g.bottom() - self.height() - 14)

        def mousePressEvent(self, e):
            if e.button() == Qt.MouseButton.LeftButton:
                self._drag = e.globalPosition().toPoint() - self.frameGeometry().topLeft()

        def mouseMoveEvent(self, e):
            if self._drag is not None:
                self.move(e.globalPosition().toPoint() - self._drag)

        def mouseReleaseEvent(self, _e):
            self._drag = None

    app = QApplication(sys.argv)
    app.setApplicationName("cyberdeck-webradio")
    app.setDesktopFileName("cyberdeck-webradio")
    win = HolographicWebRadioApp()
    if "--lower-third" in sys.argv:
        win._toggle_compact()
    win.dock_lower_third()
    win.show()
    return app.exec()


if __name__ == "__main__":
    sys.exit(run_app())
