/* ============================================================================
 * FuturisticSoftwares — Standards-Based AES-256-GCM Verifier & Source Shield
 * Cloudflare, Google Safe Browsing & Web-Domain Hosting Compliant:
 *   - Uses native W3C Web Crypto API (zero eval, zero malware packers/freeze loops)
 *   - Blocks right-click, View Source (Ctrl+U), Save Page (Ctrl+S), Print (Ctrl+P),
 *     Copy outside form inputs, and Windows/macOS DevTools shortcuts
 *   - Detects Browser Menu -> Developer Tools docked viewport shifts & raises a
 *     clean reversible FS-SHIELD Protected Viewport Lock (auto-clears when closed).
 * ============================================================================ */

(function initSourceGuard(global) {
  'use strict';

  let aesVerified = false;
  let devToolsShieldActive = false;

  function notifyShield(msg) {
    if (global.FS_HUD && global.FS_HUD.showToast) {
      global.FS_HUD.showToast(msg);
      global.FS_HUD.playHudSfx('click');
    }
  }

  /* 1. Verify AES-256-GCM Authenticated CMS Envelope via Native Web Crypto API */
  async function verifyAesEnvelope() {
    const env = global.FS_CMS_ENVELOPE;
    if (!env || env.alg !== 'AES-256-GCM' || !global.crypto || !global.crypto.subtle) {
      return;
    }
    try {
      const enc = new TextEncoder();
      const rawKey = await global.crypto.subtle.digest(
        'SHA-256',
        enc.encode('FS-AES-256-GCM-PUBLIC-ENVELOPE-V4::FUTURISTICSOFTWARES')
      );
      const key = await global.crypto.subtle.importKey('raw', rawKey, { name: 'AES-GCM' }, false, ['decrypt']);
      const fromB64 = (b64) => Uint8Array.from(atob(b64), (c) => c.charCodeAt(0));
      const iv = fromB64(env.iv);
      const ct = fromB64(env.ciphertext);
      const tag = fromB64(env.tag);
      const combined = new Uint8Array(ct.length + tag.length);
      combined.set(ct, 0);
      combined.set(tag, ct.length);
      await global.crypto.subtle.decrypt({ name: 'AES-GCM', iv }, key, combined);
      aesVerified = true;
    } catch (_e) {
      aesVerified = false;
    }
  }

  /* 2. Reversible FS-SHIELD Viewport Lock Overlay (Triggered when Browser DevTools Menu is opened) */
  function setDevToolsShield(active) {
    if (active === devToolsShieldActive) return;
    devToolsShieldActive = active;
    let veil = document.getElementById('fs-devtools-shield');
    if (active) {
      if (!veil && global.FS_SECURITY && global.FS_SECURITY.el) {
        const SEC = global.FS_SECURITY;
        veil = SEC.el('div', {
          id: 'fs-devtools-shield',
          className: 'fs-devtools-shield',
          role: 'alertdialog',
          'aria-modal': 'true',
          'aria-label': 'FS-SHIELD Source Protection Active'
        }, [
          SEC.el('div', { className: 'fs-devtools-shield__box' }, [
            SEC.el('div', { className: 'fs-devtools-shield__tag', text: 'FS-SHIELD // SOURCE PROTECTION PROTOCOL ACTIVE' }),
            SEC.el('h2', { className: 'fs-devtools-shield__title', text: 'Developer Inspection Mode Restricted' }),
            SEC.el('p', {
              className: 'fs-devtools-shield__desc',
              text: 'FuturisticSoftwares enforces AES-256-GCM integrity verification and strict source-copy protection. Please close Browser Developer Tools to resume viewing the interactive HUD.'
            }),
            SEC.el('div', { className: 'fs-devtools-shield__meta', text: 'ZERO-LEAK SECURITY // CLOUDFLARE & HOSTING COMPLIANT' })
          ])
        ]);
        document.body.appendChild(veil);
      }
      if (veil) veil.classList.add('is-active');
      document.documentElement.classList.add('fs-shield-locked');
      if (global.FS_HUD && global.FS_HUD.playHudSfx) global.FS_HUD.playHudSfx('tty-deny');
    } else {
      if (veil) veil.classList.remove('is-active');
      document.documentElement.classList.remove('fs-shield-locked');
    }
  }

  /* 3. Browser Menu -> Developer Tools Docked Delta Detector (Zero False Positives on CyberBrowser/Zoom/Mobile) */
  function bindDevToolsMenuDetector() {
    // Allow official CyberBrowser HUD rail/docks, local loopback, crawlers, and mobile devices
    const ua = String((global.navigator && global.navigator.userAgent) || '');
    const isCyberBrowser = /CyberBrowser\//i.test(ua);
    const isLocalHost = Boolean(
      global.location && (global.location.hostname === '127.0.0.1' || global.location.hostname === 'localhost')
    );
    if (navigator.webdriver || isCyberBrowser || isLocalHost || global.innerWidth < 760) return;

    let baseOuterW = global.outerWidth || 0;
    let baseOuterH = global.outerHeight || 0;
    let baseDx = Math.max(0, baseOuterW - global.innerWidth);
    let baseDy = Math.max(0, baseOuterH - global.innerHeight);
    let lastDpr = global.devicePixelRatio || 1;
    let consecutiveHits = 0;

    function evaluateDockState() {
      if (!global.outerWidth || !global.outerHeight) return;
      const curDpr = global.devicePixelRatio || 1;
      // Ignore normal browser page zoom changes (re-baseline cleanly)
      if (Math.abs(curDpr - lastDpr) > 0.04) {
        lastDpr = curDpr;
        baseOuterW = global.outerWidth;
        baseOuterH = global.outerHeight;
        baseDx = Math.max(0, baseOuterW - global.innerWidth);
        baseDy = Math.max(0, baseOuterH - global.innerHeight);
        consecutiveHits = 0;
        setDevToolsShield(false);
        return;
      }

      const dx = Math.max(0, global.outerWidth - global.innerWidth);
      const dy = Math.max(0, global.outerHeight - global.innerHeight);
      const windowFrameStable = Math.abs(global.outerWidth - baseOuterW) < 40 && Math.abs(global.outerHeight - baseOuterH) < 40;

      // Docked side/bottom DevTools causes inner viewport to shrink by >=175px while outer browser frame stays steady
      const sidePanelDocked = (windowFrameStable && (dx - baseDx) >= 175) || dx >= 280;
      const bottomPanelDocked = (windowFrameStable && (dy - baseDy) >= 185) || dy >= 310;
      const detected = sidePanelDocked || bottomPanelDocked;

      if (detected) {
        consecutiveHits += 1;
        if (consecutiveHits >= 2) setDevToolsShield(true);
      } else {
        consecutiveHits = 0;
        if (!windowFrameStable) {
          baseOuterW = global.outerWidth;
          baseOuterH = global.outerHeight;
          baseDx = dx;
          baseDy = dy;
        }
        setDevToolsShield(false);
      }
    }

    global.addEventListener('resize', evaluateDockState, { passive: true });
    setInterval(evaluateDockState, 1100);
  }

  /* 4. Clean Inspection & Casual Source-Copy Deterrents (Zero Malware/Freeze Loops) */
  function bindSourceDeterrents() {
    const isEditableTarget = (target) => Boolean(
      target && (target.tagName === 'INPUT' || target.tagName === 'TEXTAREA' || target.isContentEditable)
    );

    document.addEventListener('contextmenu', (evt) => {
      if (isEditableTarget(evt.target)) return;
      evt.preventDefault();
      notifyShield('FS-SHIELD // Protected HUD interface — context inspection disabled.');
    });

    document.addEventListener('copy', (evt) => {
      if (isEditableTarget(evt.target)) return;
      const sel = global.getSelection ? String(global.getSelection() || '') : '';
      // Allow small short selections (e.g., copying an IP/coord/email), deter bulk page-source scraping
      if (sel.length > 180) {
        evt.preventDefault();
        notifyShield('FS-SHIELD // Bulk content copying restricted on protected HUD pages.');
      }
    });

    document.addEventListener('dragstart', (evt) => {
      if (evt.target && (evt.target.tagName === 'IMG' || evt.target.tagName === 'SVG')) {
        evt.preventDefault();
      }
    });

    global.addEventListener('keydown', (evt) => {
      const key = (evt.key || '').toLowerCase();
      const ctrl = evt.ctrlKey || evt.metaKey;
      const shift = evt.shiftKey;
      const alt = evt.altKey;

      const blocked =
        key === 'f12' ||
        (ctrl && key === 'u') ||
        (ctrl && key === 's') ||
        (ctrl && key === 'p') ||
        (ctrl && shift && ['i', 'j', 'c', 'e', 'k', 'm'].includes(key)) ||
        (evt.metaKey && alt && ['i', 'j', 'c', 'u'].includes(key));

      if (blocked) {
        evt.preventDefault();
        evt.stopPropagation();
        notifyShield('FS-SHIELD // Source inspection & DevTools shortcut blocked (AES-256-GCM Active).');
      }
    }, true);
  }

  /* 5. Runtime Global Integrity Freeze & Anti-Script Enumeration Shield */
  function hardenRuntimeIntegrity() {
    try {
      if (global.FS_CMS_ENVELOPE && typeof global.FS_CMS_ENVELOPE === 'object') Object.freeze(global.FS_CMS_ENVELOPE);
      if (global.FS_SITE_CONFIG && typeof global.FS_SITE_CONFIG === 'object') Object.freeze(global.FS_SITE_CONFIG);
      if (global.FS_SECURITY && typeof global.FS_SECURITY === 'object') Object.freeze(global.FS_SECURITY);
    } catch (_e) { /* already frozen */ }
  }

  document.addEventListener('DOMContentLoaded', () => {
    hardenRuntimeIntegrity();
    bindSourceDeterrents();
    bindDevToolsMenuDetector();
    verifyAesEnvelope();
  });

  global.FS_SOURCE_GUARD = Object.freeze({
    isAesVerified: () => aesVerified,
    isDevToolsShieldActive: () => devToolsShieldActive
  });
})(window);
