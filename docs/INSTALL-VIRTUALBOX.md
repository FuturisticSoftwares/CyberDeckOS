# CyberDeckOS PROFESSIONAL v2.0.1 ("Apex Turbo") — Complete Oracle VirtualBox Setup & Run Guide

This is the verified, step-by-step guide to boot, log into, test, and install **`CyberDeckOS.iso` v2.0.1** inside **Oracle VirtualBox 7.x+**.

- **Current ISO File (v2.0.1 — Latest):** `C:\Project-PinoyUnknown\FuturisticSoftwares.github.io\CyberDeckOS\CyberDeckOS.iso` (`1.93 GiB`, SHA-256: `a28f78d342c2c0d07a7c65c3695a255633b9b103be04137c551ebe6e292e681e`)
- **Preserved Archive (v1.0.0):** `C:\Project-PinoyUnknown\FuturisticSoftwares.github.io\CyberDeckOS\versions\v1.0.0\CyberDeckOS-v1.0.0.iso`
- **Checksum File:** `C:\Project-PinoyUnknown\FuturisticSoftwares.github.io\CyberDeckOS\CyberDeckOS.iso.sha256`
- **Auto VirtualBox Scaled Mode & 1080p:** `launch-cyberdeckos-virtualbox.ps1` automatically launches VirtualBox in **Scaled Mode (`Host+C`)** with native **`1920x1080 (16:9)` Full HD** UEFI GOP + KScreen/xrandr Display Configuration, **Small** left-column desktop icons, auto-right-docked draggable **CyberConky v2.1**, **WHITEHATDEV** translucent dark Konsole, and automatic **Intel HD Audio / PipeWire** YouTube & media sound!
- **Desktop Auto-Login:** Enabled automatically on live boot (boots straight into Plasma X11 with `CyberDeckOS-SplashScreen`!)
- **Default Admin / Operator Credentials (if locked or signed out):**
  - **Username:** `whitehat`
  - **Password:** `admin`
  - **`sudo` / `root`:** Passwordless `sudo` for `whitehat` (`root` password: `admin`)

---

## Step 1 — Power Off Any Previous VirtualBox Instance First

If you previously booted an older ISO build in VirtualBox:
1. Close the VirtualBox VM window → choose **Power off the machine**.
2. Make sure the VM's optical drive points to the latest `C:\Project-PinoyUnknown\FuturisticSoftwares.github.io\CyberDeckOS\CyberDeckOS.iso`.

---

## Step 2 — Create & Configure the VirtualBox VM

### Option A — 1-Click Automated VirtualBox Provisioner (Fastest)
Run this in PowerShell:
```powershell
powershell -ExecutionPolicy Bypass -File C:\Project-PinoyUnknown\FuturisticSoftwares.github.io\CyberDeckOS\scripts\launch-cyberdeckos-virtualbox.ps1
```

