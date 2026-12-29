# CyberDeckOS PROFESSIONAL v2.5.0 (CyberShield Apex)
## Complete Operator Field Manual, Anonymity Playbook, Anti-DDoS Setup & Attacker Attribution Guide

> **Maintained by:** FuturisticSoftwares (Cabin Castle / Team White Hat) — `https://futuristicsoftwares.github.io/cyberdeckos-guide.html`  
> **Mandate:** 100% Lawful Defensive Cybersecurity, Digital Forensics, Incident Response (DFIR), OSINT, Privacy Engineering & Government/Enterprise Cyber-Defense.  
> **Zero-Click Updates:** CyberDeckOS v2.5.0 includes automatic boot-time GitHub SHA sync (`cyberdeck-autosync.service`) plus instant on-demand `cyberdeck --update`.

---

## SECTION 1 — MAXIMUM ANONYMITY & MULTI-LAYER IDENTITY MASKING PLAYBOOK

Before turning on privacy tools, understand the **Golden Rule of Layered Anonymity**:

### ✅ Safe Security Layer Combinations (WORK PERFECTLY TOGETHER)
| Layer | Tool in CyberDeckOS | What It Protects |
|---|---|---|
| **Layer 1 (Network / IP)** | **`13 CYBER // ANONYMOUS MODE v3.7`** (Pure Tor Mode) | Fail-closed Debian 13 `nf_tables` kernel kill-switch, 100% TCP+DNS via Tor (`9040`/`5353`), IPv6 DROP, QUIC/HTTP3/WebRTC/STUN DROP, immutable `/etc/resolv.conf` |
| **Layer 2 (Outer VPN — Optional)** | **`23 VPN, WireGuard & CloudWARP`** (`1-Click Free WG-WARP` OR ProtonVPN/Mullvad `.conf`) | Hides Tor usage from your local ISP (ISP only sees encrypted WireGuard UDP) |
| **Layer 3 (Identity & OS Fingerprint)** | **Multi-ID Slots (`ID-01 CH`–`ID-05 US`) + Kernel Anti-FP** | Spoofs hostname, timezone, locale, User-Agent, disables TCP timestamps (`tcp_timestamps=0`), locks TTL=64, ignores ICMP ping |
| **Layer 4 (Browser Shield)** | **`01 CyberBrowser v3.1 HYPER-TURBO`** | 150+ O(1) Ad/Tracker/Miner Blocker, WebRTC/Geolocation lock, auto-syncs with Anonymous Mode |
| **Layer 5 (CLI Multi-Hop)** | **`28 ProxyChains-NG Studio`** (`proxychains4`) | Forces CLI tools (`curl`, `nmap -sT -Pn`, `whois`, `sqlmap`) through Tor + optional external proxy with `proxy_dns` (Zero DNS Leak) |
| **Layer 6 (Zero-Trace Cleanup)** | **`cyber-anonymous wipe`** (`cyberdeck wipe`) | Scrubs browser cache/cookies/history, shell history, clipboard, DNS cache, and `/tmp/cyberdeck-opsec-ram` |

### ⚠ CRITICAL MISTAKES TO AVOID (Why Browsing Breaks If Stacked Wrong)
1. **NEVER enter `127.0.0.1:9050` into `CYBER // ANONYMOUS MODE -> RESIDENTIAL PROXY`!**
   - `127.0.0.1:9050` is already your local Tor engine. Chaining `Tor -> 127.0.0.1:9050` asks a Tor Exit Node to connect back to `127.0.0.1`, which Tor blocks by design — causing **`ERR_TUNNEL_CONNECTION_FAILED`** in CyberBrowser!
   - **Fix in v3.7+:** CyberDeckOS now automatically detects and heals any `127.0.0.1:9050` loop back to **Pure Tor Mode**. Only put a **real external residential/public proxy IP:PORT** (e.g., `185.x.x.x:1080`) in the Residential Proxy box!
2. **Don't connect `CloudWARP (warp-cli)` for the very first time while Tor Shield is already active:**
   - Cloudflare's `warp-cli` registration API blocks Tor exit nodes. Connect **`CloudWARP`** or **`1-Click Free WG-WARP`** FIRST (while Direct), verify your IP changed, and THEN engage **`13 CYBER // ANONYMOUS MODE`** if you want `VPN -> Tor` double-shield!
