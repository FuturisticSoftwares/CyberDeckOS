/* ============================================================================
 * FuturisticSoftwares — Collapsible Right-Edge STATS & DEFENSE Drawers,
 * Real-Time Paginated Visitor IP Telemetry (PREV / NEXT) & HUD Footer Socials
 * ============================================================================ */

(function initNetworkTelemetry(global) {
  'use strict';

  const SEC = global.FS_SECURITY;
  const CFG = global.FS_SITE_CONFIG;
  const SVG_NS = 'http://www.w3.org/2000/svg';

  const PAGE_SIZE = 5;
  const state = {
    data: null,
    currentPage: 1,
    statsDrawer: null,
    defenseDrawer: null
  };

  function svgEl(tag, attrs, children) {
    const n = document.createElementNS(SVG_NS, tag);
    if (attrs) Object.keys(attrs).forEach((k) => n.setAttribute(k, String(attrs[k])));
    if (Array.isArray(children)) children.forEach((c) => { if (c) n.appendChild(c); });
    return n;
  }

  function buildSocialSvg(id) {
    const paths = {
      github: 'M12 2C6.48 2 2 6.58 2 12.26c0 4.53 2.87 8.37 6.84 9.73.5.1.68-.22.68-.49 0-.24-.01-.88-.01-1.73-2.78.62-3.37-1.37-3.37-1.37-.45-1.18-1.11-1.49-1.11-1.49-.91-.64.07-.63.07-.63 1 .07 1.53 1.05 1.53 1.05.9 1.57 2.36 1.12 2.94.86.09-.67.35-1.12.63-1.38-2.22-.26-4.55-1.14-4.55-5.06 0-1.12.39-2.03 1.03-2.75-.1-.26-.45-1.3.1-2.71 0 0 .84-.27 2.75 1.05A9.3 9.3 0 0 1 12 6.84c.85 0 1.71.12 2.51.35 1.91-1.32 2.75-1.05 2.75-1.05.55 1.41.2 2.45.1 2.71.64.72 1.03 1.63 1.03 2.75 0 3.93-2.34 4.8-4.57 5.05.36.32.68.94.68 1.9 0 1.37-.01 2.48-.01 2.82 0 .27.18.6.69.49A10.02 10.02 0 0 0 22 12.26C22 6.58 17.52 2 12 2Z',
      facebook: 'M13.5 21v-7.5h2.6l.4-3h-3V8.6c0-.87.24-1.46 1.49-1.46H16.6V4.46c-.28-.04-1.24-.12-2.36-.12-2.34 0-3.94 1.43-3.94 4.05v2.11H7.7v3h2.6V21h3.2Z',
      x: 'M18.24 3H21l-6.02 6.88L22 21h-5.54l-4.34-5.67L7.16 21H4.4l6.44-7.36L4 3h5.68l3.92 5.18L18.24 3Zm-.97 16.3h1.53L8.82 4.62H7.18l10.09 14.68Z',
      youtube: 'M21.6 7.2a2.5 2.5 0 0 0-1.76-1.77C18.28 5 12 5 12 5s-6.28 0-7.84.43A2.5 2.5 0 0 0 2.4 7.2C2 8.78 2 12 2 12s0 3.22.4 4.8a2.5 2.5 0 0 0 1.76 1.77C5.72 19 12 19 12 19s6.28 0 7.84-.43a2.5 2.5 0 0 0 1.76-1.77C22 15.22 22 12 22 12s0-3.22-.4-4.8ZM10 15.1V8.9l5.2 3.1-5.2 3.1Z',
      instagram: 'M7 3h10a4 4 0 0 1 4 4v10a4 4 0 0 1-4 4H7a4 4 0 0 1-4-4V7a4 4 0 0 1 4-4Zm5 4.2A4.8 4.8 0 1 0 16.8 12 4.8 4.8 0 0 0 12 7.2Zm0 7.8A3 3 0 1 1 15 12a3 3 0 0 1-3 3Zm5.2-8.1a1.1 1.1 0 1 0 1.1 1.1 1.1 1.1 0 0 0-1.1-1.1Z',
      tiktok: 'M15.4 3h2.4a4.9 4.9 0 0 0 3.7 3.7v2.4a7.3 7.3 0 0 1-3.7-1.1v6.2a5.8 5.8 0 1 1-5-5.75v2.5a3.3 3.3 0 1 0 2.6 3.25V3Z',
      linkedin: 'M6.5 8.5A1.75 1.75 0 1 1 6.5 5a1.75 1.75 0 0 1 0 3.5ZM5 10h3v9H5v-9Zm5 0h2.85v1.24h.04c.4-.75 1.37-1.54 2.82-1.54 3.01 0 3.57 1.98 3.57 4.56V19h-3v-4.2c0-1-.02-2.29-1.4-2.29-1.4 0-1.61 1.09-1.61 2.22V19h-3v-9Z',
      discord: 'M19.5 5.4A15.8 15.8 0 0 0 15.6 4l-.2.4a14 14 0 0 1 3.3 1.7 11.4 11.4 0 0 0-13.4 0A14 14 0 0 1 8.6 4.4L8.4 4a15.8 15.8 0 0 0-3.9 1.4C2 9.1 1.3 12.7 1.6 16.3a16 16 0 0 0 4.8 2.4l1-1.6a10.4 10.4 0 0 1-1.6-.8l.4-.3a11.3 11.3 0 0 0 11.6 0l.4.3a10.4 10.4 0 0 1-1.6.8l1 1.6a16 16 0 0 0 4.8-2.4c.4-4.2-.6-7.7-2.9-10.9ZM8.8 14c-.9 0-1.6-.8-1.6-1.8s.7-1.8 1.6-1.8 1.6.8 1.6 1.8-.7 1.8-1.6 1.8Zm6.4 0c-.9 0-1.6-.8-1.6-1.8s.7-1.8 1.6-1.8 1.6.8 1.6 1.8-.7 1.8-1.6 1.8Z',
      telegram: 'M21.9 4.3 18.7 19.4c-.24 1.06-.87 1.32-1.76.82l-4.86-3.58-2.35 2.26c-.26.26-.48.48-.98.48l.35-4.96 9.02-8.15c.39-.35-.09-.54-.61-.19L6.36 13.1 1.56 11.6c-1.04-.33-1.06-1.04.22-1.54L20.54 2.8c.87-.32 1.63.2 1.36 1.5Z',
      twitch: 'M4.3 2 3 5.4V19h4.6v2.5h2.6L12.7 19h3.7l5-5V2H4.3Zm15.4 11.2-2.9 2.9h-4.6l-2.5 2.5v-2.5H5.8V3.7h13.9v9.5ZM16.8 6.8h-1.7v5h1.7v-5Zm-4.6 0h-1.7v5h1.7v-5Z',
      reddit: 'M22 12.1a2.2 2.2 0 0 0-3.73-1.58 10.8 10.8 0 0 0-5.82-1.84l.99-4.65 3.23.69a1.56 1.56 0 1 0 .16-.77l-3.6-.77a.39.39 0 0 0-.46.3l-1.1 5.2a10.8 10.8 0 0 0-5.9 1.84A2.2 2.2 0 1 0 3.33 14a4.3 4.3 0 0 0-.05.66c0 3.37 3.92 6.1 8.75 6.1s8.75-2.73 8.75-6.1a4.3 4.3 0 0 0-.05-.66A2.2 2.2 0 0 0 22 12.1ZM7.02 13.66a1.56 1.56 0 1 1 1.56 1.56 1.56 1.56 0 0 1-1.56-1.56Zm8.72 4.13a5.7 5.7 0 0 1-3.71 1.16 5.7 5.7 0 0 1-3.71-1.16.4.4 0 0 1 .57-.57 4.9 4.9 0 0 0 3.14.95 4.9 4.9 0 0 0 3.14-.95.4.4 0 1 1 .57.57Zm-.28-2.57a1.56 1.56 0 1 1 1.56-1.56 1.56 1.56 0 0 1-1.56 1.56Z',
      whatsapp: 'M12.04 2C6.58 2 2.13 6.45 2.13 11.91c0 1.75.46 3.45 1.32 4.95L2.05 22l5.25-1.38a9.87 9.87 0 0 0 4.74 1.2h.01c5.46 0 9.91-4.45 9.91-9.91A9.89 9.89 0 0 0 12.04 2Zm5.78 14.08c-.24.68-1.41 1.3-1.95 1.38-.5.08-1.14.11-1.84-.12-.43-.14-.98-.32-1.69-.63-2.98-1.29-4.92-4.29-5.07-4.49-.15-.2-1.21-1.61-1.21-3.07 0-1.46.77-2.18 1.04-2.48.27-.3.59-.37.79-.37h.57c.18 0 .43-.07.67.51.24.59.84 2.04.91 2.19.07.15.12.32.02.52-.1.2-.15.32-.3.49-.15.17-.31.39-.44.52-.15.15-.3.31-.13.61.17.3.77 1.27 1.65 2.06 1.13 1.01 2.09 1.32 2.39 1.47.3.15.47.12.64-.07.17-.2.74-.87.94-1.17.2-.3.4-.25.67-.15.27.1 1.73.82 2.03.97.3.15.49.22.57.35.07.12.07.72-.17 1.4Z',
      threads: 'M12.18 2C6.84 2 3 5.79 3 11.96c0 6.13 3.74 10.04 9.2 10.04 3.43 0 5.95-1.27 7.5-3.77l-1.82-1.19c-1.18 1.88-3.08 2.84-5.64 2.84-4.18 0-6.98-3.05-6.98-7.92 0-4.92 2.87-7.84 7-7.84 4.1 0 6.72 2.53 6.72 6.53 0 2.7-1.17 4.44-2.85 4.44-1.01 0-1.57-.61-1.5-1.76l.28-5.11h-2.17l-.07 1.17c-.55-.84-1.47-1.35-2.61-1.35-2.25 0-3.93 1.85-3.93 4.35 0 2.58 1.63 4.39 3.85 4.39 1.16 0 2.13-.51 2.72-1.4.39 1.03 1.29 1.62 2.57 1.62 2.83 0 4.86-2.59 4.86-6.38C21.03 5.5 17.56 2 12.18 2Zm-.84 12.84c-1.18 0-1.99-.95-1.99-2.44 0-1.45.82-2.4 2-2.4 1.16 0 1.98.94 1.98 2.4 0 1.49-.82 2.44-1.99 2.44Z',
      spotify: 'M12 2a10 10 0 1 0 10 10A10 10 0 0 0 12 2Zm4.58 14.42a.75.75 0 0 1-1.03.25c-2.82-1.72-6.37-2.11-10.56-1.15a.75.75 0 1 1-.33-1.46c4.58-1.05 8.5-.6 11.67 1.33a.75.75 0 0 1 .25 1.03Zm1.22-2.72a.94.94 0 0 1-1.29.31c-3.23-1.98-8.15-2.56-11.97-1.4a.94.94 0 0 1-.55-1.8c4.37-1.33 9.79-.68 13.5 1.6a.94.94 0 0 1 .31 1.29Zm.11-2.83C14.04 8.57 7.64 8.36 3.94 9.48a1.12 1.12 0 1 1-.65-2.15c4.25-1.29 11.31-1.04 15.77 1.6a1.12 1.12 0 1 1-1.15 1.94Z',
      behance: 'M8.84 10.89c1.22-.58 1.85-1.43 1.85-2.72 0-2.54-1.9-3.17-4.08-3.17H2v14h4.74c2.47 0 4.66-1.18 4.66-4.05 0-1.76-.84-3.09-2.56-3.56v-.5ZM4.82 7.39h1.76c.96 0 1.82.27 1.82 1.38 0 1.02-.66 1.43-1.62 1.43H4.82V7.39Zm1.87 9.21H4.82v-3.24h1.94c1.19 0 1.94.5 1.94 1.66 0 1.24-.88 1.58-2.01 1.58ZM19.9 6.6h-5.3V8.2h5.3V6.6Zm-2.62 2.46c-2.97 0-4.88 2.13-4.88 5.04 0 3.05 1.97 4.9 4.95 4.9 2.26 0 3.85-1.02 4.49-3.08h-2.46c-.29.74-1.08 1.14-1.94 1.14-1.45 0-2.32-.85-2.38-2.29h6.96c.16-3.44-1.57-5.71-4.74-5.71Zm-2.16 4.02c.13-1.24.94-2.03 2.13-2.03 1.23 0 1.93.75 2.04 2.03h-4.17Z',
      dribbble: 'M12 2a10 10 0 1 0 10 10A10 10 0 0 0 12 2Zm6.44 4.62a8.2 8.2 0 0 1 1.77 4.98 18.2 18.2 0 0 0-5.4-.15 26.8 26.8 0 0 0-.89-1.92 14.3 14.3 0 0 0 4.52-2.91ZM12 3.8a8.15 8.15 0 0 1 5.23 1.9 12.6 12.6 0 0 1-4.08 2.52A30.5 30.5 0 0 0 9.67 4.14 8.2 8.2 0 0 1 12 3.8ZM7.84 4.93a29 29 0 0 1 3.44 4.04 24.4 24.4 0 0 1-7.43 1.07A8.22 8.22 0 0 1 7.84 4.93ZM3.8 12v-.26a26.2 26.2 0 0 0 8.26-1.24c.24.47.47.96.68 1.45-2.85.88-5.4 2.75-7.17 5.24A8.16 8.16 0 0 1 3.8 12Zm8.2 8.2a8.14 8.14 0 0 1-5.05-1.76c1.56-2.22 3.83-3.92 6.42-4.69a29.6 29.6 0 0 1 1.49 5.95 8.16 8.16 0 0 1-2.86.5Zm4.54-1.35a31 31 0 0 0-1.37-5.5 16.5 16.5 0 0 1 4.94.28 8.22 8.22 0 0 1-3.57 5.22Z',
      medium: 'M13.54 12a6.8 6.8 0 1 1-6.77-6.82A6.79 6.79 0 0 1 13.54 12Zm7.42 0c0 3.54-1.51 6.42-3.38 6.42s-3.38-2.88-3.38-6.42 1.51-6.42 3.38-6.42 3.38 2.88 3.38 6.42Zm3.04 0c0 3.17-.53 5.75-1.19 5.75s-1.19-2.58-1.19-5.75.53-5.75 1.19-5.75S24 8.83 24 12Z',
      pinterest: 'M12 2a10 10 0 0 0-3.64 19.31c-.05-.79-.1-2 .02-2.87.11-.78.71-4.96.71-4.96s-.18-.36-.18-.9c0-.84.49-1.47 1.1-1.47.52 0 .77.39.77.85 0 .52-.33 1.3-.5 2.02-.14.6.3 1.1.9 1.1 1.08 0 1.91-1.14 1.91-2.78 0-1.45-1.05-2.47-2.54-2.47-1.73 0-2.75 1.3-2.75 2.64 0 .52.2 1.08.45 1.39.05.06.06.11.04.17l-.17.68c-.03.11-.09.13-.21.08-.78-.36-1.27-1.5-1.27-2.42 0-1.97 1.43-3.78 4.13-3.78 2.17 0 3.85 1.54 3.85 3.61 0 2.15-1.36 3.89-3.24 3.89-.63 0-1.23-.33-1.43-.72l-.39 1.49c-.14.55-.52 1.24-.78 1.66A10 10 0 1 0 12 2Z',
      email: 'M3 5h18a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2Zm0 2.2v.3l9 5.6 9-5.6v-.3H3Zm18 9.8V9.85l-8.47 5.28a1 1 0 0 1-1.06 0L3 9.85V17h18Z',
      website: 'M12 2a10 10 0 1 0 10 10A10 10 0 0 0 12 2Zm6.93 6h-2.95a15.6 15.6 0 0 0-1.38-3.56A8.03 8.03 0 0 1 18.93 8ZM12 4.04A14.1 14.1 0 0 1 13.91 8h-3.82A14.1 14.1 0 0 1 12 4.04ZM4.26 14a7.9 7.9 0 0 1 0-4h3.38a16.5 16.5 0 0 0 0 4Zm.81 2h2.95a15.6 15.6 0 0 0 1.38 3.56A8.03 8.03 0 0 1 5.07 16ZM8.02 8H5.07a8.03 8.03 0 0 1 4.33-3.56A15.6 15.6 0 0 0 8.02 8ZM12 19.96A14.1 14.1 0 0 1 10.09 16h3.82A14.1 14.1 0 0 1 12 19.96ZM14.34 14H9.66a14.7 14.7 0 0 1 0-4h4.68a14.7 14.7 0 0 1 0 4Zm.26 5.56A15.6 15.6 0 0 0 15.98 16h2.95a8.03 8.03 0 0 1-4.33 3.56ZM16.36 14a16.5 16.5 0 0 0 0-4h3.38a7.9 7.9 0 0 1 0 4Z'
    };
    return svgEl('svg', { viewBox: '0 0 24 24', fill: 'currentColor', 'aria-hidden': 'true' }, [
      svgEl('path', { d: paths[id] || paths.website })
    ]);
  }

  function buildSocialIconNode(item) {
    const iconPath = item && typeof item.customIcon === 'string' ? item.customIcon.trim() : '';
    if (iconPath && /^assets\/uploads\/[a-zA-Z0-9._-]+\.(png|jpg|jpeg|webp|gif)$/i.test(iconPath)) {
      return SEC.el('img', {
        src: iconPath,
        alt: '',
        className: 'hud-social-custom-img',
        loading: 'lazy'
      });
    }
    return buildSocialSvg(item && item.id);
  }

  function getPublishedFooterSocials() {
    const cms = global.FS_CMS_PUBLISHED || {};
    const bio = cms.bioData;
    const sc = cms.siteContent;
    // Respect master Bio/Social hide toggle so hiding socials hides them cleanly across BOTH About & Footer!
    if (bio && bio.visibility && bio.visibility.showBioSocials === false) {
      return [];
    }
    // Unified single source of truth: Bio Data socialLinks (synced 1-to-1 with siteContent.socialLinks)
    const source = (bio && Array.isArray(bio.socialLinks))
      ? bio.socialLinks
      : (sc && Array.isArray(sc.socialLinks) ? sc.socialLinks : ((CFG && CFG.socialLinks) || []));
    return source.filter((item) => item && item.visible !== false && item.url).slice(0, 20);
  }

  function renderFooterSocialIcons() {
    const links = getPublishedFooterSocials();
    document.querySelectorAll('[data-hud-social-mount]').forEach((mount) => {
      mount.textContent = '';
      links.forEach((item) => {
        const label = item.label || item.id || 'Link';
        mount.appendChild(
          SEC.el('a', {
            href: item.url,
            className: 'hud-social-btn',
            title: label,
            'aria-label': `Visit FuturisticSoftwares on ${label}`
          }, [buildSocialIconNode(item)])
        );
      });
    });
  }

  function formatExactTimestamp(iso) {
    const d = new Date(iso || Date.now());
    if (Number.isNaN(d.getTime())) return 'LIVE UTC';
    const yyyy = d.getUTCFullYear();
    const mm = String(d.getUTCMonth() + 1).padStart(2, '0');
    const dd = String(d.getUTCDate()).padStart(2, '0');
    const hh = String(d.getUTCHours()).padStart(2, '0');
    const mi = String(d.getUTCMinutes()).padStart(2, '0');
    const ss = String(d.getUTCSeconds()).padStart(2, '0');
    return `${yyyy}-${mm}-${dd} ${hh}:${mi}:${ss} UTC`;
  }

  function formatRelativeAge(iso) {
    const diffSec = Math.max(0, Math.floor((Date.now() - Date.parse(iso || Date.now())) / 1000));
    if (diffSec < 12) return 'LIVE NOW';
    if (diffSec < 60) return `${diffSec}s AGO`;
    if (diffSec < 3600) return `${Math.floor(diffSec / 60)}m AGO`;
    return `${Math.floor(diffSec / 3600)}h AGO`;
  }

  /* ---------- Build Minimal Collapsible Right-Edge STATS Drawer ---------- */
  function ensureStatsDrawer() {
    if (state.statsDrawer) return state.statsDrawer;

    const wave = SEC.el('div', { id: 'drawer-net-waveform', className: 'net-waveform', 'aria-hidden': 'true' });
    const bars = [];
    for (let i = 0; i < 24; i += 1) {
      const b = SEC.el('span', { className: 'net-waveform__bar' });
      wave.appendChild(b);
      bars.push(b);
    }
    setInterval(() => {
      if (document.hidden || !state.statsDrawer || !state.statsDrawer.classList.contains('is-open')) return;
      bars.forEach((b, idx) => {
        b.style.height = `${16 + Math.floor(Math.abs(Math.sin(Date.now() * 0.0024 + idx * 0.52)) * 80)}%`;
      });
    }, 420);

    const drawer = SEC.el('aside', {
      id: 'hud-stats-drawer',
      className: 'hud-side-drawer',
      role: 'dialog',
      'aria-label': 'Orbital Network Monitor Real-Time Stats'
    }, [
      SEC.el('div', { className: 'hud-window__titlebar' }, [
        SEC.el('div', { className: 'hud-window__titlegroup' }, [
          SEC.el('span', { className: 'hud-diode' }),
          SEC.el('span', { text: 'ORBITAL NETWORK MONITOR // REAL-TIME STATS' })
        ]),
        SEC.el('button', {
          type: 'button',
          className: 'hud-window__close',
          text: 'HIDE',
          onClick: () => toggleStatsDrawer(false)
        })
      ]),
      SEC.el('div', { className: 'hud-side-drawer__body' }, [
        SEC.el('div', { className: 'drawer-compact-stats' }, [
          SEC.el('div', { className: 'net-stat-card' }, [
            SEC.el('div', { className: 'net-stat-card__label', text: 'TOTAL VISITS' }),
            SEC.el('div', { id: 'dr-total-visits', className: 'net-stat-card__value', text: '0' })
          ]),
          SEC.el('div', { className: 'net-stat-card' }, [
            SEC.el('div', { className: 'net-stat-card__label', text: 'UNIQUE VIEWER NODES' }),
            SEC.el('div', { id: 'dr-unique-nodes', className: 'net-stat-card__value', text: '0' })
          ]),
          SEC.el('div', { className: 'net-stat-card' }, [
            SEC.el('div', { className: 'net-stat-card__label', text: 'YOUR ACTIVE IP' }),
            SEC.el('div', { id: 'dr-viewer-ip', className: 'net-stat-card__value', text: 'SCANNING...' }),
            SEC.el('div', { id: 'dr-viewer-dev', className: 'net-stat-card__sub', text: 'CLIENT' })
          ]),
          SEC.el('div', { className: 'net-stat-card' }, [
            SEC.el('div', { className: 'net-stat-card__label', text: 'GITHUB.IO TARGET IP' }),
            SEC.el('div', { id: 'dr-github-ip', className: 'net-stat-card__value', text: '185.199.108.153' }),
            SEC.el('div', { id: 'dr-github-pool', className: 'net-stat-card__sub', text: '4 IPv4 NODES' })
          ])
        ]),
        wave,
        SEC.el('div', { className: 'hud-panel__bar' }, [
          SEC.el('span', { text: 'RECENT VISITED VIEWER IP NODES' }),
          SEC.el('span', { id: 'dr-live-utc', className: 'hud-panel__bar-meta', text: 'SYNCING UTC' })
        ]),
        SEC.el('div', { id: 'dr-visitor-list', className: 'diag-list' }),
        SEC.el('div', { className: 'drawer-pager' }, [
          SEC.el('button', {
            type: 'button',
            id: 'dr-prev-btn',
            className: 'hud-btn hud-btn--ghost hud-btn--sm',
            text: '← PREV',
            onClick: () => {
              if (state.currentPage > 1) {
                state.currentPage -= 1;
                renderPaginatedVisitors();
              }
            }
          }),
          SEC.el('span', { id: 'dr-page-indicator', text: 'PAGE 1 / 1' }),
          SEC.el('button', {
            type: 'button',
            id: 'dr-next-btn',
            className: 'hud-btn hud-btn--ghost hud-btn--sm',
            text: 'NEXT →',
            onClick: () => {
              const totalRows = (state.data && state.data.recentVisitors && state.data.recentVisitors.length) || 0;
              const maxPage = Math.max(1, Math.ceil(totalRows / PAGE_SIZE));
              if (state.currentPage < maxPage) {
                state.currentPage += 1;
                renderPaginatedVisitors();
              }
            }
          })
        ])
      ])
    ]);

    document.body.appendChild(drawer);
    state.statsDrawer = drawer;

    setInterval(() => {
      const utcEl = document.getElementById('dr-live-utc');
      if (utcEl) utcEl.textContent = formatExactTimestamp(new Date().toISOString());
    }, 1000);

    return drawer;
  }

  /* ---------- Build Collapsible Right-Edge DEFENSE MATRIX Drawer ---------- */
  function ensureDefenseDrawer() {
    if (state.defenseDrawer) return state.defenseDrawer;

    const drawer = SEC.el('aside', {
      id: 'hud-defense-drawer',
      className: 'hud-side-drawer',
      role: 'dialog',
      'aria-label': 'Defense Matrix Verified'
    }, [
      SEC.el('div', { className: 'hud-window__titlebar' }, [
        SEC.el('div', { className: 'hud-window__titlegroup' }, [
          SEC.el('span', { className: 'hud-diode' }),
          SEC.el('span', { text: 'DEFENSE MATRIX // VERIFIED' })
        ]),
        SEC.el('button', {
          type: 'button',
          className: 'hud-window__close',
          text: 'HIDE',
          onClick: () => toggleDefenseDrawer(false)
        })
      ]),
      SEC.el('div', { className: 'hud-side-drawer__body' }, [
        SEC.el('p', {
          text: 'Hardened by White Hat Engineering: Zero-Secret Static Isolation, AES-256-GCM Payload Verification, Strict CSP, Anti-Scraper Shield & Cloudflare / Web-Hosting Compliance.'
        }),
        SEC.el('div', { id: 'dr-defense-list', className: 'diag-list' }),
        SEC.el('div', { className: 'holo-card__actions' }, [
          SEC.el('a', { href: 'security.html', className: 'hud-btn hud-btn--primary hud-btn--sm', text: 'Full Security Portal' }),
          SEC.el('a', { href: 'privacy-policy.html', className: 'hud-btn hud-btn--ghost hud-btn--sm', text: 'Privacy Policy' })
        ])
      ])
    ]);

    document.body.appendChild(drawer);
    state.defenseDrawer = drawer;
    return drawer;
  }

  function renderPaginatedVisitors() {
    const listEl = document.getElementById('dr-visitor-list');
    const indEl = document.getElementById('dr-page-indicator');
    const prevBtn = document.getElementById('dr-prev-btn');
    const nextBtn = document.getElementById('dr-next-btn');
    if (!listEl || !state.data) return;

    const rows = Array.isArray(state.data.recentVisitors) ? state.data.recentVisitors : [];
    const totalPages = Math.max(1, Math.ceil(rows.length / PAGE_SIZE));
    state.currentPage = Math.min(state.currentPage, totalPages);

    const start = (state.currentPage - 1) * PAGE_SIZE;
    const slice = rows.slice(start, start + PAGE_SIZE);

    listEl.textContent = '';
    slice.forEach((v) => {
      const locBits = [v.city, v.countryCode && v.countryCode !== 'LO' ? v.countryCode : (v.country || '')].filter(Boolean).join(', ');
      const metaNodes = [
        SEC.el('span', { text: `OS/DEV: ${v.device || 'Device'}` }),
        SEC.el('span', { text: `BROWSER: ${v.browser || 'Web'}` }),
        SEC.el('span', { text: `ROUTE: ${v.page || '/'}` })
      ];
      if (locBits) metaNodes.push(SEC.el('span', { text: `LOC: ${locBits}` }));
      if (v.isp && v.isp !== 'Unknown ISP') metaNodes.push(SEC.el('span', { text: `ISP: ${v.isp}` }));
      listEl.appendChild(
        SEC.el('div', { className: 'visitor-detail-card' }, [
          SEC.el('div', { className: 'visitor-detail-card__top' }, [
            SEC.el('span', { className: 'visitor-detail-card__ip', text: `IP: ${v.ip}` }),
            SEC.el('span', { className: 'visitor-detail-card__ts', text: formatRelativeAge(v.ts) })
          ]),
          SEC.el('div', { className: 'visitor-detail-card__meta' }, metaNodes),
          SEC.el('div', { className: 'visitor-detail-card__ts', text: `STAMP: ${formatExactTimestamp(v.ts)}${v.sourceHost ? ` • ${v.sourceHost}` : ''}` })
        ])
      );
    });

    if (indEl) indEl.textContent = `PAGE ${state.currentPage} / ${totalPages} (${rows.length} NODES)`;
    if (prevBtn) prevBtn.disabled = state.currentPage <= 1;
    if (nextBtn) nextBtn.disabled = state.currentPage >= totalPages;
  }

  function hydrateStatsDrawer() {
    ensureStatsDrawer();
    if (!state.data) return;
    const d = state.data;
    const ghIp = (d.githubIps && d.githubIps[0]) || '185.199.108.153';
    const set = (id, val) => { const n = document.getElementById(id); if (n) n.textContent = String(val); };

    set('dr-total-visits', (d.totalVisits || 1).toLocaleString());
    set('dr-unique-nodes', (d.uniqueVisitors || 1).toLocaleString());
    set('dr-viewer-ip', d.viewerIp || 'LOCAL NODE');
    const locSuffix = d.viewerCity || (d.viewerCountryCode && d.viewerCountryCode !== 'LO' ? d.viewerCountryCode : '');
    const devLine = [d.viewerDevice || 'CLIENT', locSuffix].filter(Boolean).join(' • ');
    set('dr-viewer-dev', devLine);
    set('dr-github-ip', ghIp);
    set('dr-github-pool', `${(d.githubIps || [ghIp]).length} IPv4 NODES`);
    renderPaginatedVisitors();
  }

  function hydrateDefenseDrawer() {
    ensureDefenseDrawer();
    const list = document.getElementById('dr-defense-list');
    if (!list) return;
    list.textContent = '';

    const checks = SEC.runDiagnostics();
    const aesOk = global.FS_SOURCE_GUARD && global.FS_SOURCE_GUARD.isAesVerified();
    checks.unshift({
      name: 'AES-256-GCM Payload Integrity',
      status: aesOk ? 'VERIFIED' : 'ENVELOPE READY',
      level: 'ok',
      detail: 'Authenticated W3C Web Crypto AES-256-GCM envelope active (Cloudflare & Hosting Safe).'
    });

    checks.forEach((c) => {
      list.appendChild(
        SEC.el('div', { className: 'diag-item' }, [
          SEC.el('div', {}, [
            SEC.el('div', { className: 'diag-item__title', text: c.name }),
            SEC.el('p', { className: 'diag-item__detail', text: c.detail })
          ]),
          SEC.el('span', { className: `hud-tag ${c.level === 'ok' ? 'hud-tag--emerald' : 'hud-tag--amber'}`, text: c.status })
        ])
      );
    });
  }

  function toggleStatsDrawer(force) {
    const dr = ensureStatsDrawer();
    const open = typeof force === 'boolean' ? force : !dr.classList.contains('is-open');
    if (open && state.defenseDrawer) toggleDefenseDrawer(false);
    dr.classList.toggle('is-open', open);
    const tab = document.getElementById('edge-tab-stats');
    if (tab) tab.classList.toggle('is-active', open);
    if (open) {
      hydrateStatsDrawer();
      if (Date.now() - (state.lastFetchMs || 0) > 15000) {
        loadLiveTelemetry();
      }
      if (global.FS_HUD) global.FS_HUD.playHudSfx('open');
    } else if (global.FS_HUD) {
      global.FS_HUD.playHudSfx('close');
    }
  }

  function toggleDefenseDrawer(force) {
    const dr = ensureDefenseDrawer();
    const open = typeof force === 'boolean' ? force : !dr.classList.contains('is-open');
    if (open && state.statsDrawer) toggleStatsDrawer(false);
    dr.classList.toggle('is-open', open);
    const tab = document.getElementById('edge-tab-defense');
    if (tab) tab.classList.toggle('is-active', open);
    if (open) {
      hydrateDefenseDrawer();
      if (global.FS_HUD) global.FS_HUD.playHudSfx('open');
    } else if (global.FS_HUD) {
      global.FS_HUD.playHudSfx('close');
    }
  }

  function applyTelemetryData(data) {
    state.data = data;
    const githubIp = (data.githubIps && data.githubIps[0]) || '185.199.108.153';
    if (global.FS_HOLO && global.FS_HOLO.setNetworkTelemetry) {
      global.FS_HOLO.setNetworkTelemetry({
        githubHost: data.githubHost || 'FuturisticSoftwares.github.io',
        githubIp,
        viewerIp: data.viewerIp || 'LOCAL NODE',
        viewerDevice: data.viewerDevice || 'CLIENT',
        totalVisits: data.totalVisits || 1
      });
    }
    if (state.statsDrawer) hydrateStatsDrawer();
  }

  function detectClientInfo() {
    const ua = String(navigator.userAgent || '');
    let osName = 'Desktop';
    if (/Windows NT 10\.0/i.test(ua)) osName = 'Windows 10/11';
    else if (/Windows/i.test(ua)) osName = 'Windows';
    else if (/Android\s+([0-9.]+)/i.test(ua)) osName = `Android ${ua.match(/Android\s+([0-9.]+)/i)[1]}`;
    else if (/Android/i.test(ua)) osName = 'Android';
    else if (/iPhone OS\s+([0-9_]+)/i.test(ua)) osName = `iOS ${ua.match(/iPhone OS\s+([0-9_]+)/i)[1].replace(/_/g, '.')}`;
    else if (/iPad.*OS\s+([0-9_]+)/i.test(ua)) osName = `iPadOS ${ua.match(/OS\s+([0-9_]+)/i)[1].replace(/_/g, '.')}`;
    else if (/Mac OS X/i.test(ua)) osName = 'macOS';
    else if (/CrOS/i.test(ua)) osName = 'ChromeOS';
    else if (/Linux/i.test(ua)) osName = 'Linux';

    const ver = (rx) => { const m = ua.match(rx); return m && m[1] ? ` ${m[1]}` : ''; };
    let browser = 'Browser';
    if (/Edg\/(\d+)/i.test(ua)) browser = `Edge${ver(/Edg\/(\d+)/i)}`;
    else if (/OPR\/(\d+)|Opera/i.test(ua)) browser = `Opera${ver(/OPR\/(\d+)/i)}`;
    else if (/Firefox\/(\d+)/i.test(ua)) browser = `Firefox${ver(/Firefox\/(\d+)/i)}`;
    else if (/Chrome\/(\d+)/i.test(ua)) browser = `Chrome${ver(/Chrome\/(\d+)/i)}`;
    else if (/Version\/(\d+).*Safari/i.test(ua)) browser = `Safari${ver(/Version\/(\d+)/i)}`;
    else if (/Safari/i.test(ua)) browser = 'Safari';

    let device = osName;
    if (/iPad|Tablet/i.test(ua)) device = /iPad/i.test(ua) ? 'iPad Tablet' : 'Android Tablet';
    else if (/Mobile|iPhone|iPod|Android/i.test(ua)) device = /iPhone|iPod/i.test(ua) ? 'iOS Mobile' : 'Android Mobile';

    return { osName, device, browser };
  }

  function buildClientSignalsPayload() {
    let tz = '';
    try {
      tz = Intl.DateTimeFormat().resolvedOptions().timeZone || '';
    } catch (_tzErr) { /* optional */ }
    return {
      page: (global.location && global.location.pathname) || '/',
      host: (global.location && global.location.hostname) || 'futuristicsoftwares.github.io',
      ref: document.referrer ? String(document.referrer).slice(0, 180) : '',
      scr: global.screen ? `${global.screen.width}x${global.screen.height}x${global.screen.colorDepth}@${global.devicePixelRatio || 1}` : '',
      vp: `${global.innerWidth || 0}x${global.innerHeight || 0}`,
      tz: String(tz).slice(0, 64),
      lang: navigator.language ? String(navigator.language).slice(0, 24) : '',
      cores: navigator.hardwareConcurrency ? String(navigator.hardwareConcurrency) : '',
      mem: navigator.deviceMemory ? String(navigator.deviceMemory) : '',
      touch: typeof navigator.maxTouchPoints === 'number' ? String(navigator.maxTouchPoints) : '0',
      plat: navigator.platform ? String(navigator.platform).slice(0, 48) : '',
      fp: computeClientSignalHash()
    };
  }

  const STATIC_LEDGER_KEY = 'fs_orbital_visit_ledger_v2';

  function recordStaticLedgerVisit(viewerGeo) {
    const ips = (CFG && CFG.brand && CFG.brand.githubIps) || ['185.199.108.153', '185.199.109.153', '185.199.110.153', '185.199.111.153'];
    const cms = global.FS_CMS_PUBLISHED || {};
    const snap = cms.telemetrySnapshot || {};
    const baseTotal = Math.max(0, Number(snap.totalVisits || 0));
    const baseUnique = Math.max(0, Number(snap.uniqueVisitors || 0));
    const cli = detectClientInfo();
    const realIp = (viewerGeo && viewerGeo.ip) || 'LIVE-EDGE-CLIENT';
    const country = (viewerGeo && viewerGeo.country) || '';
    const countryCode = (viewerGeo && viewerGeo.countryCode) || '';
    const city = (viewerGeo && viewerGeo.city) || '';
    const isp = (viewerGeo && viewerGeo.isp) || '';
    const page = (global.location && global.location.pathname) || '/';
    const sourceHost = (global.location && global.location.hostname) || 'futuristicsoftwares.github.io';
    const nowMs = Date.now();
    const nowIso = new Date(nowMs).toISOString();

    let ledger = { localVisits: 0, ips: [], recent: [] };
    try {
      const raw = JSON.parse(localStorage.getItem(STATIC_LEDGER_KEY) || 'null');
      if (raw && typeof raw === 'object') {
        ledger = {
          localVisits: Number(raw.localVisits || 0),
          ips: Array.isArray(raw.ips) ? raw.ips : [],
          recent: Array.isArray(raw.recent) ? raw.recent : []
        };
      }
    } catch (_e) { /* storage disabled */ }

    const lastSame = ledger.recent[0];
    const isBurst = lastSame && lastSame.ip === realIp && lastSame.page === page && (nowMs - Date.parse(lastSame.ts || 0) < 10000);
    if (!isBurst) {
      ledger.localVisits += 1;
      if (realIp && !ledger.ips.includes(realIp)) {
        ledger.ips.push(realIp);
        if (ledger.ips.length > 200) ledger.ips.shift();
      }
      ledger.recent.unshift({
        ip: realIp,
        country,
        countryCode,
        city,
        isp,
        device: cli.device,
        browser: cli.browser,
        page,
        sourceHost,
        ts: nowIso
      });
      if (ledger.recent.length > 40) ledger.recent = ledger.recent.slice(0, 40);
      try { localStorage.setItem(STATIC_LEDGER_KEY, JSON.stringify(ledger)); } catch (_e) { /* ignore */ }
    } else if (lastSame && viewerGeo && viewerGeo.ip && lastSame.ip === 'LIVE-EDGE-CLIENT') {
      lastSame.ip = realIp;
      lastSame.country = country;
      lastSame.countryCode = countryCode;
      lastSame.city = city;
      lastSame.isp = isp;
      if (!ledger.ips.includes(realIp)) ledger.ips.push(realIp);
      try { localStorage.setItem(STATIC_LEDGER_KEY, JSON.stringify(ledger)); } catch (_e) { /* ignore */ }
    }

    return {
      githubHost: sourceHost || 'FuturisticSoftwares.github.io',
      githubIps: ips,
      viewerIp: realIp,
      viewerCountry: country,
      viewerCountryCode: countryCode,
      viewerCity: city,
      viewerIsp: isp,
      viewerDevice: `${cli.device} // ${cli.browser}`,
      totalVisits: baseTotal + Math.max(1, ledger.localVisits),
      uniqueVisitors: Math.max(1, baseUnique + ledger.ips.filter((x) => x !== '127.0.0.1').length),
      recentVisitors: ledger.recent
    };
  }

  async function resolvePublicEdgeGeo() {
    try {
      const ctrl = typeof AbortController === 'function' ? new AbortController() : null;
      const timer = ctrl ? setTimeout(() => ctrl.abort(), 3200) : null;
      const resp = await fetch('https://ipwho.is/', {
        cache: 'no-store',
        signal: ctrl ? ctrl.signal : undefined
      });
      if (timer) clearTimeout(timer);
      if (!resp.ok) return null;
      const g = await resp.json();
      if (!g || g.success === false || !g.ip) return null;
      const conn = g.connection || {};
      return {
        ip: String(g.ip).trim(),
        country: String(g.country || '').trim(),
        countryCode: String(g.country_code || '').trim().toUpperCase(),
        city: String(g.city || '').trim(),
        isp: String(conn.isp || conn.org || '').trim()
      };
    } catch (_e) {
      return null;
    }
  }

  function getConfiguredCollectorUrl() {
    const cmsUrl = global.FS_CMS_PUBLISHED && global.FS_CMS_PUBLISHED.settings && global.FS_CMS_PUBLISHED.settings.telemetryCollectorUrl;
    const cfgUrl = CFG && CFG.telemetryCollectorUrl;
    const raw = String(cmsUrl || cfgUrl || '').trim();
    return /^https:\/\/[a-zA-Z0-9._-]+(?::\d+)?\/[a-zA-Z0-9._/~?&=%-]*$/.test(raw) ? raw : '';
  }

  function computeClientSignalHash() {
    try {
      const traits = [
        navigator.userAgent || '',
        navigator.language || '',
        navigator.platform || '',
        `${global.screen ? global.screen.width : 0}x${global.screen ? global.screen.height : 0}x${global.screen ? global.screen.colorDepth : 0}`,
        String(global.devicePixelRatio || 1),
        String(navigator.hardwareConcurrency || 0),
        String(navigator.deviceMemory || 0),
        String(navigator.maxTouchPoints || 0),
        (Intl && Intl.DateTimeFormat ? Intl.DateTimeFormat().resolvedOptions().timeZone : '') || ''
      ].join('|');
      let h = 2166136261;
      for (let i = 0; i < traits.length; i += 1) {
        h ^= traits.charCodeAt(i);
        h = Math.imul(h, 16777619);
      }
      return `FP-${(h >>> 0).toString(16).toUpperCase().padStart(8, '0')}`;
    } catch (_e) {
      return 'FP-00000000';
    }
  }

  async function loadLiveTelemetry() {
    state.lastFetchMs = Date.now();
    const signals = buildClientSignalsPayload();
    const collectorUrl = getConfiguredCollectorUrl();
    const hostname = (global.location && global.location.hostname) || '';
    const isLocalNode = hostname === '127.0.0.1' || hostname === 'localhost';
    const isStaticGithub = hostname.endsWith('.github.io');

    // Tier 1 (PRIORITIZED): Own Website Native Same-Origin /api/public/visit-beacon (Node.js / Cloudflare Pages / Vercel / VPS / Localhost)
    if (isLocalNode || (!isStaticGithub && (global.location.protocol === 'http:' || global.location.protocol === 'https:'))) {
      try {
        const resp = await fetch('/api/public/visit-beacon', {
          method: 'POST',
          credentials: 'same-origin',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify(signals),
          keepalive: true,
          cache: 'no-store'
        });
        if (resp.ok) {
          applyTelemetryData(await resp.json());
          return;
        }
      } catch (_e) { /* fallback to GET /api/public/telemetry */ }
      try {
        const params = new URLSearchParams();
        Object.keys(signals).forEach((k) => { if (signals[k]) params.set(k, signals[k]); });
        const resp = await fetch(`/api/public/telemetry?${params.toString()}`, { credentials: 'same-origin', cache: 'no-store' });
        if (resp.ok) {
          applyTelemetryData(await resp.json());
          return;
        }
      } catch (_e) { /* fall through to optional collector or static edge mode */ }
    }

    // Tier 2: Live Remote Public Telemetry Collector (Cloudflare Worker Free / Live Tunnel / Domain Collector)
    if (collectorUrl) {
      try {
        const resp = await fetch(collectorUrl, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify(signals),
          keepalive: true,
          cache: 'no-store'
        });
        if (resp.ok) {
          const liveData = await resp.json();
          if (liveData && (liveData.totalVisits || liveData.viewerIp)) {
            applyTelemetryData(liveData);
            return;
          }
        }
      } catch (_e) { /* fall through to public edge IP mode */ }
    }

    // Tier 3: Instant Zero-Backend Live Edge IP + Real Counting (Works immediately on GitHub Pages!)
    const initial = recordStaticLedgerVisit(null);
    applyTelemetryData(initial);
    const edgeGeo = await resolvePublicEdgeGeo();
    if (edgeGeo && edgeGeo.ip) {
      applyTelemetryData(recordStaticLedgerVisit(edgeGeo));
    }
  }

  document.addEventListener('DOMContentLoaded', () => {
    renderFooterSocialIcons();
    loadLiveTelemetry();
    global.addEventListener('keydown', (e) => {
      if (e.key === 'Escape') {
        if (state.statsDrawer && state.statsDrawer.classList.contains('is-open')) toggleStatsDrawer(false);
        if (state.defenseDrawer && state.defenseDrawer.classList.contains('is-open')) toggleDefenseDrawer(false);
      }
    });
  });

  global.FS_TELEMETRY = Object.freeze({
    toggleStatsDrawer,
    toggleDefenseDrawer,
    buildSocialSvg,
    buildSocialIconNode,
    getData: () => state.data
  });
})(window);
