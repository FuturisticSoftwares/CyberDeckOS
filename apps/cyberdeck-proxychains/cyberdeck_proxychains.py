#!/usr/bin/env python3
"""
28 ProxyChains-NG Studio & CLI Manager v1.0.0 — CyberDeckOS PROFESSIONAL v2.4.2
Kali / Parrot Security-Class Multi-Hop Proxychaining Suite (proxychains4 / proxychains-ng)
Built by FuturisticSoftwares (Cabin Castle / Team White Hat)

- Manages /etc/proxychains4.conf (and /etc/proxychains.conf symlink) cleanly
- Supports dynamic_chain, strict_chain, random_chain (with chain_len), round_robin_chain
- Enforces proxy_dns (Zero Real-ISP DNS Leak) + remote_dns_subnet 224
- Pre-configured with local Tor SOCKS5 (127.0.0.1:9050) + unlimited custom SOCKS5/SOCKS4/HTTP hops
- 1-click Live Chain Exit IP Test & App Launcher (CyberBrowser, Konsole, Nmap -sT -Pn, CyberTrace)
"""
import argparse
import json
import os
import re
import shutil
import socket
import subprocess
import sys
import tempfile

APP_VERSION = "1.1.0"
CONF_PATH = "/etc/proxychains4.conf"
CONF_LINK = "/etc/proxychains.conf"
ANON_RELAY_POOL = "/run/cyber-anonymous/proxy_pool.json"
VALID_MODES = ("dynamic_chain", "strict_chain", "random_chain", "round_robin_chain")
VALID_PROTOS = ("socks5", "socks4", "http")


def run_root(cmd: list[str], input_text: str | None = None, timeout: int = 12) -> tuple[int, str, str]:
    full = cmd if os.geteuid() == 0 else ["sudo", "-n", *cmd]
    try:
        p = subprocess.run(full, input=input_text, capture_output=True, text=True, timeout=timeout)
        return p.returncode, p.stdout, p.stderr
    except Exception as exc:
        return 1, "", str(exc)


def find_proxychains_bin() -> str:
    for b in ("proxychains4", "proxychains-ng", "proxychains"):
        path = shutil.which(b)
        if path:
            return path
    return "proxychains4"


def parse_conf(path: str = CONF_PATH) -> dict:
    cfg = {
        "mode": "dynamic_chain",
        "chain_len": 2,
        "proxy_dns": True,
        "quiet_mode": True,
        "tcp_read_time_out": 15000,
        "tcp_connect_time_out": 8000,
        "proxies": [{"proto": "socks5", "host": "127.0.0.1", "port": 9050, "user": "", "pass": ""}],
    }
    target = path if os.path.isfile(path) else (CONF_LINK if os.path.isfile(CONF_LINK) else "")
    if not target:
        return cfg
    try:
        with open(target, "r", encoding="utf-8", errors="ignore") as fh:
            lines = fh.readlines()
    except OSError:
        return cfg

    in_list = False
    proxies = []
    cfg["proxy_dns"] = False
    cfg["quiet_mode"] = False
    for raw in lines:
        ln = raw.strip()
        if not ln or ln.startswith("#"):
            continue
        if ln.lower() == "[proxylist]":
            in_list = True
            continue
        if not in_list:
            if ln in VALID_MODES:
                cfg["mode"] = ln
            elif ln == "proxy_dns":
                cfg["proxy_dns"] = True
            elif ln == "quiet_mode":
                cfg["quiet_mode"] = True
            elif ln.startswith("chain_len"):
                m = re.search(r"(\d+)", ln)
                if m:
                    cfg["chain_len"] = max(1, min(10, int(m.group(1))))
            elif ln.startswith("tcp_read_time_out"):
                m = re.search(r"(\d+)", ln)
                if m:
                    cfg["tcp_read_time_out"] = int(m.group(1))
            elif ln.startswith("tcp_connect_time_out"):
                m = re.search(r"(\d+)", ln)
                if m:
                    cfg["tcp_connect_time_out"] = int(m.group(1))
        else:
            parts = ln.split()
            if len(parts) >= 3 and parts[0].lower() in VALID_PROTOS and parts[2].isdigit():
                proxies.append({
                    "proto": parts[0].lower(),
                    "host": parts[1],
                    "port": int(parts[2]),
                    "user": parts[3] if len(parts) >= 4 else "",
                    "pass": parts[4] if len(parts) >= 5 else "",
                })
    if proxies:
        cfg["proxies"] = proxies
    return cfg


