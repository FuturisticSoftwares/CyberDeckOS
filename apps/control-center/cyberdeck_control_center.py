#!/usr/bin/env python3
"""
=============================================================================
FS-ControlCenter v1.0.0 — CyberDeckOS Unified Holographic Control Center
Platform   : CyberDeckOS PROFESSIONAL (KDE Plasma 6 / Native PyQt6)
Backend    : D-Bus (com.futuristicsoftwares.cyberdeckos) + Native CLI Engine
Pages      :
  1. Dashboard          — Live CPU/RAM Sparkline, ISA Level, Quick Mode Toggles
  2. Gaming & Proton    — Gaming Mode, Handheld Mode, Proton-GE, DXVK, MangoHUD
  3. Cyber Security     — Security Mode, 12-Point KSPP Audit, SHA-256 Seal, Tor
  4. System Optimizer   — Full Optimizer, CPU Governor, ZRAM, SSD TRIM, GPU Mgr
  5. Kernel Profiles    — FS-HybridKernel / FS-GamingKernel / FS-SecurityKernel
  6. Repo & Updates     — Channel Switcher (stable/gaming-edge/testing) & Sync
  7. Logs & Diagnostics — Live /var/log/cyberdeck, CyberConky & Hardware Logs
=============================================================================
"""

import json
import os
import shutil
import subprocess
import sys
import threading
from collections import deque
from pathlib import Path

if sys.platform.startswith("linux") and not os.environ.get("QT_QPA_PLATFORM"):
    disp = os.environ.get("DISPLAY", "")
    if disp and disp.startswith(":"):
        snum = disp[1:].split(".")[0]
        if Path(f"/tmp/.X11-unix/X{snum}").exists():
            os.environ["QT_QPA_PLATFORM"] = "xcb"
    elif os.environ.get("WAYLAND_DISPLAY"):
        os.environ["QT_QPA_PLATFORM"] = "wayland"

APP_VERSION = "3.2.0"
THEME_STATE_PATH = Path.home() / ".config" / "cyberdeck-theme.conf"
_PREV_CPU = [0, 0]


def read_theme_full() -> dict:
    pal = {
        "primary": "#38ecff", "secondary": "#6aff9c", "theme": "cryo-cyan",
        "bg": "#030914", "bg2": "#051020", "font": "#dff6ff", "title_bg": "#051224",
    }
    try:
        if THEME_STATE_PATH.exists():
            for ln in THEME_STATE_PATH.read_text(encoding="utf-8", errors="ignore").splitlines():
                if "=" in ln:
                    k, v = ln.split("=", 1)
                    k, v = k.strip(), v.strip()
                    if not v:
                        continue
                    if k == "PRIMARY_HEX": pal["primary"] = v
                    elif k == "SECONDARY_HEX": pal["secondary"] = v
                    elif k == "CYBERDECK_THEME": pal["theme"] = v
                    elif k == "BG_HEX": pal["bg"] = v
                    elif k == "BG2_HEX": pal["bg2"] = v
                    elif k == "FONT_HEX": pal["font"] = v
                    elif k == "TITLE_BG_HEX": pal["title_bg"] = v
    except Exception:
        pass
    return pal


def read_theme_palette() -> tuple[str, str, str]:
    p = read_theme_full()
    return p["primary"], p["secondary"], p["theme"]


def sample_cpu_ram() -> tuple[float, float]:
    cpu_pct = 0.0
    mem_pct = 0.0
    try:
        parts = [int(x) for x in Path("/proc/stat").read_text().splitlines()[0].split()[1:8]]
        idle = parts[3] + parts[4]
        total = sum(parts)
        dt = max(1, total - _PREV_CPU[0])
        di = idle - _PREV_CPU[1]
        if _PREV_CPU[0] > 0:
            cpu_pct = max(0.0, min(100.0, (1.0 - di / dt) * 100.0))
        _PREV_CPU[0], _PREV_CPU[1] = total, idle
    except Exception:
        pass
    try:
        info = {}
        for ln in Path("/proc/meminfo").read_text().splitlines():
            k, v = ln.split(":", 1)
            info[k.strip()] = int(v.strip().split()[0])
        tot = max(1, info.get("MemTotal", 1))
        avail = info.get("MemAvailable", info.get("MemFree", 0))
        mem_pct = max(0.0, min(100.0, ((tot - avail) / tot) * 100.0))
    except Exception:
        pass
    return cpu_pct, mem_pct