3. **Never add duplicate `127.0.0.1:9050` hops in ProxyChains:**
   - One `socks5 127.0.0.1 9050` hop already builds a full 3-hop Tor onion circuit (`Guard -> Middle -> Exit`). Adding `:9050` five times creates slow self-loops. v1.1+ now auto-deduplicates hops cleanly.

---

## SECTION 2 — STEP-BY-STEP: `13 CYBER // ANONYMOUS MODE`

1. Open Desktop **`13 CYBER // ANONYMOUS MODE`** (or run `cyber-anonymous-gui`).
2. **Click `[1] ENGAGE ANONYMOUS`** — waits ~5 seconds for Tor bootstrap, locks `iptables` fail-closed kill-switch, blocks IPv6/QUIC/WebRTC, locks immutable Tor DNS (`127.0.0.1:5353`), and verifies your live Tor Exit IP.
3. **Switch Exit Country or Multi-Identity Persona:**
   - Click **`ID-01 CH`** (Zurich), **`ID-02 NL`** (Amsterdam), **`ID-03 DE`** (Frankfurt), **`ID-04 JP`** (Tokyo), or **`ID-05 US`** (New York), OR pick any country from **`TOR EXIT COUNTRY`** and click **`SET COUNTRY`**.
   - Click **`[3] CHANGE IDENTITY (NEW IP)`** anytime for a fresh Tor circuit (`SIGNAL NEWNYM`) + flushed DNS cache.
4. **Optional 2nd Hop (Real External Residential Proxy):**
   - Leave Residential Proxy **blank** (click **`TOR-ONLY`**) for fast, stable Pure Tor browsing.
   - Only if you own a paid external residential proxy (e.g. `socks5` `res-proxy.provider.com:1080` + `user`/`pass`), enter it and click **`CHAIN RESIDENTIAL`**. Traffic flows: `You -> Tor (:9050) -> External Residential Proxy -> Internet` (the proxy provider NEVER sees your real ISP!).
5. **Verify Zero Leaks:**
   - Click **`[4] DEEP LEAK AUDIT`**, open **`01 CyberBrowser`**, and check `https://check.torproject.org` or `https://ipleak.net`.
   - Confirm **`0 NON-TOR SOCKETS (ZERO REAL-ISP LEAK)`** in both CyberConky `[01]` and the audit log.
6. **Zero-Trace Wipe after an Investigation:**
   ```bash
   cyberdeck wipe
   ```
   *(Or restore direct connection anytime via **`[2] RESTORE DIRECT`** / `cyber-anonymous stop`.)*

---

## SECTION 3 — STEP-BY-STEP: `23 VPN, WIREGUARD & CLOUDWARP HUB`

### A. Instant Free Full-Tunnel WireGuard VPN (Zero Config Needed!)
1. Open Desktop **`23 VPN, WireGuard & CloudWARP`** (`cyberdeck-vpn gui`).
2. On the **WireGuard VPN** tab, click **`1-CLICK FREE WG-WARP .CONF`**.
   - Automatically registers a free Cloudflare WireGuard profile (`0.0.0.0/0` full IPv4 tunnel, VirtualBox-safe) at `/etc/wireguard/wg-warp.conf`.
3. Select **`wg-warp`** in the dropdown and click **`▶ CONNECT WIREGUARD`**.
4. Click **`VERIFY LIVE IP`** to confirm your public IP changed!

### B. Importing Your Own WireGuard `.conf` (ProtonVPN, Mullvad, IVPN, or Self-Hosted VPS)
- **Important:** A WireGuard profile MUST be a complete `.conf` file containing BOTH `[Interface]` (with `PrivateKey` & `Address`) AND `[Peer]` (with `PublicKey`, `Endpoint`, and `AllowedIPs = 0.0.0.0/0`).
- **Do NOT import a bare `.key` or `.pub` file created by `GENERATE KEYPAIR`!** (`GENERATE KEYPAIR` only creates a keypair for you to give your server administrator when building a custom VPN server.)
- **Zero Permission Errors:** Drop your downloaded `.conf` file into **`~/WireGuard-Configs/`** (or `~/Downloads/`), then click **`IMPORT .CONF`** — OR click **`PASTE / CREATE .CONF`** and paste the config text directly!
- `/etc/wireguard/` is also accessible to your admin account (`whitehat` in `sudo`, `0750`), and you can browse/edit it anytime via **App Menu -> `CyberExplorer (Root Admin)`**.

