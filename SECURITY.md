# Security Policy — CyberDeckOS PROFESSIONAL

**Canonical Repository:** <https://github.com/FuturisticSoftwares/CyberDeckOS>  
**Maintainer:** FuturisticSoftwares (`Team White Hat` — Cabin Castle)

## Public Repository Zero-Exposure Rules
Because `CyberDeckOS` is a **public** repository, contributors and automated tooling MUST NEVER commit:
- AI or cloud API keys (`.env`, `*.key`, `credentials*.json`)
- Personal credentials, password databases, or authentication tokens
- SSH private keys (`id_rsa*`, `id_ed25519*`) or TLS private keys (`*.pem`, `*.p12`, `*.pfx`)
- Private VPN profiles (`*.ovpn`, `*.wg.conf`) or private network topologies
- OSINT investigation evidence containing private personal data or packet captures (`evidence/`, `*.pcap`, `*.pcapng`)
- Raw `.iso` / `.vdi` / `.ova` binary artifacts (always publish verified `.iso` images and `.sha256` checksums via **GitHub Releases**)

## Pre-Release Verification
Run the built-in local auditor before staging or pushing any commit:
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\audit-cyberdeckos-repo.ps1
```

## Responsible Defensive & Authorized Use
All networking, OSINT, vulnerability auditing, and security diagnostics included in CyberDeckOS are intended strictly for **authorized security assessments, blue-team defense, research, and administration of systems you own or have explicit written authorization to test**.

## ISO Integrity Verification
Every official `CyberDeckOS-v*.iso` published on GitHub Releases ships with a signed/verified `SHA-256` checksum recorded inside `versions/<version>/RELEASE-MANIFEST.json`. Always verify before booting:
```bash
sha256sum -c CyberDeckOS-v1.0.0-amd64.iso.sha256
```
