#!/usr/bin/env python3
"""
CyberDeckOS PROFESSIONAL v1.0.0 — Modern Tactical HUD Icon Theme Generator
Builds a full FreeDesktop / KDE Plasma Icon Theme at:
  CyberDeckOS/desktop/icons/CyberDeck-HUD/
Inherits breeze-dark & hicolor while supplying high-precision holographic SVG
HUD icons accurately mapped to CyberDeckOS applications, places & system tools.
"""

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / "desktop" / "icons" / "CyberDeck-HUD"

DEFS = """  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#071324"/>
      <stop offset="100%" stop-color="#030712"/>
    </linearGradient>
    <linearGradient id="cyan" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#38ecff"/>
      <stop offset="100%" stop-color="#0ea5e9"/>
    </linearGradient>
    <linearGradient id="emerald" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#6aff9c"/>
      <stop offset="100%" stop-color="#10b981"/>
    </linearGradient>
    <linearGradient id="crimson" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#ff4d79"/>
      <stop offset="100%" stop-color="#a855f7"/>
    </linearGradient>
    <linearGradient id="amber" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#ffd166"/>
      <stop offset="100%" stop-color="#f97316"/>
    </linearGradient>
    <filter id="glow" x="-20%" y="-20%" width="140%" height="140%">
      <feGaussianBlur stdDeviation="2.2" result="blur"/>
      <feMerge>
        <feMergeNode in="blur"/>
        <feMergeNode in="SourceGraphic"/>
      </feMerge>
    </filter>
  </defs>"""


def wrap(body: str, accent: str = "#38ecff") -> str:
    return f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
{DEFS}
  <!-- Beveled Obsidian HUD Frame -->
  <polygon points="18,6 110,6 122,18 122,110 110,122 18,122 6,110 6,18" fill="url(#bg)" stroke="{accent}" stroke-width="2.2" stroke-opacity="0.85"/>
  <polygon points="22,12 106,12 116,22 116,106 106,116 22,116 12,106 12,22" fill="none" stroke="{accent}" stroke-width="0.9" stroke-opacity="0.32" stroke-dasharray="4 3"/>
  <!-- Corner Tactical Brackets -->
  <path d="M14,28 L14,14 L28,14 M100,14 L114,14 L114,28 M14,100 L14,114 L28,114 M100,114 L114,114 L114,100" fill="none" stroke="{accent}" stroke-width="2.6" stroke-linecap="square"/>
  <g filter="url(#glow)">
{body}
  </g>
</svg>
"""


ICONS = {
    "scalable/apps/cyberbrowser.svg": wrap("""
    <circle cx="64" cy="64" r="34" fill="none" stroke="url(#cyan)" stroke-width="3"/>
    <ellipse cx="64" cy="64" rx="44" ry="16" transform="rotate(-24 64 64)" fill="none" stroke="url(#emerald)" stroke-width="2.2"/>
    <polygon points="64,34 86,47 86,81 64,94 42,81 42,47" fill="#082438" fill-opacity="0.65" stroke="url(#cyan)" stroke-width="2.2"/>
    <circle cx="64" cy="64" r="10" fill="url(#emerald)"/>
    <circle cx="64" cy="64" r="18" fill="none" stroke="#38ecff" stroke-width="1.5" stroke-dasharray="5 4"/>
    <line x1="64" y1="22" x2="64" y2="30" stroke="#6aff9c" stroke-width="2.5"/>
    <line x1="64" y1="98" x2="64" y2="106" stroke="#6aff9c" stroke-width="2.5"/>
""", "#38ecff"),
    "scalable/apps/cyberdeck-world.svg": wrap("""
    <circle cx="64" cy="64" r="34" fill="#061d2e" stroke="url(#cyan)" stroke-width="2.8"/>
    <ellipse cx="64" cy="64" rx="16" ry="34" fill="none" stroke="#38ecff" stroke-width="1.6" stroke-opacity="0.75"/>
    <line x1="30" y1="64" x2="98" y2="64" stroke="#38ecff" stroke-width="1.6" stroke-opacity="0.75"/>
    <path d="M36,46 Q64,54 92,46 M36,82 Q64,74 92,82" fill="none" stroke="#38ecff" stroke-width="1.4" stroke-opacity="0.65"/>
    <ellipse cx="64" cy="64" rx="46" ry="18" transform="rotate(-28 64 64)" fill="none" stroke="url(#emerald)" stroke-width="2.4"/>
    <circle cx="96" cy="46" r="5" fill="#6aff9c"/>
    <path d="M46,54 Q64,32 84,56" fill="none" stroke="#ff4d79" stroke-width="2.2" stroke-dasharray="3 2"/>
    <circle cx="46" cy="54" r="3" fill="#ff4d79"/>
    <circle cx="84" cy="56" r="3" fill="#ff4d79"/>
