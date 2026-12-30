/**
 * FuturisticSoftwares — Atomic CMS Data Store & Public Bundle Sync Engine
 *
 * - Keeps full database (including private Drafts & Hidden niches) strictly
 *   inside backend/data/cms-database.json (NEVER served to public HTTP!).
 * - Automatically creates timestamped recovery snapshots in backend/.vault/db-history/
 *   before destructive or major updates.
 * - Atomically compiles ONLY published + visible niches & public appearance/audio
 *   settings to assets/data/cms-published.js (zero drafts, zero secrets!).
 */

import crypto from 'node:crypto';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import vm from 'node:vm';
import {
  ALLOWED_FX,
  ALLOWED_SFX,
  ALLOWED_THEMES,
  cleanSafeUploadPath,
  cleanSafeUrl,
  cleanStr,
  encryptAes256GcmPayload
} from './security-policy.mjs';

const CATEGORY_LABELS = {
  templates: 'Website Theme & Templates',
  security: 'Security Suite',
  webapp: 'Web Application',
  softwares: 'Softwares',
  desktop: 'Desktop Software',
  mobile: 'Mobile Applications',
  graphics: 'Graphics Designs',
  hud: 'HUD Systems',
  extension: 'Browser Extensions',
  embedded: 'Embedded & Firmware',
  custom: 'Custom Niche'
};

const ALLOWED_PAGE_SECTIONS = ['gallery', 'home', 'store', 'about', 'security'];
const ALLOWED_BLUEPRINTS = ['radar', 'hud', 'template', 'network', 'prism', 'globe', 'chip', 'pipeline', 'vault'];
const ALLOWED_ACCENTS = ['cyan', 'emerald', 'amber'];

const DEFAULT_BRAND_ADS = {
  enabled: true,
  maxVisibleSlots: 3,
  slideRotateSec: 60,
  slotRotateSec: 180,
  showOpenPartnerSlots: true,
  campaigns: [
    {
      id: 'adhere-partner-leaderboard',
      brandName: 'AdHere // Brand Partner',
      headline: 'Promote Your Brand, SaaS, Hardware or Tech Product Here',
      description: 'Reach global developers, cybersecurity specialists & tech builders on FuturisticSoftwares with live impressions, CTR & dwell analytics.',
      ctaLabel: 'Book This Ad Slot ↗',
      destinationUrl: 'https://futuristicsoftwares.github.io/about.html#contact',
      logoUrl: 'assets/img/logo-mark.svg',
      bannerUrl: 'assets/img/og-banner.svg',
      placementSize: 'leaderboard',
      accent: 'cyan',
      status: 'active',
      tier: 'AdHere Open Slot',
      isHouseSlot: true,
      weight: 5,
      createdAt: '2026-01-01T00:00:00.000Z'
    },
    {
      id: 'adhere-partner-carousel',
      brandName: 'AdHere // Featured Carousel',
      headline: 'Interactive Brand Spotlight Carousel — High-Impact Visual Banner',
      description: 'Showcase your company logo, product thumbnail & custom CTA in our rotating futuristic sponsor deck with verified advertiser reporting.',
      ctaLabel: 'Advertise With Us ↗',
      destinationUrl: 'https://futuristicsoftwares.github.io/about.html#contact',
      logoUrl: 'assets/img/logo-mark.svg',
      bannerUrl: 'assets/img/earth-realistic.jpg',
      placementSize: 'carousel',
      accent: 'emerald',
      status: 'active',
      tier: 'AdHere Open Slot',
      isHouseSlot: true,
      weight: 5,
      createdAt: '2026-01-01T00:00:00.000Z'
    },
    {
      id: 'adhere-partner-card',
      brandName: 'AdHere // Sponsor Card',
      headline: 'Your Brand Logo & Direct Offer CTA — Zero Clutter Placement',
      description: 'Clean, non-spammy randomized visibility across FuturisticSoftwares pages with real-time click & engagement reports for brand owners.',
      ctaLabel: 'Sponsor Partnership ↗',
      destinationUrl: 'https://futuristicsoftwares.github.io/about.html#contact',
      logoUrl: 'assets/img/logo-mark.svg',
      bannerUrl: 'assets/img/og-banner.svg',
      placementSize: 'card',
      accent: 'amber',
      status: 'active',
      tier: 'AdHere Open Slot',
      isHouseSlot: true,
      weight: 5,
      createdAt: '2026-01-01T00:00:00.000Z'
    }
  ]
};

const DEFAULT_BIODATA = {
  fullName: 'Cabin Castle (PinoyUnknown)',
  alias: 'White Hat Developer',
  unit: 'Team White Hat',
  brand: 'FuturisticSoftwares',
  role: 'Full-Stack Web, Software, Mobile & Security Architect',
  location: 'Global Remote // Node PH-01',
  clearance: 'LEVEL-09 // VERIFIED OWNER',
  bioSummary:
    'Founder and Lead Architect behind FuturisticSoftwares. Dedicated to building ultra-responsive websites, hardened desktop software applications, cross-platform mobile applications, custom HUD & streaming graphics designs, and ethical white-hat security systems.',
  skills: [
    { label: 'Web Platforms & Responsive HUD Architecture', pct: 99 },
    { label: 'Desktop Software & Automation Engineering', pct: 96 },
    { label: 'Mobile Applications (Android / Cross-Platform)', pct: 94 },
    { label: 'White-Hat Security, CSP & Zero-Leak Defense', pct: 98 },
    { label: 'Graphics Designs, HUD & Streaming Overlays', pct: 97 }
  ],
  media: {
    avatar: '',
    fullBody: '',
    handprint: '',
    fingerprint: '',
    eyeIris: ''
  },
  visibility: {
    showBioSection: true,
    showAvatar: true,
    showBioSocials: true,
    showSkills: true,
    showFullBody: true,
    showHandprint: true,
    showFingerprint: true,
    showEyeIris: true,
    showBiometricLabels: true,
    showScanLines: true
  },
  socialLinks: [
    { id: 'github', label: 'GitHub', url: 'https://github.com/FuturisticSoftwares', visible: true },
    { id: 'facebook', label: 'Facebook', url: 'https://facebook.com/', visible: true },
    { id: 'x', label: 'X / Twitter', url: 'https://x.com/', visible: true },
    { id: 'youtube', label: 'YouTube', url: 'https://youtube.com/', visible: true },
    { id: 'instagram', label: 'Instagram', url: 'https://instagram.com/', visible: true },
    { id: 'tiktok', label: 'TikTok', url: 'https://tiktok.com/', visible: true },
    { id: 'linkedin', label: 'LinkedIn', url: 'https://linkedin.com/', visible: true },
    { id: 'discord', label: 'Discord', url: 'https://discord.com/', visible: true },
    { id: 'telegram', label: 'Telegram', url: 'https://t.me/', visible: true },
    { id: 'twitch', label: 'Twitch', url: 'https://twitch.tv/', visible: true }
  ]
};

const ALLOWED_SOCIAL_ICONS = [
  'github', 'facebook', 'x', 'youtube', 'instagram', 'tiktok',
  'linkedin', 'discord', 'telegram', 'twitch', 'reddit',
  'whatsapp', 'threads', 'spotify', 'behance', 'dribbble',
  'medium', 'pinterest', 'email', 'website'
];

function sanitizeSocialLinksList(list) {
  return list
    .map((s) => {
      if (!s || typeof s !== 'object') return null;
      const idRaw = cleanStr(s.id || 'website', 24).toLowerCase();
      const id = ALLOWED_SOCIAL_ICONS.includes(idRaw) ? idRaw : 'website';
      let rawUrl = cleanStr(s.url || '', 400);
      if (rawUrl && !/^[a-zA-Z][a-zA-Z0-9+.-]*:/.test(rawUrl)) {
        if (id === 'email' && /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(rawUrl)) {
          rawUrl = `mailto:${rawUrl}`;
        } else if (/^[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}(\/.*)?$/.test(rawUrl)) {
          rawUrl = `https://${rawUrl}`;
        }
      }
      const url = cleanSafeUrl(rawUrl);
      if (!url) return null;
      const customIcon = cleanSafeUploadPath(s.customIcon || '');
      const entry = {
        id,
        label: cleanStr(s.label || id, 40),
        url,
        visible: s.visible !== false
      };
      if (customIcon) entry.customIcon = customIcon;
      return entry;
    })
    .filter((s) => s && s.label && s.url)
    .slice(0, 20);
}

