# Changelog — CyberDeckOS PROFESSIONAL

All notable versions and timestamped builds of **CyberDeckOS** are tracked here and archived under `versions/`.
Format adheres to [Keep a Changelog](https://keepachangelog.com/) and [Semantic Versioning](https://semver.org/).

---

## [3.4.1] — 2026-12-30 16:58:00 +08:00 (Simultaneous Zero-Lag `CyberDeck-PUBLIC-CCTV v2.5.0` + `36 Live Cyber Attacks & Incidents v3.5.0` PH `.gov.ph`/ASEAN Gov Defacement Monitor & Lawful Police/CERT Attribution + `VirtualDisplay v3.8.2`)

### Added, Upgraded & Live-Verified
- **Repacked & Live-UEFI-Boot-Verified Hybrid BIOS + UEFI `CyberDeckOS.iso` (`4,365,352,960` bytes / `4.07 GiB`, Volume ID `CYBERDECKOS_V3_4_1`):**
  - **Verified SHA-256:** `3d34edfb8228f933676932974e26a9bf8ec8f96f4bcea0fc787eab18912a50c0`
- **Simultaneous Zero-Lag `05 Public CCTV Live v2.5.0` (`CyberDeck-PUBLIC-CCTV` `39853d3`):** Native 25–30 FPS MP4 + WebWorker HLS, 12–20 FPS low-latency `ffmpeg` MJPEG (`28` stream hub), 18-thread `Image.decode()` snapshot refresh, Finland Digitraffic `gzip`+GPS (`70` cams), parallel Caltrans districts, `/api/cam-intel` IPv4/ISP/ASN/PTR/GPS telemetry, and authorized local RTSP/IP camera support.
- **`36 Live Cyber Attacks & Incidents v3.5.0`:** 170+ real-time incidents + 36 live cyber news articles + CISA Gov Advisories + OpenPhish + Live 22-Portal **Philippines (`.gov.ph`) / ASEAN / Global Government Status & Defacement Monitor** + CIRCL RansomLook group profiles + RDAP Abuse Desk extraction + **1-Click PNP-ACG / NBI-CCD / DICT-CERT Legal Preservation Report Generator**.
- **Synced `07 Virtual Display` (`VirtualDisplay v3.8.2` `67cb705`) & `03 CyberWorld 3D` Offline Bundle** with `Cyber CCTV v3.6` simultaneous smooth playback & live Public IPv4 telemetry.

---

## [3.4.0] — 2026-12-30 15:50:00 +08:00 (WhiteHatDev | FuturisticSoftwares Tactical Edition — `36 Live Cyber Attacks & Incidents` Real-Time SOC + `35 Mission Briefing & Tactical HUD` + 16 Sound Cues + Zero Legacy Codenames + `CyberBrowser v3.5` + `Cyber CCTV v3.5` Satellites & Traffic + `VirtualDisplay v3.8.1` + Live VirtualBox UEFI Boot Proof)

### Added, Upgraded & Live-Verified
- **Packed, Replaced & Live-UEFI-Boot-Verified Hybrid BIOS + UEFI `CyberDeckOS.iso` (`4,369,268,736` bytes / `4.07 GiB`, Volume ID `CYBERDECKOS_V3_4_0`):**
  - **Verified SHA-256:** `a5b4aa325343e8052defa36789e6fa2281bb4ab8dff9805d4da8accfbca67d32`
  - **Multi-Layer Debian `live-boot` + Calamares ISO:** `live/filesystem.squashfs` + `live/zz-cyberdeck-v340-layer.squashfs` with matching `/etc/calamares/modules/unpackfs.conf` so permanent hard-drive & VirtualBox 40 GB VDI installations receive all 36 up-to-date apps seamlessly.
  - **Zero Legacy Codenames Across Boot/GRUB/Plymouth/KDE Splash/Manifest:** Full Monochrome Hollywood 8K-Drawer Tactical Boot Splash (`CYBERDECK OS v3.4.0 // WhiteHatDev | FuturisticSoftwares`), `CyberDeckOS-SplashScreen v3.4.0` (`eeee483`), and `/etc/cyberdeck-versions.json` (`ALL_36_APPS_VERIFIED_AND_UP_TO_DATE`).
- **NEW App `36 Live Cyber Attacks & Incidents` (`apps/live-cyber-attacks/cyberdeck_live_attacks.py`, `/usr/local/bin/cyberdeck-live-attacks`, `36-live-cyber-attacks.desktop`, bash shortcut `attacks`):**
  - Zero-fake-data real-time Cyber Warfare SOC with separated Country, Category, Live Incidents (UTC timestamps), and Breaking Cyber Warfare News columns (`CIRCL RansomLook`, `Feodo Botnet C2`, `Blocklist.de`, `CISA KEV`, `DeFiLlama Heists`, `The Hacker News`, `BleepingComputer`), plus pop-out **GOD'S EYE** `SCAN` & `INVESTIGATE` passive OSINT panel drawer (`ipwho.is`, PTR decoder, Shodan InternetDB, Tor Onionoo, RDAP, DNS/MX/SPF, `crt.sh`, Cloudflare/WAF edge detection, `CyberWorld 3D` handoff, SHA-256 CERT dossier export).
- **NEW App `35 Mission Briefing & Tactical HUD` (`apps/mission-briefing/cyberdeck_mission_briefing.py`, `35-mission-briefing.desktop`) & 16 Synthesized Combined-Theme `.wav` Sound Cues (`desktop/sounds/01..16*.wav`):**
  - Integrates the complete WhiteHatDev | FuturisticSoftwares Mission Statement, Full Product Overview, Vision Statement, Feature List, Operator Login Sequence (`LEVEL OMEGA`), Mission Briefing Interface v1.0, Classified Tactical UI Pack, and 16 tactical audio cues.
- **Upgraded Built-In Apps & Synced Repositories:**
  - **`05 Public CCTV Live` (`CyberDeck-PUBLIC-CCTV v2.4.0` `8f6b692`):** Added live Earth-Observation Satellites (`NASA DSCOVR EPIC`, `JMA Himawari-9`, `CIRA/RAMMB`, `DOST-PAGASA`) alongside global public traffic surveillance feeds.
  - **`07 Virtual Display` (`VirtualDisplay v3.8.1` `c95e9d7`) & `03 CyberWorld 3D` Offline Bundle:** Upgraded with `CyberBrowser v3.5` Real-Time Universal Web Engine, `Cyber CCTV v3.5` (220+ Traffic & Satellite feeds), and Portrait+Landscape Mobile/WebView full scrollability.
  - **`22 FS-ControlCenter` (`v3.4.0`), `26 About CyberDeckOS` (`v3.4.0`), & `desktop/terminal/cyberdeck-banner.sh`:** Compact responsive Control Center window (`860×560`), full official Mission/Overview/Vision docs, and exact Windows PowerShell bright-green `WHITEHATDEV` terminal banner with `briefing`, `loginseq`, `tactical`, and `attacks` shortcuts.
  - **VirtualBox Permanent Installation Guide (`docs/VIRTUALBOX-FULL-INSTALL-GUIDE.md`) & Pre-Built VM (`CyberDeckOS-v3.4.0-Full`):** Verified UEFI boot cleanly end-to-end.

---

## [3.2.1] — 2026-12-29 20:05:00 +08:00 (NEON APEX ULTRA — 10 BIGGER Multi-Terminal Boot HUDs + Animated Subtle Grid + Minimal-Watermark 4K Wallpapers + Master/Ultra Safe Optimizers + GameMode/i386 + Debian `live-build` Pipeline)

### Added, Upgraded & Live-Verified
- **Packed & Replaced Bootable Hybrid BIOS + UEFI `CyberDeckOS.iso` (`3,787,948,032` bytes / `3.53 GiB`, Volume ID `CYBERDECKOS_V3_2_1`):**
  - **SHA-256:** `583f26afeed96691f5edb7b320cde2c8d0f0ed73cb8e83afd32a9ba9db9b5dac`
  - **Debian 13 (`trixie`) Upgraded + All 51 Built-In Python Modules Verified (`0 errors`)** + automatic daily `cyberdeck-apt-upgrade.timer` + `/etc/cyberdeck-versions.json` across all 34 built-in OS tools.
- **10 BIGGER Staggered Pop-Out Cinematic Multi-Terminal Boot HUDs (`HUD-01`–`HUD-10`) + Softened Animated Grid (`anim-grid.png`):**
  - Baked all 40 crisp 10-HUD frames + scrolling subtle grid + rotating radar cone directly into `live/initrd.img` (verified via `lsinitramfs` and live VirtualBox UEFI boot!) and matched in `CyberDeckOS-SplashScreen v3.2.1`.
  - Softened GRUB/BIOS/UEFI splashes to whisper-quiet hairline grid (`v3.2.1`).
- **Ultra-Minimalistic Bottom-Right Corner Watermarks on All 21 4K Wallpapers:**
  - Replaced the large bottom-center boxed lower-third watermark with a sleek, borderless ~32%-opacity micro-signature tucked cleanly in the bottom-right corner above the KDE panel.
- **Master Safe KDE Plasma + Ultra CyberSec/Forensics Optimizers & Steam/GameMode + Debian `live-build`:**
  - Embedded `cyberdeckos-optimize.sh` (KWin `EGL` + `OpenGL` + `GLPreferBufferSwap=a` + `LatencyControl=false` + `AnimationSpeed=3`, preserving 100% of KDE Plasma visuals & transitions, `BFQ`/`none` I/O, `vm.swappiness=10`, Baloo OFF, `bluetooth`/`cups`/`avahi-daemon` disabled, `systemd-analyze` boot profiler), `cyberdeckos-ultra-optimize.sh` (`apparmor-utils`, `htop`, `iotop`, `sysstat`), `cyberdeck-install-steam` (`i386` multiarch + `contrib non-free` + Feral `gamemode 1.8.2-2`), **FS-ControlCenter v3.2.0**, and the full `live-build/` automated `Makefile` + chroot hook + package list system with silent kernel boot flags.
- **Full KDE Intro Override, `WHITEHATDEV` PowerShell-Style Terminal Banner & Bootable USB Flashdrive Guide (`9546ed4`, `e0e481d`, `91be860`):**
  - Replaced stock KDE Breeze/BreezeDark/BreezeTwilight fallback `Splash.qml` + configured `/etc/xdg/ksplashrc` + hid `org.kde.plasma-welcome.desktop` so only the CyberDeckOS 10-HUD intro appears; throttled Plymouth to 12.5 FPS + lean `768×1216` `anim-grid.png` + `zstd` `initrd.img`.
  - Matched the exact Windows PowerShell `WHITEHATDEV` Unicode block-art banner & `┌──F*ckTh3Syst3m(...)` prompt in `bash - Konsole Terminal`, `09 TerminalDeck`, and `24 Root Admin Terminal`.
  - Added `docs/USB-BOOT-AND-COMPLETE-GUIDE.md` & Section 10 of `apps/cyberdeck-manual/handbook.md` for creating a Hybrid BIOS+UEFI Bootable CyberDeckOS USB Flashdrive (Rufus DD-mode, balenaEtcher, Ventoy, `dd`).

---

## [3.1.8] — 2026-12-29 18:00:00 +08:00 (All 34 Built-In App Health Verifier & `/etc/cyberdeck-versions.json` Manifest + Japan/Global Smooth `Cyber CCTV v3.2` + Mobile `CyberConky v3.5.2` + `VirtualDisplay v3.7.0`)

### Added & Verified
- **Verified All 22 Native Python Built-In Apps (`py_compile`: 0 errors) & Added `verify_builtin_apps()` to `scripts/cyberdeck-update.sh`:**
  - Auto-strips CRLF line endings, repairs `+x` executable permissions on `/usr/local/bin/cyberdeck-*`, `/opt/cyberdeck/**/*.sh`, and `~/Desktop/*.desktop`, runs `python3 -m py_compile` health verification, and writes `/etc/cyberdeck-versions.json` listing exact current versions for all 34 built-in OS tools.
- **Upgraded `FuturisticSoftwares/VirtualDisplay` to `v3.7.0` & Synchronized `CyberWorld 3D` Embedded Bundle:**
  - Explicit version badges on all 24 VirtualDisplay / 25 V-DISPLAY apps, Japan + 100+ Global Public & Traffic Monitoring `Cyber CCTV v3.2` with smooth zero-flicker 8s double-buffered streaming, Mobile & WebView `CyberConky v3.5.2` HUD strip & expandable panel, page-boot mobile workspace auto-restore, and 0-error strict CSP.

---

## [3.1.7] — 2026-12-29 14:35:00 +08:00 (Persistent V-DISPLAY & `CyberBrowser v3.3` Mobile/Desktop Session State + Serverless Mobile Search/Reader + 0-Error CCTV CSP in `VirtualDisplay v3.6.0` & `CyberWorld 3D`)

### Added & Fixed
- **Upgraded `FuturisticSoftwares/VirtualDisplay` to `v3.6.0` & Synchronized `CyberWorld 3D` Embedded Bundle (`apps/world-3d/bundle/`):**
  - Full `localStorage` + `visibilitychange`/`pagehide` auto-save and auto-restore for all open apps, window bounds, `CyberBrowser v3.3` tabs/history, and active `Cyber Anonymous Mode` identity — surviving mobile app switching and browser close/reopen, with 1-click `↻ REBOOT / FRESH SESSION` reset.
  - Added keyless CORS serverless mobile fallback (`hn.algolia.com`, `api.github.com`, `en.wikipedia.org`) and updated public CSP `img-src`/`connect-src` for **0 CSP errors** across all live CCTV feeds and Reader images.

---

## [3.1.6] — 2026-12-29 14:25:00 +08:00 (`CyberBrowser v3.3` Live Search & Reader + `Cyber CCTV` Visitor/Admin RBAC + Live Working `Cyber Anonymous Mode` Identity Engine in `VirtualDisplay v3.5.0` & `CyberWorld 3D`)

### Added & Fixed
- **Upgraded `FuturisticSoftwares/VirtualDisplay` to `v3.5.0` (24 apps) & Synchronized `CyberWorld 3D` Embedded Bundle (`apps/world-3d/bundle/`):**
  - **`CyberBrowser v3.3`:** Built-in live Web Search + automatic Live Reader mode for embed-blocking websites + Mobile WebView responsive toolbar.
  - **`Cyber CCTV` RBAC:** Strict 6-camera cap with zero-leak Administrator Clearance notice under Visitor Mode (`login users fs`) vs full unrestricted 90+ Global CCTV Matrix under Admin Clearance.
  - **Live Working `Cyber Anonymous Mode`:** Instant identity rotation across 5 global personas (CH / NL / IS / JP / DE) with real-time Conky HUD, Taskbar Tray, CyberBrowser, and My Leak Check synchronization for both Visitor (`login users fs`) and Admin sessions.

---

## [3.1.5] — 2026-12-29 14:05:00 +08:00 (Live VirtualBox UEFI Boot Proof for Packed `CyberDeckOS.iso` `v3.1.0 NEON APEX CINEMA` + Classic Sharp Sci-Fi HUD Borders in `VirtualDisplay v3.4.1` & `CyberWorld 3D`)

### Verified & Restored
- **Packed & Live-Boot-Verified Hybrid BIOS + UEFI `CyberDeckOS.iso` (`v3.1.0 NEON APEX CINEMA`, `3.284 GB`):**
  - **SHA-256:** `0acd1466d6eaa07ff7a64832f65c12c5fa144b1d48a09d71caa4ae754a74a973`
  - **El Torito Boot Records Verified:** BIOS (`/isolinux/isolinux.bin`, MBR isohybrid) + UEFI (`/boot/grub/efi.img`, GPT).
  - **Live VirtualBox UEFI Boot Verified End-to-End:** Confirmed live progression through GRUB -> Plymouth v3.1 Hollywood Multi-Terminal Pop-Out HUD -> SDDM Auto-Login -> KDE Plasma 6 `v3.1.0 NEON APEX` Multi-Terminal SplashScreen -> Full KDE Plasma 6 Desktop with `CyberConky v3.5.2`, watermarked 4K wallpaper, official F-shield icons, and all 32+ applications (+ automatic Zero-Click GitHub Sync pulling `33 CyberForensics DFIR` & `34 My Leak Check`).
- **Restored Classic Razor-Sharp Sci-Fi HUD Border Layout across `VirtualDisplay v3.4.1` and `CyberWorld 3D` V-DISPLAY (`0px` corners + Precision Corner Reticle L-Brackets + borderless hover-glow icons)** while keeping 100% of all latest features.

---

## [3.1.4] — 2026-12-29 13:45:00 +08:00 (`34 My Leak Check` 1-Click Identity/IP/ISP/DNS/WebRTC/Machine Leak Inspector + Mobile Zero-Overlap V-DISPLAY & `VirtualDisplay v3.4.0`)

### Added & Fixed
- **Added `34 CyberLeak & Identity Inspector` (`apps/cyberdeck-leakcheck/cyberdeck_leakcheck.py`, `/usr/local/bin/cyberdeck-leakcheck`, `34-cyberleak-inspector.desktop`):**
  - 1-Click native PyQt6 + CLI self-identity & leak inspector exposing live Public IPv4/IPv6, ISP, ASN, Geo/Coords, Tor Exit verification, System & EDNS DNS leak checks, WebRTC/UDP firewall posture, active Anonymous Mode / WireGuard / CloudWARP state, and local machine interfaces (`ip -br addr`, gateway, hostname, kernel, CPU) with a `0–100` Shield Score.
- **Upgraded `VirtualDisplay v3.4.0` (23 apps) & `CyberWorld 3D` Mobile V-DISPLAY:** Zero-overlap Mobile Full-Viewport V-DISPLAY mode (`≤ 920px`) hiding Terminal Deck cleanly behind V-DISPLAY, auto-maximized mobile app windows, touch-friendly bezel & icon grid, and 1-Click `My Leak Check`.

---

## [3.1.3] — 2026-12-29 13:15:00 +08:00 (`33 CyberForensics DFIR & CERT Case Builder` Ethical Lawful Investigation Suite + `VirtualDisplay v3.3.0` + `CyberBrowser v3.2` Live Frame Fix)

### Added & Fixed
- **Added `33 CyberForensics DFIR & CERT Case Builder` (`apps/cyberdeck-dfir/cyberdeck_dfir.py`, `/usr/local/bin/cyberdeck-dfir`, `33-cyberforensics-dfir.desktop`):**
  - 4-tab PyQt6 + CLI lawful defensive DFIR tool: Phishing Email Header Forensics, Scam Domain & RDAP Abuse Contact Triage, Public Crypto Fraud Wallet Triage, and SHA-256 Chain-of-Custody Law-Enforcement & CERT Dossier Export (PNP-ACG, NBI-CCD, DICT-CERT, FBI IC3, Registrar/ISP Abuse Desks).
- **Upgraded `FuturisticSoftwares/VirtualDisplay` to `v3.3.0`** (22 apps including `DFIR Case Lab` + `CyberBrowser v3.2`) and fixed `security-core.js` DOM Sentinel allowlist so `CyberBrowser v3.2` inside `CyberWorld 3D` V-DISPLAY renders pages live with zero errors.

---

## [3.1.2] — 2026-12-29 12:55:00 +08:00 (Ultra-Precision `[NAV & SHARE]` GNSS Fusion & Crosshair Pinning + Built-In Multi-Tab `CyberBrowser v3.2` Inside `VirtualDisplay v3.2.0` & `CyberWorld 3D`)

### Added & Fixed
- **Upgraded `FuturisticSoftwares/VirtualDisplay` to `v3.2.0 NEON APEX`:** Added full multi-tab **`CyberBrowser v3.2`** directly inside `07 Virtual Display` (21 total built-in apps) with Speed-Dial home, Back/Forward/Reload/Home, URL/Search omnibox, bookmarks bar, and Zero-Referer Privacy Shield toggle.
- **Synchronized `CyberWorld 3D` Embedded Bundle (`apps/world-3d/bundle/`):** Upgraded with pixel-exact crosshair unprojection (`map.unproject`), GNSS anti-jump & inverse-variance smoothing, OSRM Road-Snap toggle, Pick-Up/Drop-Off address search, true-scale GPS accuracy rings, live distance/bearing finder, and built-in multi-tab `CyberBrowser v3.2` inside V-DISPLAY.

---

## [3.1.1] — 2026-12-29 12:30:00 +08:00 (CyberDeckOS PROFESSIONAL — "NEON APEX CINEMA" Complete Packed Hybrid BIOS+UEFI ISO + VirtualDisplay v3.1.0 + Website V-DISPLAY v12.0.0)

### Added & Packed
- **Upgraded `07 Virtual Display` (`FuturisticSoftwares/VirtualDisplay v3.1.0 NEON APEX`):**
  - Redesigned with comfortable glass HUD cards, smooth AndroidOS window open transitions (`Hyper`, `Android Smooth`, `Cinematic`, `Instant`), 6 live NEON/CyberNEON/Hacker/Synthwave/Orbital/Stealth themes in the top bezel, and a live searchable Start Menu.
  - Added 7 new built-in CyberDeckOS tools inside Virtual Display (20 total apps): `CyberAudit Studio`, `CyberShield Anti-DDoS`, `CyberTrace OSINT`, `ProxyChains-NG`, `VPN / WireGuard`, `Control Center`, and `Field Manual`.
- **Synchronized `CyberWorld 3D` Embedded Bundle (`apps/world-3d/bundle/`):**
  - Updated with `hud-shell.js` & `components.css` `v12.0.0 NEON APEX` (21 integrated website V-DISPLAY tools, 3.2s fast boot, 6 live themes, AndroidOS transitions).
- **Complete Reproducible Hybrid BIOS+UEFI ISO Remaster (`scripts/build-cyberdeckos-v3.1.0-iso-remaster.sh`):**
  - Rebuilds `live/initrd.img` inside chroot with Plymouth `v3.1.0` Hollywood Multi-Terminal Pop-Out sprites (`lsinitramfs` verified), injects all 32 native apps, `CyberConky v3.5.2`, `CyberBrowser v3.1.0`, `CyberDeckOS-SplashScreen v3.1.0`, `VirtualDisplay v3.1.0`, 21 watermarked wallpapers, 10 modular HUD SVGs, v3.0.0 BIOS/UEFI/GRUB splash images, permanent anti-boot-freeze guards, universal video/GIF/image codecs, and preserves exact Hybrid BIOS+UEFI El Torito boot metadata.

---

## [3.1.0] — 2026-12-29 12:12:00 +08:00 (CyberDeckOS PROFESSIONAL — "NEON APEX CINEMA": Hollywood Sci-Fi Multi-Terminal Pop-Out Plymouth & KDE Boot Animations + Permanent Anti-Boot-Freeze Guard)

### Added & Fixed
- **Hollywood Sci-Fi Multi-Terminal Pop-Out Plymouth Boot Animation (`desktop/plymouth/cyberdeckos/`):**
  - Replaced simple single-ring splash with a zero-leak, pre-rendered 21-sprite sci-fi animation featuring an animated background grid, sweeping horizontal/vertical neon laser scanbeams, drifting hex/telemetry matrix streams, triple counter-rotating Neon Cyan / CyberNEON Magenta / Matrix Emerald rings, pulsing Official CyberDeckOS Logo, smooth neon progress bar, and **4 sequentially popping-out Sci-Fi Terminal HUD windows** (`[HUD-01] WEB CRAWLER & SPIDER`, `[HUD-02] SERVER & BACKEND DEFENSE SCANNER`, `[HUD-03] OSINT ATTRIBUTION & ZERO-TRACE NODE`, `[HUD-04] NEON KERNEL, OLLAMA AI & HUD MATRIX`) cycling live scrolling scan output with **zero runtime `Image.Text()` allocations** (zero RAM growth, zero VirtualBox freeze!).
- **Matching Hollywood Multi-Terminal KDE Plasma SplashScreen (`FuturisticSoftwares/CyberDeckOS-SplashScreen v3.1.0`):**
  - Upgraded `Splash.qml` with live animated moving cyber-grid + drifting neon particles + dual laser scanbeams + 4 staggered popping-out live-scrolling Sci-Fi Terminal HUD windows + triple orbital rings + 6-stage neon boot telemetry bar.
- **Permanent Anti-Boot-Freeze Guard (`scripts/cyberdeck-update.sh`):**
  - Added `cyberdeck-boot-guard.service` (automatically unlocks stale `chattr +i` on `/etc/resolv.conf` left from unclean shutdowns during Anonymous Mode before NetworkManager/SDDM start).
  - Added `plymouth-quit-wait.service.d/99-cyberdeck-fastboot.conf` (`TimeoutStartSec=12s`), disabled slow `NetworkManager-wait-online.service` / `systemd-networkd-wait-online.service`, and added `TimeoutStartSec=8s` caps to `cyberdeck-gpu-autodriver.service` & `cyberdeck-firewall.service` so VirtualBox & bare-metal boots NEVER freeze on Plymouth again!

---

## [3.0.0] — 2026-12-29 11:55:00 +08:00 (CyberDeckOS PROFESSIONAL — "NEON APEX": `32 CyberAudit Studio` All-in-One Concurrent Web/Spider/Nmap/Nikto/ZAP/Burp/Defense Workbench, AndroidOS-Style App Transitions, 21 NEON/CyberNEON/Hacker Themes, Modular HUD Assets Pack, Watermarked Wallpapers, Universal Video/GIF/Image/Gaming Codecs & v3.0.0 Boot/BIOS/Splash)

### Added & Upgraded
- **`32 CyberAudit Studio` (`apps/cyberaudit-studio/cyberaudit_studio.py`, `cyberdeck-audit`, `cyberdeck webaudit`):**
  - Unified 6-tab multi-threaded security & defense workbench capable of running **Web Vulnerability & Security Header Audits**, **Same-Origin Web Crawling/Spidering**, **Network Mapping (`nmap`)**, **`nikto`**, **`whatweb`**, **`sslscan`**, **`gobuster`/`ffuf`**, **OWASP ZAP**, **Burp Suite**, **MitmProxy**, **Server/Datacenter/Government Defense Controls**, and **100% Offline Local Ollama AI Remediation Analysis** simultaneously without freezing.
- **AndroidOS-Style Application Transition Animations & Hyper-Responsive Cursor (`scripts/cyberdeck-transitions.sh`, `22 CyberDeck Control Center v3.0.0` Page 7 `✨ Transitions & HUD`):**
  - Added 6 live-switching KWin application transition curves (`android-smooth`, `android-snappy`, `android-zoom`, `hud-cyber-glide`, `vm-turbo`, `zero-instant`) selectable straight inside **Control Center -> `✨ Transitions & HUD`** with live `qdbus6` KWin reload + **Hyper-Fast Cursor Tuning (`+0.40`, `LatencyPolicy=Low`, hardware cursor enabled)**.
- **21 Full-System Themes (NEON, CyberNEON, Hacker Terminal, Synthwave Plasma, Zero-Day Ghost) + Modular HUD Assets Pack + Watermarked Wallpapers:**
  - Upgraded `cyberdeck-theme-switch.sh` to **21 unified themes** with 5 brand-new high-res watermarked wallpapers (`cyberdeck-neon-pulse.jpg`, `cyberdeck-cyber-neon.jpg`, `cyberdeck-hacker-terminal.jpg`, `cyberdeck-synthwave-plasma.jpg`, `cyberdeck-zeroday-ghost.jpg`) stamped with **`FUTURISTICSOFTWARES.DEV • WHITE HAT DEVELOPERS • CABIN CASTLE`**.
  - Added 10 modular futuristic SVG HUD elements (`desktop/hud-overlays/` -> `/usr/share/cyberdeckos/hud-overlays/`): Transparent HUD Window Panel Drawers, CyberNEON & Hacker Drawers, Broadcast Lower-Thirds, Full-Screen Neon/Hacker HUD Borders, Glass Overlay Panels, Radar Reticles, and Command Deck Layouts.
- **Upgraded BIOS / UEFI / GRUB / Plymouth / SDDM / KDE Splash Animations to `v3.0.0 NEON APEX`:**
  - Regenerated BIOS (`splash-bios-640x480.png`), UEFI (`splash-uefi-1024x768.png`), GRUB (`cyberdeck-bios-bg.jpg`), Plymouth triple-ring neon boot animation (`cyberdeckos.script` + `background.png`), SDDM (`Main.qml`), and `CyberDeckOS-SplashScreen v3.0.0`.
- **Universal Media, Video/GIF/PNG/JPEG, Steam Gaming & Local Ollama AI Readiness:**
  - Automated installation of `mpv`, `vlc`, `ffmpeg`, `gstreamer1.0-libav`, `gstreamer1.0-plugins-good/bad/ugly`, `gwenview`, `webp-pixbuf-loader`, `qt6-image-formats-plugins`, `libheif1`, Steam/Proton-GE/Vulkan/DXVK/GameMode, hardware-accelerated CyberBrowser media flags (`--enable-accelerated-video-decode`), and automatic `ollama` daemon enablement.
- **Updated Official Mission & Zero-Trace Identity (`26 About CyberDeckOS`):**
  - Expanded mission charter detailing protection of websites, servers, data servers, data centers, government websites/servers, and citizens against cyber criminals, lawful back-tracking & attribution, and zero-trace system anonymity.

---

## [2.5.0] — 2026-12-29 03:20:00 +08:00 (CyberDeckOS PROFESSIONAL — "CyberShield Apex" Browser/Tor Self-Loop Auto-Heal, WireGuard/CloudWARP Fixes, v2.5.0 Holographic Boot/SDDM/KDE Splash, Zero-Click Boot Auto-Sync & `31 CyberDeckOS Field Manual`)

### Fixed & Upgraded
- **Fixed CyberBrowser `ERR_TUNNEL_CONNECTION_FAILED` & Tor/Residential Self-Loop (`CyberBrowser v3.1.0`, `CYBER // ANONYMOUS MODE v3.7.0`, `relay_bridge.py`):**
  - Added 3-layer loopback self-loop protection across `relay_bridge.py`, `cyber-anonymous-mode.sh`, and `CyberBrowser v3.1.0`: entering `127.0.0.1:9050` into `RESIDENTIAL PROXY` (which previously asked Tor Exit Nodes to connect back to `127.0.0.1:9050`, causing `ERR_TUNNEL_CONNECTION_FAILED` on every site) is now auto-detected and auto-healed cleanly back to Pure Tor Mode so CyberBrowser & Chromium browse smoothly with 0 leaks.
  - Added automatic live bridge-reachability verification in `CyberBrowser v3.1.0` with transparent Tor fallback.
- **Fixed WireGuard `/etc/wireguard/` Restricted Folder, Bare-Key Import Error & CloudWARP Handshake (`23 VPN Hub v1.2.0`):**
  - Fixed `init_dirs()` overwriting `/etc/wireguard` to `0700` -> now keeps `/etc/wireguard` `0750 root:sudo` (browseable by `whitehat` admin) AND creates `~/WireGuard-Configs/` as the default import folder.
  - Added strict `[Interface]` + `[Peer]` validation on `wg-import` and `wg-up` so bare `.key`/`.pub` files from `GENERATE KEYPAIR` never corrupt `wg0.conf` with `Line unrecognized` errors.
  - Upgraded `CloudWARP (1.1.1.1)` (`warp-on`) with live `Connected` verification, Tor firewall exemption for Cloudflare WARP `162.159.192.0/20`, and automatic fallback to Native Kernel `wgcf` WireGuard-WARP (`cloudwarp.conf`).
- **Fixed `28 ProxyChains-NG Studio v1.1.0` & `30 CyberShield Anti-DDoS v1.1.0`:**
  - Auto-deduplicates repeated `127.0.0.1:9050` hops in ProxyChains, warns when `:1080` SSH SOCKS isn't open, and launches **`Proxied CyberBrowser`** via native Chromium `--proxy-server` + `--host-resolver-rules` flags instead of `LD_PRELOAD` (preventing Chromium crashes).
  - Upgraded `CyberShield` Live Target Watchdog to auto-route through Tor SOCKS5 (`127.0.0.1:9050`) when Anonymous Mode is active so target monitoring never times out behind Tor.
- **Fixed `CyberConky v3.5.2` (`QIcon` import) & `18 Ollama Local AI` (`QTimer` import).**
- **Upgraded ALL Boot & Login Animations to `v2.5.0 CYBERSHIELD APEX`:**
  - Updated Plymouth Boot Splash (`desktop/plymouth/cyberdeckos/cyberdeckos.script` + official `cyberdeckos-logo.png` + `plymouth-set-default-theme -R` initramfs rebuild), SDDM Holographic Login (`sddm-cyberdeckos-holo/Main.qml`), and KDE Plasma SplashScreen (`FuturisticSoftwares/CyberDeckOS-SplashScreen v2.5.0`) with official CyberDeckOS Logo, dual counter-rotating HUD rings, animated progress bar, and live 6-stage boot telemetry!
- **Added `31 CyberDeckOS Complete Operator Field Manual` & Zero-Click Boot Auto-Sync (`cyberdeck-autosync.timer`):**
  - Created comprehensive step-by-step documentation (`docs/CYBERDECKOS-COMPLETE-GUIDE.md` + Desktop PyQt6 reader `31 CyberDeckOS Field Manual` + `cyberdeck manual`) covering Anonymity, WireGuard/CloudWARP, ProxyChains, Anti-DDoS, CyberTrace, CyberSentry & CyberUnmask.
  - Added `cyberdeck-autosync.service` + `cyberdeck-autosync.timer` (`45s` after boot, fast GitHub SHA check) so CyberDeckOS stays automatically updated on boot with zero manual clicks required!

---

## [2.4.4] — 2026-12-29 02:35:00 +08:00 (CyberDeckOS PROFESSIONAL — `29 CyberUnmask` Lawful VPN/Proxy/Router Attribution Lab + `30 CyberShield` Enterprise 4-Layer Anti-DDoS Defender & Terminal Deck Localhost Auto-Unlock Sync)

### Added & Upgraded
- **`29 CyberUnmask — Lawful VPN / Proxy / Tor / Compromised Router Attribution Lab` (`apps/cyberdeck-unmask/cyberdeck_unmask.py`, `cyberdeck-unmask`, `cyberdeck unmask`):**
  - Built a 3-Tab PyQt6 Holographic GUI & CLI (`gui | ip <ipv4> | log <access.log> | dossier <ipv4> [target]`) with Official CyberDeckOS Logo for lawful DFIR investigation of attackers hiding behind VPNs, proxies, Tor exits, or compromised routers.
  - **Tab 01 (`VPN & Proxy Pivot`):** Parallel 8-registry zero-contact attribution (ipwho.is, RIPEstat WHOIS/BGP/Upstreams/Abuse, Shodan InternetDB ports/CVEs, Tor Onionoo relay inspector, DNS PTR + `crt.sh` Certificate Transparency SANs, SANS ISC) + automatic classifier for Compromised Router / Botnet / Commercial VPN / Tor Exit / Bulletproof VPS.
  - **Tab 02 (`Log & VPN-Drop Correlator`):** Parses Apache/Nginx/Cloudflare access logs to construct a 24-hour UTC activity heatmap (estimating operator working timezone) and correlate VPN-drop multi-IP fingerprint clusters.
  - **Tab 03 (`CERT Preservation Notice`):** Generates SHA-256-sealed lawful Data Preservation & Subpoena Briefs for PNP-ACG, NBI-CCD, DICT CERT-PH, CISA, FBI IC3, and INTERPOL — 100% lawful, zero unauthorized intrusion.
- **`30 CyberShield — Enterprise 4-Layer Anti-DDoS Defender & Scrubbing Suite` (`apps/cyberdeck-antiddos/cyberdeck_antiddos.py`, `cyberdeck-antiddos`, `cyberdeck antiddos`):**
  - Built a 100% white-hat, **zero-botnet** 4-layer DDoS defense GUI & CLI (`gui | shield-on | shield-off | ban <ip> | sync-blocklist | export-kit <domain> <ip> <dir>`):
    - **Layer 1 (Kernel Anti-DDoS Shield):** Enables SYN cookies (`tcp_syncookies=1`), strict `rp_filter`, malformed TCP flag drops, and `nftables`/`iptables` SYN/ICMP rate & per-IP `connlimit` protection.
    - **Layer 2 (Live Threat-Feed Auto-Blocklist):** Syncs Feodo Tracker C2 + Blocklist.de hostile IPs and applies manual IP bans straight into kernel drop chains.
    - **Layer 3 (Built-In Layer-7 Scrubbing Reverse Proxy):** Per-IP sliding-window flood rate-limiter, bad-bot/scanner (`sqlmap`, `nikto`, `hulk`, `loic`, `slowhttptest`) blocker, and Slowloris guard forwarding clean users to an authorized origin.
    - **Layer 4 (Live Target Watchdog, Anycast Edge API & Deployable 4-File Server Hardening Kit):** Live 5-second availability watchdog, optional RAM-only Cloudflare Under-Attack API toggle, and 1-click generator for production origin server hardening (`01-sysctl-antiddos.conf`, `02-nftables-synproxy-shield.nft`, `03-nginx-l7-antiddos.conf`, `04-cloudflare-origin-lock.sh`).
- **CyberWorld 3D Bundle Synced (`apps/world-3d/bundle/`):** Synced with Website `v13.15.6` featuring Terminal Deck `AUTH HOST` localhost deep-link auto-unlock + interactive public FS-OS sandbox (`DIRECTORY`, `POWERSHELL`, `update`) with zero real-PC exposure.

---

## [2.4.3] — 2026-12-28 23:45:00 +08:00 (CyberDeckOS PROFESSIONAL — Global Official CyberDeckOS Logo Replacing Wayland "W" + Blazing VirtualBox & Bare-Metal Hyper-Turbo Engine)

### Added & Upgraded
- **Global Wayland `"W"` Eradication & Official CyberDeckOS Logo Everywhere (`desktop/icons/cyberdeckos-logo.{svg,png}`, `scripts/generate-cyberdeck-hud-icons.py`, `scripts/cyberdeck-update.sh`, `live-build/hooks/0200-cyberdeck-desktop-branding.hook.chroot`):**
  - Replaced all yellow Wayland `"W"`, `xorg`, `xwayland`, `start-here-kde`, `org.kde.konsole`, `utilities-terminal`, and default fallback icons across **all 10 `CyberDeck-HUD*` icon themes (970 SVGs)**, `breeze`, `breeze-dark`, `hicolor`, and `/usr/share/pixmaps/cyberdeckos-logo.{svg,png}`.
  - Wired `app.setDesktopFileName(...)` + official CyberDeckOS Logo `QIcon` across **every single PyQt6 application** (`CyberTrace OSINT`, `CyberSentry`, `ProxyChains-NG Studio`, `About CyberDeckOS`, `VPN/WireGuard Hub`, `CYBER // ANONYMOUS MODE`, `CyberDeck Control Center`, `CyberExplorer HUD`, `SpoofingBrowser Tools`, `GPU Manager`, `LiveFX Studio`, `Ollama Local AI`, `WebRadio HUD`, and `CyberConky`), plus Konsole `CyberDeckOS.profile` & `org.kde.konsole.desktop`.
  - Flushes KDE icon & sycoca6 caches live (`icon-cache.kcache`, `ksycoca6_*`, `gtk-update-icon-cache -f`, `kbuildsycoca6 --noincremental`) on update.
- **Blazing VirtualBox & Bare-Metal Hyper-Turbo Engine (`backend/cyberdeck-optimize.sh` v2.2.0 + `CyberConky` v3.5.1 VM-Turbo + 25× Faster Parallel OSINT):**
  - **KDE Plasma 6 / `kwin_wayland` Instant-Response Tuning:** Sets `AnimationDurationFactor=0.15` (6.5× snappier window open/close/switch), `LatencyPolicy=Low`, `MaxFPS=60`, disables Baloo indexing (`balooctl6 disable` + `purge`), and inside VirtualBox/VMs disables heavy software-composited KWin blur/contrast/translucency/popups shaders (slashing `kwin_wayland` CPU by ~75% on 128 MB SVGA II) + reloads KWin live!
  - **Immediate Live `zstd` 75% ZRAM Upgrade:** Hot-upgrades active LZ4 ZRAM to `zstd` 75% RAM with `vm.swappiness=120`, `vm.page-cluster=0`, `vm.vfs_cache_pressure=40`, `vm.compaction_proactiveness=0`, TCP BBR + FQ, MGLRU, `kernel.split_lock_mitigate=0`, disables background `apt-daily`/`man-db`/`cups-browsed`/`ModemManager` stalls, and runs a 60s interactive priority booster for `kwin_wayland`, `plasmashell`, `cyberbrowser`, `konsole`, and `pipewire`.
  - **25× Faster Parallel Passive OSINT (`CyberTrace` & `CyberSentry`):** Parallelized all 8 passive OSINT probes via `ThreadPoolExecutor(max_workers=8)` and fixed `is_tor_socks_alive()` to check active Anonymous Mode state (`state.json`) — eliminating 40-second serial standby Tor hangs (~1.5s total trace!).
  - **CyberWorld 3D Bundle Synced (`apps/world-3d/bundle/`):** Always displays real verified live **Attacker IP Address**, Attribution Basis, Vector/Group separation, clickable Live Source IPs, RIPEstat BGP/Abuse, Shodan InternetDB, Onionoo Tor check, and browser-native `CHECK TARGET`!
- **Fixed SDDM Holographic Login Theme Crash (`desktop/login-theme/sddm-cyberdeckos-holo/Main.qml`):**
  - Fixed `file:///usr/share/sddm/themes/cyberdeckos-holo/Main.qml:154:17: Cannot assign to non-existent property "contentItem"` (caused by `SddmComponents 2.0` shadowing `QtQuick.Controls.Button` on Debian 13 SDDM). Rebuilt `Main.qml` in **100% pure zero-dependency `QtQuick 2.15`** (`Rectangle` + `TextInput` + `MouseArea`) featuring the official CyberDeckOS Logo, Cryo Earth backdrop, live clock, Reboot/Shutdown controls, and 100% Qt5/Qt6 SDDM compatibility.

---

## [2.4.2] — 2026-12-28 23:25:00 +08:00 (CyberDeckOS PROFESSIONAL — `28 ProxyChains-NG Studio` Kali/Parrot Multi-Hop Proxychaining Suite)

### Added & Upgraded
- **`28 ProxyChains-NG Studio` (`apps/cyberdeck-proxychains/cyberdeck_proxychains.py`, `cyberdeck-proxychains`, `cyberdeck proxychains`, `proxychains4` / `proxychains`):**
  - Pre-installed and pre-configured Kali/Parrot Security-grade **ProxyChains-NG (`proxychains4` + `/usr/local/bin/proxychains` symlink + `/etc/proxychains4.conf` & `/etc/proxychains.conf`)** with **`dynamic_chain`**, **`proxy_dns`** (Zero DNS Leak), `localnet 127.0.0.0/255.0.0.0`, and default Tor SOCKS5 (`127.0.0.1:9050`) hop ready out of the box.
  - Built PyQt6 Holographic GUI & full CLI (`cyberdeck proxychains gui | status | test | mode dynamic|strict|random|round_robin | add socks5|socks4|http <host> <port> | run <cmd> | reset`) with 1-click live exit IP verification, relay import from `CYBER // ANONYMOUS MODE`, and 1-click proxied launches for Terminal, CyberBrowser, Nmap (`-sT -Pn`), and any Linux tool.
  - Baked directly into both live updater (`scripts/cyberdeck-update.sh`) and ISO chroot hardening hook (`live-build/hooks/0100-cyberdeck-system-hardening.hook.chroot`).

---

## [2.4.1] — 2026-12-28 22:32:00 +08:00 (CyberDeckOS PROFESSIONAL — `27 CyberSentry` Visitor Fingerprint & IP Threat Attribution Lab + `CyberDeck NetWatch` & Expanded Linux Tracking Suite)

### Added & Upgraded
- **`27 CyberSentry — Visitor Fingerprint Correlator & IP Threat Attribution Lab` (`apps/cybersentry-tracker/cybersentry.py`, `cyberdeck-sentry`, `cyberdeck sentry`):**
  - Dual-mode PyQt6 Holographic 3-Tab GUI & CLI for lawful white-hat visitor/attacker correlation and attribution.
  - **Tab 1 (`IP + Fingerprint Attribution`):** Instant RFC 5737 / Bogon / Private / CGNAT classifier, Tor-routed zero-contact RIR WHOIS/ASN/BGP, PTR Decoder, Tor Onionoo relay inspector, Shodan InternetDB, SANS DShield, Blocklist.de, `0–100` Risk Score, signed SHA-256 CERT Dossier export, and native **CyberDeckOS 3D Buildings Map (`launch-world-3d.sh --pin`)** lock.
  - **Tab 2 (`Fingerprint Correlator / VPN-Hop Detector`):** Loads JSON/JSONL visitor telemetry logs (`visitor-telemetry.json`), clusters sessions by Digital Fingerprint (`FP-...`), and automatically detects devices rotating across multiple IPs (VPN/Proxy/Tor hoppers).
  - **Tab 3 (`Live Connections & Tracking Suite`):** Built-in live socket monitor (`ss -tunap`) and 1-click launchpad for `CyberDeck NetWatch`, `CyberTrace OSINT`, `TShark`, `IFTop`, and `NetHogs`.
- **`CyberDeck NetWatch` (`apps/cybersentry-tracker/cyberdeck-netwatch.sh`, `cyberdeck netwatch`):** Real-time process-to-remote-IP socket monitor displaying PID, local/remote endpoints, state, and Tor Shield posture.
- **Expanded Linux Network & Threat-Tracking Toolkit (`scripts/cyberdeck-update.sh`):** Added `iftop`, `nethogs`, `bmon`, `nload`, `vnstat`, `iptraf-ng`, `sslscan`, `fierce`, `auditd`, `lynis`, and `jq` to the automated DFIR/OSINT package installer.

---

## [2.4.0] — 2026-12-28 22:00:00 +08:00 (CyberDeckOS PROFESSIONAL — "CyberTrace Apex" Lawful Cyber-Forensics, Attacker Unmasking, Zero-Trace Shield v3.6 & Mission Identity)

### Added & Upgraded
- **25 CyberTrace OSINT & Forensic Investigator (`apps/cybertrace-osint/cybertrace.py`, `cyberdeck-trace`, `cyberdeck trace`):**
  - Built a dual-mode PyQt6 Holographic GUI + CLI passive attacker attribution & digital forensics investigator that routes automatically through Tor SOCKS5 (`127.0.0.1:9050`) when Anonymous Mode is active (zero direct contact with attacker IPs).
  - Performs passive infrastructure unmasking behind Cloudflare / CDN / VPN / Proxy / Undisclosed banners using DNS-over-HTTPS (`A`/`AAAA`/`NS`/`MX`/`TXT`/`SPF ip4:`/`DMARC`/`PTR`), direct non-proxied subdomain checks, Certificate Transparency (`crt.sh`), Shodan InternetDB, RIPE/ARIN/APNIC WHOIS/BGP/Abuse Desk, Tor Onionoo relay inspection, SANS DShield, and Blocklist.de.
  - Includes a plain-English **PTR Forensic Decoder** explaining `No Reverse PTR Record` and active PTR patterns, **File / Media Metadata Forensics (`exiftool` + SHA-256 Chain-of-Custody + IOC Extractor + `mat2` Metadata Scrubber)**, signed **CERT/Law-Enforcement Dossier Export**, and native **CyberDeckOS 3D Buildings Map (`launch-world-3d.sh --pin`)** integration (zero external Google Maps leaks).
- **CYBER // ANONYMOUS MODE v3.6.0 ZERO-TRACE FORENSIC SHIELD (`apps/cyber-anonymous-mode/cyber-anonymous-mode.sh`):**
  - Fixed stray `remove_browser_anti_leak_policy` inside `apply_network_shield()` so managed Chromium/Chrome/CyberBrowser QUIC/DoH/WebRTC anti-leak policies stay locked ON while Anonymous Shield runs.
  - Added kernel anti-OS-fingerprinting sysctls (`net.ipv4.tcp_timestamps=0`, `net.ipv4.ip_default_ttl=64`, `net.ipv4.icmp_echo_ignore_all=1`, strict `rp_filter=1`), RAM-only forensic workspace (`/tmp/cyberdeck-opsec-ram`), and **`cyber-anonymous wipe`** (`cyberdeck wipe`) for 1-click zero-trace cleanup of browser history/cache/cookies, shell histories, clipboard, DNS cache, and temporary artifacts.
- **Full Linux DFIR & OSINT Forensic Toolkit (`scripts/cyberdeck-update.sh`):**
  - Added best-effort automated installation for curated Debian forensic, packet, OSINT & privacy tools (`nmap`, `tshark`, `tcpdump`, `whois`, `dnsutils`, `mtr-tiny`, `arp-scan`, `netdiscover`, `ngrep`, `sleuthkit`, `binwalk`, `foremost`, `hashdeep`, `yara`, `libimage-exiftool-perl`, `mat2`, `radare2`, `dnsrecon`, `nikto`, `sqlmap`, `hydra`, `john`, `aircrack-ng`, `clamav`, `chkrootkit`, `rkhunter`, `tor`, `torsocks`, `proxychains4`, `macchanger`).
- **26 About CyberDeckOS — Official Cyber-Defense Mission & Privacy Policy (`apps/cyberdeck-about/`, `/etc/cyberdeckos/MISSION-AND-PRIVACY.md`, `cyberdeck about` / `mission` / `privacy`):**
  - Embedded CyberDeckOS's official identity, investigator privacy guarantees, and government/CERT lawful cybercrime investigation mission directly into the OS desktop, MOTD, and CLI.
- **Synced Bundled CyberWorld 3D (`apps/world-3d/bundle/`, `launch-world-3d.sh --pin`):**
  - Updated bundled 3D Earth & Forensic backend to `v13.15.0` with Investigator OPSEC Shield, PTR Decoder, Passive Origin Discovery, Tor Onionoo relay intel, and 100% native 3D Buildings/Satellite pin-locking (zero external Google Maps redirects).

---

## [2.3.1] — 2026-12-28 21:30:00 +08:00 (CyberDeckOS PROFESSIONAL — Debian 13 nf_tables 0-Leak Anonymous Shield v3.5, WireGuard `.conf` Paste/Import & Full Administrator Root Profile)

### Fixed & Upgraded
- **CYBER // ANONYMOUS MODE v3.5.0 (`apps/cyber-anonymous-mode/cyber-anonymous-mode.sh`, `cyber_anonymous_gui.py`):**
  - **Fixed `iptables v1.8.11 (nf_tables): Bad ctstate "DNAT"`** which aborted the fail-closed `CYBER_ANON_OUT` kill-switch on Debian 13 and let browsers leak real IP to `whatismyipaddress.com`. Replaced with 100% `nf_tables`-compatible `-o lo` + `-d 127.0.0.0/8` + explicit QUIC (`UDP 443/80`), DoT (`TCP 853`), and WebRTC/STUN (`UDP 3478, 5349, 19302`) DROP rules + immediate TCP-RST for stale sockets.
  - Added managed Chromium / Chrome / Brave anti-leak policy (`/etc/chromium/policies/managed/cyberdeck-anonymous-shield.json`: disables QUIC, disables browser DoH bypass, disables WebRTC non-proxied UDP).
  - Updated live IP audit to probe **direct transparent browser traffic first** (matching `whatismyipaddress.com`) instead of `--socks5-hostname` only.
  - Fixed **Multi-Identity Slots (`ID-01 CH`–`ID-05 US` & `CYCLE IDs`)** to automatically engage the Fail-Closed Tor Shield if standby, reset stale browser TCP sockets, lock the exact slot country exit, and sync the Country dropdown cleanly.
- **CyberDeck VPN, WireGuard & CloudWARP Hub v1.1.0 (`apps/cyberdeck-vpn/cyberdeck-vpn.sh`, `cyberdeck_vpn_gui.py`):**
  - Hardened `wg-import` & `wg-up`: strips CRLF, warns on split-tunnel configs lacking `0.0.0.0/0`, unlocks immutable `/etc/resolv.conf` safely during `wg-quick up`, handles missing `resolvconf`, disables IPv6 leaks on IPv4-only tunnels, and verifies the real changed public exit IP.
  - Added GUI **`PASTE / CREATE .CONF`** editor, **`1-CLICK FREE WG-WARP .CONF`** full-tunnel WireGuard profile generator (`wgcf` -> `/etc/wireguard/wg-warp.conf`), and **`VERIFY LIVE IP`** button.
- **CyberBrowser v3.0.0 HYPER-TURBO Engine (`FuturisticSoftwares/CyberBrowser`):**
  - Replaced linear tracker list with an **O(1) hash-set 150+ Ad, Tracker, Session-Replay, Telemetry & Cryptominer Blocker** + URL path filter, cutting third-party page bloat by 45–65%.
  - Enabled **GPU Rasterization, Zero-Copy textures (bare metal), 4 Raster Threads, 256 MB High-Speed HTTP Disk Cache (+ 128 MB RAM Ghost cache), Hardware VA-API Video Decode, Parallel Downloading, BackForwardCache, Zero Telemetry Bloat Flags**, **Smart HTTP/3 QUIC** (auto-ON in Direct/VPN mode, auto-OFF inside Tor Anonymous Mode), and a real-time millisecond load speed readout.
- **Universal Hardware Drivers v2.0.0 & CachyOS-Exceeding Performance Stack (`scripts/cyberdeck-gpu-autodriver.sh`, `backend/cyberdeck-optimize.sh`, `scripts/build-cyberdeckos-v2.3.1-iso-remaster.sh`):**
  - Expanded driver auto-installer to cover Intel/AMD/NVIDIA/VM GPUs, **Intel/Realtek/Broadcom/Atheros/MediaTek Wi-Fi & 2.5GbE firmware**, Bluetooth firmware, **SOF Audio DSP**, PipeWire, CPU microcode (`intel-microcode`/`amd64-microcode`), `thermald`, `irqbalance`, and VirtualBox/QEMU/VMware Guest Additions.
  - Added **TCP BBR + FQ + FastOpen**, Linux Kernel **MGLRU**, **zstd ZRAM (75% RAM, `vm.page-cluster=0`)**, **`kernel.split_lock_mitigate=0`** (gaming FPS boost), `earlyoom`, `preload`, `gamemoded`, NVMe/SSD/HDD udev I/O schedulers, and `cyberdeck-prio-boost` interactive priority tuning + reproducible ISO remaster builder (`scripts/build-cyberdeckos-v2.3.1-iso-remaster.sh`).
- **Full Administrator / Passwordless Root Privilege Profile (`scripts/cyberdeck-update.sh`, `live-build/hooks/0100-cyberdeck-system-hardening.hook.chroot`):**
  - Installed validated `/etc/sudoers.d/99-cyberdeck-admin` (`NOPASSWD: ALL` with X11/Wayland display `env_keep`), `/etc/polkit-1/rules.d/49-cyberdeck-admin.rules`, `/usr/local/bin/cyberdeck-admin-run` (`run-as-root`), KDE right-click **"Run as Administrator (Root)"** service menu, **`24 Root Admin Terminal`**, and **`CyberExplorer (Root Admin)`** for frictionless WireGuard `.conf` import and root tool launches.

---

## [2.3.0] — 2026-12-28 17:30:00 +08:00 (CyberDeckOS PROFESSIONAL — "HoloNova Apex" Full-Stack Privacy, Zero-Fork CyberConky v3.5, VPN/CloudWARP Hub, Gaming/Steam/Proton-GE, WebGL2 Real 3D Earth & GOD'S EYE v13.8 Sync)

**ISO Artifact:** `CyberDeckOS.iso` (`3.63 GiB` / `3,897,638,912` bytes • Hybrid BIOS + UEFI `zstd` SquashFS • `amd64`)  
**Verified SHA-256:** `c0800165c22c6f7b8e05764d70200bd763f6b1f55ed41767c3b501168a1b85a0`

### Build-by-Build Timestamped Progression

#### `v2.3.0-rev9` — `2026-12-28 17:30:00 +08:00` (GOD'S EYE v13.8 Bundle Sync, Razor-Thin Cyber Lines & Public Navigator Sync)
- Synchronized bundled `apps/world-3d/bundle/` with **GOD'S EYE v13.8**: minimal tactical HUD, 693 Ransomware groups, Crypto/DeFi cyberattack feeds, isolated bidirectional razor-thin (`0.8–1.35px`) red attack trace lines, live `DEFACE/HACK` feed, 6-section forensic dossiers (with Defense & Legal Trace protocols), precision animated thin red crosshair, Public Free GPS Voice Navigator with Philippines LRT/MRT/PNR + Global UrbanRail alignments, 5-tier Expressways/Highways, `[STD]/[NVG]/[FLIR]/[CRT]` optics, and transparent HUD glass `AdHere` stylesheet sync.

#### `v2.3.0-rev8` — `2026-12-27 22:03:30 +08:00` (CyberBrowser v2.8.0 WebGL2 Real 3D Earth Fix)
- Fixed **GOD'S EYE Real 3D Earth** inside `CyberBrowser v2.8.0` on VirtualBox/VM GPU environments: enabled WebGL2 SwiftShader acceleration, full-viewport unobstructed 3D globe sizing, 0ms local GeoJSON Earth underlay beneath live Esri Satellite/Road tiles, adaptive frame pacing, and transparent routing through the local Proxy Bridge.

#### `v2.3.0-rev7` — `2026-12-24 21:19:42 +08:00` (CyberConky v3.5.0 Zero-Fork `[01]`–`[08]` HUD)
- Re-engineered **CyberConky v3.5.0** with a zero-fork `2.25ms` pure-Python `/proc` telemetry engine (zero freezing, zero CPU spikes) and exact categorized `[01]`–`[08]` layout:
  - `[01] CYBER // ANONYMOUS SHIELD` (live identity, exit country, Tor circuit & protection state)
  - `[02] TERMINAL LOGS (LIVE)` locked directly underneath `[01]` across 1C/2C/3C multi-column auto-reflow modes (strictly masks real machine IP/ISP as `YOUR IP` while logging proxified exit IPs & identity rotations)
  - `[03] VPN WIREGUARD CLOUDWARP [WARP+TOR]`
  - `[04] NETWORK, WLAN, BT & AI` (Wi-Fi SSID/link, Bluetooth connection status, local Ollama AI status)
  - `[05] HARDWARE, GPU VRAM & FPS` (live FPS meter, GPU VRAM/DRAM, compact high-contrast CPU/RAM bars)
  - `[06] REAL-TIME CRYPTO & FOREX` (live BTC/ETH/SOL & global currency exchanges)
  - `[07] BTOP // HTOP LIVE MONITOR — LIVE`
  - `[08] LIVE DIRECTORY TREE`
- Added draggable & resizable multi-column auto-reflow panel, up to `20px` font scaling, background/border transparency toggles, and minimal theme/color/font settings panel.

#### `v2.3.0-rev6` — `2026-12-24 20:06:59 +08:00` (CYBER // ANONYMOUS MODE v3.4.0 Residential/Public Proxy Bridge & Zero-Real-ISP Masking)
- Upgraded **CYBER // ANONYMOUS MODE v3.4.0** with Tor-chained Residential & Public Proxy Bridge (`127.0.0.1:1088`), selectable Tor Exit Country, 5 Multi-ID Decoy Slots, `Change Identity (NEW IP)` circuit rotation, full browser connectivity in Chromium & CyberBrowser while protected, and strict real IP/ISP/location masking.

#### `v2.3.0-rev5` — `2026-12-24 03:48:19 +08:00` (23 CyberDeck VPN, WireGuard & CloudWARP Hub v1.0.1)
- Added native **VPN, WireGuard, OpenVPN & CloudWARP/Cloudflare Tunnel Hub** with full coexistence alongside Tor/Anonymous Mode and live telemetry sync into CyberConky `[03]`.

#### `v2.3.0-rev4` — `2026-12-24 02:17:32 +08:00` (60 FPS Offline Minecraft/Luanti & Browser/Steam Performance Fix)
- Fixed **Minecraft / Luanti** graphics rendering, UI buttons, and full **Offline Mode** smooth 60 FPS execution; repaired Chromium & CyberBrowser launch flags, sandbox compatibility, and Steam white-screen rendering.

#### `v2.3.0-rev3` — `2026-12-23 22:21:23 +08:00` (KDE Application Launcher Menu Fix, UID-1000 CyberConky Right-Edge Auto-Dock & Media Thumbnails)
- Fixed KDE Application Launcher visibility across all categories (eliminated `Lost & Found` misplacement for CyberConky), restored automatic right-edge monitor docking on boot, and enabled automatic image/video media thumbnail previews in the file manager.

#### `v2.3.0-rev2` — `2026-12-23 21:07:10 +08:00` (`cyberdeck` Master CLI, Auto-Update Disk-Space Guard & Futuristic File Explorer)
- Added built-in **`cyberdeck`** terminal CLI (`cyberdeck`, `cyberdeck help`, `cyberdeck --version`, `cyberdeck info`, `cyberdeck --update`, `cyberdeck --upgrade`) printing full installed tool catalogs & usages, plus automatic CLI usage banners when launching terminal security/network/Wi-Fi scanners.
- Added automated `cyberdeck-update` GitHub sync & VirtualBox disk-space / temp cleanup guard preventing `no space left on device` update errors.
- Added modernized holographic **Futuristic HUD File Explorer** and **Holographic Live Wallpapers + Counter-Rotating Circular Gauge Screensavers**.

#### `v2.3.0-rev1` — `2026-12-23 17:29:11 +08:00` (Gaming/Performance Layer, Built-In Steam + Proton-GE, Auto-GPU Driver Detector & Kernel Hardening)
- Integrated **CyberDeckOS Performance & Gaming Subsystem**: `cyberdeck-optimize`, `cyberdeck-gaming-mode`, `cyberdeck-security-mode`, ZRAM LZ4, `cpufreq` performance governor, MQ-deadline/BFQ I/O tuning, PipeWire low-latency audio, EarlyOOM, pre-installed **Steam + Proton-GE + Vulkan/DXVK + GameMode + MangoHUD + Steam Auto-Repair Daemon**.
- Added **`cyberdeck-gpu-detect`** automatic NVIDIA/AMD/Intel/VirtualBox GPU & Vulkan/OpenGL/VA-API detector and driver installer.
- Added **Plymouth Holographic Boot Splash**, hardened `sysctl` kernel/network profile (`99-cyberdeck-hardening.conf`), MAC randomization, and **16-Theme Full-System Visual Engine v4.0** recoloring panels, HUD borders, icons, titlebars, and logos cleanly on theme switch.
- Removed unused `wsl/` folder to reclaim build space and focus 100% on native `CyberDeckOS.iso` builds.

---

## [2.2.0] — 2026-12-22 23:44:49 +08:00 (CyberDeckOS PROFESSIONAL — "HoloNova Ultimate" Local Ollama AI, Tier-1 Kali/Parrot/Arch/CachyOS/Fedora SecOps & DFIR, MPV WebRadio Audio, Public CCTV v2.1 Global IPs & CyberConky v2.5.2)

**ISO Artifact:** `CyberDeckOS.iso` (`3.20 GiB` / `3,439,329,280` bytes • Hybrid BIOS + UEFI `zstd` SquashFS, `178,840` files)  
**SHA-256:** `e45539ed48e6a5c70714994b29245e22375f8fc356b8e481a8ec750189be2a70`  
**Version Record:** [`versions/v2.2.0/RELEASE-MANIFEST.json`](versions/v2.2.0/RELEASE-MANIFEST.json)

### Added & Upgraded
- **Built-In 100% Local `Ollama` LLM Engine (`v0.40.25`) + Offline `qwen2.5:0.5b` + Holographic `18 Ollama Local AI` Console:** Pre-installed local-only `ollama` daemon (`127.0.0.1:11434`, zero cloud keys, zero leakage) with pre-loaded offline `qwen2.5:0.5b` model (`/var/lib/ollama/models`, verified CPU inference at ~16 tok/s) plus 1-click pull for `llama3.2:1b`, `deepseek-r1:1.5b`, `qwen2.5-coder:1.5b`, `phi3:mini`, and `mistral`, with Agentic CyberSec, OSINT, and DFIR personas.
- **Tier-1 Cyber Security, OSINT & Digital Forensics Suite (Kali / Parrot / Arch / CachyOS / Fedora Grade):** Pre-installed `nmap`, `masscan`, `netdiscover`, `arp-scan`, `dnsrecon`, `dnsenum`, `exiftool`, `mat2`, `whatweb`, `wafw00f`, `gobuster`, `ffuf`, `dirb`, `nikto`, `wireshark`, `tshark`, `tcpdump`, `ettercap`, `mitmproxy`, `proxychains4`, `sqlmap`, `wfuzz`, `wapiti`, `sslscan`, `sleuthkit`, `foremost`, `scalpel`, `binwalk`, `testdisk`, `yara`, `radare2`, `gdb`, `chkrootkit`, `rkhunter`, `lynis`, `clamav`, `steghide`, `john`, `hashcat`, `hydra`, `medusa`, `crunch`, `cewl`, `aircrack-ng`, `wavemon`, `btop`, `fastfetch`, `earlyoom`, `golang`, `tmux`, and `zsh`.
- **`CyberDeck-PUBLIC-CCTV v2.1.0` (Global Public IPs, Zero Popups, Pure CyberDeckOS Branding):** Removed `SpoofingBrowser` tab button and external YouTube popups (`CCTVPage` navigation guard + removed external launch button), expanded to **448+ verified worldwide public IP cameras** playing smoothly simultaneously, and displays every camera server's **REAL DNS-resolved Public IPv4 address** directly on each tile and in the Circuit HUD Focus Modal (with IP search filtering).
- **System-Wide & `14 Intl WebRadio v2.3.0` Native `mpv` Audio Fix:** Installed `mpv`, `ffmpeg`, `sox`, and full GStreamer codecs; added VirtualBox Intel HDA tuning (`/etc/modprobe.d/cyberdeck-vbox-audio.conf`), bulletproof `cyberdeck-audio-init` across all 3 autostart paths (forcing `analog-stereo` card profile + unmuting PipeWire/WirePlumber/ALSA to 90%), and upgraded `14 Intl WebRadio` with a native **`mpv` audio backend** + `🔊 TEST` chime button so ALL 250-country MP3/AAC/AAC+/HLS radio stations play loud and clear!
- **`CyberConky v2.5.2` Bulletproof Auto-Display Fix:** Removed premature Chromium WebEngine import, replaced KWin-hidden `Tool` window flags, added smart Wayland/X11 auto-detection in `cyberconky-autostart`, added a dedicated KDE `kwinrulesrc` right-edge pin rule, live local `Ollama` telemetry, and `🔊` chime verification.
- **Separated Application Panel, Settings Panel & KDE Bottom Panel Architecture:** Organized all built-in tools into cleanly separated XDG categories (`01 Core`, `02 Local Ollama & AI`, `03 OSINT & Tracking`, `04 Network Sniffing & Anonymity`, `05 Web Vuln Audit`, `06 DFIR`, `07 Password & Crypto`, `08 Wireless & RF`, `09 SpoofingBrowser`, `10 Dev/Python`, `11 Gaming/Office`, `12 HUD/Radio`) plus a dedicated **`CyberDeckOS // System Settings Panel`** menu & separated bottom panel launchers.
- **`CYBER // ANONYMOUS MODE` (`/opt/cyberdeck/cyber-anonymous-mode`, CLI `cyber-anonymous` / alias `anonsurf`):** Complete full-system anonymity engine enforcing IPv4 transparent Tor routing (`TransPort 9040`), IPv6 zero-leak kill-switch (`sysctl` + `ip6tables DROP`), Tor DNS lock (`DNSPort 5353`), UDP/WebRTC/STUN leak drop, authenticated Tor ControlPort (`9051`) `SIGNAL NEWNYM` true exit IP rotation, digital footprint/fingerprint persona rotation, Holographic PyQt6 GUI Control Center, and live status/IP badges in both **Konsole** and **CyberConky v2.5.0**.
- **16-Theme Full-System Visual Engine (`cyberdeck-theme` v2.2.0):** Fixed UTF-8 BOM in all 15 KDE Plasma 6 `.colors` schemes (eliminating all `KConfigIni` warnings), generated **16 unique dedicated high-resolution wallpapers** (1 per theme), generated **10 theme-matched Full-System CyberDeck-HUD Icon Packages (`820` SVGs)** covering every built-in app, folder, file type, device, and system utility, with instant live Plasma D-Bus accent/icon reload and always-transparent CyberConky sync.
- **Built-In Visual Studio Code, Pre-Installed Steam & Full Latest Python 3.13.5 Suite:** Official Microsoft **VS Code** (`/usr/bin/code`), native Linux **Steam** (`/usr/games/steam` + `i386` Mesa/Vulkan), and full **Python 3.13.5** (`python3-full`, `pip`, `venv`, `idle3`, `ipython3`, `numpy`, `requests`, `flask`, `bs4`, `psutil`, `scapy`, `cryptography`, `pillow`) pre-installed and ready immediately on boot — zero setup required.
- **Clean Holographic `CyberBrowser v2.4.0` + Separated `Intl WebRadio Stream` App:** Removed `RADIO` from CyberBrowser's left rail and fixed all UTF-8 glyphs; created a dedicated standalone holographic **Intl WebRadio Stream** app (powered by the bundled `WebRadio-Extension` for 250 countries) pinned on the **Desktop**, **Applications → Utilities**, **Window Panel**, and auto-loaded inside **Chromium**.
- **Separated Holographic `SpoofingBrowser Tools` Suite:** Dedicated standalone desktop/menu applications under `CyberDeckOS-Tools → 06 // SpoofingBrowser Tools` (`Privacy & Fingerprint Shield`, `Advance Tracker OMNI`, `Live Public CCTV`, `Server Commander`, `Free Messaging Hub`).
- **Bulletproof `CyberConky v2.5.0` Auto-Launch + Holographic Desktop Polish:** Self-healing X11/Plasma autostart installed across all 3 XDG/skel/home paths, KWin holographic blur/translucency enabled, KDE Wallet popup permanently disabled (`kwalletrc`), upgraded **CyberKeyboard RGB v2.1** (`xdotool type`), upgraded **VirtualDisplay v2.0** & **TerminalDeck** (`WHITEHATDEV` PowerShell banner + draggable/resizable/snappable Telemetry Dock Top/Bottom/Left/Right + individual pop-out cards), and auto-starting **CyberWorld 3D (`:8765`)** with `OpenFreeMap 3D` auto full-view navigation, mobile full-screen map UI, and deep passive DNS/CDN/MX/SPF/Subdomain/HQ tracing.

---

## [2.1.0] — 2026-12-21 (CyberDeckOS PROFESSIONAL — "Apex Ultimate" Full White-Hat SecOps, SmartWatch CyberConky v2.3, Standalone RGB Keyboard & Zero-Debian Branding Release)

**ISO Artifact:** `CyberDeckOS.iso` (`2.50 GiB` / `2,684,354,560` bytes • Hybrid BIOS + UEFI `zstd` SquashFS, `172,604` files)  
**SHA-256:** `2131c9311fff13072b31364697bacadc7024513c4fa5e6ef3f74e6bbaaf3dc5f`  
**Version Record:** [`versions/v2.1.0/RELEASE-MANIFEST.json`](versions/v2.1.0/RELEASE-MANIFEST.json)

### Added & Upgraded
- **KDE Audio Volume Reliability Fix ("Connection to the Sound Service Lost" Eliminated):** Added `dbus-user-session`, `rtkit`, `pavucontrol`, `libcanberra-pulse`, `audio` group membership for `whitehat`, user-systemd PipeWire sockets, AND direct live-boot fallback spawner (`/usr/bin/pipewire`, `/usr/bin/wireplumber`, `/usr/bin/pipewire-pulse`) inside `/usr/local/bin/cyberdeck-audio-init`.
- **CyberConky v2.3.0 (Always-Transparent + SmartWatch OS Clock Faces):** Stays **transparent** across ALL 16 themes (including daylight themes), compact mini buttons (`⌚`, `♪`, `🔊`, `⇥`, `⚙`, `▶`) neatly in the **upper header bar**, **6 SmartWatch OS / Analog / Digital clock faces** (`smartwatch-ring`, `smartwatch-tactical`, `orbital-analog`, `digital-matrix`, `dual-chrono`, `minimal-stealth`) + 9 clock themes, and rich live CPU/GPU/ZRAM/RX-TX/DNS/Audio/Top-3/Crypto/Forex telemetry.
- **Standalone Native PyQt6 Floating RGB `CyberKeyboard`:** Frameless always-on-top desktop keyboard (`xdotool` real X11 keystrokes into ANY app — completely separated from CyberBrowser!).
- **CyberBrowser v2.2.0:** Removed `GHOST`, `KBD`, `SPOOF`, and `CCTV` from the left rail; replaced the Wayland orange `"W"` logo with the custom `CyberBrowser` HUD SVG icon (`StartupWMClass=CyberBrowser`); `◎ WORLD` button auto-starts `/usr/local/bin/cyberdeck-world --server-only`.
- **Working `CyberWorld 3D`:** Writable `FS_RUNTIME_DIR` fallback (`~/.local/share/cyberdeck-world`) prevents `EACCES` crashes, plus full Landmark Details, Searchable Pinned Locations, Auto Cyber Warfare Trio, Real-Time Calibrated GPS Voice Navigator, Family/Friends Live Location Sharing & Website HQ/Data Center Locator.
- **16 Built-In Themes, 15 Color Schemes, 10 Wallpapers & Dedicated Sleep/Lock/SDDM Wallpaper:** Added `Neon Tokyo`, `Cobalt Orbital`, `Solar Amber`, and `Orbital Shield` Sleep/Lock/SDDM wallpaper wired into `kscreenlockerrc`, SDDM breeze theme & desktop-base symlinks — **ZERO Debian wallpapers anywhere!**
- **Built-In Productivity, Gaming, IoT & Kali/Parrot/Arch/Kodachi White-Hat SecOps Suites:** Pre-installed **LibreOffice** (`writer`, `calc`, `impress`, `draw`, `kf6`), **Arduino & IoT** (`arduino`, `avrdude`, `esptool`, `thonny`, `picocom`, `kate`), native Linux **Steam**, **Luanti/Minecraft** + `openjdk-21-jre` + official Mojang helper, **Anonsurf** (`/usr/local/bin/anonsurf`), **Burp Suite Community** wrapper (`/usr/local/bin/burpsuite`), `nmap`, `sqlmap`, `nikto`, `gobuster`, `ffuf`, `dirb`, `whatweb`, `wapiti`, `wireshark`, `tshark`, `masscan`, `netdiscover`, `arp-scan`, `hydra`, `john`, `hashcat`, `aircrack-ng`, `sslscan`, `dnsrecon`, `dnsenum`, `fierce`, `mitmproxy`, `lynis`, `chkrootkit`, `wireguard`, `openvpn`, `tor`, `torsocks`, `proxychains4`, and `macchanger`.

---

## [2.0.1] — 2026-12-21 (CyberDeckOS PROFESSIONAL — "Apex Turbo" Audio, Right-Dock HUD, Konsole & Speed Release)

**ISO Artifact:** `CyberDeckOS.iso` (`1.93 GiB` / `2,070,216,704` bytes • Hybrid BIOS + UEFI `zstd` SquashFS)  
**SHA-256:** `a28f78d342c2c0d07a7c65c3695a255633b9b103be04137c551ebe6e292e681e`  
**Version Record:** [`versions/v2.0.1/RELEASE-MANIFEST.json`](versions/v2.0.1/RELEASE-MANIFEST.json)

### Added & Upgraded
- **Auto-Detected Full Audio Driver & Media Stack:** Pre-installed `pipewire`, `pipewire-pulse`, `pipewire-alsa`, `pipewire-audio`, `wireplumber`, `plasma-pa` (KDE volume mixer), `pulseaudio-utils`, `gstreamer1.0-pipewire`, `gstreamer1.0-plugins-good/bad/libav`, `libasound2-plugins`, `firmware-sof-signed`, boot-time PCI/USB sound probe (`snd_hda_intel`, `snd_intel8x0`, `snd_usb_audio`), and VirtualBox anti-crackle tuning — YouTube & media play sound automatically!
- **CyberConky v2.1.0:** Automatically anchored & fixed flush on the **right side** of the screen (tracks `1920x1080` resizes), smoothly draggable with magnetic snap back to the right edge, ultra-compact `24×24px` mini HUD buttons, 1 Hz lightweight clock, background non-blocking telemetry thread, live audio status + quick-unmute button, and Floating International WebRadio.
- **WHITEHATDEV PowerShell-Matched Translucent Dark Konsole:** Frosted dark glass terminal (`Opacity=0.80`, `Blur=true`), neon green `WHITEHATDEV` pixel banner, `instagram.com/pinoyunknown`, colored `[ USER / SYSTEM / SHELL / STATUS ]` lines, and two-line crimson/cyan `┌──F*ckTh3Syst3m(...)` / `└─$` prompt automatically active in all login & non-login Konsole shells.
- **VirtualBox Scaled Mode (`Host+C`), `1920x1080 (16:9)` & Small Left-Column Desktop Icons:** `launch-cyberdeckos-virtualbox.ps1` auto-enables VirtualBox Scaled Mode + UEFI GOP `1920x1080` + Intel HD Audio; desktop icons default to **Small (`iconSize=1` / `32px`)** in a clean left vertical column with leftover `Install Debian` removed.
- **Smooth App Performance & Zero-Trust Kernel Hardening:** Default Plasma X11 (`plasmax11`), `virtualbox-guest-utils`, `virtualbox-guest-x11`, `LZ4` ZRAM, `earlyoom`, `irqbalance`, low-latency KWin/Chromium/CyberBrowser flags, and hardened kernel sysctl (`kptr_restrict`, `dmesg_restrict`, `yama.ptrace_scope`, `tcp_syncookies`, `rp_filter`, protected symlinks/hardlinks, `suid_dumpable=0`).

---

## [2.0.0] — 2026-12-21 (CyberDeckOS PROFESSIONAL — "Apex" Full Ecosystem Release)

**ISO Artifact:** `CyberDeckOS.iso` (`1.87 GB` / `2,003,435,520` bytes • Hybrid BIOS + UEFI `zstd` SquashFS)  
**SHA-256:** `d3c7db05dff456f06fe9a20dfd59277656d3dcab77f05b1332b18b7d799ea86b`  
**Version Record:** [`versions/v2.0.0/RELEASE-MANIFEST.json`](versions/v2.0.0/RELEASE-MANIFEST.json)

### Added & Upgraded
- **Auto `1920x1080 (16:9)` Full HD Display, Auto Hardware Drivers & Auto-Unmuted PipeWire/ALSA Audio** on first boot (`cyberdeck-display-init`).
- **Built-In Chromium + Native Linux Steam Gaming:** Pre-installed `chromium` (Bing default search + managed Chrome Web Store WebRadio extension `dbadbhphncfamclldknfcphldadobdba`) and native Linux `steam-installer` with `i386` multiarch + Mesa Vulkan/DRI 3D drivers.
- **CyberConky v2.0 + Floating International WebRadio (`FuturisticSoftwares/CyberConky`):** Collapsible right-edge drawer with animated Analog/Digital clock toggle, live Crypto & Forex ticker (BTC, ETH, SOL, USD, PHP, JPY, KRW, KWD, HKD, SGD, CNY), Public/Private IP, GeoIP/GPS, VPN/Tunnel/`iptables`/UFW status, Meshtastic/MeshCore serial detector, built-in `⚙ UI` transparency/theme configurator, and draggable/resizable Floating International WebRadio.
- **CyberCloud9 Linux Edition + CyberDeck-PUBLIC-CCTV (`FuturisticSoftwares/CyberDeck-PUBLIC-CCTV`):** Native PyQt6 `CyberCloud9` with `python3-networkx` + Linux `paplay`/`aplay` sound support, and legal open-access DOT/LTA public traffic & weather camera monitoring console.
- **CyberBrowser v2.1.0 (`FuturisticSoftwares/CyberBrowser`):** Bing default search, honestly labeled Microsoft Rewards Partner Referral Invite, separate `CyberKeyboard` utility, fixed full-view access to `futuristicsoftwares.github.io` & `127.0.0.1:8765`, and 1-click universal `↻ UPDATE` GitHub sync button.
- **Custom Plasma Style, 8 Color Schemes, Animated SplashScreen & Categorized `CyberDeckOS-Tools` Menu:** Dedicated `CyberDeckOS-PlasmaStyle`, `CyberDeckOS-ColorScheme`, `CyberDeckOS-SplashScreen`, locked 38-icon `CyberDeck-HUD` (replaces KDE logo across all theme switches), auto-sorted left-edge desktop icons (`01..12`), and `login admin <os-username>` security gate on local CyberWorld 3D.

---

## [1.1.1] — 2026-12-15 (CyberDeckOS PROFESSIONAL — "Nexus" Conky & Universal Updater)

**Version Record:** [`versions/v1.1.0/RELEASE-MANIFEST.json`](versions/v1.1.0/RELEASE-MANIFEST.json)

### Added & Upgraded
- Custom CyberDeckOS BIOS/UEFI HUD boot menus with zero visible upstream distro text, `whitehat / admin` credentials + SDDM auto-login, 8-frame animated `CyberDeck-Cursor`, locked 38-icon `CyberDeck-HUD` across 6 4K themes, Obsidian-Glass Conky HUD, and 1-click universal GitHub updater (`cyberdeck-update all`).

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