### C. CloudWARP (1.1.1.1), Cloudflare Tunnel, OpenVPN & SSH SOCKS5
- **CloudWARP (1.1.1.1):** Open **`☁ CloudWARP (1.1.1.1)`** -> select **`warp`** or **`warp+doh`** -> click **`▶ CONNECT CLOUDWARP`**. (Automatically falls back to Native Kernel `wgcf` WireGuard-WARP if `warp-cli` is blocked!)
- **Cloudflare Quick Tunnel:** Open **`🌐 Cloudflare Tunnel`** -> enter `http://127.0.0.1:8765` -> click **`▶ START QUICK TUNNEL`** to expose a local web app over HTTPS (`*.trycloudflare.com`).
- **OpenVPN:** Open **`🔐 OpenVPN & SSH Tunnels`** -> click **`IMPORT .OVPN`** -> **`▶ CONNECT OVPN`**.
- **SSH SOCKS5 Tunnel:** Enter `user@your-vps-ip` + port `1080` -> click **`▶ OPEN SOCKS5`** to create an encrypted `127.0.0.1:1080` SOCKS5 tunnel.

---

## SECTION 4 — STEP-BY-STEP: `28 PROXYCHAINS-NG STUDIO` (KALI / PARROT CLASS)

1. Open Desktop **`28 ProxyChains-NG Studio`** (`cyberdeck proxychains`).
2. Keep **`Chain Mode: dynamic_chain`** and **`proxy_dns (Zero DNS Leak)`** checked ON.
3. Verify `[ProxyList]` starts with **`HOP 01 | SOCKS5 127.0.0.1:9050`** (local Tor).
   - Add external SOCKS5/HTTP hops only if you have live reachable proxies, OR open an SSH tunnel on `:1080` first before adding `+ SSH SOCKS5 (:1080)`.
4. Click **`SAVE /etc/proxychains4.conf`** -> click **`⚡ TEST CHAIN & LIVE EXIT IP`** to verify your chained exit IP and `Tor Verified: YES`.
5. **Run Any Tool Through ProxyChains:**
   - Click **`🖥 Proxied Terminal`** or **`🌐 Proxied CyberBrowser`** (launches CyberBrowser with native Zero-DNS-Leak `--proxy-server` flags — zero Chromium crashes!).
   - Or run directly in Konsole:
     ```bash
     proxychains4 curl https://ipwho.is/
     proxychains4 nmap -sT -Pn -top-ports 100 <authorized-target>
     cyberdeck proxychains run whois <domain>
     ```

---

## SECTION 5 — STEP-BY-STEP: `30 CYBERSHIELD ANTI-DDOS DEFENDER` (4-LAYER SETUP)

> **100% Defensive Architecture — ZERO Botnets, ZERO Counter-Attacks.**  
> Real DDoS defense never uses botnets (which are illegal and cannot stop incoming volumetric floods). CyberShield deploys the same 4 defensive layers used by enterprise SOCs & cloud providers.

### Layer 1: Protect Your CyberDeckOS Host / Server Kernel
1. Open Desktop **`30 CyberShield Anti-DDoS`** (`cyberdeck antiddos`).
2. On **`01 // Kernel & L7 Scrubbing Shield`**, click **`🛡 ENGAGE KERNEL ANTI-DDOS SHIELD`**:
   - Enables Linux SYN cookies (`tcp_syncookies=1`), strict `rp_filter=1`, increases `tcp_max_syn_backlog=4096`, drops malformed Xmas/Null/SYN-FIN scans, and rate-limits SYN & ICMP floods in `iptables`/`nftables`.
3. Click **`⚡ SYNC LIVE BOTNET C2 BLOCKLIST`** to pull verified active botnet/C2 IPs (Feodo Tracker + Blocklist.de) and drop them straight in kernel chain `CYBER_ANTIDDOS_BL`.
4. To immediately drop a specific attacking IPv4 in kernel firewall: paste the IP and click **`🚫 KERNEL DROP IP`** (or `sudo cyberdeck antiddos ban <ipv4>`).