""", "#2ef2a4"),
    "scalable/apps/utilities-terminal.svg": wrap("""
    <rect x="24" y="30" width="80" height="68" rx="5" fill="#04101e" stroke="url(#emerald)" stroke-width="2.6"/>
    <line x1="24" y1="44" x2="104" y2="44" stroke="#2ef2a4" stroke-width="1.8"/>
    <circle cx="33" cy="37" r="2.6" fill="#ff4d79"/>
    <circle cx="42" cy="37" r="2.6" fill="#ffd166"/>
    <circle cx="51" cy="37" r="2.6" fill="#6aff9c"/>
    <polyline points="36,58 50,69 36,80" fill="none" stroke="url(#emerald)" stroke-width="4.2" stroke-linecap="round" stroke-linejoin="round"/>
    <line x1="58" y1="80" x2="86" y2="80" stroke="url(#cyan)" stroke-width="4.2" stroke-linecap="round"/>
""", "#2ef2a4"),
    "scalable/apps/system-file-manager.svg": wrap("""
    <path d="M24,40 L52,40 L60,48 L104,48 L104,96 L24,96 Z" fill="#082138" stroke="url(#cyan)" stroke-width="2.8" stroke-linejoin="round"/>
    <line x1="24" y1="58" x2="104" y2="58" stroke="#38ecff" stroke-width="1.8" stroke-opacity="0.7"/>
    <rect x="34" y="68" width="22" height="16" rx="2" fill="none" stroke="#6aff9c" stroke-width="2"/>
    <line x1="64" y1="72" x2="92" y2="72" stroke="#38ecff" stroke-width="2.4"/>
    <line x1="64" y1="80" x2="84" y2="80" stroke="#38ecff" stroke-width="2" stroke-opacity="0.7"/>
""", "#38ecff"),
    "scalable/apps/utilities-system-monitor.svg": wrap("""
    <circle cx="64" cy="64" r="36" fill="none" stroke="#163b52" stroke-width="6"/>
    <path d="M36,86 A36,36 0 1,1 92,86" fill="none" stroke="url(#cyan)" stroke-width="5.5" stroke-linecap="round"/>
    <polyline points="28,68 44,68 52,46 62,84 72,56 80,68 100,68" fill="none" stroke="url(#emerald)" stroke-width="3.4" stroke-linejoin="round"/>
""", "#38ecff"),
    "scalable/apps/wireshark.svg": wrap("""
    <circle cx="64" cy="64" r="38" fill="none" stroke="url(#cyan)" stroke-width="2.2" stroke-opacity="0.8"/>
    <circle cx="64" cy="64" r="24" fill="none" stroke="#38ecff" stroke-width="1.6" stroke-dasharray="4 3"/>
    <circle cx="64" cy="64" r="10" fill="none" stroke="#6aff9c" stroke-width="1.8"/>
    <path d="M64,64 L92,38 A38,38 0 0,1 102,64 Z" fill="#2ef2a4" fill-opacity="0.28"/>
    <line x1="64" y1="64" x2="92" y2="38" stroke="#6aff9c" stroke-width="2.6"/>
    <circle cx="80" cy="48" r="4" fill="#ff4d79"/>
    <circle cx="48" cy="76" r="3.5" fill="#38ecff"/>
""", "#38ecff"),
    "scalable/apps/security-high.svg": wrap("""
    <path d="M64,22 L98,35 L98,64 C98,86 82,100 64,108 C46,100 30,86 30,64 L30,35 Z" fill="#07242a" stroke="url(#emerald)" stroke-width="3"/>
    <path d="M64,32 L88,41 L88,63 C88,79 77,90 64,96 C51,90 40,79 40,63 L40,41 Z" fill="none" stroke="#38ecff" stroke-width="1.5" stroke-opacity="0.7"/>
    <polyline points="50,64 60,74 80,52" fill="none" stroke="#6aff9c" stroke-width="4.5" stroke-linecap="round" stroke-linejoin="round"/>
