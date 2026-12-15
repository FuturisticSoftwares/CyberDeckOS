/* ============================================================================
 * FuturisticSoftwares — Global Public Site Configuration
 * Owner: Cabin Castle | Developer: Team White Hat x PinoyUnknown
 *
 * SECURITY RULE:
 * Store ONLY public, non-sensitive metadata in this file.
 * NEVER put admin emails, API keys, private tokens, license keys, passwords,
 * or database URIs here.
 * ============================================================================ */

(function initSiteConfig(global) {
  'use strict';

  const SITE_CONFIG = {
    brand: {
      name: 'FuturisticSoftwares',
      subtitle: 'White Hat Developer',
      tagline: 'Websites, Desktop Software, Mobile Applications & White Hat Engineering',
      developer: 'Team White Hat',
      owner: 'Cabin Castle (PinoyUnknown)',
      buildId: 'FS-OS // REV 3.0',
      version: '3.0.0',
      releaseDate: '2026-12-08',
      domain: 'https://futuristicsoftwares.github.io',
      githubHost: 'FuturisticSoftwares.github.io',
      githubIps: ['185.199.108.153', '185.199.109.153', '185.199.110.153', '185.199.111.153'],
      repository: 'https://github.com/FuturisticSoftwares/FuturisticSoftwares.github.io',
      githubOrg: 'https://github.com/FuturisticSoftwares',
      securityAdvisories: 'https://github.com/FuturisticSoftwares/FuturisticSoftwares.github.io/security/advisories/new'
    },

    // Update these URLs with your exact official social media profiles
    socialLinks: [
      { id: 'github', label: 'GitHub', url: 'https://github.com/FuturisticSoftwares' },
      { id: 'facebook', label: 'Facebook', url: 'https://facebook.com/' },
      { id: 'x', label: 'X / Twitter', url: 'https://x.com/' },
      { id: 'youtube', label: 'YouTube', url: 'https://youtube.com/' },
      { id: 'instagram', label: 'Instagram', url: 'https://instagram.com/' },
      { id: 'tiktok', label: 'TikTok', url: 'https://tiktok.com/' },
      { id: 'linkedin', label: 'LinkedIn', url: 'https://linkedin.com/' },
      { id: 'discord', label: 'Discord', url: 'https://discord.com/' }
    ],

    contact: {
      publicEmail: 'n0ns3ns31988@gmail.com',
      securityEmail: 'n0ns3ns31988@gmail.com',
      responseSla: '24–48 Hours (UTC+8)',
      location: 'Global Remote // Node PH-01'
    },

    monetization: {
      adsenseEnabled: false,
      adsensePublisherId: 'ca-pub-0000000000000000',
      consentModeV2: true,
      slots: {
        landingBanner: '',
        galleryInline: '',
        storeFooter: ''
      }
    },

    trustedExternalOrigins: [
      'https://github.com',
      'https://futuristicsoftwares.github.io',
      'https://chromewebstore.google.com',
      'https://gumroad.com',
      'https://payhip.com',
      'https://ko-fi.com',
      'https://itch.io',
      'https://facebook.com',
      'https://x.com',
      'https://youtube.com',
      'https://instagram.com',
      'https://tiktok.com',
      'https://linkedin.com',
      'https://discord.com',
      'https://adssettings.google.com',
      'https://policies.google.com',
      'https://www.aboutads.info'
    ],

    navigation: [
      { id: 'home', code: '01', label: 'Command Deck', href: 'index.html' },
      { id: 'gallery', code: '02', label: 'Crafts & Gallery', href: 'gallery.html' },
      { id: 'store', code: '03', label: 'Store', href: 'store.html' },
      { id: 'about', code: '04', label: 'About', href: 'about.html' },
      { id: 'security', code: '05', label: 'Security', href: 'security.html' }
    ]
  };

  global.FS_SITE_CONFIG = SITE_CONFIG;
})(window);
