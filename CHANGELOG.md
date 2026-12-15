# Changelog — CyberDeckOS PROFESSIONAL

All notable versions of **CyberDeckOS** are tracked here and archived under `versions/`.
Format adheres to [Keep a Changelog](https://keepachangelog.com/) and [Semantic Versioning](https://semver.org/).

---

## [1.0.0] — 2026-12-14 (CyberDeckOS PROFESSIONAL — Debian 13 Trixie Foundation)

**Base OS:** Debian GNU/Linux 13 (`trixie`) • **Desktop:** KDE Plasma • **Architecture:** `amd64` (BIOS + UEFI `iso-hybrid`)  
**Version Record:** [`versions/v1.0.0/RELEASE-MANIFEST.json`](versions/v1.0.0/RELEASE-MANIFEST.json)

### Added
- **Modular Debian 13 Trixie `live-build` System (`live-build/`):**
  - Production `live-build/build-cyberdeckos-iso.sh` supporting 3 profiles (`core` for lightweight 4 GB RAM VMs, `full` for OSINT/Dev/IoT/Local-AI/VPN, and `pro-studio` adding Steam/Proton/Wine + Kdenlive/OBS Video Studio).
  - 7 modular Debian 13 package manifests (`00-base-debian13`, `10-kde-plasma-cyberdeck`, `20-dev-iot-toolchains`, `30-osint-secops-toolkit`, `40-vpn-privacy-tunnels`, `50-local-ai-agentic`, `60-media-gaming-studio`).
  - Automated chroot hooks for `zram` 4 GB RAM optimization, `ufw` firewall hardening, AppArmor, `i386` multiarch (Steam/Wine), Arduino/PlatformIO IoT udev permissions, dynamic Conky autostart, KDE multi-theme installation, CyberBrowser, Local AI CLI, and TerminalDeck integration.
- **CyberBrowser (`apps/cyberbrowser/`):**
  - Cross-platform (Linux + Windows) hardened OSINT & daily browser launcher with managed privacy policies, strict-CSP futuristic HUD Start Page, social media & OSINT bookmark workspace, and zero telemetry bloat.
- **Local-First Agentic AI (`ai-local/`):**
  - `cyberdeck-ai.py` offline/local LLM assistant integrating with Ollama (`127.0.0.1:11434`), 4 GB RAM lightweight model presets, and human-in-the-loop command safety approval.
- **KDE Plasma Multi-Theme Switcher, Dynamic Conky HUD & Calamares Installer (`desktop/`):**
  - Dynamic-NIC transparent right-side Conky HUD (`cyberdeck-hud-dynamic.conkyrc`) compatible with VirtualBox (`enp0s3`), Ethernet, Wi-Fi, and WireGuard (`wg0`).
  - 4 built-in themes (`cryo-cyan`, `emerald-matrix`, `ultraviolet`, `titanium-light`) + branded Calamares graphical installer descriptor.
- **Repository Security, Version Archive & Guides (`versions/`, `scripts/`, `docs/`):**
  - Hardened `.gitignore`, LF-enforced `.gitattributes`, `SECURITY.md`, `scripts/audit-cyberdeckos-repo.ps1`, VirtualBox BuildLab setup script (`scripts/setup-buildlab-vm.ps1`), and complete VirtualBox, BuildLab, Bare-Metal, and Raspberry Pi ARM64 roadmap guides.

---

## [0.1.0] — 2026-12-14 (Initial Prototype)
- Preserved original `debian-kde-prototype/` blueprint (`packages.list`, `cyberdeck-hud.conkyrc`, `kde-theme/metadata.json`, `build-live-iso.sh`) and full brand logo, 18 Tactical Wireframe HUD SVG/PNG icons, Nebula wallpaper, and demo media assets in `assets/`.
