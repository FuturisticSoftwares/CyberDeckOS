/* ============================================================================
 * FuturisticSoftwares — Default Crafts & Software Catalog (Fallback Baseline)
 * Live edits, drafts, hidden niches & uploaded media are managed securely via
 * the Admin CMS Vault and synced automatically to assets/data/cms-published.js.
 * ============================================================================ */

(function initProjectsCatalog(global) {
  'use strict';

  const PROJECTS_CATALOG = [
    {
      id: 'aegis-vuln-scanner',
      code: 'CRAFT-01',
      title: 'Aegis Web Vulnerability Scanner',
      subtitle: 'Automated HTTP Security Header, Surface & Recon Analyzer',
      category: 'security',
      categoryLabel: 'Security Suite',
      platform: 'Web + CLI Engine',
      status: 'STABLE v2.4',
      publishState: 'published',
      visibility: 'visible',
      year: '2026',
      featured: true,
      blueprintType: 'radar',
      accent: 'cyan',
      summary:
        'Precision white-hat web inspection utility designed to audit CSP directives, TLS posture, exposed dotfiles, CORS misconfigurations, and injection surfaces with structured compliance telemetry.',
      architecture:
        'Built with deterministic rule pipelines, passive-first inspection guards, zero-credential local scanning, and structured JSON/HTML reporting tailored for security engineers and blue-team audits.',
      highlights: [
        'OWASP Top 10 & HTTP Security Header scoring matrix',
        'Passive reconnaissance mode with zero destructive payloads',
        'Exportable remediation briefs for Apache, Nginx & Cloudflare',
        'Modular signature engine built for rapid custom rule packs'
      ],
      stack: ['Python', 'JavaScript', 'Security Headers', 'OWASP', 'CLI'],
      metrics: { speed: '98%', security: '100%', stability: '97%' },
      media: [],
      links: {
        repo: 'https://github.com/FuturisticSoftwares',
        demo: 'security.html',
        store: 'store.html#aegis-suite'
      }
    },
    {
      id: 'chrono-hud-engine',
      code: 'CRAFT-02',
      title: 'ChronoHUD Layout Engine',
      subtitle: 'Next-Generation Responsive Holographic Interface Architecture',
      category: 'hud',
      categoryLabel: 'HUD Systems',
      platform: 'Web Framework',
      status: 'RELEASE v3.0',
      publishState: 'published',
      visibility: 'visible',
      year: '2026',
      featured: true,
      blueprintType: 'hud',
      accent: 'cyan',
      summary:
        'Zero-dependency sci-fi HUD UI toolkit engineered for 60fps desktop and mobile dashboards. Features chamfered frames, floating command windows, optical refraction cards, and adaptive telemetry layouts.',
      architecture:
        'Pure CSS3 custom-property design tokens combined with hardware-accelerated Canvas2D telemetry layers and accessible ARIA keyboard controls. Zero framework lock-in and instant static deployment.',
      highlights: [
        'Chamfered HUD panels, corner reticles & floating command windows',
        'Multi-spectrum dark & light lab optical palettes managed via CMS',
        'Strict CSP compliance with zero inline eval or unsafe scripts',
        'Full mobile responsiveness from 360px phones to 4K ultrawide rigs'
      ],
      stack: ['HTML5', 'CSS3 Grid', 'Vanilla ES6+', 'Canvas2D', 'SVG'],
      metrics: { speed: '99%', security: '100%', stability: '99%' },
      media: [],
      links: {
        repo: 'https://github.com/FuturisticSoftwares/FuturisticSoftwares.github.io',
        demo: 'index.html',
        store: 'store.html#chrono-hud-kit'
      }
    },
    {
      id: 'spectrenet-vpn-firewall',
      code: 'CRAFT-03',
      title: 'SpectreNet VPN & Firewall GUI',
      subtitle: 'Hardened Network Tunnel Control Deck & Kill-Switch Controller',
      category: 'desktop',
      categoryLabel: 'Desktop Software',
      platform: 'Linux / Windows GUI',
      status: 'STABLE v1.9',
      publishState: 'published',
      visibility: 'visible',
      year: '2026',
      featured: true,
      blueprintType: 'network',
      accent: 'emerald',
      summary:
        'Tactile desktop security control panel combining encrypted tunnel routing, strict iptables firewall profiles, DNS leak shielding, and live packet-state indicators inside an operator-grade interface.',
      architecture:
        'Separates unprivileged UI telemetry from strictly scoped firewall rulesets, providing verifiable kill-switch enforcement, profile snapshots, and transparent audit logs without cloud dependency.',
      highlights: [
        'Automated iptables strict egress & DNS leak protection profiles',
        'Real-time interface state telemetry and connection watchdog',
        'Zero-telemetry local configuration with signed rule templates',
        'Clean dark-mode HUD controls designed for rapid incident toggling'
      ],
      stack: ['Python', 'iptables', 'Network Security', 'Desktop GUI', 'Linux'],
      metrics: { speed: '95%', security: '100%', stability: '96%' },
      media: [],
      links: {
        repo: 'https://github.com/FuturisticSoftwares',
        demo: 'store.html#spectrenet-pro',
        store: 'store.html#spectrenet-pro'
      }
    },
    {
      id: 'prism-chrome-suite',
      code: 'CRAFT-04',
      title: 'PrismChrome Theme & Extension Suite',
      subtitle: 'Holographic Browser Themes & Developer Productivity Overlays',
      category: 'extension',
      categoryLabel: 'Browser Extensions',
      platform: 'Chromium / Chrome Web Store',
      status: 'PUBLISHED v2.1',
      publishState: 'published',
      visibility: 'visible',
      year: '2026',
      featured: true,
      blueprintType: 'prism',
      accent: 'amber',
      summary:
        'Curated lineup of Manifest V3 browser themes and developer utilities crafted for distraction-free coding, high-contrast visual telemetry, and zero-permission privacy hygiene.',
      architecture:
        'Engineered under strict Manifest V3 policies with minimal host permissions, zero remote script execution, zero tracking beacons, and pixel-balanced color ergonomics for long coding sessions.',
      highlights: [
        'Manifest V3 compliant with zero invasive tracking permissions',
        'Balanced low-glare obsidian & cryo-cyan optical palettes',
        'Lightweight footprint under 150 KB with instant tab rendering',
        'Available across official Chromium & Chrome Web Store channels'
      ],
      stack: ['Manifest V3', 'Chrome API', 'CSS3', 'JavaScript', 'UI Design'],
      metrics: { speed: '100%', security: '99%', stability: '98%' },
      media: [],
      links: {
        repo: 'https://github.com/FuturisticSoftwares',
        demo: 'store.html#chrome-store-hub',
        store: 'store.html#chrome-store-hub'
      }
    },
    {
      id: 'orbitatlas-worldmaps',
      code: 'CRAFT-05',
      title: 'OrbitAtlas Spatial World Telemetry',
      subtitle: 'Interactive Global Node Mapping & Geospatial HUD Visualizer',
      category: 'webapp',
      categoryLabel: 'Web Application',
      platform: 'Web Application',
      status: 'ACTIVE v1.6',
      publishState: 'published',
      visibility: 'visible',
      year: '2026',
      featured: false,
      blueprintType: 'globe',
      accent: 'cyan',
      summary:
        'High-speed geospatial web application projecting live network regions, cyber-defense relay telemetry, and interactive sector overlays onto a responsive tactical map.',
      architecture:
        'Vector-first rendering pipeline paired with smooth pan/zoom state management and lightweight JSON coordinate layers, enabling sub-second startup even on constrained connections.',
      highlights: [
        'Crisp vector projection with custom HUD coordinate reticles',
        'Layer toggling for regional nodes, latency arcs & sector notes',
        'Static-host friendly architecture with zero external tracking maps',
        'Keyboard-accessible waypoint inspector & deep-link coordinates'
      ],
      stack: ['JavaScript', 'SVG/Canvas', 'Geospatial', 'HUD UI', 'Static Web'],
      metrics: { speed: '97%', security: '100%', stability: '96%' },
      media: [],
      links: {
        repo: 'https://github.com/FuturisticSoftwares',
        demo: 'gallery.html',
        store: 'store.html'
      }
    },
    {
      id: 'ghost-telemetry-firmware',
      code: 'CRAFT-06',
      title: 'GhostOS Micro-Display Firmware',
      subtitle: 'Embedded Telemetry Animations & Pocket Diagnostics',
      category: 'embedded',
      categoryLabel: 'Embedded & Firmware',
      platform: 'ESP32 / Portable Hardware',
      status: 'BUILD v1.4',
      publishState: 'published',
      visibility: 'visible',
      year: '2026',
      featured: false,
      blueprintType: 'chip',
      accent: 'amber',
      summary:
        'Compact embedded firmware delivering fluid vector HUD animations, hardware sensor readouts, and portable white-hat diagnostic utilities tailored for ultra-low-power micro-controllers.',
      architecture:
        'Optimized C/C++ sprite framebuffers engineered for sub-millisecond display refresh, minimal SRAM overhead, and deterministic power-state transitions.',
      highlights: [
        '60fps double-buffered micro-HUD sprite and waveform engine',
        'Modular screen-state machine for rapid custom applet builds',
        'Offline-first hardware operation with zero cloud dependency',
        'Clean flashing workflow and reproducible versioned builds'
      ],
      stack: ['C/C++', 'ESP32', 'Embedded UI', 'Display Drivers', 'Firmware'],
      metrics: { speed: '96%', security: '99%', stability: '95%' },
      media: [],
      links: {
        repo: 'https://github.com/FuturisticSoftwares',
        demo: 'gallery.html',
        store: 'store.html'
      }
    },
    {
      id: 'mailforge-qa-automation',
      code: 'CRAFT-07',
      title: 'MailForge QA Test Automation',
      subtitle: 'Deterministic App-Testing & Sandbox Verification Workflow',
      category: 'desktop',
      categoryLabel: 'Desktop Software',
      platform: 'Web + Python GUI',
      status: 'STABLE v1.8',
      publishState: 'published',
      visibility: 'visible',
      year: '2026',
      featured: false,
      blueprintType: 'pipeline',
      accent: 'emerald',
      summary:
        'Developer QA utility built to accelerate registration-flow verification, isolated sandbox testing, and repeatable end-to-end validation suites for modern web and mobile applications.',
      architecture:
        'Dual-edition design combining a local Python desktop workspace with a clean web runner, built around strict test-environment isolation and zero credential retention after session close.',
      highlights: [
        'Repeatable QA workflow templates for staging & sandbox apps',
        'Clean ephemeral session handling with zero persisted passwords',
        'Desktop GUI + browser runner editions for flexible dev teams',
        'Structured QA run logs for faster bug reproduction'
      ],
      stack: ['Python', 'Web UI', 'QA Automation', 'REST', 'DevTools'],
      metrics: { speed: '96%', security: '99%', stability: '98%' },
      media: [],
      links: {
        repo: 'https://github.com/FuturisticSoftwares',
        demo: 'store.html#mailforge-qa',
        store: 'store.html#mailforge-qa'
      }
    },
    {
      id: 'cybercloud-workspace',
      code: 'CRAFT-08',
      title: 'CyberCloud9 Static Ops Deck',
      subtitle: 'Zero-Trust Static Deployment & Web Integrity Toolkit',
      category: 'webapp',
      categoryLabel: 'Web Application',
      platform: 'Web Application',
      status: 'RELEASE v2.0',
      publishState: 'published',
      visibility: 'visible',
      year: '2026',
      featured: false,
      blueprintType: 'vault',
      accent: 'cyan',
      summary:
        'Developer operations portal uniting security-header templates, CSP generators, cryptographic SHA-256 release verifiers, and one-folder web-domain migration workflows.',
      architecture:
        'Runs 100% locally in the browser using native Web Crypto API primitives so sensitive files and checksums never leave the operator machine.',
      highlights: [
        'Client-side SHA-256 release verification via Web Crypto API',
        'Ready-to-deploy security configs for Apache, Nginx & Cloudflare',
        'Zero external backend calls and strict offline capability',
        'Designed for solo engineers and white-hat security collectives'
      ],
      stack: ['Web Crypto API', 'Static Security', 'DevSecOps', 'CSP', 'HTML5'],
      metrics: { speed: '99%', security: '100%', stability: '99%' },
      media: [],
      links: {
        repo: 'https://github.com/FuturisticSoftwares',
        demo: 'security.html',
        store: 'store.html'
      }
    }
  ];

  global.FS_PROJECTS = PROJECTS_CATALOG;
})(window);
