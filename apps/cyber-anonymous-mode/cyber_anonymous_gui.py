#!/usr/bin/env python3
"""
=============================================================================
CYBER // ANONYMOUS MODE v2.2.0 — Holographic Sci-Fi Privacy Control Center
Full System Tor IPv4 Proxy, IPv6 Zero-Leak Shield, DNS Lock & Fingerprint UI
=============================================================================
"""

import json
import math
import os
import subprocess
import sys
import threading
from pathlib import Path

if sys.platform.startswith("linux") and not os.environ.get("QT_QPA_PLATFORM"):
    if os.environ.get("DISPLAY"):
        os.environ["QT_QPA_PLATFORM"] = "xcb"

STATE_FILE = Path("/run/cyber-anonymous/state.json")
CLI_BIN = Path("/usr/local/bin/cyber-anonymous")


def read_state() -> dict:
    try:
        if STATE_FILE.exists():
            return json.loads(STATE_FILE.read_text(encoding="utf-8"))
    except Exception:
        pass
    return {
        "active": False,
        "mode": "STANDBY // DIRECT NETWORK",
        "tor_service": "checking",
        "is_tor": False,
        "ipv4": "Click [4] AUDIT or [1] ENGAGE",
        "ipv6": "DIRECT / READY",
        "country": "LOCAL",
        "isp": "DIRECT",
        "dns_shield": "SYSTEM DNS",
        "webrtc_shield": "STANDARD",
        "hostname": os.uname().nodename if hasattr(os, "uname") else "cyberdeckos",
        "persona": "DIRECT-HOST",
        "fingerprint_hash": "NATIVE",
        "mac_shield": "NATIVE NIC",
        "rotations": 0,
    }


