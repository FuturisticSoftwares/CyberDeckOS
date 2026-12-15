/* ============================================================================
 * FuturisticSoftwares — Minimal Borderless Biometric BIO DATA Suite (.PNG Only)
 * Features:
 *   - Ultra-minimal Bio Data header, Avatar, sleek metadata row & thin gauges
 *   - Borderless, containerless transparent .PNG Biometrics (Full Body 3D Rotate,
 *     Handprint, Fingerprint, Eye Iris Spin) with ultra-thin 1px laser scan lines
 *   - Fully editable + individual Hide / Unhide controls from Secured Admin CMS
 * ============================================================================ */

(function initBioDataApp(global) {
  'use strict';

  const SEC = global.FS_SECURITY;

  const DEFAULT_PNGS = {
    avatar: 'assets/img/bio-avatar.png',
    fullBody: 'assets/img/bio-fullbody.png',
    handprint: 'assets/img/bio-handprint.png',
    fingerprint: 'assets/img/bio-fingerprint.png',
    eyeIris: 'assets/img/bio-eyeiris.png'
  };

  function buildMinimalAvatarFallback() {
    const svgNS = 'http://www.w3.org/2000/svg';
    const svg = document.createElementNS(svgNS, 'svg');
    svg.setAttribute('viewBox', '0 0 180 180');
    svg.setAttribute('class', 'bio-avatar-svg');
    svg.setAttribute('role', 'img');
    svg.setAttribute('aria-label', 'Developer profile wireframe');

    const mk = (tag, attrs) => {
      const n = document.createElementNS(svgNS, tag);
      Object.keys(attrs).forEach((k) => n.setAttribute(k, String(attrs[k])));
      return n;
    };

    svg.appendChild(mk('circle', { cx: 90, cy: 66, r: 26, fill: 'none', stroke: 'currentColor', 'stroke-width': '1.3' }));
    svg.appendChild(mk('path', { d: 'M40 152 C46 112 134 112 140 152', fill: 'none', stroke: 'currentColor', 'stroke-width': '1.3' }));
    svg.appendChild(mk('circle', { cx: 90, cy: 90, r: 78, fill: 'none', stroke: 'currentColor', 'stroke-width': '0.9', 'stroke-dasharray': '6 6', opacity: '0.45' }));
    return svg;
  }

  function renderBioSection(mount) {
    const cms = global.FS_CMS_PUBLISHED || {};
    const bio = cms.bioData || {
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
      media: {}
    };

    const vis = {
      showBioSection: true,
      showAvatar: true,
      showSkills: true,
      showFullBody: true,
      showHandprint: true,
      showFingerprint: true,
      showEyeIris: true,
      showBiometricLabels: true,
      showScanLines: true,
      ...(bio.visibility || {})
    };

    mount.textContent = '';

    // Respect master Admin hide toggle
    if (!vis.showBioSection) {
      mount.setAttribute('hidden', '');
      return;
    }
    mount.removeAttribute('hidden');

    const media = bio.media || {};
    const shellChildren = [];

    // 1. Minimal Borderless BIO DATA Header (Optional Avatar + Clean Dossier Details)
    const kvFields = [
      ['OWNER', bio.fullName || 'Cabin Castle (PinoyUnknown)'],
      ['TITLE', bio.alias || 'White Hat Developer'],
      ['UNIT', bio.unit || 'Team White Hat'],
      ['NODE', bio.location || 'Node PH-01'],
      ['SPECIALIZATION', bio.role || 'Full-Stack Developer'],
      ['CLEARANCE', bio.clearance || 'LEVEL-09']
    ];

    const detailNodes = [
      SEC.el('div', { className: 'bio-min-kicker', text: 'BIO DATA // VERIFIED DEVELOPER PROFILE', dataset: { kinetic: '' } }),
      SEC.el('h2', { className: 'bio-min-title', text: `${bio.fullName || 'Cabin Castle'} — ${bio.alias || 'White Hat Developer'}`, dataset: { kinetic: '' } }),
      SEC.el('p', { className: 'bio-min-summary', text: bio.bioSummary || '' }),
      SEC.el('div', { className: 'bio-min-kv-grid' }, kvFields.map(([k, v]) =>
        SEC.el('div', { className: 'bio-min-kv' }, [
          SEC.el('span', { className: 'bio-min-kv__k', text: k }),
          SEC.el('span', { className: 'bio-min-kv__v', text: v })
        ])
      ))
    ];

    if (vis.showSkills && Array.isArray(bio.skills) && bio.skills.length) {
      detailNodes.push(
        SEC.el('div', { className: 'bio-min-skills' }, bio.skills.map((sk) => {
          const pct = Math.max(5, Math.min(100, Number(sk.pct) || 90));
          const fill = SEC.el('div', { className: 'bio-min-bar__fill' });
          fill.style.width = `${pct}%`;
          return SEC.el('div', { className: 'bio-min-skill' }, [
            SEC.el('div', { className: 'bio-min-skill__head' }, [
              SEC.el('span', { text: sk.label }),
              SEC.el('span', { text: `${pct}%` })
            ]),
            SEC.el('div', { className: 'bio-min-bar' }, [fill])
          ]);
        }))
      );
    }

    const topChildren = [];
    if (vis.showAvatar) {
      const avatarSrc = media.avatar || DEFAULT_PNGS.avatar;
      const avatarNodes = [
        SEC.el('img', { src: avatarSrc, alt: `${bio.fullName} Profile Avatar`, className: 'bio-min-avatar__img' })
      ];
      if (vis.showScanLines !== false) {
        avatarNodes.push(SEC.el('div', { className: 'bio-thin-scan', 'aria-hidden': 'true' }));
      }
      const avatarColChildren = [SEC.el('div', { className: 'bio-min-avatar' }, avatarNodes)];

      // Clickable Social Media HUD Icons/Logos directly underneath the Profile Avatar (Admin-editable, up to 20)
      const socials = (Array.isArray(bio.socialLinks) ? bio.socialLinks : [])
        .filter((s) => s && s.visible !== false && s.url)
        .slice(0, 20);
      const tel = global.FS_TELEMETRY;
      if (vis.showBioSocials !== false && socials.length && tel && (tel.buildSocialIconNode || tel.buildSocialSvg)) {
        avatarColChildren.push(
          SEC.el('nav', { className: 'bio-avatar-socials', 'aria-label': 'Developer social media links' }, socials.map((s) => {
            const label = s.label || s.id || 'Link';
            const iconNode = tel.buildSocialIconNode ? tel.buildSocialIconNode(s) : tel.buildSocialSvg(s.id);
            return SEC.el('a', {
              href: s.url,
              className: 'bio-social-link',
              title: label,
              'aria-label': `${label} profile`
            }, [iconNode]);
          }))
        );
      }
      topChildren.push(SEC.el('div', { className: 'bio-min-avatar-col' }, avatarColChildren));
    }
    topChildren.push(SEC.el('div', { className: 'bio-min-details' }, detailNodes));

    shellChildren.push(
      SEC.el('div', { className: `bio-min-top${vis.showAvatar ? '' : ' bio-min-top--no-avatar'}` }, topChildren)
    );

    // 2. Borderless, Containerless Transparent .PNG Biometrics (Respecting Individual Hide/Unhide Toggles!)
    const allScanners = [
      { slot: 'fullBody', visKey: 'showFullBody', title: 'FULL BODY', status: '3D ROTATION', animClass: 'bio-anim-rotate3d' },
      { slot: 'handprint', visKey: 'showHandprint', title: 'HANDPRINT', status: 'SCANNING', animClass: '' },
      { slot: 'fingerprint', visKey: 'showFingerprint', title: 'FINGERPRINT', status: 'VERIFIED', animClass: '' },
      { slot: 'eyeIris', visKey: 'showEyeIris', title: 'EYE IRIS', status: 'OCULAR LOCK', animClass: 'bio-anim-spin' }
    ];

    const visibleScanners = allScanners.filter((sc) => vis[sc.visKey] !== false);

    if (visibleScanners.length) {
      const bioRow = SEC.el('div', { className: 'bio-png-array', 'aria-label': 'Biometric transparent PNG telemetry' }, visibleScanners.map((sc) => {
        const pngSrc = media[sc.slot] || DEFAULT_PNGS[sc.slot];
        const stageChildren = [
          SEC.el('img', {
            src: pngSrc,
            alt: `${sc.title} transparent PNG biometric`,
            className: `bio-png-media ${sc.animClass}`,
            loading: 'lazy'
          })
        ];
        if (vis.showScanLines !== false) {
          stageChildren.push(SEC.el('div', { className: 'bio-thin-scan', 'aria-hidden': 'true' }));
        }
        const itemChildren = [SEC.el('div', { className: 'bio-png-stage' }, stageChildren)];
        if (vis.showBiometricLabels !== false) {
          itemChildren.push(
            SEC.el('figcaption', { className: 'bio-png-caption' }, [
              SEC.el('span', { className: 'bio-png-caption__name', text: sc.title }),
              SEC.el('span', { className: 'bio-png-caption__state', text: sc.status })
            ])
          );
        }
        return SEC.el('figure', { className: 'bio-png-item' }, itemChildren);
      }));
      shellChildren.push(bioRow);
    }

    mount.appendChild(SEC.el('section', { className: 'bio-min-shell' }, shellChildren));
    if (global.FS_KINETIC) global.FS_KINETIC.observe(mount);
  }

  document.addEventListener('DOMContentLoaded', () => {
    document.querySelectorAll('[data-biodata-mount]').forEach(renderBioSection);
  });
})(window);