def read_backend_state() -> dict:
    st = {
        "gaming": False,
        "gaming_profile": "balanced",
        "security": False,
        "kernel_profile": "FS-HybridKernel",
        "kernel_ver": os.uname().release if hasattr(os, "uname") else "Linux",
        "governor": "auto",
        "channel": "stable",
        "cpu_level": "x86-64",
        "cpu_model": "Detecting...",
        "handheld": "desktop",
    }
    try:
        gp = Path("/run/cyberdeck-modes/gaming.json")
        if gp.exists():
            d = json.loads(gp.read_text(encoding="utf-8"))
            st["gaming"] = bool(d.get("active", False))
            st["gaming_profile"] = str(d.get("profile", "balanced"))
    except Exception:
        pass
    try:
        sp = Path("/run/cyberdeck-modes/security.json")
        if sp.exists():
            d = json.loads(sp.read_text(encoding="utf-8"))
            st["security"] = bool(d.get("active", False))
    except Exception:
        pass
    try:
        kp = Path("/etc/cyberdeck/kernel-profile.conf")
        if kp.exists():
            for ln in kp.read_text(encoding="utf-8", errors="ignore").splitlines():
                if ln.startswith("CYBERDECK_KERNEL_PROFILE="):
                    st["kernel_profile"] = ln.split("=", 1)[1].strip()
    except Exception:
        pass
    try:
        rp = Path("/etc/cyberdeck/repo-channel.conf")
        if rp.exists():
            for ln in rp.read_text(encoding="utf-8", errors="ignore").splitlines():
                if ln.startswith("CYBERDECK_REPO_CHANNEL="):
                    st["channel"] = ln.split("=", 1)[1].strip().strip('"')
    except Exception:
        pass
    try:
        gf = Path("/sys/devices/system/cpu/cpu0/cpufreq/scaling_governor")
        if gf.exists():
            st["governor"] = gf.read_text(encoding="utf-8").strip()
    except Exception:
        pass
    try:
        if Path("/usr/local/bin/cyberdeck-cpu-arch").exists():
            r = subprocess.run(["/usr/local/bin/cyberdeck-cpu-arch", "--json"], capture_output=True, text=True, timeout=5)
            if r.returncode == 0 and r.stdout.strip().startswith("{"):
                cd = json.loads(r.stdout.strip())
                st["cpu_level"] = cd.get("level", "x86-64")
                st["cpu_model"] = cd.get("model", "CPU")
                st["handheld"] = cd.get("handheld", "desktop")
    except Exception:
        pass
    return st


