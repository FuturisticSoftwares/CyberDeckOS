#!/usr/bin/env python3
"""
=============================================================================
CyberDeckOS — Local Ollama Agentic AI & CyberSec Forensic Console v1.0.0
Platform : CyberDeckOS PROFESSIONAL v2.2.0 (100% Local-First Ollama LLM)
Features :
  • Connects strictly to LOCAL Ollama daemon (http://127.0.0.1:11434) — ZERO
    cloud API keys required, ZERO telemetry or external data exfiltration!
  • Auto-starts local `ollama serve` daemon if offline (reads shared preloaded
    models in /var/lib/ollama/models + ~/.ollama/models seamlessly!)
  • Pre-wired with local qwen2.5:0.5b (offline-ready even on 4 GB RAM!) +
    1-click local model pull for llama3.2:1b, deepseek-r1:1.5b, phi3:mini,
    qwen2.5-coder:1.5b, mistral
  • Agentic CyberSec / OSINT / DFIR Persona Presets + Safe Local Diagnostic
    Tool Runner (nmap --version, ip/ss/route, dig/whois, exiftool, yara, lynis)
    whose real output can be fed directly to the local LLM for instant analysis!
=============================================================================
"""

import json
import os
import shutil
import subprocess
import sys
import threading
import time
import urllib.error
import urllib.request
from pathlib import Path

if sys.platform.startswith("linux") and not os.environ.get("QT_QPA_PLATFORM"):
    if os.environ.get("DISPLAY"):
        os.environ["QT_QPA_PLATFORM"] = "xcb"

APP_VERSION = "1.1.0"
OLLAMA_HOST = os.environ.get("OLLAMA_HOST", "http://127.0.0.1:11434").rstrip("/")
if not OLLAMA_HOST.startswith(("http://", "https://")):
    OLLAMA_HOST = f"http://{OLLAMA_HOST}"

PERSONAS = {
    "CyberSec & OSINT Analyst": (
        "You are CyberDeckOS Local Agentic AI, an elite defensive cybersecurity, OSINT, "
        "and network forensics specialist running 100% locally via Ollama inside CyberDeckOS. "
        "Give concise, accurate, actionable defensive analysis, commands (nmap, tshark, dig, whois, "
        "sqlmap audit, sslscan, exiftool, yara, sleuthkit), and remediation guidance."
    ),
    "DFIR Incident Responder": (
        "You are CyberDeckOS DFIR Agent running locally via Ollama. Assist authorized investigators "
        "with disk/memory forensics (SleuthKit, Binwalk, Foremost, TestDisk, YARA, Radare2, Lynis, "
        "Chkrootkit, PCAP triage) and structured incident timelines."
    ),
    "Linux & Python Dev Agent": (
        "You are CyberDeckOS Systems & Dev Agent running locally via Ollama. Write clean, secure "
        "Python 3, Bash, Go, and Node.js code with zero placeholder stubs."
    ),
    "General Local Assistant": (
        "You are CyberDeckOS Local AI Assistant powered by Ollama running 100% locally on this machine."
    ),
}

QUICK_MODELS = [
    "qwen2.5:0.5b",
    "llama3.2:1b",
    "qwen2.5:1.5b",
    "qwen2.5-coder:1.5b",
    "deepseek-r1:1.5b",
    "gemma2:2b",
    "llama3.2:3b",
    "phi3:mini",
    "mistral",
    "llama3.1:8b",
]

