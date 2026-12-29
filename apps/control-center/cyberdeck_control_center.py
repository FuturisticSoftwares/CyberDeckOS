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

APP_VERSION = "3.3.0"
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


def _read_state_json_safe(path: Path) -> dict:
    """Resilient state JSON loader (tolerates legacy stray control chars in older state files)."""
    try:
        if not path.exists():
            return {}
        raw = path.read_text(encoding="utf-8", errors="ignore")
        try:
            return json.loads(raw)
        except Exception:
            # Collapse unexpected unescaped newlines inside quoted strings & parse
            import re
            fixed = re.sub(r'":\s*"([^"]*?)\n([^"]*?)"', lambda m: '": "' + m.group(1).strip() + '"', raw)
            try:
                return json.loads(fixed)
            except Exception:
                return {"active": ('"active": true' in raw.lower())}
    except Exception:
        return {}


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
    gd = _read_state_json_safe(Path("/run/cyberdeck-modes/gaming.json"))
    if gd:
        st["gaming"] = bool(gd.get("active", False))
        st["gaming_profile"] = str(gd.get("profile", "desktop-max"))
    sd = _read_state_json_safe(Path("/run/cyberdeck-modes/security.json"))
    if sd:
        st["security"] = bool(sd.get("active", False))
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
        QScrollArea,
        QSizePolicy,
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
            self.setWindowTitle(f"FS-ControlCenter v{APP_VERSION} // CyberDeckOS")
            self.setMinimumSize(760, 500)
            self.resize(900, 580)
            self.c1, self.c2, self.tname = read_theme_palette()
            self.sig = CmdSignals()
            self.sig.done.connect(self._on_cmd_done)
            self.state = read_backend_state()

            root = QWidget()
            self.setCentralWidget(root)
            outer = QVBoxLayout(root)
            outer.setContentsMargins(0, 0, 0, 0)
            outer.setSpacing(0)

            # Compact Top Brand Bar
            hdr = QFrame()
            hdr.setObjectName("topHdr")
            hdr.setFixedHeight(38)
            hl = QHBoxLayout(hdr)
            hl.setContentsMargins(12, 0, 12, 0)
            title = QLabel(f"◈ FS-CONTROLCENTER v{APP_VERSION}")
            title.setStyleSheet("font-size: 12px; font-weight: 900; letter-spacing: 0.8px;")
            self.hdr_badge = QLabel("HYBRID KERNEL • READY")
            self.hdr_badge.setStyleSheet("font-size: 9.5px; font-weight: 700;")
            hl.addWidget(title)
            hl.addStretch(1)
            hl.addWidget(self.hdr_badge)
            outer.addWidget(hdr)

            # Body Split: Compact Sidebar + Scrollable Stack + Compact Console Drawer
            body = QHBoxLayout()
            body.setContentsMargins(6, 6, 6, 6)
            body.setSpacing(6)

            self.nav = QListWidget()
            self.nav.setFixedWidth(168)
            for item in (
                "◈  Dashboard",
                "🎮  Gaming & Steam",
                "🛡  Cyber Security",
                "⚡  Optimizer",
                "🧬  Kernel",
                "📦  Updates",
                "📋  Logs & Info",
                "✨  Transitions",
            ):
                self.nav.addItem(item)
            self.nav.setCurrentRow(0)
            self.nav.currentRowChanged.connect(lambda idx: self.stack.setCurrentIndex(idx))
            body.addWidget(self.nav)

            right_col = QVBoxLayout()
            right_col.setSpacing(6)
            self.stack = QStackedWidget()
            self.stack.setSizePolicy(QSizePolicy.Policy.Ignored, QSizePolicy.Policy.Expanding)
            right_col.addWidget(self.stack, 3)

            self.console = QPlainTextEdit()
            self.console.setReadOnly(True)
            self.console.setFixedHeight(124)
            self.console.setPlainText(f"[FS-ControlCenter v{APP_VERSION}] Compact Backend Ready — Gaming & Cyber Security toggles live.")
            right_col.addWidget(self.console, 1)

            body.addLayout(right_col, 1)
            outer.addLayout(body, 1)

            self._build_pages()
            self._apply_style()
            self._refresh_state_ui()

            self.t_live = QTimer(self)
            self.t_live.timeout.connect(self._tick_telemetry)
            self.t_live.start(1000)

        def _wrap_scroll(self, inner: QWidget) -> QScrollArea:
            sa = QScrollArea()
            sa.setWidgetResizable(True)
            sa.setFrameShape(QFrame.Shape.NoFrame)
            sa.setHorizontalScrollBarPolicy(Qt.ScrollBarPolicy.ScrollBarAlwaysOff)
            sa.setWidget(inner)
            return sa

        def _desc(self, text: str) -> QLabel:
            lbl = QLabel(text)
            lbl.setWordWrap(True)
            return lbl

        def _grid_btns(self, buttons: list[QPushButton], cols: int = 2) -> QGridLayout:
            gl = QGridLayout()
            gl.setSpacing(6)
            for idx, b in enumerate(buttons):
                b.setSizePolicy(QSizePolicy.Policy.Expanding, QSizePolicy.Policy.Fixed)
                gl.addWidget(b, idx // cols, idx % cols)
            return gl

        def _card(self, heading: str) -> tuple[QFrame, QVBoxLayout]:
            f = QFrame()
            f.setObjectName("hudCard")
            vl = QVBoxLayout(f)
            vl.setContentsMargins(10, 8, 10, 8)
            vl.setSpacing(6)
            lbl = QLabel(heading)
            lbl.setObjectName("cardHdr")
            lbl.setWordWrap(True)
            vl.addWidget(lbl)
            return f, vl

        def _build_pages(self):
            # --- Page 0: Dashboard ---
            p0 = QWidget()
            v0 = QVBoxLayout(p0)
            v0.setContentsMargins(2, 2, 2, 2)
            v0.setSpacing(6)

            c_stat, l_stat = self._card("◈ LIVE SYSTEM & HARDWARE PROFILE")
            self.dash_info = self._desc("Detecting CPU ISA, kernel profile & modes...")
            l_stat.addWidget(self.dash_info)
            self.spark = TelemetrySparkline(self.c1, self.c2)
            self.spark.setFixedHeight(86)
            l_stat.addWidget(self.spark)
            v0.addWidget(c_stat)

            c_tog, l_tog = self._card("◈ INSTANT SUBSYSTEM TOGGLES (ZERO VISUAL LOSS)")
            g = QGridLayout()
            g.setSpacing(6)
            self.chk_gaming = QCheckBox("🎮 GAMING MODE (CPU Perf, GameMode, PipeWire 128q)")
            self.pill_gaming = QLabel("○ STANDBY")
            self.pill_gaming.setFixedWidth(96)
            self.pill_gaming.setAlignment(Qt.AlignmentFlag.AlignCenter)

            self.chk_security = QCheckBox("🛡 CYBER SECURITY MODE (KSPP Lock, UFW, AppArmor)")
            self.pill_security = QLabel("○ BASELINE")
            self.pill_security.setFixedWidth(96)
            self.pill_security.setAlignment(Qt.AlignmentFlag.AlignCenter)

            self.chk_gaming.clicked.connect(lambda checked: self._toggle_mode("gaming", checked))
            self.chk_security.clicked.connect(lambda checked: self._toggle_mode("security", checked))
            g.addWidget(self.chk_gaming, 0, 0)
            g.addWidget(self.pill_gaming, 0, 1)
            g.addWidget(self.chk_security, 1, 0)
            g.addWidget(self.pill_security, 1, 1)
            l_tog.addLayout(g)
            v0.addWidget(c_tog)
            v0.addStretch(1)
            self.stack.addWidget(self._wrap_scroll(p0))

            # --- Page 1: Gaming & Proton ---
            p1 = QWidget()
            v1 = QVBoxLayout(p1)
            v1.setContentsMargins(2, 2, 2, 2)
            v1.setSpacing(6)
            c1, l1 = self._card("🎮 GAMING MODE, HANDHELD & PROTON")
            l1.addWidget(self._desc("Boosts CPU/GPU clocks, sets vm.max_map_count & PipeWire 128q (~2.6ms), enables Feral GameMode, and manages Steam/Proton-GE."))
            b_gon = QPushButton("▶ GAMING MODE ON")
            b_goff = QPushButton("■ GAMING MODE OFF")
            b_ghh = QPushButton("🕹 HANDHELD MODE")
            b_pge = QPushButton("⬇ INSTALL PROTON-GE")
            b_pwrap = QPushButton("⚙ CONFIGURE STEAM")
            b_pstat = QPushButton("ℹ PROTON STATUS")
            b_gon.clicked.connect(lambda: self._toggle_mode("gaming", True))
            b_goff.clicked.connect(lambda: self._toggle_mode("gaming", False))
            b_ghh.clicked.connect(lambda: self._run_priv("Handheld Mode", ["/usr/local/bin/cyberdeck-gaming-mode", "handheld"]))
            b_pge.clicked.connect(lambda: self._launch_konsole("INSTALL PROTON-GE", "/usr/local/bin/cyberdeck-proton install-ge"))
            b_pwrap.clicked.connect(lambda: self._run_user("Configure Steam", ["/usr/local/bin/cyberdeck-proton", "configure-steam"]))
            b_pstat.clicked.connect(lambda: self._run_user("Proton Status", ["/usr/local/bin/cyberdeck-proton", "status"]))
            l1.addLayout(self._grid_btns([b_gon, b_goff, b_ghh, b_pge, b_pwrap, b_pstat], 2))
            v1.addWidget(c1)

            c1b, l1b = self._card("🛰 STEAM SUITE, i386 GAMEMODE & TELEMETRY")
            self.steam_tele_lbl = self._desc("Pre-configured Debian i386 multiarch + Feral GameMode. Click Install Steam to add Steam + 32/64-bit Vulkan.")
            l1b.addWidget(self.steam_tele_lbl)
            b_st_inst = QPushButton("⬇ INSTALL STEAM (i386 + GAMEMODE)")
            b_st_run = QPushButton("🎮 LAUNCH STEAM")
            b_st_sbx = QPushButton("🛡 STEAM SANDBOX")
            b_st_rep = QPushButton("🔧 SELF-HEAL STEAM")
            b_st_tel = QPushButton("📡 REFRESH 30 FEEDS")
            b_pbuild = QPushButton("🔨 CUSTOM PROTON")
            b_st_inst.clicked.connect(lambda: self._launch_konsole("INSTALL STEAM + GAMEMODE", "sudo /usr/local/bin/cyberdeck-install-steam"))
            b_st_run.clicked.connect(lambda: subprocess.Popen(["/usr/local/bin/cyberdeck-steam", "--fix-white"], start_new_session=True) if Path("/usr/local/bin/cyberdeck-steam").exists() else self._launch_konsole("STEAM", "steam"))
            b_st_sbx.clicked.connect(lambda: subprocess.Popen(["/usr/local/bin/cyberdeck-steam-sandbox"], start_new_session=True) if Path("/usr/local/bin/cyberdeck-steam-sandbox").exists() else self._log("[INFO] Run Install Steam or 11 Update CyberDeck first."))
            b_st_rep.clicked.connect(lambda: self._run_priv("Steam Self-Heal", ["/usr/local/bin/cyberdeck-steam-repair", "--cloud-sync"]))
            b_st_tel.clicked.connect(lambda: self._run_priv("Steam Telemetry", ["/usr/local/bin/cyberdeck-steam-telemetry", "--all", "--full"]))
            b_pbuild.clicked.connect(lambda: self._launch_konsole("CUSTOM PROTON", "/usr/local/bin/cyberdeck-proton build-custom"))
            l1b.addLayout(self._grid_btns([b_st_inst, b_st_run, b_st_sbx, b_st_rep, b_st_tel, b_pbuild], 2))
            v1.addWidget(c1b)
            v1.addStretch(1)
            self.stack.addWidget(self._wrap_scroll(p1))

            # --- Page 2: Cyber Security ---
            p2 = QWidget()
            v2 = QVBoxLayout(p2)
            v2.setContentsMargins(2, 2, 2, 2)
            v2.setSpacing(6)
            c2, l2 = self._card("🛡 CYBER SECURITY MODE, KSPP KERNEL & ANTI-TAMPER")
            l2.addWidget(self._desc("Enforces KSPP kernel locks (kptr=2, ptrace=2, rp_filter=1), UFW default-deny firewall, AppArmor, Firejail sandbox & SHA-256 verification."))
            b_son = QPushButton("🛡 SECURITY MODE ON")
            b_soff = QPushButton("○ BASELINE MODE")
            b_aud = QPushButton("✓ 12-POINT KSPP AUDIT")
            b_ver = QPushButton("🔐 VERIFY SHA-256 SEAL")
            b_anon = QPushButton("🧅 ANONYMOUS TOR MODE")
            b_leak = QPushButton("🔍 MY LEAK CHECK")
            b_son.clicked.connect(lambda: self._toggle_mode("security", True))
            b_soff.clicked.connect(lambda: self._toggle_mode("security", False))
            b_aud.clicked.connect(lambda: self._run_priv("KSPP Audit", ["/usr/local/bin/cyberdeck-harden", "--audit"]))
            b_ver.clicked.connect(lambda: self._run_priv("SHA-256 Verify", ["/usr/local/bin/cyberdeck-harden", "--verify"]))
            b_anon.clicked.connect(lambda: subprocess.Popen(["/usr/local/bin/cyber-anonymous-gui"], start_new_session=True) if Path("/usr/local/bin/cyber-anonymous-gui").exists() else self._log("cyber-anonymous-gui not found."))
            b_leak.clicked.connect(lambda: subprocess.Popen(["/usr/local/bin/cyberdeck-leakcheck"], start_new_session=True) if Path("/usr/local/bin/cyberdeck-leakcheck").exists() else self._log("cyberdeck-leakcheck not found."))
            l2.addLayout(self._grid_btns([b_son, b_soff, b_aud, b_ver, b_anon, b_leak], 2))
            v2.addWidget(c2)

            c2b, l2b = self._card("🔥 ADAPTIVE FIREWALL & ISOLATED SANDBOXES")
            l2b.addWidget(self._desc("Switch dynamic UFW firewall profiles or launch Firejail-isolated analysis sessions."))
            fw_btns = []
            for fw_mode in ("Standard", "Public-WiFi", "VPN-Only", "Lockdown"):
                bf = QPushButton(f"FW: {fw_mode.upper()}")
                bf.clicked.connect(lambda _c=False, m=fw_mode: self._run_priv(f"Firewall {m}", ["/usr/local/bin/cyberdeck-firewall-auto", "mode", m]))
                fw_btns.append(bf)
            b_sb_b = QPushButton("🌐 SANDBOX BROWSER")
            b_sb_a = QPushButton("🧪 AIR-GAP SHELL")
            b_sb_b.clicked.connect(lambda: subprocess.Popen(["/usr/local/bin/cyberdeck-sandbox-browser"], start_new_session=True) if Path("/usr/local/bin/cyberdeck-sandbox-browser").exists() else self._log("Run 11 Update CyberDeck first."))
            b_sb_a.clicked.connect(lambda: self._launch_konsole("AIR-GAPPED ANALYSIS", "/usr/local/bin/cyberdeck-sandbox-analysis"))
            l2b.addLayout(self._grid_btns(fw_btns + [b_sb_b, b_sb_a], 2))
            v2.addWidget(c2b)
            v2.addStretch(1)
            self.stack.addWidget(self._wrap_scroll(p2))

            # --- Page 3: System Optimizer ---
            p3 = QWidget()
            v3 = QVBoxLayout(p3)
            v3.setContentsMargins(2, 2, 2, 2)
            v3.setSpacing(6)
            c3, l3 = self._card("⚡ MASTER SAFE OPTIMIZER (100% VISUALS PRESERVED)")
            l3.addWidget(self._desc("Tunes KWin EGL + Adaptive BufferSwap + LatencyControl=false (keeps all CyberDeckOS animations intact), BFQ/NVMe I/O, vm.swappiness=10, Baloo OFF, zstd ZRAM & Feral GameMode."))
            b_omast = QPushButton("🔥 MASTER SAFE BOOST")
            b_oultr = QPushButton("🛡 ULTRA CYBERSEC OPT")
            b_ofast = QPushButton("⚡ FAST TUNING (NO APT)")
            b_oboot = QPushButton("⏱ BOOT SPEED PROFILE")
            b_gpu = QPushButton("🖥 GPU DRIVER MANAGER")
            b_auto = QPushButton("⚙ AUTO-INSTALL WIZARD")
            b_omast.clicked.connect(lambda: self._launch_konsole("CYBERDECK MASTER SAFE OPTIMIZER", "sudo /usr/local/bin/cyberdeckos-optimize.sh --master"))
            b_oultr.clicked.connect(lambda: self._launch_konsole("CYBERDECK ULTRA CYBERSEC OPTIMIZER", "sudo /usr/local/bin/cyberdeckos-ultra-optimize.sh"))
            b_ofast.clicked.connect(lambda: self._run_priv("Fast Safe Optimize", ["/usr/local/bin/cyberdeck-optimize", "--fast"]))
            b_oboot.clicked.connect(lambda: self._run_user("Boot Speed Profile", ["/usr/local/bin/cyberdeck-optimize", "--boot-audit"]))
            b_gpu.clicked.connect(lambda: subprocess.Popen(["/usr/local/bin/cyberdeck-gpu-gui"], start_new_session=True) if Path("/usr/local/bin/cyberdeck-gpu-gui").exists() else self._run_user("GPU Detect", ["/usr/local/bin/cyberdeck-gpu-detect"]))
            b_auto.clicked.connect(lambda: self._launch_konsole("FS-AUTO-INSTALLER", "sudo /usr/local/bin/cyberdeck-autoinstall --interactive"))
            l3.addLayout(self._grid_btns([b_omast, b_oultr, b_ofast, b_oboot, b_gpu, b_auto], 2))
            v3.addWidget(c3)
            v3.addStretch(1)
            self.stack.addWidget(self._wrap_scroll(p3))

            # --- Page 4: Kernel Profiles ---
            p4 = QWidget()
            v4 = QVBoxLayout(p4)
            v4.setContentsMargins(2, 2, 2, 2)
            v4.setSpacing(6)
            c4, l4 = self._card("🧬 KERNEL PROFILES (HYBRID / GAMING / SECURITY)")
            l4.addWidget(self._desc("Switch live sysctl + GRUB boot kernel profiles, inspect kernel state, or install Debian PREEMPT_RT low-latency kernel."))
            b_kh = QPushButton("⚖ FS-HYBRIDKERNEL")
            b_kg = QPushButton("🎮 FS-GAMINGKERNEL")
            b_ks = QPushButton("🛡 FS-SECURITYKERNEL")
            b_kst = QPushButton("ℹ KERNEL STATUS")
            b_krt = QPushButton("⬇ INSTALL RT KERNEL")
            b_kbld = QPushButton("🔨 CUSTOM KERNEL")
            b_kh.clicked.connect(lambda: self._run_priv("FS-HybridKernel", ["/usr/local/bin/cyberdeck-kernel", "profile", "hybrid"]))
            b_kg.clicked.connect(lambda: self._run_priv("FS-GamingKernel", ["/usr/local/bin/cyberdeck-kernel", "profile", "gaming"]))
            b_ks.clicked.connect(lambda: self._run_priv("FS-SecurityKernel", ["/usr/local/bin/cyberdeck-kernel", "profile", "security"]))
            b_kst.clicked.connect(lambda: self._run_user("Kernel Status", ["/usr/local/bin/cyberdeck-kernel", "status"]))
            b_krt.clicked.connect(lambda: self._launch_konsole("INSTALL PREEMPT_RT KERNEL", "sudo /usr/local/bin/cyberdeck-kernel install-rt"))
            b_kbld.clicked.connect(lambda: self._launch_konsole("CUSTOM KERNEL BUILDER", "/usr/local/bin/cyberdeck-kernel build-custom"))
            l4.addLayout(self._grid_btns([b_kh, b_kg, b_ks, b_kst, b_krt, b_kbld], 2))
            v4.addWidget(c4)
            v4.addStretch(1)
            self.stack.addWidget(self._wrap_scroll(p4))

            # --- Page 5: Repo & Updates ---
            p5 = QWidget()
            v5 = QVBoxLayout(p5)
            v5.setContentsMargins(2, 2, 2, 2)
            v5.setSpacing(6)
            c5, l5 = self._card("📦 CHANNELS & 1-CLICK GITHUB UPDATER")
            l5.addWidget(self._desc("Select update channel and sync all 34 CyberDeckOS apps, themes, CyberConky, CyberBrowser & VirtualDisplay from GitHub."))
            ch_btns = []
            for ch in ("stable", "gaming-edge", "testing"):
                b = QPushButton(f"CHANNEL: {ch.upper()}")
                b.clicked.connect(lambda _c=False, c=ch: self._run_priv(f"Channel {c}", ["python3", "/usr/lib/cyberdeckos/cyberdeck-backend-daemon.py", "SwitchRepoChannel", c]))
                ch_btns.append(b)
            b_upd = QPushButton("↻ 1-CLICK GITHUB UPDATE")
            b_upd.clicked.connect(lambda: self._launch_konsole(
                "CYBERDECK 1-CLICK UPDATER",
                "curl -fsSL https://raw.githubusercontent.com/FuturisticSoftwares/CyberDeckOS/main/scripts/cyberdeck-update.sh | sudo tee /usr/local/bin/cyberdeck-update >/dev/null && sudo chmod +x /usr/local/bin/cyberdeck-update && /usr/local/bin/cyberdeck-update all --github-only --reexec",
            ))
            l5.addLayout(self._grid_btns(ch_btns + [b_upd], 2))
            v5.addWidget(c5)
            v5.addStretch(1)
            self.stack.addWidget(self._wrap_scroll(p5))

            # --- Page 6: Logs & Diagnostics ---
            p6 = QWidget()
            v6 = QVBoxLayout(p6)
            v6.setContentsMargins(2, 2, 2, 2)
            v6.setSpacing(6)
            c6, l6 = self._card("📋 DIAGNOSTICS & SYSTEM LOG INSPECTOR")
            b_lm = QPushButton("📜 MODES LOG")
            b_lc = QPushButton("📜 CYBERCONKY LOG")
            b_la = QPushButton("🧬 CPU & ISA INFO")
            b_lv = QPushButton("📦 APP VERSIONS")
            b_lm.clicked.connect(lambda: self._show_file("/var/log/cyberdeck/modes.log"))
            b_lc.clicked.connect(lambda: self._show_file("/tmp/cyberconky.log"))
            b_la.clicked.connect(lambda: self._run_user("CPU Arch", ["/usr/local/bin/cyberdeck-cpu-arch"]))
            b_lv.clicked.connect(lambda: self._show_file("/etc/cyberdeck-versions.json"))
            l6.addLayout(self._grid_btns([b_lm, b_lc, b_la, b_lv], 2))
            v6.addWidget(c6)
            v6.addStretch(1)
            self.stack.addWidget(self._wrap_scroll(p6))

            # --- Page 7: AndroidOS-Style Application Transitions & HUD ---
            p7 = QWidget()
            v7 = QVBoxLayout(p7)
            v7.setContentsMargins(2, 2, 2, 2)
            v7.setSpacing(6)
            c7a, l7a = self._card("✨ APPLICATION TRANSITIONS (ANDROID OS STYLE)")
            l7a.addWidget(self._desc("Switch live KWin window scale/glide/zoom transition curves instantly without reboot."))
            trans_btns = []
            for blbl, bkey in (
                ("📱 ANDROID SMOOTH (0.45x)", "android-smooth"),
                ("⚡ ANDROID SNAPPY (0.22x)", "android-snappy"),
                ("🔮 ANDROID ZOOM (0.55x)", "android-zoom"),
                ("🌌 CYBER HUD GLIDE (0.35x)", "hud-cyber-glide"),
                ("🚀 VM-TURBO (0.12x)", "vm-turbo"),
                ("⚡ INSTANT PRO (0.00x)", "zero-instant"),
            ):
                bt = QPushButton(blbl)
                bt.clicked.connect(lambda _c=False, k=bkey, l=blbl: self._run_user(l, ["/usr/local/bin/cyberdeck-transitions", "set", k]))
                trans_btns.append(bt)
            l7a.addLayout(self._grid_btns(trans_btns, 2))
            v7.addWidget(c7a)

            c7b, l7b = self._card("🖱 CURSOR TURBO, 21 THEMES & HUD ASSETS")
            b_cf = QPushButton("🖱 CURSOR HYPER-FAST")
            b_cn = QPushButton("🖱 CURSOR STANDARD")
            b_th = QPushButton("🎨 21 NEON / HACKER THEMES")
            b_hud = QPushButton("💠 BROWSE HUD ASSETS")
            b_cf.clicked.connect(lambda: self._run_user("Cursor Hyper-Fast", ["/usr/local/bin/cyberdeck-transitions", "cursor-fast"]))
            b_cn.clicked.connect(lambda: self._run_user("Cursor Standard", ["/usr/local/bin/cyberdeck-transitions", "cursor-normal"]))
            b_th.clicked.connect(lambda: self._launch_konsole("CYBERDECK 21-THEME ENGINE", "/usr/local/bin/cyberdeck-theme"))
            b_hud.clicked.connect(lambda: subprocess.Popen(["/usr/local/bin/cyberdeck-explorer", "/usr/share/cyberdeckos/hud-overlays"], start_new_session=True) if Path("/usr/local/bin/cyberdeck-explorer").exists() else self._log("Browse /usr/share/cyberdeckos/hud-overlays"))
            l7b.addLayout(self._grid_btns([b_cf, b_cn, b_th, b_hud], 2))
            v7.addWidget(c7b)
            v7.addStretch(1)
            self.stack.addWidget(self._wrap_scroll(p7))

        def _toggle_mode(self, mode: str, enable: bool):
            action = "on" if enable else "off"
            if mode == "gaming":
                self.pill_gaming.setText("⟳ APPLYING")
                self._run_priv("Gaming Mode", ["/usr/local/bin/cyberdeck-gaming-mode", action])
            else:
                self.pill_security.setText("⟳ APPLYING")
                self._run_priv("Security Mode", ["/usr/local/bin/cyberdeck-security-mode", action])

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
            if s["gaming"]:
                self.pill_gaming.setText("● ACTIVE")
                self.pill_gaming.setStyleSheet("color:#6aff9c;border:1px solid #6aff9c;background:#082418;font-weight:800;padding:2px 6px;")
            else:
                self.pill_gaming.setText("○ STANDBY")
                self.pill_gaming.setStyleSheet("color:#8eb0bc;border:1px solid #2b4a5e;background:#07131e;font-weight:700;padding:2px 6px;")
            if s["security"]:
                self.pill_security.setText("● LOCKED")
                self.pill_security.setStyleSheet("color:#6aff9c;border:1px solid #6aff9c;background:#082418;font-weight:800;padding:2px 6px;")
            else:
                self.pill_security.setText("○ BASELINE")
                self.pill_security.setStyleSheet("color:#8eb0bc;border:1px solid #2b4a5e;background:#07131e;font-weight:700;padding:2px 6px;")
            self.hdr_badge.setText(f"{s['kernel_profile'].upper()} • {s['cpu_level'].upper()} • {s['channel'].upper()}")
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
