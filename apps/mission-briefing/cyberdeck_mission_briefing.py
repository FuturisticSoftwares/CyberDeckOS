#!/usr/bin/env python3
"""
CyberDeckOS v3.4.0 — 35 Mission Briefing & Classified Tactical Command Center
WhiteHatDev | FuturisticSoftwares

Combines:
  1. Operator Login Sequence, Cinematic Quantum Boot Add-On, HUD Text & Deployment Player
  2. Operator Mission Briefing System v1.0 (Dynamic Operation Code, Threat Classification,
     Intel Summary, Execution Protocol Phases I-IV, Operator Directives & SHA-256 Export)
  3. Classified Government-Tactical UI Pack (Threat Analysis Panel, Forensic Operations
     Panel, Command & Control Panel, Threat Level GREEN/AMBER/RED/BLACK & Priority Alerts)
  4. Hacker-Style Combined Theme Sound Cue Board (All 16 Real Synthesized WAV Cues)
  5. Official CyberDeckOS Mission Statement, Full Product Overview, Vision & Feature Suite
"""
import datetime
import hashlib
import json
import os
import random
import shutil
import subprocess
import sys
from pathlib import Path

APP_VERSION = "3.4.0"

SOUND_DIRS = [
    Path("/usr/share/cyberdeckos/sounds"),
    Path(__file__).resolve().parent.parent.parent / "desktop" / "sounds",
]

SOUND_CUES = [
    ("System & Boot Sounds", "01_quantum_pulse_boot.wav", "Quantum Pulse Boot", "Low-frequency hum rising into a sharp digital ping"),
    ("System & Boot Sounds", "02_cipher_lock_engage.wav", "Cipher Lock Engage", "Metallic click followed by a soft encrypted chime"),
    ("System & Boot Sounds", "03_kernel_sync_sweep.wav", "Kernel Sync Sweep", "Sweeping sonar-like tone with glitch accents"),
    ("System & Boot Sounds", "04_threat_grid_activation.wav", "Threat-Grid Activation", "Layered beeps forming a tactical scan pattern"),
    ("Operational Sounds", "05_forensic_capture_start.wav", "Forensic Capture Start", "Crisp tap + rapid data-stream chirps"),
    ("Operational Sounds", "06_intel_sync_complete.wav", "Intel Sync Complete", "Short harmonic tri-tone, clean and futuristic"),
    ("Operational Sounds", "07_secure_node_link.wav", "Secure Node Link", "Deep bass thump followed by stable resonance"),
    ("Operational Sounds", "08_dark_ops_stealth_mode.wav", "Dark-Ops Stealth Mode", "Muted pulse with subtle distortion tail"),
    ("Warning & Alert Sounds", "09_high_risk_threat.wav", "High-Risk Threat Detected", "Sharp double-beep + rising alarm tone"),
    ("Warning & Alert Sounds", "10_unauthorized_access.wav", "Unauthorized Access Attempt", "Glitch burst + metallic warning ping"),
    ("Warning & Alert Sounds", "11_gov_priority_alert.wav", "Government-Grade Priority Alert", "Heavy tactical drum hit + siren sweep"),
    ("Warning & Alert Sounds", "12_cyberpunk_hazard_signal.wav", "Cyberpunk Hazard Signal", "Synth buzz with rapid stutter"),
    ("Ambient HUD Sounds", "13_military_tactical_hud.wav", "Military Tactical HUD", "Faint radio static + soft command-line ticks"),
    ("Ambient HUD Sounds", "14_cyberpunk_neon_hud.wav", "Cyberpunk Neon HUD", "Glowing synth hum with intermittent sparkles"),
    ("Ambient HUD Sounds", "15_futuristic_ai_hud.wav", "Futuristic AI HUD", "Airy digital shimmer with micro-oscillations"),
    ("Ambient HUD Sounds", "16_dark_ops_shadow_hud.wav", "Dark-Ops Shadow HUD", "Low rumble + subtle heartbeat-like pulses"),
]

