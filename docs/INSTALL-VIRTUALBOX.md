# CyberDeckOS PROFESSIONAL v1.1.0 — Complete Oracle VirtualBox Setup & Run Guide

This is the verified, step-by-step guide to boot, log into, test, and install **`CyberDeckOS.iso` v1.1.0** inside **Oracle VirtualBox 7.x+**.

- **Current ISO File (v1.1.0):** `C:\Project-PinoyUnknown\FuturisticSoftwares.github.io\CyberDeckOS\CyberDeckOS.iso`
- **Preserved Archive (v1.0.0):** `C:\Project-PinoyUnknown\FuturisticSoftwares.github.io\CyberDeckOS\versions\v1.0.0\CyberDeckOS-v1.0.0.iso`
- **Checksum File:** `C:\Project-PinoyUnknown\FuturisticSoftwares.github.io\CyberDeckOS\CyberDeckOS.iso.sha256`
- **Desktop Auto-Login:** Enabled automatically on live boot (boots straight into KDE Plasma 6!)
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
   - **Name:** `CyberDeckOS-v1.0.0`
   - **ISO Image:** Select `C:\Project-PinoyUnknown\FuturisticSoftwares.github.io\CyberDeckOS\CyberDeckOS.iso`
   - **Type:** `Linux`
   - **Version:** `Debian (64-bit)`
   - **IMPORTANT:** Check **"Skip Unattended Installation"** (live ISOs must NOT use VirtualBox's unattended installer!).
3. **Hardware:**
   - **Base Memory:** `4096 MB` (minimum `4096 MB`; `6144 MB` recommended if your PC has 12+ GB RAM)
   - **Processors:** `2 CPUs`
   - **Enable EFI (special OSes only):** Checked (UEFI GRUB) — *BIOS Legacy also boots cleanly because `CyberDeckOS.iso` is hybrid BIOS + UEFI.*
4. **Hard Disk:**
   - **Create a Virtual Hard Disk Now:** `25 GB` (VDI, Dynamically Allocated) — needed only if you install permanently via Calamares.
5. **Display Settings (Do NOT Skip!):**
   - Select the VM → **Settings → Display → Screen**:
     - **Video Memory:** `128 MB`
     - **Graphics Controller:** `VMSVGA`
     - **Enable 3D Acceleration:** Checked (recommended for `WORLD 3D` WebGL; if your host GPU driver flickers on VirtualBox, uncheck 3D Acceleration and KDE Plasma will use smooth software rendering).
6. **Network Settings:**
   - **Settings → Network → Adapter 1:** `Attached to: NAT` (gives CyberBrowser, WORLD 3D, apt, and OSINT tools internet access right away).

---

## Step 3 — Boot & Log In to CyberDeckOS Desktop

1. Click **Start** in Oracle VirtualBox.
2. At the **CyberDeckOS / Debian Live** boot menu, highlight **`Live system (amd64)`** and press **Enter** (or wait 5 seconds).
3. Wait ~15–30 seconds while Debian 13 boots with ZRAM 4 GB optimization and SDDM loads KDE Plasma 6.
4. **SDDM Auto-Login** signs you straight into the **`whitehat`** desktop!
   - If SDDM or the KDE lock screen ever asks for credentials, enter:
     - **Username:** `whitehat`
     - **Password:** `cyberdeck`

---

## Step 4 — Using CyberDeckOS v1.0.0 Apps Inside VirtualBox

Once the KDE Plasma 6 desktop loads with the **4K Cryo Earth Wallpaper**, **CyberDeck-HUD** icons, and right-side **Conky HUD**, double-click any desktop icon (or run its command in **TerminalDeck**):

| Desktop Icon | Terminal Command | What It Launches |
| --- | --- | --- |
| **WORLD 3D OSINT** | `cyberdeck-world` | Starts the bundled local `127.0.0.1:8765` engine and opens the full **WORLD 3D Earth**, 322 Orbital Satellites, Cyber Threat Map & **TerminalDeck** inside CyberBrowser! |
| **CyberBrowser v1.0.0** | `cyberbrowser` | Standalone custom PyQt6 WebEngine browser with HUD tabs, Ghost Mode, Tracker Shield, UA Cloak & Passive DNS/TLS/HTTP OSINT Inspector. |
| **TerminalDeck** | `konsole --profile CyberDeckOS` | Opens the **`WHITEHATDEV`** pixel-block HUD terminal (`instagram.com/pinoyunknown`) with Python, Node/NPM, Go, Git, Nmap, Tshark, Nikto, Gobuster, FFUF, WhatWeb, Sherlock, Lynis, WireGuard, OpenVPN & Tor ready. |
| **CyberDeck Themes** | `cyberdeck-theme` | Switches between 4 themes + 4K wallpapers: `cryo-cyan`, `emerald-matrix`, `ultraviolet`, `titanium-light`. |
| **CyberDeck AI** | `cyberdeck-ai` | Local-first agentic AI console (connects to Ollama on `127.0.0.1:11434`). |
| **Install CyberDeckOS** | `pkexec calamares` | Installs CyberDeckOS permanently onto your VirtualBox 25 GB VDI disk. |

---

## Step 5 — Permanent Installation on VirtualBox VDI (Optional)

1. Double-click **Install CyberDeckOS** on the desktop.
2. Pick Language, Timezone, and Keyboard layout.
3. Choose **Erase disk** on the 25 GB VirtualBox VDI (you may enable LUKS full-disk encryption).
4. Set your custom operator username & strong password.
5. Click **Install** → when finished, **Power Off** the VM, remove `CyberDeckOS.iso` in **Settings → Storage → Optical Drive → Remove Disk**, and start the VM from the VDI!

---

## Troubleshooting Quick Fixes

- **Screen freezes or flickers after login:** Power off the VM → **Settings → Display** → ensure **VMSVGA** + **128 MB Video Memory**, and toggle **Enable 3D Acceleration** OFF if your Windows GPU driver conflicts with VirtualBox 3D.
- **Need a direct shell inside VirtualBox:** Press `Right-Ctrl + F2` (or VirtualBox menu **Input → Keyboard → Insert Ctrl+Alt+F2**), sign in as `whitehat` / `cyberdeck`, and run `sudo systemctl restart sddm` or `startx`.
- **Change Display Resolution:** Open KDE **System Settings → Display & Monitor**, or drag/resize the VirtualBox window (`View → Auto-resize Guest Display`).
