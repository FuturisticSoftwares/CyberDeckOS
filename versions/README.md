# CyberDeckOS — Version Archive & Release Ledger

This directory preserves version-by-version metadata, build manifests, changelogs, and SHA-256 ISO checksums for every release of **CyberDeckOS**.

> **Storage Policy:** Bootable `.iso` files (`2.5–4.5 GB`) are NEVER committed to Git history (GitHub enforces a 100 MB file cap). Publish each built `CyberDeckOS-vX.Y.Z-amd64.iso` and its `.sha256` file under **GitHub Releases**, and archive its immutable manifest and checksum inside `versions/vX.Y.Z/`.

| Version | Codename | Base OS | Target Arch | Profile Tiers | Release Record |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `v0.1.0` | Prototype Blueprint | Debian 12/13 KDE | `amd64` | Prototype | `debian-kde-prototype/` |
| `v1.0.0` | CyberDeckOS PROFESSIONAL | Debian 13 (`trixie`) KDE | `amd64` (BIOS+UEFI) | `core`, `full`, `pro-studio` | [`versions/v1.0.0/`](v1.0.0/RELEASE-MANIFEST.json) |