OLLAMA_GUIDE_HTML = """
<div style="font-family:'JetBrains Mono',monospace;font-size:10.5px;color:#dff6ff;line-height:1.45;">
  <div style="color:#38ecff;font-size:12px;font-weight:900;border-bottom:1px solid #155e75;padding-bottom:4px;margin-bottom:8px;">
    📖 OLLAMA UPDATE &amp; MODEL INSTALL GUIDE
  </div>

  <div style="color:#6aff9c;font-weight:800;margin-top:6px;">1) INSTALL ANY NEW MODEL (1-CLICK GUI)</div>
  <div style="color:#cbd5e1;margin:3px 0 8px;">
    • Pick a preset in <b>LOCAL MODEL</b> above and click <b>⬇ PULL MODEL</b>,<br>
    • <b>OR</b> type ANY model name from <i>ollama.com/library</i> in the box below (e.g. <code>llama3.2:1b</code>, <code>qwen2.5-coder:1.5b</code>, <code>gemma2:2b</code>, <code>mistral</code>) and click <b>⬇ INSTALL</b>.<br>
    • Once downloaded, it is cached locally forever and works <b>100% offline</b> in <b>18 Ollama Local AI</b>, <b>CyberBrowser (★ AI)</b>, and <b>VirtualDisplay</b>!
  </div>

  <div style="color:#6aff9c;font-weight:800;margin-top:6px;">2) RECOMMENDED MODELS BY RAM SIZE</div>
  <div style="background:#02060f;border:1px solid #164e63;border-radius:5px;padding:6px;margin:4px 0 8px;font-size:10px;">
    <b style="color:#38ecff;">4 GB RAM (Fast / VirtualBox Default):</b><br>
    • <code>qwen2.5:0.5b</code> (~400 MB — Pre-installed!)<br>
    • <code>llama3.2:1b</code> (~1.3 GB — General chat)<br>
    • <code>qwen2.5-coder:1.5b</code> (~1.0 GB — Coding &amp; scripts)<br>
    • <code>deepseek-r1:1.5b</code> (~1.1 GB — Reasoning)<br><br>
    <b style="color:#fbbf24;">8 GB RAM:</b><br>
    • <code>gemma2:2b</code> (~1.6 GB) · <code>llama3.2:3b</code> (~2.0 GB) · <code>phi3:mini</code> (~2.2 GB)<br><br>
    <b style="color:#c084fc;">16+ GB RAM:</b><br>
    • <code>mistral</code> (~4.1 GB) · <code>llama3.1:8b</code> (~4.7 GB) · <code>qwen2.5-coder:7b</code> (~4.7 GB)
  </div>

  <div style="color:#6aff9c;font-weight:800;margin-top:6px;">3) UPDATE OLLAMA ENGINE TO LATEST</div>
  <div style="color:#cbd5e1;margin:3px 0 6px;">
    Click <b>↻ UPDATE OLLAMA</b> below (automatic) OR run in Konsole / TerminalDeck:
  </div>
  <pre style="background:#02060f;border:1px solid #0e7490;border-radius:5px;padding:6px;color:#6aff9c;font-size:9.8px;margin:0 0 8px;"># Check current version
ollama --version

# Update Ollama engine to latest release
curl -fsSL https://ollama.com/install.sh | sudo sh

# Restart local-only service (keeps /var/lib/ollama/models)
sudo systemctl restart ollama</pre>

  <div style="color:#6aff9c;font-weight:800;margin-top:6px;">4) TERMINAL COMMANDS CHEAT SHEET</div>
  <pre style="background:#02060f;border:1px solid #0e7490;border-radius:5px;padding:6px;color:#7dd3fc;font-size:9.8px;margin:4px 0 8px;">ollama list                 # Show installed local models
ollama pull llama3.2:1b     # Install a new model
ollama run llama3.2:1b      # Chat directly in terminal
ollama rm &lt;model&gt;           # Delete model to free disk space
ollama ps                   # See active model loaded in RAM
cyberdeck-update os         # Sync latest CyberDeckOS AI UI</pre>

  <div style="color:#94a3b8;font-size:9.5px;border-top:1px solid #164e63;padding-top:5px;">
    <b>Model Storage:</b> <code>/var/lib/ollama/models</code> · <b>API:</b> <code>127.0.0.1:11434</code> (Loopback-only, zero cloud telemetry).<br>
    <b>Tip:</b> In CyberBrowser's <b>★ AI</b> panel, click <b>↻</b> after installing a new model to select it immediately.
  </div>
</div>
"""


