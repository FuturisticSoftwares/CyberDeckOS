(function () {
  'use strict';

  /**
   * WebRadio Extension — Chrome MV3 Native Bridge Adapter
   * Exposes `window.WebRadioNative` so the WebRadio UI drives continuous
   * background audio in `offscreen.js` + IndexedDB Offline Audio Vault.
   * Developed by: FuturisticSoftwares | Owner: Cabin Castle
   */

  var isExtRuntime = (typeof chrome !== 'undefined' && chrome.runtime && typeof chrome.runtime.sendMessage === 'function');
  var VAULT_DB_NAME = 'webradio_ext_vault_v1';
  var VAULT_STORE = 'files';

  var cachedState = {
    station: null,
    isPlaying: false,
    isBuffering: false,
    status: 'STANDBY',
    sleepEndsAt: 0,
    playingSinceMs: 0,
    reconnectAttempt: 0,
    liveTrackTitle: '',
    activeSynthId: null,
    autoSwitchOnError: false,
    vizStyle: 'neon_bars'
  };
  var cachedOfflineFiles = [];
  var hiddenFileInput = null;

  var EXT_APP_INFO = {
    appName: 'WebRadio (Chrome/Edge)',
    packageId: 'com.WebRadio.FuturisticSoftwares',
    versionName: '1.0.5',
    versionCode: 6,
    developer: 'FuturisticSoftwares | Owner: Cabin Castle',
    playAccountId: '7374638355121114347',
    playDevUrl: 'https://play.google.com/store/apps/dev?id=7374638355121114347',
    githubRepoUrl: 'https://github.com/PinoyUnknown/WebRadio',
    privacyPolicyUrl: 'https://spoofingbrowser.vercel.app/webradio-privacy.html',
    isPaidEdition: false,
    targetPriceUsd: '1.00',
    paypalTipUrl: 'https://www.paypal.me/facebookgamer/100',
    enableExternalPaypalTip: true,
    admobEnabled: false,
    admobBannerUnitId: ''
  };

  function sendBg(payload, cb) {
    if (!isExtRuntime) {
      if (cb) cb({ ok: false });
      return;
    }
    try {
      chrome.runtime.sendMessage(payload, function (resp) {
        if (chrome.runtime.lastError) {
          if (cb) cb({ ok: false, error: chrome.runtime.lastError.message });
        } else if (cb) {
          cb(resp || { ok: true });
        }
      });
    } catch (_) {
      if (cb) cb({ ok: false });
    }
  }

  /* ── IndexedDB Local Offline Audio Vault ──────────────────────── */
  function openVaultDb() {
    return new Promise(function (resolve, reject) {
      if (!window.indexedDB) { reject(new Error('IndexedDB unavailable')); return; }
      var req = indexedDB.open(VAULT_DB_NAME, 1);
      req.onupgradeneeded = function () {
        var db = req.result;
        if (!db.objectStoreNames.contains(VAULT_STORE)) {
          db.createObjectStore(VAULT_STORE, { keyPath: 'id' });
        }
      };
      req.onsuccess = function () { resolve(req.result); };
      req.onerror = function () { reject(req.error); };
    });
  }

  async function refreshOfflineFiles() {
    try {
      var db = await openVaultDb();
      var list = await new Promise(function (resolve, reject) {
        var tx = db.transaction(VAULT_STORE, 'readonly');
        var req = tx.objectStore(VAULT_STORE).getAll();
        req.onsuccess = function () { resolve(req.result || []); };
        req.onerror = function () { reject(req.error); };
      });
      cachedOfflineFiles = list.map(function (r) {
        var bytes = r.sizeBytes || (r.blob ? r.blob.size : 0);
        return {
          name: r.name,
          fileName: r.id,
          codec: r.ext || 'MP3',
          sizeBytes: bytes,
          sizeKb: Math.max(1, Math.round(bytes / 1024)),
          streamUrl: 'idb://' + r.id,
          url: 'idb://' + r.id,
          addedAt: r.addedAt || 0
        };
      }).sort(function (a, b) { return (b.addedAt || 0) - (a.addedAt || 0); });
      if (typeof window.onNativeOfflineFiles === 'function') {
        window.onNativeOfflineFiles(cachedOfflineFiles);
      }
    } catch (_) {}
  }

  async function saveBlobToVault(fileName, blob) {
    var db = await openVaultDb();
    var safeId = String(Date.now()) + '_' + String(fileName || 'audio.mp3').replace(/[^a-zA-Z0-9._-]/g, '_').slice(0, 64);
    var extMatch = String(fileName || '').match(/\.([a-z0-9]{2,5})$/i);
    var rec = {
      id: safeId,
      name: String(fileName || 'Local Audio').replace(/\.[^.]+$/, ''),
      ext: extMatch ? extMatch[1].toUpperCase() : 'AUDIO',
      sizeBytes: blob.size,
      addedAt: Date.now(),
      blob: blob
    };
    await new Promise(function (resolve, reject) {
      var tx = db.transaction(VAULT_STORE, 'readwrite');
      tx.objectStore(VAULT_STORE).put(rec);
      tx.oncomplete = resolve;
      tx.onerror = function () { reject(tx.error); };
    });
    await refreshOfflineFiles();
  }

  async function deleteVaultFile(id) {
    try {
      var db = await openVaultDb();
      await new Promise(function (resolve, reject) {
        var tx = db.transaction(VAULT_STORE, 'readwrite');
        tx.objectStore(VAULT_STORE).delete(id);
        tx.oncomplete = resolve;
        tx.onerror = function () { reject(tx.error); };
      });
      await refreshOfflineFiles();
    } catch (_) {}
  }

  function triggerLocalFilePicker() {
    if (window.WebRadioLicense && !window.WebRadioLicense.requirePro('Offline Audio Vault Import')) {
      return;
    }
    if (!hiddenFileInput) {
      hiddenFileInput = document.createElement('input');
      hiddenFileInput.type = 'file';
      hiddenFileInput.accept = 'audio/*,.mp3,.aac,.m4a,.ogg,.wav,.flac';
      hiddenFileInput.multiple = true;
      hiddenFileInput.style.display = 'none';
      document.body.appendChild(hiddenFileInput);
      hiddenFileInput.addEventListener('change', async function () {
        var files = Array.prototype.slice.call(hiddenFileInput.files || []);
        hiddenFileInput.value = '';
        if (!files.length) return;
        var savedCount = 0;
        for (var i = 0; i < files.length; i++) {
          var f = files[i];
          if (f.size > 40 * 1024 * 1024) {
            if (typeof window.onNativeOfflineDownload === 'function') {
              window.onNativeOfflineDownload(false, f.name + ' exceeds 40 MB limit.');
            }
            continue;
          }
          await saveBlobToVault(f.name, f);
          savedCount++;
        }
        if (savedCount > 0 && typeof window.onNativeOfflineDownload === 'function') {
          window.onNativeOfflineDownload(true, 'Imported ' + savedCount + ' audio file(s) to Offline Vault.');
        }
      });
    }
    hiddenFileInput.click();
  }

  /* ── Sync state from background service worker / offscreen ─────── */
  function syncFromBackground() {
    if (!isExtRuntime) return;
    sendBg({ type: 'GET_STATE' }, function (resp) {
      if (resp && resp.state) {
        cachedState = Object.assign({}, cachedState, resp.state);
        if (typeof window.onNativeRadioState === 'function') {
          window.onNativeRadioState(cachedState);
        }
      }
    });
  }

  if (isExtRuntime && chrome.runtime.onMessage) {
    chrome.runtime.onMessage.addListener(function (msg) {
      if (!msg || msg.target !== 'ui') return false;
      if (msg.type === 'STATE_UPDATE' && msg.state) {
        cachedState = Object.assign({}, cachedState, msg.state);
        if (typeof window.onNativeRadioState === 'function') {
          window.onNativeRadioState(cachedState);
        }
      }
      return false;
    });
  }

  // Expose Chrome Extension desktop helpers on window
  window.WebRadioNative = {
    isExtension: true,
    isOnline: function () { return navigator.onLine !== false; },
    getAppInfoJson: function () { return JSON.stringify(EXT_APP_INFO); },
    getStateJson: function () { return JSON.stringify(cachedState); },
    listOfflineFilesJson: function () { return JSON.stringify(cachedOfflineFiles); },
    getVisualizerStyle: function () {
      try { return localStorage.getItem('wr_viz_style_v1') || cachedState.vizStyle || 'neon_bars'; }
      catch (_) { return 'neon_bars'; }
    },
    setVisualizerStyle: function (styleId) {
      cachedState.vizStyle = styleId;
      sendBg({ type: 'SET_VIZ_STYLE', styleId: styleId });
    },
    isEmailLocked: function () {
      try { return localStorage.getItem('wr_email_locked_v1') === '1'; } catch (_) { return false; }
    },
    markEmailLocked: function () {
      try { localStorage.setItem('wr_email_locked_v1', '1'); } catch (_) {}
      if (isExtRuntime && chrome.storage && chrome.storage.local) {
        chrome.storage.local.set({ wr_email_locked_v1: true });
      }
    },
    isAutoTuneEnabled: function () { return !!cachedState.autoSwitchOnError; },
    setAutoTuneEnabled: function (enabled) {
      cachedState.autoSwitchOnError = !!enabled;
      sendBg({ type: 'SET_AUTO_TUNE', enabled: !!enabled });
    },
    setQueueJson: function (jsonStr) {
      try {
        var q = JSON.parse(jsonStr);
        sendBg({ type: 'SET_QUEUE', queue: q });
      } catch (_) {}
    },
    playStationJson: function (jsonStr) {
      try {
        var st = JSON.parse(jsonStr);
        cachedState.station = st;
        cachedState.activeSynthId = null;
        if (isExtRuntime) {
          sendBg({ type: 'PLAY_STATION', station: st });
        }
      } catch (_) {}
    },
    togglePlayPause: function () {
      sendBg({ type: 'TOGGLE_PLAY_PAUSE' });
    },
    stopPlayback: function () {
      cachedState.isPlaying = false;
      cachedState.isBuffering = false;
      cachedState.activeSynthId = null;
      sendBg({ type: 'STOP' });
    },
    setVolume: function (vol) {
      sendBg({ type: 'SET_VOLUME', volume: Number(vol) });
    },
    setSleepTimerMinutes: function (mins) {
      sendBg({ type: 'SET_SLEEP_TIMER', minutes: Number(mins || 0) });
    },
    autoTuneNow: function (cc) {
      sendBg({ type: 'AUTO_TUNE_NOW', countryCode: cc || 'ALL' });
    },
    startSynthJson: function (jsonStr) {
      try {
        var ch = JSON.parse(jsonStr);
        cachedState.activeSynthId = ch.id;
        sendBg({ type: 'START_SYNTH', channel: ch });
      } catch (_) {}
    },
    stopSynth: function (silent) {
      cachedState.activeSynthId = null;
      sendBg({ type: 'STOP_SYNTH', silent: !!silent });
    },
    importLocalAudio: function () {
      triggerLocalFilePicker();
    },
    downloadOfflineAudio: function (url, title) {
      if (window.WebRadioLicense && !window.WebRadioLicense.requirePro('Offline Audio Vault Download')) {
        return;
      }
      if (!/^https?:\/\//i.test(String(url || ''))) {
        if (typeof window.onNativeOfflineDownload === 'function') {
          window.onNativeOfflineDownload(false, 'Enter a valid public HTTPS audio URL.');
        }
        return;
      }
      // Browser fetch works for CORS-enabled public audio files; otherwise opens direct download tab
      fetch(url).then(function (r) {
        if (!r.ok) throw new Error('HTTP ' + r.status);
        return r.blob();
      }).then(async function (blob) {
        if (blob.size > 25 * 1024 * 1024) throw new Error('File exceeds 25 MB limit');
        await saveBlobToVault((title || 'Saved_Audio') + '.mp3', blob);
        if (typeof window.onNativeOfflineDownload === 'function') {
          window.onNativeOfflineDownload(true, 'Saved "' + (title || 'Audio') + '" to Offline Vault.');
        }
      }).catch(function () {
        if (typeof window.onNativeOfflineDownload === 'function') {
          window.onNativeOfflineDownload(false, 'Opened source link in new tab (CORS blocked direct save). Download & click Import File.');
        }
        window.WebRadioNative.openExternalUrl(url);
      });
    },
    deleteOfflineAudio: function (id) {
      deleteVaultFile(id);
    },
    openExternalUrl: function (url) {
      var u = String(url || '').trim();
      if (!/^https?:\/\//i.test(u)) return;
      if (isExtRuntime) {
        sendBg({ type: 'OPEN_EXTERNAL_URL', url: u });
      } else {
        window.open(u, '_blank', 'noopener,noreferrer');
      }
    },
    hideToBackground: function () {
      // Closing the popup leaves offscreen.js audio playing continuously!
      var params = new URLSearchParams(window.location.search);
      if (params.get('mode') === 'popup') {
        window.close();
      }
    },
    openSidePanel: function () {
      if (isExtRuntime && chrome.sidePanel && chrome.windows) {
        chrome.windows.getCurrent(function (win) {
          if (win && win.id !== undefined) {
            chrome.sidePanel.open({ windowId: win.id }).then(function () {
              var params = new URLSearchParams(window.location.search);
              if (params.get('mode') === 'popup') window.close();
            }).catch(function () {});
          }
        });
      }
    },
    openFullTab: function () {
      if (isExtRuntime) {
        sendBg({ type: 'OPEN_FULL_TAB' }, function () {
          var params = new URLSearchParams(window.location.search);
          if (params.get('mode') === 'popup') window.close();
        });
      }
    }
  };

  // Detect view mode class (`mode-popup`, `mode-sidepanel`, `mode-tab`)
  function applyViewMode() {
    var params = new URLSearchParams(window.location.search);
    var mode = params.get('mode') || 'tab';
    document.documentElement.classList.add('wr-mode-' + mode);
    document.body.classList.add('wr-mode-' + mode);

    var panelBtn = document.getElementById('wr-btn-sidepanel');
    if (panelBtn) {
      if (mode === 'sidepanel' || !isExtRuntime || !chrome.sidePanel) {
        panelBtn.style.display = 'none';
      } else {
        panelBtn.addEventListener('click', function () {
          window.WebRadioNative.openSidePanel();
        });
      }
    }
    var tabBtn = document.getElementById('wr-btn-popout');
    if (tabBtn) {
      if (mode === 'tab') {
        tabBtn.style.display = 'none';
      } else {
        tabBtn.addEventListener('click', function () {
          window.WebRadioNative.openFullTab();
        });
      }
    }
    var hideBtn = document.getElementById('wr-btn-hide');
    if (hideBtn && mode !== 'popup') {
      hideBtn.style.display = 'none';
    }

    syncFromBackground();
    refreshOfflineFiles();
  }

  // Only route through `chrome.runtime` offscreen when actually running inside the extension!
  // When previewed in a regular browser tab (e.g. local test), fall back to in-page audio playback.
  if (!isExtRuntime) {
    delete window.WebRadioNative.playStationJson;
    delete window.WebRadioNative.togglePlayPause;
    delete window.WebRadioNative.stopPlayback;
    delete window.WebRadioNative.startSynthJson;
    delete window.WebRadioNative.stopSynth;
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', applyViewMode);
  } else {
    applyViewMode();
  }
})();
