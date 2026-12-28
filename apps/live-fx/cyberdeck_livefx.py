#!/usr/bin/env python3
"""
=============================================================================
CyberDeckOS — Live Wallpaper & Interactive Holographic Screensaver Suite v1.0
Platform : CyberDeckOS PROFESSIONAL v2.2.0 (KDE Plasma 6 + Native PyQt6)
Features :
  • 9 Procedural Interactive Holographic Animations (zero WebEngine bloat!):
      1. orbital-earth    — Rotating 3D Wireframe Earth + Dual HUD Radar Rings
      2. matrix-rain      — Vertical Matrix Rain (Futuristic Softwares / White Hat)
      3. neon-horizon     — 3D Scrolling Cyber Horizon Grid & Neon Sun
      4. neural-mesh      — Interactive Quantum Neural Constellation
      5. hex-reactor      — Pulsing Holographic Hex-Shield Reactor Core
      6. warp-hyperdrive  — Deep-Space Starfield Hyperdrive Tunnel
      7. cyber-warfare    — Global Animated Cyber Warfare Topology Arcs
      8. plasma-waves     — Multi-Ribbon Neon Plasma Spectrum Waves
      9. circuit-pulses   — Motherboard PCB Traces & Traveling Neon Packets
  • Full-Screen Interactive Live Screensaver (`--screensaver`):
      Mouse trails, click shockwaves, live giant holographic clock + date +
      CPU/RAM telemetry, auto-cycle mode, ESC/Q/button unlock
  • 1-Click Live KDE Plasma 6 Desktop & Lockscreen Wallpaper Activator
  • Auto-Idle Background Screensaver Daemon (`--idle-daemon`)
  • Live Theme Color Auto-Sync with `~/.config/cyberdeck-theme.conf`!
=============================================================================
"""

import json
import math
import os
import random
import shutil
import subprocess
import sys
import time
from datetime import datetime, timezone
from pathlib import Path

if sys.platform.startswith("linux") and not os.environ.get("QT_QPA_PLATFORM"):
    disp = os.environ.get("DISPLAY", "")
    if disp and disp.startswith(":"):
        snum = disp[1:].split(".")[0]
        if Path(f"/tmp/.X11-unix/X{snum}").exists():
            os.environ["QT_QPA_PLATFORM"] = "xcb"
    elif os.environ.get("WAYLAND_DISPLAY"):
        os.environ["QT_QPA_PLATFORM"] = "wayland"

APP_VERSION = "1.0.0"
CFG_PATH = Path.home() / ".config" / "cyberdeck-livefx" / "config.json"
THEME_STATE_PATH = Path.home() / ".config" / "cyberdeck-theme.conf"
WP_PLUGIN_ID = "org.futuristicsoftwares.cyberdeck.livewallpaper"

SCENES = [
    ("gauge-rotator",   "00 Signature Counter-Rotating Gauge Ring (Default)"),
    ("orbital-earth",   "01 Orbital 3D Earth & Dual HUD Radar"),
    ("matrix-rain",     "02 Vertical Cyber Matrix Rain (White Hat)"),
    ("neon-horizon",    "03 Synthwave 3D Neon Horizon Grid"),
    ("neural-mesh",     "04 Quantum Neural Constellation"),
    ("hex-reactor",     "05 Holographic Hex-Shield Reactor Core"),
    ("warp-hyperdrive", "06 Deep-Space Warp Hyperdrive Tunnel"),
    ("cyber-warfare",   "07 Global Cyber Warfare Attack Arcs"),
    ("plasma-waves",    "08 Neon Plasma Spectrum Waveforms"),
    ("circuit-pulses",  "09 Circuit PCB Data Packet Pulses"),
]

MATRIX_WORDS = [
    "Futuristic Softwares",
    "Team White Hat Dev",
    "White Hat Dev",
    "PinoyUnknown",
    "127.0.0.1",
]

DEFAULT_CFG = {
    "scene": "gauge-rotator",
    "screensaver_scene": "gauge-rotator",
    "auto_cycle": False,
    "speed": 1.0,
    "idle_minutes": 5,
    "sync_theme": True,
    "primary": "#38ecff",
    "secondary": "#6aff9c",
    "bg": "#020712",
}


def load_cfg() -> dict:
    cfg = dict(DEFAULT_CFG)
    try:
        if CFG_PATH.exists():
            d = json.loads(CFG_PATH.read_text(encoding="utf-8"))
            if isinstance(d, dict):
                cfg.update(d)
    except Exception:
        pass
    if cfg.get("sync_theme", True):
        c1, c2 = read_active_theme_hex()
        if c1:
            cfg["primary"] = c1
        if c2:
            cfg["secondary"] = c2
    return cfg


def save_cfg(cfg: dict):
    try:
        CFG_PATH.parent.mkdir(parents=True, exist_ok=True)
        CFG_PATH.write_text(json.dumps(cfg, indent=2), encoding="utf-8")
    except Exception:
        pass


def read_active_theme_hex() -> tuple[str, str]:
    c1, c2 = "", ""
    try:
        if THEME_STATE_PATH.exists():
            for ln in THEME_STATE_PATH.read_text(encoding="utf-8", errors="ignore").splitlines():
                if ln.startswith("PRIMARY_HEX="):
                    c1 = ln.split("=", 1)[1].strip()
                elif ln.startswith("SECONDARY_HEX="):
                    c2 = ln.split("=", 1)[1].strip()
                elif ln.startswith("ACCENT=") and not c1:
                    parts = [int(x) for x in ln.split("=", 1)[1].strip().split(",") if x.strip().isdigit()]
                    if len(parts) == 3:
                        c1 = f"#{parts[0]:02x}{parts[1]:02x}{parts[2]:02x}"
    except Exception:
        pass
    return c1 or "#38ecff", c2 or "#6aff9c"