const DEFAULT_SITE_CONTENT = {
  brand: {
    name: 'FuturisticSoftwares',
    subtitle: 'White Hat Developer',
    shieldLabel: 'SHIELD: ZERO-LEAK',
    nodeTag: ''
  },
  footer: {
    description:
      'Independent full-package software developer studio crafting Websites, Desktop Software, Mobile Apps & Security Tools — Dev: Team White Hat (Founder & Owner: Cabin Castle (PinoyUnknown)).',
    copyright: '© 2026 FuturisticSoftwares • Owned by Cabin Castle (PinoyUnknown) • Engineered by Team White Hat.',
    buildTag: 'BUILD FS-OS REV 7.8 // AES-256-GCM VERIFIED'
  },
  socialLinks: [
    { id: 'github', label: 'GitHub', url: 'https://github.com/FuturisticSoftwares', visible: true },
    { id: 'facebook', label: 'Facebook', url: 'https://facebook.com/', visible: true },
    { id: 'x', label: 'X / Twitter', url: 'https://x.com/', visible: true },
    { id: 'youtube', label: 'YouTube', url: 'https://youtube.com/', visible: true },
    { id: 'instagram', label: 'Instagram', url: 'https://instagram.com/', visible: true },
    { id: 'tiktok', label: 'TikTok', url: 'https://tiktok.com/', visible: true },
    { id: 'linkedin', label: 'LinkedIn', url: 'https://linkedin.com/', visible: true },
    { id: 'discord', label: 'Discord', url: 'https://discord.com/', visible: true },
    { id: 'telegram', label: 'Telegram', url: 'https://t.me/', visible: true },
    { id: 'twitch', label: 'Twitch', url: 'https://twitch.tv/', visible: true }
  ],
  pages: {
    index: {
      eyebrow: 'FUTURISTICSOFTWARES // WHITE HAT DEVELOPER :: CABIN CASTLE',
      headline: 'Websites, Software & Mobile Apps',
      headlineAccent: 'Built by FuturisticSoftwares.',
      description:
        'As a FuturisticSoftwares developer and White Hat Dev (Team White Hat x PinoyUnknown, owned by Cabin Castle), I bring a complete, full-package programming skill set spanning custom Websites, Desktop Software Applications, Mobile Applications, security utilities, browser extensions, and embedded systems. While I offer direct development services for clients, this hub is built first and foremost to showcase my completed Crafts, Arts, Builds, Websites, Software & Mobile Apps so every visitor can explore real finished engineering work.',
      ctaHeadline: 'Official Store, Bio Data & Client Services',
      ctaText:
        'Explore verified software builds, mobile releases, Chrome Web Store extensions, and custom HUD kits, or inspect the animated Developer Bio Data & submit a client brief directly.'
    },
    gallery: {
      eyebrow: 'Sector 02 // Software Portfolio & Interactive Blueprints',
      headline: 'Crafts &',
      headlineAccent: 'Software Gallery',
      description:
        'Explore web applications, ready-made website & application themes and templates, desktop utilities, mobile applications, white-hat security scanners, Manifest V3 browser extensions, holographic HUD layouts, and embedded display firmware engineered by Team White Hat. Click Inspect Blueprint on any module to review full architecture notes, media, and capabilities.'
    },
    store: {
      eyebrow: 'Sector 03 // Official Distribution & Commercial Licensing',
      headline: 'FuturisticSoftwares',
      headlineAccent: 'Store Hub',
      description:
        'Central directory of every official website storefront, Chrome Web Store channel, verified GitHub Release archive, and commercial software toolkit owned by Cabin Castle and engineered by Team White Hat x PinoyUnknown.'
    },
    about: {
      eyebrow: 'Sector 05 // Studio Dossier & Engineering Identity',
      headline: 'About',
      headlineAccent: 'FuturisticSoftwares',
      description:
        'Independent software craftsmanship, ethical white-hat security engineering, and tactile holographic HUD design led by Founder & Owner Cabin Castle (PinoyUnknown) and the Dev unit Team White Hat.'
    },
    security: {
      eyebrow: 'Sector 04 // Zero-Secret Defense-in-Depth',
      headline: 'Security &',
      headlineAccent: 'Trust Architecture',
      description:
        'Transparent security overview for FuturisticSoftwares.github.io, engineered by Team White Hat x PinoyUnknown under Owner Cabin Castle. Verify live browser protections, compute offline SHA-256 checksums, and review our responsible disclosure protocol.'
    },
    contact: {
      eyebrow: 'Sector 06 // Animated Bio Data Dossier & Direct Communications',
      headline: 'Developer Bio Data &',
      headlineAccent: 'Contact Portal',
      description:
        'Inspect the live animated biometric dossier of Owner Cabin Castle (Team White Hat x PinoyUnknown) and reach out for custom websites, softwares, mobile applications, graphics HUD designs, or responsible security advisories.'
    },
    privacy: {
      eyebrow: 'Legal Compliance // GDPR • CCPA • Google AdSense Ready',
      headline: 'Privacy',
      headlineAccent: 'Policy',
      description:
        'Effective Date: December 8, 2026 • Operator: FuturisticSoftwares (Owner: Cabin Castle, Developer: Team White Hat x PinoyUnknown).'
    },
    terms: {
      eyebrow: 'Legal Governance // Software & Platform Terms',
      headline: 'Terms of',
      headlineAccent: 'Service',
      description:
        'Effective Date: December 8, 2026 • Brand: FuturisticSoftwares • Owner: Cabin Castle.'
    },
    cyberdeckos: {
      eyebrow: 'Sector 06 // Next-Generation Cyber Security, OSINT & Agentic AI Operating System',
      headline: 'CyberDeckOS',
      headlineAccent: 'PROFESSIONAL v2.0.1',
      description:
        'Engineered from the ground up by FuturisticSoftwares (Cabin Castle / Team White Hat) to be the operating system operators, developers, ethical hackers, and creators choose for the future — uniting 4 GB RAM speed, Kali / Parrot / Arch-class security tools, hardened zero-trust OS security, local-first Agentic AI, auto-detected audio & drivers, native Steam gaming, and a razor-sharp holographic HUD desktop.'
    }
  }
};