SEQUENCES = {
    "Operator Login Sequence (Combined Tactical)": [
        "------------------------------------------------------------",
        "[ CyberDeckOS // WhiteHatDev | FuturisticSoftwares ]",
        "------------------------------------------------------------",
        "> Establishing Secure Operator Channel...",
        "> Verifying Identity Token...",
        "> Biometric Hash: MATCHED",
        "> Clearance Level: OMEGA // Government-Grade Tactical Access",
        "> Initiating Multi-Layer Encryption Handshake...",
        "> Neural Threat-Analysis Engine: ONLINE",
        "> Dark-Ops Stealth Protocol: ACTIVE",
        "> Cyberpunk Interface Overlay: LOADED",
        "> Military Tactical HUD: SYNCHRONIZED",
        "------------------------------------------------------------",
        "ACCESS GRANTED",
        "Welcome, Operator.",
        "Your mission: Protect the people. Protect the nation. Protect the grid.",
        "------------------------------------------------------------",
    ],
    "Cinematic Quantum Boot Add-On": [
        "[ CyberDeckOS // WhiteHatDev | FuturisticSoftwares ]",
        "----------------------------------------------------",
        "> Initiating Quantum Secure Boot...",
        "> Authenticating System Identity... VERIFIED",
        "> Engaging Multi-Layer Encryption Shields...",
        "> Loading Cyber-Forensic Kernel Modules...",
        "> Activating Neural Threat-Analysis Engine...",
        "> Synchronizing Intelligence Feeds...",
        "> Establishing Encrypted Analyst Link...",
        "> Scanning Perimeter for Hostile Signals...",
        "> Threat Level: Nominal",
        "----------------------------------------------------",
        "SYSTEM ONLINE",
        "Welcome Operative. Maintain vigilance. Protect the grid.",
    ],
    "Mission Briefing Initialization": [
        "------------------------------------------------------------",
        "[ CyberDeckOS // Mission Briefing Interface v1.0 ]",
        "------------------------------------------------------------",
        "> Establishing Secure Briefing Channel...",
        "> Clearance Verification: LEVEL OMEGA",
        "> Encryption Layers: TRIPLE-LOCKED",
        "> Tactical Intelligence Feed: ONLINE",
        "> Dark-Ops Surveillance Sync: COMPLETE",
        "> Government-Grade Data Integrity: VERIFIED",
        "------------------------------------------------------------",
        "BRIEFING CHANNEL SECURED — Awaiting Mission Packet...",
        "------------------------------------------------------------",
    ],
    "Mission Deployment Sequence": [
        "------------------------------------------------------------",
        "CyberDeckOS // Deployment Sequence",
        "------------------------------------------------------------",
        "> Loading Mission Packet...",
        "> Aligning Tactical HUD...",
        "> Syncing Government-Grade Intel Channels...",
        "> Preparing Dark-Ops Stealth Layer...",
        "> Activating Futuristic Threat-Prediction Engine...",
        "------------------------------------------------------------",
        "DEPLOYMENT READY",
        "Operator, proceed with mission execution.",
        "Protect the people. Protect the nation. Protect the grid.",
        "------------------------------------------------------------",
    ],
    "Optional Cinematic Boot Outro": [
        "----------------------------------------------------",
        "CyberDeckOS Operational.",
        "All systems calibrated.",
        "All defenses aligned.",
        "Reality is analog. Threats are digital. Defense is CyberDeckOS.",
        "Every byte tells a story. Every artifact reveals the truth.",
        "Your mission: Protect the people. Protect the nation. Protect the grid.",
        "----------------------------------------------------",
    ],
}

OP_NAMES = ["VALKYRIE", "AEGIS", "SENTINEL", "VANGUARD", "BASTION", "ORION", "PHANTOM", "IRONCLAD", "PALADIN", "CITADEL"]

