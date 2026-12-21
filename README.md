# CyberDeckOS — Debian + KDE Plasma Sci-Fi Cyberdeck OS Prototype

![CyberDeckOS Social Preview](assets/image-assets/og-social-preview.png)

**Official Repository:** <https://github.com/FuturisticSoftwares/CyberDeckOS>  
**Organization:** FuturisticSoftwares (`Team White Hat`)  
**Founder & Owner:** Cabin Castle (`PinoyUnknown`)

## Included Demo Media, Store Assets & Tactical HUD Icon Pack
- **Store Showcase Banner:** `assets/store-assets/store-banner.png`
- **HD Demo Video (MP4):** `assets/demo/cyberdeckos-demo.mp4`
- **Brand Logo (SVG + 512/256/128/64 PNG):** `assets/icons-logos/logo-cyberdeckos.svg` & `assets/icons-logos/logo-cyberdeckos-512.png`
- **Complete 18 Tactical Wireframe HUD Icons (SVG + Transparent PNG):** `assets/icons-logos/hud-svg/` & `assets/icons-logos/hud-png/` (Contact Sheet: `assets/image-assets/hud-icons-contact-sheet.png`)
- **4K Nebula Desktop Wallpaper & Live Desktop Preview:** `assets/image-assets/wallpaper-cyberdeck-nebula.png`, `assets/image-assets/live-desktop-world3d-preview.png`

## Vision
**CyberDeckOS** is a custom Linux distribution prototype engineered on **Debian GNU/Linux (Bookworm / Trixie)** and **KDE Plasma**, combining a minimalist sci-fi HUD desktop aesthetic, live right-side **Conky** hardware/network/OSINT telemetry, **TerminalDeck**, **TerminalDeck-WebUI**, and **TerminalDeck-Python** pre-integrated out-of-the-box.

## Prototype Layout (`debian-kde-prototype/`)
- `debian-kde-prototype/packages.list` — Core Debian KDE Plasma, Conky, PipeWire, NetworkManager, Python 3, Node.js, Git, and defensive security tooling manifest for `live-build`.
- `debian-kde-prototype/conky/cyberdeck-hud.conkyrc` — Transparent right-side Conky desktop telemetry configuration (clock, OS, CPU/RAM bars, Wi-Fi/IP/network speed).
- `debian-kde-prototype/kde-theme/metadata.json` — KDE Plasma Global Look-and-Feel (`org.futuristicsoftwares.cyberdeck`) metadata skeleton.
- `debian-kde-prototype/scripts/build-live-iso.sh` — Reproducible Debian `live-build` (`lb config` + `lb build`) blueprint script for generating bootable `CyberDeckOS-amd64.iso` images on Debian Linux.

## Building on Debian Linux
```bash
sudo apt update && sudo apt install -y live-build debootstrap squashfs-tools xorriso
cd CyberDeckOS/debian-kde-prototype/scripts
chmod +x build-live-iso.sh
sudo ./build-live-iso.sh
```

## Ecosystem Repositories
- Core CLI Runtime: <https://github.com/FuturisticSoftwares/TerminalDeck>
- Holographic Browser UI: <https://github.com/FuturisticSoftwares/TerminalDeck-WebUI>
- Python Automation CLI: <https://github.com/FuturisticSoftwares/TerminalDeck-Python>
- Debian KDE Operating System: <https://github.com/FuturisticSoftwares/CyberDeckOS>

---

## CyberDeckOS PROFESSIONAL v1.0.0 Architecture (Debian 13 Trixie + KDE Plasma)

Preserving `debian-kde-prototype/` intact, v1.0.0 introduces the full modular Debian 13 ISO builder and application suite:

- **`live-build/`** — Production Debian 13 (`trixie`) BIOS + UEFI `iso-hybrid` builder (`build-cyberdeckos-iso.sh`) with 3 profiles (`core` for 4 GB RAM, `full` for OSINT/Dev/IoT/VPN/Local AI, and `pro-studio` adding Steam/Proton/Wine + Kdenlive/OBS), 7 layered package lists, and automated chroot hardening/branding hooks.
- **`desktop/`** — Dynamic-NIC right-side transparent Conky HUD (`cyberdeck-hud-dynamic.conkyrc`), 4-theme switcher (`cyberdeck-theme`: `cryo-cyan`, `emerald-matrix`, `ultraviolet`, `titanium-light`), KDE autostart unit, and branded Calamares installer config.
- **`apps/cyberbrowser/`** — Cross-platform (**Linux + Windows**) hardened OSINT & privacy browser launcher, managed Chromium privacy policy, and strict-CSP futuristic HUD Start Page.
- **`ai-local/`** — Local-first Agentic AI CLI (`cyberdeck-ai.py`) & localhost-only Ollama bootstrapper tuned for 4 GB+ RAM offline models.
- **`apps/terminaldeck-integration/`** — Loopback `TerminalDeck-WebUI` systemd service & ecosystem sync helper.
- **`versions/` & `CHANGELOG.md`** — Version-by-version release archive, SHA-256 ledger, and [`SECURITY.md`](SECURITY.md).
- **`docs/`** — Step-by-step guides: [`BUILDLAB-DEBIAN13.md`](docs/BUILDLAB-DEBIAN13.md), [`INSTALL-VIRTUALBOX.md`](docs/INSTALL-VIRTUALBOX.md), and [`RASPBERRY-PI-IOT-ROADMAP.md`](docs/RASPBERRY-PI-IOT-ROADMAP.md).

---

## CyberDeckOS PROFESSIONAL v2.0.1 ("Apex Turbo") Ecosystem

- **Verified ISO Artifact:** `CyberDeckOS.iso` (`1.93 GiB` / `2,070,216,704` bytes • Hybrid BIOS + UEFI • SHA-256: `a28f78d342c2c0d07a7c65c3695a255633b9b103be04137c551ebe6e292e681e`)
- **Built-In Suites & Separated Repositories:**
  - `CyberBrowser v2.1.0`: <https://github.com/FuturisticSoftwares/CyberBrowser>
  - `CyberConky v2.1.0` (Auto Right-Docked, Draggable, Mini `24×24` HUD Buttons + Floating WebRadio): <https://github.com/FuturisticSoftwares/CyberConky>
  - `CyberDeckOS-PlasmaStyle`: <https://github.com/FuturisticSoftwares/CyberDeckOS-PlasmaStyle>
  - `CyberDeckOS-ColorScheme` (8 KDE Schemes): <https://github.com/FuturisticSoftwares/CyberDeckOS-ColorScheme>
  - `CyberDeckOS-SplashScreen` (Animated QML): <https://github.com/FuturisticSoftwares/CyberDeckOS-SplashScreen>
  - `CyberDeck-PUBLIC-CCTV` (Open Legal DOT/LTA Feeds): <https://github.com/FuturisticSoftwares/CyberDeck-PUBLIC-CCTV>
  - `VirtualDisplay`: <https://github.com/FuturisticSoftwares/VirtualDisplay>
  - `CyberKeyboard` & `CyberKeyboard-FloatingUI`: <https://github.com/FuturisticSoftwares/CyberKeyboard> / <https://github.com/FuturisticSoftwares/CyberKeyboard-FloatingUI>
  - Built-in **Chromium** (with managed WebRadio extension), native Linux **Steam** (`i386` + Mesa Vulkan), **CyberCloud9**, **CyberWorld 3D** (`login admin <user>` gate), full auto **PipeWire/PulseAudio/WirePlumber/KDE-Audio** drivers, **WHITEHATDEV** PowerShell-style translucent Konsole, auto **Scaled Mode (`Host+C`)** + **`1920×1080 (16:9)`** display, **Small** left-column desktop icons, `LZ4` ZRAM + `earlyoom`, Zero-Trust kernel sysctl hardening, and categorized **`CyberDeckOS-Tools`** menu.