### Layer 2: Run the Built-In Layer-7 Scrubbing Reverse Proxy
1. Enter your authorized local/origin web service URL (e.g., `http://127.0.0.1:8765`), listen port (`8088`), and max requests/sec per IP (`15 req/s`).
2. Click **`▶ START L7 SCRUBBING PROXY`**.
3. Point incoming traffic (or a Cloudflare Tunnel) to `http://127.0.0.1:8088`: CyberShield automatically throttles HTTP floods, blocks Slowloris & hostile scanners (`sqlmap`, `nikto`, `hulk`, `loic`, `slowhttptest`), and forwards only clean visitors to your Origin!

### Layer 3: Live Target Availability Watchdog & Cloudflare Anycast Edge API
1. Open **`02 // Live Watchdog & Anycast Edge API`**.
2. Enter your website URL (e.g., `https://futuristicsoftwares.github.io` or `https://futuristicsoftwares.dev`) and click **`📡 START LIVE TARGET WATCHDOG (5s)`** — works seamlessly even when behind Tor Anonymous Shield!
3. If your domain is on Cloudflare and under a massive multi-Gbps flood, enter your own **Cloudflare Zone ID** + **API Token** (kept strictly in RAM, never saved to disk) and click **`🔥 ACTIVATE CLOUDFLARE UNDER-ATTACK`** to engage Cloudflare's global Anycast scrubbing network in 1 click.

### Layer 4: Deploy the 4-File Production Server Hardening Kit to Your Target Web Server
1. Open **`03 // Deployable Server Hardening Kit`**, enter the domain & Origin server IPv4, and click **`📦 GENERATE 4-FILE PRODUCTION ANTI-DDOS SERVER KIT`**.
2. Copy the 4 generated files onto the Linux web server you are defending and apply them:
   ```bash
   sudo cp 01-sysctl-antiddos.conf /etc/sysctl.d/99-cybershield-antiddos.conf && sudo sysctl --system
   sudo nft -f 02-nftables-synproxy-shield.nft
   sudo cp 03-nginx-l7-antiddos.conf /etc/nginx/conf.d/ && sudo nginx -t && sudo systemctl reload nginx
   sudo bash 04-cloudflare-origin-lock.sh   # Locks origin ports 80/443 strictly to Cloudflare Anycast IPs!
   ```

---

## SECTION 6 — LAWFUL ATTACKER TRACING & FORENSICS (`25 CyberTrace`, `27 CyberSentry`, `29 CyberUnmask`)

> **Investigator OPSEC Rule:** Always engage **`13 CYBER // ANONYMOUS MODE`** BEFORE tracing any attacker IP or hostile domain. CyberTrace, CyberSentry, and CyberUnmask automatically route all passive OSINT lookups through Tor SOCKS5 (`127.0.0.1:9050`) with **zero direct packets** ever touching the attacker's infrastructure!

### A. `25 CyberTrace OSINT & Forensic Investigator` (`cyberdeck trace`)
- **Tab 1 (`Target / Attacker OSINT`):** Enter ANY attacking IPv4 or domain -> queries 8 authoritative registries in parallel (`dns.google` A/AAAA/NS/MX/TXT/SPF/PTR, `ipwho.is`, `stat.ripe.net` WHOIS/BGP/Upstreams/Abuse, `internetdb.shodan.io` Ports/CPEs/CVEs, `onionoo.torproject.org` Tor Exit check, `crt.sh` Certificate Transparency SANs, SANS DShield, Blocklist.de).
  - **PTR Forensic Decoder:** Explains `(PTR: No Reverse PTR Record)` and active reverse DNS strings in plain English (identifying compromised routers, unmanaged VPSs, C2 drop-boxes, residential proxies, or CDN gateways).
  - **Passive Origin Discovery:** Surfaces non-proxied `SPF ip4:`, `MX`, `direct.*`/`mail.*`/`cpanel.*` subdomains, and `crt.sh` certificates that often reveal real origin infrastructure behind Cloudflare/CDN shields.
  - **Native 3D Map Pin:** Click **`🏙 PIN IN CYBERWORLD 3D MAP`** to lock straight onto our built-in 3D Buildings / Satellite Map (zero external Google Maps leaks!).