def run_gui() -> int:
    from PyQt6.QtCore import QObject, QRectF, Qt, QTimer, pyqtSignal
    from PyQt6.QtGui import QColor, QFont, QPainter, QPen
    from PyQt6.QtWidgets import (
        QApplication,
        QFrame,
        QGridLayout,
        QHBoxLayout,
        QLabel,
        QPushButton,
        QTextEdit,
        QVBoxLayout,
        QWidget,
    )

    class Signals(QObject):
        done = pyqtSignal(str, dict)

    class HoloShieldOrb(QWidget):
        """Animated holographic rotating Tor Onion Shield & Identity Radar."""
        def __init__(self):
            super().__init__()
            self.setFixedSize(134, 134)
            self._angle = 0.0
            self._active = False
            self._busy = False

        def set_mode(self, active: bool, busy: bool = False):
            self._active = active
            self._busy = busy
            self.update()

        def step(self):
            self._angle = (self._angle + (6.0 if self._busy else (2.4 if self._active else 0.8))) % 360.0
            self.update()

        def paintEvent(self, _e):
            p = QPainter(self)
            p.setRenderHint(QPainter.RenderHint.Antialiasing)
            cx, cy = self.width() / 2.0, self.height() / 2.0
            c_main = QColor("#6aff9c" if self._active else ("#d946ef" if self._busy else "#38ecff"))
            c_sec = QColor("#38ecff" if self._active else "#f59e0b")

            # Outer holographic glow halo
            for r, a in ((60, 26), (52, 42), (42, 32)):
                p.setPen(Qt.PenStyle.NoPen)
                g = QColor(c_main)
                g.setAlpha(a)
                p.setBrush(g)
                p.drawEllipse(QRectF(cx - r, cy - r, r * 2, r * 2))

            p.setBrush(Qt.BrushStyle.NoBrush)
            # Rotating segmented outer telemetry ring
            pen1 = QPen(c_main, 2.6, Qt.PenStyle.SolidLine, Qt.PenCapStyle.RoundCap)
            p.setPen(pen1)
            for off in (0, 120, 240):
                p.drawArc(QRectF(cx - 56, cy - 56, 112, 112), int((self._angle + off) * 16), 72 * 16)

            # Counter-rotating inner onion layer ring
            pen2 = QPen(c_sec, 1.8, Qt.PenStyle.SolidLine, Qt.PenCapStyle.RoundCap)
            p.setPen(pen2)
            for off in (45, 225):
                p.drawArc(QRectF(cx - 42, cy - 42, 84, 84), int((-self._angle * 1.4 + off) * 16), 110 * 16)

            # Orbiting circuit node dots
            for i in range(3):
                rad = math.radians(self._angle * 1.5 + i * 120)
                nx = cx + 56 * math.cos(rad)
                ny = cy + 56 * math.sin(rad)
                p.setPen(Qt.PenStyle.NoPen)
                p.setBrush(c_main)
                p.drawEllipse(QRectF(nx - 3, ny - 3, 6, 6))

            # Center holographic badge
            p.setPen(c_main)
            p.setFont(QFont("JetBrains Mono", 9, QFont.Weight.Bold))
            lbl = "ROTATING" if self._busy else ("ACTIVE" if self._active else "STANDBY")
            p.drawText(QRectF(cx - 38, cy - 14, 76, 16), Qt.AlignmentFlag.AlignCenter, lbl)
            p.setPen(QColor("#e8fbff"))
            p.setFont(QFont("JetBrains Mono", 7))
            sub = "TOR SHIELD" if self._active else "DIRECT NET"
            p.drawText(QRectF(cx - 38, cy + 2, 76, 14), Qt.AlignmentFlag.AlignCenter, sub)
            p.end()

    class CyberAnonymousWindow(QWidget):
        def __init__(self):
            super().__init__()
            self._drag = None
            self._busy = False
            self.sig = Signals()
            self.sig.done.connect(self._on_cmd_done)

            self.setWindowTitle("CYBER // ANONYMOUS MODE — Holographic Identity Shield")
            self.setAttribute(Qt.WidgetAttribute.WA_TranslucentBackground, True)
            self.setWindowFlags(Qt.WindowType.FramelessWindowHint | Qt.WindowType.Window)
            self.resize(740, 510)

            outer = QVBoxLayout(self)
            outer.setContentsMargins(6, 6, 6, 6)

            self.frame = QFrame()
            self.frame.setObjectName("holoFrame")
            self.frame.setStyleSheet("""
                QFrame#holoFrame {
                    background: qlineargradient(x1:0,y1:0,x2:1,y2:1,
                        stop:0 rgba(4,12,24,235), stop:0.5 rgba(7,18,34,230), stop:1 rgba(14,8,28,236));
                    border: 1.5px solid rgba(56,236,255,210);
                    border-radius: 10px;
                }
                QLabel { color: #e6fbff; font-family: 'JetBrains Mono', monospace; background: transparent; }
                QFrame.card {
                    background: rgba(6,20,38,155);
                    border: 1px solid rgba(56,236,255,95);
                    border-radius: 6px;
                }
                QPushButton {
                    background: rgba(8,26,46,210);
                    color: #9beeff;
                    border: 1px solid rgba(56,236,255,160);
                    border-radius: 5px;
                    font-family: 'JetBrains Mono', monospace;
                    font-size: 10.5px;
                    font-weight: 700;
                    padding: 8px 10px;
                }
                QPushButton:hover { background: rgba(14,48,78,240); color: #ffffff; border-color: #6aff9c; }
                QPushButton:disabled { color: #5c7c92; border-color: rgba(80,110,130,90); }
                QPushButton#btnStart { border-color: #2ef2a4; color: #6aff9c; background: rgba(6,44,34,220); }
                QPushButton#btnStart:hover { background: rgba(12,72,54,240); }
                QPushButton#btnRotate { border-color: #d946ef; color: #f0abfc; background: rgba(42,10,56,220); }
                QPushButton#btnRotate:hover { background: rgba(68,16,88,240); }
                QPushButton#btnStop { border-color: #ff4d6d; color: #ff8fa3; background: rgba(52,12,24,220); }
                QPushButton#btnStop:hover { background: rgba(82,18,36,240); }
                QTextEdit {
                    background: rgba(2,7,14,210);
                    color: #7df9c6;
                    border: 1px solid rgba(56,236,255,100);
                    border-radius: 5px;
                    font-family: 'JetBrains Mono', monospace;
                    font-size: 9.5px;
                    padding: 6px;
                }
            """)
            fl = QVBoxLayout(self.frame)
            fl.setContentsMargins(14, 10, 14, 12)
            fl.setSpacing(10)

            # Holographic Title Bar
            hdr = QHBoxLayout()
            title = QLabel("◈ CYBER // ANONYMOUS MODE  [FULL SYSTEM TOR • IPv4/IPv6 • FINGERPRINT SHIELD]")
            title.setStyleSheet("color:#38ecff;font-size:11px;font-weight:800;letter-spacing:0.6px;")
            hdr.addWidget(title, 1)
            btn_min = QPushButton("—")
            btn_min.setFixedSize(26, 22)
            btn_min.setStyleSheet("padding:0;")
            btn_min.clicked.connect(self.showMinimized)
            btn_x = QPushButton("✕")
            btn_x.setFixedSize(26, 22)
            btn_x.setStyleSheet("padding:0;color:#ff6b8b;border-color:#ff4d6d;")
            btn_x.clicked.connect(self.close)
            hdr.addWidget(btn_min)
            hdr.addWidget(btn_x)
            fl.addLayout(hdr)

            # Top Telemetry Stage: Holographic Shield Orb + Live Identity Grid
            top = QHBoxLayout()
            top.setSpacing(12)
            self.orb = HoloShieldOrb()
            top.addWidget(self.orb)

            grid_frame = QFrame()
            grid_frame.setProperty("class", "card")
            grid = QGridLayout(grid_frame)
            grid.setContentsMargins(12, 10, 12, 10)
            grid.setHorizontalSpacing(14)
            grid.setVerticalSpacing(6)

            self.fields = {}
            spec = [
                ("mode", "SYSTEM STATE", 0, 0),
                ("ipv4", "LIVE EXIT IPv4", 0, 1),
                ("ipv6", "IPv6 LEAK SHIELD", 1, 0),
                ("country", "EXIT LOCATION", 1, 1),
                ("dns_shield", "DNS PROTOCOL", 2, 0),
                ("webrtc_shield", "WEBRTC / UDP", 2, 1),
                ("persona", "DIGITAL PERSONA", 3, 0),
                ("fingerprint_hash", "FINGERPRINT / MAC", 3, 1),
            ]
            for key, caption, r, c in spec:
                box = QVBoxLayout()
                box.setSpacing(1)
                cap = QLabel(caption)
                cap.setStyleSheet("color:#6eb7d1;font-size:8px;font-weight:700;letter-spacing:0.8px;")
                val = QLabel("...")
                val.setStyleSheet("color:#eefbff;font-size:10.5px;font-weight:700;")
                val.setTextInteractionFlags(Qt.TextInteractionFlag.TextSelectableByMouse)
                box.addWidget(cap)
                box.addWidget(val)
                grid.addLayout(box, r, c)
                self.fields[key] = val

            top.addWidget(grid_frame, 1)
            fl.addLayout(top)

            # Action Deck (Matches CLI Options 1, 2, 3, 4!)
            btn_row = QHBoxLayout()
            btn_row.setSpacing(8)
            self.b1 = QPushButton("[1] ENGAGE ANONYMOUS")
            self.b1.setObjectName("btnStart")
            self.b1.clicked.connect(lambda: self._run_action("start"))

            self.b3 = QPushButton("[3] CHANGE IDENTITY (NEW IP)")
            self.b3.setObjectName("btnRotate")
            self.b3.clicked.connect(lambda: self._run_action("changeid"))

            self.b2 = QPushButton("[2] RESTORE DIRECT")
            self.b2.setObjectName("btnStop")
            self.b2.clicked.connect(lambda: self._run_action("stop"))

            self.b4 = QPushButton("[4] DEEP AUDIT")
            self.b4.clicked.connect(lambda: self._run_action("status"))

            for b in (self.b1, self.b3, self.b2, self.b4):
                btn_row.addWidget(b, 1)
            fl.addLayout(btn_row)

            # Live Protocol Console
            self.log = QTextEdit()
            self.log.setReadOnly(True)
            self.log.setPlainText(
                "[CYBER // ANONYMOUS MODE] Holographic Control Deck Initialized.\n"
                "• [1] ENGAGE : Full IPv4 Transparent Tor + IPv6 Zero-Leak Kill-Switch + Tor DNS + Fingerprint Shield\n"
                "• [3] CHANGE : Rotates Tor ControlPort NEWNYM Exit Node + New Hostname + Fresh Digital Persona\n"
                "• [2] STOP   : Cleanly restores Direct Network, IPv6, System DNS & Native Hostname\n"
                "• [4] AUDIT  : Live check.torproject.org + IPv6 leak + DNS verification\n"
            )
            fl.addWidget(self.log, 1)
            outer.addWidget(self.frame)

            self.t_anim = QTimer(self)
            self.t_anim.timeout.connect(self.orb.step)
            self.t_anim.start(45)

            self.t_poll = QTimer(self)
            self.t_poll.timeout.connect(self._sync_ui)
            self.t_poll.start(2500)

            self._sync_ui()

        def _sync_ui(self):
            st = read_state()
            active = bool(st.get("active", False))
            self.orb.set_mode(active, self._busy)
            self.fields["mode"].setText(str(st.get("mode", "STANDBY")))
            self.fields["mode"].setStyleSheet(
                f"color:{'#6aff9c' if active else '#ffd166'};font-size:10px;font-weight:800;"
            )
            self.fields["ipv4"].setText(
                f"{st.get('ipv4', 'N/A')} {'[TOR VERIFIED]' if st.get('is_tor') else ''}"
            )
            self.fields["ipv4"].setStyleSheet("color:#38ecff;font-size:11px;font-weight:800;")
            self.fields["ipv6"].setText(str(st.get("ipv6", "N/A")))
            self.fields["ipv6"].setStyleSheet(
                f"color:{'#6aff9c' if active else '#9ab8cb'};font-size:9.5px;font-weight:700;"
            )
            self.fields["country"].setText(f"{st.get('country', 'LOCAL')} ({st.get('isp', '')[:16]})")
            self.fields["dns_shield"].setText(str(st.get("dns_shield", "SYSTEM")))
            self.fields["webrtc_shield"].setText(str(st.get("webrtc_shield", "STANDARD")))
            self.fields["persona"].setText(f"{st.get('persona', 'NATIVE')} @ {st.get('hostname', 'cyberdeckos')}")
            self.fields["fingerprint_hash"].setText(
                f"FP:{st.get('fingerprint_hash', 'NATIVE')} | ROT:{st.get('rotations', 0)}"
            )

        def _set_busy(self, flag: bool):
            self._busy = flag
            for b in (self.b1, self.b2, self.b3, self.b4):
                b.setEnabled(not flag)
            self._sync_ui()

        def _run_action(self, action: str):
            if self._busy:
                return
            self._set_busy(True)
            self.log.append(f"\n>>> Executing: cyber-anonymous {action} ...")

            def worker():
                cmd = ["sudo", "-n", str(CLI_BIN), action] if CLI_BIN.exists() else ["echo", "Install inside CyberDeckOS"]
                try:
                    proc = subprocess.run(cmd, capture_output=True, text=True, timeout=70)
                    out = (proc.stdout + "\n" + proc.stderr).strip()
                    if proc.returncode != 0 and "password is required" in out.lower():
                        proc = subprocess.run(["pkexec", str(CLI_BIN), action], capture_output=True, text=True, timeout=70)
                        out = (proc.stdout + "\n" + proc.stderr).strip()
                    # Strip ANSI escape codes for clean GUI console
                    import re
                    clean = re.sub(r"\x1b\[[0-9;]*m", "", out)
                    self.sig.done.emit(clean or f"[DONE] {action}", read_state())
                except Exception as exc:
                    self.sig.done.emit(f"[ERROR] {exc}", read_state())

            threading.Thread(target=worker, daemon=True).start()

        def _on_cmd_done(self, text: str, _state: dict):
            self._set_busy(False)
            self.log.append(text)
            self._sync_ui()

        def mousePressEvent(self, e):
            if e.button() == Qt.MouseButton.LeftButton:
                self._drag = e.globalPosition().toPoint() - self.frameGeometry().topLeft()

        def mouseMoveEvent(self, e):
            if self._drag is not None:
                self.move(e.globalPosition().toPoint() - self._drag)

        def mouseReleaseEvent(self, _e):
            self._drag = None

    app = QApplication(sys.argv)
    app.setApplicationName("cyber-anonymous-mode")
    win = CyberAnonymousWindow()
    win.show()
    return app.exec()


if __name__ == "__main__":
    sys.exit(run_gui())
