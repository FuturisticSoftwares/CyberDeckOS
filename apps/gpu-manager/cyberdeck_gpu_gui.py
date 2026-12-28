#!/usr/bin/env python3
"""
=============================================================================
CyberDeckOS — Holographic GPU & Graphics Driver Auto-Detector Manager v1.0
Platform : CyberDeckOS PROFESSIONAL v2.2.0 (Desktops, Laptops, Hybrid PRIME & VMs)
Features :
  • Real-time PCI & DRM GPU hardware auto-detection (Intel / AMD / NVIDIA / VM / ARM)
  • Shows Active Kernel Driver, OpenGL Renderer, Vulkan ICDs, VA-API Hardware
    Video Decode, Hybrid Laptop PRIME status & Steam/Ollama GPU Readiness
  • 1-Click '⚡ AUTO-INSTALL OPTIMAL GPU DRIVERS' (Intel / AMD / NVIDIA / 32-bit Steam)
  • 1-Click '🟢 INSTALL PROPRIETARY NVIDIA DRIVER + VULKAN' (for RTX/GTX Laptops & PCs)
=============================================================================
"""

import json
import os
import subprocess
import sys
import threading
from pathlib import Path

if sys.platform.startswith("linux") and not os.environ.get("QT_QPA_PLATFORM"):
    if os.environ.get("DISPLAY"):
        os.environ["QT_QPA_PLATFORM"] = "xcb"

APP_VERSION = "1.0.0"
GPU_BIN = "/usr/local/bin/cyberdeck-gpu-detect"


def fetch_gpu_json() -> dict:
    try:
        if Path(GPU_BIN).exists():
            raw = subprocess.check_output([GPU_BIN, "--json"], text=True, timeout=6)
            return json.loads(raw)
    except Exception:
        pass
    for p in (Path("/run/cyberdeck-gpu/state.json"), Path.home() / ".cache" / "cyberdeck-gpu.json"):
        try:
            if p.exists():
                return json.loads(p.read_text(encoding="utf-8"))
        except Exception:
            pass
    return {
        "gpu_count": 0,
        "primary_vendor": "Detecting...",
        "primary_name": "Run on CyberDeckOS Linux",
        "primary_driver": "auto",
        "is_hybrid_laptop": False,
        "opengl_renderer": "N/A",
        "vulkan_devices": [],
        "vaapi_hw_video": False,
        "recommended_packages": [],
        "gpus": [],
    }