const DEFAULT_CYBERDECK_PAGE = {
  topbarTag: 'CYBERDECKOS // v2.2.0 HOLONOVA ULTIMATE',
  hero: {
    eyebrow: 'Sector 06 // Next-Generation Cyber Security, OSINT & Agentic AI Operating System',
    headline: 'CyberDeckOS',
    headlineAccent: 'PROFESSIONAL v2.3.0',
    description:
      'Engineered from the ground up by FuturisticSoftwares (Cabin Castle / Team White Hat) to be the holographic operating system operators, developers, ethical hackers, and creators choose for the future — uniting 4 GB RAM speed, CYBER // ANONYMOUS MODE (full IPv4 Tor + IPv6 zero-leak + fingerprint shield), built-in Visual Studio Code, Steam (VirtualBox CEF fix + FS-Proton + 30-feed telemetry) & Python 3.13.5, CyberExplorer v1.2 live media thumbnails, CyberConky v2.7 right-panel auto-boot, Holographic Plymouth & SDDM login themes, Adaptive Firewall & Firejail Sandboxes, 22 Control Center, 16 unique theme wallpapers + 10 theme-matched HUD icon packs (820 SVGs), Live Wallpapers, and CyberWorld 3D.',
    downloadUrl: 'https://github.com/FuturisticSoftwares/CyberDeckOS/releases/latest',
    downloadLabel: 'Download Latest CyberDeckOS v2.3.0 ISO',
    repoUrl: 'https://github.com/FuturisticSoftwares/CyberDeckOS',
    repoLabel: 'Inspect Source on GitHub',
    guideLabel: 'VirtualBox & PC Install Guide'
  },
  latestRelease: {
    version: 'v2.3.0',
    codename: 'HoloNova Apex',
    sizeLabel: '3.63 GiB (3,897,638,912 bytes) • Hybrid BIOS + UEFI (amd64)',
    sha256: 'c0800165c22c6f7b8e05764d70200bd763f6b1f55ed41767c3b501168a1b85a0',
    summary:
      'Complete HoloNova Apex stable edition (zero manual updates needed on boot): CyberBrowser v2.8.0 & GOD\'S EYE Real 3D Earth (VirtualBox/VM WebGL2 SwiftShader support, edge-to-edge full-viewport unobstructed 3D globe, 0ms local GeoJSON underlay beneath live Esri Satellite/Road tiles & adaptive frame pacing), CyberConky v3.5.0 (Zero-Fork 2.25ms /proc engine, [02] TERMINAL LOGS directly underneath [01] ANONYMOUS SHIELD across 1C/2C/3C modes, exact [01]-[08] order, crisp CPU/RAM bars, live CF-TUNNEL sync, BTOP/HTOP monitor & real-time Crypto/Forex), CYBER // ANONYMOUS MODE v3.4.0 (Tor-first Residential & Public Proxy Bridge :1088, zero-false-positive WireGuard/CloudWARP/CF-Tunnel coexistence & 5 Multi-ID Decoy Slots), 23 VPN/WireGuard/CloudWARP Hub v1.0.1, 60 FPS Offline Minecraft/Luanti, 16-Theme Engine v4.0, Built-In Steam & Local Ollama AI.',
    downloadUrl: 'https://github.com/FuturisticSoftwares/CyberDeckOS/releases/latest',
    downloadLabel: 'Download Latest ISO (v2.3.0)',
    verifyUrl: 'https://github.com/FuturisticSoftwares/CyberDeckOS',
    verifyLabel: 'Verify SHA-256 & Repo'
  },
  mission: {
    eyebrow: 'Mission Briefing // Clear Architecture',
    heading: 'What Is CyberDeckOS & Why Cyber Security Experts Use It',
    description:
      'No guesswork or bloated legacy setups. CyberDeckOS delivers a clean, hardened, boot-and-work workstation pre-tuned for 1920×1080 Full HD, automatic hardware & audio drivers, and instant live updates directly from official FuturisticSoftwares GitHub repositories.',
    badge: '4 GB RAM • ZERO BLOAT • TOS COMPLIANT'
  },
  security: {
    eyebrow: 'Hardened ISO & Kernel Defense // Zero-Trust Architecture',
    heading: 'Multi-Layer Security Hardening Inside Every CyberDeckOS.iso Build',
    description:
      'Every CyberDeckOS release is compiled reproducibly with strict network, kernel, mandatory access control, memory safety, and zero-leak supply-chain checks before publishing.',
    badge: 'APPARMOR • UFW • FAIL2BAN • LUKS2 • SHA-256',
    pillars: [
      {
        code: 'SEC 01 // MANDATORY ACCESS & FIREWALL',
        tag: 'DEFAULT-DENY',
        title: 'AppArmor, UFW & Fail2Ban Active',
        body: 'Default-deny inbound UFW firewall rules, Linux AppArmor profiles, Fail2Ban intrusion protection, and zero unnecessary open listening daemons on live boot.'
      },
      {
        code: 'SEC 02 // HARDENED KERNEL SYSCTL',
        tag: 'ANTI-EXPLOIT',
        title: 'Kernel Pointer & Network Hardening',
        body: 'Enforces kernel.kptr_restrict=1, kernel.yama.ptrace_scope=1, dmesg_restrict=1, TCP SYN cookies, strict reverse-path filtering (rp_filter=1), protected symlinks/hardlinks, and suid_dumpable=0.'
      },
      {
        code: 'SEC 03 // SANDBOXING & PRIVACY TUNNELS',
        tag: 'ZERO-TELEMETRY',
        title: 'Firejail, WireGuard, OpenVPN & Tor',
        body: 'Built-in Firejail app isolation, CyberBrowser Ghost Mode & Tracker Shield, DNS-over-HTTPS, MAC randomizer, and native WireGuard/OpenVPN/Tor privacy routing without violating platform ToS.'
      },
      {
        code: 'SEC 04 // CRYPTOGRAPHIC INTEGRITY',
        tag: 'LUKS2 + SHA-256',
        title: 'Verified Checksums & Full-Disk Encryption',
        body: 'Every ISO ships with an official SHA-256 manifest verified bit-for-bit against reproducible build outputs, plus optional LUKS2 full-disk encryption during Calamares installation.'
      },
      {
        code: 'SEC 05 // OPERATOR ACCESS GATE',
        tag: 'LOCAL AUTH LOCK',
        title: 'Protected CyberWorld 3D & Zero-Leak Guard',
        body: 'CyberWorld 3D requires local operator authentication (login admin <os-username>) inside TerminalDeck, and every FuturisticSoftwares repo is guarded by automated zero-leak pre-commit audits.'
      },
      {
        code: 'SEC 06 // STABILITY & ANTI-FREEZE',
        tag: 'EARLYOOM + LZ4',
        title: 'Anti-OOM Resilience on 4 GB+ Systems',
        body: 'LZ4 ZRAM memory compression, EarlyOOM watchdog, irqbalance, and low-latency compositor tuning keep security & OSINT workloads responsive without system lockups.'
      }
    ]
  },
  versions: [
    {
      version: 'v2.3.0',
      title: 'HoloNova Apex — CyberBrowser v2.8 WebGL2 Real 3D Earth, CyberConky v3.5 Zero-Fork [01]-[08] HUD, Tor Circuits + Proxy Bridge v3.4 & VPN/CloudWARP Hub',
      status: 'LATEST • DOWNLOAD ACTIVE',
      isLatest: true,
      summary:
        '100% pre-baked stable edition: CyberBrowser v2.8.0 & GOD\'S EYE Real 3D Earth (VirtualBox/VM WebGL2 SwiftShader fix, full-viewport unobstructed 3D globe, 0ms local GeoJSON underlay & smooth adaptive FPS), CyberConky v3.5.0 (Zero-Fork 2.25ms /proc engine, [02] TERMINAL LOGS below [01] ANONYMOUS SHIELD, exact [01]-[08] numbering & BTOP/HTOP), CYBER // ANONYMOUS MODE v3.4.0, 23 VPN/WireGuard/CloudWARP Hub v1.0.1, 60 FPS Offline Minecraft & Local Ollama AI.'
    },
    {
      version: 'v2.2.0',
      title: 'HoloNova Ultimate — CYBER // ANONYMOUS MODE, 16 Unique Wallpapers + 820 Theme-Matched HUD Icons, Built-In VS Code, Steam & Python 3.13.5',
      status: 'ARCHIVED • NOT DOWNLOADABLE',
      isLatest: false,
      summary:
        'CYBER // ANONYMOUS MODE (full IPv4 Tor + IPv6 zero-leak kill-switch + Tor DNS + authenticated NEWNYM + fingerprint shield + holographic GUI), 16-Theme Full-System Engine (15 BOM-free KDE color schemes, 16 unique wallpapers, 10 theme-matched HUD icon packs = 820 SVGs), pre-installed VS Code, Steam & Python 3.13.5, clean CyberBrowser v2.4, separated Intl WebRadio & SpoofingBrowser Holographic Tools, bulletproof CyberConky v2.5 autostart, VirtualDisplay v2.0 (WHITEHATDEV PowerShell & 4-side Dock snap), CyberKeyboard RGB v2.1 & auto-boot CyberWorld 3D. Superseded by v2.3.0.'
    },
    {
      version: 'v2.1.0',
      title: 'Apex Ultimate — SmartWatch CyberConky v2.3, Standalone RGB Keyboard, LibreOffice, Arduino, Minecraft & Full SecOps',
      status: 'ARCHIVED • NOT DOWNLOADABLE',
      isLatest: false,
      summary:
        'Full PipeWire/WirePlumber/dbus-user-session audio reliability fix, always-transparent CyberConky v2.3 with 6 SmartWatch OS clock faces, standalone native PyQt6 Floating RGB CyberKeyboard, cleaned CyberBrowser v2.2, auto-starting CyberWorld 3D, LibreOffice, Arduino/IoT, Luanti/Minecraft, Burp Suite, Nmap, SQLMap & full Kali/Parrot SecOps suite. Superseded by v2.2.0.'
    },
    {
      version: 'v2.0.1',
      title: 'Apex Turbo — Auto Audio Drivers, Right-Docked Draggable CyberConky v2.1 & Speed Boost',
      status: 'ARCHIVED • NOT DOWNLOADABLE',
      isLatest: false,
      summary:
        'Full PipeWire/PulseAudio/WirePlumber/KDE-Audio + auto PCI/USB audio driver probe, right-docked draggable CyberConky v2.1, Plasma X11 + VirtualBox guest smoothness, LZ4 ZRAM + EarlyOOM, hardened kernel sysctl, and clean left-column desktop icon layout. Superseded by v2.1.0.'
    },
    {
      version: 'v2.0.0',
      title: 'Apex Suite — Auto 1080p, Chromium, Steam, CyberCloud9, Public-CCTV & PlasmaStyle',
      status: 'ARCHIVED • NOT DOWNLOADABLE',
      isLatest: false,
      summary:
        'Introduced built-in Chromium with managed WebRadio extension, native Linux Steam (i386 + Mesa Vulkan), CyberCloud9 Linux PyQt6, CyberDeck-PUBLIC-CCTV, CyberDeckOS-PlasmaStyle, 8 Color Schemes, Animated SplashScreen, and categorized CyberDeckOS-Tools menu. Superseded by v2.0.1.'
    },
    {
      version: 'v1.1.1',
      title: 'Nexus — Obsidian-Glass Conky & 1-Click Universal GitHub Updater',
      status: 'ARCHIVED • NOT DOWNLOADABLE',
      isLatest: false,
      summary:
        'Introduced the universal 1-click GitHub sync engine (cyberdeck-update all), custom BIOS/UEFI HUD boot menus with zero upstream branding, 8-frame animated CyberDeck-Cursor, locked 38-icon CyberDeck-HUD, and whitehat / admin auto-login. Superseded by v2.0.1.'
    },
    {
      version: 'v1.0.0',
      title: 'Genesis — Hybrid BIOS + UEFI Live ISO & CyberBrowser v1',
      status: 'ARCHIVED • NOT DOWNLOADABLE',
      isLatest: false,
      summary:
        'First bootable BIOS + UEFI hybrid zstd SquashFS release (1.49 GiB) with lean KDE Plasma 6, standalone PyQt6 CyberBrowser, bundled WORLD 3D Earth, WHITEHATDEV terminal banner, and WSL2 BuildLab. Superseded by v2.0.1.'
    }
  ],
  wallpapers: [
    { badge: 'THEME 01 // DEFAULT', tag: 'CRYO CYAN', title: 'Cryo Cyan Orbital Earth', image: 'assets/image-assets/cyberdeck-wallpapers/cyberdeck-cryo-earth.jpg' },
    { badge: 'THEME 02', tag: 'EMERALD MATRIX', title: 'Emerald Matrix Radar', image: 'assets/image-assets/cyberdeck-wallpapers/cyberdeck-emerald-matrix.jpg' },
    { badge: 'THEME 03', tag: 'ULTRAVIOLET', title: 'Ultraviolet Neural Core', image: 'assets/image-assets/cyberdeck-wallpapers/cyberdeck-crimson-ultraviolet.jpg' },
    { badge: 'THEME 04', tag: 'OBSIDIAN GOLD', title: 'Obsidian Gold Stealth', image: 'assets/image-assets/cyberdeck-wallpapers/cyberdeck-obsidian-gold.jpg' },
    { badge: 'THEME 05', tag: 'CYBER CRIMSON', title: 'Cyber Crimson Horizon', image: 'assets/image-assets/cyberdeck-wallpapers/cyberdeck-cyber-crimson.jpg' },
    { badge: 'THEME 06 // DAYLIGHT LAB', tag: 'TITANIUM LIGHT', title: 'Titanium Daylight Lab', image: 'assets/image-assets/cyberdeck-wallpapers/cyberdeck-titanium-light.jpg' },
    { badge: 'THEME 07 // NEW', tag: 'NEON TOKYO', title: 'Neon Tokyo Cyber Horizon', image: 'assets/image-assets/cyberdeck-wallpapers/cyberdeck-neon-tokyo.jpg' },
    { badge: 'THEME 08 // NEW', tag: 'COBALT ORBITAL', title: 'Cobalt Orbital Station', image: 'assets/image-assets/cyberdeck-wallpapers/cyberdeck-cobalt-orbital.jpg' },
    { badge: 'THEME 09 // NEW', tag: 'SOLAR AMBER', title: 'Solar Amber Tactical Horizon', image: 'assets/image-assets/cyberdeck-wallpapers/cyberdeck-solar-amber.jpg' },
    { badge: 'SLEEP / LOCK / SDDM', tag: 'ORBITAL SHIELD', title: 'Custom Lock & Sleep Screen Shield', image: 'assets/image-assets/cyberdeck-wallpapers/cyberdeck-lockscreen-sleep.jpg' }
  ],
  installGuide: {
    vmSteps: [
      'Create a new Linux (64-bit) VM in Oracle VirtualBox and check Skip Unattended Installation.',
      'Allocate 4096 MB RAM (minimum), 2+ CPUs, 128 MB VMSVGA display, Enable EFI, Intel HD Audio enabled, NAT network, and a 32 GB VDI.',
      'Attach CyberDeckOS.iso, start the VM, and press Enter at the custom CyberDeckOS boot splash.',
      'Desktop auto-logs in at 1920×1080 with PipeWire audio & right-docked CyberConky (manual login: whitehat / admin).'
    ],
    pcSteps: [
      'Verify the downloaded ISO against its official CyberDeckOS.iso.sha256 hash.',
      'Flash onto an 8 GB+ USB drive using Rufus (DD mode), BalenaEtcher, or Ventoy.',
      'Boot your Intel or AMD Ryzen PC from USB (both UEFI and Legacy BIOS supported).',
      'Test live or double-click 12 Install CyberDeckOS on the left desktop column to install permanently with optional LUKS2 disk encryption.'
    ],
    commands: [
      'cyberdeck-update all — 1-click update of all CyberDeckOS apps, CyberConky v2.3, audio, 16 themes & packages from GitHub',
      'cyberdeck-audio-init — Re-probe audio hardware drivers & start PipeWire/WirePlumber at 85% unmuted',
      'cyberdeck-theme — Switch across all 16 themes, 15 color schemes & 10 wallpapers (CyberDeck-HUD icons & transparent CyberConky stay locked)',
      'cyberbrowser / chromium / cyberkeyboard — Launch CyberBrowser v2.2, Chromium (WebRadio), or Standalone Floating RGB CyberKeyboard',
      'anonsurf start / burpsuite / nmap / sqlmap — Launch Tor Anonsurf routing, Burp Suite Community & full White-Hat SecOps tools',
      'libreoffice / arduino / steam / cyberdeck-minecraft — Launch Office Suite, Arduino IoT IDE, Steam Gaming or Luanti/Minecraft'
    ]
  }
};

function cleanSafeAssetOrUrl(val) {
  const s = cleanStr(val, 400).replace(/\\/g, '/').replace(/^\/+/, '');
  if (!s || s.includes('..')) return '';
  if (/^assets\/(uploads|image-assets|store-assets|img)\/[a-zA-Z0-9._\/-]+\.(png|jpg|jpeg|webp|gif|svg)$/i.test(s)) {
    return s;
  }
  return cleanSafeUrl(val);
}

