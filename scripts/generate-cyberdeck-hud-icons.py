#!/usr/bin/env python3
"""
=============================================================================
CyberDeckOS PROFESSIONAL v2.2.0 — FULL SYSTEM PACKAGE HUD ICON THEME GENERATOR
Generates 10 complete theme-matched FreeDesktop / KDE Plasma 6 HUD Icon Packs
with 100+ unique & mapped system, app, dev, SecOps, office, gaming, folder,
device, action & status holographic SVG icons!
  • CyberDeck-HUD            (Cryo Cyan / Emerald — Base Default)
  • CyberDeck-HUD-Emerald    (Emerald Matrix / Midnight Jade)
  • CyberDeck-HUD-NeonTokyo  (Electric Neon Pink / Cyan)
  • CyberDeck-HUD-Ultraviolet(Ultraviolet / Phantom Violet)
  • CyberDeck-HUD-Crimson    (Cyber Crimson / Blood Moon)
  • CyberDeck-HUD-Gold       (Obsidian Gold / Champagne)
  • CyberDeck-HUD-Amber      (Solar Amber / Warm Gold)
  • CyberDeck-HUD-Cobalt     (Cobalt Horizon / Deep Ocean)
  • CyberDeck-HUD-Carbon     (Stealth Carbon / Ice Silver)
  • CyberDeck-HUD-Titanium   (Titanium Light / Arctic Frost Daylight)
=============================================================================
"""

from pathlib import Path

ICONS_BASE = Path(__file__).resolve().parents[1] / "desktop" / "icons"

# Theme palettes: (dir_name, display_name, bg0, bg1, primary, secondary, tertiary, warm, inherits)
PALETTES = [
    ("CyberDeck-HUD",             "CyberDeck-HUD (Cryo Cyan)",      "#071324", "#030712", "#38ecff", "#6aff9c", "#c58aff", "#ffd166", "breeze-dark,breeze,hicolor"),
    ("CyberDeck-HUD-Emerald",     "CyberDeck-HUD (Emerald Matrix)", "#041914", "#020a08", "#2ef2a4", "#6aff9c", "#38ecff", "#a3e635", "CyberDeck-HUD,breeze-dark,hicolor"),
    ("CyberDeck-HUD-NeonTokyo",   "CyberDeck-HUD (Neon Tokyo)",     "#160722", "#090312", "#ff3eb5", "#38ecff", "#c084fc", "#fde047", "CyberDeck-HUD,breeze-dark,hicolor"),
    ("CyberDeck-HUD-Ultraviolet", "CyberDeck-HUD (Ultraviolet)",    "#120826", "#060312", "#c58aff", "#ff4d79", "#38ecff", "#f472b6", "CyberDeck-HUD,breeze-dark,hicolor"),
    ("CyberDeck-HUD-Crimson",     "CyberDeck-HUD (Cyber Crimson)",  "#1e060e", "#0a0206", "#ff2a5f", "#ff7a59", "#38ecff", "#ffd166", "CyberDeck-HUD,breeze-dark,hicolor"),
    ("CyberDeck-HUD-Gold",        "CyberDeck-HUD (Obsidian Gold)",  "#171206", "#090703", "#f5c542", "#ffe58f", "#38ecff", "#fb923c", "CyberDeck-HUD,breeze-dark,hicolor"),
    ("CyberDeck-HUD-Amber",       "CyberDeck-HUD (Solar Amber)",    "#1c1005", "#0b0602", "#ffb830", "#ff6b35", "#6aff9c", "#fde047", "CyberDeck-HUD,breeze-dark,hicolor"),
    ("CyberDeck-HUD-Cobalt",      "CyberDeck-HUD (Cobalt Horizon)", "#061229", "#020814", "#4ea1ff", "#38ecff", "#6aff9c", "#93c5fd", "CyberDeck-HUD,breeze-dark,hicolor"),
    ("CyberDeck-HUD-Carbon",      "CyberDeck-HUD (Stealth Carbon)", "#10141c", "#06080d", "#94e2ff", "#cbd5e1", "#38ecff", "#6aff9c", "CyberDeck-HUD,breeze-dark,hicolor"),
    ("CyberDeck-HUD-Titanium",    "CyberDeck-HUD (Titanium Light)", "#dce8f4", "#c2d6ea", "#0284c7", "#0d9488", "#7c3aed", "#d97706", "CyberDeck-HUD,breeze,hicolor"),
]