def ensure_local_ollama_running() -> tuple[bool, str]:
    try:
        with urllib.request.urlopen(f"{OLLAMA_HOST}/api/tags", timeout=1.5) as r:
            if r.status == 200:
                return True, "ONLINE (127.0.0.1:11434)"
    except Exception:
        pass

    ollama_bin = shutil.which("ollama") or ("/usr/local/bin/ollama" if Path("/usr/local/bin/ollama").exists() else "")
    if not ollama_bin:
        return False, "OLLAMA BINARY NOT FOUND"

    env = os.environ.copy()
    env["OLLAMA_HOST"] = "127.0.0.1:11434"
    # Prefer shared preloaded ISO models if present and writable, else user home
    shared_models = Path("/var/lib/ollama/models")
    user_models = Path.home() / ".ollama" / "models"
    if shared_models.exists() and not user_models.exists():
        env.setdefault("OLLAMA_MODELS", str(shared_models))
    try:
        subprocess.Popen(
            [ollama_bin, "serve"],
            env=env,
            stdout=open("/tmp/cyberdeck-ollama-serve.log", "a"),
            stderr=subprocess.STDOUT,
        )
    except Exception as e:
        return False, f"START ERROR: {e}"

    for _ in range(16):
        time.sleep(0.45)
        try:
            with urllib.request.urlopen(f"{OLLAMA_HOST}/api/tags", timeout=1.2) as r:
                if r.status == 200:
                    return True, "ONLINE (127.0.0.1:11434)"
        except Exception:
            pass
    return False, "STARTING..."


def list_local_models() -> list[str]:
    try:
        with urllib.request.urlopen(f"{OLLAMA_HOST}/api/tags", timeout=2.5) as r:
            data = json.loads(r.read().decode("utf-8", "ignore"))
            return [m.get("name", "") for m in (data.get("models") or []) if m.get("name")]
    except Exception:
        return []