const EXTRA_V4_SHOWCASES = [
  {
    id: 'pulse-mobile-companion',
    code: 'CRAFT-09',
    title: 'PulseGuard Mobile Companion App',
    subtitle: 'Cross-Platform Mobile Security & Device Telemetry Application',
    category: 'mobile',
    categoryLabel: 'Mobile Applications',
    pageSection: 'gallery',
    platform: 'Android / iOS / PWA',
    status: 'RELEASE v2.0',
    publishState: 'published',
    visibility: 'visible',
    year: '2026',
    featured: true,
    blueprintType: 'hud',
    accent: 'cyan',
    summary:
      'Sleek mobile application built for real-time security alerts, network status telemetry, and encrypted device utilities with fluid 60fps HUD gestures tailored for all mobile & WearOS screens.',
    architecture:
      'Mobile-first component layout engineered for minimal battery drain, offline cache resilience, hardware-accelerated transitions, and zero invasive tracker permissions.',
    highlights: [
      'Responsive touch-ergonomic UI tuned for phones, foldables & WearOS',
      'Instant network diagnostics & encrypted local vault utilities',
      'Sub-second cold launch with zero background ad trackers',
      'Built for seamless cross-platform deployment'
    ],
    stack: ['Mobile App', 'PWA', 'JavaScript', 'Security', 'HUD UI'],
    metrics: { speed: '98%', security: '100%', stability: '97%' },
    media: [],
    links: { repo: 'https://github.com/FuturisticSoftwares', demo: 'gallery.html', store: 'store.html' }
  },
  {
    id: 'hud-stream-overlay-pack',
    code: 'CRAFT-10',
    title: 'Cybernetic HUD & Streaming Overlay Kit',
    subtitle: 'Custom Vector HUD Layouts & Live Broadcast Graphics Designs',
    category: 'graphics',
    categoryLabel: 'Graphics Designs',
    pageSection: 'gallery',
    platform: 'OBS / Twitch / Web / 8K Vector',
    status: 'DESIGN v3.0',
    publishState: 'published',
    visibility: 'visible',
    year: '2026',
    featured: true,
    blueprintType: 'prism',
    accent: 'amber',
    summary:
      'Original collection of custom HUD frames, dual-dial telemetry containers, animated webcam borders, and sci-fi streaming layouts crafted by FuturisticSoftwares for creators and developers.',
    architecture:
      'Precision vector geometry designed for crisp scaling from 1080p streams up to 4K/8K monitors with transparent alpha channels and zero pixelation.',
    highlights: [
      'Custom chamfered HUD panels, reticle dials & streaming webcam borders',
      'Pure lightweight SVG vector & high-DPI PNG master exports',
      'Compatible with OBS Studio, Streamlabs & futuristic web apps',
      'Fully customizable color profiles for Dark & Light setups'
    ],
    stack: ['Graphics Design', 'SVG Vector', 'HUD Layouts', 'Streaming UI'],
    metrics: { speed: '100%', security: '100%', stability: '99%' },
    media: [
      { id: 'hud-svg-1', kind: 'image', url: 'assets/hud-pack/main_hud_cyberpunk_overlay.svg', originalName: 'main_hud_cyberpunk_overlay.svg' },
      { id: 'hud-svg-2', kind: 'image', url: 'assets/hud-pack/heavy_container_07_dark_cyan_gauge_panel.svg', originalName: 'heavy_container_07_dark_cyan_gauge_panel.svg' }
    ],
    links: { repo: 'https://github.com/FuturisticSoftwares', demo: 'gallery.html', store: 'store.html#chrono-hud-kit' }
  }
];

export class CmsStore {
  constructor(rootDir) {
    this.rootDir = rootDir;
    const runtimeBase = process.env.FS_RUNTIME_DIR || path.join(os.homedir(), '.local', 'share', 'cyberdeck-world');
    const pickDir = (preferred, fallback) => {
      try {
        fs.mkdirSync(preferred, { recursive: true });
        fs.accessSync(preferred, fs.constants.W_OK);
        return preferred;
      } catch (_e) {
        fs.mkdirSync(fallback, { recursive: true });
        return fallback;
      }
    };
    this.dataDir = pickDir(path.join(rootDir, 'backend', 'data'), path.join(runtimeBase, 'data'));
    this.vaultHistoryDir = pickDir(path.join(rootDir, 'backend', '.vault', 'db-history'), path.join(runtimeBase, '.vault', 'db-history'));
    this.uploadsDir = pickDir(path.join(rootDir, 'assets', 'uploads'), path.join(runtimeBase, 'uploads'));
    this.dbPath = path.join(this.dataDir, 'cms-database.json');
    this.publicJsPath = path.join(rootDir, 'assets', 'data', 'cms-published.js');
    this.encryptedJsonPath = path.join(rootDir, 'assets', 'data', 'cms-encrypted.json');

    this.ensureInitialized();
  }

  loadBaselineProjects() {
    const baselineFile = path.join(this.rootDir, 'assets', 'data', 'projects.js');
    if (!fs.existsSync(baselineFile)) return [];
    try {
      const code = fs.readFileSync(baselineFile, 'utf8');
      const sandbox = { window: {} };
      vm.runInNewContext(code, sandbox, { timeout: 500 });
      return Array.isArray(sandbox.window.FS_PROJECTS) ? sandbox.window.FS_PROJECTS : [];
    } catch (_err) {
      return [];
    }
  }

  loadBaselineStore() {
    const storeFile = path.join(this.rootDir, 'assets', 'data', 'store.js');
    if (!fs.existsSync(storeFile)) return { storefronts: [], products: [] };
    try {
      const code = fs.readFileSync(storeFile, 'utf8');
      const sandbox = { window: {} };
      vm.runInNewContext(code, sandbox, { timeout: 500 });
      const data = sandbox.window.FS_STORE || {};
      return {
        storefronts: (Array.isArray(data.storefronts) ? data.storefronts : []).map((sf) => ({
          ...sf,
          visibility: sf.visibility === 'hidden' ? 'hidden' : 'visible'
        })),
        products: (Array.isArray(data.products) ? data.products : []).map((p) => ({
          ...p,
          image: p.image || '',
          visibility: p.visibility === 'hidden' ? 'hidden' : 'visible'
        }))
      };
    } catch (_err) {
      return { storefronts: [], products: [] };
    }
  }

  ensureInitialized() {
    if (fs.existsSync(this.dbPath)) {
      const existing = this.readDb();
      let dirty = false;
      if (!existing.bioData) {
        existing.bioData = structuredClone(DEFAULT_BIODATA);
        dirty = true;
      } else if (!existing.bioData.visibility) {
        existing.bioData.visibility = structuredClone(DEFAULT_BIODATA.visibility);
        dirty = true;
      } else {
        for (const k of Object.keys(DEFAULT_BIODATA.visibility)) {
          if (typeof existing.bioData.visibility[k] !== 'boolean') {
            existing.bioData.visibility[k] = DEFAULT_BIODATA.visibility[k];
            dirty = true;
          }
        }
      }
      if (!Array.isArray(existing.bioData.socialLinks)) {
        existing.bioData.socialLinks = structuredClone(DEFAULT_BIODATA.socialLinks);
        dirty = true;
      }
      if (!existing.siteContent) {
        existing.siteContent = structuredClone(DEFAULT_SITE_CONTENT);
        dirty = true;
      } else {
        if (!existing.siteContent.brand) { existing.siteContent.brand = structuredClone(DEFAULT_SITE_CONTENT.brand); dirty = true; }
        if (!existing.siteContent.footer) { existing.siteContent.footer = structuredClone(DEFAULT_SITE_CONTENT.footer); dirty = true; }
        if (!Array.isArray(existing.siteContent.socialLinks)) { existing.siteContent.socialLinks = structuredClone(DEFAULT_SITE_CONTENT.socialLinks); dirty = true; }
        if (!existing.siteContent.pages) { existing.siteContent.pages = structuredClone(DEFAULT_SITE_CONTENT.pages); dirty = true; }
      }
      if (!existing.storeCatalog || !Array.isArray(existing.storeCatalog.storefronts) || !Array.isArray(existing.storeCatalog.products)) {
        existing.storeCatalog = this.loadBaselineStore();
        dirty = true;
      }
      if (!existing.settings) existing.settings = {};
      if (!existing.settings.publicIpDisplay) {
        existing.settings.publicIpDisplay = 'full';
        dirty = true;
      }
      // Ensure new Mobile & Graphics Designs showcases exist if upgrading from v2/v3
      for (const extra of EXTRA_V4_SHOWCASES) {
        if (!existing.niches.some((n) => n.id === extra.id)) {
          existing.niches.push({
            ...extra,
            createdAt: new Date().toISOString(),
            updatedAt: new Date().toISOString()
          });
          dirty = true;
        }
      }
      if (dirty) {
        existing.schemaVersion = 4;
        this.writeDb(existing, false);
      } else {
        this.syncPublicBundle(existing);
      }
      return;
    }

    const seededNiches = [...this.loadBaselineProjects(), ...EXTRA_V4_SHOWCASES].map((item, idx) => ({
      ...item,
      pageSection: item.pageSection || 'gallery',
      publishState: 'published',
      visibility: 'visible',
      media: Array.isArray(item.media) ? item.media : [],
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
      sortOrder: idx + 1
    }));

    const initialDb = {
      schemaVersion: 4,
      updatedAt: new Date().toISOString(),
      settings: {
        theme: 'ice',
        fxMode: 'holo',
        sfxProfile: 'loud',
        sfxVolume: 0.78,
        publicIpDisplay: 'full'
      },
      bioData: structuredClone(DEFAULT_BIODATA),
      siteContent: structuredClone(DEFAULT_SITE_CONTENT),
      cyberdeckPage: structuredClone(DEFAULT_CYBERDECK_PAGE),
      storeCatalog: this.loadBaselineStore(),
      niches: seededNiches
    };

    this.writeDb(initialDb, false);
  }

  readDb() {
    const raw = fs.readFileSync(this.dbPath, 'utf8');
    return JSON.parse(raw);
  }

  writeDb(db, saveHistory = true) {
    if (saveHistory && fs.existsSync(this.dbPath)) {
      const stamp = new Date().toISOString().replace(/[:.]/g, '-');
      fs.copyFileSync(this.dbPath, path.join(this.vaultHistoryDir, `cms-db-${stamp}.json`));
      // Keep last 30 DB recovery snapshots cleanly
      const files = fs.readdirSync(this.vaultHistoryDir).sort();
      while (files.length > 30) {
        const oldest = files.shift();
        fs.unlinkSync(path.join(this.vaultHistoryDir, oldest));
      }
    }

    db.updatedAt = new Date().toISOString();
    const tmpPath = `${this.dbPath}.tmp`;
    fs.writeFileSync(tmpPath, JSON.stringify(db, null, 2), 'utf8');
    fs.renameSync(tmpPath, this.dbPath);

    this.syncPublicBundle(db);
    return db;
  }