""", "#2ef2a4"),
    "scalable/apps/preferences-desktop-theme.svg": wrap("""
    <polygon points="64,22 102,44 102,84 64,106 26,84 26,44" fill="#0c1229" stroke="url(#crimson)" stroke-width="2.8"/>
    <polygon points="64,36 88,50 88,78 64,92 40,78 40,50" fill="none" stroke="url(#cyan)" stroke-width="2.2"/>
    <circle cx="52" cy="60" r="8" fill="#38ecff" fill-opacity="0.85"/>
    <circle cx="76" cy="60" r="8" fill="#ff4d79" fill-opacity="0.85"/>
    <circle cx="64" cy="74" r="8" fill="#6aff9c" fill-opacity="0.85"/>
""", "#c58aff"),
    "scalable/apps/cyberdeck-ai.svg": wrap("""
    <polygon points="64,20 98,40 98,88 64,108 30,88 30,40" fill="#120c29" stroke="url(#crimson)" stroke-width="2.6"/>
    <circle cx="64" cy="64" r="14" fill="url(#cyan)"/>
    <line x1="64" y1="28" x2="64" y2="50" stroke="#38ecff" stroke-width="2.2"/>
    <line x1="64" y1="78" x2="64" y2="100" stroke="#38ecff" stroke-width="2.2"/>
    <line x1="36" y1="46" x2="52" y2="56" stroke="#ff4d79" stroke-width="2.2"/>
    <line x1="76" y1="72" x2="92" y2="82" stroke="#ff4d79" stroke-width="2.2"/>
    <line x1="92" y1="46" x2="76" y2="56" stroke="#6aff9c" stroke-width="2.2"/>
    <line x1="52" y1="72" x2="36" y2="82" stroke="#6aff9c" stroke-width="2.2"/>
    <circle cx="64" cy="28" r="4" fill="#6aff9c"/>
    <circle cx="92" cy="46" r="4" fill="#38ecff"/>
    <circle cx="36" cy="82" r="4" fill="#ff4d79"/>
""", "#c58aff"),
    "scalable/apps/calamares.svg": wrap("""
    <rect x="26" y="72" width="76" height="28" rx="4" fill="#081e30" stroke="url(#cyan)" stroke-width="2.6"/>
    <circle cx="88" cy="86" r="4" fill="#6aff9c"/>
    <line x1="38" y1="86" x2="72" y2="86" stroke="#38ecff" stroke-width="3" stroke-linecap="round"/>
    <line x1="64" y1="24" x2="64" y2="62" stroke="url(#emerald)" stroke-width="4.5" stroke-linecap="round"/>
    <polyline points="48,48 64,64 80,48" fill="none" stroke="url(#emerald)" stroke-width="4.5" stroke-linecap="round" stroke-linejoin="round"/>
""", "#38ecff"),
    "scalable/apps/accessories-text-editor.svg": wrap("""
    <rect x="30" y="22" width="68" height="84" rx="4" fill="#061626" stroke="url(#cyan)" stroke-width="2.6"/>
    <line x1="42" y1="40" x2="86" y2="40" stroke="#6aff9c" stroke-width="3"/>
    <line x1="42" y1="54" x2="80" y2="54" stroke="#38ecff" stroke-width="2.4"/>
    <line x1="42" y1="68" x2="74" y2="68" stroke="#38ecff" stroke-width="2.4" stroke-opacity="0.8"/>
    <line x1="42" y1="82" x2="64" y2="82" stroke="#c58aff" stroke-width="2.4"/>
    <polygon points="74,88 98,64 104,70 80,94 72,96" fill="url(#amber)"/>
""", "#38ecff"),
    "scalable/apps/preferences-system.svg": wrap("""
    <circle cx="64" cy="64" r="30" fill="none" stroke="url(#cyan)" stroke-width="4" stroke-dasharray="10 6"/>
    <circle cx="64" cy="64" r="18" fill="#081d30" stroke="url(#emerald)" stroke-width="2.8"/>
    <circle cx="64" cy="64" r="6" fill="#38ecff"/>
""", "#38ecff"),
    "scalable/apps/start-here-kde.svg": wrap("""
    <polygon points="64,18 104,41 104,87 64,110 24,87 24,41" fill="#061c2e" stroke="url(#cyan)" stroke-width="3"/>
    <polygon points="64,32 92,48 92,80 64,96 36,80 36,48" fill="none" stroke="url(#emerald)" stroke-width="2.2"/>
    <circle cx="64" cy="64" r="11" fill="url(#cyan)"/>
    <circle cx="64" cy="64" r="4" fill="#030712"/>