def run_gui() -> int:
    from PyQt6.QtCore import QObject, pyqtSignal
    from PyQt6.QtGui import QIcon, QPixmap
    from PyQt6.QtWidgets import (
        QApplication,
        QFrame,
        QHBoxLayout,
        QLabel,
        QMainWindow,
        QPushButton,
        QTextEdit,
        QVBoxLayout,
        QWidget,
    )

    ICON_SVG = b"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">
      <rect width="64" height="64" rx="12" fill="#030a16" stroke="#38ecff" stroke-width="2.4"/>
      <rect x="12" y="18" width="40" height="28" rx="4" fill="none" stroke="#6aff9c" stroke-width="2.2"/>
      <circle cx="24" cy="32" r="7" fill="none" stroke="#38ecff" stroke-width="2"/>
      <circle cx="42" cy="32" r="7" fill="none" stroke="#38ecff" stroke-width="2"/>
      <circle cx="24" cy="32" r="2.2" fill="#6aff9c"/>
      <circle cx="42" cy="32" r="2.2" fill="#6aff9c"/>
    </svg>"""

    class Sig(QObject):
        telemetry = pyqtSignal(dict)
        log_line = pyqtSignal(str)
        done = pyqtSignal()

    class GpuManagerWin(QMainWindow):
        def __init__(self):
            super().__init__()
            self.setWindowTitle(f"CyberDeckOS // Universal GPU & Graphics Driver Auto-Detector v{APP_VERSION}")
            self.resize(900, 620)
            pm = QPixmap()
            pm.loadFromData(ICON_SVG, "SVG")
            self.setWindowIcon(QIcon(pm))

            self.sig = Sig()
            self.sig.telemetry.connect(self._render_telemetry)
            self.sig.log_line.connect(self._append_log)
            self.sig.done.connect(self._on_done)

            root = QWidget()
            root.setStyleSheet("""
                QWidget { background:#030914; color:#dff6ff; font-family:'JetBrains Mono',monospace; font-size:11px; }
                QFrame#card { background:#061326; border:1px solid #164e63; border-radius:8px; }
                QTextEdit { background:#02060f; color:#a7f3d0; border:1px solid #155e75; border-radius:6px; padding:8px; }
                QPushButton { background:#082238; color:#67e8f9; border:1px solid #0891b2; border-radius:5px; padding:7px 12px; font-weight:800; }
                QPushButton:hover { background:#0e3a5c; color:#ffffff; border-color:#34d399; }
                QPushButton#primary { background:#065f46; color:#ecfdf5; border-color:#10b981; }
                QPushButton#primary:hover { background:#059669; }
            """)
            vl = QVBoxLayout(root)
            vl.setContentsMargins(12, 12, 12, 12)
            vl.setSpacing(10)

            hdr = QLabel("◈ CYBERDECK OS // UNIVERSAL GPU & GRAPHICS DRIVER AUTO-DETECTOR")
            hdr.setStyleSheet("color:#38ecff;font-size:13px;font-weight:900;")
            vl.addWidget(hdr)

            self.summary_card = QFrame()
            self.summary_card.setObjectName("card")
            sv = QVBoxLayout(self.summary_card)
            self.summary_lbl = QLabel("Scanning PCI & DRM graphics adapters...")
            self.summary_lbl.setWordWrap(True)
            self.summary_lbl.setStyleSheet("background:transparent;border:none;font-size:11px;line-height:1.45;")
            sv.addWidget(self.summary_lbl)
            vl.addWidget(self.summary_card)

            row = QHBoxLayout()
            self.btn_auto = QPushButton("⚡ AUTO-INSTALL OPTIMAL GPU DRIVERS")
            self.btn_auto.setObjectName("primary")
            self.btn_auto.clicked.connect(lambda: self._run_install(False))

            self.btn_nv = QPushButton("🟢 INSTALL PROPRIETARY NVIDIA + VULKAN")
            self.btn_nv.clicked.connect(lambda: self._run_install(True))

            self.btn_scan = QPushButton("↻ RESCAN HARDWARE")
            self.btn_scan.clicked.connect(self._scan_async)

            for b in (self.btn_auto, self.btn_nv, self.btn_scan):
                row.addWidget(b)
            vl.addLayout(row)

            self.log = QTextEdit()
            self.log.setReadOnly(True)
            self.log.setPlainText(
                "CyberDeckOS Built-In Universal Graphics Stack:\n"
                "  • Pre-installed Offline ISO Support: Intel (i915/xe + Mesa Vulkan + VA-API), AMD Radeon (amdgpu + RADV + VA-API),\n"
                "    NVIDIA (nouveau/NVK live fallback + 1-click proprietary nvidia-driver), VirtualBox/KVM/VMware 3D & ARM DRM.\n"
                "  • Hybrid Optimus / Dual-GPU Laptops: Use `prime-run <app>` (or Steam launch option `prime-run %command%`) to run on dGPU.\n"
            )
            vl.addWidget(self.log, 1)

            self.setCentralWidget(root)
            self._scan_async()

        def _scan_async(self):
            threading.Thread(target=lambda: self.sig.telemetry.emit(fetch_gpu_json()), daemon=True).start()

        def _render_telemetry(self, d: dict):
            lines = [
                f"<b>DETECTED GPUs ({d.get('gpu_count', 0)}):</b>",
            ]
            for g in d.get("gpus") or []:
                lines.append(f"&nbsp;&nbsp;• [{g.get('slot')}] <b>{g.get('vendor')}</b> — {g.get('name')}  <i>(Kernel Driver: {g.get('driver')})</i>")
            vk = ", ".join(d.get("vulkan_devices") or []) or "Mesa / Software"
            lines += [
                f"<br><b>OpenGL Renderer:</b> {d.get('opengl_renderer', 'N/A')}",
                f"<b>Vulkan Acceleration:</b> {vk}",
                f"<b>Hardware Video (VA-API):</b> {'● ACTIVE' if d.get('vaapi_hw_video') else 'Standard'} &nbsp;|&nbsp; "
                f"<b>Hybrid Laptop PRIME:</b> {'● YES (prime-run ready)' if d.get('is_hybrid_laptop') else 'Single GPU'}",
                f"<b>Recommended Driver Packages:</b> {', '.join(d.get('recommended_packages') or ['mesa-vulkan-drivers'])}",
            ]
            self.summary_lbl.setText("<br>".join(lines))

        def _append_log(self, txt: str):
            self.log.append(txt)

        def _on_done(self):
            self.btn_auto.setEnabled(True)
            self.btn_nv.setEnabled(True)
            self._scan_async()

        def _run_install(self, force_nv: bool):
            self.btn_auto.setEnabled(False)
            self.btn_nv.setEnabled(False)
            flag = "--install-nvidia" if force_nv else "--install"
            self.log.append(f"\n[EXEC] sudo {GPU_BIN} {flag} ...")

            def worker():
                try:
                    proc = subprocess.Popen(
                        ["sudo", "-n", GPU_BIN, flag],
                        stdout=subprocess.PIPE,
                        stderr=subprocess.STDOUT,
                        text=True,
                    )
                    assert proc.stdout is not None
                    for ln in proc.stdout:
                        self.sig.log_line.emit(ln.rstrip())
                    proc.wait()
                    self.sig.log_line.emit(f"[EXIT] {proc.returncode}")
                except Exception as exc:
                    self.sig.log_line.emit(f"[ERR] {exc} — Run in Konsole: sudo cyberdeck-gpu-detect {flag}")
                finally:
                    self.sig.done.emit()

            threading.Thread(target=worker, daemon=True).start()

    app = QApplication(sys.argv)
    app.setApplicationName("cyberdeck-gpu-manager")
    app.setDesktopFileName("cyberdeck-gpu-manager")
    from PyQt6.QtGui import QIcon
    for _ic in ("/usr/share/pixmaps/cyberdeckos-logo.png", "/usr/share/pixmaps/cyberdeckos-logo.svg"):
        if os.path.isfile(_ic):
            app.setWindowIcon(QIcon(_ic))
            break
    w = GpuManagerWin()
    if not app.windowIcon().isNull():
        w.setWindowIcon(app.windowIcon())
    w.show()
    return app.exec()


if __name__ == "__main__":
    if "--version" in sys.argv:
        print(f"CyberDeckOS-GPU-Manager v{APP_VERSION}")
        sys.exit(0)
    sys.exit(run_gui())