  syncPublicBundle(db) {
    // STRICT DATA FILTERING: Only published + visible niches ever reach public JS!
    const publicNiches = (db.niches || [])
      .filter((n) => n.publishState === 'published' && n.visibility === 'visible')
      .map((n) => ({
        id: n.id,
        code: n.code,
        title: n.title,
        subtitle: n.subtitle,
        category: n.category,
        categoryLabel: n.categoryLabel,
        platform: n.platform,
        status: n.status,
        publishState: 'published',
        visibility: 'visible',
        year: n.year,
        featured: Boolean(n.featured),
        blueprintType: n.blueprintType,
        accent: n.accent,
        summary: n.summary,
        architecture: n.architecture,
        highlights: n.highlights || [],
        stack: n.stack || [],
        metrics: n.metrics || { speed: '98%', security: '100%', stability: '98%' },
        media: (n.media || []).map((m) => ({
          id: m.id,
          kind: m.kind,
          url: m.url
        })),
        links: n.links || {}
      }));

    const payload = {
      updatedAt: db.updatedAt,
      settings: {
        theme: ALLOWED_THEMES.includes(db.settings?.theme) ? db.settings.theme : 'ice',
        fxMode: ALLOWED_FX.includes(db.settings?.fxMode) ? db.settings.fxMode : 'holo',
        sfxProfile: ALLOWED_SFX.includes(db.settings?.sfxProfile) ? db.settings.sfxProfile : 'loud',
        sfxVolume: typeof db.settings?.sfxVolume === 'number'
          ? Math.max(0.1, Math.min(1, db.settings.sfxVolume))
          : 0.78,
        publicIpDisplay: db.settings?.publicIpDisplay === 'masked' ? 'masked' : 'full'
      },
      bioData: db.bioData || DEFAULT_BIODATA,
      siteContent: db.siteContent || DEFAULT_SITE_CONTENT,
      cyberdeckPage: db.cyberdeckPage || DEFAULT_CYBERDECK_PAGE,
      storeCatalog: {
        storefronts: (db.storeCatalog?.storefronts || []).filter((sf) => sf.visibility !== 'hidden'),
        products: (db.storeCatalog?.products || []).filter((p) => p.visibility !== 'hidden')
      },
      brandAds: {
        enabled: db.brandAds ? db.brandAds.enabled !== false : true,
        maxVisibleSlots: Math.max(1, Math.min(3, Number(db.brandAds?.maxVisibleSlots || 3))),
        slideRotateSec: Math.max(20, Math.min(300, Number(db.brandAds?.slideRotateSec || 60))),
        slotRotateSec: Math.max(60, Math.min(600, Number(db.brandAds?.slotRotateSec || 180))),
        showOpenPartnerSlots: db.brandAds ? db.brandAds.showOpenPartnerSlots !== false : true,
        campaigns: ((db.brandAds && Array.isArray(db.brandAds.campaigns)) ? db.brandAds.campaigns : DEFAULT_BRAND_ADS.campaigns)
          .filter((ad) => ad && ad.status === 'active')
      },
      niches: publicNiches
    };

    // Write AES-256-GCM integrity-verified envelope alongside static public payload
    const envelopeKey = 'FS-AES-256-GCM-PUBLIC-ENVELOPE-V4::FUTURISTICSOFTWARES';
    const encryptedEnvelope = encryptAes256GcmPayload(payload, envelopeKey);
    try {
      const tmpEnc = `${this.encryptedJsonPath}.tmp`;
      fs.writeFileSync(tmpEnc, JSON.stringify(encryptedEnvelope, null, 2), 'utf8');
      fs.renameSync(tmpEnc, this.encryptedJsonPath);

      const jsOutput = [
        '/* ============================================================================',
        ' * FuturisticSoftwares — Auto-Synced Public CMS State (AES-256-GCM Envelope)',
        ' * Generated strictly from published & visible niches by Secured Admin CMS.',
        ' * Contains ZERO drafts, ZERO hidden items, ZERO admin emails, ZERO secrets.',
        ' * ============================================================================ */',
        '(function initPublishedCms(global) {',
        "  'use strict';",
        `  global.FS_CMS_ENVELOPE = ${JSON.stringify(encryptedEnvelope)};`,
        `  global.FS_CMS_PUBLISHED = ${JSON.stringify(payload, null, 2)};`,
        '})(window);',
        ''
      ].join('\n');

      const tmpJs = `${this.publicJsPath}.tmp`;
      fs.writeFileSync(tmpJs, jsOutput, 'utf8');
      fs.renameSync(tmpJs, this.publicJsPath);
    } catch (_e) {
      // Read-only /opt install: serve existing bundled cms-published.js without crashing
    }
  }

  normalizeNicheInput(input, existing = null) {
    const title = cleanStr(input.title ?? existing?.title, 110);
    if (!title || title.length < 2) {
      throw new Error('Content niche title must be at least 2 characters.');
    }

    const categoryRaw = cleanStr(input.category ?? existing?.category ?? 'webapp', 30).toLowerCase();
    const category = Object.prototype.hasOwnProperty.call(CATEGORY_LABELS, categoryRaw) ? categoryRaw : 'custom';
    const categoryLabel = cleanStr(input.categoryLabel, 40) || CATEGORY_LABELS[category];

    const publishState = input.publishState === 'draft'
      ? 'draft'
      : (input.publishState === 'published' ? 'published' : (existing?.publishState || 'draft'));

    const visibility = input.visibility === 'hidden'
      ? 'hidden'
      : (input.visibility === 'visible' ? 'visible' : (existing?.visibility || 'visible'));

    const blueprintRaw = cleanStr(input.blueprintType ?? existing?.blueprintType ?? 'hud', 20).toLowerCase();
    const blueprintType = ALLOWED_BLUEPRINTS.includes(blueprintRaw) ? blueprintRaw : 'hud';

    const accentRaw = cleanStr(input.accent ?? existing?.accent ?? 'cyan', 20).toLowerCase();
    const accent = ALLOWED_ACCENTS.includes(accentRaw) ? accentRaw : 'cyan';

    const parseHighlights = (val, fallback) => {
      if (Array.isArray(val)) return val.map((x) => cleanStr(x, 220)).filter(Boolean).slice(0, 12);
      if (typeof val === 'string') {
        return val.split(/\r?\n/).map((x) => cleanStr(x, 220)).filter(Boolean).slice(0, 12);
      }
      return fallback || [];
    };

    const parseTags = (val, fallback) => {
      if (Array.isArray(val)) return val.map((x) => cleanStr(x, 48)).filter(Boolean).slice(0, 14);
      if (typeof val === 'string') {
        return val.split(/\r?\n|,/).map((x) => cleanStr(x, 48)).filter(Boolean).slice(0, 14);
      }
      return fallback || [];
    };

    const slug = title
      .toLowerCase()
      .replace(/[^a-z0-9]+/g, '-')
      .replace(/^-+|-+$/g, '')
      .slice(0, 48) || `niche-${crypto.randomBytes(3).toString('hex')}`;

    const pageRaw = cleanStr(input.pageSection ?? existing?.pageSection ?? 'gallery', 24).toLowerCase();
    const pageSection = ALLOWED_PAGE_SECTIONS.includes(pageRaw) ? pageRaw : 'gallery';

    return {
      id: existing ? existing.id : `${slug}-${crypto.randomBytes(2).toString('hex')}`,
      code: cleanStr(input.code ?? existing?.code ?? `CRAFT-${crypto.randomInt(10, 99)}`, 24).toUpperCase(),
      title,
      subtitle: cleanStr(input.subtitle ?? existing?.subtitle ?? '', 140),
      category,
      categoryLabel,
      pageSection,
      platform: cleanStr(input.platform ?? existing?.platform ?? 'Web / Software', 60),
      status: cleanStr(input.status ?? existing?.status ?? 'RELEASE v1.0', 32).toUpperCase(),
      publishState,
      visibility,
      year: cleanStr(input.year ?? existing?.year ?? String(new Date().getFullYear()), 8),
      featured: Boolean(input.featured ?? existing?.featured ?? false),
      blueprintType,
      accent,
      summary: cleanStr(input.summary ?? existing?.summary ?? '', 900),
      architecture: cleanStr(input.architecture ?? existing?.architecture ?? '', 1400),
      highlights: parseHighlights(input.highlights, existing?.highlights),
      stack: parseTags(input.stack, existing?.stack),
      metrics: {
        speed: cleanStr(input.metrics?.speed ?? existing?.metrics?.speed ?? '98%', 8),
        security: cleanStr(input.metrics?.security ?? existing?.metrics?.security ?? '100%', 8),
        stability: cleanStr(input.metrics?.stability ?? existing?.metrics?.stability ?? '98%', 8)
      },
      media: existing?.media || [],
      links: {
        repo: cleanSafeUrl(input.links?.repo ?? existing?.links?.repo ?? 'https://github.com/FuturisticSoftwares'),
        demo: cleanSafeUrl(input.links?.demo ?? existing?.links?.demo ?? 'gallery.html'),
        store: cleanSafeUrl(input.links?.store ?? existing?.links?.store ?? 'store.html')
      },
      createdAt: existing?.createdAt || new Date().toISOString(),
      updatedAt: new Date().toISOString()
    };
  }

  createNiche(input) {
    const db = this.readDb();
    const niche = this.normalizeNicheInput(input, null);
    db.niches.unshift(niche);
    this.writeDb(db, true);
    return niche;
  }

  updateNiche(id, patch) {
    const db = this.readDb();
    const idx = db.niches.findIndex((n) => n.id === id);
    if (idx === -1) return null;
    const updated = this.normalizeNicheInput(patch, db.niches[idx]);
    db.niches[idx] = updated;
    this.writeDb(db, true);
    return updated;
  }

  deleteNiche(id) {
    const db = this.readDb();
    const idx = db.niches.findIndex((n) => n.id === id);
    if (idx === -1) return false;
    const [removed] = db.niches.splice(idx, 1);
    // Safely remove uploaded media files belonging to removed niche
    for (const m of removed.media || []) {
      if (m.filename) {
        const target = path.join(this.uploadsDir, path.basename(m.filename));
        if (fs.existsSync(target)) {
          try { fs.unlinkSync(target); } catch (_e) { /* ignore */ }
        }
      }
    }
    this.writeDb(db, true);
    return true;
  }