OVERVIEW_TEXT = """CYBERDECK OS v3.4.0  //  WhiteHatDev | FuturisticSoftwares
====================================================================

CORE IDENTITY
CyberDeckOS is a security-focused operating system built for cybersecurity
professionals. It delivers advanced tools for digital forensics, investigation,
and threat analysis, helping protect people, national infrastructure, and
government institutions against scammers, attackers, hackers, fraudsters,
cyber-criminals, and organized hacking groups.

MISSION STATEMENT
CyberDeckOS exists to enhance global cyber resilience by equipping cybersecurity
professionals with powerful, reliable, and future-ready tools for digital
forensics, threat intelligence, and investigative operations. Our mission is to
protect people, strengthen national security, and support government agencies in
defending against cyber-criminals, fraud networks, hackers, scammers, and
organized digital threat groups.

VISION STATEMENT
CyberDeckOS envisions a future where cybersecurity professionals operate with
unmatched clarity, precision, and technological advantage — empowering defenders
with intelligent, adaptive, and forensic-ready tools.

CORE FEATURE SUITE
  [1] Integrated Digital Forensics Suite (Acquisition, Disk, Memory, Artifacts)
  [2] Incident Response Framework (Triage, Containment, Structured Workflows)
  [3] Threat Intelligence Engine (Real-Time Signatures & Behavioral Analysis)
  [4] Secure Reporting Tools (Automated SHA-256 Chain-of-Custody Dossiers)
  [5] Encrypted Workspace Environment (Isolated, Tamper-Proof Operations)
  [6] Hardened OS Kernel + Optimized Resource Handling + Adaptive Policies
  [7] Analyst-Focused Tactical Interface + CLI Power Tools + Audit Compliance
"""


def find_sound(filename: str) -> Path | None:
    for d in SOUND_DIRS:
        p = d / filename
        if p.is_file():
            return p
    return None


