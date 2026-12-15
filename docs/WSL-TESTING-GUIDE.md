# CyberDeckOS v1.0.0 — WSL2 Testing & ISO Inspection Guide

This guide explains how **`\\wsl.localhost\CyberDeckOS`** works, how to test **`CyberDeckOS.iso`** using WSL2, and when to use **WSL2** vs **Oracle VirtualBox**.

---

## 1. How WSL Works vs. Booting `CyberDeckOS.iso`

| Capability | WSL2 (`\\wsl.localhost\CyberDeckOS`) | Oracle VirtualBox (`CyberDeckOS.iso`) |
| --- | --- | --- |
| **Linux Kernel** | Uses Microsoft's lightweight WSL2 Linux kernel | Boots CyberDeckOS's real Debian 13 `linux-image-6.12` kernel |
| **Desktop / Login** | CLI + individual Linux GUI apps via WSLg | Full **KDE Plasma 6** desktop, SDDM login, 4K wallpapers, Conky HUD |
| **ISO Boot Test** | Can inspect ISO & import `filesystem.squashfs` directly as a WSL2 distro! | Tests real BIOS/UEFI GRUB bootloader, Live session & Calamares Installer |
| **File Explorer Path** | `\\wsl.localhost\CyberDeckOS` | Shared Folders or SFTP inside VM |
| **Storage Location** | Unified inside `C:\Project-PinoyUnknown\FuturisticSoftwares.github.io\CyberDeckOS\wsl\ext4.vhdx` | Virtual disk `.vdi` in VirtualBox |

---

## 2. Quick-Start Commands for `\\wsl.localhost\CyberDeckOS`

Open **PowerShell** or **Windows Terminal**:

```powershell
# 1. Verify the CyberDeckOS WSL2 distro is registered and running WSL 2
wsl --list -v

# 2. Launch CyberDeckOS shell (displays the WHITEHATDEV HUD banner!)
wsl -d CyberDeckOS

# 3. Open the CyberDeckOS Linux filesystem directly in Windows Explorer
explorer.exe \\wsl.localhost\CyberDeckOS\root
```

Inside `wsl -d CyberDeckOS`, you can access the unified Windows project directory at:
```bash
cd /mnt/c/Project-PinoyUnknown/FuturisticSoftwares.github.io/CyberDeckOS
ls -la
```

---

## 3. How to Test `CyberDeckOS.iso` Directly Inside WSL2

WSL2 cannot boot raw BIOS/UEFI bootloaders directly, **but** you CAN inspect, verify, AND convert the compiled `CyberDeckOS.iso`'s live SquashFS root filesystem into an instantly runnable WSL2 container!

### A. Verify ISO Integrity & BIOS/UEFI Boot Records in WSL
```powershell
wsl -d CyberDeckOS -u root -- bash -c "cd /mnt/c/Project-PinoyUnknown/FuturisticSoftwares.github.io/CyberDeckOS && sha256sum -c CyberDeckOS.iso.sha256"

wsl -d CyberDeckOS -u root -- xorriso -indev /mnt/c/Project-PinoyUnknown/FuturisticSoftwares.github.io/CyberDeckOS/CyberDeckOS.iso -report_el_torito plain
```

### B. Import & Boot `CyberDeckOS.iso`'s Live Filesystem Inside WSL2 (Test Every Tool in Seconds!)
This extracts `live/filesystem.squashfs` from `CyberDeckOS.iso` and imports it as a live WSL2 test instance (`CyberDeckOS-Live`):

```powershell
# Step 1: Extract live/filesystem.squashfs from CyberDeckOS.iso into a rootfs tarball inside WSL
wsl -d CyberDeckOS -u root -- bash -c "
  set -e
  mkdir -p /tmp/iso-extract /tmp/squash-root
  xorriso -osirrox on -indev /mnt/c/Project-PinoyUnknown/FuturisticSoftwares.github.io/CyberDeckOS/CyberDeckOS.iso -extract /live/filesystem.squashfs /tmp/iso-extract/filesystem.squashfs
  unsquashfs -f -d /tmp/squash-root /tmp/iso-extract/filesystem.squashfs
  tar -C /tmp/squash-root -cf /mnt/c/Project-PinoyUnknown/FuturisticSoftwares.github.io/CyberDeckOS/wsl/cyberdeckos-live-rootfs.tar .
  rm -rf /tmp/iso-extract /tmp/squash-root
  echo '[OK] Live rootfs tarball ready!'
"

# Step 2: Import that exact ISO rootfs as a runnable WSL2 instance
New-Item -ItemType Directory -Force -Path 'C:\Project-PinoyUnknown\FuturisticSoftwares.github.io\CyberDeckOS\wsl\live-test' | Out-Null
wsl --import CyberDeckOS-Live `
  C:\Project-PinoyUnknown\FuturisticSoftwares.github.io\CyberDeckOS\wsl\live-test `
  C:\Project-PinoyUnknown\FuturisticSoftwares.github.io\CyberDeckOS\wsl\cyberdeckos-live-rootfs.tar `
  --version 2
Remove-Item -Force C:\Project-PinoyUnknown\FuturisticSoftwares.github.io\CyberDeckOS\wsl\cyberdeckos-live-rootfs.tar

# Step 3: Launch and test your compiled CyberDeckOS.iso tools right in WSL!
wsl -d CyberDeckOS-Live
```

### C. Commands to Run Inside `CyberDeckOS-Live` (WSL2 Test Session)
```bash
# 1. Verify OS release & WHITEHATDEV banner
cat /etc/cyberdeckos-release
source /etc/profile.d/cyberdeck-banner.sh

# 2. Verify Python, Node.js, Go, Git & OSINT tools
python3 --version && node -v && go version && git --version
nmap --version && ffuf -V && whatweb --version && lynis --version

# 3. Launch standalone CyberBrowser v1.0.0 (on Windows 11 WSLg or X-Server)
cyberbrowser --version
cyberbrowser &

# 4. Launch bundled WORLD 3D Earth & TerminalDeck loopback server
cyberdeck-world &

# 5. Test Local-First Agentic AI CLI
cyberdeck-ai --help
```

### D. Remove the Temporary WSL Live-Test Instance When Done
```powershell
wsl --unregister CyberDeckOS-Live
Remove-Item -Recurse -Force C:\Project-PinoyUnknown\FuturisticSoftwares.github.io\CyberDeckOS\wsl\live-test
```

---

## 4. Rebuilding `CyberDeckOS.iso` Anytime From `\\wsl.localhost\CyberDeckOS`

```powershell
wsl -d CyberDeckOS -u root -- bash /mnt/c/Project-PinoyUnknown/FuturisticSoftwares.github.io/CyberDeckOS/scripts/wsl-preflight.sh
wsl -d CyberDeckOS -u root -- /root/cyberdeck-build/live-build/build-cyberdeckos-iso.sh --profile full --version 1.0.0
```