  reorderNiche(id, direction) {
    const db = this.readDb();
    const idx = db.niches.findIndex((n) => n.id === id);
    if (idx === -1) return false;
    const targetIdx = direction === 'up' ? idx - 1 : idx + 1;
    if (targetIdx < 0 || targetIdx >= db.niches.length) return true;
    const [moved] = db.niches.splice(idx, 1);
    db.niches.splice(targetIdx, 0, moved);
    this.writeDb(db, false);
    return true;
  }

  duplicateNiche(id) {
    const db = this.readDb();
    const orig = db.niches.find((n) => n.id === id);
    if (!orig) return null;
    const copy = structuredClone(orig);
    copy.id = `${orig.id.slice(0, 36)}-${crypto.randomBytes(2).toString('hex')}`;
    copy.code = cleanStr(`${orig.code}-COPY`, 24);
    copy.title = cleanStr(`${orig.title} (Copy)`, 110);
    copy.publishState = 'draft';
    copy.media = [];
    copy.createdAt = new Date().toISOString();
    copy.updatedAt = copy.createdAt;
    db.niches.unshift(copy);
    this.writeDb(db, true);
    return copy;
  }

  setCoverMedia(id, mediaId) {
    const db = this.readDb();
    const niche = db.niches.find((n) => n.id === id);
    if (!niche || !Array.isArray(niche.media)) return false;
    const idx = niche.media.findIndex((m) => m.id === mediaId);
    if (idx === -1) return false;
    if (idx > 0) {
      const [chosen] = niche.media.splice(idx, 1);
      niche.media.unshift(chosen);
      niche.updatedAt = new Date().toISOString();
      this.writeDb(db, false);
    }
    return true;
  }