def apply_kde_live_wallpaper(scene: str, primary: str, secondary: str, bg: str, speed: float, auto_cycle: bool) -> tuple[bool, str]:
    """Activate CyberDeckOS Live Holographic QML wallpaper across all KDE Plasma 6 desktops."""
    qdbus = shutil.which("qdbus6") or shutil.which("qdbus")
    if not qdbus:
        return False, "qdbus6 not found (run inside CyberDeckOS KDE Plasma 6)."
    js = f"""
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {{
  var d = allDesktops[i];
  d.wallpaperPlugin = "{WP_PLUGIN_ID}";
  d.currentConfigGroup = ["Wallpaper", "{WP_PLUGIN_ID}", "General"];
  d.writeConfig("Scene", "{scene}");
  d.writeConfig("PrimaryColor", "{primary}");
  d.writeConfig("SecondaryColor", "{secondary}");
  d.writeConfig("BackgroundColor", "{bg}");
  d.writeConfig("Speed", {float(speed):.2f});
  d.writeConfig("AutoCycle", {"true" if auto_cycle else "false"});
}}
"""
    try:
        res = subprocess.run(
            [qdbus, "org.kde.plasmashell", "/PlasmaShell", "org.kde.PlasmaShell.evaluateScript", js],
            capture_output=True, text=True, timeout=8,
        )
        if res.returncode == 0:
            return True, f"Live Holographic Wallpaper '{scene}' active on KDE Plasma 6 Desktop!"
        return False, f"PlasmaShell returned {res.returncode}: {(res.stderr or '').strip()[:120]}"
    except Exception as exc:
        return False, f"PlasmaShell D-Bus error: {exc}"


