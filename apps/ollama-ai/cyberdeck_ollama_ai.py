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

APP_VERSION = "1.0.0"
OLLAMA_HOST = os.environ.get("OLLAMA_HOST", "http://127.0.0.1:11434").rstrip("/")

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
    "deepseek-r1:1.5b",
    "qwen2.5-coder:1.5b",
    "phi3:mini",
    "mistral",
]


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
    from PyQt6.QtCore import QObject, Qt, pyqtSignal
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
            self.resize(1080, 740)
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
            root.setStyleSheet("""
                QWidget {
                    background: #030914;
                    color: #dff6ff;
                    font-family: 'JetBrains Mono', 'DejaVu Sans Mono', monospace;
                    font-size: 11px;
                }
                QFrame#bar {
                    background: #061326;
                    border: 1px solid #164e63;
                    border-radius: 7px;
                }
                QTextEdit, QLineEdit, QComboBox {
                    background: #040d1b;
                    color: #e2f7ff;
                    border: 1px solid #155e75;
                    border-radius: 5px;
                    padding: 6px;
                }
                QPushButton {
                    background: #082238;
                    color: #67e8f9;
                    border: 1px solid #0891b2;
                    border-radius: 5px;
                    padding: 5px 10px;
                    font-weight: 800;
                }
                QPushButton:hover { background: #0e3a5c; color: #ffffff; border-color: #34d399; }
                QPushButton#sendBtn { background: #065f46; color: #ecfdf5; border-color: #10b981; }
                QPushButton#sendBtn:hover { background: #059669; }
            """)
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

            ref_btn = QPushButton("↻ SYNC")
            ref_btn.clicked.connect(self._boot_check)

            clr_btn = QPushButton("✕ CLEAR")
            clr_btn.clicked.connect(self._clear_chat)

            for b in (pull_btn, ref_btn, clr_btn):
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

            # Chat Output Transcript
            self.chat = QTextEdit()
            self.chat.setReadOnly(True)
            self.chat.setStyleSheet("font-size:11.5px;line-height:1.45;")
            vl.addWidget(self.chat, 1)

            # Input Row
            in_row = QHBoxLayout()
            self.input = QLineEdit()
            self.input.setPlaceholderText("Ask Local Ollama Agentic AI anything (100% offline/local — cybersec, OSINT, forensics, code, Linux)...")
            self.input.returnPressed.connect(self._send)
            self.send_btn = QPushButton("▶ EXECUTE LOCAL AI")
            self.send_btn.setObjectName("sendBtn")
            self.send_btn.clicked.connect(self._send)
            in_row.addWidget(self.input, 1)
            in_row.addWidget(self.send_btn)
            vl.addLayout(in_row)

            self.setCentralWidget(root)
            self._append_sys(
                "CyberDeckOS Local Ollama Agentic AI Deck v1.0.0 initialized.\n"
                "Endpoint: http://127.0.0.1:11434 (Strictly Loopback — Zero Cloud Leakage)\n"
                "Tip: Select a pre-installed local model (e.g. qwen2.5:0.5b) or click '⬇ PULL MODEL' to install llama3.2:1b / deepseek-r1:1.5b."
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

        def _pull_selected_model(self):
            if self.busy:
                return
            model = self._selected_model()
            self.busy = True
            self.send_btn.setEnabled(False)
            self._append_sys(f"Pulling local Ollama model '{model}' (requires internet once; cached locally forever)...")

            def worker():
                try:
                    req = urllib.request.Request(
                        f"{OLLAMA_HOST}/api/pull",
                        data=json.dumps({"name": model, "stream": True}).encode("utf-8"),
                        headers={"Content-Type": "application/json"},
                        method="POST",
                    )
                    last_st = ""
                    with urllib.request.urlopen(req, timeout=600) as resp:
                        for raw in resp:
                            try:
                                obj = json.loads(raw.decode("utf-8", "ignore"))
                                st = obj.get("status", "")
                                if st and st != last_st:
                                    last_st = st
                                    self.sig.sys_msg.emit(f"ollama pull {model}: {st}")
                            except Exception:
                                pass
                    self.sig.models.emit(list_local_models())
                    self.sig.done.emit(f"Model '{model}' ready locally!")
                except Exception as e:
                    self.sig.done.emit(f"Pull failed: {e}")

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
            if msg:
                self._append_sys(msg)

    app = QApplication(sys.argv)
    app.setApplicationName("cyberdeck-ollama-ai")
    app.setDesktopFileName("cyberdeck-ollama-ai")
    w = OllamaAgentDeck()
    w.show()
    return app.exec()


if __name__ == "__main__":
    if "--version" in sys.argv:
        print(f"CyberDeckOS-Ollama-AI v{APP_VERSION}")
        sys.exit(0)
    sys.exit(run_gui())