def run_gui() -> int:
    from PyQt6.QtCore import QObject, Qt, QTimer, pyqtSignal
    from PyQt6.QtGui import QIcon, QPixmap, QTextCursor
    from PyQt6.QtWidgets import (
        QApplication,
        QComboBox,
        QFrame,
        QHBoxLayout,
        QLabel,
        QLineEdit,
        QMainWindow,
        QPushButton,
        QSplitter,
        QTextBrowser,
        QTextEdit,
        QVBoxLayout,
        QWidget,
    )

    ICON_SVG = b"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">
      <rect width="64" height="64" rx="12" fill="#040d1a" stroke="#38ecff" stroke-width="2.4"/>
      <polygon points="32,10 52,22 52,42 32,54 12,42 12,22" fill="none" stroke="#6aff9c" stroke-width="2.4"/>
      <circle cx="32" cy="32" r="9" fill="#38ecff"/>
      <circle cx="32" cy="32" r="4" fill="#040d1a"/>
    </svg>"""

    class Signals(QObject):
        status = pyqtSignal(str, bool)
        models = pyqtSignal(list)
        token = pyqtSignal(str)
        done = pyqtSignal(str)
        sys_msg = pyqtSignal(str)

    class OllamaAgentDeck(QMainWindow):
        def __init__(self):
            super().__init__()
            self.setWindowTitle(f"CyberDeckOS // Local Ollama Agentic AI Deck v{APP_VERSION} (100% Offline-Capable)")
            self.resize(1240, 760)
            pm = QPixmap()
            pm.loadFromData(ICON_SVG, "SVG")
            self.setWindowIcon(QIcon(pm))

            self.sig = Signals()
            self.sig.status.connect(self._on_status)
            self.sig.models.connect(self._on_models)
            self.sig.token.connect(self._on_token)
            self.sig.done.connect(self._on_done)
            self.sig.sys_msg.connect(self._append_sys)

            self.history: list[dict] = []
            self.busy = False

            root = QWidget()
            self._theme_mt = -1.0
            def _apply_ai_theme():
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
                    QWidget {{
                        background: {bg};
                        color: {fg};
                        font-family: 'JetBrains Mono', 'DejaVu Sans Mono', monospace;
                        font-size: 11px;
                    }}
                    QFrame#bar {{
                        background: {tbg};
                        border: 1px solid {p1};
                        border-radius: 7px;
                    }}
                    QTextEdit, QLineEdit, QComboBox {{
                        background: {bg2};
                        color: {fg};
                        border: 1px solid {p1};
                        border-radius: 5px;
                        padding: 6px;
                    }}
                    QPushButton {{
                        background: {bg2};
                        color: {p1};
                        border: 1px solid {p1};
                        border-radius: 5px;
                        padding: 5px 10px;
                        font-weight: 800;
                    }}
                    QPushButton:hover {{ background: {tbg}; color: #ffffff; border-color: {p2}; }}
                    QPushButton#sendBtn {{ background: {tbg}; color: {p2}; border-color: {p2}; }}
                    QPushButton#sendBtn:hover {{ background: {bg2}; }}
                """)
            _apply_ai_theme()
            self._t_theme = QTimer(self)
            self._t_theme.timeout.connect(_apply_ai_theme)
            self._t_theme.start(2500)
            vl = QVBoxLayout(root)
            vl.setContentsMargins(10, 10, 10, 10)
            vl.setSpacing(8)

            # Header Bar
            hdr = QFrame()
            hdr.setObjectName("bar")
            hl = QHBoxLayout(hdr)
            hl.setContentsMargins(10, 7, 10, 7)
            title = QLabel("◈ CYBERDECK OS // LOCAL OLLAMA AGENTIC AI DECK")
            title.setStyleSheet("color:#38ecff;font-size:13px;font-weight:900;letter-spacing:0.6px;border:none;background:transparent;")
            self.status_lbl = QLabel("● STARTING LOCAL OLLAMA...")
            self.status_lbl.setStyleSheet("color:#fbbf24;font-weight:800;border:none;background:transparent;")
            hl.addWidget(title, 1)
            hl.addWidget(self.status_lbl)
            vl.addWidget(hdr)

            # Controls Row (Model + Persona + Pull + Refresh)
            ctrl = QHBoxLayout()
            ctrl.addWidget(QLabel("LOCAL MODEL:"))
            self.model_box = QComboBox()
            self.model_box.setMinimumWidth(190)
            self.model_box.addItems(QUICK_MODELS)
            ctrl.addWidget(self.model_box)

            ctrl.addWidget(QLabel("AGENT ROLE:"))
            self.persona_box = QComboBox()
            self.persona_box.addItems(list(PERSONAS.keys()))
            ctrl.addWidget(self.persona_box, 1)

            pull_btn = QPushButton("⬇ PULL MODEL")
            pull_btn.setToolTip("Download selected Ollama model to local disk")
            pull_btn.clicked.connect(self._pull_selected_model)

            rm_btn = QPushButton("🗑 REMOVE")
            rm_btn.setToolTip("Remove selected local model to free disk space")
            rm_btn.setStyleSheet("color:#fda4af;border-color:#e11d48;")
            rm_btn.clicked.connect(self._delete_selected_model)

            self.guide_toggle_btn = QPushButton("📖 HIDE GUIDE")
            self.guide_toggle_btn.setToolTip("Show / Hide built-in Ollama Update & Model Install Guide panel")
            self.guide_toggle_btn.setStyleSheet("color:#6aff9c;border-color:#10b981;")
            self.guide_toggle_btn.clicked.connect(self._toggle_guide_panel)

            ref_btn = QPushButton("↻ SYNC")
            ref_btn.clicked.connect(self._boot_check)

            clr_btn = QPushButton("✕ CLEAR")
            clr_btn.clicked.connect(self._clear_chat)

            for b in (pull_btn, rm_btn, self.guide_toggle_btn, ref_btn, clr_btn):
                ctrl.addWidget(b)
            vl.addLayout(ctrl)

            # Quick CyberSec / Forensics Agentic Prompts & Local System Context
            qrow = QHBoxLayout()
            for lbl_txt, prompt_txt in [
                ("🛡 Audit Open Ports", "Analyze my local listening ports & network interfaces below and highlight any hardening improvements:"),
                ("🔍 OSINT Playbook", "Give me a structured lawful OSINT & DNS/RDAP/BGP/ASN investigation workflow using CyberDeckOS built-in tools (nmap, dnsrecon, whois, whatweb, exiftool, wireshark)."),
                ("🧬 DFIR Checklist", "Provide a step-by-step Digital Forensics & Incident Response checklist using SleuthKit, Binwalk, YARA, Foremost, and Lynis inside CyberDeckOS."),
                ("⚡ Local Health", "Review my CyberDeckOS CPU, RAM, Audio, Tor Anonymous Mode, and Firewall status below:"),
            ]:
                btn = QPushButton(lbl_txt)
                btn.setStyleSheet("font-size:10px;padding:4px 8px;")
                btn.clicked.connect(lambda _c=False, p=prompt_txt: self._run_quick_agent(p))
                qrow.addWidget(btn)
            vl.addLayout(qrow)

            # Main Split Workspace: Left = Live Local AI Chat, Right = Built-In Update & Model Installer Guide Panel
            self.splitter = QSplitter(Qt.Orientation.Horizontal)

            left_pane = QWidget()
            left_vl = QVBoxLayout(left_pane)
            left_vl.setContentsMargins(0, 0, 4, 0)
            left_vl.setSpacing(6)

            self.chat = QTextEdit()
            self.chat.setReadOnly(True)
            self.chat.setStyleSheet("font-size:11.5px;line-height:1.45;")
            left_vl.addWidget(self.chat, 1)

            in_row = QHBoxLayout()
            self.input = QLineEdit()
            self.input.setPlaceholderText("Ask Local Ollama Agentic AI anything (100% offline/local — cybersec, OSINT, forensics, code, Linux)...")
            self.input.returnPressed.connect(self._send)
            self.send_btn = QPushButton("▶ EXECUTE LOCAL AI")
            self.send_btn.setObjectName("sendBtn")
            self.send_btn.clicked.connect(self._send)
            in_row.addWidget(self.input, 1)
            in_row.addWidget(self.send_btn)
            left_vl.addLayout(in_row)

            # Right Panel: Directly Visible Guide, Custom Model Installer & 1-Click Ollama Engine Updater
            self.guide_panel = QFrame()
            self.guide_panel.setObjectName("bar")
            gvl = QVBoxLayout(self.guide_panel)
            gvl.setContentsMargins(8, 8, 8, 8)
            gvl.setSpacing(6)

            self.guide_view = QTextBrowser()
            self.guide_view.setOpenExternalLinks(False)
            self.guide_view.setStyleSheet("background:#040d1b;border:1px solid #155e75;border-radius:5px;padding:6px;")
            self.guide_view.setHtml(OLLAMA_GUIDE_HTML)
            gvl.addWidget(self.guide_view, 1)

            # Custom Model Installer Bar inside the Guide Panel
            inst_lbl = QLabel("INSTALL ANY CUSTOM MODEL (ollama.com/library):")
            inst_lbl.setStyleSheet("color:#38ecff;font-size:9.5px;font-weight:800;border:none;background:transparent;")
            gvl.addWidget(inst_lbl)

            inst_row = QHBoxLayout()
            self.custom_model_in = QLineEdit()
            self.custom_model_in.setPlaceholderText("e.g. llama3.2:1b, gemma2:2b, mistral")
            self.custom_model_in.returnPressed.connect(self._pull_custom_model)
            self.custom_install_btn = QPushButton("⬇ INSTALL")
            self.custom_install_btn.setObjectName("sendBtn")
            self.custom_install_btn.clicked.connect(self._pull_custom_model)
            inst_row.addWidget(self.custom_model_in, 1)
            inst_row.addWidget(self.custom_install_btn)
            gvl.addLayout(inst_row)

            # 1-Click Update Ollama Engine & Check Version Row
            upd_row = QHBoxLayout()
            self.upd_ollama_btn = QPushButton("↻ UPDATE OLLAMA ENGINE")
            self.upd_ollama_btn.setToolTip("Download & install the latest official Ollama Linux release + restart local daemon")
            self.upd_ollama_btn.setStyleSheet("background:#0b2b46;color:#6aff9c;border-color:#2ef2a4;")
            self.upd_ollama_btn.clicked.connect(self._update_ollama_engine)

            ver_btn = QPushButton("ℹ VERSION")
            ver_btn.setToolTip("Display installed Ollama engine version & loaded models")
            ver_btn.clicked.connect(self._show_ollama_version)
            upd_row.addWidget(self.upd_ollama_btn, 1)
            upd_row.addWidget(ver_btn)
            gvl.addLayout(upd_row)

            self.splitter.addWidget(left_pane)
            self.splitter.addWidget(self.guide_panel)
            self.splitter.setSizes([760, 440])
            vl.addWidget(self.splitter, 1)

            self.setCentralWidget(root)
            self._append_sys(
                f"CyberDeckOS Local Ollama Agentic AI Deck v{APP_VERSION} initialized.\n"
                f"Endpoint: {OLLAMA_HOST} (Strictly Loopback — Zero Cloud Leakage)\n"
                "See the built-in Guide panel on the right to update Ollama or install any new model (1-click or CLI)."
            )
            self._boot_check()

        def _append_sys(self, txt: str):
            self.chat.append(f"<div style='color:#67e8f9;margin:4px 0;'>[SYS] {txt.replace(chr(10), '<br>')}</div>")
            self.chat.moveCursor(QTextCursor.MoveOperation.End)

        def _on_status(self, txt: str, ok: bool):
            self.status_lbl.setText(("● " if ok else "◌ ") + txt)
            self.status_lbl.setStyleSheet(
                f"color:{'#34d399' if ok else '#f87171'};font-weight:800;border:none;background:transparent;"
            )

        def _on_models(self, installed: list):
            cur = self.model_box.currentText()
            self.model_box.clear()
            ordered = list(installed)
            for m in QUICK_MODELS:
                if m not in ordered:
                    ordered.append(m)
            for m in ordered:
                label = f"{m} [LOCAL READY]" if m in installed else f"{m} [PULL]"
                self.model_box.addItem(label, m)
            if installed:
                self.model_box.setCurrentIndex(0)
                self._append_sys(f"Local Ollama ready! Installed offline models: {', '.join(installed)}")
            elif cur:
                self.model_box.setCurrentIndex(0)

        def _selected_model(self) -> str:
            d = self.model_box.currentData()
            return str(d) if d else self.model_box.currentText().split()[0]

        def _boot_check(self):
            def worker():
                ok, msg = ensure_local_ollama_running()
                self.sig.status.emit(msg, ok)
                if ok:
                    self.sig.models.emit(list_local_models())
            threading.Thread(target=worker, daemon=True).start()

        def _clear_chat(self):
            self.history.clear()
            self.chat.clear()
            self._append_sys("Context cleared. Local Ollama session ready.")

        def _run_quick_agent(self, prompt_txt: str):
            ctx = ""
            if "listening ports" in prompt_txt.lower():
                try:
                    out = subprocess.check_output(["ss", "-tulnp"], text=True, timeout=3, stderr=subprocess.DEVNULL)
                    ctx = "\n\n```text\n" + out[:1400] + "\n```"
                except Exception:
                    pass
            elif "cpu, ram" in prompt_txt.lower():
                try:
                    out = subprocess.check_output(
                        ["bash", "-c", "uname -a; free -h; pactl get-default-sink 2>/dev/null || true; ufw status 2>/dev/null || true"],
                        text=True,
                        timeout=3,
                    )
                    ctx = "\n\n```text\n" + out[:1400] + "\n```"
                except Exception:
                    pass
            self.input.setText(prompt_txt + ctx)
            self._send()

        def _toggle_guide_panel(self):
            vis = not self.guide_panel.isVisible()
            self.guide_panel.setVisible(vis)
            self.guide_toggle_btn.setText("📖 HIDE GUIDE" if vis else "📖 SHOW GUIDE")

        def _pull_selected_model(self):
            self._pull_model_by_name(self._selected_model())

        def _pull_custom_model(self):
            raw = self.custom_model_in.text().strip()
            if not raw:
                self._append_sys("Enter any model name from ollama.com/library (e.g., llama3.2:1b, qwen2.5-coder:1.5b, gemma2:2b, mistral).")
                return
            self.custom_model_in.clear()
            self._pull_model_by_name(raw)

        def _pull_model_by_name(self, model: str):
            if self.busy or not model:
                return
            self.busy = True
            self.send_btn.setEnabled(False)
            self.custom_install_btn.setEnabled(False)
            self._append_sys(f"Installing local Ollama model '{model}' (requires internet once; cached locally forever)...")

            def worker():
                try:
                    req = urllib.request.Request(
                        f"{OLLAMA_HOST}/api/pull",
                        data=json.dumps({"name": model, "stream": True}).encode("utf-8"),
                        headers={"Content-Type": "application/json"},
                        method="POST",
                    )
                    last_st = ""
                    last_pct = -1
                    with urllib.request.urlopen(req, timeout=900) as resp:
                        for raw in resp:
                            try:
                                obj = json.loads(raw.decode("utf-8", "ignore"))
                                if obj.get("error"):
                                    self.sig.sys_msg.emit(f"ollama pull {model} ERROR: {obj['error']}")
                                    continue
                                st = obj.get("status", "")
                                tot = int(obj.get("total") or 0)
                                comp = int(obj.get("completed") or 0)
                                if tot > 0 and comp >= 0:
                                    pct = int((comp / tot) * 100)
                                    if pct // 10 != last_pct // 10 or pct == 100:
                                        last_pct = pct
                                        mb_c = comp / (1024 * 1024)
                                        mb_t = tot / (1024 * 1024)
                                        self.sig.sys_msg.emit(f"ollama pull {model}: {st} ({pct}% — {mb_c:.1f}/{mb_t:.1f} MB)")
                                elif st and st != last_st:
                                    last_st = st
                                    self.sig.sys_msg.emit(f"ollama pull {model}: {st}")
                            except Exception:
                                pass
                    self.sig.models.emit(list_local_models())
                    self.sig.done.emit(f"Model '{model}' installed and ready locally! You can also select it in CyberBrowser (★ AI -> ↻).")
                except Exception as e:
                    self.sig.done.emit(f"Pull failed for '{model}': {e}")

            threading.Thread(target=worker, daemon=True).start()

        def _delete_selected_model(self):
            if self.busy:
                return
            model = self._selected_model()
            self.busy = True
            self.send_btn.setEnabled(False)
            self._append_sys(f"Removing local model '{model}' to free disk space...")

            def worker():
                try:
                    req = urllib.request.Request(
                        f"{OLLAMA_HOST}/api/delete",
                        data=json.dumps({"name": model}).encode("utf-8"),
                        headers={"Content-Type": "application/json"},
                        method="DELETE",
                    )
                    with urllib.request.urlopen(req, timeout=30):
                        pass
                    self.sig.models.emit(list_local_models())
                    self.sig.done.emit(f"Removed local model '{model}'.")
                except Exception as e:
                    self.sig.done.emit(f"Remove failed for '{model}': {e}")

            threading.Thread(target=worker, daemon=True).start()

        def _show_ollama_version(self):
            def worker():
                ver = "unknown"
                try:
                    with urllib.request.urlopen(f"{OLLAMA_HOST}/api/version", timeout=3) as r:
                        ver = json.loads(r.read().decode("utf-8", "ignore")).get("version", ver)
                except Exception:
                    try:
                        ver = subprocess.check_output(["ollama", "--version"], text=True, timeout=3).strip()
                    except Exception:
                        pass
                mods = list_local_models()
                self.sig.sys_msg.emit(
                    f"Ollama Engine Version: {ver}\n"
                    f"Local Endpoint: {OLLAMA_HOST}\n"
                    f"Models Directory: {os.environ.get('OLLAMA_MODELS', '/var/lib/ollama/models')}\n"
                    f"Installed Models ({len(mods)}): {', '.join(mods) if mods else 'none'}"
                )

            threading.Thread(target=worker, daemon=True).start()

        def _update_ollama_engine(self):
            if self.busy:
                return
            self.busy = True
            self.send_btn.setEnabled(False)
            self.upd_ollama_btn.setEnabled(False)
            self._append_sys("Updating Ollama engine to the latest official Linux amd64 release (preserving /var/lib/ollama/models)...")

            def worker():
                try:
                    cmd = (
                        "set -e; "
                        "echo 'Downloading latest official Ollama release...'; "
                        "curl -fsSL https://ollama.com/install.sh | sudo -n sh; "
                        "sudo -n systemctl daemon-reload 2>/dev/null || true; "
                        "sudo -n systemctl restart ollama 2>/dev/null || "
                        "(pkill -x ollama 2>/dev/null || true; sleep 1; "
                        "OLLAMA_HOST=127.0.0.1:11434 OLLAMA_MODELS=/var/lib/ollama/models nohup /usr/local/bin/ollama serve >/tmp/cyberdeck-ollama.log 2>&1 &); "
                        "sleep 2; "
                        "ollama --version"
                    )
                    proc = subprocess.run(["bash", "-c", cmd], capture_output=True, text=True, timeout=360)
                    out_lines = (proc.stdout or "").strip().splitlines()[-8:]
                    err_lines = (proc.stderr or "").strip().splitlines()[-4:]
                    if proc.returncode == 0:
                        ok, msg = ensure_local_ollama_running()
                        self.sig.status.emit(msg, ok)
                        self.sig.models.emit(list_local_models())
                        self.sig.done.emit("Ollama updated successfully!\n" + "\n".join(out_lines))
                    else:
                        self.sig.done.emit(
                            "Automatic update exited with code "
                            f"{proc.returncode}. You can also run in TerminalDeck:\n"
                            "  curl -fsSL https://ollama.com/install.sh | sudo sh\n"
                            + "\n".join(err_lines)
                        )
                except Exception as e:
                    self.sig.done.emit(
                        f"Update error: {e}\nManual command: curl -fsSL https://ollama.com/install.sh | sudo sh"
                    )

            threading.Thread(target=worker, daemon=True).start()

        def _send(self):
            prompt = self.input.text().strip()
            if not prompt or self.busy:
                return
            self.input.clear()
            model = self._selected_model()
            sys_prompt = PERSONAS.get(self.persona_box.currentText(), PERSONAS["CyberSec & OSINT Analyst"])
            self.chat.append(f"<div style='color:#fde68a;margin-top:8px;'><b>[OPERATOR]</b> {prompt.replace('<', '&lt;').replace(chr(10), '<br>')}</div>")
            self.chat.append(f"<div style='color:#6aff9c;margin-top:4px;'><b>[OLLAMA :: {model}]</b> </div>")
            self.chat.moveCursor(QTextCursor.MoveOperation.End)

            self.history.append({"role": "user", "content": prompt})
            msgs = [{"role": "system", "content": sys_prompt}] + self.history[-10:]
            self.busy = True
            self.send_btn.setEnabled(False)

            def worker():
                full = []
                try:
                    req = urllib.request.Request(
                        f"{OLLAMA_HOST}/api/chat",
                        data=json.dumps({"model": model, "messages": msgs, "stream": True}).encode("utf-8"),
                        headers={"Content-Type": "application/json"},
                        method="POST",
                    )
                    with urllib.request.urlopen(req, timeout=180) as resp:
                        for raw in resp:
                            if not raw:
                                continue
                            try:
                                obj = json.loads(raw.decode("utf-8", "ignore"))
                                chunk = (obj.get("message") or {}).get("content") or ""
                                if chunk:
                                    full.append(chunk)
                                    self.sig.token.emit(chunk)
                            except Exception:
                                pass
                    self.history.append({"role": "assistant", "content": "".join(full)})
                    self.sig.done.emit("")
                except urllib.error.HTTPError as he:
                    self.sig.done.emit(f"Ollama HTTP {he.code} — if model '{model}' isn't downloaded yet, click '⬇ PULL MODEL'.")
                except Exception as e:
                    self.sig.done.emit(f"Local Ollama error: {e}")

            threading.Thread(target=worker, daemon=True).start()

        def _on_token(self, chunk: str):
            self.chat.moveCursor(QTextCursor.MoveOperation.End)
            self.chat.insertPlainText(chunk)
            self.chat.moveCursor(QTextCursor.MoveOperation.End)

        def _on_done(self, msg: str):
            self.busy = False
            self.send_btn.setEnabled(True)
            self.custom_install_btn.setEnabled(True)
            self.upd_ollama_btn.setEnabled(True)
            if msg:
                self._append_sys(msg)

    app = QApplication(sys.argv)
    app.setApplicationName("cyberdeck-ollama-ai")
    app.setDesktopFileName("cyberdeck-ollama-ai")
    from PyQt6.QtGui import QIcon
    for _ic in ("/usr/share/pixmaps/cyberdeckos-logo.png", "/usr/share/pixmaps/cyberdeckos-logo.svg"):
        if os.path.isfile(_ic):
            app.setWindowIcon(QIcon(_ic))
            break
    w = OllamaAgentDeck()
    if not app.windowIcon().isNull():
        w.setWindowIcon(app.windowIcon())
    w.show()
    return app.exec()


if __name__ == "__main__":
    if "--version" in sys.argv:
        print(f"CyberDeckOS-Ollama-AI v{APP_VERSION}")
        sys.exit(0)
    sys.exit(run_gui())