""", "#38ecff"),
    "scalable/places/folder.svg": wrap("""
    <path d="M22,38 L52,38 L60,46 L106,46 L106,96 L22,96 Z" fill="#09243b" stroke="url(#cyan)" stroke-width="2.8" stroke-linejoin="round"/>
    <line x1="30" y1="60" x2="98" y2="60" stroke="#6aff9c" stroke-width="2" stroke-opacity="0.8"/>
""", "#38ecff"),
    "scalable/places/user-home.svg": wrap("""
    <polygon points="64,26 102,58 92,58 92,98 36,98 36,58 26,58" fill="#082436" stroke="url(#emerald)" stroke-width="2.8" stroke-linejoin="round"/>
    <rect x="54" y="70" width="20" height="28" fill="#04101e" stroke="#38ecff" stroke-width="2.2"/>
""", "#2ef2a4"),
    "scalable/devices/drive-harddisk.svg": wrap("""
    <rect x="24" y="36" width="80" height="56" rx="5" fill="#071b2d" stroke="url(#cyan)" stroke-width="2.8"/>
    <line x1="24" y1="74" x2="104" y2="74" stroke="#38ecff" stroke-width="2"/>
    <circle cx="88" cy="83" r="4" fill="#6aff9c"/>
    <line x1="36" y1="83" x2="66" y2="83" stroke="#38ecff" stroke-width="2.8"/>
    <circle cx="64" cy="55" r="10" fill="none" stroke="#6aff9c" stroke-width="2.2"/>
""", "#38ecff"),
    "scalable/devices/computer.svg": wrap("""
    <rect x="20" y="24" width="88" height="58" rx="4" fill="#051424" stroke="url(#cyan)" stroke-width="2.8"/>
    <line x1="48" y1="98" x2="80" y2="98" stroke="url(#emerald)" stroke-width="3.6" stroke-linecap="round"/>
    <line x1="64" y1="82" x2="64" y2="98" stroke="#38ecff" stroke-width="3.2"/>
    <polyline points="32,62 46,48 58,56 76,38 94,52" fill="none" stroke="#6aff9c" stroke-width="2.8"/>
""", "#38ecff"),
    "scalable/apps/spoofingbrowser.svg": wrap("""
    <polygon points="64,22 100,42 100,86 64,106 28,86 28,42" fill="#0b1126" stroke="url(#crimson)" stroke-width="2.8"/>
    <ellipse cx="64" cy="64" rx="28" ry="15" fill="none" stroke="url(#cyan)" stroke-width="2.6"/>
    <circle cx="64" cy="64" r="8" fill="url(#crimson)"/>
    <line x1="32" y1="96" x2="96" y2="32" stroke="#6aff9c" stroke-width="2.4" stroke-dasharray="4 3"/>
""", "#ff4d79"),
    "scalable/apps/virtualdisplay.svg": wrap("""
    <rect x="18" y="24" width="92" height="62" rx="4" fill="#061426" stroke="url(#cyan)" stroke-width="2.8"/>
    <rect x="26" y="32" width="44" height="32" rx="2" fill="#0a253d" stroke="#6aff9c" stroke-width="1.8"/>
    <rect x="76" y="32" width="26" height="46" rx="2" fill="#081c30" stroke="#c58aff" stroke-width="1.8"/>
    <line x1="46" y1="98" x2="82" y2="98" stroke="url(#emerald)" stroke-width="3.6"/>
    <line x1="64" y1="86" x2="64" y2="98" stroke="#38ecff" stroke-width="3"/>
""", "#38ecff"),
    "scalable/apps/cyberkeyboard.svg": wrap("""
    <rect x="16" y="38" width="96" height="52" rx="5" fill="#071224" stroke="url(#crimson)" stroke-width="2.6"/>
    <rect x="24" y="46" width="12" height="10" rx="2" fill="#38ecff"/>
    <rect x="40" y="46" width="12" height="10" rx="2" fill="#6aff9c"/>
    <rect x="56" y="46" width="12" height="10" rx="2" fill="#c58aff"/>
    <rect x="72" y="46" width="12" height="10" rx="2" fill="#ff4d79"/>
    <rect x="88" y="46" width="16" height="10" rx="2" fill="#ffd166"/>
    <rect x="24" y="60" width="16" height="10" rx="2" fill="#0e2a42" stroke="#38ecff" stroke-width="1.4"/>
    <rect x="44" y="60" width="40" height="10" rx="2" fill="#0e2a42" stroke="#6aff9c" stroke-width="1.4"/>
    <rect x="88" y="60" width="16" height="10" rx="2" fill="#0e2a42" stroke="#ff4d79" stroke-width="1.4"/>
    <rect x="34" y="74" width="60" height="8" rx="2" fill="url(#cyan)"/>
