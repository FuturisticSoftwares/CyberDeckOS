#!/usr/bin/env python3
"""
26 About CyberDeckOS — Official Mission, Overview, Vision & Feature Suite Viewer
CyberDeckOS v3.4.0 | WhiteHatDev | FuturisticSoftwares
"""
import os
import sys

APP_VERSION = "3.4.0"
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
        "CyberDeckOS v3.4.0 — WhiteHatDev | FuturisticSoftwares\n"
        "CyberDeckOS is a security-focused operating system built for cybersecurity professionals. "
        "It delivers advanced tools for digital forensics, investigation, and threat analysis, "
        "helping protect people, national infrastructure, and government institutions against "
        "scammers, attackers, hackers, fraudsters, cyber-criminals, and organized hacking groups."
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
    win.setWindowTitle(f"About CyberDeckOS v{APP_VERSION} — WhiteHatDev | FuturisticSoftwares")
    win.resize(900, 620)
    win.setStyleSheet("""
        QMainWindow, QWidget { background: #02070d; color: #d8eef5; font-family: 'JetBrains Mono', sans-serif; }
        QTextBrowser { background: #040d17; border: 1px solid #2b6f85; padding: 16px; color: #d8eef5; font-size: 13px; }
        QPushButton { background: #081e2c; border: 1px solid #4ec2da; padding: 7px 16px; color: #d8eef5; font-weight: bold; }
        QPushButton:hover { background: #10354a; }
    """)
    root = QWidget()
    lay = QVBoxLayout(root)
    hdr = QLabel(f"CYBERDECK OS v{APP_VERSION} // WhiteHatDev | FuturisticSoftwares — SECURITY, DIGITAL FORENSICS & THREAT INTELLIGENCE OS")
    hdr.setWordWrap(True)
    hdr.setStyleSheet("padding: 10px; background: #071b27; border: 1px solid #4ec2da; color: #76e0c6; font-weight: bold;")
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