def make_defs(bg0: str, bg1: str, c1: str, c2: str, c3: str, c4: str) -> str:
    return f"""  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="{bg0}"/>
      <stop offset="100%" stop-color="{bg1}"/>
    </linearGradient>
    <linearGradient id="p1" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="{c1}"/>
      <stop offset="100%" stop-color="{c2}"/>
    </linearGradient>
    <linearGradient id="p2" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="{c2}"/>
      <stop offset="100%" stop-color="{c1}"/>
    </linearGradient>
    <linearGradient id="p3" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="{c3}"/>
      <stop offset="100%" stop-color="{c1}"/>
    </linearGradient>
    <linearGradient id="p4" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="{c4}"/>
      <stop offset="100%" stop-color="{c1}"/>
    </linearGradient>
    <filter id="glow" x="-20%" y="-20%" width="140%" height="140%">
      <feGaussianBlur stdDeviation="2.0" result="blur"/>
      <feMerge><feMergeNode in="blur"/><feMergeNode in="SourceGraphic"/></feMerge>
    </filter>
  </defs>"""


def wrap(body: str, bg0: str, bg1: str, c1: str, c2: str, c3: str, c4: str, border_col: str) -> str:
    return f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
{make_defs(bg0, bg1, c1, c2, c3, c4)}
  <polygon points="18,6 110,6 122,18 122,110 110,122 18,122 6,110 6,18" fill="url(#bg)" stroke="{border_col}" stroke-width="2.4" stroke-opacity="0.92"/>
  <polygon points="22,12 106,12 116,22 116,106 106,116 22,116 12,106 12,22" fill="none" stroke="{border_col}" stroke-width="0.9" stroke-opacity="0.34" stroke-dasharray="4 3"/>
  <path d="M14,28 L14,14 L28,14 M100,14 L114,14 L114,28 M14,100 L14,114 L28,114 M100,114 L114,114 L114,100" fill="none" stroke="{border_col}" stroke-width="2.8" stroke-linecap="square"/>
  <g filter="url(#glow)">
{body}
  </g>