def render_conf(cfg: dict) -> str:
    mode = cfg.get("mode", "dynamic_chain")
    if mode not in VALID_MODES:
        mode = "dynamic_chain"
    lines = [
        "# =============================================================================",
        "# CyberDeckOS PROFESSIONAL v2.4.2 — ProxyChains-NG Configuration",
        "# Kali / Parrot Security-Grade Multi-Hop Proxychaining + Zero DNS Leak",
        "# Managed by: 28 ProxyChains-NG Studio (`cyberdeck proxychains`)",
        "# =============================================================================",
        "",
    ]
    for m in VALID_MODES:
        lines.append(m if m == mode else f"# {m}")
    if mode == "random_chain":
        lines.append(f"chain_len = {max(1, int(cfg.get('chain_len', 2)))}")
    else:
        lines.append(f"# chain_len = {max(1, int(cfg.get('chain_len', 2)))}")
    lines += [
        "",
        "quiet_mode" if cfg.get("quiet_mode", True) else "# quiet_mode",
        "proxy_dns" if cfg.get("proxy_dns", True) else "# proxy_dns",
        "remote_dns_subnet 224",
        f"tcp_read_time_out {int(cfg.get('tcp_read_time_out', 15000))}",
        f"tcp_connect_time_out {int(cfg.get('tcp_connect_time_out', 8000))}",
        "",
        "# Keep localhost / LAN loopback reachable for CyberWorld 3D & Local Ollama AI",
        "localnet 127.0.0.0/255.0.0.0",
        "localnet ::1/128",
        "",
        "[ProxyList]",
    ]
    proxies = cfg.get("proxies") or [{"proto": "socks5", "host": "127.0.0.1", "port": 9050, "user": "", "pass": ""}]
    for p in proxies:
        row = f"{p['proto']} {p['host']} {int(p['port'])}"
        if p.get("user"):
            row += f" {p['user']}"
            if p.get("pass"):
                row += f" {p['pass']}"
        lines.append(row)
    lines.append("")
    return "\n".join(lines)


def write_conf(cfg: dict) -> tuple[bool, str]:
    text = render_conf(cfg)
    rc, _out, err = run_root(["tee", CONF_PATH], input_text=text)
    if rc != 0:
        return False, err or "Failed writing /etc/proxychains4.conf"
    run_root(["chmod", "0644", CONF_PATH])
    run_root(["ln", "-sf", CONF_PATH, CONF_LINK])
    return True, f"Saved {CONF_PATH} ({cfg.get('mode')}, {len(cfg.get('proxies', []))} hop(s), proxy_dns={'ON' if cfg.get('proxy_dns') else 'OFF'})"


def ensure_tor_if_needed(cfg: dict):
    needs_tor = any(p.get("host") in ("127.0.0.1", "localhost") and int(p.get("port", 0)) == 9050 for p in (cfg.get("proxies") or []))
    if not needs_tor:
        return
    try:
        with socket.create_connection(("127.0.0.1", 9050), timeout=0.35):
            return
    except OSError:
        run_root(["systemctl", "start", "tor@default"], timeout=10)
        run_root(["systemctl", "start", "tor"], timeout=10)