- **Tab 2 (`File & Media Metadata Forensics`):** Load suspicious images/PDFs/binaries -> runs `exiftool` metadata extraction, SHA-256 chain-of-custody hashing, IOC extraction (IPs/URLs/hashes), and 1-click **`mat2`** metadata scrubbing.
- **Tab 3 (`Signed CERT Dossier`):** Exports a tamper-evident SHA-256-sealed forensic dossier ready for PNP-ACG, NBI-CCD, DICT CERT-PH, CISA, FBI IC3, or INTERPOL.

### B. `27 CyberSentry Tracker Lab` (`cyberdeck sentry`) & `CyberDeck NetWatch` (`cyberdeck netwatch`)
- **Tab 1 (`IP + Fingerprint Attribution`):** Classifies real public IPs vs. RFC 5737 test/bogon/CGNAT ranges, calculates a `0–100` threat risk score, and links visitor fingerprints (`FP-...`) to RIR custodian records.
- **Tab 2 (`Fingerprint Correlator / VPN-Hop Detector`):** Load your website's `visitor-telemetry.json` log -> clusters sessions sharing the same browser Digital Fingerprint (`FP-...`) across multiple IPs to detect visitors rotating VPNs/proxies!
- **Tab 3 (`Live Connections & Tracking Suite`):** Inspect live local sockets (`ss -tunap`) and launch `CyberDeck NetWatch`, `TShark`, `IFTop`, or `NetHogs` in 1 click.