def run_gui() -> int:
    from PyQt6.QtCore import QObject, QPointF, QRectF, Qt, QTimer, pyqtSignal
    from PyQt6.QtGui import QColor, QFont, QLinearGradient, QPainter, QPainterPath, QPen
    from PyQt6.QtWidgets import (
        QApplication,
        QCheckBox,
        QFrame,
        QGridLayout,
        QHBoxLayout,
        QLabel,
        QListWidget,
        QMainWindow,
        QPlainTextEdit,
        QPushButton,
        QStackedWidget,
        QVBoxLayout,
        QWidget,
    )

    class CmdSignals(QObject):
        done = pyqtSignal(str, int, str)

    class TelemetrySparkline(QWidget):
        """Real-time animated dual CPU + RAM holographic telemetry graph."""
        def __init__(self, c1: str, c2: str):
            super().__init__()
            self.c1 = QColor(c1)
            self.c2 = QColor(c2)
            self.cpu_hist = deque([0.0] * 60, maxlen=60)
            self.ram_hist = deque([0.0] * 60, maxlen=60)
            self.setFixedHeight(118)

        def set_colors(self, c1: str, c2: str):
            self.c1 = QColor(c1)
            self.c2 = QColor(c2)
            self.update()

        def push(self, cpu: float, ram: float):
            self.cpu_hist.append(cpu)
            self.ram_hist.append(ram)
            self.update()

        def paintEvent(self, _evt):
            p = QPainter(self)
            p.setRenderHint(QPainter.RenderHint.Antialiasing)
            w, h = self.width(), self.height()
            p.fillRect(0, 0, w, h, QColor(3, 10, 20))
            p.setPen(QPen(QColor(self.c1.red(), self.c1.green(), self.c1.blue(), 45), 1))
            for y in (int(h * 0.25), int(h * 0.5), int(h * 0.75)):
                p.drawLine(0, y, w, y)
            p.drawRect(0, 0, w - 1, h - 1)

            def draw_series(vals, col: QColor):
                if len(vals) < 2:
                    return
                path = QPainterPath()
                dx = (w - 8) / max(1, len(vals) - 1)
                for idx, v in enumerate(vals):
                    x = 4 + idx * dx
                    y = (h - 8) - (max(0.0, min(100.0, v)) / 100.0) * (h - 26)
                    if idx == 0:
                        path.moveTo(x, y)
                    else:
                        path.lineTo(x, y)
                p.setPen(QPen(col, 2.0))
                p.drawPath(path)

            draw_series(list(self.ram_hist), self.c2)
            draw_series(list(self.cpu_hist), self.c1)

            p.setFont(QFont("JetBrains Mono", 9, QFont.Weight.Bold))
            p.setPen(self.c1)
            p.drawText(QRectF(10, 4, 240, 18), Qt.AlignmentFlag.AlignLeft, f"CPU LIVE: {self.cpu_hist[-1]:.1f}%")
            p.setPen(self.c2)
            p.drawText(QRectF(w - 220, 4, 210, 18), Qt.AlignmentFlag.AlignRight, f"RAM LIVE: {self.ram_hist[-1]:.1f}%")
            p.end()

    class ControlCenterWindow(QMainWindow):
        def __init__(self):
            super().__init__()
            self.setWindowTitle(f"FS-ControlCenter v{APP_VERSION} // CyberDeckOS Performance, Gaming & Security")
            self.resize(1120, 700)
            self.c1, self.c2, self.tname = read_theme_palette()
            self.sig = CmdSignals()
            self.sig.done.connect(self._on_cmd_done)
            self.state = read_backend_state()

            root = QWidget()
            self.setCentralWidget(root)
            outer = QVBoxLayout(root)
            outer.setContentsMargins(0, 0, 0, 0)
            outer.setSpacing(0)

            # Top Brand Bar
            hdr = QFrame()
            hdr.setObjectName("topHdr")
            hdr.setFixedHeight(44)
            hl = QHBoxLayout(hdr)
            hl.setContentsMargins(14, 0, 14, 0)
            title = QLabel(f"◈ FS-CONTROLCENTER v{APP_VERSION}  //  CYBERDECK OS BACKEND ENGINE")
            title.setStyleSheet("font-size: 13px; font-weight: 900; letter-spacing: 1px;")
            self.hdr_badge = QLabel("HYBRID KERNEL // READY")
            self.hdr_badge.setStyleSheet("font-size: 10px; font-weight: 700;")
            hl.addWidget(title)
            hl.addStretch(1)
            hl.addWidget(self.hdr_badge)
            outer.addWidget(hdr)

            # Body Split: Sidebar + Stack + Console Output Drawer
            body = QHBoxLayout()
            body.setContentsMargins(8, 8, 8, 8)
            body.setSpacing(8)

            self.nav = QListWidget()
            self.nav.setFixedWidth(215)
            for item in (
                "◈  Dashboard",
                "🎮  Gaming & Proton",
                "🛡  Cyber Security",
                "⚡  System Optimizer",
                "🧬  Kernel Profiles",
                "📦  Repo & Updates",
                "📋  Logs & Diagnostics",
                "✨  Transitions & HUD",
            ):
                self.nav.addItem(item)
            self.nav.setCurrentRow(0)
            self.nav.currentRowChanged.connect(lambda idx: self.stack.setCurrentIndex(idx))
            body.addWidget(self.nav)

            right_col = QVBoxLayout()
            right_col.setSpacing(8)
            self.stack = QStackedWidget()
            right_col.addWidget(self.stack, 3)

            self.console = QPlainTextEdit()
            self.console.setReadOnly(True)
            self.console.setFixedHeight(160)
            self.console.setPlainText("[FS-ControlCenter] Backend ready. Existing Holographic HUD UI remains untouched.")
            right_col.addWidget(self.console, 1)

            body.addLayout(right_col, 1)
            outer.addLayout(body, 1)

            self._build_pages()
            self._apply_style()
            self._refresh_state_ui()

            self.t_live = QTimer(self)
            self.t_live.timeout.connect(self._tick_telemetry)
            self.t_live.start(1000)

        def _card(self, heading: str) -> tuple[QFrame, QVBoxLayout]:
            f = QFrame()
            f.setObjectName("hudCard")
            vl = QVBoxLayout(f)
            vl.setContentsMargins(12, 10, 12, 10)
            vl.setSpacing(8)
            lbl = QLabel(heading)
            lbl.setObjectName("cardHdr")
            vl.addWidget(lbl)
            return f, vl

        def _build_pages(self):
            # --- Page 0: Dashboard ---
            p0 = QWidget()
            v0 = QVBoxLayout(p0)
            v0.setSpacing(8)

            c_stat, l_stat = self._card("◈ LIVE SYSTEM & HARDWARE PROFILE")
            self.dash_info = QLabel("Detecting CPU ISA, kernel profile & modes...")
            self.dash_info.setWordWrap(True)
            l_stat.addWidget(self.dash_info)
            self.spark = TelemetrySparkline(self.c1, self.c2)
            l_stat.addWidget(self.spark)
            v0.addWidget(c_stat)

            c_tog, l_tog = self._card("◈ INSTANT SUBSYSTEM TOGGLES (ZERO UI OVERWRITE)")
            g = QGridLayout()
            self.chk_gaming = QCheckBox("🎮 GAMING MODE (Performance Governor, Hugepages, PipeWire 128q, GameMode)")
            self.chk_security = QCheckBox("🛡 CYBER SECURITY MODE (KSPP Kernel Lock, UFW Firewall, AppArmor, Sandbox)")
            self.chk_gaming.clicked.connect(lambda checked: self._run_priv("Gaming Mode", ["/usr/local/bin/cyberdeck-gaming-mode", "on" if checked else "off"]))
            self.chk_security.clicked.connect(lambda checked: self._run_priv("Security Mode", ["/usr/local/bin/cyberdeck-security-mode", "on" if checked else "off"]))
            g.addWidget(self.chk_gaming, 0, 0)
            g.addWidget(self.chk_security, 1, 0)
            l_tog.addLayout(g)
            v0.addWidget(c_tog)
            v0.addStretch(1)
            self.stack.addWidget(p0)

            # --- Page 1: Gaming & Proton ---
            p1 = QWidget()
            v1 = QVBoxLayout(p1)
            c1, l1 = self._card("🎮 GAMING MODE, HANDHELD & OPTIMIZED FS-PROTON")
            l1.addWidget(QLabel("Boosts CPU/GPU clocks, enables Hugepages & vm.max_map_count, lowers PipeWire latency (~2.6ms), and installs GE-Proton + DXVK + MangoHUD."))
            row1 = QHBoxLayout()
            b_gon = QPushButton("▶ GAMING MODE ON")
            b_goff = QPushButton("■ GAMING MODE OFF")
            b_ghh = QPushButton("🕹 HANDHELD MODE (DECK / ALLY)")
            b_gon.clicked.connect(lambda: self._run_priv("Gaming ON", ["/usr/local/bin/cyberdeck-gaming-mode", "on"]))
            b_goff.clicked.connect(lambda: self._run_priv("Gaming OFF", ["/usr/local/bin/cyberdeck-gaming-mode", "off"]))
            b_ghh.clicked.connect(lambda: self._run_priv("Handheld Mode", ["/usr/local/bin/cyberdeck-gaming-mode", "handheld"]))
            for b in (b_gon, b_goff, b_ghh):
                row1.addWidget(b)
            l1.addLayout(row1)

            row2 = QHBoxLayout()
            b_pge = QPushButton("⬇ INSTALL LATEST PROTON-GE")
            b_pwrap = QPushButton("⚙ CONFIGURE STEAM + MANGOHUD")
            b_pstat = QPushButton("ℹ PROTON STATUS")
            b_pbuild = QPushButton("🔨 CUSTOM CPU-TUNED PROTON")
            b_pge.clicked.connect(lambda: self._launch_konsole("INSTALL PROTON-GE", "/usr/local/bin/cyberdeck-proton install-ge"))
            b_pwrap.clicked.connect(lambda: self._run_user("Configure Steam", ["/usr/local/bin/cyberdeck-proton", "configure-steam"]))
            b_pstat.clicked.connect(lambda: self._run_user("Proton Status", ["/usr/local/bin/cyberdeck-proton", "status"]))
            b_pbuild.clicked.connect(lambda: self._launch_konsole("CUSTOM PROTON BUILDER", "/usr/local/bin/cyberdeck-proton build-custom"))
            for b in (b_pge, b_pwrap, b_pstat, b_pbuild):
                row2.addWidget(b)
            l1.addLayout(row2)
            v1.addWidget(c1)

            c1b, l1b = self._card("🛰 BUILT-IN STEAM SUITE, SANDBOX & 30-FEED HOLOGRAPHIC TELEMETRY")
            self.steam_tele_lbl = QLabel("Telemetry JSON root: /var/lib/cyberdeckos/*.json (30 live feeds)")
            self.steam_tele_lbl.setWordWrap(True)
            l1b.addWidget(self.steam_tele_lbl)
            row3 = QHBoxLayout()
            b_st_inst = QPushButton("⬇ INSTALL STEAM (i386 + GAMEMODE)")
            b_st_run = QPushButton("🎮 LAUNCH STEAM")
            b_st_sbx = QPushButton("🛡 STEAM FIREJAIL SANDBOX")
            b_st_rep = QPushButton("🔧 SELF-HEAL STEAM")
            b_st_tel = QPushButton("📡 REFRESH 30 JSON FEEDS")
            b_st_inst.clicked.connect(lambda: self._launch_konsole("INSTALL STEAM + GAMEMODE", "sudo /usr/local/bin/cyberdeck-install-steam"))
            b_st_run.clicked.connect(lambda: subprocess.Popen(["/usr/local/bin/cyberdeck-steam", "--fix-white"], start_new_session=True) if Path("/usr/local/bin/cyberdeck-steam").exists() else self._log("[INFO] Run INSTALL STEAM or cyberdeck-update first."))
            b_st_sbx.clicked.connect(lambda: subprocess.Popen(["/usr/local/bin/cyberdeck-steam-sandbox"], start_new_session=True) if Path("/usr/local/bin/cyberdeck-steam-sandbox").exists() else self._log("[INFO] Steam sandbox not installed yet."))
            b_st_rep.clicked.connect(lambda: self._run_priv("Steam Self-Heal", ["/usr/local/bin/cyberdeck-steam-repair", "--cloud-sync"]))
            b_st_tel.clicked.connect(lambda: self._run_priv("Steam 30-Feed Telemetry", ["/usr/local/bin/cyberdeck-steam-telemetry", "--all", "--full"]))
            for b in (b_st_inst, b_st_run, b_st_sbx, b_st_rep, b_st_tel):
                row3.addWidget(b)
            l1b.addLayout(row3)
            v1.addWidget(c1b)
            v1.addStretch(1)
            self.stack.addWidget(p1)

            # --- Page 2: Cyber Security ---
            p2 = QWidget()
            v2 = QVBoxLayout(p2)
            c2, l2 = self._card("🛡 CYBER SECURITY MODE, KSPP KERNEL & ANTI-TAMPER SEAL")
            l2.addWidget(QLabel("Enforces KSPP kernel locks (kptr=2, ptrace=2, BPF lock), UFW default-deny firewall, AppArmor, Firejail sandbox & SHA-256 anti-tamper manifest."))
            r2a = QHBoxLayout()
            b_son = QPushButton("🛡 SECURITY MODE ON")
            b_aud = QPushButton("✓ 12-POINT KSPP AUDIT")
            b_ver = QPushButton("🔐 VERIFY SHA-256 SEAL")
            b_anon = QPushButton("🧅 ANONYMOUS TOR MODE")
            b_son.clicked.connect(lambda: self._run_priv("Security ON", ["/usr/local/bin/cyberdeck-security-mode", "on"]))
            b_aud.clicked.connect(lambda: self._run_priv("KSPP Audit", ["/usr/local/bin/cyberdeck-harden", "--audit"]))
            b_ver.clicked.connect(lambda: self._run_priv("SHA-256 Verify", ["/usr/local/bin/cyberdeck-harden", "--verify"]))
            b_anon.clicked.connect(lambda: subprocess.Popen(["/usr/local/bin/cyber-anonymous-gui"], start_new_session=True) if Path("/usr/local/bin/cyber-anonymous-gui").exists() else self._log("cyber-anonymous-gui not found."))
            for b in (b_son, b_aud, b_ver, b_anon):
                r2a.addWidget(b)
            l2.addLayout(r2a)
            v2.addWidget(c2)

            c2b, l2b = self._card("🔥 ADAPTIVE FIREWALL AUTO-RULES & ISOLATED SANDBOXES")
            l2b.addWidget(QLabel("Switch dynamic UFW firewall rules (Standard / Public-WiFi / VPN-Only / Air-Gap Lockdown) or launch Firejail-isolated sessions."))
            r2b = QHBoxLayout()
            for fw_mode in ("Standard", "Public-WiFi", "VPN-Only", "Lockdown"):
                bf = QPushButton(f"FW: {fw_mode.upper()}")
                bf.clicked.connect(lambda _c=False, m=fw_mode: self._run_priv(f"Firewall {m}", ["/usr/local/bin/cyberdeck-firewall-auto", "mode", m]))
                r2b.addWidget(bf)
            l2b.addLayout(r2b)
            r2c = QHBoxLayout()
            b_sb_b = QPushButton("🌐 SANDBOX BROWSER (FIREJAIL)")
            b_sb_a = QPushButton("🧪 AIR-GAPPED ANALYSIS SHELL")
            b_cc_t = QPushButton("💠 CYBERCONKY: HOLO-RINGS")
            b_sb_b.clicked.connect(lambda: subprocess.Popen(["/usr/local/bin/cyberdeck-sandbox-browser"], start_new_session=True) if Path("/usr/local/bin/cyberdeck-sandbox-browser").exists() else self._log("Run 11 Update CyberDeck first."))
            b_sb_a.clicked.connect(lambda: self._launch_konsole("AIR-GAPPED ANALYSIS SANDBOX", "/usr/local/bin/cyberdeck-sandbox-analysis"))
            b_cc_t.clicked.connect(lambda: subprocess.Popen(["/usr/local/bin/start-cyberconky", "holo-rings"], start_new_session=True) if Path("/usr/local/bin/start-cyberconky").exists() else self._log("start-cyberconky not installed yet."))
            for b in (b_sb_b, b_sb_a, b_cc_t):
                r2c.addWidget(b)
            l2b.addLayout(r2c)
            v2.addWidget(c2b)
            v2.addStretch(1)
            self.stack.addWidget(p2)

            # --- Page 3: System Optimizer ---
            p3 = QWidget()
            v3 = QVBoxLayout(p3)
            c3, l3 = self._card("⚡ MASTER SAFE SYSTEM OPTIMIZER (PRESERVES 100% OF PLASMA DESIGN)")
            l3.addWidget(QLabel("Tunes KWin EGL + Adaptive BufferSwap + LatencyControl=false (keeps all CyberDeckOS animations & transitions intact!), BFQ/NVMe I/O schedulers, vm.swappiness=10, Baloo OFF, trims bluetooth/avahi/cups, enables zstd ZRAM + Feral GameMode + CPU ISA flags."))
            r3a = QHBoxLayout()
            b_omast = QPushButton("🔥 MASTER SAFE BOOST (KEEP VISUALS)")
            b_ofast = QPushButton("⚡ FAST TUNING (BFQ / EGL / SWAP=10)")
            b_oboot = QPushButton("⏱ BOOT PROFILE (SYSTEMD-ANALYZE)")
            b_gpu = QPushButton("🖥 GPU DRIVER MANAGER")
            b_omast.clicked.connect(lambda: self._launch_konsole("CYBERDECK MASTER SAFE OPTIMIZER", "sudo /usr/local/bin/cyberdeckos-optimize.sh --master"))
            b_ofast.clicked.connect(lambda: self._run_priv("Fast Safe Optimize", ["/usr/local/bin/cyberdeck-optimize", "--fast"]))
            b_oboot.clicked.connect(lambda: self._run_user("Boot Speed Profile", ["/usr/local/bin/cyberdeck-optimize", "--boot-audit"]))
            b_gpu.clicked.connect(lambda: subprocess.Popen(["/usr/local/bin/cyberdeck-gpu-gui"], start_new_session=True) if Path("/usr/local/bin/cyberdeck-gpu-gui").exists() else self._run_user("GPU Detect", ["/usr/local/bin/cyberdeck-gpu-detect"]))
            for b in (b_omast, b_ofast, b_oboot, b_gpu):
                r3a.addWidget(b)
            l3.addLayout(r3a)
            r3b = QHBoxLayout()
            b_ofull = QPushButton("🚀 FULL GAMING + SEC OPTIMIZE")
            b_auto = QPushButton("⚙ AUTO-INSTALLER WIZARD")
            b_ofull.clicked.connect(lambda: self._launch_konsole("CYBERDECK FULL OPTIMIZER", "sudo /usr/local/bin/cyberdeck-optimize --all"))
            b_auto.clicked.connect(lambda: self._launch_konsole("FS-AUTO-INSTALLER", "sudo /usr/local/bin/cyberdeck-autoinstall --interactive"))
            for b in (b_ofull, b_auto):
                r3b.addWidget(b)
            l3.addLayout(r3b)
            v3.addWidget(c3)
            v3.addStretch(1)
            self.stack.addWidget(p3)

            # --- Page 4: Kernel Profiles ---
            p4 = QWidget()
            v4 = QVBoxLayout(p4)
            c4, l4 = self._card("🧬 KERNEL PROFILES (FS-HYBRID / FS-GAMING / FS-SECURITY)")
            l4.addWidget(QLabel("Switch live sysctl + GRUB boot kernel profiles, install Debian 13 PREEMPT_RT low-latency kernel, or build a CPU-specific ThinLTO + EEVDF/BORE kernel .deb."))
            r4a = QHBoxLayout()
            b_kh = QPushButton("⚖ FS-HYBRIDKERNEL")
            b_kg = QPushButton("🎮 FS-GAMINGKERNEL")
            b_ks = QPushButton("🛡 FS-SECURITYKERNEL")
            b_kh.clicked.connect(lambda: self._run_priv("FS-HybridKernel", ["/usr/local/bin/cyberdeck-kernel", "profile", "hybrid"]))
            b_kg.clicked.connect(lambda: self._run_priv("FS-GamingKernel", ["/usr/local/bin/cyberdeck-kernel", "profile", "gaming"]))
            b_ks.clicked.connect(lambda: self._run_priv("FS-SecurityKernel", ["/usr/local/bin/cyberdeck-kernel", "profile", "security"]))
            for b in (b_kh, b_kg, b_ks):
                r4a.addWidget(b)
            l4.addLayout(r4a)

            r4b = QHBoxLayout()
            b_kst = QPushButton("ℹ KERNEL STATUS")
            b_krt = QPushButton("⬇ INSTALL DEBIAN RT KERNEL")
            b_kbld = QPushButton("🔨 CUSTOM x86-64-v3/v4/ZEN4 BUILDER")
            b_kst.clicked.connect(lambda: self._run_user("Kernel Status", ["/usr/local/bin/cyberdeck-kernel", "status"]))
            b_krt.clicked.connect(lambda: self._launch_konsole("INSTALL PREEMPT_RT KERNEL", "sudo /usr/local/bin/cyberdeck-kernel install-rt"))
            b_kbld.clicked.connect(lambda: self._launch_konsole("CUSTOM KERNEL BUILDER", "/usr/local/bin/cyberdeck-kernel build-custom"))
            for b in (b_kst, b_krt, b_kbld):
                r4b.addWidget(b)
            l4.addLayout(r4b)
            v4.addWidget(c4)
            v4.addStretch(1)
            self.stack.addWidget(p4)

            # --- Page 5: Repo & Updates ---
            p5 = QWidget()
            v5 = QVBoxLayout(p5)
            c5, l5 = self._card("📦 FUTURISTICSOFTWARES CHANNELS & UNIVERSAL UPDATER")
            l5.addWidget(QLabel("Select update channel and sync all CyberDeckOS apps, themes, CyberExplorer, CyberConky, CyberBrowser & VirtualDisplay from GitHub."))
            r5a = QHBoxLayout()
            for ch in ("stable", "gaming-edge", "testing"):
                b = QPushButton(f"CHANNEL: {ch.upper()}")
                b.clicked.connect(lambda _c=False, c=ch: self._run_priv(f"Channel {c}", ["python3", "/usr/lib/cyberdeckos/cyberdeck-backend-daemon.py", "SwitchRepoChannel", c]))
                r5a.addWidget(b)
            l5.addLayout(r5a)
            b_upd = QPushButton("↻ RUN 1-CLICK AUTO-BOOTSTRAP GITHUB UPDATE")
            b_upd.clicked.connect(lambda: self._launch_konsole(
                "CYBERDECK 1-CLICK UPDATER",
                "curl -fsSL https://raw.githubusercontent.com/FuturisticSoftwares/CyberDeckOS/main/scripts/cyberdeck-update.sh | sudo tee /usr/local/bin/cyberdeck-update >/dev/null && sudo chmod +x /usr/local/bin/cyberdeck-update && /usr/local/bin/cyberdeck-update all --github-only --reexec",
            ))
            l5.addWidget(b_upd)
            v5.addWidget(c5)
            v5.addStretch(1)
            self.stack.addWidget(p5)

            # --- Page 6: Logs & Diagnostics ---
            p6 = QWidget()
            v6 = QVBoxLayout(p6)
            c6, l6 = self._card("📋 DIAGNOSTICS & SYSTEM LOG INSPECTOR")
            r6a = QHBoxLayout()
            b_lm = QPushButton("📜 MODES LOG")
            b_lc = QPushButton("📜 CYBERCONKY LOG")
            b_la = QPushButton("🧬 CPU & ISA INFO")
            b_lm.clicked.connect(lambda: self._show_file("/var/log/cyberdeck/modes.log"))
            b_lc.clicked.connect(lambda: self._show_file("/tmp/cyberconky.log"))
            b_la.clicked.connect(lambda: self._run_user("CPU Arch", ["/usr/local/bin/cyberdeck-cpu-arch"]))
            for b in (b_lm, b_lc, b_la):
                r6a.addWidget(b)
            l6.addLayout(r6a)
            v6.addWidget(c6)
            v6.addStretch(1)
            self.stack.addWidget(p6)

            # --- Page 7: AndroidOS-Style Application Transitions, Cursor Turbo & HUD Studio ---
            p7 = QWidget()
            v7 = QVBoxLayout(p7)
            c7a, l7a = self._card("✨ APPLICATION TRANSITION ANIMATIONS (ANDROID OS STYLE • LIVE KWIN RELOAD)")
            l7a.addWidget(QLabel("Select AndroidOS-style smooth window/app scale, glide, zoom, or zero-lag VirtualBox transition curves — applies instantly without reboot!"))
            g7 = QGridLayout()
            trans_presets = [
                ("📱 ANDROID SMOOTH (0.45x Scale+Glide)", "android-smooth"),
                ("⚡ ANDROID SNAPPY (0.22x Dev 0.5x)", "android-snappy"),
                ("🔮 ANDROID ZOOM + MAGIC LAMP (0.55x)", "android-zoom"),
                ("🌌 CYBER HUD 3D GLIDE (0.35x)", "hud-cyber-glide"),
                ("🚀 VIRTUALBOX VM-TURBO (0.12x)", "vm-turbo"),
                ("⚡ ZERO-MS INSTANT PRO (0.00x)", "zero-instant"),
            ]
            for idx, (blbl, bkey) in enumerate(trans_presets):
                bt = QPushButton(blbl)
                bt.clicked.connect(lambda _c=False, k=bkey, l=blbl: self._run_user(l, ["/usr/local/bin/cyberdeck-transitions", "set", k]))
                g7.addWidget(bt, idx // 2, idx % 2)
            l7a.addLayout(g7)
            v7.addWidget(c7a)

            c7b, l7b = self._card("🖱 CURSOR HYPER-SPEED, 21 NEON/HACKER THEMES & HUD ASSETS")
            l7b.addWidget(QLabel("Tune ultra-responsive cursor movement, switch 21 Neon / CyberNEON / Hacker / Cryo full-system themes, or browse transparent HUD borders, drawers & lower-thirds."))
            r7b = QHBoxLayout()
            b_cf = QPushButton("🖱 CURSOR HYPER-FAST (+0.40)")
            b_cn = QPushButton("🖱 CURSOR STANDARD")
            b_th = QPushButton("🎨 21 NEON / HACKER THEMES")
            b_hud = QPushButton("💠 BROWSE HUD ASSETS PACK")
            b_cf.clicked.connect(lambda: self._run_user("Cursor Hyper-Fast", ["/usr/local/bin/cyberdeck-transitions", "cursor-fast"]))
            b_cn.clicked.connect(lambda: self._run_user("Cursor Standard", ["/usr/local/bin/cyberdeck-transitions", "cursor-normal"]))
            b_th.clicked.connect(lambda: self._launch_konsole("CYBERDECK 21-THEME ENGINE", "/usr/local/bin/cyberdeck-theme"))
            b_hud.clicked.connect(lambda: subprocess.Popen(["/usr/local/bin/cyberdeck-explorer", "/usr/share/cyberdeckos/hud-overlays"], start_new_session=True) if Path("/usr/local/bin/cyberdeck-explorer").exists() else self._log("Browse /usr/share/cyberdeckos/hud-overlays"))
            for b in (b_cf, b_cn, b_th, b_hud):
                r7b.addWidget(b)
            l7b.addLayout(r7b)
            v7.addWidget(c7b)
            v7.addStretch(1)
            self.stack.addWidget(p7)

        def _log(self, msg: str):
            self.console.appendPlainText(msg.rstrip())
            sb = self.console.verticalScrollBar()
            sb.setValue(sb.maximum())

        def _show_file(self, path_str: str):
            p = Path(path_str)
            if p.exists():
                self._log(f"--- {path_str} ---\n" + p.read_text(encoding="utf-8", errors="ignore")[-2400:])
            else:
                self._log(f"[INFO] Log not created yet: {path_str}")

        def _launch_konsole(self, title: str, cmd: str):
            if shutil.which("konsole"):
                subprocess.Popen(["konsole", "--profile", "CyberDeckOS.profile", "--hold", "-p", f"tabtitle={title}", "-e", "bash", "-c", f"{cmd}; exec bash"], start_new_session=True)
                self._log(f"[OPENED] Interactive CyberTerminal -> {title}")
            else:
                self._log(f"Run in terminal: {cmd}")

        def _run_user(self, label: str, args: list[str]):
            self._log(f"[RUN] {label} -> {' '.join(args)}")
            def _w():
                try:
                    r = subprocess.run(args, capture_output=True, text=True, timeout=120)
                    out = ((r.stdout or "") + "\n" + (r.stderr or "")).strip()
                    self.sig.done.emit(label, r.returncode, out)
                except Exception as exc:
                    self.sig.done.emit(label, 1, str(exc))
            threading.Thread(target=_w, daemon=True).start()

        def _run_priv(self, label: str, args: list[str]):
            if os.geteuid() != 0:
                if shutil.which("sudo"):
                    # Try passwordless sudo first; fall back to pkexec GUI prompt if needed
                    chk = subprocess.run(["sudo", "-n", "true"], capture_output=True)
                    if chk.returncode == 0:
                        args = ["sudo", "-n"] + args
                    elif shutil.which("pkexec"):
                        args = ["pkexec"] + args
                    else:
                        args = ["sudo"] + args
            self._run_user(label, args)

        def _on_cmd_done(self, label: str, rc: int, out: str):
            tag = "OK" if rc == 0 else f"RC={rc}"
            self._log(f"[{tag}] {label}\n{out[-1800:]}")
            self.state = read_backend_state()
            self._refresh_state_ui()

        def _refresh_state_ui(self):
            s = self.state
            self.chk_gaming.blockSignals(True)
            self.chk_security.blockSignals(True)
            self.chk_gaming.setChecked(s["gaming"])
            self.chk_security.setChecked(s["security"])
            self.chk_gaming.blockSignals(False)
            self.chk_security.blockSignals(False)

            g_txt = f"ACTIVE ({s['gaming_profile']})" if s["gaming"] else "STANDBY"
            sec_txt = "ACTIVE (LOCKED)" if s["security"] else "BASELINE KSPP"
            self.hdr_badge.setText(f"{s['kernel_profile'].upper()}  •  ISA: {s['cpu_level'].upper()}  •  CHANNEL: {s['channel'].upper()}")
            self.dash_info.setText(
                f"CPU MODEL   : {s['cpu_model']}\n"
                f"TARGET ISA  : {s['cpu_level']}  |  DEVICE: {s['handheld'].upper()}  |  GOVERNOR: {s['governor'].upper()}\n"
                f"KERNEL      : {s['kernel_ver']}  ({s['kernel_profile']})\n"
                f"GAMING MODE : {g_txt}   |   SECURITY MODE: {sec_txt}"
            )

        def _tick_telemetry(self):
            c, m = sample_cpu_ram()
            self.spark.push(c, m)
            try:
                if THEME_STATE_PATH.exists():
                    mt = THEME_STATE_PATH.stat().st_mtime
                    if getattr(self, "_theme_mt", 0.0) != mt:
                        self._theme_mt = mt
                        self._apply_style()
            except Exception:
                pass

        def _apply_style(self):
            pal = read_theme_full()
            c1, c2 = pal["primary"], pal["secondary"]
            bg, bg2, fg, tbg = pal["bg"], pal["bg2"], pal["font"], pal["title_bg"]
            self.c1, self.c2 = c1, c2
            self.setStyleSheet(f"""
                QMainWindow, QWidget {{
                    background: {bg};
                    color: {fg};
                    font-family: 'JetBrains Mono', 'Fira Code', monospace;
                    font-size: 10.5px;
                }}
                QFrame#topHdr {{
                    background: {tbg};
                    border-bottom: 1.5px solid {c1};
                }}
                QFrame#hudCard {{
                    background: {bg2};
                    border: 1px solid {c1};
                    border-left: 3px solid {c2};
                    border-radius: 6px;
                }}
                QLabel#cardHdr {{
                    color: {c1};
                    font-weight: 800;
                    font-size: 11px;
                    letter-spacing: 0.6px;
                }}
                QListWidget {{
                    background: {bg2};
                    border: 1px solid {c1};
                    border-radius: 6px;
                    padding: 4px;
                    outline: 0;
                }}
                QListWidget::item {{
                    padding: 9px 10px;
                    border-radius: 4px;
                    margin: 2px 0;
                }}
                QListWidget::item:selected {{
                    background: {tbg};
                    color: {c2};
                    border: 1px solid {c2};
                    font-weight: 800;
                }}
                QPushButton {{
                    background: {bg2};
                    color: {fg};
                    border: 1px solid {c1};
                    border-radius: 4px;
                    padding: 7px 10px;
                    font-weight: 700;
                }}
                QPushButton:hover {{
                    background: {tbg};
                    border-color: {c2};
                    color: #ffffff;
                }}
                QCheckBox {{
                    spacing: 8px;
                    font-weight: 700;
                    color: {fg};
                    padding: 4px;
                }}
                QPlainTextEdit {{
                    background: {bg};
                    color: {c2};
                    border: 1px solid {c1};
                    border-radius: 5px;
                    font-size: 10px;
                }}
            """)

    app = QApplication(sys.argv)
    app.setApplicationName("cyberdeck-control-center")
    app.setDesktopFileName("cyberdeck-control-center")
    from PyQt6.QtGui import QIcon
    for _ic in ("/usr/share/pixmaps/cyberdeckos-logo.png", "/usr/share/pixmaps/cyberdeckos-logo.svg"):
        if os.path.isfile(_ic):
            app.setWindowIcon(QIcon(_ic))
            break
    w = ControlCenterWindow()
    if not app.windowIcon().isNull():
        w.setWindowIcon(app.windowIcon())
    w.show()
    return app.exec()


if __name__ == "__main__":
    sys.exit(run_gui())