def test_proxychain() -> dict:
    cfg = parse_conf()
    ensure_tor_if_needed(cfg)
    pc_bin = find_proxychains_bin()
    if not shutil.which(pc_bin):
        return {"ok": False, "error": "proxychains4 is not installed yet — run 'cyberdeck-update all' or 'sudo apt install proxychains4'."}
    try:
        raw = subprocess.check_output(
            [pc_bin, "-q", "curl", "-fsSL", "--max-time", "14", "https://ipwho.is/"],
            stderr=subprocess.PIPE, text=True, timeout=18,
        )
        geo = json.loads(raw)
        tor_chk = {}
        try:
            tr = subprocess.check_output(
                [pc_bin, "-q", "curl", "-fsSL", "--max-time", "10", "https://check.torproject.org/api/ip"],
                stderr=subprocess.DEVNULL, text=True, timeout=14,
            )
            tor_chk = json.loads(tr)
        except Exception:
            pass
        conn = geo.get("connection") or {}
        return {
            "ok": True,
            "mode": cfg.get("mode"),
            "proxy_dns": cfg.get("proxy_dns"),
            "hops": len(cfg.get("proxies") or []),
            "exit_ip": geo.get("ip") or tor_chk.get("IP") or "Unknown",
            "is_tor": bool(tor_chk.get("IsTor")),
            "country": geo.get("country") or "Unknown",
            "city": geo.get("city") or "",
            "isp": conn.get("isp") or conn.get("org") or "Unknown ISP",
            "asn": f"AS{conn['asn']}" if conn.get("asn") else "",
        }
    except Exception as exc:
        return {"ok": False, "error": f"Chain test failed (verify Tor or proxy hops are reachable): {exc}"}


def load_verified_anon_relays() -> list[dict]:
    if not os.path.isfile(ANON_RELAY_POOL):
        return []
    try:
        data = json.loads(open(ANON_RELAY_POOL, "r", encoding="utf-8").read())
        relays = data.get("relays") if isinstance(data, dict) else (data if isinstance(data, list) else [])
        out = []
        for r in relays[:6]:
            proto = str(r.get("proto") or "socks5").lower()
            addr = str(r.get("addr") or "")
            if proto in VALID_PROTOS and ":" in addr:
                h, p = addr.rsplit(":", 1)
                if p.isdigit():
                    out.append({"proto": proto, "host": h, "port": int(p), "user": "", "pass": ""})
        return out
    except Exception:
        return []


