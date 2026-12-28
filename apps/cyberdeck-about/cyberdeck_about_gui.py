#!/usr/bin/env python3
"""
26 About CyberDeckOS — Official Mission, Lawful Cyber-Defense Identity & Privacy Viewer
CyberDeckOS PROFESSIONAL v2.4.0 | FuturisticSoftwares (Cabin Castle / Team White Hat)
"""
import os
import sys

APP_VERSION = "2.4.0"
DOC_CANDIDATES = [
    "/etc/cyberdeckos/MISSION-AND-PRIVACY.md",
    "/opt/cyberdeck/cyberdeck-about/MISSION-AND-PRIVACY.md",
    os.path.join(os.path.dirname(os.path.abspath(__file__)), "MISSION-AND-PRIVACY.md"),
]


def load_doc_text() -> str:
    for p in DOC_CANDIDATES:
        if os.path.isfile(p):
            try:
                with open(p, "r", encoding="utf-8") as fh:
                    return fh.read()
            except OSError:
                pass
    return (
        "CyberDeckOS PROFESSIONAL v2.4.0\n"
        "Built by FuturisticSoftwares (Cabin Castle / Team White Hat) for Cybersecurity Experts, "
        "CERT Teams & Governments to protect people from cyber criminals, investigate attacks, "
        "and lawfully trace attacker infrastructure under Zero-Trace OPSEC & Privacy."
    )


def main():
    if "--cli" in sys.argv or not os.environ.get("DISPLAY"):
        print(load_doc_text())
        return
    try:
        from PyQt6.QtGui import QIcon
        from PyQt6.QtWidgets import QApplication, QLabel, QMainWindow, QPushButton, QTextBrowser, QVBoxLayout, QWidget, QHBoxLayout
    except Exception:
        print(load_doc_text())
        return

    app = QApplication(sys.argv)
    app.setDesktopFileName("cyberdeck-about")
    for _ic in ("/usr/share/pixmaps/cyberdeckos-logo.png", "/usr/share/icons/hicolor/scalable/apps/cyberdeckos-logo.svg"):
        if os.path.isfile(_ic):
            app.setWindowIcon(QIcon(_ic))
            break
    win = QMainWindow()
    win.setWindowIcon(app.windowIcon())
    win.setWindowTitle(f"About CyberDeckOS PROFESSIONAL v{APP_VERSION} — Mission & Privacy")
    win.resize(900, 680)
    win.setStyleSheet("""
        QMainWindow, QWidget { background: #040a14; color: #dcf6ff; font-family: 'JetBrains Mono', sans-serif; }
        QTextBrowser { background: #061221; border: 1px solid #228eb3; border-radius: 8px; padding: 16px; color: #dff7ff; font-size: 13px; }
        QPushButton { background: #0b2438; border: 1px solid #2ef2a4; border-radius: 6px; padding: 8px 16px; color: #8dffcf; font-weight: bold; }
        QPushButton:hover { background: #143f58; }
    """)
    root = QWidget()
    lay = QVBoxLayout(root)
    hdr = QLabel("🛡 CYBERDECKOS PROFESSIONAL v2.4.0 // LAWFUL CYBER-DEFENSE, OSINT & FORENSIC OPERATING SYSTEM")
    hdr.setStyleSheet("padding: 10px; background: #082b24; border: 1px solid #2ef2a4; border-radius: 6px; color: #7effc6; font-weight: bold;")
    lay.addWidget(hdr)

    view = QTextBrowser()
    view.setMarkdown(load_doc_text())
    lay.addWidget(view, 1)

    btns = QHBoxLayout()
    close_btn = QPushButton("CLOSE")
    close_btn.clicked.connect(win.close)
    btns.addStretch(1)
    btns.addWidget(close_btn)
    lay.addLayout(btns)

    win.setCentralWidget(root)
    win.show()
    sys.exit(app.exec())


if __name__ == "__main__":
    main()