def play_sound(filename: str) -> bool:
    p = find_sound(filename)
    if not p:
        return False
    for player in ("pw-play", "paplay", "aplay"):
        exe = shutil.which(player)
        if exe:
            try:
                subprocess.Popen([exe, str(p)], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
                return True
            except OSError:
                pass
    return False


def print_cli_sequence(seq_name: str):
    lines = SEQUENCES.get(seq_name, SEQUENCES["Operator Login Sequence (Combined Tactical)"])
    for ln in lines:
        print(ln)


def launch_gui():
    from PyQt6.QtCore import Qt, QTimer
    from PyQt6.QtGui import QIcon
    from PyQt6.QtWidgets import (
        QApplication, QComboBox, QFileDialog, QFormLayout, QFrame, QGridLayout,
        QGroupBox, QHBoxLayout, QLabel, QLineEdit, QMainWindow, QMessageBox,
        QProgressBar, QPushButton, QScrollArea, QTabWidget, QTextEdit, QVBoxLayout, QWidget,
    )

    app = QApplication(sys.argv)
    app.setDesktopFileName("cyberdeck-mission-briefing")
    for ic in ("/usr/share/pixmaps/cyberdeckos-logo.png", "/usr/share/icons/hicolor/scalable/apps/cyberdeckos-logo.svg"):
        if os.path.isfile(ic):
            app.setWindowIcon(QIcon(ic))
            break

    win = QMainWindow()
    win.setWindowIcon(app.windowIcon())
    win.setWindowTitle(f"CyberDeckOS v{APP_VERSION} // Mission Briefing & Classified Tactical Command")
    win.resize(940, 620)
    win.setMinimumSize(780, 520)
    win.setStyleSheet("""
        QMainWindow, QWidget { background: #02070d; color: #d8eef5; font-family: 'JetBrains Mono', monospace; font-size: 11px; }
        QTabWidget::pane { border: 1px solid #2b6f85; background: #030b14; }
        QTabBar::tab { background: #061522; color: #84a8b6; border: 1px solid #1e4d5e; padding: 7px 12px; margin-right: 2px; font-weight: bold; }
        QTabBar::tab:selected { background: #0c2c3d; color: #d8eef5; border-color: #4ec2da; }
        QGroupBox { border: 1px solid #255d70; margin-top: 10px; padding: 10px 8px 8px 8px; font-weight: bold; color: #4ec2da; }
        QGroupBox::title { subcontrol-origin: margin; left: 8px; padding: 0 4px; }
        QPushButton { background: #081e2c; border: 1px solid #4ec2da; color: #d8eef5; padding: 6px 11px; font-weight: bold; }
        QPushButton:hover { background: #10374c; color: #ffffff; }
        QLineEdit, QTextEdit, QComboBox { background: #04101a; border: 1px solid #255d70; color: #d8eef5; padding: 5px; }
        QProgressBar { border: 1px solid #287084; background: #04101a; height: 14px; text-align: center; color: #d8eef5; }
        QProgressBar::chunk { background: #4ec2da; }
    """)

    root = QWidget()
    main_lay = QVBoxLayout(root)
    main_lay.setContentsMargins(8, 8, 8, 8)
    main_lay.setSpacing(6)

    hdr = QLabel(
        f"CLASSIFIED // LEVEL OMEGA  |  CYBERDECK OS v{APP_VERSION}  —  WhiteHatDev | FuturisticSoftwares  |  STATUS: GREEN"
    )
    hdr.setWordWrap(True)
    hdr.setStyleSheet("padding: 8px 10px; background: #071b27; border: 1px solid #4ec2da; color: #76e0c6; font-weight: bold;")
    main_lay.addWidget(hdr)

    tabs = QTabWidget()
    main_lay.addWidget(tabs, 1)

    # ---------------- TAB 1: Operator Login & Cinematic Sequence Player ----------------
    t1 = QWidget()
    t1_lay = QVBoxLayout(t1)
    top_ctrl = QHBoxLayout()
    seq_combo = QComboBox()
    seq_combo.addItems(list(SEQUENCES.keys()))
    play_btn = QPushButton("▶ PLAY SEQUENCE")
    sound_chk_btn = QPushButton("♪ PLAY BOOT PULSE")
    sound_chk_btn.clicked.connect(lambda: play_sound("01_quantum_pulse_boot.wav"))
    top_ctrl.addWidget(QLabel("Sequence:"))
    top_ctrl.addWidget(seq_combo, 1)
    top_ctrl.addWidget(play_btn)
    top_ctrl.addWidget(sound_chk_btn)
    t1_lay.addLayout(top_ctrl)

    seq_out = QTextEdit()
    seq_out.setReadOnly(True)
    seq_out.setStyleSheet("background: #02060b; color: #76e0c6; border: 1px solid #2b6f85; font-size: 12px;")
    t1_lay.addWidget(seq_out, 1)

    seq_state = {"lines": [], "idx": 0}
    seq_timer = QTimer(win)
    seq_timer.setInterval(120)

    def step_seq():
        if seq_state["idx"] < len(seq_state["lines"]):
            seq_out.append(seq_state["lines"][seq_state["idx"]])
            seq_state["idx"] += 1
        else:
            seq_timer.stop()
            play_sound("06_intel_sync_complete.wav")

    seq_timer.timeout.connect(step_seq)

    def start_seq():
        seq_timer.stop()
        seq_out.clear()
        seq_state["lines"] = SEQUENCES.get(seq_combo.currentText(), [])
        seq_state["idx"] = 0
        play_sound("02_cipher_lock_engage.wav")
        seq_timer.start()

    play_btn.clicked.connect(start_seq)
    tabs.addTab(t1, "01 Operator Login & Sequences")

    # ---------------- TAB 2: Operator Mission Briefing System v1.0 ----------------
    t2_scroll = QScrollArea()
    t2_scroll.setWidgetResizable(True)
    t2_scroll.setFrameShape(QFrame.Shape.NoFrame)
    t2 = QWidget()
    t2_lay = QVBoxLayout(t2)

    form_box = QGroupBox("MISSION PACKET HEADER & INTEL SUMMARY (MODULAR)")
    form = QFormLayout(form_box)
    op_code = QLineEdit(f"OP-{random.choice(OP_NAMES)}-{random.randint(10, 99):02d}")
    threat_cls = QComboBox()
    threat_cls.addItems(["LOW", "MODERATE", "HIGH", "CRITICAL"])
    threat_cls.setCurrentText("HIGH")
    prim_obj = QLineEdit("Investigate hostile threat actor infrastructure & preserve tamper-proof forensic evidence")
    sec_obj = QLineEdit("Correlate passive OSINT, safeguard citizen/gov endpoints, export SHA-256 CERT report")
    op_env = QLineEdit("High-Security Forensic Workspace • Encrypted Analyst Node • Government Defense Grid")
    actors = QLineEdit("Scammers, Fraud Networks, Malicious Hackers, Coordinated Cyber-Criminal Groups")
    rec_resp = QLineEdit("Phase I Recon -> Phase II Forensic Analysis -> Phase III Containment -> Phase IV Report")

    gen_op_btn = QPushButton("NEW OP CODE")
    gen_op_btn.clicked.connect(lambda: (op_code.setText(f"OP-{random.choice(OP_NAMES)}-{random.randint(10, 99):02d}"), play_sound("05_forensic_capture_start.wav")))
    op_row = QHBoxLayout()
    op_row.addWidget(op_code, 1)
    op_row.addWidget(gen_op_btn)

    form.addRow("Operation Code:", op_row)
    form.addRow("Threat Classification:", threat_cls)
    form.addRow("Primary Objective:", prim_obj)
    form.addRow("Secondary Objectives:", sec_obj)
    form.addRow("Operational Environment:", op_env)
    form.addRow("Threat Actors Identified:", actors)
    form.addRow("Execution Protocol:", rec_resp)
    t2_lay.addWidget(form_box)

    pkt_preview = QTextEdit()
    pkt_preview.setReadOnly(True)
    pkt_preview.setMinimumHeight(175)
    t2_lay.addWidget(pkt_preview, 1)

    def compile_packet() -> tuple[str, dict]:
        ts = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
        data = {
            "system": f"CyberDeckOS v{APP_VERSION} // WhiteHatDev | FuturisticSoftwares",
            "timestamp_utc": ts,
            "clearance": "LEVEL OMEGA // GOVERNMENT-GRADE TACTICAL",
            "operation_code": op_code.text().strip(),
            "threat_classification": threat_cls.currentText(),
            "primary_objective": prim_obj.text().strip(),
            "secondary_objectives": sec_obj.text().strip(),
            "operational_environment": op_env.text().strip(),
            "threat_actors": actors.text().strip(),
            "execution_protocol": [
                "Phase I: Recon & Data Acquisition",
                "Phase II: Forensic Analysis & Threat Reconstruction",
                "Phase III: Counter-Intrusion & Containment",
                "Phase IV: Intelligence Report Compilation",
            ],
            "operator_directives": [
                "Maintain stealth.",
                "Preserve evidence integrity.",
                "Protect civilians, infrastructure, and government systems.",
                "Deliver lawful, chain-of-custody verified intelligence reports.",
            ],
        }
        digest = hashlib.sha256(json.dumps(data, sort_keys=True).encode()).hexdigest()
        data["sha256_seal"] = digest
        md = (
            "------------------------------------------------------------\n"
            f"[ CyberDeckOS // Mission Briefing Interface v1.0 ]  {ts}\n"
            "------------------------------------------------------------\n"
            f"Operation Code       : {data['operation_code']}\n"
            f"Threat Classification: {data['threat_classification']}\n"
            f"Primary Objective    : {data['primary_objective']}\n"
            f"Secondary Objectives : {data['secondary_objectives']}\n"
            f"Environment          : {data['operational_environment']}\n"
            f"Threat Actors        : {data['threat_actors']}\n"
            "Execution Protocol   :\n"
            "  • Phase I   : Recon & Data Acquisition\n"
            "  • Phase II  : Forensic Analysis & Threat Reconstruction\n"
            "  • Phase III : Counter-Intrusion & Containment\n"
            "  • Phase IV  : Intelligence Report Compilation\n"
            f"SHA-256 Seal         : {digest}\n"
            "------------------------------------------------------------\n"
            "Mission Packet Loaded. Protect the people. Protect the nation. Protect the grid.\n"
        )
        return md, data

    def refresh_packet():
        md, _ = compile_packet()
        pkt_preview.setPlainText(md)
        play_sound("06_intel_sync_complete.wav")

    def export_packet():
        md, data = compile_packet()
        out_dir = Path.home() / "CyberDeck-Mission-Packets"
        out_dir.mkdir(parents=True, exist_ok=True)
        base = data["operation_code"].replace(" ", "_") or "MISSION_PACKET"
        md_path = out_dir / f"{base}.md"
        js_path = out_dir / f"{base}.json"
        md_path.write_text(md, encoding="utf-8")
        js_path.write_text(json.dumps(data, indent=2), encoding="utf-8")
        play_sound("02_cipher_lock_engage.wav")
        QMessageBox.information(win, "Mission Packet Sealed", f"Saved SHA-256 sealed packet:\n{md_path}\n{js_path}")

    p_btns = QHBoxLayout()
    b_gen = QPushButton("COMPILE MISSION PACKET")
    b_gen.clicked.connect(refresh_packet)
    b_exp = QPushButton("EXPORT SHA-256 DOSSIER")
    b_exp.clicked.connect(export_packet)
    p_btns.addWidget(b_gen)
    p_btns.addWidget(b_exp)
    p_btns.addStretch(1)
    t2_lay.addLayout(p_btns)
    t2_scroll.setWidget(t2)
    tabs.addTab(t2_scroll, "02 Mission Briefing v1.0")

    # ---------------- TAB 3: Classified Government-Tactical Command UI ----------------
    t3 = QWidget()
    t3_lay = QVBoxLayout(t3)

    lvl_row = QHBoxLayout()
    lvl_lbl = QLabel("THREAT LEVEL: GREEN // CYBER DEFENSE GRID HOLDING STABLE")
    lvl_lbl.setStyleSheet("padding: 7px; background: #07241e; border: 1px solid #76e0c6; color: #76e0c6; font-weight: bold;")
    lvl_row.addWidget(lvl_lbl, 1)
    for lvl_name, bg, fg, snd in [
        ("GREEN", "#07241e", "#76e0c6", "06_intel_sync_complete.wav"),
        ("AMBER", "#2b1d07", "#f6c15c", "04_threat_grid_activation.wav"),
        ("RED", "#360c10", "#e04444", "09_high_risk_threat.wav"),
        ("BLACK", "#1a0508", "#ff6b6b", "11_gov_priority_alert.wav"),
    ]:
        b = QPushButton(lvl_name)
        def _mk(n=lvl_name, bcol=bg, fcol=fg, sf=snd):
            def _run():
                lvl_lbl.setText(f"THREAT LEVEL: {n} // CLASSIFIED PRIORITY CHANNEL ENGAGED")
                lvl_lbl.setStyleSheet(f"padding: 7px; background: {bcol}; border: 1px solid {fcol}; color: {fcol}; font-weight: bold;")
                play_sound(sf)
            return _run
        b.clicked.connect(_mk())
        lvl_row.addWidget(b)
    t3_lay.addLayout(lvl_row)

    grid3 = QGridLayout()
    p_threat = QGroupBox("THREAT ANALYSIS PANEL")
    pt_l = QVBoxLayout(p_threat)
    pt_l.addWidget(QLabel("• Hostile Signal Map   : ACTIVE [PASSIVE OSINT]"))
    pt_l.addWidget(QLabel("• Intrusion Vectors    : SQLi / DDoS / Phishing / C2 Blocked"))
    pt_l.addWidget(QLabel("• Actor Classification : Scammer / Hacker / Fraudster / Group"))
    pt_l.addWidget(QLabel("• Counter-Intrusion    : ARMED [NFTABLES + APPARMOR]"))
    grid3.addWidget(p_threat, 0, 0)

    p_for = QGroupBox("FORENSIC OPERATIONS PANEL")
    pf_l = QVBoxLayout(p_for)
    pf_l.addWidget(QLabel("• Capture Status       : READY [TAMPER-PROOF]"))
    pf_l.addWidget(QLabel("• Chain-of-Custody     : SHA-256 VERIFIED"))
    ev_bar = QProgressBar()
    ev_bar.setValue(100)
    ev_bar.setFormat("Evidence Integrity Meter: %p%")
    pf_l.addWidget(ev_bar)
    grid3.addWidget(p_for, 0, 1)

    p_c2 = QGroupBox("COMMAND & CONTROL PANEL")
    pc_l = QVBoxLayout(p_c2)
    pc_l.addWidget(QLabel("• Operator Status      : CLEARANCE LEVEL OMEGA [ONLINE]"))
    pc_l.addWidget(QLabel("• Restricted Node      : GOVERNMENT-GRADE ENCRYPTION"))
    pc_l.addWidget(QLabel("• Dark-Ops Stealth     : ENGAGED [ZERO-TRACE READY]"))
    pc_l.addWidget(QLabel("• Forensic Vault       : TRIPLE-LOCKED SECURE STORAGE"))
    grid3.addWidget(p_c2, 1, 0, 1, 2)
    t3_lay.addLayout(grid3)

    hud_feed = QTextEdit()
    hud_feed.setReadOnly(True)
    hud_feed.setPlainText(
        "> GOVERNMENT-GRADE ENCRYPTION ACTIVE\n"
        "> CLASSIFIED INTEL FEED STREAMING\n"
        "> DARK-OPS PROTOCOLS ONLINE\n"
        "> THREAT-GRID SCANNING FOR HOSTILE SIGNALS\n"
        "> OPERATOR CLEARANCE VERIFIED [LEVEL OMEGA]\n"
        "> CYBER DEFENSE GRID HOLDING STABLE\n"
        "> NATIONAL SECURITY PRIORITY CHANNEL ENGAGED\n"
        "!!! NOTICE: All operations comply with lawful forensic & chain-of-custody standards."
    )
    t3_lay.addWidget(hud_feed, 1)
    tabs.addTab(t3, "03 Classified Tactical UI")

    # ---------------- TAB 4: 16 Tactical Sound Cue Board ----------------
    t4_scroll = QScrollArea()
    t4_scroll.setWidgetResizable(True)
    t4_scroll.setFrameShape(QFrame.Shape.NoFrame)
    t4 = QWidget()
    t4_lay = QVBoxLayout(t4)
    cats: dict[str, list] = {}
    for cat, fn, title, desc in SOUND_CUES:
        cats.setdefault(cat, []).append((fn, title, desc))
    for cat, items in cats.items():
        gb = QGroupBox(cat.upper())
        gl = QGridLayout(gb)
        for idx, (fn, title, desc) in enumerate(items):
            btn = QPushButton(f"♪ {title}")
            btn.setToolTip(desc)
            btn.clicked.connect(lambda _c=False, f=fn: play_sound(f))
            gl.addWidget(btn, idx // 2, idx % 2)
        t4_lay.addWidget(gb)
    t4_lay.addStretch(1)
    t4_scroll.setWidget(t4)
    tabs.addTab(t4_scroll, "04 Sound Cues (16)")

    # ---------------- TAB 5: Official Mission, Overview & Vision ----------------
    t5 = QWidget()
    t5_lay = QVBoxLayout(t5)
    ov_txt = QTextEdit()
    ov_txt.setReadOnly(True)
    ov_txt.setPlainText(OVERVIEW_TEXT)
    t5_lay.addWidget(ov_txt, 1)
    tabs.addTab(t5, "05 Official Mission & Overview")

    refresh_packet()
    QTimer.singleShot(250, start_seq)

    win.setCentralWidget(root)
    win.show()
    sys.exit(app.exec())


def main():
    if "--login-seq" in sys.argv:
        print_cli_sequence("Operator Login Sequence (Combined Tactical)")
        return
    if "--deployment" in sys.argv:
        print_cli_sequence("Mission Deployment Sequence")
        return
    if "--cli" in sys.argv or not os.environ.get("DISPLAY"):
        print_cli_sequence("Mission Briefing Initialization")
        print(OVERVIEW_TEXT)
        return
    launch_gui()


if __name__ == "__main__":
    main()