def apply_kde_live_lockscreen(scene: str, primary: str, secondary: str, bg: str, auto_cycle: bool) -> tuple[bool, str]:
    """Configure KDE Screen Locker (kscreenlockerrc) to use CyberDeckOS Live Holographic QML wallpaper."""
    kwrite = shutil.which("kwriteconfig6") or shutil.which("kwriteconfig5")
    if not kwrite:
        return False, "kwriteconfig6 not found."
    cmds = [
        [kwrite, "--file", "kscreenlockerrc", "--group", "Greeter", "--key", "WallpaperPlugin", WP_PLUGIN_ID],
        [kwrite, "--file", "kscreenlockerrc", "--group", "Greeter", "--group", "Wallpaper", "--group", WP_PLUGIN_ID, "--group", "General", "--key", "Scene", scene],
        [kwrite, "--file", "kscreenlockerrc", "--group", "Greeter", "--group", "Wallpaper", "--group", WP_PLUGIN_ID, "--group", "General", "--key", "PrimaryColor", primary],
        [kwrite, "--file", "kscreenlockerrc", "--group", "Greeter", "--group", "Wallpaper", "--group", WP_PLUGIN_ID, "--group", "General", "--key", "SecondaryColor", secondary],
        [kwrite, "--file", "kscreenlockerrc", "--group", "Greeter", "--group", "Wallpaper", "--group", WP_PLUGIN_ID, "--group", "General", "--key", "BackgroundColor", bg],
        [kwrite, "--file", "kscreenlockerrc", "--group", "Greeter", "--group", "Wallpaper", "--group", WP_PLUGIN_ID, "--group", "General", "--key", "AutoCycle", "true" if auto_cycle else "false"],
    ]
    for c in cmds:
        subprocess.run(c, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    return True, f"Animated Holographic Lockscreen '{scene}' configured!"


def get_system_idle_ms() -> int:
    qdbus = shutil.which("qdbus6") or shutil.which("qdbus")
    if qdbus:
        try:
            out = subprocess.check_output(
                [qdbus, "org.freedesktop.ScreenSaver", "/ScreenSaver", "GetSessionIdleTime"],
                text=True, timeout=2, stderr=subprocess.DEVNULL,
            ).strip()
            if out.isdigit():
                return int(out)
        except Exception:
            pass
    xprint = shutil.which("xprintidle")
    if xprint:
        try:
            out = subprocess.check_output([xprint], text=True, timeout=2, stderr=subprocess.DEVNULL).strip()
            if out.isdigit():
                return int(out)
        except Exception:
            pass
    return 0


def run_idle_daemon() -> int:
    """Lightweight daemon that launches interactive Holographic Screensaver after configured idle timeout."""
    while True:
        cfg = load_cfg()
        idle_min = int(cfg.get("idle_minutes", 5) or 0)
        if idle_min > 0:
            idle_ms = get_system_idle_ms()
            if idle_ms >= idle_min * 60 * 1000:
                # Only spawn if screensaver isn't already running
                chk = subprocess.run(["pgrep", "-f", "cyberdeck_livefx.py --screensaver"], stdout=subprocess.DEVNULL)
                if chk.returncode != 0:
                    subprocess.run([sys.executable, str(Path(__file__).resolve()), "--screensaver"])
                    time.sleep(15)
        time.sleep(8)


def run_qt_app(mode: str) -> int:
    from PyQt6.QtCore import QPointF, QRectF, Qt, QTimer
    from PyQt6.QtGui import QColor, QFont, QIcon, QLinearGradient, QPainter, QPen, QPixmap, QRadialGradient
    from PyQt6.QtWidgets import (
        QApplication,
        QCheckBox,
        QComboBox,
        QFrame,
        QHBoxLayout,
        QLabel,
        QMainWindow,
        QPushButton,
        QSlider,
        QVBoxLayout,
        QWidget,
    )

    ICON_SVG = b"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">
      <rect width="64" height="64" rx="12" fill="#030a16" stroke="#38ecff" stroke-width="2.4"/>
      <circle cx="32" cy="32" r="20" fill="none" stroke="#38ecff" stroke-width="2.2" stroke-dasharray="18 6"/>
      <circle cx="32" cy="32" r="12" fill="none" stroke="#6aff9c" stroke-width="2.2"/>
      <circle cx="32" cy="32" r="4" fill="#6aff9c"/>
    </svg>"""

    class HoloCanvasWidget(QWidget):
        """High-FPS interactive QPainter holographic engine powering BOTH Live Screensaver & Studio Preview."""
        def __init__(self, cfg: dict, is_screensaver: bool = False):
            super().__init__()
            self.cfg = cfg
            self.is_screensaver = is_screensaver
            self.scene = cfg.get("screensaver_scene" if is_screensaver else "scene", "gauge-rotator")
            self.c1 = QColor(cfg.get("primary", "#38ecff"))
            self.c2 = QColor(cfg.get("secondary", "#6aff9c"))
            self.bg = QColor(cfg.get("bg", "#020712"))
            self.speed = float(cfg.get("speed", 1.0) or 1.0)
            self.auto_cycle = bool(cfg.get("auto_cycle", False))
            self.t = 0.0
            self.mouse_pos = QPointF(-999, -999)
            self.ripples: list[list[float]] = []  # [x, y, radius, alpha]
            self.trail: list[tuple[float, float]] = []
            self.particles = []
            self.drops = []
            self.stars = []
            self.arcs = []
            self.setMouseTracking(True)
            self._init_seeds(1280, 720)

            self.timer = QTimer(self)
            self.timer.timeout.connect(self._step)
            self.timer.start(33)

            self.cycle_timer = QTimer(self)
            self.cycle_timer.timeout.connect(self._next_scene_if_auto)
            self.cycle_timer.start(25000)

        def set_params(self, scene: str, c1: str, c2: str, speed: float, auto_cycle: bool):
            self.scene = scene
            self.c1 = QColor(c1)
            self.c2 = QColor(c2)
            self.speed = max(0.3, min(2.5, float(speed)))
            self.auto_cycle = bool(auto_cycle)
            self.update()

        def next_scene(self):
            keys = [k for k, _ in SCENES]
            idx = keys.index(self.scene) if self.scene in keys else 0
            self.scene = keys[(idx + 1) % len(keys)]
            self.update()

        def _next_scene_if_auto(self):
            if self.auto_cycle:
                self.next_scene()

        def _init_seeds(self, w: int, h: int):
            self.particles = [
                [random.uniform(0, w), random.uniform(0, h), random.uniform(-1.3, 1.3), random.uniform(-1.3, 1.3), random.uniform(1.6, 3.6)]
                for _ in range(56)
            ]
            cols = max(24, min(72, w // 24))
            self.drops = [
                [i * (w / cols) + 6, random.uniform(-h, h), random.uniform(4.0, 9.0), MATRIX_WORDS[i % len(MATRIX_WORDS)] if i % 5 == 0 else ""]
                for i in range(cols)
            ]
            self.stars = [
                [random.uniform(-1.0, 1.0), random.uniform(-1.0, 1.0), random.uniform(0.05, 1.0)]
                for _ in range(160)
            ]
            self.arcs = [
                [random.uniform(0, w), random.uniform(h * 0.15, h * 0.85), random.uniform(0, w), random.uniform(h * 0.15, h * 0.85), random.uniform(0, 1.0), random.uniform(0.008, 0.018)]
                for _ in range(18)
            ]

        def resizeEvent(self, evt):
            super().resizeEvent(evt)
            if self.width() > 64 and self.height() > 64:
                self._init_seeds(self.width(), self.height())

        def mouseMoveEvent(self, evt):
            pt = evt.position()
            self.mouse_pos = pt
            self.trail.append((pt.x(), pt.y()))
            if len(self.trail) > 22:
                self.trail.pop(0)

        def mousePressEvent(self, evt):
            pt = evt.position()
            self.ripples.append([pt.x(), pt.y(), 10.0, 0.92])

        def _step(self):
            self.t += 0.033 * self.speed
            for r in self.ripples:
                r[2] += 6.5
                r[3] *= 0.94
            self.ripples = [r for r in self.ripples if r[3] > 0.03 and r[2] < max(self.width(), self.height())]
            self.update()

        def paintEvent(self, _evt):
            p = QPainter(self)
            p.setRenderHint(QPainter.RenderHint.Antialiasing)
            w, h = self.width(), self.height()
            cx, cy = w * 0.5, h * 0.5
            c1, c2 = self.c1, self.c2

            # Deep holographic gradient background
            grad = QRadialGradient(cx, cy * 0.9, max(w, h) * 0.72)
            grad.setColorAt(0.0, QColor(c1.red(), c1.green(), c1.blue(), 42))
            grad.setColorAt(0.45, self.bg)
            grad.setColorAt(1.0, QColor("#010308"))
            p.fillRect(0, 0, w, h, grad)

            sc = self.scene
            t = self.t

            if sc == "gauge-rotator":
                # SIGNATURE CYBERDECKOS COUNTER-ROTATING CIRCULAR GAUGE RING (10 Concentric Opposing Rings + Live Gauges!)
                R = min(w, h) * 0.35
                # Fine cosmic dust stars matching signature sleep screen
                for gsi, gst in enumerate(self.stars):
                    gsx = (gst[0] * 0.5 + 0.5) * w
                    gsy = (gst[1] * 0.5 + 0.5) * h
                    tw = int(50 + 65 * abs(math.sin(t * 1.3 + gsi)))
                    col = c1 if gsi % 2 == 0 else c2
                    p.fillRect(int(gsx), int(gsy), 2, 2, QColor(col.red(), col.green(), col.blue(), tw))

                # Dual-tone Cyan-Left -> Emerald-Right Signature Halo Gradient
                ring_grad = QLinearGradient(cx - R * 1.15, cy, cx + R * 1.15, cy)
                ring_grad.setColorAt(0.0, c1)
                ring_grad.setColorAt(0.5, QColor((c1.red() + c2.red()) // 2, (c1.green() + c2.green()) // 2, (c1.blue() + c2.blue()) // 2))
                ring_grad.setColorAt(1.0, c2)

                halo = QRadialGradient(cx, cy, R * 1.24)
                halo.setColorAt(0.0, QColor(0, 0, 0, 0))
                halo.setColorAt(0.56, QColor(c1.red(), c1.green(), c1.blue(), 46))
                halo.setColorAt(0.75, QColor(c2.red(), c2.green(), c2.blue(), 34))
                halo.setColorAt(1.0, QColor(0, 0, 0, 0))
                p.setBrush(halo)
                p.setPen(Qt.PenStyle.NoPen)
                p.drawEllipse(QPointF(cx, cy), R * 1.24, R * 1.24)

                # Fixed N/S/E/W Cardinal Gauge Needles
                p.setBrush(Qt.BrushStyle.NoBrush)
                p.setPen(QPen(ring_grad, 1.8))
                for ca in (0, 90, 180, 270):
                    rad = math.radians(ca)
                    p.drawLine(
                        QPointF(cx + math.cos(rad) * R * 1.01, cy + math.sin(rad) * R * 1.01),
                        QPointF(cx + math.cos(rad) * R * 1.16, cy + math.sin(rad) * R * 1.16),
                    )

                # RING 1 (CW Slow): Outer Double-Bevel Segmented Brackets + Dashed Halo
                p.save()
                p.translate(cx, cy)
                p.rotate(math.degrees(t * 0.22))
                p.setPen(QPen(ring_grad, 2.2))
                for b1 in range(4):
                    p.drawArc(QRectF(-R * 1.06, -R * 1.06, R * 2.12, R * 2.12), (b1 * 90 + 10) * 16, 66 * 16)
                dash_pen = QPen(QColor(c1.red(), c1.green(), c1.blue(), 115), 1.1, Qt.PenStyle.DashLine)
                p.setPen(dash_pen)
                p.drawEllipse(QPointF(0, 0), R * 1.11, R * 1.11)
                p.restore()

                # RING 2 (CCW Medium): 72 Precision Outer Vernier Caliper Degree Ticks
                p.save()
                p.translate(cx, cy)
                p.rotate(math.degrees(-t * 0.38))
                for tk in range(72):
                    ta = math.radians(tk * 5.0)
                    major = (tk % 6 == 0)
                    r_in = R * (0.925 if major else 0.96)
                    r_out = R * 1.01
                    p.setPen(QPen(c2 if major else QColor(c1.red(), c1.green(), c1.blue(), 170), 2.1 if major else 1.0))
                    p.drawLine(QPointF(math.cos(ta) * r_in, math.sin(ta) * r_in), QPointF(math.cos(ta) * r_out, math.sin(ta) * r_out))
                p.restore()

                # RING 3 (CW): Signature Heavy Glowing Split Energy Ring
                p.save()
                p.translate(cx, cy)
                p.rotate(math.degrees(t * 0.46))
                p.setPen(QPen(QColor(c1.red(), c1.green(), c1.blue(), 52), 11.0))
                p.drawEllipse(QPointF(0, 0), R * 0.88, R * 0.88)
                p.setPen(QPen(ring_grad, 4.4, Qt.PenStyle.SolidLine, Qt.PenCapStyle.FlatCap))
                p.drawArc(QRectF(-R * 0.88, -R * 0.88, R * 1.76, R * 1.76), 10 * 16, 160 * 16)
                p.drawArc(QRectF(-R * 0.88, -R * 0.88, R * 1.76, R * 1.76), 190 * 16, 160 * 16)
                p.restore()

                # RING 4 (CCW): 24 Segmented Circular Gauge Meter Blocks (Pulsing Power/Telemetry Bars)
                p.save()
                p.translate(cx, cy)
                p.rotate(math.degrees(-t * 0.62))
                for sg in range(24):
                    pv = 0.35 + 0.65 * abs(math.sin(t * 1.8 + sg * 0.45))
                    col = c1 if sg % 2 == 0 else c2
                    p.setPen(QPen(QColor(col.red(), col.green(), col.blue(), int(60 + pv * 180)), 5.8, Qt.PenStyle.SolidLine, Qt.PenCapStyle.FlatCap))
                    p.drawArc(QRectF(-R * 0.79, -R * 0.79, R * 1.58, R * 1.58), int((sg * 15 + 2.5) * 16), int(10.0 * 16))
                p.restore()

                # RING 5 (LIVE CIRCULAR SECONDS + CPU/RAM TELEMETRY GAUGE TRACK)
                now_d = datetime.now()
                sec_frac = (now_d.second + now_d.microsecond / 1_000_000.0) / 60.0
                p.setPen(QPen(QColor(c1.red(), c1.green(), c1.blue(), 62), 2.8))
                p.drawEllipse(QPointF(cx, cy), R * 0.71, R * 0.71)
                p.setPen(QPen(c2, 3.4, Qt.PenStyle.SolidLine, Qt.PenCapStyle.RoundCap))
                p.drawArc(QRectF(cx - R * 0.71, cy - R * 0.71, R * 1.42, R * 1.42), 90 * 16, -int(sec_frac * 360 * 16))
                tip_a = math.radians(sec_frac * 360.0 - 90.0)
                p.setBrush(QColor("#ffffff"))
                p.setPen(Qt.PenStyle.NoPen)
                p.drawEllipse(QPointF(cx + math.cos(tip_a) * R * 0.71, cy + math.sin(tip_a) * R * 0.71), 4.0, 4.0)

                # RING 6 (CCW Fast): 120 Ultra-Fine Watchmaker Micro-Ticks
                p.save()
                p.translate(cx, cy)
                p.rotate(math.degrees(-t * 0.85))
                for mt in range(120):
                    ma = math.radians(mt * 3.0)
                    is_m = (mt % 10 == 0)
                    col = c2 if is_m else c1
                    p.setPen(QPen(QColor(col.red(), col.green(), col.blue(), 220 if is_m else 90), 1.6 if is_m else 0.8))
                    r_a = R * (0.605 if is_m else 0.635)
                    r_b = R * 0.67
                    p.drawLine(QPointF(math.cos(ma) * r_a, math.sin(ma) * r_a), QPointF(math.cos(ma) * r_b, math.sin(ma) * r_b))
                p.restore()

                # RING 7 (CW): Geometric HUD Arcs & Orbiting Node Beads
                p.save()
                p.translate(cx, cy)
                p.rotate(math.degrees(t * 0.54))
                p.setBrush(Qt.BrushStyle.NoBrush)
                p.setPen(QPen(ring_grad, 2.2))
                for chv in range(6):
                    p.drawArc(QRectF(-R * 0.55, -R * 0.55, R * 1.10, R * 1.10), (chv * 60 + 8) * 16, 36 * 16)
                    ba = math.radians(chv * 60 + 2)
                    p.setBrush(c1 if chv % 2 == 0 else c2)
                    p.setPen(Qt.PenStyle.NoPen)
                    p.drawEllipse(QPointF(math.cos(ba) * R * 0.55, math.sin(ba) * R * 0.55), 3.0, 3.0)
                    p.setBrush(Qt.BrushStyle.NoBrush)
                    p.setPen(QPen(ring_grad, 2.2))
                p.restore()

                # RING 8 (CCW): Inner Dashed Core Reticle + Dual-Opposed Optical Scanner Glints
                p.save()
                p.translate(cx, cy)
                p.rotate(math.degrees(-t * 0.42))
                p.setPen(QPen(QColor(c1.red(), c1.green(), c1.blue(), 190), 1.8, Qt.PenStyle.DashDotLine))
                p.drawEllipse(QPointF(0, 0), R * 0.47, R * 0.47)
                p.setPen(Qt.PenStyle.NoPen)
                p.setBrush(QColor(c2.red(), c2.green(), c2.blue(), 22))
                p.drawPie(QRectF(-R * 0.87, -R * 0.87, R * 1.74, R * 1.74), 0, 22 * 16)
                p.setBrush(QColor(c1.red(), c1.green(), c1.blue(), 22))
                p.drawPie(QRectF(-R * 0.87, -R * 0.87, R * 1.74, R * 1.74), 180 * 16, 22 * 16)
                p.restore()

            elif sc == "matrix-rain":
                p.setFont(QFont("JetBrains Mono", 11, QFont.Weight.Bold))
                chars = "0123456789ABCDEF"
                for idx, d in enumerate(self.drops):
                    d[1] += d[2] * self.speed
                    if d[1] > h + 280:
                        d[1] = -40
                    word = d[3]
                    if word:
                        for wi, ch in enumerate(reversed(word)):
                            yy = d[1] - wi * 15
                            if -16 < yy < h + 16:
                                p.setPen(QColor(255, 255, 255, max(70, 245 - wi * 10)))
                                p.drawText(int(d[0]), int(yy), ch)
                    else:
                        col = c1 if idx % 2 == 0 else c2
                        for k in range(11):
                            yy = d[1] - k * 15
                            if -16 < yy < h + 16:
                                p.setPen(QColor(255, 255, 255, 240) if k == 0 else QColor(col.red(), col.green(), col.blue(), max(20, int((1 - k / 11) * 200))))
                                p.drawText(int(d[0]), int(yy), chars[(int(t * 24) + idx * 5 + k * 3) % len(chars)])

            elif sc == "neon-horizon":
                hy = h * 0.56
                sr = min(w, h) * 0.19
                sg = QLinearGradient(cx, hy - sr, cx, hy + 10)
                sg.setColorAt(0.0, c2)
                sg.setColorAt(0.6, c1)
                sg.setColorAt(1.0, QColor(c1.red(), c1.green(), c1.blue(), 15))
                p.setBrush(sg)
                p.setPen(Qt.PenStyle.NoPen)
                p.drawPie(QRectF(cx - sr, hy - sr * 1.15, sr * 2, sr * 2), 0, 180 * 16)
                p.setPen(QPen(QColor(c1.red(), c1.green(), c1.blue(), 80), 1.1))
                for g in range(-18, 19):
                    p.drawLine(int(cx + g * 28), int(hy), int(cx + g * 200), h + 20)
                shift = (t * 52) % 44
                for row in range(14):
                    pr = (row * 44 + shift) / (14 * 44)
                    ry = hy + (pr ** 1.95) * (h - hy + 28)
                    col = c2 if row % 3 == 0 else c1
                    p.setPen(QPen(QColor(col.red(), col.green(), col.blue(), int(30 + pr * 130)), 1.2))
                    p.drawLine(0, int(ry), w, int(ry))
                p.setPen(QPen(c2, 2.4))
                p.drawLine(0, int(hy), w, int(hy))

            elif sc == "neural-mesh":
                for i, n in enumerate(self.particles):
                    n[0] = (n[0] + n[2] * self.speed) % w
                    n[1] = (n[1] + n[3] * self.speed) % h
                    col = c2 if i % 3 == 0 else c1
                    p.setBrush(col)
                    p.setPen(Qt.PenStyle.NoPen)
                    p.drawEllipse(QPointF(n[0], n[1]), n[4], n[4])
                    md = math.hypot(n[0] - self.mouse_pos.x(), n[1] - self.mouse_pos.y())
                    if md < 170:
                        p.setPen(QPen(QColor(c2.red(), c2.green(), c2.blue(), int((1 - md / 170) * 180)), 1.3))
                        p.drawLine(QPointF(n[0], n[1]), self.mouse_pos)
                    for j in range(i + 1, len(self.particles)):
                        m = self.particles[j]
                        dist = math.hypot(n[0] - m[0], n[1] - m[1])
                        if dist < 165:
                            p.setPen(QPen(QColor(c1.red(), c1.green(), c1.blue(), int((1 - dist / 165) * 115)), 1.0))
                            p.drawLine(QPointF(n[0], n[1]), QPointF(m[0], m[1]))

            elif sc == "hex-reactor":
                hr = 36.0
                dxh = hr * 1.5
                dyh = hr * math.sqrt(3)
                col_i = 0
                hx = 0.0
                while hx < w + hr:
                    hy2 = (col_i % 2) * (dyh * 0.5)
                    while hy2 < h + hr:
                        distc = math.hypot(hx - cx, hy2 - cy)
                        wave = 0.5 + 0.5 * math.sin(distc * 0.02 - t * 2.4)
                        col = c2 if wave > 0.72 else c1
                        p.setPen(QPen(QColor(col.red(), col.green(), col.blue(), int(18 + wave * 68)), 1.0))
                        pts = [QPointF(hx + hr * 0.88 * math.cos(k * math.pi / 3), hy2 + hr * 0.88 * math.sin(k * math.pi / 3)) for k in range(6)]
                        p.drawPolygon(*pts)
                        hy2 += dyh
                    hx += dxh
                    col_i += 1
                p.setBrush(Qt.BrushStyle.NoBrush)
                for ring in range(4):
                    rr = 85 + ring * 55
                    col = c1 if ring % 2 == 0 else c2
                    p.setPen(QPen(QColor(col.red(), col.green(), col.blue(), 190 - ring * 25), 2.6 - ring * 0.3))
                    ang = int((t * (55 if ring % 2 == 0 else -42) + ring * 60) * 16)
                    p.drawArc(QRectF(cx - rr, cy - rr, rr * 2, rr * 2), ang, 220 * 16)

            elif sc == "warp-hyperdrive":
                for idx, s in enumerate(self.stars):
                    s[2] -= 0.015 * self.speed
                    if s[2] <= 0.02:
                        s[0], s[1], s[2] = random.uniform(-1, 1), random.uniform(-1, 1), 1.0
                    sx = cx + (s[0] / s[2]) * (w * 0.48)
                    sy = cy + (s[1] / s[2]) * (h * 0.48)
                    px = cx + (s[0] / (s[2] + 0.045)) * (w * 0.48)
                    py = cy + (s[1] / (s[2] + 0.045)) * (h * 0.48)
                    br = min(255, int((1.0 - s[2]) * 265))
                    col = c2 if idx % 4 == 0 else c1
                    p.setPen(QPen(QColor(col.red(), col.green(), col.blue(), br), 1.0 + (1.0 - s[2]) * 2.2))
                    p.drawLine(QPointF(px, py), QPointF(sx, sy))

            elif sc == "cyber-warfare":
                p.setPen(QPen(QColor(c1.red(), c1.green(), c1.blue(), 26), 1.0))
                for gx in range(0, w, 64):
                    p.drawLine(gx, 0, gx, h)
                for gy in range(0, h, 64):
                    p.drawLine(0, gy, w, gy)
                for idx, a in enumerate(self.arcs):
                    a[4] += a[5] * self.speed
                    if a[4] > 1.25:
                        a[0], a[1] = random.uniform(0, w), random.uniform(h * 0.15, h * 0.85)
                        a[2], a[3] = random.uniform(0, w), random.uniform(h * 0.15, h * 0.85)
                        a[4] = 0.0
                    mx = (a[0] + a[2]) * 0.5
                    my = min(a[1], a[3]) - 115
                    col = QColor("#ff2a5f") if idx % 3 == 0 else (c1 if idx % 2 == 0 else c2)
                    p.setPen(QPen(QColor(col.red(), col.green(), col.blue(), 110), 1.4))
                    steps = 16
                    prev = QPointF(a[0], a[1])
                    for k in range(1, steps + 1):
                        u = k / steps
                        bx = (1 - u) ** 2 * a[0] + 2 * (1 - u) * u * mx + u ** 2 * a[2]
                        by = (1 - u) ** 2 * a[1] + 2 * (1 - u) * u * my + u ** 2 * a[3]
                        nxt = QPointF(bx, by)
                        p.drawLine(prev, nxt)
                        prev = nxt
                    u = min(1.0, a[4])
                    bx = (1 - u) ** 2 * a[0] + 2 * (1 - u) * u * mx + u ** 2 * a[2]
                    by = (1 - u) ** 2 * a[1] + 2 * (1 - u) * u * my + u ** 2 * a[3]
                    p.setBrush(col)
                    p.setPen(Qt.PenStyle.NoPen)
                    p.drawEllipse(QPointF(bx, by), 4.0, 4.0)

            elif sc == "plasma-waves":
                for wv in range(6):
                    col = c1 if wv % 2 == 0 else c2
                    p.setPen(QPen(QColor(col.red(), col.green(), col.blue(), 85 + wv * 24), 2.0))
                    prev = None
                    for x in range(0, w + 16, 16):
                        y = cy + math.sin(x * 0.008 + t * (1.2 + wv * 0.22) + wv) * (42 + wv * 18) + math.cos(x * 0.014 - t) * 24
                        cur = QPointF(x, y)
                        if prev is not None:
                            p.drawLine(prev, cur)
                        prev = cur

            elif sc == "circuit-pulses":
                step = 64
                for cx2 in range(step, w, step * 2):
                    p.setPen(QPen(QColor(c1.red(), c1.green(), c1.blue(), 46), 1.4))
                    p.drawLine(cx2, 0, cx2, int(h * 0.4))
                    p.drawLine(cx2, int(h * 0.4), cx2 + step, int(h * 0.4 + step))
                    p.drawLine(cx2 + step, int(h * 0.4 + step), cx2 + step, h)
                    py3 = ((t * 115 + cx2 * 3) % (h + 80)) - 40
                    px3 = cx2 if py3 < h * 0.4 else (cx2 + (py3 - h * 0.4) if py3 < h * 0.4 + step else cx2 + step)
                    p.setBrush(c2 if (cx2 // step) % 4 == 0 else c1)
                    p.setPen(Qt.PenStyle.NoPen)
                    p.drawEllipse(QPointF(px3, py3), 4.0, 4.0)

            else:
                # Default: orbital-earth
                R = min(w, h) * 0.27
                for bs, pt in enumerate(self.particles):
                    col = c1 if bs % 2 == 0 else c2
                    p.fillRect(int(pt[0]), int(pt[1]), int(pt[4]), int(pt[4]), QColor(col.red(), col.green(), col.blue(), 125))
                p.setBrush(Qt.BrushStyle.NoBrush)
                p.setPen(QPen(QColor(c1.red(), c1.green(), c1.blue(), 105), 1.3))
                p.drawEllipse(QPointF(cx, cy), R, R)
                for lat in (-60, -30, 0, 30, 60):
                    yr = cy + R * math.sin(math.radians(lat))
                    rx = R * math.cos(math.radians(lat))
                    p.drawEllipse(QPointF(cx, yr), rx, max(3.0, rx * 0.22))
                for lon in range(6):
                    ang = (t * 0.55 + lon * math.pi / 6) % math.pi
                    mx2 = max(4.0, abs(math.cos(ang)) * R)
                    col = c1 if lon % 2 == 0 else c2
                    p.setPen(QPen(QColor(col.red(), col.green(), col.blue(), 90), 1.2))
                    p.drawEllipse(QPointF(cx, cy), mx2, R)
                p.setPen(QPen(QColor(c1.red(), c1.green(), c1.blue(), 210), 2.8))
                p.drawArc(QRectF(cx - R * 1.24, cy - R * 1.24, R * 2.48, R * 2.48), int(-t * 42 * 16), 235 * 16)
                p.setPen(QPen(QColor(c2.red(), c2.green(), c2.blue(), 205), 2.2))
                p.drawArc(QRectF(cx - R * 1.38, cy - R * 1.38, R * 2.76, R * 2.76), int(t * 34 * 16), 210 * 16)

            # Interactive mouse energy trail & click shockwaves
            for idx in range(1, len(self.trail)):
                alpha = int((idx / len(self.trail)) * 160)
                p.setPen(QPen(QColor(c2.red(), c2.green(), c2.blue(), alpha), 2.0))
                p.drawLine(QPointF(*self.trail[idx - 1]), QPointF(*self.trail[idx]))
            p.setBrush(Qt.BrushStyle.NoBrush)
            for rp in self.ripples:
                p.setPen(QPen(QColor(c1.red(), c1.green(), c1.blue(), int(rp[3] * 220)), 2.0))
                p.drawEllipse(QPointF(rp[0], rp[1]), rp[2], rp[2])

            # Giant Holographic Clock & Branding Overlay when in Full-Screen Interactive Screensaver Mode
            if self.is_screensaver:
                now = datetime.now()
                utc = datetime.now(timezone.utc)
                p.setPen(QColor("#ffffff"))
                p.setFont(QFont("JetBrains Mono", 54, QFont.Weight.Bold))
                p.drawText(QRectF(0, cy - 84, w, 72), Qt.AlignmentFlag.AlignCenter, now.strftime("%H:%M:%S"))
                p.setPen(c1)
                p.setFont(QFont("JetBrains Mono", 15, QFont.Weight.Bold))
                p.drawText(QRectF(0, cy - 10, w, 28), Qt.AlignmentFlag.AlignCenter, now.strftime("%A, %d %B %Y") + f"  •  UTC {utc.strftime('%H:%M:%S')}")
                p.setPen(c2)
                p.setFont(QFont("JetBrains Mono", 11, QFont.Weight.Bold))
                p.drawText(QRectF(0, cy + 24, w, 24), Qt.AlignmentFlag.AlignCenter, "CYBERDECK OS // FUTURISTIC SOFTWARES // TEAM WHITE HAT")
                p.setPen(QColor(210, 240, 255, 165))
                p.setFont(QFont("JetBrains Mono", 9))
                p.drawText(QRectF(0, h - 42, w, 24), Qt.AlignmentFlag.AlignCenter, f"SCENE: {self.scene.upper()}  •  CLICK FOR RIPPLES  •  [SPACE] NEXT SCENE  •  [ESC] UNLOCK")

    class FullscreenScreensaver(QWidget):
        def __init__(self, cfg: dict):
            super().__init__()
            self.setWindowTitle("CyberDeckOS // Interactive Holographic Live Screensaver")
            self.setWindowFlags(Qt.WindowType.FramelessWindowHint | Qt.WindowType.WindowStaysOnTopHint)
            vl = QVBoxLayout(self)
            vl.setContentsMargins(0, 0, 0, 0)
            self.canvas = HoloCanvasWidget(cfg, is_screensaver=True)
            vl.addWidget(self.canvas)

        def keyPressEvent(self, evt):
            if evt.key() in (Qt.Key.Key_Space, Qt.Key.Key_Right):
                self.canvas.next_scene()
            elif evt.key() in (Qt.Key.Key_Escape, Qt.Key.Key_Q, Qt.Key.Key_Return):
                self.close()

    class LiveFxStudio(QMainWindow):
        def __init__(self):
            super().__init__()
            self.cfg = load_cfg()
            self.setWindowTitle(f"CyberDeckOS // Live Wallpaper & Holographic Screensaver Studio v{APP_VERSION}")
            self.resize(1120, 700)
            pm = QPixmap()
            pm.loadFromData(ICON_SVG, "SVG")
            self.setWindowIcon(QIcon(pm))
            self._ss_win = None

            root = QWidget()
            self._theme_mt = -1.0
            def _apply_livefx_theme():
                p1, p2, bg, bg2, fg, tbg = "#38ecff", "#6aff9c", "#030914", "#061326", "#dff6ff", "#061326"
                tjson = Path.home() / ".config" / "cyberdeck-theme.json"
                if tjson.exists():
                    try:
                        mt = tjson.stat().st_mtime
                        if mt == self._theme_mt:
                            return
                        self._theme_mt = mt
                        d = json.loads(tjson.read_text(encoding="utf-8", errors="ignore"))
                        p1 = str(d.get("primary") or p1); p2 = str(d.get("secondary") or p2)
                        bg = str(d.get("bg") or bg); bg2 = str(d.get("bg2") or bg2)
                        fg = str(d.get("font") or fg); tbg = str(d.get("title_bg") or tbg)
                    except Exception:
                        pass
                root.setStyleSheet(f"""
                    QWidget {{ background:{bg}; color:{fg}; font-family:'JetBrains Mono',monospace; font-size:11px; }}
                    QFrame#panel {{ background:{bg2}; border:1px solid {p1}; border-radius:8px; }}
                    QComboBox, QPushButton {{ background:{bg2}; color:{p1}; border:1px solid {p1}; border-radius:5px; padding:6px 10px; font-weight:800; }}
                    QPushButton:hover {{ background:{tbg}; color:#ffffff; border-color:{p2}; }}
                    QPushButton#primary {{ background:{tbg}; color:{p2}; border-color:{p2}; }}
                    QPushButton#primary:hover {{ background:{bg2}; }}
                """)
            _apply_livefx_theme()
            self._t_theme = QTimer(self)
            self._t_theme.timeout.connect(_apply_livefx_theme)
            self._t_theme.start(2500)
            vl = QVBoxLayout(root)
            vl.setContentsMargins(10, 10, 10, 10)
            vl.setSpacing(8)

            hdr = QLabel("◈ CYBERDECK OS // LIVE HOLOGRAPHIC WALLPAPER & INTERACTIVE SCREENSAVER STUDIO")
            hdr.setStyleSheet("color:#38ecff;font-size:13px;font-weight:900;")
            vl.addWidget(hdr)

            # Live Interactive Preview Canvas
            self.preview = HoloCanvasWidget(self.cfg, is_screensaver=False)
            self.preview.setMinimumHeight(390)
            vl.addWidget(self.preview, 1)

            # Controls Deck
            deck = QFrame()
            deck.setObjectName("panel")
            dl = QVBoxLayout(deck)
            dl.setSpacing(8)

            r1 = QHBoxLayout()
            r1.addWidget(QLabel("HOLOGRAPHIC ANIMATION:"))
            self.scene_box = QComboBox()
            for key, label in SCENES:
                self.scene_box.addItem(label, key)
            cur_k = self.cfg.get("scene", "orbital-earth")
            idx = next((i for i, (k, _) in enumerate(SCENES) if k == cur_k), 0)
            self.scene_box.setCurrentIndex(idx)
            self.scene_box.currentIndexChanged.connect(self._on_preview_change)
            r1.addWidget(self.scene_box, 1)

            r1.addWidget(QLabel("IDLE SCREENSAVER:"))
            self.idle_box = QComboBox()
            for m, lbl in [(0, "Off (Manual)"), (1, "1 min"), (3, "3 min"), (5, "5 min"), (10, "10 min"), (15, "15 min")]:
                self.idle_box.addItem(lbl, m)
            im = int(self.cfg.get("idle_minutes", 5))
            iidx = max(0, self.idle_box.findData(im))
            self.idle_box.setCurrentIndex(iidx)
            r1.addWidget(self.idle_box)

            self.auto_chk = QCheckBox("Auto-Cycle All 10 Scenes")
            self.auto_chk.setChecked(bool(self.cfg.get("auto_cycle", False)))
            self.auto_chk.stateChanged.connect(self._on_preview_change)
            r1.addWidget(self.auto_chk)

            r1.addWidget(QLabel("SPEED:"))
            self.spd_slider = QSlider(Qt.Orientation.Horizontal)
            self.spd_slider.setRange(4, 22)
            self.spd_slider.setValue(int(float(self.cfg.get("speed", 1.0)) * 10))
            self.spd_slider.setFixedWidth(96)
            self.spd_slider.valueChanged.connect(self._on_preview_change)
            r1.addWidget(self.spd_slider)
            dl.addLayout(r1)

            r2 = QHBoxLayout()
            b_wp = QPushButton("✦ APPLY AS LIVE DESKTOP WALLPAPER")
            b_wp.setObjectName("primary")
            b_wp.clicked.connect(self._apply_live_wallpaper)

            b_lock = QPushButton("🔒 APPLY AS LIVE LOCKSCREEN")
            b_lock.clicked.connect(self._apply_live_lockscreen)

            b_ss = QPushButton("▶ LAUNCH LIVE SCREENSAVER NOW")
            b_ss.setStyleSheet("background:#1e1b4b;color:#c4b5fd;border-color:#8b5cf6;")
            b_ss.clicked.connect(self._launch_screensaver)

            b_sync = QPushButton("🎨 SYNC THEME COLORS")
            b_sync.clicked.connect(self._sync_theme)

            b_wpdir = QPushButton("📂 4K WALLPAPERS")
            b_wpdir.clicked.connect(self._open_wallpapers_folder)

            for b in (b_wp, b_lock, b_ss, b_sync, b_wpdir):
                r2.addWidget(b)
            dl.addLayout(r2)

            self.status_lbl = QLabel("4K Wallpapers: /usr/share/backgrounds/cyberdeckos  •  Live Plugin: Desktop Right-Click → Wallpaper → CyberDeckOS Live Holographic Wallpaper")
            self.status_lbl.setStyleSheet("color:#6aff9c;font-size:10px;")
            dl.addWidget(self.status_lbl)
            vl.addWidget(deck)

            self.setCentralWidget(root)

        def _collect_cfg(self) -> dict:
            c1, c2 = read_active_theme_hex()
            sc = self.scene_box.currentData() or "orbital-earth"
            self.cfg.update({
                "scene": sc,
                "screensaver_scene": sc,
                "auto_cycle": self.auto_chk.isChecked(),
                "speed": round(self.spd_slider.value() / 10.0, 2),
                "idle_minutes": int(self.idle_box.currentData() or 0),
                "primary": c1,
                "secondary": c2,
            })
            save_cfg(self.cfg)
            return self.cfg

        def _on_preview_change(self):
            c = self._collect_cfg()
            self.preview.set_params(c["scene"], c["primary"], c["secondary"], c["speed"], c["auto_cycle"])

        def _sync_theme(self):
            c = self._collect_cfg()
            self.preview.set_params(c["scene"], c["primary"], c["secondary"], c["speed"], c["auto_cycle"])
            ok, msg = apply_kde_live_wallpaper(c["scene"], c["primary"], c["secondary"], c["bg"], c["speed"], c["auto_cycle"])
            self.status_lbl.setText(f"[THEME SYNC {c['primary']}/{c['secondary']}] {msg}")

        def _open_wallpapers_folder(self):
            wp_dir = "/usr/share/backgrounds/cyberdeckos"
            if shutil.which("cyberdeck-explorer"):
                subprocess.Popen(["cyberdeck-explorer", wp_dir], start_new_session=True)
                self.status_lbl.setText(f"[OPENED] 4K Wallpapers in CyberExplorer ({wp_dir}) — click any image & press '★ SET WALLPAPER'!")
            elif shutil.which("xdg-open"):
                subprocess.Popen(["xdg-open", wp_dir], start_new_session=True)
                self.status_lbl.setText(f"[OPENED] {wp_dir}")

        def _apply_live_wallpaper(self):
            c = self._collect_cfg()
            ok, msg = apply_kde_live_wallpaper(c["scene"], c["primary"], c["secondary"], c["bg"], c["speed"], c["auto_cycle"])
            self.status_lbl.setText(("[OK] " if ok else "[INFO] ") + msg)

        def _apply_live_lockscreen(self):
            c = self._collect_cfg()
            ok, msg = apply_kde_live_lockscreen(c["scene"], c["primary"], c["secondary"], c["bg"], c["auto_cycle"])
            self.status_lbl.setText(("[OK] " if ok else "[INFO] ") + msg)

        def _launch_screensaver(self):
            c = self._collect_cfg()
            self._ss_win = FullscreenScreensaver(c)
            self._ss_win.showFullScreen()

    app = QApplication(sys.argv)
    app.setApplicationName("cyberdeck-livefx")
    app.setDesktopFileName("cyberdeck-livefx")
    from PyQt6.QtGui import QIcon
    for _ic in ("/usr/share/pixmaps/cyberdeckos-logo.png", "/usr/share/pixmaps/cyberdeckos-logo.svg"):
        if os.path.isfile(_ic):
            app.setWindowIcon(QIcon(_ic))
            break
    if mode == "screensaver":
        w = FullscreenScreensaver(load_cfg())
        if not app.windowIcon().isNull():
            w.setWindowIcon(app.windowIcon())
        w.showFullScreen()
    else:
        w = LiveFxStudio()
        if not app.windowIcon().isNull():
            w.setWindowIcon(app.windowIcon())
        w.show()
    return app.exec()


if __name__ == "__main__":
    if "--version" in sys.argv:
        print(f"CyberDeckOS-LiveFX v{APP_VERSION}")
        sys.exit(0)
    if "--apply-wallpaper" in sys.argv:
        cfg = load_cfg()
        sc = sys.argv[sys.argv.index("--apply-wallpaper") + 1] if len(sys.argv) > sys.argv.index("--apply-wallpaper") + 1 else cfg["scene"]
        ok, msg = apply_kde_live_wallpaper(sc, cfg["primary"], cfg["secondary"], cfg["bg"], cfg["speed"], cfg["auto_cycle"])
        apply_kde_live_lockscreen(sc, cfg["primary"], cfg["secondary"], cfg["bg"], cfg["auto_cycle"])
        print(msg)
        sys.exit(0 if ok else 1)
    if "--idle-daemon" in sys.argv:
        sys.exit(run_idle_daemon())
    if "--screensaver" in sys.argv:
        sys.exit(run_qt_app("screensaver"))
    sys.exit(run_qt_app("studio"))