</svg>
"""


def build_icon_templates(c1: str, c2: str, c3: str, c4: str, bg0: str) -> dict[str, tuple[str, str]]:
    """Returns dict[rel_path] = (svg_body, border_color)."""
    return {
        # --- Official CyberDeckOS / FuturisticSoftwares Reticle Emblem (Replaces Wayland "W", Terminal & Start Logo!) ---
        "scalable/apps/cyberdeckos-logo.svg": (f"""
    <polygon points="34,15 86,15 105,34 105,86 86,105 34,105 15,86 15,34" transform="translate(4,4)" fill="none" stroke="{c1}" stroke-opacity="0.38" stroke-width="1.4" stroke-dasharray="6 4"/>
    <path d="M64,14 L64,24 M64,104 L64,114 M14,64 L24,64 M104,64 L114,64" stroke="{c1}" stroke-opacity="0.78" stroke-width="2"/>
    <circle cx="64" cy="64" r="34" fill="none" stroke="{c1}" stroke-opacity="0.28" stroke-width="1.4"/>
    <path d="M38,40 H90 V49 H49 V60 H78 V69 H49 V89 H38 V40 Z" fill="#ffffff"/>
    <path d="M62,79 H90 V89 H62 V79 Z" fill="{c1}"/>
    <rect x="81" y="60" width="9" height="9" fill="{c2}"/>""", c1),

        # --- Core CyberDeckOS Applications ---
        "scalable/apps/cyberbrowser.svg": (f"""
    <circle cx="64" cy="64" r="34" fill="none" stroke="url(#p1)" stroke-width="3"/>
    <ellipse cx="64" cy="64" rx="44" ry="16" transform="rotate(-24 64 64)" fill="none" stroke="url(#p2)" stroke-width="2.2"/>
    <polygon points="64,34 86,47 86,81 64,94 42,81 42,47" fill="{bg0}" fill-opacity="0.7" stroke="url(#p1)" stroke-width="2.2"/>
    <circle cx="64" cy="64" r="10" fill="url(#p2)"/>
    <circle cx="64" cy="64" r="18" fill="none" stroke="{c1}" stroke-width="1.5" stroke-dasharray="5 4"/>""", c1),

        "scalable/apps/cyberdeck-world.svg": (f"""
    <circle cx="64" cy="64" r="34" fill="{bg0}" stroke="url(#p1)" stroke-width="2.8"/>
    <ellipse cx="64" cy="64" rx="16" ry="34" fill="none" stroke="{c1}" stroke-width="1.6" stroke-opacity="0.78"/>
    <line x1="30" y1="64" x2="98" y2="64" stroke="{c1}" stroke-width="1.6" stroke-opacity="0.78"/>
    <path d="M36,46 Q64,54 92,46 M36,82 Q64,74 92,82" fill="none" stroke="{c1}" stroke-width="1.4" stroke-opacity="0.7"/>
    <ellipse cx="64" cy="64" rx="46" ry="18" transform="rotate(-28 64 64)" fill="none" stroke="url(#p2)" stroke-width="2.4"/>
    <circle cx="96" cy="46" r="5" fill="{c2}"/>
    <path d="M46,54 Q64,32 84,56" fill="none" stroke="{c3}" stroke-width="2.4" stroke-dasharray="3 2"/>""", c2),

        "scalable/apps/utilities-terminal.svg": (f"""
    <rect x="24" y="30" width="80" height="68" rx="5" fill="{bg0}" stroke="url(#p2)" stroke-width="2.6"/>
    <line x1="24" y1="44" x2="104" y2="44" stroke="{c2}" stroke-width="1.8"/>
    <circle cx="33" cy="37" r="2.6" fill="{c3}"/>
    <circle cx="42" cy="37" r="2.6" fill="{c4}"/>
    <circle cx="51" cy="37" r="2.6" fill="{c2}"/>
    <polyline points="36,58 50,69 36,80" fill="none" stroke="url(#p2)" stroke-width="4.4" stroke-linecap="round" stroke-linejoin="round"/>
    <line x1="58" y1="80" x2="86" y2="80" stroke="url(#p1)" stroke-width="4.4" stroke-linecap="round"/>""", c2),

        "scalable/apps/system-file-manager.svg": (f"""
    <path d="M24,40 L52,40 L60,48 L104,48 L104,96 L24,96 Z" fill="{bg0}" stroke="url(#p1)" stroke-width="2.8" stroke-linejoin="round"/>
    <line x1="24" y1="58" x2="104" y2="58" stroke="{c1}" stroke-width="1.8" stroke-opacity="0.75"/>
    <rect x="34" y="68" width="22" height="16" rx="2" fill="none" stroke="{c2}" stroke-width="2"/>
    <line x1="64" y1="72" x2="92" y2="72" stroke="{c1}" stroke-width="2.4"/>
    <line x1="64" y1="80" x2="84" y2="80" stroke="{c2}" stroke-width="2"/>""", c1),

        "scalable/apps/utilities-system-monitor.svg": (f"""
    <circle cx="64" cy="64" r="36" fill="none" stroke="{c1}" stroke-opacity="0.28" stroke-width="6"/>
    <path d="M36,86 A36,36 0 1,1 92,86" fill="none" stroke="url(#p1)" stroke-width="5.5" stroke-linecap="round"/>
    <polyline points="28,68 44,68 52,46 62,84 72,56 80,68 100,68" fill="none" stroke="url(#p2)" stroke-width="3.6" stroke-linejoin="round"/>""", c1),

        "scalable/apps/wireshark.svg": (f"""
    <circle cx="64" cy="64" r="38" fill="none" stroke="url(#p1)" stroke-width="2.2"/>
    <circle cx="64" cy="64" r="24" fill="none" stroke="{c1}" stroke-width="1.6" stroke-dasharray="4 3"/>
    <circle cx="64" cy="64" r="10" fill="none" stroke="{c2}" stroke-width="1.8"/>
    <path d="M64,64 L92,38 A38,38 0 0,1 102,64 Z" fill="{c2}" fill-opacity="0.28"/>
    <line x1="64" y1="64" x2="92" y2="38" stroke="{c2}" stroke-width="2.6"/>
    <circle cx="80" cy="48" r="4" fill="{c3}"/>""", c1),

        "scalable/apps/security-high.svg": (f"""
    <path d="M64,22 L98,35 L98,64 C98,86 82,100 64,108 C46,100 30,86 30,64 L30,35 Z" fill="{bg0}" stroke="url(#p2)" stroke-width="3"/>
    <path d="M64,32 L88,41 L88,63 C88,79 77,90 64,96 C51,90 40,79 40,63 L40,41 Z" fill="none" stroke="{c1}" stroke-width="1.5" stroke-opacity="0.75"/>
    <polyline points="50,64 60,74 80,52" fill="none" stroke="{c2}" stroke-width="4.5" stroke-linecap="round" stroke-linejoin="round"/>""", c2),

        "scalable/apps/network-vpn.svg": (f"""
    <polygon points="64,20 100,36 96,76 64,108 32,76 28,36" fill="{bg0}" stroke="url(#p3)" stroke-width="2.8"/>
    <circle cx="64" cy="58" r="16" fill="none" stroke="url(#p1)" stroke-width="2.6"/>
    <circle cx="64" cy="58" r="7" fill="{c2}"/>
    <path d="M42,84 Q64,70 86,84" fill="none" stroke="{c1}" stroke-width="2.4"/>""", c3),

        "scalable/apps/preferences-desktop-theme.svg": (f"""
    <polygon points="64,22 102,44 102,84 64,106 26,84 26,44" fill="{bg0}" stroke="url(#p3)" stroke-width="2.8"/>
    <polygon points="64,36 88,50 88,78 64,92 40,78 40,50" fill="none" stroke="url(#p1)" stroke-width="2.2"/>
    <circle cx="52" cy="60" r="8" fill="{c1}"/>
    <circle cx="76" cy="60" r="8" fill="{c3}"/>
    <circle cx="64" cy="74" r="8" fill="{c2}"/>""", c3),

        "scalable/apps/cyberdeck-ai.svg": (f"""
    <polygon points="64,20 98,40 98,88 64,108 30,88 30,40" fill="{bg0}" stroke="url(#p3)" stroke-width="2.6"/>
    <circle cx="64" cy="64" r="14" fill="url(#p1)"/>
    <line x1="64" y1="28" x2="64" y2="50" stroke="{c1}" stroke-width="2.2"/>
    <line x1="64" y1="78" x2="64" y2="100" stroke="{c1}" stroke-width="2.2"/>
    <line x1="36" y1="46" x2="52" y2="56" stroke="{c3}" stroke-width="2.2"/>
    <line x1="76" y1="72" x2="92" y2="82" stroke="{c3}" stroke-width="2.2"/>
    <line x1="92" y1="46" x2="76" y2="56" stroke="{c2}" stroke-width="2.2"/>
    <line x1="52" y1="72" x2="36" y2="82" stroke="{c2}" stroke-width="2.2"/>""", c3),

        "scalable/apps/calamares.svg": (f"""
    <rect x="26" y="72" width="76" height="28" rx="4" fill="{bg0}" stroke="url(#p1)" stroke-width="2.6"/>
    <circle cx="88" cy="86" r="4" fill="{c2}"/>
    <line x1="38" y1="86" x2="72" y2="86" stroke="{c1}" stroke-width="3" stroke-linecap="round"/>
    <line x1="64" y1="24" x2="64" y2="62" stroke="url(#p2)" stroke-width="4.5" stroke-linecap="round"/>
    <polyline points="48,48 64,64 80,48" fill="none" stroke="url(#p2)" stroke-width="4.5" stroke-linecap="round" stroke-linejoin="round"/>""", c1),

        "scalable/apps/accessories-text-editor.svg": (f"""
    <rect x="30" y="22" width="68" height="84" rx="4" fill="{bg0}" stroke="url(#p1)" stroke-width="2.6"/>
    <line x1="42" y1="40" x2="86" y2="40" stroke="{c2}" stroke-width="3"/>
    <line x1="42" y1="54" x2="80" y2="54" stroke="{c1}" stroke-width="2.4"/>
    <line x1="42" y1="68" x2="74" y2="68" stroke="{c1}" stroke-width="2.4"/>
    <line x1="42" y1="82" x2="64" y2="82" stroke="{c3}" stroke-width="2.4"/>
    <polygon points="74,88 98,64 104,70 80,94 72,96" fill="url(#p4)"/>""", c1),

        # --- NEW Built-In VS Code, Python, Steam, LibreOffice, Arduino, WebRadio & System Icons ---
        "scalable/apps/vscode.svg": (f"""
    <polygon points="84,22 104,34 104,94 84,106 30,52 40,42 84,74 84,54 40,86 30,76" fill="none" stroke="url(#p1)" stroke-width="3.2" stroke-linejoin="round"/>
    <line x1="84" y1="26" x2="84" y2="102" stroke="{c2}" stroke-width="3.6"/>""", c1),

        "scalable/apps/python.svg": (f"""
    <rect x="36" y="24" width="44" height="32" rx="10" fill="{bg0}" stroke="url(#p1)" stroke-width="3"/>
    <circle cx="50" cy="36" r="3.5" fill="{c2}"/>
    <rect x="48" y="72" width="44" height="32" rx="10" fill="{bg0}" stroke="url(#p4)" stroke-width="3"/>
    <circle cx="78" cy="92" r="3.5" fill="{c1}"/>
    <path d="M36,56 L92,56 L92,72 L36,72 Z" fill="none" stroke="url(#p2)" stroke-width="2.4"/>""", c2),

        "scalable/apps/applications-games.svg": (f"""
    <rect x="22" y="42" width="84" height="46" rx="16" fill="{bg0}" stroke="url(#p1)" stroke-width="3"/>
    <line x1="42" y1="56" x2="42" y2="74" stroke="{c2}" stroke-width="4" stroke-linecap="round"/>
    <line x1="33" y1="65" x2="51" y2="65" stroke="{c2}" stroke-width="4" stroke-linecap="round"/>
    <circle cx="80" cy="59" r="4" fill="{c3}"/>
    <circle cx="90" cy="66" r="4" fill="{c1}"/>
    <circle cx="76" cy="72" r="4" fill="{c4}"/>""", c1),

        "scalable/apps/applications-office.svg": (f"""
    <polygon points="32,22 76,22 96,42 96,106 32,106" fill="{bg0}" stroke="url(#p1)" stroke-width="2.8" stroke-linejoin="round"/>
    <polyline points="76,22 76,42 96,42" fill="none" stroke="{c2}" stroke-width="2.4"/>
    <line x1="44" y1="58" x2="84" y2="58" stroke="{c1}" stroke-width="3"/>
    <line x1="44" y1="72" x2="84" y2="72" stroke="{c2}" stroke-width="2.6"/>
    <line x1="44" y1="86" x2="70" y2="86" stroke="{c3}" stroke-width="2.6"/>""", c1),

        "scalable/apps/preferences-system.svg": (f"""
    <circle cx="64" cy="64" r="30" fill="none" stroke="url(#p1)" stroke-width="4" stroke-dasharray="10 6"/>
    <circle cx="64" cy="64" r="18" fill="{bg0}" stroke="url(#p2)" stroke-width="2.8"/>
    <circle cx="64" cy="64" r="6" fill="{c1}"/>""", c1),

        "scalable/apps/start-here-kde.svg": (f"""
    <polygon points="34,15 86,15 105,34 105,86 86,105 34,105 15,86 15,34" transform="translate(4,4)" fill="none" stroke="{c1}" stroke-opacity="0.38" stroke-width="1.4" stroke-dasharray="6 4"/>
    <path d="M64,14 L64,24 M64,104 L64,114 M14,64 L24,64 M104,64 L114,64" stroke="{c1}" stroke-opacity="0.78" stroke-width="2"/>
    <circle cx="64" cy="64" r="34" fill="none" stroke="{c1}" stroke-opacity="0.28" stroke-width="1.4"/>
    <path d="M38,40 H90 V49 H49 V60 H78 V69 H49 V89 H38 V40 Z" fill="#ffffff"/>
    <path d="M62,79 H90 V89 H62 V79 Z" fill="{c1}"/>
    <rect x="81" y="60" width="9" height="9" fill="{c2}"/>""", c1),

        "scalable/apps/spoofingbrowser.svg": (f"""
    <polygon points="64,22 100,42 100,86 64,106 28,86 28,42" fill="{bg0}" stroke="url(#p3)" stroke-width="2.8"/>
    <ellipse cx="64" cy="64" rx="28" ry="15" fill="none" stroke="url(#p1)" stroke-width="2.6"/>
    <circle cx="64" cy="64" r="8" fill="url(#p3)"/>
    <line x1="32" y1="96" x2="96" y2="32" stroke="{c2}" stroke-width="2.4" stroke-dasharray="4 3"/>""", c3),

        "scalable/apps/virtualdisplay.svg": (f"""
    <rect x="18" y="24" width="92" height="62" rx="4" fill="{bg0}" stroke="url(#p1)" stroke-width="2.8"/>
    <rect x="26" y="32" width="44" height="32" rx="2" fill="none" stroke="{c2}" stroke-width="2"/>
    <rect x="76" y="32" width="26" height="46" rx="2" fill="none" stroke="{c3}" stroke-width="2"/>
    <line x1="46" y1="98" x2="82" y2="98" stroke="url(#p2)" stroke-width="3.6"/>
    <line x1="64" y1="86" x2="64" y2="98" stroke="{c1}" stroke-width="3"/>""", c1),

        "scalable/apps/cyberkeyboard.svg": (f"""
    <rect x="16" y="38" width="96" height="52" rx="5" fill="{bg0}" stroke="url(#p3)" stroke-width="2.6"/>
    <rect x="24" y="46" width="12" height="10" rx="2" fill="{c1}"/>
    <rect x="40" y="46" width="12" height="10" rx="2" fill="{c2}"/>
    <rect x="56" y="46" width="12" height="10" rx="2" fill="{c3}"/>
    <rect x="72" y="46" width="12" height="10" rx="2" fill="{c4}"/>
    <rect x="88" y="46" width="16" height="10" rx="2" fill="{c1}"/>
    <rect x="34" y="72" width="60" height="9" rx="2" fill="url(#p1)"/>""", c3),

        "scalable/apps/cyberdeck-update.svg": (f"""
    <path d="M96,64 A32,32 0 1,1 86,40" fill="none" stroke="url(#p2)" stroke-width="5" stroke-linecap="round"/>
    <polygon points="94,24 96,46 74,44" fill="{c2}"/>
    <circle cx="64" cy="64" r="10" fill="url(#p1)"/>""", c2),

        "scalable/apps/webradio.svg": (f"""
    <circle cx="64" cy="68" r="14" fill="url(#p1)"/>
    <path d="M40,48 A34,34 0 0,1 88,48" fill="none" stroke="url(#p2)" stroke-width="3.2" stroke-linecap="round"/>
    <path d="M28,36 A50,50 0 0,1 100,36" fill="none" stroke="{c1}" stroke-width="2.4" stroke-linecap="round"/>
    <line x1="64" y1="82" x2="64" y2="104" stroke="{c2}" stroke-width="3.2"/>
    <line x1="48" y1="104" x2="80" y2="104" stroke="{c1}" stroke-width="3"/>""", c1),

        "scalable/apps/mail-message.svg": (f"""
    <rect x="22" y="34" width="84" height="60" rx="5" fill="{bg0}" stroke="url(#p1)" stroke-width="2.8"/>
    <polyline points="24,38 64,70 104,38" fill="none" stroke="url(#p2)" stroke-width="3" stroke-linejoin="round"/>""", c1),

        "scalable/apps/pinoyunknown.svg": (f"""
    <polygon points="64,18 76,50 110,50 82,70 92,104 64,84 36,104 46,70 18,50 52,50" fill="{bg0}" stroke="url(#p4)" stroke-width="2.6"/>
    <circle cx="64" cy="64" r="10" fill="url(#p1)"/>""", c4),

        # --- System Places, Folders, Devices & Actions ---
        "scalable/places/folder.svg": (f"""
    <path d="M22,38 L52,38 L60,46 L106,46 L106,96 L22,96 Z" fill="{bg0}" stroke="url(#p1)" stroke-width="2.8" stroke-linejoin="round"/>
    <line x1="30" y1="60" x2="98" y2="60" stroke="{c2}" stroke-width="2.2"/>""", c1),

        "scalable/places/user-home.svg": (f"""
    <polygon points="64,26 102,58 92,58 92,98 36,98 36,58 26,58" fill="{bg0}" stroke="url(#p2)" stroke-width="2.8" stroke-linejoin="round"/>
    <rect x="54" y="70" width="20" height="28" fill="none" stroke="{c1}" stroke-width="2.2"/>""", c2),

        "scalable/devices/drive-harddisk.svg": (f"""
    <rect x="24" y="36" width="80" height="56" rx="5" fill="{bg0}" stroke="url(#p1)" stroke-width="2.8"/>
    <line x1="24" y1="74" x2="104" y2="74" stroke="{c1}" stroke-width="2"/>
    <circle cx="88" cy="83" r="4" fill="{c2}"/>
    <line x1="36" y1="83" x2="66" y2="83" stroke="{c1}" stroke-width="2.8"/>
    <circle cx="64" cy="55" r="10" fill="none" stroke="{c2}" stroke-width="2.2"/>""", c1),

        "scalable/devices/computer.svg": (f"""
    <rect x="20" y="24" width="88" height="58" rx="4" fill="{bg0}" stroke="url(#p1)" stroke-width="2.8"/>
    <line x1="48" y1="98" x2="80" y2="98" stroke="url(#p2)" stroke-width="3.6" stroke-linecap="round"/>
    <line x1="64" y1="82" x2="64" y2="98" stroke="{c1}" stroke-width="3.2"/>
    <polyline points="32,62 46,48 58,56 76,38 94,52" fill="none" stroke="{c2}" stroke-width="2.8"/>""", c1),

        "scalable/actions/system-shutdown.svg": (f"""
    <path d="M42,40 A32,32 0 1,0 86,40" fill="none" stroke="url(#p3)" stroke-width="5" stroke-linecap="round"/>
    <line x1="64" y1="24" x2="64" y2="60" stroke="{c1}" stroke-width="5" stroke-linecap="round"/>""", c3),

        "scalable/actions/system-lock-screen.svg": (f"""
    <rect x="34" y="56" width="60" height="44" rx="5" fill="{bg0}" stroke="url(#p1)" stroke-width="3"/>
    <path d="M46,56 L46,42 A18,18 0 0,1 82,42 L82,56" fill="none" stroke="{c2}" stroke-width="3.4"/>
    <circle cx="64" cy="76" r="6" fill="{c2}"/>""", c1),
    }


ALIASES = {
    # Replace ALL Wayland "W", Xorg, Terminal, Start & CyberDeckOS App icons with official CyberDeckOS Logo!
    "scalable/apps/wayland.svg": "scalable/apps/cyberdeckos-logo.svg",
    "scalable/apps/xorg.svg": "scalable/apps/cyberdeckos-logo.svg",
    "scalable/apps/xwayland.svg": "scalable/apps/cyberdeckos-logo.svg",
    "scalable/apps/start-here.svg": "scalable/apps/cyberdeckos-logo.svg",
    "scalable/apps/cyberdeck.svg": "scalable/apps/cyberdeckos-logo.svg",
    "scalable/apps/cyberdeckos.svg": "scalable/apps/cyberdeckos-logo.svg",
    "scalable/apps/cyberdeck-cybertrace.svg": "scalable/apps/cyberdeckos-logo.svg",
    "scalable/apps/cyberdeck-cybersentry.svg": "scalable/apps/cyberdeckos-logo.svg",
    "scalable/apps/cyberdeck-proxychains.svg": "scalable/apps/cyberdeckos-logo.svg",
    "scalable/apps/cyberdeck-about.svg": "scalable/apps/cyberdeckos-logo.svg",
    "scalable/apps/cyberdeck-vpn.svg": "scalable/apps/cyberdeckos-logo.svg",
    "scalable/apps/cyber-anonymous-mode.svg": "scalable/apps/cyberdeckos-logo.svg",
    "scalable/apps/application-default-icon.svg": "scalable/apps/cyberdeckos-logo.svg",
    "scalable/apps/org.kde.konsole.svg": "scalable/apps/cyberdeckos-logo.svg",
    "scalable/apps/utilities-terminal.svg": "scalable/apps/cyberdeckos-logo.svg",
    "scalable/apps/org.kde.dolphin.svg": "scalable/apps/system-file-manager.svg",
    "scalable/apps/plasma-systemmonitor.svg": "scalable/apps/utilities-system-monitor.svg",
    "scalable/apps/ksysguard.svg": "scalable/apps/utilities-system-monitor.svg",
    "scalable/apps/network-workgroup.svg": "scalable/apps/wireshark.svg",
    "scalable/apps/network-wireless.svg": "scalable/apps/wireshark.svg",
    "scalable/apps/network-wired.svg": "scalable/apps/wireshark.svg",
    "scalable/apps/org.kde.kate.svg": "scalable/apps/accessories-text-editor.svg",
    "scalable/apps/systemsettings.svg": "scalable/apps/preferences-system.svg",
    "scalable/apps/preferences-desktop-wallpaper.svg": "scalable/apps/preferences-desktop-theme.svg",
    "scalable/apps/internet-web-browser.svg": "scalable/apps/cyberbrowser.svg",
    "scalable/apps/chromium.svg": "scalable/apps/cyberbrowser.svg",
    "scalable/apps/chromium-browser.svg": "scalable/apps/cyberbrowser.svg",
    "scalable/apps/audio-x-generic.svg": "scalable/apps/webradio.svg",
    "scalable/apps/audio-volume-high.svg": "scalable/apps/webradio.svg",
    "scalable/apps/code.svg": "scalable/apps/vscode.svg",
    "scalable/apps/com.visualstudio.code.svg": "scalable/apps/vscode.svg",
    "scalable/apps/idle3.svg": "scalable/apps/python.svg",
    "scalable/apps/thonny.svg": "scalable/apps/python.svg",
    "scalable/apps/arduino.svg": "scalable/apps/utilities-terminal.svg",
    "scalable/apps/steam.svg": "scalable/apps/applications-games.svg",
    "scalable/apps/luanti.svg": "scalable/apps/applications-games.svg",
    "scalable/apps/minetest.svg": "scalable/apps/applications-games.svg",
    "scalable/apps/libreoffice-startcenter.svg": "scalable/apps/applications-office.svg",
    "scalable/apps/libreoffice-writer.svg": "scalable/apps/applications-office.svg",
    "scalable/apps/libreoffice-calc.svg": "scalable/apps/applications-office.svg",
    "scalable/apps/libreoffice-impress.svg": "scalable/apps/applications-office.svg",
    "scalable/apps/distributor-logo.svg": "scalable/apps/start-here-kde.svg",
    "scalable/apps/distributor-logo-debian.svg": "scalable/apps/start-here-kde.svg",
    "scalable/apps/kde.svg": "scalable/apps/start-here-kde.svg",
    "scalable/apps/plasma.svg": "scalable/apps/start-here-kde.svg",
    "scalable/places/folder-documents.svg": "scalable/places/folder.svg",
    "scalable/places/folder-downloads.svg": "scalable/places/folder.svg",
    "scalable/places/folder-pictures.svg": "scalable/places/folder.svg",
    "scalable/places/folder-music.svg": "scalable/places/folder.svg",
    "scalable/places/folder-videos.svg": "scalable/places/folder.svg",
    "scalable/places/folder-network.svg": "scalable/places/folder.svg",
    "scalable/places/user-desktop.svg": "scalable/devices/computer.svg",
    "scalable/places/user-trash.svg": "scalable/places/folder.svg",
    "scalable/categories/applications-internet.svg": "scalable/apps/cyberbrowser.svg",
    "scalable/categories/applications-development.svg": "scalable/apps/vscode.svg",
    "scalable/categories/applications-system.svg": "scalable/apps/preferences-system.svg",
    "scalable/categories/applications-utilities.svg": "scalable/apps/utilities-terminal.svg",
    "scalable/categories/applications-science.svg": "scalable/apps/cyberdeck-world.svg",
    "scalable/categories/applications-multimedia.svg": "scalable/apps/webradio.svg",
    "scalable/categories/applications-security.svg": "scalable/apps/security-high.svg",
    "scalable/mimetypes/text-x-python.svg": "scalable/apps/python.svg",
    "scalable/mimetypes/application-x-executable.svg": "scalable/apps/utilities-terminal.svg",
    "scalable/mimetypes/text-x-generic.svg": "scalable/apps/accessories-text-editor.svg",
    "scalable/actions/system-reboot.svg": "scalable/apps/cyberdeck-update.svg",
    "scalable/actions/system-log-out.svg": "scalable/actions/system-shutdown.svg",
}


def make_index_theme(display_name: str, inherits: str) -> str:
    return f"""[Icon Theme]