""", "#c58aff"),
    "scalable/apps/cyberdeck-update.svg": wrap("""
    <path d="M96,64 A32,32 0 1,1 86,40" fill="none" stroke="url(#emerald)" stroke-width="5" stroke-linecap="round"/>
    <polygon points="94,24 96,46 74,44" fill="#6aff9c"/>
    <circle cx="64" cy="64" r="10" fill="url(#cyan)"/>
""", "#2ef2a4"),
    "scalable/apps/webradio.svg": wrap("""
    <circle cx="64" cy="68" r="14" fill="url(#cyan)"/>
    <path d="M40,48 A34,34 0 0,1 88,48" fill="none" stroke="url(#emerald)" stroke-width="3.2" stroke-linecap="round"/>
    <path d="M28,36 A50,50 0 0,1 100,36" fill="none" stroke="#38ecff" stroke-width="2.4" stroke-linecap="round" stroke-opacity="0.75"/>
    <line x1="64" y1="82" x2="64" y2="104" stroke="#6aff9c" stroke-width="3.2"/>
    <line x1="48" y1="104" x2="80" y2="104" stroke="#38ecff" stroke-width="3"/>
""", "#38ecff"),
    "scalable/apps/pinoyunknown.svg": wrap("""
    <polygon points="64,18 76,50 110,50 82,70 92,104 64,84 36,104 46,70 18,50 52,50" fill="#091f36" stroke="url(#amber)" stroke-width="2.6"/>
    <circle cx="64" cy="64" r="10" fill="url(#cyan)"/>
""", "#ffd166"),
}

ALIASES = {
    "scalable/apps/org.kde.konsole.svg": "scalable/apps/utilities-terminal.svg",
    "scalable/apps/org.kde.dolphin.svg": "scalable/apps/system-file-manager.svg",
    "scalable/apps/plasma-systemmonitor.svg": "scalable/apps/utilities-system-monitor.svg",
    "scalable/apps/ksysguard.svg": "scalable/apps/utilities-system-monitor.svg",
    "scalable/apps/network-workgroup.svg": "scalable/apps/wireshark.svg",
    "scalable/apps/org.kde.kate.svg": "scalable/apps/accessories-text-editor.svg",
    "scalable/apps/systemsettings.svg": "scalable/apps/preferences-system.svg",
    "scalable/apps/internet-web-browser.svg": "scalable/apps/cyberbrowser.svg",
    "scalable/apps/distributor-logo.svg": "scalable/apps/start-here-kde.svg",
    "scalable/apps/distributor-logo-debian.svg": "scalable/apps/start-here-kde.svg",
    "scalable/apps/kde.svg": "scalable/apps/start-here-kde.svg",
    "scalable/apps/plasma.svg": "scalable/apps/start-here-kde.svg",
    "scalable/categories/applications-internet.svg": "scalable/apps/cyberbrowser.svg",
    "scalable/categories/applications-development.svg": "scalable/apps/utilities-terminal.svg",
    "scalable/categories/applications-system.svg": "scalable/apps/preferences-system.svg",
}

INDEX_THEME = """[Icon Theme]
Name=CyberDeck-HUD
Comment=CyberDeckOS PROFESSIONAL v1.0.0 Modern Tactical Holographic HUD Icon Theme
Inherits=breeze-dark,breeze,hicolor
Example=cyberbrowser
Directories=scalable/apps,scalable/places,scalable/categories,scalable/devices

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
"""


def main():
    for rel, svg in ICONS.items():
        p = ROOT / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(svg.strip() + "\n", encoding="utf-8", newline="\n")
    for alias, target in ALIASES.items():
        dst = ROOT / alias
        dst.parent.mkdir(parents=True, exist_ok=True)
        dst.write_text((ROOT / target).read_text(encoding="utf-8"), encoding="utf-8", newline="\n")
    (ROOT / "index.theme").write_text(INDEX_THEME, encoding="utf-8", newline="\n")
    print(f"[OK] Generated CyberDeck-HUD Icon Theme ({len(ICONS)} unique + {len(ALIASES)} mapped icons) at {ROOT}")


if __name__ == "__main__":
    main()
