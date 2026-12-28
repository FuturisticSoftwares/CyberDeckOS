#!/usr/bin/env python3
"""
=============================================================================
CYBER // ANONYMOUS MODE v3.0.0 — Holographic Privacy, Country Exit &
Multi-Identity Control Center (Live Theme-Synced across all 16 Themes!)
=============================================================================
"""

import json
import math
import os
import re
import subprocess
import sys
import threading
from pathlib import Path

if sys.platform.startswith("linux") and not os.environ.get("QT_QPA_PLATFORM"):
    if not os.environ.get("WAYLAND_DISPLAY") and os.environ.get("DISPLAY"):
        os.environ["QT_QPA_PLATFORM"] = "xcb"

# Load universal live theme helper
sys.path.insert(0, "/opt/cyberdeck/lib")
sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "lib"))
try:
    from cyberdeck_theme_live import hex_to_rgba, load_live_theme, theme_mtime
except Exception:
    def load_live_theme():
        return {
            "primary": "#38ecff", "secondary": "#6aff9c", "dim": "#174a66",
            "bg": "#040b16", "bg2": "#08172a", "font": "#e8fbff",
            "muted": "#7fb7cf", "title_bg": "#061326", "title_fg": "#38ecff",
        }
    def theme_mtime():
        return 0.0
    def hex_to_rgba(h, a=235):
        return f"rgba(4,11,22,{a})"

STATE_FILE = Path("/run/cyber-anonymous/state.json")
PROXY_POOL_FILE = Path("/run/cyber-anonymous/verified-relays.json")
CLI_BIN = Path("/usr/local/bin/cyber-anonymous")

EXIT_COUNTRIES = [
    ("AUTO", "AUTO — Global Random Tor Exit"),
    ("CH", "CH — Switzerland (Privacy Haven)"),
    ("NL", "NL — Netherlands (High-Speed EU)"),
    ("DE", "DE — Germany (Frankfurt/Berlin)"),
    ("SE", "SE — Sweden (Nordic Core)"),
    ("NO", "NO — Norway (Nordic Shield)"),
    ("FI", "FI — Finland (Nordic Relay)"),
    ("IS", "IS — Iceland (Privacy Island)"),
    ("US", "US — United States"),
    ("CA", "CA — Canada"),
    ("GB", "GB — United Kingdom"),
    ("FR", "FR — France"),
    ("AT", "AT — Austria"),
    ("LU", "LU — Luxembourg"),
    ("RO", "RO — Romania"),
    ("PL", "PL — Poland"),
    ("CZ", "CZ — Czechia"),
    ("ES", "ES — Spain"),
    ("IT", "IT — Italy"),
    ("JP", "JP — Japan (Tokyo APAC)"),
    ("SG", "SG — Singapore (APAC Hub)"),
    ("AU", "AU — Australia"),
    ("PH", "PH — Philippines / APAC Nearest"),
]

IDENTITY_SLOTS = [
    (1, "ID-01 CH", "Switzerland • Europe/Zurich • Linux Firefox"),
    (2, "ID-02 NL", "Netherlands • Europe/Amsterdam • Win11 Chrome"),
    (3, "ID-03 DE", "Germany • Europe/Berlin • macOS Chrome"),
    (4, "ID-04 JP", "Japan • Asia/Tokyo • Win11 Chrome"),
    (5, "ID-05 US", "United States • America/New_York • Win11 Chrome"),
]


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
        "exit_country_pref": "AUTO",
        "identity_slot": 1,
        "identity_label": "ID-01 // ZURICH STEALTH (CH)",
        "policy": "social",
        "analytics_mode": "SOCIAL-SAFE (DOMAIN ANALYTICS PRESERVED)",
        "relay_enabled": False,
        "relay_chain": "TOR-ONLY",
        "isp": "DIRECT",
        "dns_shield": "SYSTEM DNS",
        "webrtc_shield": "STANDARD",
        "hostname": os.uname().nodename if hasattr(os, "uname") else "cyberdeckos",
        "persona": "DIRECT-HOST",
        "fingerprint_hash": "NATIVE",
        "mac_shield": "NATIVE NIC",
        "rotations": 0,
    }


