(function () {
  'use strict';

  /**
   * WebRadio Extension — Offline ECDSA P-256 Pro License Verifier & Freemium Gate
   * Developed by: FuturisticSoftwares | Owner: Cabin Castle
   *
   * Chrome Web Store Monetization Notice:
   * Google retired native CWS payments. Pro licenses ($1.00 USD one-time lifetime)
   * are sold directly by FuturisticSoftwares (Cabin Castle), not Google.
   */

  /* __WR_PUBKEY_START__ */
  var PUBLIC_KEY_JWK = {"kty":"EC","crv":"P-256","x":"xB-isQJyw7RdZRa4yIMPVLB3gCvRPzjwSuzg7jz8dpM","y":"x_pFjKy3MgN-dUpG32xdS33fcQc8riEi8sFodoK--bA","ext":true};
  /* __WR_PUBKEY_END__ */

  var STORAGE_KEY = 'wr_ext_pro_license_v1';
  var KEY_PREFIX = 'WRPRO-';

  // Replace CHECKOUT_URL with your Gumroad or itch.io product page once published!
  var PRO_CONFIG = {
    priceLabel: '$1.00 USD',
    pricePhpApprox: '~₱58 PHP',
    paypalBuyUrl: 'https://www.paypal.me/facebookgamer/1USD',
    paypalTipUrl: 'https://www.paypal.me/facebookgamer/100',
    sellerName: 'FuturisticSoftwares | Owner: Cabin Castle',
    supportEmail: 'n0ns3ns31988@gmail.com',
    checkoutUrl: 'https://www.paypal.me/facebookgamer/1USD'
  };

  // 18 curated global stations unlocked FREE forever (14 countries!)
  var FREE_STATION_IDS = {
    'SEED-PH-1': true,
    'SEED-PH-2': true,
    'SEED-PH-6': true,
    'SEED-JP-1': true,
    'SEED-JP-2': true,
    'SEED-US-1': true,
    'SEED-US-4': true,
    'SEED-US-5': true,
    'SEED-US-6': true,
    'SEED-GB-1': true,
    'SEED-FR-1': true,
    'SEED-CH-1': true,
    'SEED-DE-1': true,
    'SEED-AU-1': true,
    'SEED-CA-1': true,
    'SEED-SG-1': true,
    'SEED-KR-1': true,
    'SEED-NL-1': true
  };

  var FREE_VIZ_IDS = {
    'neon_bars': true,
    'laser_wave': true
  };

  var FREE_SYNTH_IDS = {
    'SYNTH-432': true
  };

  var state = {
    isPro: false,
    key: '',
    payload: null,
    ready: false
  };

  var listeners = [];
  var importedPubKeyPromise = null;

  function b64uToBytes(str) {
    var clean = String(str || '').replace(/-/g, '+').replace(/_/g, '/');
    var pad = clean.length % 4 === 0 ? '' : '='.repeat(4 - (clean.length % 4));
    var bin = atob(clean + pad);
    var out = new Uint8Array(bin.length);
    for (var i = 0; i < bin.length; i++) out[i] = bin.charCodeAt(i);
    return out;
  }

  function getCryptoKey() {
    if (importedPubKeyPromise) return importedPubKeyPromise;
    if (!PUBLIC_KEY_JWK || !self.crypto || !self.crypto.subtle) {
      return Promise.reject(new Error('Web Crypto unavailable'));
    }
    importedPubKeyPromise = self.crypto.subtle.importKey(
      'jwk',
      PUBLIC_KEY_JWK,
      { name: 'ECDSA', namedCurve: 'P-256' },
      false,
      ['verify']
    );
    return importedPubKeyPromise;
  }

  async function verifyKeyString(rawKey) {
    var trimmed = String(rawKey || '').trim().replace(/\s+/g, '');
    if (!trimmed) return { valid: false, reason: 'Please enter your license key.' };
    if (trimmed.indexOf(KEY_PREFIX) !== 0) {
      return { valid: false, reason: 'Key must start with WRPRO-' };
    }
    var body = trimmed.slice(KEY_PREFIX.length);
    var parts = body.split('.');
    if (parts.length !== 2 || !parts[0] || !parts[1]) {
      return { valid: false, reason: 'Malformed license key format.' };
    }
    try {
      var sigBytes = b64uToBytes(parts[1]);
      if (sigBytes.length !== 64) {
        return { valid: false, reason: 'Invalid license signature.' };
      }
      var dataBytes = new TextEncoder().encode(parts[0]);
      var pubKey = await getCryptoKey();
      var ok = await self.crypto.subtle.verify(
        { name: 'ECDSA', hash: 'SHA-256' },
        pubKey,
        sigBytes,
        dataBytes
      );
      if (!ok) return { valid: false, reason: 'Invalid or tampered license key.' };
      var jsonStr = new TextDecoder().decode(b64uToBytes(parts[0]));
      var payload = JSON.parse(jsonStr);
      if (!payload || payload.p !== 'WR') {
        return { valid: false, reason: 'License key belongs to another product.' };
      }
      return { valid: true, key: trimmed, payload: payload };
    } catch (_) {
      return { valid: false, reason: 'Could not verify key format.' };
    }
  }

  function persistRawKey(keyStr) {
    try {
      if (keyStr) localStorage.setItem(STORAGE_KEY, keyStr);
      else localStorage.removeItem(STORAGE_KEY);
    } catch (_) {}
    try {
      if (typeof chrome !== 'undefined' && chrome.storage && chrome.storage.local) {
        if (keyStr) chrome.storage.local.set({ wr_ext_pro_license_v1: keyStr });
        else chrome.storage.local.remove('wr_ext_pro_license_v1');
      }
    } catch (_) {}
  }

  function loadRawKey() {
    return new Promise(function (resolve) {
      var localVal = '';
      try { localVal = localStorage.getItem(STORAGE_KEY) || ''; } catch (_) {}
      if (typeof chrome !== 'undefined' && chrome.storage && chrome.storage.local) {
        try {
          chrome.storage.local.get('wr_ext_pro_license_v1', function (res) {
            if (chrome.runtime && chrome.runtime.lastError) {
              resolve(localVal);
              return;
            }
            resolve((res && res.wr_ext_pro_license_v1) || localVal || '');
          });
          return;
        } catch (_) {}
      }
      resolve(localVal);
    });
  }

  function notify() {
    listeners.forEach(function (fn) {
      try { fn(getSnapshot()); } catch (_) {}
    });
    updateLicenseDom();
  }

  function getSnapshot() {
    return {
      isPro: state.isPro,
      ready: state.ready,
      payload: state.payload ? Object.assign({}, state.payload) : null,
      keyPreview: state.key ? (state.key.slice(0, 14) + '…' + state.key.slice(-6)) : ''
    };
  }

  async function init() {
    var saved = await loadRawKey();
    if (saved) {
      var res = await verifyKeyString(saved);
      if (res.valid) {
        state.isPro = true;
        state.key = res.key;
        state.payload = res.payload;
      } else {
        state.isPro = false;
        state.key = '';
        state.payload = null;
      }
    }
    state.ready = true;
    notify();
    return getSnapshot();
  }

  async function activateKey(rawKey) {
    var res = await verifyKeyString(rawKey);
    if (!res.valid) return res;
    state.isPro = true;
    state.key = res.key;
    state.payload = res.payload;
    persistRawKey(res.key);
    notify();
    return { valid: true, payload: res.payload };
  }

  function deactivate() {
    state.isPro = false;
    state.key = '';
    state.payload = null;
    persistRawKey('');
    notify();
  }

  function isStationFree(st) {
    if (state.isPro) return true;
    if (!st) return true;
    if (st.stationClass === 'OFFLINE FILE') return true;
    if (st.id && FREE_STATION_IDS[st.id]) return true;
    return false;
  }

  function isVizFree(styleId) {
    if (state.isPro) return true;
    return !!FREE_VIZ_IDS[styleId];
  }

  function isSynthFree(synthId) {
    if (state.isPro) return true;
    return !!FREE_SYNTH_IDS[synthId];
  }

  function openUpgradeModal(reasonText) {
    var modal = document.getElementById('wr-pro-modal');
    if (!modal) return;
    var reasonEl = document.getElementById('wr-pro-reason');
    if (reasonEl) {
      reasonEl.textContent = reasonText
        ? ('Pro Feature: ' + reasonText)
        : 'Unlock all 250 countries, 64+ live stations, 6 visualizers, custom URLs & offline audio vault.';
    }
    var msgEl = document.getElementById('wr-pro-msg');
    if (msgEl) { msgEl.textContent = ''; msgEl.className = 'wr-pro-msg'; }
    updateLicenseDom();
    modal.classList.add('open');
  }

  function closeUpgradeModal() {
    var modal = document.getElementById('wr-pro-modal');
    if (modal) modal.classList.remove('open');
  }

  function requirePro(featureLabel) {
    if (state.isPro) return true;
    openUpgradeModal(featureLabel || 'Full WebRadio Pro Access');
    return false;
  }

  function updateLicenseDom() {
    var pill = document.getElementById('wr-btn-pro-pill');
    if (pill) {
      if (state.isPro) {
        pill.textContent = '✦ PRO';
        pill.classList.add('is-pro');
        pill.title = 'WebRadio Pro Lifetime Activated';
      } else {
        pill.textContent = '💎 PRO $1';
        pill.classList.remove('is-pro');
        pill.title = 'Upgrade to WebRadio Pro ($1.00 USD one-time lifetime)';
      }
    }
    var dBadge = document.getElementById('d-edition-badge');
    if (dBadge) {
      if (state.isPro) {
        dBadge.textContent = 'PRO · LIFETIME UNLOCKED';
        dBadge.style.borderColor = 'rgba(16,185,129,0.7)';
        dBadge.style.color = '#6ee7b7';
      } else {
        dBadge.textContent = 'FREE STARTER · PRO $1.00';
      }
    }
    var dStatus = document.getElementById('d-pro-status');
    if (dStatus) {
      dStatus.textContent = state.isPro
        ? ('ACTIVE (' + (state.payload && state.payload.id ? state.payload.id : 'PRO') + ')')
        : 'FREE (18 Stations · 2 Viz)';
      dStatus.style.color = state.isPro ? '#34d399' : '#fbbf24';
    }
    var dHolder = document.getElementById('d-pro-holder');
    if (dHolder) {
      dHolder.textContent = (state.isPro && state.payload && state.payload.l) ? state.payload.l : '—';
    }
    var activeBox = document.getElementById('wr-pro-active-box');
    var formBox = document.getElementById('wr-pro-form-box');
    if (activeBox && formBox) {
      activeBox.style.display = state.isPro ? 'block' : 'none';
      formBox.style.display = state.isPro ? 'none' : 'block';
    }
    var activeMeta = document.getElementById('wr-pro-active-meta');
    if (activeMeta && state.isPro && state.payload) {
      activeMeta.textContent = 'ID: ' + state.payload.id + ' · Issued: ' + state.payload.d + ' · Holder: ' + state.payload.l;
    }
  }

  function openExternal(url) {
    if (window.WebRadioNative && typeof window.WebRadioNative.openExternalUrl === 'function') {
      window.WebRadioNative.openExternalUrl(url);
    } else {
      window.open(url, '_blank', 'noopener,noreferrer');
    }
  }

  function wireProModalDom() {
    var pill = document.getElementById('wr-btn-pro-pill');
    if (pill) pill.addEventListener('click', function () { openUpgradeModal(''); });

    var closeBtn = document.getElementById('wr-pro-close');
    if (closeBtn) closeBtn.addEventListener('click', closeUpgradeModal);

    var modal = document.getElementById('wr-pro-modal');
    if (modal) modal.addEventListener('click', function (e) {
      if (e.target === modal) closeUpgradeModal();
    });

    var dOpenBtn = document.getElementById('d-btn-pro-open');
    if (dOpenBtn) dOpenBtn.addEventListener('click', function () { openUpgradeModal(''); });

    var buyBtn = document.getElementById('wr-pro-buy-btn');
    if (buyBtn) buyBtn.addEventListener('click', function () { openExternal(PRO_CONFIG.checkoutUrl); });

    var dBuyBtn = document.getElementById('d-btn-pro-buy');
    if (dBuyBtn) dBuyBtn.addEventListener('click', function () { openExternal(PRO_CONFIG.checkoutUrl); });

    var actBtn = document.getElementById('wr-pro-activate-btn');
    if (actBtn) actBtn.addEventListener('click', async function () {
      var input = document.getElementById('wr-pro-key-input');
      var msgEl = document.getElementById('wr-pro-msg');
      var res = await activateKey(input ? input.value : '');
      if (msgEl) {
        if (res.valid) {
          msgEl.textContent = '✦ WebRadio Pro activated! All 250 countries, 64+ stations & 6 visualizers unlocked.';
          msgEl.className = 'wr-pro-msg ok';
          if (input) input.value = '';
          setTimeout(closeUpgradeModal, 1100);
        } else {
          msgEl.textContent = '✕ ' + (res.reason || 'Invalid key.');
          msgEl.className = 'wr-pro-msg err';
        }
      }
    });

    var deactBtn = document.getElementById('wr-pro-deactivate-btn');
    if (deactBtn) deactBtn.addEventListener('click', function () {
      deactivate();
      var msgEl = document.getElementById('wr-pro-msg');
      if (msgEl) {
        msgEl.textContent = 'License removed from this browser.';
        msgEl.className = 'wr-pro-msg';
      }
    });

    updateLicenseDom();
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', wireProModalDom);
  } else {
    wireProModalDom();
  }

  // Kick off async verification immediately on boot
  init();

  window.WebRadioLicense = {
    config: PRO_CONFIG,
    init: init,
    isPro: function () { return state.isPro; },
    getSnapshot: getSnapshot,
    isStationFree: isStationFree,
    isVizFree: isVizFree,
    isSynthFree: isSynthFree,
    requirePro: requirePro,
    activateKey: activateKey,
    deactivate: deactivate,
    verifyKeyString: verifyKeyString,
    openUpgradeModal: openUpgradeModal,
    closeUpgradeModal: closeUpgradeModal,
    onChange: function (fn) {
      if (typeof fn === 'function') listeners.push(fn);
    }
  };
})();