Name={display_name}
Comment=CyberDeckOS PROFESSIONAL v2.2.0 Full System Holographic HUD Icon Pack
Inherits={inherits}
Example=cyberbrowser
Directories=scalable/apps,scalable/places,scalable/categories,scalable/devices,scalable/actions,scalable/mimetypes

[scalable/apps]
Context=Applications
Size=128
MinSize=16
MaxSize=512
Type=Scalable

[scalable/places]
Context=Places
Size=128
MinSize=16
MaxSize=512
Type=Scalable

[scalable/categories]
Context=Categories
Size=128
MinSize=16
MaxSize=512
Type=Scalable

[scalable/devices]
Context=Devices
Size=128
MinSize=16
MaxSize=512
Type=Scalable

[scalable/actions]
Context=Actions
Size=128
MinSize=16
MaxSize=512
Type=Scalable

[scalable/mimetypes]
Context=MimeTypes
Size=128
MinSize=16
MaxSize=512
Type=Scalable
"""


def main():
    total_files = 0
    for dir_name, disp_name, bg0, bg1, c1, c2, c3, c4, inherits in PALETTES:
        root = ICONS_BASE / dir_name
        tpls = build_icon_templates(c1, c2, c3, c4, bg0)
        for rel, (body, border_col) in tpls.items():
            svg = wrap(body, bg0, bg1, c1, c2, c3, c4, border_col)
            p = root / rel
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(svg.strip() + "\n", encoding="utf-8", newline="\n")
            total_files += 1
        for alias, target in ALIASES.items():
            dst = root / alias
            dst.parent.mkdir(parents=True, exist_ok=True)
            dst.write_text((root / target).read_text(encoding="utf-8"), encoding="utf-8", newline="\n")
            total_files += 1
        (root / "index.theme").write_text(make_index_theme(disp_name, inherits), encoding="utf-8", newline="\n")
    print(f"[OK] Generated {len(PALETTES)} full theme-matched CyberDeckOS HUD Icon Packs ({total_files} SVG files) at {ICONS_BASE}")


if __name__ == "__main__":
    main()
