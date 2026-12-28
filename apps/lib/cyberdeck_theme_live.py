#!/usr/bin/env python3
"""
CyberDeckOS Universal Live Theme Palette Loader (/opt/cyberdeck/lib/cyberdeck_theme_live.py)
Reads ~/.config/cyberdeck-theme.json or ~/.config/cyberdeck-theme.conf so EVERY HUD window,
title bar, panel drawer, card, button, and compatible font color repaints live in real time!
"""

import json
from pathlib import Path

THEME_JSON = Path.home() / ".config" / "cyberdeck-theme.json"
THEME_CONF = Path.home() / ".config" / "cyberdeck-theme.conf"

DEFAULT_PALETTE = {
    "theme": "cryo-cyan",
    "scheme": "CyberDeckCryoCyan",
    "icons": "CyberDeck-HUD",
    "primary": "#38ecff",
    "secondary": "#6aff9c",
    "dim": "#174a66",
    "bg": "#040b16",
    "bg2": "#08172a",
    "font": "#e8fbff",
    "muted": "#7fb7cf",
    "title_bg": "#061326",
    "title_fg": "#38ecff",
}


def theme_mtime() -> float:
    mt = 0.0
    for p in (THEME_JSON, THEME_CONF):
        try:
            if p.exists():
                mt = max(mt, p.stat().st_mtime)
        except Exception:
            pass
    return mt


def hex_to_rgba(hex_str: str, alpha: int = 235) -> str:
    h = (hex_str or "#040b16").strip().lstrip("#")
    if len(h) == 3:
        h = "".join(c * 2 for c in h)
    try:
        r, g, b = int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)
    except Exception:
        r, g, b = 4, 11, 22
    return f"rgba({r},{g},{b},{max(0, min(255, int(alpha)))})"


def load_live_theme() -> dict:
    pal = dict(DEFAULT_PALETTE)
    try:
        if THEME_JSON.exists():
            data = json.loads(THEME_JSON.read_text(encoding="utf-8", errors="ignore"))
            if isinstance(data, dict):
                for k in pal:
                    if data.get(k):
                        pal[k] = str(data[k]).strip()
                return pal
    except Exception:
        pass

    try:
        if THEME_CONF.exists():
            mapping = {
                "CYBERDECK_THEME": "theme",
                "COLOR_SCHEME": "scheme",
                "ICONS": "icons",
                "PRIMARY_HEX": "primary",
                "SECONDARY_HEX": "secondary",
                "DIM_HEX": "dim",
                "BG_HEX": "bg",
                "BG2_HEX": "bg2",
                "FONT_HEX": "font",
                "MUTED_HEX": "muted",
                "TITLE_BG_HEX": "title_bg",
                "TITLE_FG_HEX": "title_fg",
            }
            for ln in THEME_CONF.read_text(encoding="utf-8", errors="ignore").splitlines():
                if "=" in ln:
                    k, v = ln.split("=", 1)
                    dst = mapping.get(k.strip())
                    if dst and v.strip():
                        pal[dst] = v.strip()
    except Exception:
        pass
    return pal


def cyberdeck_logo_path() -> str:
    """Return the official CyberDeckOS Logo path (PNG preferred for crisp Wayland/Qt6 taskbar icons)."""
    candidates = [
        "/usr/share/pixmaps/cyberdeckos-logo.png",
        "/usr/share/pixmaps/cyberdeckos-logo.svg",
        "/usr/share/icons/hicolor/256x256/apps/cyberdeckos-logo.png",
        "/usr/share/icons/hicolor/scalable/apps/cyberdeckos-logo.svg",
        str(Path(__file__).resolve().parents[2] / "desktop" / "icons" / "cyberdeckos-logo.png"),
        str(Path(__file__).resolve().parents[2] / "desktop" / "icons" / "cyberdeckos-logo.svg"),
    ]
    for p in candidates:
        try:
            if Path(p).is_file():
                return p
        except Exception:
            pass
    return ""


def apply_cyberdeck_app_icon(app, win=None, desktop_file: str = ""):
    """Eliminate yellow Wayland 'W' fallback by setting official CyberDeckOS Logo + desktop file name."""
    if desktop_file:
        try:
            app.setDesktopFileName(desktop_file)
        except Exception:
            pass
    try:
        from PyQt6.QtGui import QIcon
        lp = cyberdeck_logo_path()
        if lp:
            ic = QIcon(lp)
            if not ic.isNull():
                app.setWindowIcon(ic)
                if win is not None:
                    win.setWindowIcon(ic)
                return ic
    except Exception:
        pass
    return None