def launch_gui():
    from PyQt6.QtCore import QThread, pyqtSignal
    from PyQt6.QtGui import QIcon
    from PyQt6.QtWidgets import (
        QApplication, QCheckBox, QComboBox, QHBoxLayout, QLabel, QLineEdit,
        QListWidget, QMainWindow, QPushButton, QSpinBox, QTextEdit, QVBoxLayout, QWidget,
    )

    class TestThread(QThread):
        done = pyqtSignal(dict)
        def run(self):
            self.done.emit(test_proxychain())

    class ProxyChainsWindow(QMainWindow):
        def __init__(self):
            super().__init__()
            self.setWindowTitle(f"28 ProxyChains-NG Studio v{APP_VERSION} — CyberDeckOS PROFESSIONAL")
            self.resize(980, 700)
            self.cfg = parse_conf()
            self.setStyleSheet("""
                QMainWindow, QWidget { background: #040b14; color: #dcf6ff; font-family: 'JetBrains Mono', monospace; }
                QLineEdit, QComboBox, QSpinBox, QListWidget, QTextEdit {
                    background: #081526; border: 1px solid #1e6c88; border-radius: 6px; padding: 6px; color: #e8fcff;
                }
                QPushButton { background: #0b2438; border: 1px solid #2cd8ff; border-radius: 6px; padding: 7px 12px; color: #8af4ff; font-weight: bold; }
                QPushButton:hover { background: #143d5c; }
                QPushButton#ok { border-color: #2ef2a4; color: #8dffcf; background: #092c22; }
                QPushButton#danger { border-color: #ff4d6d; color: #ff99ad; background: #290b16; }
            """)

            root = QWidget()
            lay = QVBoxLayout(root)
            lay.setSpacing(8)

            hdr = QLabel("⛓ CYBERDECKOS PROXYCHAINS-NG STUDIO (KALI / PARROT MULTI-HOP ENGINE • ZERO DNS LEAK)")
            hdr.setStyleSheet("padding: 9px; background: #082b24; border: 1px solid #2ef2a4; border-radius: 6px; color: #7effc6; font-weight: bold;")
            lay.addWidget(hdr)

            # Chain Mode & DNS Leak Options
            opt_row = QHBoxLayout()
            opt_row.addWidget(QLabel("Chain Mode:"))
            self.mode_box = QComboBox()
            self.mode_box.addItems(list(VALID_MODES))
            self.mode_box.setCurrentText(self.cfg.get("mode", "dynamic_chain"))
            opt_row.addWidget(self.mode_box)
            opt_row.addWidget(QLabel("Random Len:"))
            self.len_spin = QSpinBox()
            self.len_spin.setRange(1, 10)
            self.len_spin.setValue(int(self.cfg.get("chain_len", 2)))
            opt_row.addWidget(self.len_spin)
            self.dns_chk = QCheckBox("proxy_dns (Zero DNS Leak)")
            self.dns_chk.setChecked(bool(self.cfg.get("proxy_dns", True)))
            opt_row.addWidget(self.dns_chk)
            self.quiet_chk = QCheckBox("quiet_mode")
            self.quiet_chk.setChecked(bool(self.cfg.get("quiet_mode", True)))
            opt_row.addWidget(self.quiet_chk)
            opt_row.addStretch(1)
            lay.addLayout(opt_row)

            # ProxyList Manager
            lay.addWidget(QLabel("[ProxyList] Multi-Hop Chain Order (Top -> Bottom):"))
            self.list_w = QListWidget()
            lay.addWidget(self.list_w, 1)

            add_row = QHBoxLayout()
            self.proto_box = QComboBox()
            self.proto_box.addItems(["socks5", "socks4", "http"])
            self.host_in = QLineEdit()
            self.host_in.setPlaceholderText("Proxy IP / Host (e.g. 127.0.0.1)")
            self.port_in = QLineEdit()
            self.port_in.setPlaceholderText("Port (e.g. 9050)")
            self.port_in.setFixedWidth(100)
            self.user_in = QLineEdit()
            self.user_in.setPlaceholderText("User (optional)")
            self.pass_in = QLineEdit()
            self.pass_in.setPlaceholderText("Pass (optional)")
            self.pass_in.setEchoMode(QLineEdit.EchoMode.Password)
            btn_add = QPushButton("+ Add Hop")
            btn_add.setObjectName("ok")
            btn_add.clicked.connect(self.add_hop)
            btn_del = QPushButton("Remove Selected")
            btn_del.setObjectName("danger")
            btn_del.clicked.connect(self.remove_hop)
            add_row.addWidget(self.proto_box)
            add_row.addWidget(self.host_in, 2)
            add_row.addWidget(self.port_in)
            add_row.addWidget(self.user_in, 1)
            add_row.addWidget(self.pass_in, 1)
            add_row.addWidget(btn_add)
            add_row.addWidget(btn_del)
            lay.addLayout(add_row)

            # Quick Presets & Actions
            pre_row = QHBoxLayout()
            b_tor = QPushButton("+ Tor Local (127.0.0.1:9050)")
            b_tor.clicked.connect(lambda: self.quick_add("socks5", "127.0.0.1", 9050))
            b_ssh = QPushButton("+ SSH SOCKS5 (:1080)")
            b_ssh.clicked.connect(lambda: self.quick_add("socks5", "127.0.0.1", 1080))
            b_imp = QPushButton("Import Verified Anon Relays")
            b_imp.clicked.connect(self.import_relays)
            b_save = QPushButton("SAVE /etc/proxychains4.conf")
            b_save.setObjectName("ok")
            b_save.clicked.connect(self.save_cfg)
            b_test = QPushButton("⚡ TEST CHAIN & LIVE EXIT IP")
            b_test.setObjectName("ok")
            b_test.clicked.connect(self.run_test)
            pre_row.addWidget(b_tor)
            pre_row.addWidget(b_ssh)
            pre_row.addWidget(b_imp)
            pre_row.addWidget(b_save)
            pre_row.addWidget(b_test)
            lay.addLayout(pre_row)

            # 1-Click App Runner through ProxyChains
            run_row = QHBoxLayout()
            self.cmd_in = QLineEdit()
            self.cmd_in.setPlaceholderText("Run any Linux command through ProxyChains (e.g. nmap -sT -Pn -F target.com or curl https://ipwho.is/)")
            b_run = QPushButton("🚀 RUN VIA PROXYCHAINS")
            b_run.setObjectName("ok")
            b_run.clicked.connect(self.run_custom_cmd)
            b_term = QPushButton("🖥 Proxied Terminal")
            b_term.clicked.connect(lambda: self.launch_via_pc(["konsole", "-e", "bash", "-c", f"{find_proxychains_bin()} bash -l"]))
            b_cb = QPushButton("🌐 Proxied CyberBrowser")
            b_cb.clicked.connect(self.launch_proxied_browser)
            run_row.addWidget(self.cmd_in, 1)
            run_row.addWidget(b_run)
            run_row.addWidget(b_term)
            run_row.addWidget(b_cb)
            lay.addLayout(run_row)

            self.out = QTextEdit()
            self.out.setReadOnly(True)
            self.out.setFixedHeight(170)
            self.out.setPlainText(
                f"ProxyChains-NG Studio v{APP_VERSION} Ready — Config: {CONF_PATH}\n"
                "CLI Usage:\n"
                "  proxychains4 curl https://ipwho.is/\n"
                "  proxychains4 nmap -sT -Pn -top-ports 100 <authorized-target>\n"
                "  cyberdeck proxychains test | mode dynamic | add socks5 <ip> <port> | run <cmd>\n"
            )
            lay.addWidget(self.out)

            self.refresh_list()
            self.setCentralWidget(root)

        def refresh_list(self):
            self.list_w.clear()
            for i, p in enumerate(self.cfg.get("proxies") or [], 1):
                auth = f"  [auth: {p['user']}]" if p.get("user") else ""
                self.list_w.addItem(f"HOP {i:02d}  |  {p['proto'].upper():6s}  {p['host']}:{p['port']}{auth}")

        def quick_add(self, proto, host, port):
            existing = self.cfg.setdefault("proxies", [])
            if any(p["proto"] == proto and p["host"] == host and int(p["port"]) == int(port) for p in existing):
                self.out.append(f"[INFO] Hop {proto.upper()} {host}:{port} is already in [ProxyList] (duplicates skipped to prevent loops).")
                return
            if host == "127.0.0.1" and int(port) == 1080:
                try:
                    with socket.create_connection(("127.0.0.1", 1080), timeout=0.25):
                        pass
                except OSError:
                    self.out.append("[TIP] No SSH SOCKS5 tunnel is listening on 127.0.0.1:1080 yet. Open one in '23 VPN Hub -> OpenVPN & SSH Tunnels' first!")
            existing.append({"proto": proto, "host": host, "port": int(port), "user": "", "pass": ""})
            self.refresh_list()

        def launch_proxied_browser(self):
            self.save_cfg()
            ensure_tor_if_needed(self.cfg)
            hops = self.cfg.get("proxies") or []
            env = os.environ.copy()
            # Chromium/QtWebEngine breaks under LD_PRELOAD proxychains4 — pass clean native proxy flags instead!
            if hops:
                p0 = hops[0]
                scheme = "socks5" if p0["proto"] == "socks5" else ("socks4" if p0["proto"] == "socks4" else "http")
                extra = f"--proxy-server={scheme}://{p0['host']}:{p0['port']} --host-resolver-rules=MAP * ~NOTFOUND , EXCLUDE 127.0.0.1"
                env["QTWEBENGINE_CHROMIUM_FLAGS"] = (env.get("QTWEBENGINE_CHROMIUM_FLAGS", "") + " " + extra).strip()
            subprocess.Popen(["/usr/local/bin/cyberbrowser"], env=env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
            self.out.append("[LAUNCH] Started CyberBrowser with native Zero-DNS-Leak SOCKS5/HTTP proxy flags (zero Chromium LD_PRELOAD crash)!")

        def add_hop(self):
            h = self.host_in.text().strip()
            pt = self.port_in.text().strip()
            if not h or not pt.isdigit():
                self.out.append("[WARN] Enter a valid proxy host/IP and numeric port.")
                return
            self.cfg.setdefault("proxies", []).append({
                "proto": self.proto_box.currentText(),
                "host": h,
                "port": int(pt),
                "user": self.user_in.text().strip(),
                "pass": self.pass_in.text().strip(),
            })
            self.host_in.clear()
            self.port_in.clear()
            self.user_in.clear()
            self.pass_in.clear()
            self.refresh_list()

        def remove_hop(self):
            row = self.list_w.currentRow()
            if row >= 0 and row < len(self.cfg.get("proxies", [])):
                self.cfg["proxies"].pop(row)
                self.refresh_list()

        def import_relays(self):
            relays = load_verified_anon_relays()
            if not relays:
                self.out.append("[INFO] No scanned relays found yet. Run 'cyber-anonymous proxy-scan' first to discover zero-leak relays via Tor.")
                return
            self.cfg.setdefault("proxies", []).extend(relays)
            self.refresh_list()
            self.out.append(f"[OK] Imported {len(relays)} verified Tor-scanned relay hop(s). Click SAVE to apply.")

        def save_cfg(self):
            # Deduplicate identical consecutive/duplicate hops automatically
            dedup, seen = [], set()
            for p in self.cfg.get("proxies") or []:
                k = (p["proto"], p["host"], int(p["port"]))
                if k not in seen:
                    seen.add(k)
                    dedup.append(p)
            self.cfg["proxies"] = dedup or [{"proto": "socks5", "host": "127.0.0.1", "port": 9050, "user": "", "pass": ""}]
            self.refresh_list()
            self.cfg["mode"] = self.mode_box.currentText()
            self.cfg["chain_len"] = self.len_spin.value()
            self.cfg["proxy_dns"] = self.dns_chk.isChecked()
            self.cfg["quiet_mode"] = self.quiet_chk.isChecked()
            ok, msg = write_conf(self.cfg)
            self.out.append(f"[{'OK' if ok else 'ERR'}] {msg}")

        def run_test(self):
            self.save_cfg()
            self.out.append("[TEST] Verifying multi-hop ProxyChains-NG live exit IP & Tor status...")
            self.worker = TestThread()
            self.worker.done.connect(self.on_test_done)
            self.worker.start()

        def on_test_done(self, r: dict):
            if r.get("ok"):
                self.out.append(
                    f"[PASS] EXIT IP: {r['exit_ip']} | {r['city']}, {r['country']} | ISP: {r['isp']} ({r['asn']}) | "
                    f"Tor Verified: {'YES' if r['is_tor'] else 'NO'} | Mode: {r['mode']} | Hops: {r['hops']} | proxy_dns: {r['proxy_dns']}"
                )
            else:
                self.out.append(f"[FAIL] {r.get('error')}")

        def launch_via_pc(self, cmd_list: list[str]):
            self.save_cfg()
            ensure_tor_if_needed(self.cfg)
            subprocess.Popen(cmd_list, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            self.out.append(f"[LAUNCH] Started: {' '.join(cmd_list)}")

        def run_custom_cmd(self):
            raw_cmd = self.cmd_in.text().strip()
            if not raw_cmd:
                return
            self.save_cfg()
            ensure_tor_if_needed(self.cfg)
            pc = find_proxychains_bin()
            subprocess.Popen(["konsole", "--hold", "-e", "bash", "-c", f"{pc} {raw_cmd}"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            self.out.append(f"[RUN] Konsole launched: {pc} {raw_cmd}")

    app = QApplication(sys.argv)
    app.setDesktopFileName("cyberdeck-proxychains")
    for _ic in ("/usr/share/pixmaps/cyberdeckos-logo.png", "/usr/share/icons/hicolor/scalable/apps/cyberdeckos-logo.svg"):
        if os.path.isfile(_ic):
            app.setWindowIcon(QIcon(_ic))
            break
    win = ProxyChainsWindow()
    win.setWindowIcon(app.windowIcon())
    win.show()
    sys.exit(app.exec())


def main():
    parser = argparse.ArgumentParser(description="28 ProxyChains-NG Studio & CLI — CyberDeckOS PROFESSIONAL")
    sub = parser.add_subparsers(dest="cmd")
    sub.add_parser("gui", help="Open ProxyChains-NG Holographic Studio GUI")
    sub.add_parser("status", help="Show active /etc/proxychains4.conf summary")
    sub.add_parser("test", help="Verify live chained exit IP through proxychains4")
    sub.add_parser("reset", help="Reset to clean Kali/Parrot-grade Tor dynamic_chain + proxy_dns")
    p_mode = sub.add_parser("mode", help="Set chain mode (dynamic|strict|random|round_robin)")
    p_mode.add_argument("value", choices=["dynamic", "strict", "random", "round_robin", *VALID_MODES])
    p_add = sub.add_parser("add", help="Append a proxy hop to /etc/proxychains4.conf")
    p_add.add_argument("proto", choices=list(VALID_PROTOS))
    p_add.add_argument("host")
    p_add.add_argument("port", type=int)
    p_add.add_argument("user", nargs="?", default="")
    p_add.add_argument("password", nargs="?", default="")
    p_run = sub.add_parser("run", help="Run any command through proxychains4")
    p_run.add_argument("args", nargs=argparse.REMAINDER)

    args = parser.parse_args()
    if args.cmd == "gui" or (args.cmd is None and os.environ.get("DISPLAY")):
        launch_gui()
        return
    if args.cmd in (None, "status"):
        print(json.dumps(parse_conf(), indent=2))
        return
    if args.cmd == "reset":
        ok, msg = write_conf({
            "mode": "dynamic_chain",
            "chain_len": 2,
            "proxy_dns": True,
            "quiet_mode": True,
            "tcp_read_time_out": 15000,
            "tcp_connect_time_out": 8000,
            "proxies": [{"proto": "socks5", "host": "127.0.0.1", "port": 9050, "user": "", "pass": ""}],
        })
        print(msg)
        sys.exit(0 if ok else 1)
    if args.cmd == "mode":
        cfg = parse_conf()
        v = args.value if args.value.endswith("_chain") else f"{args.value}_chain"
        cfg["mode"] = v
        ok, msg = write_conf(cfg)
        print(msg)
        sys.exit(0 if ok else 1)
    if args.cmd == "add":
        cfg = parse_conf()
        cfg.setdefault("proxies", []).append({
            "proto": args.proto, "host": args.host, "port": args.port, "user": args.user, "pass": args.password
        })
        ok, msg = write_conf(cfg)
        print(msg)
        sys.exit(0 if ok else 1)
    if args.cmd == "test":
        print(json.dumps(test_proxychain(), indent=2))
        return
    if args.cmd == "run":
        cmd_args = [a for a in (args.args or []) if a != "--"]
        if not cmd_args:
            print("Usage: cyberdeck proxychains run <command> [args...]")
            sys.exit(1)
        cfg = parse_conf()
        ensure_tor_if_needed(cfg)
        os.execvp(find_proxychains_bin(), [find_proxychains_bin(), *cmd_args])


if __name__ == "__main__":
    main()
