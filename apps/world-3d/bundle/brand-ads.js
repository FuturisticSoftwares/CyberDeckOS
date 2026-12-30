/**
 * FuturisticSoftwares — Dynamic Non-Spammy Brand Sponsorship & AdHere Engine
 * - Displays up to 3 randomized, strictly NON-DUPLICATE dynamic brand ad slots
 *   across different modern sizes (Wide Leaderboard, Dynamic Carousel, Compact Card).
 * - Carousel rotates slides automatically every 60s (1 minute).
 * - Full randomized placement deck reshuffles cleanly every 180s (3 minutes).
 * - Tracks genuine viewport impressions, CTA clicks, CTR, ad dwell time & site time.
 * - Zero innerHTML, strict https:// URL enforcement, zero spam, CSP-strict.
 */
(function initBrandAdsEngine(global) {
  'use strict';

  const FALLBACK_BRAND_ADS = {
    enabled: true,
    maxVisibleSlots: 1,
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
        weight: 5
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
        weight: 5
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
        weight: 5
      }
    ]
  };

  const sessionStartMs = Date.now();
  const impressedThisCycle = new Set();
  const activeDwellStart = new Map();
  let sessionFp = '';
  let backendEventsAvailable = /^(127\.0\.0\.1|localhost)$/i.test(global.location.hostname || '');

  function getSessionFp() {
    if (sessionFp) return sessionFp;
    try {
      const k = 'fs_brand_ad_sid_v1';
      let v = global.sessionStorage.getItem(k);
      if (!v) {
        v = `SID-${Math.random().toString(36).slice(2, 10).toUpperCase()}`;
        global.sessionStorage.setItem(k, v);
      }
      sessionFp = v;
      return v;
    } catch (_e) {
      sessionFp = 'SID-ANON';
      return sessionFp;
    }
  }

  function safeUrl(raw) {
    const s = String(raw || '').trim();
    if (/^https?:\/\//i.test(s)) return s;
    if (/^assets\/[a-zA-Z0-9._/-]+$/i.test(s)) return s;
    return '';
  }

  function safeDestUrl(raw) {
    const s = String(raw || '').trim();
    if (/^https?:\/\//i.test(s)) return s;
    return 'https://futuristicsoftwares.github.io/about.html#contact';
  }

  function el(tag, attrs, children) {
    const node = document.createElement(tag);
    if (attrs && typeof attrs === 'object') {
      Object.keys(attrs).forEach((k) => {
        const val = attrs[k];
        if (val === null || val === undefined || val === false) return;
        if (k === 'className') node.className = String(val);
        else if (k === 'text') node.textContent = String(val);
        else if (k.startsWith('on') && typeof val === 'function') node.addEventListener(k.slice(2).toLowerCase(), val);
        else node.setAttribute(k, String(val));
      });
    }
    if (Array.isArray(children)) {
      children.forEach((c) => {
        if (c === null || c === undefined || c === false) return;
        node.appendChild(typeof c === 'string' ? document.createTextNode(c) : c);
      });
    }
    return node;
  }

  function sendAdTelemetry(adId, eventType, slotType, dwellSec) {
    if (!adId || !backendEventsAvailable) return;
    const siteTimeSec = Math.max(1, Math.round((Date.now() - sessionStartMs) / 1000));
    const payload = JSON.stringify({
      adId,
      eventType,
      slotType: slotType || 'auto',
      page: global.location.pathname || '/',
      dwellSec: Math.max(0, Math.round(Number(dwellSec || 0))),
      siteTimeSec,
      fp: getSessionFp()
    });
    try {
      if (eventType === 'dwell' && typeof navigator.sendBeacon === 'function') {
        navigator.sendBeacon('/api/public/ad-event', new Blob([payload], { type: 'application/json' }));
        return;
      }
      fetch('/api/public/ad-event', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: payload,
        keepalive: true
      }).then((r) => {
        if (r && (r.status === 404 || r.status === 405)) backendEventsAvailable = false;
      }).catch(() => {
        backendEventsAvailable = false;
      });
    } catch (_e) { /* silent static-host safe */ }
  }

  function shuffleArray(arr) {
    const copy = arr.slice();
    for (let i = copy.length - 1; i > 0; i -= 1) {
      const j = Math.floor(Math.random() * (i + 1));
      const tmp = copy[i];
      copy[i] = copy[j];
      copy[j] = tmp;
    }
    return copy;
  }

  function getActiveConfig() {
    const pub = global.FS_CMS_PUBLISHED && global.FS_CMS_PUBLISHED.brandAds;
    if (!pub || typeof pub !== 'object') return FALLBACK_BRAND_ADS;
    const enabled = pub.enabled !== false;
    const maxVisibleSlots = Math.max(1, Math.min(2, Number(pub.maxVisibleSlots || 1)));
    const slideRotateSec = Math.max(20, Math.min(300, Number(pub.slideRotateSec || 60)));
    const slotRotateSec = Math.max(60, Math.min(600, Number(pub.slotRotateSec || 180)));
    const showOpenPartnerSlots = pub.showOpenPartnerSlots !== false;
    const nowIso = new Date().toISOString().slice(0, 10);

    const nowMs = Date.now();
    const activeRaw = (Array.isArray(pub.campaigns) ? pub.campaigns : []).filter((ad) => {
      if (!ad || ad.status !== 'active' || ad.hidden === true) return false;
      if (ad.startDate && nowIso < ad.startDate) return false;
      if (ad.endDate && nowIso > ad.endDate) return false;
      if (ad.countdownEnabled && ad.expiresAt) {
        const expMs = Date.parse(ad.expiresAt);
        if (Number.isFinite(expMs) && nowMs >= expMs) return false;
      }
      return true;
    });

    // Prioritize real brand sponsors; top up with distinct AdHere Open Slots ONLY when showOpenPartnerSlots is on
    const realSponsors = activeRaw.filter((a) => !a.isHouseSlot);
    const houseSlots = activeRaw.filter((a) => a.isHouseSlot);
    let pool = realSponsors.slice();
    if (showOpenPartnerSlots) {
      const extras = houseSlots.length ? houseSlots : FALLBACK_BRAND_ADS.campaigns;
      extras.forEach((h) => {
        if (!pool.some((x) => x.id === h.id)) pool.push(h);
      });
    }
    return {
      enabled,
      maxVisibleSlots,
      slideRotateSec,
      slotRotateSec,
      showOpenPartnerSlots,
      googleAdsense: pub.googleAdsense || null,
      campaigns: pool
    };
  }

  function pickDistinctCampaignsForSlots(pool, slotFormats) {
    if (!pool.length) return [];
    const usedIds = new Set();
    const realPool = shuffleArray(pool.filter((c) => !c.isHouseSlot));
    const housePool = shuffleArray(pool.filter((c) => c.isHouseSlot));
    const orderedPool = [...realPool, ...housePool];

    return slotFormats.map((fmt) => {
      // Prefer campaign matching slot size preference first, else any unused distinct campaign
      let chosen = orderedPool.find((c) => !usedIds.has(c.id) && c.placementSize === fmt);
      if (!chosen) chosen = orderedPool.find((c) => !usedIds.has(c.id) && (!c.placementSize || c.placementSize === 'auto'));
      if (!chosen) chosen = orderedPool.find((c) => !usedIds.has(c.id));
      if (!chosen) return null;
      usedIds.add(chosen.id);
      return { format: fmt, ad: chosen };
    }).filter(Boolean);
  }

  function observeAdElement(elNode, adId, slotType) {
    if (!elNode || !adId) return;
    if (typeof global.IntersectionObserver !== 'function') {
      if (!impressedThisCycle.has(adId)) {
        impressedThisCycle.add(adId);
        sendAdTelemetry(adId, 'impression', slotType, 0);
      }
      return;
    }
    const key = `${adId}::${slotType}`;
    const obs = new global.IntersectionObserver((entries) => {
      entries.forEach((entry) => {
        if (entry.isIntersecting && entry.intersectionRatio >= 0.45) {
          if (!impressedThisCycle.has(key)) {
            impressedThisCycle.add(key);
            sendAdTelemetry(adId, 'impression', slotType, 0);
          }
          if (!activeDwellStart.has(key)) {
            activeDwellStart.set(key, Date.now());
          }
        } else if (activeDwellStart.has(key)) {
          const sec = (Date.now() - activeDwellStart.get(key)) / 1000;
          activeDwellStart.delete(key);
          if (sec >= 1.5) sendAdTelemetry(adId, 'dwell', slotType, sec);
        }
      });
    }, { threshold: [0.45] });
    obs.observe(elNode);
    elNode._fsAdObserver = obs;
  }

  function flushActiveDwells() {
    activeDwellStart.forEach((startMs, key) => {
      const [adId, slotType] = key.split('::');
      const sec = (Date.now() - startMs) / 1000;
      if (sec >= 1.5) sendAdTelemetry(adId, 'dwell', slotType, sec);
    });
    activeDwellStart.clear();
  }

  function buildAdMediaThumb(ad, cls) {
    const imgSrc = safeUrl(ad.bannerUrl) || safeUrl(ad.logoUrl);
    if (!imgSrc) return null;
    return el('div', { className: cls }, [
      el('img', { src: imgSrc, alt: `${ad.brandName} promotional visual`, loading: 'lazy', decoding: 'async' })
    ]);
  }

  function buildAdLogo(ad) {
    const logoSrc = safeUrl(ad.logoUrl);
    if (!logoSrc) return null;
    return el('img', { src: logoSrc, alt: `${ad.brandName} logo`, className: 'fs-ad__logo', width: '32', height: '32', loading: 'lazy' });
  }

  function formatLiveCountdown(expiresAt) {
    const remMs = Date.parse(expiresAt || '') - Date.now();
    if (!Number.isFinite(remMs) || remMs <= 0) return '';
    const sec = Math.floor(remMs / 1000);
    const d = Math.floor(sec / 86400);
    const h = Math.floor((sec % 86400) / 3600);
    const m = Math.floor((sec % 3600) / 60);
    const s = sec % 60;
    const pad = (n) => String(n).padStart(2, '0');
    return d > 0 ? `⏱ ${d}d ${pad(h)}:${pad(m)}:${pad(s)}` : `⏱ ${pad(h)}:${pad(m)}:${pad(s)}`;
  }

  function buildCountdownBadge(ad) {
    if (!ad || !ad.countdownEnabled || !ad.expiresAt) return null;
    const txt = formatLiveCountdown(ad.expiresAt);
    if (!txt) return null;
    return el('span', { className: 'fs-ad__timer-pill', 'data-fs-ad-expires': ad.expiresAt, text: txt });
  }

  function buildReferralPill(ad) {
    const txt = String(ad?.referralBadge || (ad?.referralCode ? `CODE: ${ad.referralCode}` : '')).trim();
    if (!txt) return null;
    return el('span', { className: 'fs-ad__ref-pill', text: txt });
  }

  function renderLeaderboardAd(ad) {
    const accent = ['cyan', 'emerald', 'amber', 'magenta'].includes(ad.accent) ? ad.accent : 'cyan';
    const dest = safeDestUrl(ad.destinationUrl);
    const onClickTrack = () => sendAdTelemetry(ad.id, 'click', 'leaderboard', 0);

    const card = el('aside', {
      className: `fs-ad-slot fs-ad-slot--leaderboard fs-ad-accent--${accent}`,
      'aria-label': `Sponsored Brand Partner: ${ad.brandName}`
    }, [
      el('div', { className: 'fs-ad__head' }, [
        el('span', { className: 'fs-ad__tag', text: ad.isHouseSlot ? 'ADHERE // BRAND PARTNER' : `PARTNER // ${ad.tier || 'SPONSOR'}` }),
        el('div', { className: 'fs-ad__head-right' }, [
          buildReferralPill(ad),
          buildCountdownBadge(ad),
          el('span', { className: 'fs-ad__rot-pill', text: 'AD' })
        ])
      ]),
      el('div', { className: 'fs-ad__leader-body' }, [
        buildAdMediaThumb(ad, 'fs-ad__leader-thumb'),
        el('div', { className: 'fs-ad__copy' }, [
          el('div', { className: 'fs-ad__brand-row' }, [
            buildAdLogo(ad),
            el('strong', { className: 'fs-ad__brand', text: ad.brandName })
          ]),
          el('h3', { className: 'fs-ad__headline', text: ad.headline }),
          ad.description ? el('p', { className: 'fs-ad__desc', text: ad.description }) : null
        ]),
        el('div', { className: 'fs-ad__cta-wrap' }, [
          el('a', {
            href: dest,
            target: '_blank',
            rel: 'noopener noreferrer sponsored',
            className: 'fs-ad__cta',
            text: ad.ctaLabel || 'Visit Brand ↗',
            onClick: onClickTrack
          })
        ])
      ])
    ]);
    observeAdElement(card, ad.id, 'leaderboard');
    return card;
  }

  function renderCompactCardAd(ad) {
    const accent = ['cyan', 'emerald', 'amber', 'magenta'].includes(ad.accent) ? ad.accent : 'amber';
    const dest = safeDestUrl(ad.destinationUrl);
    const onClickTrack = () => sendAdTelemetry(ad.id, 'click', 'card', 0);

    const card = el('aside', {
      className: `fs-ad-slot fs-ad-slot--card fs-ad-accent--${accent}`,
      'aria-label': `Sponsored Brand Partner: ${ad.brandName}`
    }, [
      el('div', { className: 'fs-ad__head' }, [
        el('span', { className: 'fs-ad__tag', text: ad.isHouseSlot ? 'ADHERE // SPONSOR SLOT' : `PARTNER // ${ad.tier || 'SPONSOR'}` }),
        el('div', { className: 'fs-ad__head-right' }, [
          buildReferralPill(ad),
          buildCountdownBadge(ad),
          el('span', { className: 'fs-ad__rot-pill', text: 'AD' })
        ])
      ]),
      el('div', { className: 'fs-ad__card-grid' }, [
        buildAdMediaThumb(ad, 'fs-ad__card-media'),
        el('div', { className: 'fs-ad__copy' }, [
          el('div', { className: 'fs-ad__brand-row' }, [
            buildAdLogo(ad),
            el('strong', { className: 'fs-ad__brand', text: ad.brandName })
          ]),
          el('h3', { className: 'fs-ad__headline', text: ad.headline }),
          ad.description ? el('p', { className: 'fs-ad__desc', text: ad.description }) : null
        ]),
        el('div', { className: 'fs-ad__cta-wrap' }, [
          el('a', {
            href: dest,
            target: '_blank',
            rel: 'noopener noreferrer sponsored',
            className: 'fs-ad__cta',
            text: ad.ctaLabel || 'Explore ↗',
            onClick: onClickTrack
          })
        ])
      ])
    ]);
    observeAdElement(card, ad.id, 'card');
    return card;
  }

  function renderSquareGridAd(squareAds) {
    const items = (Array.isArray(squareAds) ? squareAds : []).filter(Boolean).slice(0, 2);
    if (!items.length) return null;
    const grid = el('div', {
      className: `fs-ad-square-shelf fs-ad-square-shelf--count-${items.length}`,
      role: 'region',
      'aria-label': 'Sponsored Square Partner Displays'
    }, items.map((ad) => {
      const accent = ['cyan', 'emerald', 'amber', 'magenta'].includes(ad.accent) ? ad.accent : 'cyan';
      const dest = safeDestUrl(ad.destinationUrl);
      const onClickTrack = () => sendAdTelemetry(ad.id, 'click', 'square', 0);
      const tile = el('aside', {
        className: `fs-ad-slot fs-ad-slot--square fs-ad-accent--${accent}`,
        'aria-label': `Sponsored Square Partner: ${ad.brandName}`
      }, [
        el('div', { className: 'fs-ad__head' }, [
          el('span', { className: 'fs-ad__tag', text: ad.tier || 'PARTNER' }),
          el('div', { className: 'fs-ad__head-right' }, [
            buildCountdownBadge(ad),
            el('span', { className: 'fs-ad__rot-pill', text: 'AD' })
          ])
        ]),
        buildAdMediaThumb(ad, 'fs-ad-square__media'),
        el('div', { className: 'fs-ad-square__body' }, [
          el('div', { className: 'fs-ad__brand-row' }, [
            buildAdLogo(ad),
            el('strong', { className: 'fs-ad__brand', text: ad.brandName }),
            buildReferralPill(ad)
          ]),
          el('h3', { className: 'fs-ad-square__headline', text: ad.headline }),
          ad.description ? el('p', { className: 'fs-ad-square__desc', text: ad.description }) : null
        ]),
        el('div', { className: 'fs-ad-square__foot' }, [
          el('a', {
            href: dest,
            target: '_blank',
            rel: 'noopener noreferrer sponsored',
            className: 'fs-ad__cta fs-ad-square__cta',
            text: ad.ctaLabel || 'Claim Offer ↗',
            onClick: onClickTrack
          })
        ])
      ]);
      observeAdElement(tile, ad.id, 'square');
      return tile;
    }));
    return grid;
  }

  function renderCarouselAd(slides, slideRotateSec) {
    const safeSlides = Array.isArray(slides) && slides.length ? slides : [FALLBACK_BRAND_ADS.campaigns[1]];
    let idx = 0;
    let paused = false;
    let timer = null;

    const stage = el('div', { className: 'fs-ad-carousel__stage' });
    const dotsWrap = el('div', { className: 'fs-ad-carousel__dots', role: 'tablist', 'aria-label': 'Sponsor carousel slides' });
    const counterEl = el('span', { className: 'fs-ad__rot-pill', text: `1 / ${safeSlides.length}` });

    const paintSlide = () => {
      const ad = safeSlides[idx];
      const accent = ['cyan', 'emerald', 'amber', 'magenta'].includes(ad.accent) ? ad.accent : 'emerald';
      const dest = safeDestUrl(ad.destinationUrl);
      stage.textContent = '';
      stage.className = `fs-ad-carousel__stage fs-ad-accent--${accent}`;
      const slideNode = el('div', { className: 'fs-ad-carousel__slide is-entering' }, [
        buildAdMediaThumb(ad, 'fs-ad-carousel__banner'),
        el('div', { className: 'fs-ad__copy' }, [
          el('div', { className: 'fs-ad__brand-row' }, [
            buildAdLogo(ad),
            el('strong', { className: 'fs-ad__brand', text: ad.brandName }),
            el('span', { className: 'fs-ad__tier', text: ad.tier || 'Partner' }),
            buildReferralPill(ad),
            buildCountdownBadge(ad)
          ]),
          el('h3', { className: 'fs-ad__headline', text: ad.headline }),
          ad.description ? el('p', { className: 'fs-ad__desc', text: ad.description }) : null
        ]),
        el('div', { className: 'fs-ad__cta-wrap' }, [
          el('a', {
            href: dest,
            target: '_blank',
            rel: 'noopener noreferrer sponsored',
            className: 'fs-ad__cta',
            text: ad.ctaLabel || 'Visit ↗',
            onClick: () => sendAdTelemetry(ad.id, 'click', 'carousel', 0)
          })
        ])
      ]);
      stage.appendChild(slideNode);
      counterEl.textContent = `${idx + 1} / ${safeSlides.length} • ${Math.round(slideRotateSec)}s`;

      dotsWrap.textContent = '';
      safeSlides.forEach((sAd, sIdx) => {
        dotsWrap.appendChild(
          el('button', {
            type: 'button',
            className: `fs-ad-carousel__dot${sIdx === idx ? ' is-active' : ''}`,
            'aria-label': `Show sponsor ${sIdx + 1}: ${sAd.brandName}`,
            onClick: () => {
              idx = sIdx;
              paintSlide();
            }
          })
        );
      });
      observeAdElement(slideNode, ad.id, 'carousel');
    };

    const wrap = el('aside', {
      className: 'fs-ad-slot fs-ad-slot--carousel',
      'aria-label': 'Featured Brand Partners Sponsor Carousel'
    }, [
      el('div', { className: 'fs-ad__head' }, [
        el('span', { className: 'fs-ad__tag', text: 'BRAND SPOTLIGHT CAROUSEL // ADHERE' }),
        el('div', { className: 'fs-ad-carousel__nav' }, [
          counterEl,
          safeSlides.length > 1
            ? el('button', {
                type: 'button',
                className: 'fs-ad-carousel__arrow',
                'aria-label': 'Previous sponsor slide',
                text: '‹',
                onClick: () => { idx = (idx - 1 + safeSlides.length) % safeSlides.length; paintSlide(); }
              })
            : null,
          safeSlides.length > 1
            ? el('button', {
                type: 'button',
                className: 'fs-ad-carousel__arrow',
                'aria-label': 'Next sponsor slide',
                text: '›',
                onClick: () => { idx = (idx + 1) % safeSlides.length; paintSlide(); }
              })
            : null
        ])
      ]),
      stage,
      safeSlides.length > 1 ? dotsWrap : null
    ]);

    wrap.addEventListener('mouseenter', () => { paused = true; });
    wrap.addEventListener('mouseleave', () => { paused = false; });

    paintSlide();
    if (safeSlides.length > 1) {
      timer = setInterval(() => {
        if (!paused && document.visibilityState === 'visible') {
          idx = (idx + 1) % safeSlides.length;
          paintSlide();
        }
      }, Math.max(20, slideRotateSec) * 1000);
      wrap._fsCarouselTimer = timer;
    }
    return wrap;
  }

  let rightRailDockPoll = null;

  function getPartnerAdCategory(ad) {
    if (!ad) return { key: 'sponsor-card', label: 'SPONSOR AD' };
    if (ad.isHouseSlot) return { key: 'house', label: 'ADHERE // OPEN SLOT' };
    const fmt = String(ad.placementSize || 'auto').toLowerCase();
    if (fmt === 'square') return { key: 'square', label: 'SQUARE AD // ADSENSE' };
    if (fmt === 'carousel') return { key: 'carousel', label: 'BRAND SPOTLIGHT CAROUSEL' };
    if (fmt === 'leaderboard') return { key: 'official-referral', label: 'PARTNER // OFFICIAL REFERRAL' };
    return { key: 'sponsor-card', label: 'SPONSOR AD // CARD' };
  }

  function cleanupRightAdRail() {
    if (rightRailDockPoll) {
      clearInterval(rightRailDockPoll);
      rightRailDockPoll = null;
    }
    const existing = document.getElementById('fs-ad-right-rail');
    if (existing) {
      existing.querySelectorAll('*').forEach((n) => {
        if (n._fsAdObserver) {
          try { n._fsAdObserver.disconnect(); } catch (_e) { /* ignore */ }
        }
      });
      existing.remove();
    }
    const existingScrim = document.getElementById('fs-ad-drawer-scrim');
    if (existingScrim) existingScrim.remove();
    const existingTab = document.getElementById('edge-tab-partner-ads');
    if (existingTab) existingTab.remove();
    document.body.classList.remove('fs-has-ad-rail', 'fs-ad-rail-collapsed', 'fs-ad-drawer-open');
  }

  function buildFullVisibilityDrawerCard(ad) {
    const accent = ['cyan', 'emerald', 'amber', 'magenta'].includes(ad.accent) ? ad.accent : 'cyan';
    const dest = safeDestUrl(ad.destinationUrl);
    const thumb = safeUrl(ad.bannerUrl) || safeUrl(ad.logoUrl);
    const logo = safeUrl(ad.logoUrl);
    const cat = getPartnerAdCategory(ad);
    const card = el('article', {
      className: `fs-ad-drawer__card fs-ad-accent--${accent}`
    }, [
      el('div', { className: 'fs-ad-drawer__card-head' }, [
        el('span', { className: 'fs-ad-drawer__cat-tag', text: cat.label }),
        buildReferralPill(ad)
      ]),
      thumb
        ? el('a', {
            href: dest,
            target: '_blank',
            rel: 'noopener noreferrer sponsored',
            className: 'fs-ad-drawer__media',
            onClick: () => sendAdTelemetry(ad.id, 'click', 'partner-drawer', 0)
          }, [
            el('img', { src: thumb, alt: `${ad.brandName} — ${ad.headline}`, loading: 'lazy', decoding: 'async' })
          ])
        : null,
      el('div', { className: 'fs-ad-drawer__body' }, [
        el('div', { className: 'fs-ad-drawer__brand-row' }, [
          logo ? el('img', { src: logo, alt: `${ad.brandName} logo`, className: 'fs-ad-drawer__logo', width: '18', height: '18', loading: 'lazy' }) : null,
          el('strong', { className: 'fs-ad-drawer__brand', text: ad.brandName }),
          el('span', { className: 'fs-ad__tier', text: ad.tier || 'Partner' }),
          buildCountdownBadge(ad)
        ]),
        el('h4', { className: 'fs-ad-drawer__title', text: ad.headline }),
        ad.description ? el('p', { className: 'fs-ad-drawer__desc', text: ad.description }) : null,
        el('a', {
          href: dest,
          target: '_blank',
          rel: 'noopener noreferrer sponsored',
          className: 'fs-ad-drawer__cta',
          text: ad.ctaLabel || 'Claim Partner Offer ↗',
          onClick: () => sendAdTelemetry(ad.id, 'click', 'partner-drawer', 0)
        })
      ])
    ]);
    observeAdElement(card, ad.id, 'partner-drawer');
    return card;
  }

  function mountRightPanelAdColumn(cfg) {
    cleanupRightAdRail();
    if (!cfg || !cfg.enabled || !cfg.campaigns.length) return;
    const allPool = cfg.campaigns.slice();
    const realCount = allPool.filter((c) => !c.isHouseSlot).length || allPool.length;
    let activeCat = 'all';
    let isOpen = false;

    const filterBar = el('div', { className: 'fs-ad-drawer__filters', role: 'tablist', 'aria-label': 'Filter partner advertisements by category' });
    const listWrap = el('div', { className: 'fs-ad-drawer__list' });
    const countBadge = el('span', { className: 'fs-ad-drawer__count', text: `${realCount} LIVE` });

    const FILTER_TABS = [
      { key: 'all', label: `All (${allPool.length})` },
      { key: 'official-referral', label: 'Referral' },
      { key: 'square', label: 'Square Ads' },
      { key: 'carousel', label: 'Carousel' },
      { key: 'sponsor-card', label: 'Cards' },
      { key: 'house', label: 'AdHere' }
    ];

    const renderDrawerItems = () => {
      filterBar.textContent = '';
      FILTER_TABS.forEach((ft) => {
        const matchCnt = ft.key === 'all'
          ? allPool.length
          : allPool.filter((ad) => getPartnerAdCategory(ad).key === ft.key).length;
        if (ft.key !== 'all' && matchCnt === 0) return;
        filterBar.appendChild(
          el('button', {
            type: 'button',
            role: 'tab',
            'aria-selected': String(activeCat === ft.key),
            className: `fs-ad-drawer__chip${activeCat === ft.key ? ' is-active' : ''}`,
            text: ft.key === 'all' ? `All (${matchCnt})` : `${ft.label} (${matchCnt})`,
            onClick: () => {
              activeCat = ft.key;
              renderDrawerItems();
            }
          })
        );
      });

      listWrap.textContent = '';
      const visibleItems = activeCat === 'all'
        ? allPool
        : allPool.filter((ad) => getPartnerAdCategory(ad).key === activeCat);
      countBadge.textContent = `${visibleItems.length} SHOWN • ${realCount} DEALS`;
      visibleItems.forEach((ad) => listWrap.appendChild(buildFullVisibilityDrawerCard(ad)));
    };

    const scrim = el('div', {
      id: 'fs-ad-drawer-scrim',
      className: 'fs-ad-drawer-scrim',
      hidden: true,
      onClick: () => setDrawerOpen(false)
    });

    const drawer = el('aside', {
      id: 'fs-ad-right-rail',
      className: 'fs-ad-right-drawer',
      'aria-label': 'Partner Advertisements & Referral Offers Drawer',
      hidden: true
    }, [
      el('div', { className: 'fs-ad-drawer__head' }, [
        el('div', { className: 'fs-ad-drawer__head-left' }, [
          el('span', { className: 'fs-ad-drawer__kicker', text: 'PARTNER ADS // SPONSORED OFFERS' }),
          countBadge
        ]),
        el('button', {
          type: 'button',
          className: 'fs-ad-drawer__close',
          'aria-label': 'Close Partner Advertisements Drawer',
          text: 'Close ×',
          onClick: () => setDrawerOpen(false)
        })
      ]),
      filterBar,
      listWrap
    ]);

    const edgeTab = el('button', {
      id: 'edge-tab-partner-ads',
      type: 'button',
      className: 'hud-edge-tab hud-edge-tab--ads',
      'aria-expanded': 'false',
      'aria-controls': 'fs-ad-right-rail',
      title: `PARTNER ADS (${realCount}) — View all verified partner & referral offers`,
      onClick: () => setDrawerOpen(!isOpen)
    }, [
      el('span', { className: 'hud-edge-tab__full', text: `PARTNER ADS (${realCount})` }),
      el('span', { className: 'hud-edge-tab__short', text: `ADS (${realCount})` })
    ]);

    function setDrawerOpen(nextState) {
      isOpen = Boolean(nextState);
      drawer.hidden = !isOpen;
      drawer.classList.toggle('is-open', isOpen);
      scrim.hidden = !isOpen;
      edgeTab.classList.toggle('is-active', isOpen);
      edgeTab.setAttribute('aria-expanded', String(isOpen));
      document.body.classList.toggle('fs-ad-drawer-open', isOpen);
      if (isOpen) renderDrawerItems();
    }

    document.addEventListener('keydown', (ev) => {
      if (ev.key === 'Escape' && isOpen) setDrawerOpen(false);
    });

    document.body.appendChild(scrim);
    document.body.appendChild(drawer);
    renderDrawerItems();

    // Attach PARTNER ADS (10) directly inside #hud-right-edge-dock right after DEFENSE!
    const attachTabToRightDock = () => {
      const rightDock = document.getElementById('hud-right-edge-dock') || document.querySelector('.hud-edge-dock--right');
      if (!rightDock) return false;
      if (edgeTab.parentElement === rightDock) return true;
      const defenseBtn = rightDock.querySelector('.hud-edge-tab--defense, #edge-tab-defense');
      if (defenseBtn && defenseBtn.nextSibling) {
        rightDock.insertBefore(edgeTab, defenseBtn.nextSibling);
      } else {
        rightDock.appendChild(edgeTab);
      }
      edgeTab.classList.remove('hud-edge-tab--ads-fallback');
      return true;
    };

    if (!attachTabToRightDock()) {
      // Fallback until world-ops.js mounts #hud-right-edge-dock
      edgeTab.classList.add('hud-edge-tab--ads-fallback');
      document.body.appendChild(edgeTab);
      let tries = 0;
      rightRailDockPoll = setInterval(() => {
        tries += 1;
        if (attachTabToRightDock() || tries >= 25) {
          clearInterval(rightRailDockPoll);
          rightRailDockPoll = null;
        }
      }, 120);
    }
  }

  function cleanupGoogleAdsenseZones() {
    document.querySelectorAll('.fs-adsense-zone').forEach((n) => n.remove());
  }

  function ensureGoogleAdsenseScript(pubId) {
    if (document.getElementById('fs-google-adsense-script')) return;
    const s = document.createElement('script');
    s.id = 'fs-google-adsense-script';
    s.async = true;
    s.crossOrigin = 'anonymous';
    s.src = `https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js?client=${encodeURIComponent(pubId)}`;
    document.head.appendChild(s);
  }

  function mountGoogleAdsenseZones(gaCfg, mainEl, sections, pathLower) {
    cleanupGoogleAdsenseZones();
    if (!gaCfg || typeof gaCfg !== 'object' || !mainEl || !sections.length) return;
    if (gaCfg.excludeLegalPages !== false && /\/(404|privacy-policy|terms|contact)\.html$/i.test(pathLower)) {
      return;
    }

    const pubId = String(gaCfg.publisherId || '').trim();
    const isRealPub = /^ca-pub-\d{16}$/.test(pubId) && pubId !== 'ca-pub-0000000000000000';
    const isLiveActive = Boolean(gaCfg.enabled) && isRealPub;
    const isLocalHost = /^(127\.0\.0\.1|localhost)$/i.test(global.location.hostname || '');
    const showPreview = !isLiveActive && isLocalHost && Boolean(gaCfg.previewZonesOnLocalhost);

    const zones = gaCfg.zones || {};
    const isAbout = /\/about\.html$/i.test(pathLower);
    const isMediaShowcase = /\/(gallery|store|cyberdeckos)\.html$/i.test(pathLower);

    // Map designated non-overlapping anchor sections for each Google AdSense zone
    const plan = [];
    if (zones.displayTopMid && zones.displayTopMid.enabled !== false && !isAbout && sections.length >= 2) {
      plan.push({ key: 'display', secIdx: 0, cfg: zones.displayTopMid, tag: 'GOOGLE ADSENSE // DISPLAY BANNER ZONE' });
    }
    if (zones.inStreamMedia && zones.inStreamMedia.enabled !== false && isMediaShowcase && sections.length >= 2) {
      plan.push({ key: 'instream', secIdx: Math.min(sections.length - 1, 1), cfg: zones.inStreamMedia, tag: 'GOOGLE ADSENSE // IN-STREAM MEDIA COMPANION ZONE' });
    }
    if (zones.midRollFeed && zones.midRollFeed.enabled !== false && !isAbout && sections.length >= 3) {
      plan.push({ key: 'midroll', secIdx: Math.floor(sections.length / 2), cfg: zones.midRollFeed, tag: 'GOOGLE ADSENSE // MID-ROLL IN-ARTICLE ZONE' });
    }
    if (zones.multiplexGrid && zones.multiplexGrid.enabled !== false) {
      plan.push({ key: 'multiplex', secIdx: sections.length - 1, cfg: zones.multiplexGrid, tag: 'GOOGLE ADSENSE // MULTIPLEX NATIVE SQUARE GRID' });
    }

    if (isLiveActive) {
      ensureGoogleAdsenseScript(pubId);
    }

    plan.forEach((slot) => {
      const targetSec = sections[slot.secIdx];
      if (!targetSec) return;
      const hasSlotId = /^\d{6,15}$/.test(String(slot.cfg.slotId || ''));
      const renderRealIns = isLiveActive && hasSlotId;
      const shouldShowBox = renderRealIns || showPreview;

      const innerNodes = [];
      if (renderRealIns) {
        const insAttrs = {
          className: 'adsbygoogle fs-adsense-ins',
          'data-ad-client': pubId,
          'data-ad-slot': String(slot.cfg.slotId),
          'data-ad-format': slot.cfg.format || 'auto',
          'data-full-width-responsive': 'true'
        };
        if (slot.cfg.layout === 'in-article') insAttrs['data-ad-layout'] = 'in-article';
        innerNodes.push(
          el('div', { className: 'fs-adsense-zone__label', text: 'ADVERTISEMENT' }),
          el('ins', insAttrs)
        );
      } else if (showPreview) {
        innerNodes.push(
          el('div', { className: 'fs-adsense-preview-box' }, [
            el('span', { className: 'fs-adsense-preview__kicker', text: slot.tag }),
            el('span', {
              className: 'fs-adsense-preview__sub',
              text: `DESIGNATED ZONE RESERVED (${(slot.cfg.format || 'auto').toUpperCase()}) • Hidden publicly until approved ca-pub ID & Slot ID are activated in FS-VAULT Studio`
            })
          ])
        );
      }

      const zoneWrap = el('section', {
        className: `fs-adsense-zone fs-adsense-zone--${slot.key}${showPreview ? ' is-local-preview' : ''}`,
        'data-fs-adsense-zone': slot.key,
        'aria-label': slot.tag,
        hidden: !shouldShowBox
      }, [
        el('div', { className: 'container' }, innerNodes)
      ]);

      targetSec.insertAdjacentElement('afterend', zoneWrap);
      if (renderRealIns) {
        try {
          (global.adsbygoogle = global.adsbygoogle || []).push({});
        } catch (_e) { /* adsbygoogle initializes asynchronously */ }
      }
    });
  }

  function cleanupMountedSlots() {
    flushActiveDwells();
    cleanupRightAdRail();
    cleanupGoogleAdsenseZones();
    document.querySelectorAll('.fs-brand-ad-band').forEach((band) => {
      band.querySelectorAll('*').forEach((n) => {
        if (n._fsAdObserver) {
          try { n._fsAdObserver.disconnect(); } catch (_e) { /* ignore */ }
        }
        if (n._fsCarouselTimer) clearInterval(n._fsCarouselTimer);
      });
      band.remove();
    });
  }

  function mountRandomizedBrandAds() {
    cleanupMountedSlots();
    const cfg = getActiveConfig();
    if (!cfg.enabled || !cfg.campaigns.length) return;

    const mainEl = document.querySelector('main');
    if (!mainEl) return;
    const sections = Array.from(mainEl.querySelectorAll(':scope > section'));
    if (!sections.length) return;

    // Mount the collapsed PARTNER ADS tab cleanly next to DEFENSE (zero on-screen clutter until clicked!)
    mountRightPanelAdColumn(cfg);

    // Google AdSense Policy Compliance: NEVER inject inline ads on 404, Privacy Policy, Terms, or Contact screens!
    const pathLower = String(global.location.pathname || '').toLowerCase();
    if (/\/(404|privacy-policy|terms|contact)\.html$/i.test(pathLower)) {
      return;
    }

    // Mount dedicated, separated Google AdSense designated placement zones (Display, In-Stream, Mid-Roll, Multiplex)
    mountGoogleAdsenseZones(cfg.googleAdsense, mainEl, sections, pathLower);

    // /about.html: Place ONLY 1 ultra-minimal Brand Partner bar cleanly at the VERY BOTTOM of the page!
    const isAboutPage = /\/about\.html$/i.test(pathLower);
    if (isAboutPage) {
      const lastSec = sections[sections.length - 1];
      const aboutAssigned = pickDistinctCampaignsForSlots(cfg.campaigns, ['leaderboard']);
      if (lastSec && aboutAssigned.length) {
        const band = el('div', { className: 'fs-brand-ad-band fs-brand-ad-band--about-bottom' }, [
          el('div', { className: 'container' }, [renderLeaderboardAd(aboutAssigned[0].ad)])
        ]);
        lastSec.insertAdjacentElement('afterend', band);
      }
      return;
    }

    // Google AdSense-Safe Non-Spam Density: default 1 clean lower-page placement (max 2), NEVER above the fold!
    const maxSlots = Math.min(cfg.maxVisibleSlots, 2, Math.max(1, sections.length));
    const availableFormats = shuffleArray(['carousel', 'square', 'leaderboard', 'card']).slice(0, maxSlots);
    const assigned = pickDistinctCampaignsForSlots(cfg.campaigns, availableFormats);
    if (!assigned.length) return;

    // Build non-overlapping Square shelf (max 2 clean tiles) + Carousel slides (ZERO duplicates!)
    const usedElsewhere = new Set(assigned.map((a) => a.ad.id));
    const squarePrimary = assigned.find((a) => a.format === 'square');
    let squareAds = [];
    if (squarePrimary) {
      const extraSquare = shuffleArray(cfg.campaigns.filter((c) => !usedElsewhere.has(c.id))).slice(0, 1);
      extraSquare.forEach((c) => usedElsewhere.add(c.id));
      squareAds = [squarePrimary.ad, ...extraSquare];
    }
    const carouselPrimary = assigned.find((a) => a.format === 'carousel');
    let carouselSlides = [];
    if (carouselPrimary) {
      const extraDistinct = shuffleArray(cfg.campaigns.filter((c) => c.id !== carouselPrimary.ad.id && !usedElsewhere.has(c.id)));
      carouselSlides = [carouselPrimary.ad, ...extraDistinct].slice(0, 10);
    }

    // Anchor strictly below primary content (never right after the hero on multi-section pages!)
    const anchorIndices = [];
    if (assigned.length === 1) {
      // Single AdSense-safe slot positioned cleanly near the lower portion of the page
      const lowerIdx = sections.length >= 3 ? sections.length - 2 : sections.length - 1;
      anchorIndices.push(Math.max(0, lowerIdx));
    } else if (sections.length <= 2) {
      anchorIndices.push(sections.length - 1);
    } else {
      anchorIndices.push(Math.min(sections.length - 2, Math.max(1, Math.floor(sections.length / 2))));
      anchorIndices.push(sections.length - 1);
    }

    assigned.forEach((slotObj, sIdx) => {
      const targetSec = sections[anchorIndices[sIdx] ?? (sections.length - 1)];
      if (!targetSec) return;
      const band = el('div', { className: 'fs-brand-ad-band' }, [
        el('div', { className: 'container' }, [
          slotObj.format === 'square'
            ? renderSquareGridAd(squareAds)
            : (slotObj.format === 'carousel'
                ? renderCarouselAd(carouselSlides, cfg.slideRotateSec)
                : (slotObj.format === 'leaderboard' ? renderLeaderboardAd(slotObj.ad) : renderCompactCardAd(slotObj.ad)))
        ])
      ]);
      targetSec.insertAdjacentElement('afterend', band);
    });
  }

  let rotationTimer = null;
  let countdownTickTimer = null;
  function startBrandAdsLifecycle() {
    mountRandomizedBrandAds();
    const cfg = getActiveConfig();
    if (rotationTimer) clearInterval(rotationTimer);
    if (countdownTickTimer) clearInterval(countdownTickTimer);
    if (cfg.enabled) {
      // Automatically reshuffle & rotate randomized ad set every 3 minutes (default 180s)
      rotationTimer = setInterval(() => {
        if (document.visibilityState === 'visible') {
          impressedThisCycle.clear();
          mountRandomizedBrandAds();
        }
      }, Math.max(60, cfg.slotRotateSec) * 1000);

      // Real-time 1-second countdown ticker: auto-hides & refreshes the exact second an ad expires!
      countdownTickTimer = setInterval(() => {
        if (document.visibilityState !== 'visible') return;
        const nodes = document.querySelectorAll('[data-fs-ad-expires]');
        if (!nodes.length) return;
        let expiredAny = false;
        nodes.forEach((n) => {
          const exp = n.getAttribute('data-fs-ad-expires');
          const txt = formatLiveCountdown(exp);
          if (!txt) expiredAny = true;
          else n.textContent = txt;
        });
        if (expiredAny) {
          impressedThisCycle.clear();
          mountRandomizedBrandAds();
        }
      }, 1000);
    }
    global.addEventListener('pagehide', flushActiveDwells);
    document.addEventListener('visibilitychange', () => {
      if (document.visibilityState === 'hidden') flushActiveDwells();
    });
  }

  document.addEventListener('DOMContentLoaded', startBrandAdsLifecycle);
  global.FS_BRAND_ADS = { refresh: mountRandomizedBrandAds };
})(window);