  /* ---------- Storefront Channels & Store Products Full CRUD ---------- */
  normalizeStorefront(input, existing = null) {
    const name = cleanStr(input.name ?? existing?.name, 80);
    if (!name || name.length < 2) throw new Error('Storefront name must be at least 2 characters.');
    const slug = name.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '').slice(0, 36) || 'store';
    return {
      id: existing ? existing.id : `${slug}-${crypto.randomBytes(2).toString('hex')}`,
      badge: cleanStr(input.badge ?? existing?.badge ?? 'OFFICIAL CHANNEL', 36).toUpperCase(),
      name,
      subtitle: cleanStr(input.subtitle ?? existing?.subtitle ?? '', 120),
      status: cleanStr(input.status ?? existing?.status ?? 'VERIFIED STOREFRONT', 32).toUpperCase(),
      description: cleanStr(input.description ?? existing?.description ?? '', 500),
      url: cleanSafeUrl(input.url ?? existing?.url ?? 'https://github.com/FuturisticSoftwares') || 'https://github.com/FuturisticSoftwares',
      ctaLabel: cleanStr(input.ctaLabel ?? existing?.ctaLabel ?? 'Open Storefront', 48),
      category: cleanStr(input.category ?? existing?.category ?? 'software', 24).toLowerCase(),
      visibility: input.visibility === 'hidden' ? 'hidden' : (input.visibility === 'visible' ? 'visible' : (existing?.visibility || 'visible'))
    };
  }

  createStorefront(input) {
    const db = this.readDb();
    if (!db.storeCatalog) db.storeCatalog = { storefronts: [], products: [] };
    const sf = this.normalizeStorefront(input, null);
    db.storeCatalog.storefronts.push(sf);
    this.writeDb(db, true);
    return sf;
  }

  updateStorefront(id, patch) {
    const db = this.readDb();
    if (!db.storeCatalog) return null;
    const idx = db.storeCatalog.storefronts.findIndex((s) => s.id === id);
    if (idx === -1) return null;
    const updated = this.normalizeStorefront(patch, db.storeCatalog.storefronts[idx]);
    db.storeCatalog.storefronts[idx] = updated;
    this.writeDb(db, true);
    return updated;
  }

  deleteStorefront(id) {
    const db = this.readDb();
    if (!db.storeCatalog) return false;
    const idx = db.storeCatalog.storefronts.findIndex((s) => s.id === id);
    if (idx === -1) return false;
    db.storeCatalog.storefronts.splice(idx, 1);
    this.writeDb(db, true);
    return true;
  }

  normalizeProduct(input, existing = null) {
    const name = cleanStr(input.name ?? existing?.name, 100);
    if (!name || name.length < 2) throw new Error('Product name must be at least 2 characters.');
    const slug = name.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '').slice(0, 36) || 'item';
    const allowedStoreCats = ['software', 'kits', 'templates', 'extensions', 'support', 'mobile', 'graphics'];
    const catRaw = cleanStr(input.category ?? existing?.category ?? 'software', 24).toLowerCase();
    const category = allowedStoreCats.includes(catRaw) ? catRaw : 'software';
    const rawFeatures = input.features ?? existing?.features ?? [];
    const features = Array.isArray(rawFeatures)
      ? rawFeatures.map((x) => cleanStr(x, 180)).filter(Boolean).slice(0, 10)
      : String(rawFeatures).split(/\r?\n/).map((x) => cleanStr(x, 180)).filter(Boolean).slice(0, 10);
    const storeUrl = cleanSafeUrl(input.storeUrl ?? existing?.storeUrl ?? 'store.html') || 'store.html';
    return {
      id: existing ? existing.id : `${slug}-${crypto.randomBytes(2).toString('hex')}`,
      sku: cleanStr(input.sku ?? existing?.sku ?? `FS-SKU-${crypto.randomInt(100, 999)}`, 24).toUpperCase(),
      name,
      category,
      categoryLabel: cleanStr(input.categoryLabel ?? existing?.categoryLabel ?? category.toUpperCase(), 40),
      tier: cleanStr(input.tier ?? existing?.tier ?? 'Standard / Pro License', 64),
      priceLabel: cleanStr(input.priceLabel ?? existing?.priceLabel ?? 'Pro Edition', 32),
      delivery: cleanStr(input.delivery ?? existing?.delivery ?? 'Instant Digital Download', 80),
      summary: cleanStr(input.summary ?? existing?.summary ?? '', 600),
      features,
      storeUrl,
      storeName: cleanStr(input.storeName ?? existing?.storeName ?? 'Official Store', 48),
      isInternal: !storeUrl.startsWith('http'),
      image: existing?.image || '',
      visibility: input.visibility === 'hidden' ? 'hidden' : (input.visibility === 'visible' ? 'visible' : (existing?.visibility || 'visible'))
    };
  }

  createProduct(input) {
    const db = this.readDb();
    if (!db.storeCatalog) db.storeCatalog = { storefronts: [], products: [] };
    const prod = this.normalizeProduct(input, null);
    db.storeCatalog.products.unshift(prod);
    this.writeDb(db, true);
    return prod;
  }

  updateProduct(id, patch) {
    const db = this.readDb();
    if (!db.storeCatalog) return null;
    const idx = db.storeCatalog.products.findIndex((p) => p.id === id);
    if (idx === -1) return null;
    const updated = this.normalizeProduct(patch, db.storeCatalog.products[idx]);
    db.storeCatalog.products[idx] = updated;
    this.writeDb(db, true);
    return updated;
  }

  deleteProduct(id) {
    const db = this.readDb();
    if (!db.storeCatalog) return false;
    const idx = db.storeCatalog.products.findIndex((p) => p.id === id);
    if (idx === -1) return false;
    const [removed] = db.storeCatalog.products.splice(idx, 1);
    if (removed.image && removed.image.startsWith('assets/uploads/')) {
      const target = path.join(this.uploadsDir, path.basename(removed.image));
      if (fs.existsSync(target)) { try { fs.unlinkSync(target); } catch (_e) { /* ignore */ } }
    }
    this.writeDb(db, true);
    return true;
  }

  setProductImage(id, relativeUrl) {
    const db = this.readDb();
    if (!db.storeCatalog) return null;
    const prod = db.storeCatalog.products.find((p) => p.id === id);
    if (!prod) return null;
    if (prod.image && prod.image.startsWith('assets/uploads/') && prod.image !== relativeUrl) {
      const oldPath = path.join(this.uploadsDir, path.basename(prod.image));
      if (fs.existsSync(oldPath)) { try { fs.unlinkSync(oldPath); } catch (_e) { /* ignore */ } }
    }
    prod.image = relativeUrl;
    this.writeDb(db, true);
    return prod;
  }

  attachMedia(id, mediaRecord) {
    const db = this.readDb();
    const niche = db.niches.find((n) => n.id === id);
    if (!niche) return null;
    if (!Array.isArray(niche.media)) niche.media = [];
    niche.media.push(mediaRecord);
    niche.updatedAt = new Date().toISOString();
    this.writeDb(db, true);
    return mediaRecord;
  }

  removeMedia(id, mediaId) {
    const db = this.readDb();
    const niche = db.niches.find((n) => n.id === id);
    if (!niche || !Array.isArray(niche.media)) return false;
    const idx = niche.media.findIndex((m) => m.id === mediaId);
    if (idx === -1) return false;
    const [removed] = niche.media.splice(idx, 1);
    if (removed.filename) {
      const target = path.join(this.uploadsDir, path.basename(removed.filename));
      if (fs.existsSync(target)) {
        try { fs.unlinkSync(target); } catch (_e) { /* ignore */ }
      }
    }
    niche.updatedAt = new Date().toISOString();
    this.writeDb(db, true);
    return true;
  }

  updateSettings(patch) {
    const db = this.readDb();
    const next = { ...db.settings };
    if (patch.theme && ALLOWED_THEMES.includes(patch.theme)) next.theme = patch.theme;
    if (patch.fxMode && ALLOWED_FX.includes(patch.fxMode)) next.fxMode = patch.fxMode;
    if (patch.sfxProfile && ALLOWED_SFX.includes(patch.sfxProfile)) next.sfxProfile = patch.sfxProfile;
    if (typeof patch.sfxVolume === 'number' && !Number.isNaN(patch.sfxVolume)) {
      next.sfxVolume = Math.max(0.15, Math.min(1, Number(patch.sfxVolume)));
    }
    if (patch.publicIpDisplay === 'full' || patch.publicIpDisplay === 'masked') {
      next.publicIpDisplay = patch.publicIpDisplay;
    }
    db.settings = next;
    this.writeDb(db, true);
    return next;
  }

  updateBioData(patch) {
    const db = this.readDb();
    const cur = db.bioData || structuredClone(DEFAULT_BIODATA);
    const curVis = { ...DEFAULT_BIODATA.visibility, ...(cur.visibility || {}) };
    const nextVis = { ...curVis };
    if (patch.visibility && typeof patch.visibility === 'object') {
      for (const k of Object.keys(DEFAULT_BIODATA.visibility)) {
        if (typeof patch.visibility[k] === 'boolean') {
          nextVis[k] = patch.visibility[k];
        }
      }
    }
    const updated = {
      ...cur,
      fullName: cleanStr(patch.fullName ?? cur.fullName, 80),
      alias: cleanStr(patch.alias ?? cur.alias, 80),
      unit: cleanStr(patch.unit ?? cur.unit, 100),
      brand: cleanStr(patch.brand ?? cur.brand, 80),
      role: cleanStr(patch.role ?? cur.role, 140),
      location: cleanStr(patch.location ?? cur.location, 80),
      clearance: cleanStr(patch.clearance ?? cur.clearance, 80),
      bioSummary: cleanStr(patch.bioSummary ?? cur.bioSummary, 1000),
      skills: Array.isArray(patch.skills)
        ? patch.skills
            .map((s) => ({
              label: cleanStr(s.label, 80),
              pct: Math.max(5, Math.min(100, Math.round(Number(s.pct) || 85)))
            }))
            .filter((s) => s.label)
            .slice(0, 8)
        : cur.skills,
      media: cur.media || { avatar: '', fullBody: '', handprint: '', fingerprint: '', eyeIris: '' },
      visibility: nextVis,
      socialLinks: Array.isArray(patch.socialLinks)
        ? sanitizeSocialLinksList(patch.socialLinks)
        : (Array.isArray(cur.socialLinks) ? cur.socialLinks : structuredClone(DEFAULT_BIODATA.socialLinks))
    };
    db.bioData = updated;
    // Keep BIO DATA social media icons/logos 100% synced 1-to-1 with Site Footer social icons across ALL pages!
    if (!db.siteContent) db.siteContent = structuredClone(DEFAULT_SITE_CONTENT);
    db.siteContent.socialLinks = structuredClone(updated.socialLinks);
    this.writeDb(db, true);
    return updated;
  }

  updateSiteContent(patch) {
    const db = this.readDb();
    const cur = db.siteContent || structuredClone(DEFAULT_SITE_CONTENT);
    const nextBrand = {
      name: cleanStr(patch.brand?.name ?? cur.brand?.name ?? DEFAULT_SITE_CONTENT.brand.name, 64),
      subtitle: cleanStr(patch.brand?.subtitle ?? cur.brand?.subtitle ?? DEFAULT_SITE_CONTENT.brand.subtitle, 64),
      shieldLabel: cleanStr(patch.brand?.shieldLabel ?? cur.brand?.shieldLabel ?? DEFAULT_SITE_CONTENT.brand.shieldLabel, 48),
      nodeTag: cleanStr(patch.brand?.nodeTag ?? cur.brand?.nodeTag ?? DEFAULT_SITE_CONTENT.brand.nodeTag, 64)
    };
    const nextFooter = {
      description: cleanStr(patch.footer?.description ?? cur.footer?.description ?? DEFAULT_SITE_CONTENT.footer.description, 420),
      copyright: cleanStr(patch.footer?.copyright ?? cur.footer?.copyright ?? DEFAULT_SITE_CONTENT.footer.copyright, 220),
      buildTag: cleanStr(patch.footer?.buildTag ?? cur.footer?.buildTag ?? DEFAULT_SITE_CONTENT.footer.buildTag, 100)
    };
    const nextSocials = Array.isArray(patch.socialLinks)
      ? sanitizeSocialLinksList(patch.socialLinks)
      : (Array.isArray(cur.socialLinks) ? cur.socialLinks : structuredClone(DEFAULT_SITE_CONTENT.socialLinks));

    const nextPages = { ...structuredClone(DEFAULT_SITE_CONTENT.pages), ...(cur.pages || {}) };
    if (patch.pages && typeof patch.pages === 'object') {
      for (const key of Object.keys(DEFAULT_SITE_CONTENT.pages)) {
        if (patch.pages[key] && typeof patch.pages[key] === 'object') {
          const pIn = patch.pages[key];
          const pCur = nextPages[key] || DEFAULT_SITE_CONTENT.pages[key];
          nextPages[key] = {
            ...pCur,
            eyebrow: cleanStr(pIn.eyebrow ?? pCur.eyebrow, 160),
            headline: cleanStr(pIn.headline ?? pCur.headline, 160),
            headlineAccent: cleanStr(pIn.headlineAccent ?? pCur.headlineAccent ?? '', 160),
            description: cleanStr(pIn.description ?? pCur.description, 950),
            ...(pCur.ctaHeadline !== undefined ? { ctaHeadline: cleanStr(pIn.ctaHeadline ?? pCur.ctaHeadline, 140) } : {}),
            ...(pCur.ctaText !== undefined ? { ctaText: cleanStr(pIn.ctaText ?? pCur.ctaText, 500) } : {})
          };
        }
      }
    }

    db.siteContent = {
      brand: nextBrand,
      footer: nextFooter,
      socialLinks: nextSocials,
      pages: nextPages
    };
    // Keep Site Footer social media icons/logos 100% synced 1-to-1 with About BIO DATA social icons!
    if (!db.bioData) db.bioData = structuredClone(DEFAULT_BIODATA);
    db.bioData.socialLinks = structuredClone(nextSocials);
    this.writeDb(db, true);
    return db.siteContent;
  }

  setBioMediaSlot(slot, relativeUrl) {
    const allowedSlots = ['avatar', 'fullBody', 'handprint', 'fingerprint', 'eyeIris'];
    if (!allowedSlots.includes(slot)) throw new Error('Invalid biometric slot.');
    const db = this.readDb();
    if (!db.bioData) db.bioData = structuredClone(DEFAULT_BIODATA);
    if (!db.bioData.media) db.bioData.media = { avatar: '', fullBody: '', handprint: '', fingerprint: '', eyeIris: '' };
    db.bioData.media[slot] = relativeUrl;
    this.writeDb(db, true);
    return db.bioData;
  }

  getCyberdeckPage() {
    const db = this.readDb();
    return db.cyberdeckPage || structuredClone(DEFAULT_CYBERDECK_PAGE);
  }

  updateCyberdeckPage(patch) {
    const db = this.readDb();
    const cur = db.cyberdeckPage || structuredClone(DEFAULT_CYBERDECK_PAGE);
    const p = patch && typeof patch === 'object' ? patch : {};

    const nextHero = {
      eyebrow: cleanStr(p.hero?.eyebrow ?? cur.hero?.eyebrow ?? DEFAULT_CYBERDECK_PAGE.hero.eyebrow, 180),
      headline: cleanStr(p.hero?.headline ?? cur.hero?.headline ?? DEFAULT_CYBERDECK_PAGE.hero.headline, 120),
      headlineAccent: cleanStr(p.hero?.headlineAccent ?? cur.hero?.headlineAccent ?? DEFAULT_CYBERDECK_PAGE.hero.headlineAccent, 120),
      description: cleanStr(p.hero?.description ?? cur.hero?.description ?? DEFAULT_CYBERDECK_PAGE.hero.description, 1200),
      downloadUrl: cleanSafeUrl(p.hero?.downloadUrl ?? cur.hero?.downloadUrl ?? DEFAULT_CYBERDECK_PAGE.hero.downloadUrl) || DEFAULT_CYBERDECK_PAGE.hero.downloadUrl,
      downloadLabel: cleanStr(p.hero?.downloadLabel ?? cur.hero?.downloadLabel ?? DEFAULT_CYBERDECK_PAGE.hero.downloadLabel, 80),
      repoUrl: cleanSafeUrl(p.hero?.repoUrl ?? cur.hero?.repoUrl ?? DEFAULT_CYBERDECK_PAGE.hero.repoUrl) || DEFAULT_CYBERDECK_PAGE.hero.repoUrl,
      repoLabel: cleanStr(p.hero?.repoLabel ?? cur.hero?.repoLabel ?? DEFAULT_CYBERDECK_PAGE.hero.repoLabel, 64),
      guideLabel: cleanStr(p.hero?.guideLabel ?? cur.hero?.guideLabel ?? DEFAULT_CYBERDECK_PAGE.hero.guideLabel, 64)
    };

    const nextLatest = {
      version: cleanStr(p.latestRelease?.version ?? cur.latestRelease?.version ?? DEFAULT_CYBERDECK_PAGE.latestRelease.version, 32),
      codename: cleanStr(p.latestRelease?.codename ?? cur.latestRelease?.codename ?? DEFAULT_CYBERDECK_PAGE.latestRelease.codename, 48),
      sizeLabel: cleanStr(p.latestRelease?.sizeLabel ?? cur.latestRelease?.sizeLabel ?? DEFAULT_CYBERDECK_PAGE.latestRelease.sizeLabel, 96),
      sha256: cleanStr(p.latestRelease?.sha256 ?? cur.latestRelease?.sha256 ?? DEFAULT_CYBERDECK_PAGE.latestRelease.sha256, 128),
      summary: cleanStr(p.latestRelease?.summary ?? cur.latestRelease?.summary ?? DEFAULT_CYBERDECK_PAGE.latestRelease.summary, 1400),
      downloadUrl: cleanSafeUrl(p.latestRelease?.downloadUrl ?? cur.latestRelease?.downloadUrl ?? nextHero.downloadUrl) || nextHero.downloadUrl,
      downloadLabel: cleanStr(p.latestRelease?.downloadLabel ?? cur.latestRelease?.downloadLabel ?? DEFAULT_CYBERDECK_PAGE.latestRelease.downloadLabel, 80),
      verifyUrl: cleanSafeUrl(p.latestRelease?.verifyUrl ?? cur.latestRelease?.verifyUrl ?? nextHero.repoUrl) || nextHero.repoUrl,
      verifyLabel: cleanStr(p.latestRelease?.verifyLabel ?? cur.latestRelease?.verifyLabel ?? DEFAULT_CYBERDECK_PAGE.latestRelease.verifyLabel, 64)
    };

    const nextMission = {
      eyebrow: cleanStr(p.mission?.eyebrow ?? cur.mission?.eyebrow ?? DEFAULT_CYBERDECK_PAGE.mission.eyebrow, 140),
      heading: cleanStr(p.mission?.heading ?? cur.mission?.heading ?? DEFAULT_CYBERDECK_PAGE.mission.heading, 160),
      description: cleanStr(p.mission?.description ?? cur.mission?.description ?? DEFAULT_CYBERDECK_PAGE.mission.description, 800),
      badge: cleanStr(p.mission?.badge ?? cur.mission?.badge ?? DEFAULT_CYBERDECK_PAGE.mission.badge, 80)
    };

    const nextSecurity = {
      eyebrow: cleanStr(p.security?.eyebrow ?? cur.security?.eyebrow ?? DEFAULT_CYBERDECK_PAGE.security.eyebrow, 140),
      heading: cleanStr(p.security?.heading ?? cur.security?.heading ?? DEFAULT_CYBERDECK_PAGE.security.heading, 160),
      description: cleanStr(p.security?.description ?? cur.security?.description ?? DEFAULT_CYBERDECK_PAGE.security.description, 800),
      badge: cleanStr(p.security?.badge ?? cur.security?.badge ?? DEFAULT_CYBERDECK_PAGE.security.badge, 80),
      pillars: Array.isArray(p.security?.pillars) && p.security.pillars.length
        ? p.security.pillars
            .map((x) => ({
              code: cleanStr(x?.code, 64),
              tag: cleanStr(x?.tag, 36),
              title: cleanStr(x?.title, 110),
              body: cleanStr(x?.body, 520)
            }))
            .filter((x) => x.title && x.body)
            .slice(0, 12)
        : (cur.security?.pillars || DEFAULT_CYBERDECK_PAGE.security.pillars)
    };

    const nextVersions = Array.isArray(p.versions) && p.versions.length
      ? p.versions
          .map((v, idx) => ({
            version: cleanStr(v?.version, 32),
            title: cleanStr(v?.title, 140),
            status: idx === 0 ? 'LATEST • DOWNLOAD ACTIVE' : 'ARCHIVED • NOT DOWNLOADABLE',
            isLatest: idx === 0,
            summary: cleanStr(v?.summary, 700)
          }))
          .filter((v) => v.version && v.title)
          .slice(0, 20)
      : (cur.versions || DEFAULT_CYBERDECK_PAGE.versions);

    const nextWallpapers = Array.isArray(p.wallpapers) && p.wallpapers.length
      ? p.wallpapers
          .map((w) => ({
            badge: cleanStr(w?.badge || 'THEME', 48),
            tag: cleanStr(w?.tag || 'CYBERDECK', 36),
            title: cleanStr(w?.title, 100),
            image: cleanSafeAssetOrUrl(w?.image || '')
          }))
          .filter((w) => w.title && w.image)
          .slice(0, 24)
      : (cur.wallpapers || DEFAULT_CYBERDECK_PAGE.wallpapers);

    const parseLines = (val, fallback, maxLen = 280) => {
      if (Array.isArray(val)) return val.map((x) => cleanStr(x, maxLen)).filter(Boolean).slice(0, 14);
      if (typeof val === 'string') return val.split(/\r?\n/).map((x) => cleanStr(x, maxLen)).filter(Boolean).slice(0, 14);
      return fallback;
    };

    const nextInstall = {
      vmSteps: parseLines(p.installGuide?.vmSteps, cur.installGuide?.vmSteps || DEFAULT_CYBERDECK_PAGE.installGuide.vmSteps),
      pcSteps: parseLines(p.installGuide?.pcSteps, cur.installGuide?.pcSteps || DEFAULT_CYBERDECK_PAGE.installGuide.pcSteps),
      commands: parseLines(p.installGuide?.commands, cur.installGuide?.commands || DEFAULT_CYBERDECK_PAGE.installGuide.commands)
    };

    db.cyberdeckPage = {
      topbarTag: cleanStr(p.topbarTag ?? cur.topbarTag ?? DEFAULT_CYBERDECK_PAGE.topbarTag, 64),
      hero: nextHero,
      latestRelease: nextLatest,
      mission: nextMission,
      security: nextSecurity,
      versions: nextVersions,
      wallpapers: nextWallpapers,
      installGuide: nextInstall
    };

    // Keep siteContent.pages.cyberdeckos synced with hero text
    if (!db.siteContent) db.siteContent = structuredClone(DEFAULT_SITE_CONTENT);
    if (!db.siteContent.pages) db.siteContent.pages = structuredClone(DEFAULT_SITE_CONTENT.pages);
    db.siteContent.pages.cyberdeckos = {
      eyebrow: nextHero.eyebrow,
      headline: nextHero.headline,
      headlineAccent: nextHero.headlineAccent,
      description: nextHero.description
    };

    this.writeDb(db, true);
    return db.cyberdeckPage;
  }

  /* ---------- Dynamic Brand Advertisements & Sponsorship Manager ---------- */
  getBrandAds() {
    const db = this.readDb();
    if (!db.brandAds || !Array.isArray(db.brandAds.campaigns)) {
      return structuredClone(DEFAULT_BRAND_ADS);
    }
    return {
      enabled: db.brandAds.enabled !== false,
      maxVisibleSlots: Math.max(1, Math.min(3, Number(db.brandAds.maxVisibleSlots || 3))),
      slideRotateSec: Math.max(20, Math.min(300, Number(db.brandAds.slideRotateSec || 60))),
      slotRotateSec: Math.max(60, Math.min(600, Number(db.brandAds.slotRotateSec || 180))),
      showOpenPartnerSlots: db.brandAds.showOpenPartnerSlots !== false,
      campaigns: db.brandAds.campaigns
    };
  }

  updateBrandAdsSettings(patch) {
    const db = this.readDb();
    const cur = this.getBrandAds();
    const p = patch && typeof patch === 'object' ? patch : {};
    db.brandAds = {
      enabled: p.enabled !== undefined ? Boolean(p.enabled) : cur.enabled,
      maxVisibleSlots: Math.max(1, Math.min(3, Number(p.maxVisibleSlots ?? cur.maxVisibleSlots ?? 3))),
      slideRotateSec: Math.max(20, Math.min(300, Number(p.slideRotateSec ?? cur.slideRotateSec ?? 60))),
      slotRotateSec: Math.max(60, Math.min(600, Number(p.slotRotateSec ?? cur.slotRotateSec ?? 180))),
      showOpenPartnerSlots: p.showOpenPartnerSlots !== undefined ? Boolean(p.showOpenPartnerSlots) : cur.showOpenPartnerSlots,
      campaigns: cur.campaigns
    };
    this.writeDb(db, true);
    return db.brandAds;
  }

  normalizeBrandAdInput(input, existing = null) {
    const brandName = cleanStr(input.brandName ?? existing?.brandName, 80);
    if (!brandName || brandName.length < 2) throw new Error('Brand / Company name must be at least 2 characters.');
    const headline = cleanStr(input.headline ?? existing?.headline, 140);
    if (!headline || headline.length < 3) throw new Error('Ad headline must be at least 3 characters.');

    let rawDest = cleanStr(input.destinationUrl ?? existing?.destinationUrl ?? '', 500);
    if (rawDest && !/^[a-zA-Z][a-zA-Z0-9+.-]*:/.test(rawDest) && /^[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}(\/.*)?$/.test(rawDest)) {
      rawDest = `https://${rawDest}`;
    }
    const destinationUrl = cleanSafeUrl(rawDest);
    if (!destinationUrl || !/^https?:\/\//i.test(destinationUrl)) {
      throw new Error('Destination URL must be a valid https:// or http:// link.');
    }

    const allowedSizes = ['auto', 'leaderboard', 'carousel', 'card'];
    const rawSize = cleanStr(input.placementSize ?? existing?.placementSize ?? 'auto', 20).toLowerCase();
    const placementSize = allowedSizes.includes(rawSize) ? rawSize : 'auto';
    const allowedAccents = ['cyan', 'emerald', 'amber', 'magenta'];
    const rawAccent = cleanStr(input.accent ?? existing?.accent ?? 'cyan', 20).toLowerCase();
    const accent = allowedAccents.includes(rawAccent) ? rawAccent : 'cyan';

    const cleanMedia = (val, fallback) => {
      const s = cleanStr(val ?? fallback ?? '', 320);
      if (!s) return '';
      if (/^assets\/[a-zA-Z0-9._/-]+\.(?:png|jpe?g|webp|gif|svg)$/i.test(s)) return s;
      const up = cleanSafeUploadPath(s);
      if (up) return up;
      const u = cleanSafeUrl(s);
      return u && /^https?:\/\//i.test(u) ? u : '';
    };

    const slug = brandName.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '').slice(0, 32) || 'brand';
    return {
      id: existing ? existing.id : `ad-${slug}-${crypto.randomBytes(3).toString('hex')}`,
      brandName,
      headline,
      description: cleanStr(input.description ?? existing?.description ?? '', 260),
      ctaLabel: cleanStr(input.ctaLabel ?? existing?.ctaLabel ?? 'Visit Website ↗', 40) || 'Visit Website ↗',
      destinationUrl,
      logoUrl: cleanMedia(input.logoUrl, existing?.logoUrl),
      bannerUrl: cleanMedia(input.bannerUrl, existing?.bannerUrl),
      placementSize,
      accent,
      status: (input.status ?? existing?.status) === 'paused' ? 'paused' : 'active',
      tier: cleanStr(input.tier ?? existing?.tier ?? 'Brand Partner', 36) || 'Brand Partner',
      isHouseSlot: Boolean(input.isHouseSlot ?? existing?.isHouseSlot ?? false),
      weight: Math.max(1, Math.min(10, Number(input.weight ?? existing?.weight ?? 5))),
      startDate: cleanStr(input.startDate ?? existing?.startDate ?? '', 20),
      endDate: cleanStr(input.endDate ?? existing?.endDate ?? '', 20),
      createdAt: existing?.createdAt || new Date().toISOString(),
      updatedAt: new Date().toISOString()
    };
  }

  createBrandAd(input) {
    const db = this.readDb();
    const cur = this.getBrandAds();
    const ad = this.normalizeBrandAdInput(input, null);
    cur.campaigns.unshift(ad);
    if (cur.campaigns.length > 60) cur.campaigns = cur.campaigns.slice(0, 60);
    db.brandAds = cur;
    this.writeDb(db, true);
    return ad;
  }

  updateBrandAd(id, input) {
    const db = this.readDb();
    const cur = this.getBrandAds();
    const idx = cur.campaigns.findIndex((c) => c.id === id);
    if (idx === -1) throw new Error('Brand advertisement not found.');
    const updated = this.normalizeBrandAdInput(input, cur.campaigns[idx]);
    cur.campaigns[idx] = updated;
    db.brandAds = cur;
    this.writeDb(db, true);
    return updated;
  }

  deleteBrandAd(id) {
    const db = this.readDb();
    const cur = this.getBrandAds();
    const next = cur.campaigns.filter((c) => c.id !== id);
    if (next.length === cur.campaigns.length) throw new Error('Brand advertisement not found.');
    cur.campaigns = next;
    db.brandAds = cur;
    this.writeDb(db, true);
    return true;
  }
}