### Option B — Manual VirtualBox GUI Setup (Exact Recommended Settings)
1. Open **Oracle VirtualBox** → click **New**.
2. **Virtual Machine Name & OS:**
   - **Name:** `CyberDeckOS-v2.0.0`
   - **ISO Image:** Select `C:\Project-PinoyUnknown\FuturisticSoftwares.github.io\CyberDeckOS\CyberDeckOS.iso`
   - **Type:** `Linux`
   - **Version:** `Linux 2.6 / 3.x / 4.x / 5.x / 6.x (64-bit)` (or `Debian (64-bit)`)
   - **IMPORTANT:** Check **"Skip Unattended Installation"** (live ISOs must NOT use VirtualBox's unattended installer!).
3. **Hardware:**
   - **Base Memory:** `4096 MB` (minimum `4096 MB`; `6144 MB`–`8192 MB` recommended for Chromium + Steam + Local LLM)
   - **Processors:** `2 CPUs` (or `4 CPUs` if your host has 8+ threads)
   - **Enable EFI (special OSes only):** Checked (Custom CyberDeckOS UEFI GRUB HUD) — *BIOS Legacy also boots cleanly with the Custom CyberDeckOS BIOS HUD because `CyberDeckOS.iso` is hybrid BIOS + UEFI.*
4. **Hard Disk:**
   - **Create a Virtual Hard Disk Now:** `32 GB` (VDI, Dynamically Allocated) — needed only if you install permanently via Calamares or install Steam games.
5. **Display & Audio Settings (Do NOT Skip!):**
   - Select the VM → **Settings → Display → Screen**:
     - **Video Memory:** `128 MB`
     - **Graphics Controller:** `VMSVGA`
     - **Enable 3D Acceleration:** Checked (recommended for `WORLD 3D` WebGL & Steam Vulkan; if your host GPU driver flickers on VirtualBox, uncheck 3D Acceleration and KDE Plasma will use smooth software rendering).
   - **Settings → Audio:** Enable Audio Output (`Intel HD Audio` or `ICH AC97`) — CyberDeckOS auto-unmutes PipeWire/ALSA at 85% volume on boot.
6. **Network Settings:**
   - **Settings → Network → Adapter 1:** `Attached to: NAT` (gives CyberBrowser, Chromium, Steam, CyberConky FX/Crypto, CyberDeck-PUBLIC-CCTV, WORLD 3D, and OSINT tools internet access right away).

---

## Step 3 — Boot & Log In to CyberDeckOS Desktop

1. Click **Start** in Oracle VirtualBox.
2. At the custom **CyberDeckOS PROFESSIONAL** BIOS/UEFI HUD boot menu, select **`CyberDeckOS PROFESSIONAL — Fast Live Mode (1920x1080)`** and press **Enter** (or wait 5 seconds).
3. Watch the custom **CyberDeckOS Animated QML SplashScreen** while ZRAM compression, hardware drivers, `1920x1080` Full HD display, and PipeWire audio initialize automatically.
4. **SDDM Auto-Login** signs you straight into the **`whitehat`** desktop!
   - If SDDM or the KDE lock screen ever asks for credentials, enter:
     - **Username:** `whitehat`
     - **Password:** `admin`

---

## Step 4 — Using CyberDeckOS v2.0.0 Built-In Apps & Tools

Your desktop icons (`01`–`12`) are neatly auto-sorted on the left edge with the locked **CyberDeck-HUD** icon theme (which replaces the KDE logo and persists across theme switches), and your Application Launcher includes a dedicated **`CyberDeckOS-Tools`** categorized menu (`Browsers & Web`, `OSINT & Cyber Defense`, `Desktop & HUD`, `System & Gaming`):

| Desktop Icon / App | Terminal Command | What It Launches |
| --- | --- | --- |
| **01. CyberBrowser v2.1** | `cyberbrowser` | Custom PyQt6 WebEngine browser (Bing default search, honestly labeled Microsoft Rewards Partner Invite, Ghost Mode, Tracker Shield, SHOW-INFO, WebRadio, Local AI, & 1-click **`↻ UPDATE`** GitHub sync). |
| **02. Chromium Browser** | `chromium` | Built-in Chromium browser preconfigured with Bing default search & the managed **WebRadio** Chrome Web Store extension (`dbadbhphncfamclldknfcphldadobdba`). |
| **03. CyberWorld 3D OSINT** | `cyberdeck-world` | Launches local `127.0.0.1:8765` engine + **WORLD 3D Earth** & 322 Orbital Satellites. *Security Gate:* Inside CyberDeckOS, open TerminalDeck (`Ctrl+K`) and run `login admin <your-os-username>` (e.g., `login admin whitehat`) to unlock WORLD 3D (`login admin pinoyunknown` on the public website). |
| **04. TerminalDeck** | `konsole --profile CyberDeckOS` | Opens the **`WHITEHATDEV`** pixel-block HUD terminal (`instagram.com/pinoyunknown`) with Python, Node/NPM, Go, Git, Nmap, Tshark, Nikto, Gobuster, FFUF, WhatWeb, Sherlock, Lynis, WireGuard, OpenVPN & Tor ready. |
| **05. CyberCloud9** | `cybercloud9` | FuturisticSoftwares native Linux PyQt6 tactical cybersecurity/network utility suite with Linux audio (`paplay`/`aplay`) support. |
| **06. Public CCTV Monitor** | `cyberdeck-public-cctv` | Legal, ToS-compliant open-access municipal DOT & LTA live public traffic/weather camera monitoring console. |
| **07. Virtual Screen Display** | `cyberdeck-virtualdisplay` | Standalone interactive FS-OS Virtual Screen Display with custom wallpaper/video loop support & Conky HUD. |
| **08. CyberKeyboard RGB** | `cyberkeyboard` | Separate detachable Mechanical Gaming RGB Floating Touch Keyboard utility (`CyberKeyboard-FloatingUI`). |
| **09. Steam Gaming** | `steam` | Native Linux Steam client with `i386` multiarch + Mesa Vulkan/DRI 3D drivers ready for Linux & Proton gaming. |
| **10. CyberDeck Themes** | `cyberdeck-theme` | Switches across 8 Color Schemes & 6+ 4K Wallpapers while keeping your **CyberDeck-HUD** icons locked! |
| **11. Update CyberDeckOS** | `cyberdeck-update` | 1-click universal updater pulling latest updates from all `FuturisticSoftwares` GitHub repositories + system packages. |
| **12. Install CyberDeckOS** | `pkexec calamares` | Permanently installs CyberDeckOS onto your VirtualBox VDI or physical PC disk. |

### Right-Side Collapsible HUD Drawers (Auto-Started on Desktop)
- **CyberConky v2.0 (`cyberconky`):** Collapsible right-edge tactical telemetry drawer with **Analog / Digital** animated clock toggle, live **Crypto & Forex** ticker (`BTC`, `ETH`, `SOL`, `USD`, `PHP`, `JPY`, `KRW`, `KWD`, `HKD`, `SGD`, `CNY`), Public/Private IP, GeoIP/GPS status, VPN/Tunnel/`iptables`/UFW status, Meshtastic/MeshCore serial detector, and a built-in **`⚙ UI`** customizer (Transparent Glass, No Background, Theme Matched, Opacity).
- **Floating International WebRadio (`cyberconky-webradio`):** Collapsible right-edge draggable/resizable global live FM/internet radio tuner drawer.

---

## Step 5 — Permanent Installation on VirtualBox VDI (Optional)

1. Double-click **Install CyberDeckOS** on the desktop.
2. Pick Language, Timezone, and Keyboard layout.
3. Choose **Erase disk** on the VirtualBox VDI (optional LUKS full-disk encryption supported).
4. Set your custom operator username & strong password (this username also becomes your `login admin <username>` unlock key for local **CyberWorld 3D**!).
5. Click **Install** → when finished, **Power Off** the VM, remove `CyberDeckOS.iso` in **Settings → Storage → Optical Drive → Remove Disk**, and start the VM from the VDI!

---

## Troubleshooting Quick Fixes

- **Screen freezes or flickers after login:** Power off the VM → **Settings → Display** → ensure **VMSVGA** + **128 MB Video Memory**, and toggle **Enable 3D Acceleration** OFF if your Windows GPU driver conflicts with VirtualBox 3D.
- **Need a direct shell inside VirtualBox:** Press `Right-Ctrl + F2` (or VirtualBox menu **Input → Keyboard → Insert Ctrl+Alt+F2**), sign in as `whitehat` / `admin`, and run `sudo systemctl restart sddm` or `cyberdeck-display-init`.
- **Re-apply 1920×1080 Resolution Anytime:** Run `cyberdeck-display-init` in TerminalDeck or open KDE **System Settings → Display & Monitor**.