def read_relays() -> list[dict]:
    try:
        if PROXY_POOL_FILE.exists():
            d = json.loads(PROXY_POOL_FILE.read_text(encoding="utf-8"))
            if isinstance(d, dict) and isinstance(d.get("relays"), list):
                return d["relays"]
    except Exception:
        pass
    return []


def run_gui() -> int:
    from PyQt6.QtCore import QObject, QRectF, Qt, QTimer, pyqtSignal
    from PyQt6.QtGui import QColor, QFont, QPainter, QPen
    from PyQt6.QtWidgets import (
        QApplication,
        QComboBox,
        QFrame,
        QGridLayout,
        QHBoxLayout,
        QLabel,
        QLineEdit,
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
            self.setFixedSize(128, 128)
            self._angle = 0.0
            self._active = False
            self._busy = False
            self._c1 = "#38ecff"
            self._c2 = "#6aff9c"
            self._fg = "#e8fbff"

        def set_palette(self, c1: str, c2: str, fg: str):
            self._c1 = c1
            self._c2 = c2
            self._fg = fg
            self.update()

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
            c_main = QColor(self._c2 if self._active else ("#d946ef" if self._busy else self._c1))
            c_sec = QColor(self._c1 if self._active else "#f59e0b")

            for r, a in ((57, 24), (49, 40), (39, 30)):
                p.setPen(Qt.PenStyle.NoPen)
                g = QColor(c_main)
                g.setAlpha(a)
                p.setBrush(g)
                p.drawEllipse(QRectF(cx - r, cy - r, r * 2, r * 2))

            p.setBrush(Qt.BrushStyle.NoBrush)
            pen1 = QPen(c_main, 2.5, Qt.PenStyle.SolidLine, Qt.PenCapStyle.RoundCap)
            p.setPen(pen1)
            for off in (0, 120, 240):
                p.drawArc(QRectF(cx - 53, cy - 53, 106, 106), int((self._angle + off) * 16), 72 * 16)

            pen2 = QPen(c_sec, 1.8, Qt.PenStyle.SolidLine, Qt.PenCapStyle.RoundCap)
            p.setPen(pen2)
            for off in (45, 225):
                p.drawArc(QRectF(cx - 40, cy - 40, 80, 80), int((-self._angle * 1.4 + off) * 16), 110 * 16)

            for i in range(3):
                rad = math.radians(self._angle * 1.5 + i * 120)
                nx = cx + 53 * math.cos(rad)
                ny = cy + 53 * math.sin(rad)
                p.setPen(Qt.PenStyle.NoPen)
                p.setBrush(c_main)
                p.drawEllipse(QRectF(nx - 3, ny - 3, 6, 6))

            p.setPen(c_main)
            p.setFont(QFont("JetBrains Mono", 9, QFont.Weight.Bold))
            lbl = "ROTATING" if self._busy else ("ACTIVE" if self._active else "STANDBY")
            p.drawText(QRectF(cx - 38, cy - 14, 76, 16), Qt.AlignmentFlag.AlignCenter, lbl)
            p.setPen(QColor(self._fg))
            p.setFont(QFont("JetBrains Mono", 7))
            sub = "TOR SHIELD" if self._active else "DIRECT NET"
            p.drawText(QRectF(cx - 38, cy + 2, 76, 14), Qt.AlignmentFlag.AlignCenter, sub)
            p.end()

    class CyberAnonymousWindow(QWidget):
        def __init__(self):
            super().__init__()
            self._drag = None
            self._busy = False
            self._theme_mt = -1.0
            self._pal = load_live_theme()
            self.sig = Signals()
            self.sig.done.connect(self._on_cmd_done)

            self.setWindowTitle("CYBER // ANONYMOUS MODE v3.5 — Fail-Closed Tor, QUIC/WebRTC Block, Multi-ID & VPN Coexist")
            self.setAttribute(Qt.WidgetAttribute.WA_TranslucentBackground, True)
            self.setWindowFlags(Qt.WindowType.FramelessWindowHint | Qt.WindowType.Window)
            self.resize(880, 700)

            outer = QVBoxLayout(self)
            outer.setContentsMargins(6, 6, 6, 6)

            self.frame = QFrame()
            self.frame.setObjectName("holoFrame")
            fl = QVBoxLayout(self.frame)
            fl.setContentsMargins(14, 10, 14, 12)
            fl.setSpacing(8)

            # Holographic Title Bar
            self.title_bar = QFrame()
            self.title_bar.setObjectName("titleBar")
            hdr = QHBoxLayout(self.title_bar)
            hdr.setContentsMargins(8, 4, 6, 4)
            self.title_lbl = QLabel("◈ CYBER // ANONYMOUS MODE v3.5  [NF_TABLES 0-LEAK • QUIC/WEBRTC BLOCK • MULTI-ID • VPN COEXIST]")
            hdr.addWidget(self.title_lbl, 1)
            btn_min = QPushButton("—")
            btn_min.setFixedSize(26, 22)
            btn_min.clicked.connect(self.showMinimized)
            btn_x = QPushButton("✕")
            btn_x.setObjectName("btnClose")
            btn_x.setFixedSize(26, 22)
            btn_x.clicked.connect(self.close)
            hdr.addWidget(btn_min)
            hdr.addWidget(btn_x)
            fl.addWidget(self.title_bar)

            # Top Telemetry Stage
            top = QHBoxLayout()
            top.setSpacing(10)
            self.orb = HoloShieldOrb()
            top.addWidget(self.orb)

            grid_frame = QFrame()
            grid_frame.setProperty("class", "card")
            grid = QGridLayout(grid_frame)
            grid.setContentsMargins(10, 8, 10, 8)
            grid.setHorizontalSpacing(14)
            grid.setVerticalSpacing(5)

            self.fields = {}
            self.captions = []
            spec = [
                ("mode", "SYSTEM STATE", 0, 0),
                ("ipv4", "LIVE EXIT IPv4", 0, 1),
                ("ipv6", "IPv6 LEAK SHIELD", 1, 0),
                ("country", "EXIT LOCATION / ISP", 1, 1),
                ("identity", "ACTIVE MULTI-IDENTITY & POLICY", 2, 0),
                ("relay", "MULTI-HOP RELAY CHAIN (ZERO ISP LEAK)", 2, 1),
                ("dns_shield", "DNS & WEBRTC SHIELD", 3, 0),
                ("fingerprint_hash", "FINGERPRINT / HOST / ROTATIONS", 3, 1),
            ]
            for key, caption, r, c in spec:
                box = QVBoxLayout()
                box.setSpacing(1)
                cap = QLabel(caption)
                cap.setProperty("class", "cap")
                val = QLabel("...")
                val.setProperty("class", "val")
                val.setTextInteractionFlags(Qt.TextInteractionFlag.TextSelectableByMouse)
                box.addWidget(cap)
                box.addWidget(val)
                grid.addLayout(box, r, c)
                self.fields[key] = val
                self.captions.append(cap)

            top.addWidget(grid_frame, 1)
            fl.addLayout(top)

            # Row 1: Multi-Identity Slot Selector + Tor Exit Country + Policy Mode
            id_card = QFrame()
            id_card.setProperty("class", "card")
            id_lay = QVBoxLayout(id_card)
            id_lay.setContentsMargins(10, 7, 10, 7)
            id_lay.setSpacing(6)

            slot_row = QHBoxLayout()
            slot_row.setSpacing(6)
            slot_lbl = QLabel("MULTI-IDENTITY:")
            slot_lbl.setProperty("class", "cap")
            slot_row.addWidget(slot_lbl)
            self.slot_btns = []
            for num, sname, tip in IDENTITY_SLOTS:
                sb = QPushButton(sname)
                sb.setToolTip(f"Switch to coherent identity slot {num}: {tip}")
                sb.clicked.connect(lambda _c=False, n=num: self._run_args(["identity", str(n)]))
                slot_row.addWidget(sb, 1)
                self.slot_btns.append((num, sb))
            self.btn_cycle_id = QPushButton("↻ CYCLE IDs")
            self.btn_cycle_id.setToolTip("Rotate to next Multi-Identity Persona Slot + Country Exit + Fingerprint")
            self.btn_cycle_id.clicked.connect(lambda: self._run_args(["decoy-cycle"]))
            slot_row.addWidget(self.btn_cycle_id)
            id_lay.addLayout(slot_row)

            cc_row = QHBoxLayout()
            cc_row.setSpacing(6)
            cc_lbl = QLabel("TOR EXIT COUNTRY:")
            cc_lbl.setProperty("class", "cap")
            self.cc_box = QComboBox()
            self.cc_box.setSizeAdjustPolicy(QComboBox.SizeAdjustPolicy.AdjustToMinimumContentsLengthWithIcon)
            self.cc_box.setMinimumContentsLength(18)
            for code, label in EXIT_COUNTRIES:
                self.cc_box.addItem(label, code)
            self.btn_apply_cc = QPushButton("SET COUNTRY")
            self.btn_apply_cc.clicked.connect(self._apply_country)

            pol_lbl = QLabel("POLICY:")
            pol_lbl.setProperty("class", "cap")
            self.pol_box = QComboBox()
            self.pol_box.setSizeAdjustPolicy(QComboBox.SizeAdjustPolicy.AdjustToMinimumContentsLengthWithIcon)
            self.pol_box.setMinimumContentsLength(18)
            self.pol_box.addItem("Social-Safe Consistent (No Ban)", "social")
            self.pol_box.addItem("Max Stealth (Random Rotate)", "stealth")
            self.btn_apply_pol = QPushButton("SET POLICY")
            self.btn_apply_pol.clicked.connect(self._apply_policy)

            cc_row.addWidget(cc_lbl)
            cc_row.addWidget(self.cc_box, 2)
            cc_row.addWidget(self.btn_apply_cc)
            cc_row.addWidget(pol_lbl)
            cc_row.addWidget(self.pol_box, 2)
            cc_row.addWidget(self.btn_apply_pol)
            id_lay.addLayout(cc_row)
            fl.addWidget(id_card)

            # Row 2: Tor-First Zero-ISP-Leak Public & Custom RESIDENTIAL Proxy Multi-Hop Deck
            relay_card = QFrame()
            relay_card.setProperty("class", "card")
            relay_v = QVBoxLayout(relay_card)
            relay_v.setContentsMargins(10, 7, 10, 7)
            relay_v.setSpacing(6)

            rl = QHBoxLayout()
            rl.setSpacing(6)
            rl_lbl = QLabel("TOR -> PUBLIC RELAY:")
            rl_lbl.setProperty("class", "cap")
            self.btn_scan_relays = QPushButton("SCAN VERIFIED RELAYS")
            self.btn_scan_relays.setToolTip("Fetch & leak-test free public proxies STRICTLY via Tor (real ISP never exposed!)")
            self.btn_scan_relays.clicked.connect(lambda: self._run_args(["proxy-scan"]))
            self.relay_box = QComboBox()
            self.relay_box.setSizeAdjustPolicy(QComboBox.SizeAdjustPolicy.AdjustToMinimumContentsLengthWithIcon)
            self.relay_box.setMinimumContentsLength(22)
            self.relay_box.addItem("Click 'SCAN VERIFIED RELAYS' to test zero-leak relays via Tor...", None)
            self.btn_engage_relay = QPushButton("CHAIN RELAY")
            self.btn_engage_relay.clicked.connect(self._engage_selected_relay)
            self.btn_off_relay = QPushButton("TOR-ONLY")
            self.btn_off_relay.clicked.connect(lambda: self._run_args(["proxy-off"]))
            rl.addWidget(rl_lbl)
            rl.addWidget(self.btn_scan_relays)
            rl.addWidget(self.relay_box, 1)
            rl.addWidget(self.btn_engage_relay)
            rl.addWidget(self.btn_off_relay)
            relay_v.addLayout(rl)

            res_l = QHBoxLayout()
            res_l.setSpacing(6)
            res_lbl = QLabel("RESIDENTIAL PROXY:")
            res_lbl.setProperty("class", "cap")
            self.res_proto = QComboBox()
            self.res_proto.addItems(["socks5", "http"])
            self.res_addr = QLineEdit()
            self.res_addr.setPlaceholderText("host:port  (e.g. pr.oxylabs.io:7777 or geo.iproyal.com:12321)")
            self.res_user = QLineEdit()
            self.res_user.setPlaceholderText("username (optional)")
            self.res_user.setMaximumWidth(140)
            self.res_pass = QLineEdit()
            self.res_pass.setEchoMode(QLineEdit.EchoMode.Password)
            self.res_pass.setPlaceholderText("password")
            self.res_pass.setMaximumWidth(120)
            self.btn_engage_res = QPushButton("CHAIN RESIDENTIAL")
            self.btn_engage_res.setToolTip("Chain Local -> Tor -> Residential Proxy (127.0.0.1:1088) — Real ISP NEVER touches proxy!")
            self.btn_engage_res.clicked.connect(self._engage_residential)
            res_l.addWidget(res_lbl)
            res_l.addWidget(self.res_proto)
            res_l.addWidget(self.res_addr, 2)
            res_l.addWidget(self.res_user)
            res_l.addWidget(self.res_pass)
            res_l.addWidget(self.btn_engage_res)
            relay_v.addLayout(res_l)

            fl.addWidget(relay_card)

            # Row 3: Core Action Deck
            btn_row = QHBoxLayout()
            btn_row.setSpacing(8)
            self.b1 = QPushButton("[1] ENGAGE ANONYMOUS")
            self.b1.setObjectName("btnStart")
            self.b1.clicked.connect(lambda: self._run_args(["start"]))

            self.b3 = QPushButton("[3] CHANGE IDENTITY (NEW IP)")
            self.b3.setObjectName("btnRotate")
            self.b3.clicked.connect(lambda: self._run_args(["changeid"]))

            self.b2 = QPushButton("[2] RESTORE DIRECT")
            self.b2.setObjectName("btnStop")
            self.b2.clicked.connect(lambda: self._run_args(["stop"]))

            self.b4 = QPushButton("[4] DEEP LEAK AUDIT")
            self.b4.clicked.connect(lambda: self._run_args(["status"]))

            for b in (self.b1, self.b3, self.b2, self.b4):
                btn_row.addWidget(b, 1)
            fl.addLayout(btn_row)

            # Live Protocol Console
            self.log = QTextEdit()
            self.log.setReadOnly(True)
            self.log.setPlainText(
                "[CYBER // ANONYMOUS MODE v3.1] Tails-Grade Fail-Closed Zero-Real-ISP Shield Ready.\n"
                "• Fail-Closed Kernel Kill-Switch: ONLY Tor UID & loopback may exit; pre-existing sockets RST immediately.\n"
                "• Immutable Tor DNS Lock (127.0.0.1 +i) + IPv6 DROP + WebRTC/QUIC/Geolocation Hard Lock across browsers.\n"
                "• Social-Safe Policy preserves first-party domain analytics & cookies (100% ToS-compliant, zero false bans).\n"
            )
            fl.addWidget(self.log, 1)
            outer.addWidget(self.frame)

            self._apply_live_theme(force=True)
            self._refresh_relay_combo()

            self.t_anim = QTimer(self)
            self.t_anim.timeout.connect(self.orb.step)
            self.t_anim.start(45)

            self.t_poll = QTimer(self)
            self.t_poll.timeout.connect(self._tick_poll)
            self.t_poll.start(2200)

            self._sync_ui()

        def _apply_live_theme(self, force: bool = False):
            mt = theme_mtime()
            if not force and mt == self._theme_mt:
                return
            self._theme_mt = mt
            pal = load_live_theme()
            self._pal = pal
            p1, p2, bg, bg2, fg, muted, tbg, tfg = (
                pal["primary"], pal["secondary"], pal["bg"], pal["bg2"],
                pal["font"], pal["muted"], pal["title_bg"], pal["title_fg"],
            )
            self.orb.set_palette(p1, p2, fg)
            self.title_lbl.setStyleSheet(f"color:{tfg};font-size:10.5px;font-weight:800;letter-spacing:0.5px;")
            self.frame.setStyleSheet(f"""
                QFrame#holoFrame {{
                    background: {hex_to_rgba(bg, 236)};
                    border: 1.5px solid {p1};
                    border-radius: 10px;
                }}
                QFrame#titleBar {{
                    background: {hex_to_rgba(tbg, 240)};
                    border: 1px solid {hex_to_rgba(p1, 130)};
                    border-radius: 6px;
                }}
                QLabel {{ color: {fg}; font-family: 'JetBrains Mono', monospace; background: transparent; }}
                QLabel[class="cap"] {{ color: {muted}; font-size: 8px; font-weight: 700; letter-spacing: 0.7px; }}
                QLabel[class="val"] {{ color: {fg}; font-size: 10px; font-weight: 700; }}
                QFrame[class="card"] {{
                    background: {hex_to_rgba(bg2, 175)};
                    border: 1px solid {hex_to_rgba(p1, 110)};
                    border-radius: 6px;
                }}
                QComboBox, QLineEdit {{
                    background: {hex_to_rgba(bg, 225)};
                    color: {fg};
                    border: 1px solid {hex_to_rgba(p1, 150)};
                    border-radius: 4px;
                    font-family: 'JetBrains Mono', monospace;
                    font-size: 9.5px;
                    padding: 4px 7px;
                }}
                QComboBox QAbstractItemView {{
                    background: {bg}; color: {fg}; selection-background-color: {p1}; selection-color: {bg};
                }}
                QPushButton {{
                    background: {hex_to_rgba(bg2, 225)};
                    color: {fg};
                    border: 1px solid {hex_to_rgba(p1, 170)};
                    border-radius: 5px;
                    font-family: 'JetBrains Mono', monospace;
                    font-size: 9.5px;
                    font-weight: 700;
                    padding: 6px 8px;
                }}
                QPushButton:hover {{ background: {hex_to_rgba(p1, 55)}; color: #ffffff; border-color: {p2}; }}
                QPushButton:disabled {{ color: #5c7c92; border-color: rgba(80,110,130,90); }}
                QPushButton#btnStart {{ border-color: {p2}; color: {p2}; background: {hex_to_rgba(bg, 230)}; }}
                QPushButton#btnRotate {{ border-color: {p1}; color: {p1}; background: {hex_to_rgba(bg, 230)}; }}
                QPushButton#btnStop {{ border-color: #ff4d6d; color: #ff8fa3; background: rgba(52,12,24,220); }}
                QPushButton#btnClose {{ padding: 0; color: #ff6b8b; border-color: #ff4d6d; }}
                QTextEdit {{
                    background: {hex_to_rgba(bg, 225)};
                    color: {fg};
                    border: 1px solid {hex_to_rgba(p1, 110)};
                    border-radius: 5px;
                    font-family: 'JetBrains Mono', monospace;
                    font-size: 9.5px;
                    padding: 6px;
                }}
            """)

        def _tick_poll(self):
            self._apply_live_theme()
            self._sync_ui()

        def _refresh_relay_combo(self):
            relays = read_relays()
            self.relay_box.clear()
            if not relays:
                self.relay_box.addItem("Click 'SCAN VERIFIED RELAYS' (tested strictly via Tor)", None)
                return
            for r in relays:
                lbl = f"{r['proto'].upper()} {r['addr']} | {r['cc']} ({r['country']}) | {r['ms']}ms | ZERO-LEAK"
                self.relay_box.addItem(lbl, r)

        def _sync_ui(self):
            st = read_state()
            active = bool(st.get("active", False))
            p1, p2, fg = self._pal["primary"], self._pal["secondary"], self._pal["font"]
            self.orb.set_mode(active, self._busy)
            ks_txt = str(st.get("killswitch", "FAIL-CLOSED" if active else "STANDBY"))
            leaks = int(st.get("direct_leak_sockets", 0) or 0)
            self.fields["mode"].setText(f"{st.get('mode', 'STANDBY')} • {ks_txt} ({leaks} leaks)" if active else str(st.get("mode", "STANDBY")))
            self.fields["mode"].setStyleSheet(f"color:{p2 if active else '#ffd166'};font-size:9.5px;font-weight:800;")
            self.fields["ipv4"].setText(f"{st.get('ipv4', 'N/A')} {'[TOR VERIFIED]' if st.get('is_tor') else ''}")
            self.fields["ipv4"].setStyleSheet(f"color:{p1};font-size:10.5px;font-weight:800;")
            self.fields["ipv6"].setText(str(st.get("ipv6", "N/A")))
            self.fields["ipv6"].setStyleSheet(f"color:{p2 if active else fg};font-size:9.5px;font-weight:700;")
            self.fields["country"].setText(f"{st.get('country', 'LOCAL')} | {st.get('isp', '')[:18]}")
            self.fields["identity"].setText(
                f"{st.get('identity_label', 'ID-01')} • {str(st.get('policy', 'social')).upper()}"
            )
            circ = str(st.get("circuit_path", "") or "")
            rchain = str(st.get("relay_chain", "TOR-ONLY"))
            if circ and circ not in ("DIRECT", "BUILDING...") and "TOR-ONLY" in rchain:
                self.fields["relay"].setText(f"CIRCUIT: {circ}")
            else:
                self.fields["relay"].setText(rchain)
            self.fields["dns_shield"].setText(f"{st.get('dns_shield', 'SYSTEM')} | {st.get('webrtc_shield', 'STD')}")
            self.fields["fingerprint_hash"].setText(
                f"{st.get('persona', 'NATIVE')} @ {st.get('hostname', 'cyberdeckos')} | FP:{st.get('fingerprint_hash', 'N/A')} | ROT:{st.get('rotations', 0)}"
            )

            cur_slot = int(st.get("identity_slot", 1))
            for num, sb in self.slot_btns:
                if num == cur_slot:
                    sb.setStyleSheet(f"border:1.5px solid {p2};color:{p2};font-weight:800;")
                else:
                    sb.setStyleSheet("")
            pref_cc = str(st.get("exit_country_pref", "") or "").upper()
            if pref_cc and not self.cc_box.view().isVisible():
                idx_cc = self.cc_box.findData(pref_cc)
                if idx_cc >= 0 and self.cc_box.currentIndex() != idx_cc:
                    self.cc_box.setCurrentIndex(idx_cc)

        def _set_busy(self, flag: bool):
            self._busy = flag
            widgets = [
                self.b1, self.b2, self.b3, self.b4, self.btn_apply_cc, self.btn_cycle_id,
                self.btn_apply_pol, self.btn_scan_relays, self.btn_engage_relay, self.btn_off_relay,
                self.btn_engage_res,
            ] + [sb for _, sb in self.slot_btns]
            for w in widgets:
                w.setEnabled(not flag)
            self._sync_ui()

        def _engage_residential(self):
            addr = self.res_addr.text().strip()
            if not addr or ":" not in addr:
                self.log.append("[INFO] Enter Residential Proxy host:port (or user:pass@host:port) first!")
                return
            proto = self.res_proto.currentText().strip() or "socks5"
            usr = self.res_user.text().strip()
            pwd = self.res_pass.text().strip()
            self.res_pass.clear()
            args = ["proxy-residential", proto, addr]
            if usr:
                args += [usr, pwd, "RES"]
            self._run_args(args)

        def _apply_country(self):
            code = self.cc_box.currentData() or "AUTO"
            self._run_args(["country", str(code)])

        def _apply_policy(self):
            pol = self.pol_box.currentData() or "social"
            self._run_args(["policy", str(pol)])

        def _engage_selected_relay(self):
            r = self.relay_box.currentData()
            if not isinstance(r, dict):
                self.log.append("[INFO] Scan verified relays first using 'SCAN VERIFIED RELAYS'!")
                return
            self._run_args(["proxy-engage", str(r["proto"]), str(r["addr"]), str(r.get("cc", "RELAY"))])

        def _run_args(self, args: list[str]):
            if self._busy:
                return
            self._set_busy(True)
            self.log.append(f"\n>>> Executing: cyber-anonymous {' '.join(args)} ...")

            def worker():
                cmd = (["sudo", "-n", str(CLI_BIN)] + args) if CLI_BIN.exists() else ["echo", "Install inside CyberDeckOS"]
                try:
                    proc = subprocess.run(cmd, capture_output=True, text=True, timeout=90)
                    out = (proc.stdout + "\n" + proc.stderr).strip()
                    if proc.returncode != 0 and "password is required" in out.lower():
                        proc = subprocess.run(["pkexec", str(CLI_BIN)] + args, capture_output=True, text=True, timeout=90)
                        out = (proc.stdout + "\n" + proc.stderr).strip()
                    clean = re.sub(r"\x1b\[[0-9;]*m", "", out)
                    self.sig.done.emit(clean or f"[DONE] {' '.join(args)}", read_state())
                except Exception as exc:
                    self.sig.done.emit(f"[ERROR] {exc}", read_state())

            threading.Thread(target=worker, daemon=True).start()

        def _on_cmd_done(self, text: str, _state: dict):
            self._set_busy(False)
            self.log.append(text)
            self._refresh_relay_combo()
            self._sync_ui()

        def mousePressEvent(self, e):
            if e.button() == Qt.MouseButton.LeftButton:
                if (QApplication.platformName() or "") == "wayland" and self.windowHandle() is not None:
                    self.windowHandle().startSystemMove()
                    return
                self._drag = e.globalPosition().toPoint() - self.frameGeometry().topLeft()

        def mouseMoveEvent(self, e):
            if self._drag is not None:
                self.move(e.globalPosition().toPoint() - self._drag)

        def mouseReleaseEvent(self, _e):
            self._drag = None

    app = QApplication(sys.argv)
    app.setApplicationName("cyber-anonymous-mode")
    app.setDesktopFileName("cyber-anonymous-mode")
    from PyQt6.QtGui import QIcon
    for _ic in ("/usr/share/pixmaps/cyberdeckos-logo.png", "/usr/share/pixmaps/cyberdeckos-logo.svg"):
        if os.path.isfile(_ic):
            app.setWindowIcon(QIcon(_ic))
            break
    win = CyberAnonymousWindow()
    if not app.windowIcon().isNull():
        win.setWindowIcon(app.windowIcon())
    win.show()
    return app.exec()


if __name__ == "__main__":
    sys.exit(run_gui())