### C. `29 CyberUnmask Attribution Lab` (`cyberdeck unmask`)
- **Tab 1 (`VPN & Proxy Pivot`):** Automatically classifies whether an attacking IP is a **Commercial VPN**, **Tor Exit Relay**, **Compromised Router / IoT Botnet** (ports `23`/`2323`/`7547`/`8291`), **Bulletproof/Unmanaged VPS**, or **Direct ISP Subscriber**, and extracts RIR Maintainer handles (`mnt-by`), BGP upstream transit ASNs, Shodan hostnames/CVEs, and Abuse Desks.
- **Tab 2 (`Log & VPN-Drop Correlator`):** Load any Apache, Nginx, or Cloudflare access log -> builds a **24-hour UTC activity heatmap** (estimating the operator's working timezone) and flags **VPN-drop sessions** where a user's fingerprint/User-Agent briefly leaked a non-VPN IP!
- **Tab 3 (`CERT Preservation Notice`):** Generates a formal SHA-256-sealed **Data Preservation & Subpoena Brief** instructing the hosting provider/VPN/ISP to preserve CGNAT/DHCP/billing logs for law enforcement.

---

## SECTION 7 — FULL CAPABILITY QUICK REFERENCE & ZERO-CLICK UPDATES

| Task | Command / Desktop App |
|---|---|
| Show full OS status & all 31 apps | `cyberdeck` or `cyberdeck apps` |
| Open this Complete Field Manual | Desktop **`31 CyberDeckOS Field Manual`** or `cyberdeck manual` |
| Auto-sync updates on boot (Zero-Click) | Enabled automatically via `cyberdeck-autosync.service` (`45s` after boot) |
| Manual instant hot-update | `cyberdeck --update` (or Desktop **`11 Update CyberDeck`**) |
| Full OS + APT package upgrade | `cyberdeck --upgrade` |
| Run any app as Full Administrator (Root) | Right-click -> **Run as Administrator (Root)** or `run-as-root <app>` |
| Switch 16 full-system themes & 4K wallpapers | `cyberdeck --theme` (Desktop **`10 CyberDeck Themes`**) |
| Run 12-point Kernel & SHA-256 Seal Audit | `sudo cyberdeck-harden --audit` |
| Live right-panel telemetry HUD | `cyberconky` (Desktop **`19 CyberConky HUD`** — `v3.5.2 VM-Turbo`) |
| 100% Offline Local Agentic AI | Desktop **`18 Ollama Local AI`** or `ollama run qwen2.5:0.5b` |
| Build a fresh standalone `CyberDeckOS.iso` (`v3.2.0`) | `sudo bash /opt/cyberdeck/scripts/build-cyberdeckos-v3.1.0-iso-remaster.sh` (on Linux host) |
| Run Master Safe KDE Plasma + Kernel Optimizer (Zero Visual Changes) | `~/cyberdeckos-optimize.sh` or `sudo cyberdeck-optimize --master` |
| Install Steam + `i386` Multiarch + Feral GameMode + Vulkan | `sudo cyberdeck-install-steam` or `sudo cyberdeck-optimize --steam` |
| Profile Boot Startup Services (`systemd-analyze`) | `sudo cyberdeck-optimize --boot-audit` |

---

## 9. Master Safe Performance Tuning & Steam Gaming (`cyberdeckos-optimize.sh`)

CyberDeckOS v3.2.0 keeps **100% of your KDE Plasma holographic design, transitions, and animations intact** while optimizing the Debian 13 kernel, KWin compositor backend, disk I/O scheduler, RAM swappiness, and background services underneath Plasma:

- **KWin Backend Tuning (Zero Visual Loss):** Enables `GLPlatformInterface=egl`, `Backend=OpenGL`, `GLPreferBufferSwap=a`, `LatencyControl=false`, `LatencyPolicy=Low`, and responsive `AnimationSpeed=3` (`AnimationDurationFactor=0.22`), reloaded live via `qdbus6 org.kde.KWin /KWin reconfigure`.
- **I/O Scheduler & Memory:** Applies `bfq` for SATA/VirtIO/HDD responsiveness (`none` for NVMe), sets `vm.swappiness=10`, clears stale page caches (`vm.drop_caches=3`), disables Baloo background indexing, and trims unused background daemons (`bluetooth.service`, `avahi-daemon.service`, `cups.service`).
- **Steam + Proton Experimental + Feral GameMode:** `gamemode` and `i386` multiarch are pre-configured out of the box. Run `sudo cyberdeck-install-steam` (or click **Install Steam** in `22 CyberDeck Control Center -> Gaming & Proton`), launch Steam, enable **Proton Experimental** under **Steam -> Settings -> Compatibility**, and launch games with `gamemoderun %command%`.
- **Boot Speed Audit:** Run `systemd-analyze blame` and `systemd-analyze critical-chain` (or `cyberdeck-optimize --boot-audit`) to inspect every service's startup time.
- **Ultra CyberSec & Forensics Optimizer (`cyberdeckos-ultra-optimize.sh`):** Run `~/cyberdeckos-ultra-optimize.sh` to enforce performance-safe AppArmor profiles (`aa-enforce`), set CPU governor to `performance`, configure `vm.swappiness=10` & `vm.vfs_cache_pressure=50`, tune packet-capture network buffers (`rmem_max`/`wmem_max`/`tcp_fastopen=3`), and monitor live bottlenecks with `vmstat 1`, `htop`, and `sudo iotop`.
- **Automated Debian `live-build` ISO Pipeline (`CyberDeckOS/live-build/`):** One-command reproducible ISO builds via `make deps && make build` using `config/hooks/live/9000-cyberdeckos-optimize.hook.chroot` and `config/package-lists/cyberdeckos.list.chroot`.

---

## 10. Creating a Bootable `CyberDeckOS.iso` USB Flashdrive (BIOS + UEFI)

`CyberDeckOS.iso` is compiled as a **Hybrid BIOS + UEFI Isohybrid** image ready for any 8 GB+ USB flash drive:

1. **Verify SHA-256:** Compare `CyberDeckOS.iso` against `CyberDeckOS.iso.sha256` (`Get-FileHash` on Windows or `sha256sum -c` on Linux).
2. **Flash to USB:** Use **Rufus (DD Image mode)**, **balenaEtcher**, **Ventoy**, or `sudo dd if=CyberDeckOS.iso of=/dev/sdX bs=4M status=progress oflag=sync`.
3. **Boot Any PC:** Disable Secure Boot in BIOS/UEFI if needed, press the Boot Menu key (`F11`/`F12`/`F9`/`Esc`), select your USB drive, and choose **Live Boot (10-HUD Auto-Login)** or **Copy to RAM / Ultra-Fast**!



