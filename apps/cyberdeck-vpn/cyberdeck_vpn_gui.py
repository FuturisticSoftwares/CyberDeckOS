#!/usr/bin/env python3
"""
=============================================================================
CyberDeckOS PROFESSIONAL — 23 CyberDeck VPN, WireGuard & CloudWARP Tunnel Hub
File : /opt/cyberdeck/vpn-hub/cyberdeck_vpn_gui.py
Desc : Holographic Live-Theme Control Center for WireGuard VPN, Cloudflare
       WARP (warp-cli + native kernel WG-WARP), Cloudflare Tunnel (cloudflared),
       OpenVPN Client, and SSH/SOCKS5 Tunnels — 100% real-time kernel probes
       synced live to CyberConky v3.3.0 with YOUR IP zero-leak log masking!
=============================================================================
"""

import json
import os
import subprocess
import sys
import threading
from pathlib import Path

sys.path.insert(0, "/opt/cyberdeck/lib")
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

APP_VERSION = "1.2.0"
STATUS_JSON = Path("/run/cyberdeck-vpn/status.json")
VPN_CLI = "/usr/local/bin/cyberdeck-vpn"


def run_gui() -> int:
    from PyQt6.QtCore import QObject, Qt, QTimer, pyqtSignal
    from PyQt6.QtWidgets import (
        QApplication,
        QComboBox,
        QDialog,
        QDialogButtonBox,
        QFileDialog,
        QFrame,
        QHBoxLayout,
        QLabel,
        QLineEdit,
        QPlainTextEdit,
        QPushButton,
        QTabWidget,
        QTextEdit,
        QVBoxLayout,
        QWidget,
    )

    class Signals(QObject):
        status_ready = pyqtSignal(dict)
        cmd_done = pyqtSignal(str)

    class CyberDeckVpnHub(QWidget):
        def __init__(self):
            super().__init__()
            self.setWindowTitle(f"CYBERDECK VPN, WIREGUARD & CLOUDWARP HUB v{APP_VERSION}")
            self.resize(920, 620)
            self._theme_mt = -1.0
            self.sig = Signals()
            self.sig.status_ready.connect(self._apply_status)
            self.sig.cmd_done.connect(self._on_cmd_done)

            root = QVBoxLayout(self)
            root.setContentsMargins(12, 10, 12, 10)
            root.setSpacing(8)

            # Header Bar
            hdr = QHBoxLayout()
            self.title_lbl = QLabel(f"◈ CYBERDECK VPN • WIREGUARD • CLOUDWARP • TUNNEL HUB v{APP_VERSION}")
            self.title_lbl.setStyleSheet("font-size:13px;font-weight:800;letter-spacing:0.8px;")
            self.summary_pill = QLabel("● PROBING KERNEL...")
            self.summary_pill.setStyleSheet("font-size:10px;font-weight:700;padding:3px 10px;border-radius:4px;")
            btn_refresh = QPushButton("↻ REFRESH")
            btn_refresh.clicked.connect(self._refresh_async)
            btn_anon = QPushButton("🛡 ANONYMOUS MODE")
            btn_anon.clicked.connect(self._open_anon)
            hdr.addWidget(self.title_lbl, 1)
            hdr.addWidget(self.summary_pill)
            hdr.addWidget(btn_anon)
            hdr.addWidget(btn_refresh)
            root.addLayout(hdr)

            # 5 Live Status Cards Row
            cards_row = QHBoxLayout()
            cards_row.setSpacing(6)
            self.status_cards = {}
            for key, label in (
                ("wireguard", "WIREGUARD VPN"),
                ("cloudwarp", "CLOUDWARP 1.1.1.1"),
                ("cf_tunnel", "CLOUDFLARE TUNNEL"),
                ("openvpn", "OPENVPN / VPN"),
                ("ssh_tunnels", "SSH / SOCKS / TOR"),
            ):
                fr = QFrame()
                fr.setObjectName("statusCard")
                fv = QVBoxLayout(fr)
                fv.setContentsMargins(8, 6, 8, 6)
                fv.setSpacing(2)
                t_l = QLabel(label)
                t_l.setObjectName("cardTitle")
                v_l = QLabel("STANDBY")
                v_l.setObjectName("cardVal")
                v_l.setWordWrap(True)
                fv.addWidget(t_l)
                fv.addWidget(v_l)
                cards_row.addWidget(fr, 1)
                self.status_cards[key] = v_l
            root.addLayout(cards_row)

            # Main Interactive Tabs
            self.tabs = QTabWidget()

            # --- Tab 1: WireGuard VPN ---
            t_wg = QWidget()
            wg_l = QVBoxLayout(t_wg)
            wg_l.setSpacing(8)
            wg_row1 = QHBoxLayout()
            wg_row1.addWidget(QLabel("WireGuard Profile:"))
            self.wg_combo = QComboBox()
            self.wg_combo.setMinimumWidth(190)
            btn_wg_imp = QPushButton("IMPORT .CONF")
            btn_wg_imp.clicked.connect(self._import_wg)
            btn_wg_paste = QPushButton("PASTE / CREATE .CONF")
            btn_wg_paste.clicked.connect(self._paste_wg_conf)
            btn_wg_warp = QPushButton("1-CLICK FREE WG-WARP .CONF")
            btn_wg_warp.clicked.connect(lambda: self._run_cli(["wg-gen-warp", "wg-warp"], timeout=60))
            btn_wg_key = QPushButton("GENERATE KEYPAIR")
            btn_wg_key.clicked.connect(lambda: self._run_cli(["wg-keygen", "wg-cyberdeck"]))
            wg_row1.addWidget(self.wg_combo, 1)
            wg_row1.addWidget(btn_wg_imp)
            wg_row1.addWidget(btn_wg_paste)
            wg_row1.addWidget(btn_wg_warp)
            wg_row1.addWidget(btn_wg_key)
            wg_l.addLayout(wg_row1)

            wg_row2 = QHBoxLayout()
            btn_wg_up = QPushButton("▶ CONNECT WIREGUARD")
            btn_wg_up.setObjectName("primaryBtn")
            btn_wg_up.clicked.connect(lambda: self._run_cli(["wg-up", self.wg_combo.currentText() or "wg0"]))
            btn_wg_dn = QPushButton("⏹ DISCONNECT WIREGUARD")
            btn_wg_dn.setObjectName("dangerBtn")
            btn_wg_dn.clicked.connect(lambda: self._run_cli(["wg-down", "all"]))
            btn_wg_ip = QPushButton("VERIFY LIVE IP")
            btn_wg_ip.clicked.connect(lambda: self._run_cli(["check-ip"], timeout=20))
            wg_row2.addWidget(btn_wg_up, 2)
            wg_row2.addWidget(btn_wg_dn, 2)
            wg_row2.addWidget(btn_wg_ip, 1)
            wg_l.addLayout(wg_row2)
            self.wg_info = QLabel("Import or paste ANY WireGuard .conf file (ProtonVPN, Mullvad, IVPN, self-hosted VPS) OR click '1-CLICK FREE WG-WARP .CONF' to auto-create a real full-tunnel WireGuard profile (0.0.0.0/0), then click CONNECT WIREGUARD.")
            self.wg_info.setWordWrap(True)
            wg_l.addWidget(self.wg_info)
            wg_l.addStretch(1)
            self.tabs.addTab(t_wg, "⚡ WireGuard VPN")

            # --- Tab 2: Cloudflare WARP (CloudWARP) ---
            t_cw = QWidget()
            cw_l = QVBoxLayout(t_cw)
            cw_l.setSpacing(8)
            cw_r1 = QHBoxLayout()
            cw_r1.addWidget(QLabel("CloudWARP Protocol Mode:"))
            self.warp_mode = QComboBox()
            self.warp_mode.addItems(["warp", "warp+doh", "doh", "proxy"])
            btn_cw_on = QPushButton("▶ CONNECT CLOUDWARP (1.1.1.1)")
            btn_cw_on.setObjectName("primaryBtn")
            btn_cw_on.clicked.connect(lambda: self._run_cli(["warp-on", self.warp_mode.currentText()]))
            btn_cw_off = QPushButton("⏹ DISCONNECT CLOUDWARP")
            btn_cw_off.setObjectName("dangerBtn")
            btn_cw_off.clicked.connect(lambda: self._run_cli(["warp-off"]))
            btn_cw_setup = QPushButton("⚙ INSTALL / REPAIR ENGINES")
            btn_cw_setup.clicked.connect(lambda: self._run_cli(["warp-install"], timeout=120))
            cw_r1.addWidget(self.warp_mode)
            cw_r1.addWidget(btn_cw_on, 1)
            cw_r1.addWidget(btn_cw_off)
            cw_r1.addWidget(btn_cw_setup)
            cw_l.addLayout(cw_r1)
            self.cw_info = QLabel("Supports BOTH official Cloudflare WARP Client (warp-cli) AND zero-bloat Native Kernel WireGuard-WARP (wgcf -> cloudwarp). Real-time WARP status, IP & throughput stream directly to CyberConky.")
            self.cw_info.setWordWrap(True)
            cw_l.addWidget(self.cw_info)
            cw_l.addStretch(1)
            self.tabs.addTab(t_cw, "☁ CloudWARP (1.1.1.1)")

            # --- Tab 3: Cloudflare Tunnel (cloudflared) ---
            t_cf = QWidget()
            cf_l = QVBoxLayout(t_cf)
            cf_l.setSpacing(8)
            cf_r1 = QHBoxLayout()
            cf_r1.addWidget(QLabel("Local Service URL / Port:"))
            self.cf_target = QLineEdit("http://127.0.0.1:8765")
            btn_cf_go = QPushButton("▶ START QUICK TUNNEL")
            btn_cf_go.setObjectName("primaryBtn")
            btn_cf_go.clicked.connect(lambda: self._run_cli(["cf-quick", self.cf_target.text().strip() or "http://127.0.0.1:8765"], timeout=35))
            btn_cf_stop = QPushButton("⏹ STOP TUNNEL")
            btn_cf_stop.setObjectName("dangerBtn")
            btn_cf_stop.clicked.connect(lambda: self._run_cli(["cf-stop"]))
            cf_r1.addWidget(self.cf_target, 1)
            cf_r1.addWidget(btn_cf_go)
            cf_r1.addWidget(btn_cf_stop)
            cf_l.addLayout(cf_r1)

            cf_r2 = QHBoxLayout()
            cf_r2.addWidget(QLabel("Named Zero-Trust Token:"))
            self.cf_tok = QLineEdit()
            self.cf_tok.setEchoMode(QLineEdit.EchoMode.Password)
            self.cf_tok.setPlaceholderText("Paste Cloudflare Zero-Trust Tunnel token (never logged)")
            btn_cf_tok = QPushButton("▶ RUN NAMED TUNNEL")
            btn_cf_tok.clicked.connect(self._run_cf_token)
            cf_r2.addWidget(self.cf_tok, 1)
            cf_r2.addWidget(btn_cf_tok)
            cf_l.addLayout(cf_r2)
            self.cf_url_lbl = QLabel("Active Tunnel URL: STANDBY")
            self.cf_url_lbl.setTextInteractionFlags(Qt.TextInteractionFlag.TextSelectableByMouse)
            cf_l.addWidget(self.cf_url_lbl)
            cf_l.addStretch(1)
            self.tabs.addTab(t_cf, "🌐 Cloudflare Tunnel")

            # --- Tab 4: OpenVPN & SSH/SOCKS5 Tunnels ---
            t_ov = QWidget()
            ov_l = QVBoxLayout(t_ov)
            ov_l.setSpacing(8)
            ov_r1 = QHBoxLayout()
            ov_r1.addWidget(QLabel("OpenVPN Profile:"))
            self.ov_combo = QComboBox()
            self.ov_combo.setMinimumWidth(200)
            btn_ov_imp = QPushButton("📂 IMPORT .OVPN")
            btn_ov_imp.clicked.connect(self._import_ovpn)
            btn_ov_up = QPushButton("▶ CONNECT OVPN")
            btn_ov_up.setObjectName("primaryBtn")
            btn_ov_up.clicked.connect(lambda: self._run_cli(["ovpn-up", self.ov_combo.currentText()]))
            btn_ov_dn = QPushButton("⏹ STOP OVPN")
            btn_ov_dn.setObjectName("dangerBtn")
            btn_ov_dn.clicked.connect(lambda: self._run_cli(["ovpn-down"]))
            ov_r1.addWidget(self.ov_combo, 1)
            ov_r1.addWidget(btn_ov_imp)
            ov_r1.addWidget(btn_ov_up)
            ov_r1.addWidget(btn_ov_dn)
            ov_l.addLayout(ov_r1)

            ov_r2 = QHBoxLayout()
            ov_r2.addWidget(QLabel("SSH SOCKS5 Tunnel:"))
            self.ssh_host = QLineEdit()
            self.ssh_host.setPlaceholderText("user@your-vps-host")
            self.ssh_port = QLineEdit("1080")
            self.ssh_port.setFixedWidth(72)
            btn_ssh_up = QPushButton("▶ OPEN SOCKS5")
            btn_ssh_up.clicked.connect(lambda: self._run_cli(["ssh-socks", self.ssh_host.text().strip(), self.ssh_port.text().strip() or "1080"], timeout=20))
            btn_ssh_dn = QPushButton("⏹ CLOSE SSH")
            btn_ssh_dn.setObjectName("dangerBtn")
            btn_ssh_dn.clicked.connect(lambda: self._run_cli(["ssh-stop"]))
            ov_r2.addWidget(self.ssh_host, 1)
            ov_r2.addWidget(QLabel("Port:"))
            ov_r2.addWidget(self.ssh_port)
            ov_r2.addWidget(btn_ssh_up)
            ov_r2.addWidget(btn_ssh_dn)
            ov_l.addLayout(ov_r2)
            ov_l.addStretch(1)
            self.tabs.addTab(t_ov, "🔐 OpenVPN & SSH Tunnels")

            root.addWidget(self.tabs, 1)

            # Live Masked Event Console
            lbl_log = QLabel("LIVE VPN & TUNNEL ACTIVITY LOG (REAL IP STRICTLY MASKED AS 'YOUR IP'):")
            lbl_log.setStyleSheet("font-size:10px;font-weight:700;")
            root.addWidget(lbl_log)
            self.log_box = QTextEdit()
            self.log_box.setReadOnly(True)
            self.log_box.setFixedHeight(145)
            root.addWidget(self.log_box)

            self._apply_live_theme(force=True)
            self._poll_busy = False
            self.t_poll = QTimer(self)
            self.t_poll.timeout.connect(self._tick)
            self.t_poll.start(8000)
            self._refresh_async()

        def _apply_live_theme(self, force: bool = False):
            mt = theme_mtime()
            if not force and mt == self._theme_mt:
                return
            self._theme_mt = mt
            pal = load_live_theme()
            p, s, bg, bg2, fg = pal["primary"], pal["secondary"], pal["bg"], pal["bg2"], pal["font"]
            self.setStyleSheet(f"""
                QWidget {{ background: {bg}; color: {fg}; font-family: 'JetBrains Mono', monospace; font-size: 11px; }}
                QFrame#statusCard {{ background: {bg2}; border: 1px solid {p}; border-left: 3px solid {s}; border-radius: 5px; }}
                QLabel#cardTitle {{ color: {p}; font-size: 9px; font-weight: 800; letter-spacing: 0.5px; }}
                QLabel#cardVal {{ color: {fg}; font-size: 10px; font-weight: 700; }}
                QTabWidget::pane {{ border: 1px solid {p}; background: {bg2}; border-radius: 5px; padding: 6px; }}
                QTabBar::tab {{ background: {bg}; color: {fg}; border: 1px solid {pal['dim']}; padding: 6px 12px; margin-right: 3px; border-top-left-radius: 4px; border-top-right-radius: 4px; }}
                QTabBar::tab:selected {{ background: {bg2}; color: {s}; border-color: {p}; font-weight: 800; }}
                QPushButton {{ background: {bg}; color: {p}; border: 1px solid {p}; border-radius: 4px; padding: 5px 10px; font-weight: 700; }}
                QPushButton:hover {{ background: {hex_to_rgba(p, 48)}; color: #ffffff; border-color: {s}; }}
                QPushButton#primaryBtn {{ background: {hex_to_rgba(s, 45)}; color: {s}; border-color: {s}; }}
                QPushButton#dangerBtn {{ background: rgba(255,42,95,45); color: #ff6b8b; border-color: #ff2a5f; }}
                QLineEdit, QComboBox, QTextEdit {{ background: {bg}; color: {fg}; border: 1px solid {p}; border-radius: 4px; padding: 4px 6px; }}
            """)
            self.title_lbl.setStyleSheet(f"color:{p};font-size:13px;font-weight:800;letter-spacing:0.8px;")

        def _tick(self):
            if self.isMinimized() or not self.isVisible():
                return
            self._apply_live_theme()
            self._refresh_async()

        def _open_anon(self):
            if Path("/usr/local/bin/cyber-anonymous-gui").exists():
                subprocess.Popen(["/usr/local/bin/cyber-anonymous-gui"], start_new_session=True)

        def _import_wg(self):
            wg_home = Path.home() / "WireGuard-Configs"
            wg_home.mkdir(parents=True, exist_ok=True)
            start_dir = str(wg_home if any(wg_home.glob("*.conf")) else (Path.home() / "Downloads" if (Path.home() / "Downloads").exists() else Path.home()))
            fp, _ = QFileDialog.getOpenFileName(
                self,
                "Select Complete WireGuard Profile (.conf) — Drop configs in ~/WireGuard-Configs or Downloads",
                start_dir,
                "WireGuard Config (*.conf);;All Files (*)",
            )
            if fp:
                self._run_cli(["wg-import", fp])

        def _paste_wg_conf(self):
            dlg = QDialog(self)
            dlg.setWindowTitle("Paste / Create WireGuard .conf (Root Protected 0600)")
            dlg.resize(620, 420)
            lay = QVBoxLayout(dlg)
            name_row = QHBoxLayout()
            name_row.addWidget(QLabel("Profile Name (no .conf):"))
            name_in = QLineEdit("wg0")
            name_row.addWidget(name_in, 1)
            lay.addLayout(name_row)
            lay.addWidget(QLabel("Paste full WireGuard [Interface] & [Peer] configuration below:"))
            ed = QPlainTextEdit()
            ed.setPlaceholderText(
                "[Interface]\nPrivateKey = <your-private-key>\nAddress = 10.2.0.2/32\nDNS = 1.1.1.1\n\n"
                "[Peer]\nPublicKey = <server-public-key>\nAllowedIPs = 0.0.0.0/0\nEndpoint = vpn.example.com:51820\nPersistentKeepalive = 25"
            )
            lay.addWidget(ed, 1)
            btns = QDialogButtonBox(QDialogButtonBox.StandardButton.Save | QDialogButtonBox.StandardButton.Cancel)
            btns.accepted.connect(dlg.accept)
            btns.rejected.connect(dlg.reject)
            lay.addWidget(btns)
            if dlg.exec() == QDialog.DialogCode.Accepted:
                raw = ed.toPlainText().strip()
                prof = (name_in.text().strip() or "wg0").replace(".conf", "")
                if raw:
                    import tempfile
                    tmp = tempfile.NamedTemporaryFile("w", suffix=".conf", delete=False, encoding="utf-8")
                    tmp.write(raw + "\n")
                    tmp.close()
                    self._run_cli(["wg-paste", prof, tmp.name])

        def _import_ovpn(self):
            fp, _ = QFileDialog.getOpenFileName(self, "Select OpenVPN Profile (.ovpn/.conf)", str(Path.home()), "OpenVPN Profile (*.ovpn *.conf);;All Files (*)")
            if fp:
                self._run_cli(["ovpn-import", fp])

        def _run_cf_token(self):
            tok = self.cf_tok.text().strip()
            if tok:
                self.cf_tok.clear()
                self._run_cli(["cf-token", tok], timeout=25)

        def _run_cli(self, args: list[str], timeout: int = 45):
            self.log_box.append(f">>> Running: cyberdeck-vpn {args[0]} ...")
            def _worker():
                try:
                    cmd = ["sudo", "-n", VPN_CLI] + args
                    res = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
                    out = (res.stdout or res.stderr or "").strip()
                    self.sig.cmd_done.emit(out[-1200:] if out else f"[OK] {args[0]} completed")
                except Exception as exc:
                    self.sig.cmd_done.emit(f"[ERROR] {exc}")
                self._probe_once()
            threading.Thread(target=_worker, daemon=True).start()

        def _on_cmd_done(self, text: str):
            # Strip ANSI codes for clean GUI console output
            import re
            clean = re.sub(r"\x1b\[[0-9;]*m", "", text)
            if clean:
                self.log_box.append(clean)

        def _probe_once(self):
            if self._poll_busy:
                return
            self._poll_busy = True
            try:
                subprocess.run(["sudo", "-n", VPN_CLI, "json"], capture_output=True, text=True, timeout=6, check=False)
                if STATUS_JSON.exists():
                    data = json.loads(STATUS_JSON.read_text(encoding="utf-8", errors="ignore"))
                    self.sig.status_ready.emit(data)
            except Exception:
                pass
            finally:
                self._poll_busy = False

        def _refresh_async(self):
            threading.Thread(target=self._probe_once, daemon=True).start()

        def _apply_status(self, d: dict):
            pal = load_live_theme()
            s_col = pal["secondary"]
            self.summary_pill.setText(f"● {d.get('summary', 'STANDBY')}")
            self.summary_pill.setStyleSheet(
                f"color:{s_col if d.get('any_active') else '#ffd166'};"
                f"border:1px solid {s_col if d.get('any_active') else '#ffd166'};"
                "font-size:10px;font-weight:800;padding:3px 10px;border-radius:4px;"
            )

            wg = d.get("wireguard") or {}
            if wg.get("active") and wg.get("interfaces"):
                i0 = wg["interfaces"][0]
                self.status_cards["wireguard"].setText(f"● ACTIVE ({i0['iface']})\n{i0['ip']} · ↓{i0['rx']} ↑{i0['tx']}")
            else:
                self.status_cards["wireguard"].setText(f"○ STANDBY\n{len(wg.get('profiles', []))} profile(s)")

            cw = d.get("cloudwarp") or {}
            if cw.get("active"):
                self.status_cards["cloudwarp"].setText(f"● {cw.get('state', 'CONNECTED')}\n{cw.get('detail') or cw.get('mode')}")
            else:
                self.status_cards["cloudwarp"].setText(f"○ {cw.get('state', 'STANDBY')}\n1.1.1.1 WARP")

            cf = d.get("cf_tunnel") or {}
            if cf.get("active"):
                self.status_cards["cf_tunnel"].setText(f"● LIVE TUNNEL\n{cf.get('url', 'ACTIVE')[:32]}")
                self.cf_url_lbl.setText(f"Active Tunnel URL: {cf.get('url', 'RUNNING')}  ->  {cf.get('target', 'local')}")
            else:
                self.status_cards["cf_tunnel"].setText("○ STANDBY\ncloudflared ready")
                self.cf_url_lbl.setText("Active Tunnel URL: STANDBY")

            ov = d.get("openvpn") or {}
            oth = d.get("other_vpns") or []
            if ov.get("active") and ov.get("interfaces"):
                i0 = ov["interfaces"][0]
                self.status_cards["openvpn"].setText(f"● ACTIVE ({i0['iface']})\n{i0['ip']} · ↓{i0['rx']} ↑{i0['tx']}")
            elif oth:
                self.status_cards["openvpn"].setText(f"● {oth[0]['iface'].upper()}\n{oth[0]['ip']}")
            else:
                self.status_cards["openvpn"].setText(f"○ STANDBY\n{len(ov.get('profiles', []))} .ovpn profile(s)")

            tuns = list(d.get("ssh_tunnels") or [])
            if d.get("tor_active"):
                tuns.append("TOR SHIELD")
            self.status_cards["ssh_tunnels"].setText(f"● {' · '.join(tuns[:2])}" if tuns else "○ STANDBY\nSSH / SOCKS5")

            # Sync profile dropdowns cleanly without resetting selection
            cur_wg = self.wg_combo.currentText()
            wprofs = [p for p in (wg.get("profiles") or []) if p != "cloudwarp"]
            if wprofs != [self.wg_combo.itemText(i) for i in range(self.wg_combo.count())]:
                self.wg_combo.clear()
                self.wg_combo.addItems(wprofs or ["wg0"])
                if cur_wg in wprofs:
                    self.wg_combo.setCurrentText(cur_wg)

            cur_ov = self.ov_combo.currentText()
            oprofs = list(ov.get("profiles") or [])
            if oprofs != [self.ov_combo.itemText(i) for i in range(self.ov_combo.count())]:
                self.ov_combo.clear()
                self.ov_combo.addItems(oprofs or ["(import .ovpn)"])
                if cur_ov in oprofs:
                    self.ov_combo.setCurrentText(cur_ov)

            evts = d.get("events") or []
            if evts and not self.log_box.toPlainText().strip():
                self.log_box.setPlainText("\n".join(evts))

    app = QApplication(sys.argv)
    app.setApplicationName("cyberdeck-vpn")
    app.setDesktopFileName("cyberdeck-vpn")
    from PyQt6.QtGui import QIcon
    for _ic in ("/usr/share/pixmaps/cyberdeckos-logo.png", "/usr/share/pixmaps/cyberdeckos-logo.svg"):
        if os.path.isfile(_ic):
            app.setWindowIcon(QIcon(_ic))
            break
    win = CyberDeckVpnHub()
    if not app.windowIcon().isNull():
        win.setWindowIcon(app.windowIcon())
    win.show()
    return app.exec()


if __name__ == "__main__":
    sys.exit(run_gui())
