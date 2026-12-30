# CyberDeckOS v3.2.0 — Automated Debian `live-build` ISO Build System

Fully reproducible, one-command automated ISO pipeline for **CyberDeckOS v3.4.0 (WhiteHatDev | FuturisticSoftwares)**. Every ISO built with this directory boots already optimized for cybersecurity, digital forensics, threat intelligence, gaming, and KDE Plasma 6 — while preserving 100% of CyberDeckOS visuals, animations, and tactical design.

## Directory Layout

- [`Makefile`](./Makefile) — One-command build orchestration (`make deps`, `make config`, `make sync`, `make build`, `make remaster`, `make clean`).
- [`config/hooks/live/9000-cyberdeckos-optimize.hook.chroot`](./config/hooks/live/9000-cyberdeckos-optimize.hook.chroot) — Executed automatically inside chroot during `lb build` to bake `vm.swappiness=10`, `vm.vfs_cache_pressure=50`, `BFQ`/`none` I/O schedulers, `zstd` ZRAM, `TCP BBR+FQ`, `AppArmor`, `GameMode`, `i386` multiarch, KWin `EGL` + `GLPreferBufferSwap=a` + `LatencyControl=false`, Baloo OFF, unneeded service trimming, and the 8-HUD Plymouth `initramfs`.
- [`config/package-lists/cyberdeckos.list.chroot`](./config/package-lists/cyberdeckos.list.chroot) — Curated Debian 13 (`trixie`) package manifest (KDE Plasma 6, `nmap`, `wireshark`, `sleuthkit`, `yara`, `hashcat`, `john`, `nikto`, `wireguard-tools`, `tor`, `proxychains4`, `zram-tools`, `apparmor-utils`, `gamemode`, `htop`, `iotop`, `sysstat`, universal media codecs).
- `config/includes.chroot/` — Populated automatically by `make sync` with all CyberDeckOS apps, wallpapers, 8-HUD Plymouth theme, SDDM theme, official icons, `cyberdeckos-optimize.sh`, and `cyberdeckos-ultra-optimize.sh`.

## Quick Start (Debian / Ubuntu / WSL2 Linux Host)

```bash
cd CyberDeckOS/live-build
make deps     # Install live-build, make, xorriso, squashfs-tools
make build    # Runs lb config + sync + sudo lb build -> ../CyberDeckOS.iso + .sha256
```

For fast incremental remastering from an existing base `CyberDeckOS.iso`:

```bash
make remaster
```

## CI/CD Automation (GitHub Actions / Jenkins)

Run `make deps && make build` inside a privileged Debian 13 runner (or Jenkins build agent with `loop` + `squashfs` kernel support) to automatically produce `CyberDeckOS.iso` and `CyberDeckOS.iso.sha256` on every release tag.
