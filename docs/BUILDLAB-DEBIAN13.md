# Building `CyberDeckOS-v1.0.0-amd64.iso` in a Debian 13 VirtualBox BuildLab VM

Because a genuine bootable Debian 13 (`trixie`) KDE Plasma `.iso` requires Linux `debootstrap`, `live-build`, `squashfs-tools`, and `xorriso`, builds run cleanly inside a dedicated **Debian 13 VirtualBox BuildLab VM**.

---

## 1. Prerequisites on Your Windows Host
- **Oracle VirtualBox 7.x** (Verified installed: `7.2.4r170995`)
- **Free Disk Space:** At least **45 GB free** on the drive hosting the BuildLab VM (e.g., free ~20 GB on `D:` or attach an external SSD — avoid `C:` if low on space).
- **Official Debian 13 (`trixie`) `amd64` netinst ISO** from <https://www.debian.org/CD/netinst/>

## 2. Create the Debian 13 BuildLab VM
Option A — Run the included helper script from PowerShell:
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\setup-buildlab-vm.ps1 `
  -DebianIsoPath "D:\ISOs\debian-13-amd64-netinst.iso" `
  -VmFolder "D:\VirtualBoxVMs"
```
Option B — Create manually in VirtualBox:
- **Type:** Linux -> Debian (64-bit)
- **Memory:** `4096 MB` (or `6144 MB` if available) • **CPUs:** `4`
- **Virtual Disk:** `45 GB` dynamically allocated VDI
- **Shared Folder:** Map `C:\Project-PinoyUnknown\FuturisticSoftwares.github.io\CyberDeckOS` as `CyberDeckOS` (Auto-mount)
- Install minimal **Debian 13 (`trixie`)** (SSH server + standard system utilities; no desktop needed in the BuildLab VM!).

## 3. Install `live-build` Toolchain Inside the Debian 13 BuildLab VM
```bash
sudo apt update
sudo apt install -y \
  live-build debootstrap squashfs-tools xorriso \
  grub-efi-amd64-bin grub-pc-bin isolinux syslinux-common mtools git
```

## 4. Copy Repo to Local Linux Filesystem & Build the ISO
> Always build on a native Linux filesystem (`~/cyberdeck-build`) rather than directly inside a VirtualBox shared folder (which does not support Linux symlinks/permissions needed by `debootstrap`).

```bash
mkdir -p ~/cyberdeck-build
cp -a /media/sf_CyberDeckOS/. ~/cyberdeck-build/
# Or clone directly from GitHub:
# git clone https://github.com/FuturisticSoftwares/CyberDeckOS.git ~/cyberdeck-build

cd ~/cyberdeck-build/live-build
chmod +x build-cyberdeckos-iso.sh hooks/*.hook.chroot

# Choose ONE build profile:
#   --profile core       (Lightweight 4GB RAM KDE + Dev + CyberBrowser)
#   --profile full       (OSINT + Networking + VPN + Dev/IoT + Local AI — Recommended)
#   --profile pro-studio (Full + Steam/Proton/Wine Gaming + Kdenlive/OBS Video Editing)
sudo ./build-cyberdeckos-iso.sh --profile full --version 1.0.0
```

## 5. Retrieve Your Bootable ISO & Checksum
When the build completes:
```bash
ls -lh ~/cyberdeck-build/live-build/out/
cat ~/cyberdeck-build/live-build/out/CyberDeckOS-v1.0.0-full-amd64.iso.sha256
```
Copy `CyberDeckOS-v1.0.0-full-amd64.iso` and `.sha256` back to your host drive (`cp ~/cyberdeck-build/live-build/out/CyberDeckOS-*.iso* /media/sf_CyberDeckOS/live-build/out/` — automatically ignored by `.gitignore`!), then follow [`INSTALL-VIRTUALBOX.md`](INSTALL-VIRTUALBOX.md)!

## 6. Publish Official Release on GitHub (NEVER Commit Raw `.iso` to Git!)
1. Record the generated SHA-256 hash inside `versions/v1.0.0/RELEASE-MANIFEST.json`.
2. Commit and push the manifest + changelog updates to `https://github.com/FuturisticSoftwares/CyberDeckOS`.
3. Create GitHub Release tag `v1.0.0` and attach `CyberDeckOS-v1.0.0-full-amd64.iso` + `CyberDeckOS-v1.0.0-full-amd64.iso.sha256` directly to the Release assets.
