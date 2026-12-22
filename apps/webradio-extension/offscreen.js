'use strict';

/**
 * WebRadio Extension — Offscreen Background Audio Engine (MV3)
 * Keeps live international radio streams, offline IndexedDB vault tracks,
 * and 4 zero-internet Web Audio DSP synths playing seamlessly when popup closes.
 * Uses volatile RAM-only streaming (no automatic live recording or offline loops).
 * Developed by: FuturisticSoftwares | Owner: Cabin Castle
 */

const VAULT_DB_NAME = 'webradio_ext_vault_v1';
const VAULT_STORE = 'files';

const audio = new Audio();
audio.preload = 'none';
audio.volume = 0.8;

let queue = [];
let playSessionId = 0;
let reconnectTimer = null;
let rebufferDebounceTimer = null;
let stallTimer = null;
let currentBlobUrl = null;
let userPaused = false;
let userStopped = true;

// Offline Web Audio DSP Synth state
let synthCtx = null;
let synthGain = null;
let synthNodes = [];
let synthPingTimer = null;

const state = {
  station: null,
  isPlaying: false,
  isBuffering: false,
  status: 'STANDBY',
  volume: 0.8,
  sleepEndsAt: 0,
  playingSinceMs: 0,
  reconnectAttempt: 0,
  liveTrackTitle: '',
  activeSynthId: null,
  autoSwitchOnError: false,
  lastVerifiedUrl: '',
  lastFailedUrl: ''
};

function clearTimers() {
  if (reconnectTimer) { clearTimeout(reconnectTimer); reconnectTimer = null; }
  if (rebufferDebounceTimer) { clearTimeout(rebufferDebounceTimer); rebufferDebounceTimer = null; }
  if (stallTimer) { clearTimeout(stallTimer); stallTimer = null; }
}

function revokeBlobUrl() {
  if (currentBlobUrl) {
    try { URL.revokeObjectURL(currentBlobUrl); } catch (_) {}
    currentBlobUrl = null;
  }
}

function pushState(extra) {
  const payload = Object.assign({}, state, extra || {});
  state.lastVerifiedUrl = '';
  state.lastFailedUrl = '';
  updateMediaSession();
  chrome.runtime.sendMessage({ type: 'OFFSCREEN_STATE', state: payload }).catch(() => {});
}

function updateMediaSession() {
  if (!('mediaSession' in navigator)) return;
  try {
    const st = state.station;
    if (st && st.name) {
      navigator.mediaSession.metadata = new MediaMetadata({
        title: st.name,
        artist: state.liveTrackTitle || (st.country ? `${st.country} · WebRadio` : 'WebRadio Global FM'),
        album: st.stationClass || 'LIVE STREAM',
        artwork: [
          { src: chrome.runtime.getURL('icons/icon-128.png'), sizes: '128x128', type: 'image/png' }
        ]
      });
    }
    navigator.mediaSession.playbackState = state.isPlaying ? 'playing' : (userStopped ? 'none' : 'paused');
  } catch (_) {}
}

if ('mediaSession' in navigator) {
  const safeSet = (action, fn) => {
    try { navigator.mediaSession.setActionHandler(action, fn); } catch (_) {}
  };
  safeSet('play', () => handleTogglePlayPause(true));
  safeSet('pause', () => handleTogglePlayPause(false));
  safeSet('stop', () => stopAll('STOPPED'));
  safeSet('previoustrack', () => stepQueue(-1));
  safeSet('nexttrack', () => stepQueue(1));
}

/* ── IndexedDB Offline Vault Reader ─────────────────────────────── */
function openVaultDb() {
  return new Promise((resolve, reject) => {
    const req = indexedDB.open(VAULT_DB_NAME, 1);
    req.onupgradeneeded = () => {
      const db = req.result;
      if (!db.objectStoreNames.contains(VAULT_STORE)) {
        db.createObjectStore(VAULT_STORE, { keyPath: 'id' });
      }
    };
    req.onsuccess = () => resolve(req.result);
    req.onerror = () => reject(req.error);
  });
}

async function getVaultRecord(id) {
  const db = await openVaultDb();
  return new Promise((resolve, reject) => {
    const tx = db.transaction(VAULT_STORE, 'readonly');
    const req = tx.objectStore(VAULT_STORE).get(id);
    req.onsuccess = () => resolve(req.result || null);
    req.onerror = () => reject(req.error);
  });
}

/* ── Web Audio API Zero-Internet Ambient Synth Engine ───────────── */
function stopSynthInternal(silent) {
  if (synthPingTimer) { clearInterval(synthPingTimer); synthPingTimer = null; }
  for (const n of synthNodes) {
    try { if (typeof n.stop === 'function') n.stop(); } catch (_) {}
    try { if (typeof n.disconnect === 'function') n.disconnect(); } catch (_) {}
  }
  synthNodes = [];
  if (synthCtx) {
    try { synthCtx.close(); } catch (_) {}
    synthCtx = null;
    synthGain = null;
  }
  if (state.activeSynthId) {
    state.activeSynthId = null;
    if (!silent) {
      state.isPlaying = false;
      state.isBuffering = false;
      state.playingSinceMs = 0;
      state.status = 'SYNTH STOPPED';
      userStopped = true;
      pushState();
    }
  }
}

function createNoiseBuffer(ctx, brown) {
  const len = ctx.sampleRate * 3;
  const buf = ctx.createBuffer(1, len, ctx.sampleRate);
  const out = buf.getChannelData(0);
  let last = 0;
  for (let i = 0; i < len; i++) {
    const w = Math.random() * 2 - 1;
    if (brown) {
      last = (last + 0.02 * w) / 1.02;
      out[i] = last * 3.1;
    } else {
      out[i] = w * 0.45;
    }
  }
  return buf;
}

function startSynth(channel) {
  if (!channel || !channel.mode) return;
  playSessionId++;
  clearTimers();
  revokeBlobUrl();
  try { audio.pause(); audio.removeAttribute('src'); audio.load(); } catch (_) {}
  stopSynthInternal(true);

  const AC = self.AudioContext || self.webkitAudioContext;
  if (!AC) {
    state.status = 'WEB AUDIO UNAVAILABLE';
    pushState();
    return;
  }
  const ctx = new AC();
  const master = ctx.createGain();
  master.gain.value = state.volume <= 0 ? 0 : Math.max(0.04, state.volume * 0.35);
  master.connect(ctx.destination);
  synthCtx = ctx;
  synthGain = master;

  if (channel.mode === 'drone') {
    [108, 216, 432, 434.2].forEach((freq, idx) => {
      const osc = ctx.createOscillator();
      const g = ctx.createGain();
      osc.type = idx % 2 === 0 ? 'sine' : 'triangle';
      osc.frequency.value = freq;
      g.gain.value = idx < 2 ? 0.22 : 0.10;
      osc.connect(g); g.connect(master);
      osc.start();
      synthNodes.push(osc, g);
    });
  } else if (channel.mode === 'rain') {
    const src = ctx.createBufferSource();
    src.buffer = createNoiseBuffer(ctx, false);
    src.loop = true;
    const lp = ctx.createBiquadFilter(); lp.type = 'lowpass'; lp.frequency.value = 1150;
    const hp = ctx.createBiquadFilter(); hp.type = 'highpass'; hp.frequency.value = 180;
    src.connect(lp); lp.connect(hp); hp.connect(master);
    src.start();
    synthNodes.push(src, lp, hp);
  } else if (channel.mode === 'cabin') {
    const bSrc = ctx.createBufferSource();
    bSrc.buffer = createNoiseBuffer(ctx, true);
    bSrc.loop = true;
    const blp = ctx.createBiquadFilter(); blp.type = 'lowpass'; blp.frequency.value = 160;
    const oscLow = ctx.createOscillator(); oscLow.type = 'sine'; oscLow.frequency.value = 64;
    const gLow = ctx.createGain(); gLow.gain.value = 0.22;
    bSrc.connect(blp); blp.connect(master);
    oscLow.connect(gLow); gLow.connect(master);
    bSrc.start(); oscLow.start();
    synthNodes.push(bSrc, blp, oscLow, gLow);
  } else {
    // shortwave carrier ambient + gentle telemetry ping
    const sSrc = ctx.createBufferSource();
    sSrc.buffer = createNoiseBuffer(ctx, false);
    sSrc.loop = true;
    const bp = ctx.createBiquadFilter(); bp.type = 'bandpass'; bp.frequency.value = 1400; bp.Q.value = 2.4;
    const sg = ctx.createGain(); sg.gain.value = 0.28;
    sSrc.connect(bp); bp.connect(sg); sg.connect(master);
    sSrc.start();
    synthNodes.push(sSrc, bp, sg);
    synthPingTimer = setInterval(() => {
      if (!synthCtx || synthCtx.state !== 'running') return;
      try {
        const now = synthCtx.currentTime;
        const pOsc = synthCtx.createOscillator();
        const pGain = synthCtx.createGain();
        pOsc.type = 'sine';
        pOsc.frequency.value = 1000;
        pGain.gain.setValueAtTime(0.0001, now);
        pGain.gain.exponentialRampToValueAtTime(0.11, now + 0.02);
        pGain.gain.exponentialRampToValueAtTime(0.0001, now + 0.26);
        pOsc.connect(pGain); pGain.connect(master);
        pOsc.start(now); pOsc.stop(now + 0.30);
      } catch (_) {}
    }, 3200);
  }

  userPaused = false;
  userStopped = false;
  state.activeSynthId = channel.id;
  state.station = {
    id: channel.id,
    name: channel.name,
    country: 'OFFLINE · ZERO DATA',
    countryCode: 'DSP',
    codec: 'WEB AUDIO',
    bitrate: 0,
    tags: 'ambient, focus, offline',
    stationClass: 'OFFLINE SYNTH',
    streamUrl: ''
  };
  state.isPlaying = true;
  state.isBuffering = false;
  state.playingSinceMs = Date.now();
  state.reconnectAttempt = 0;
  state.liveTrackTitle = 'Zero-Internet Local DSP';
  state.status = 'OFFLINE SYNTH · LIVE';
  pushState();
}

/* ── Live Radio & Offline Vault Playback ────────────────────────── */
function playStation(st, isReconnect = false) {
  if (!st || !st.streamUrl) return;
  // Support custom idb:// vault URLs seamlessly
  if (String(st.streamUrl).startsWith('idb://')) {
    const id = String(st.streamUrl).slice('idb://'.length);
    playVaultById(id, st);
    return;
  }

  stopSynthInternal(true);
  clearTimers();
  revokeBlobUrl();

  const sid = ++playSessionId;
  userPaused = false;
  userStopped = false;
  state.station = st;
  state.activeSynthId = null;
  state.isBuffering = true;
  state.isPlaying = false;
  state.liveTrackTitle = '';
  if (!isReconnect) {
    state.reconnectAttempt = 0;
    state.playingSinceMs = 0;
    state.status = `CONNECTING · ${st.countryCode || 'INT'}...`;
  } else {
    state.status = `RECONNECTING (${state.reconnectAttempt})...`;
  }
  audio.loop = false;
  audio.volume = state.volume;

  // Cache-buster only on reconnect so we get fresh live audio edge (never cached stale bytes)
  let targetUrl = st.streamUrl;
  if (isReconnect && /^https?:\/\//i.test(targetUrl)) {
    const sep = targetUrl.includes('?') ? '&' : '?';
    targetUrl = `${targetUrl}${sep}_wr_r=${Date.now()}`;
  }

  pushState();

  try {
    audio.pause();
    audio.src = targetUrl;
    audio.load();
    const p = audio.play();
    if (p && typeof p.catch === 'function') {
      p.catch(() => {
        if (sid !== playSessionId || userStopped || userPaused) return;
        handleStreamFailure(sid, 'PLAYBACK BLOCKED / STREAM UNAVAILABLE');
      });
    }
  } catch (_) {
    handleStreamFailure(sid, 'STREAM INIT ERROR');
    return;
  }

  // 22-second initial connect timeout (matches Android Channel Lock reliability)
  stallTimer = setTimeout(() => {
    if (sid !== playSessionId || userStopped || userPaused) return;
    if (!state.isPlaying) {
      handleStreamFailure(sid, 'CONNECTION TIMEOUT');
    }
  }, 22000);
}

async function playVaultById(id, fallbackMeta) {
  stopSynthInternal(true);
  clearTimers();
  revokeBlobUrl();
  const sid = ++playSessionId;
  userPaused = false;
  userStopped = false;

  try {
    const rec = await getVaultRecord(id);
    if (sid !== playSessionId) return;
    if (!rec || !rec.blob) {
      state.isBuffering = false;
      state.isPlaying = false;
      state.status = 'OFFLINE FILE NOT FOUND';
      pushState();
      return;
    }
    currentBlobUrl = URL.createObjectURL(rec.blob);
    state.station = fallbackMeta || {
      id: `VAULT-${rec.id}`,
      name: rec.name,
      country: 'OFFLINE VAULT',
      countryCode: 'OFF',
      codec: (rec.ext || 'AUDIO').toUpperCase(),
      bitrate: 0,
      tags: 'local file, offline',
      stationClass: 'OFFLINE FILE',
      streamUrl: `idb://${rec.id}`
    };
    state.activeSynthId = null;
    state.isBuffering = true;
    state.isPlaying = false;
    state.playingSinceMs = 0;
    state.liveTrackTitle = 'Local Offline Audio Vault';
    state.status = 'LOADING LOCAL FILE...';
    audio.loop = true;
    audio.volume = state.volume;
    audio.src = currentBlobUrl;
    pushState();
    await audio.play();
  } catch (_) {
    if (sid !== playSessionId) return;
    state.isBuffering = false;
    state.isPlaying = false;
    state.status = 'CANNOT DECODE LOCAL FILE';
    pushState();
  }
}

function handleStreamFailure(sid, reason) {
  if (sid !== playSessionId || userStopped || userPaused) return;
  clearTimers();
  const st = state.station;
  if (!st || !st.streamUrl || String(st.streamUrl).startsWith('idb://')) {
    state.isPlaying = false;
    state.isBuffering = false;
    state.status = reason || 'STOPPED';
    pushState();
    return;
  }

  // Strict Channel Lock (default ON): reconnect SAME channel unless user unlocked auto-switch
  if (state.autoSwitchOnError && state.reconnectAttempt >= 1 && queue.length > 1) {
    state.lastFailedUrl = st.streamUrl;
    stepQueue(1);
    return;
  }

  if (state.reconnectAttempt < 5) {
    state.reconnectAttempt++;
    const delayMs = Math.min(18000, 2500 * Math.pow(1.6, state.reconnectAttempt - 1));
    state.isPlaying = false;
    state.isBuffering = true;
    state.status = `LOCKED · RETRY ${state.reconnectAttempt}/5...`;
    pushState();
    reconnectTimer = setTimeout(() => {
      if (sid !== playSessionId || userStopped || userPaused) return;
      playStation(st, true);
    }, delayMs);
  } else {
    state.isPlaying = false;
    state.isBuffering = false;
    state.playingSinceMs = 0;
    state.status = 'STREAM OFFLINE · TAP PLAY TO RETRY';
    state.lastFailedUrl = st.streamUrl;
    pushState();
  }
}

function stopAll(reason) {
  playSessionId++;
  clearTimers();
  revokeBlobUrl();
  stopSynthInternal(true);
  userPaused = false;
  userStopped = true;
  try {
    audio.pause();
    audio.removeAttribute('src');
    audio.load();
  } catch (_) {}
  state.isPlaying = false;
  state.isBuffering = false;
  state.playingSinceMs = 0;
  state.reconnectAttempt = 0;
  state.liveTrackTitle = '';
  state.sleepEndsAt = 0;
  state.status = reason || 'STOPPED';
  pushState();
}

function handleTogglePlayPause(forcePlay) {
  if (state.activeSynthId) {
    if (forcePlay === true) return;
    stopSynthInternal(false);
    return;
  }
  const wantPlay = typeof forcePlay === 'boolean' ? forcePlay : (!state.isPlaying && !state.isBuffering);
  if (wantPlay) {
    if (state.station && state.station.streamUrl) {
      if (String(state.station.streamUrl).startsWith('idb://') && currentBlobUrl) {
        userPaused = false;
        userStopped = false;
        audio.play().catch(() => playStation(state.station));
      } else {
        // Fresh live edge on resume so live radio is always real-time (never stale!)
        playStation(state.station, false);
      }
    } else if (queue.length > 0) {
      playStation(queue[0], false);
    }
  } else {
    playSessionId++;
    clearTimers();
    userPaused = true;
    try { audio.pause(); } catch (_) {}
    state.isPlaying = false;
    state.isBuffering = false;
    state.status = 'PAUSED';
    pushState();
  }
}

function stepQueue(delta) {
  if (!queue.length) return;
  const curUrl = state.station ? state.station.streamUrl : '';
  const idx = queue.findIndex((s) => s && s.streamUrl === curUrl);
  const next = queue[(idx === -1 ? 0 : (idx + delta + queue.length) % queue.length)];
  if (next) playStation(next, false);
}

/* ── HTML5 Audio Events (with 4s rebuffer debounce like Android v1.0.5) ── */
audio.addEventListener('playing', () => {
  if (userStopped || userPaused) return;
  if (stallTimer) { clearTimeout(stallTimer); stallTimer = null; }
  if (rebufferDebounceTimer) { clearTimeout(rebufferDebounceTimer); rebufferDebounceTimer = null; }
  const isVault = state.station && String(state.station.streamUrl || '').startsWith('idb://');
  state.isPlaying = true;
  state.isBuffering = false;
  state.reconnectAttempt = 0;
  if (!state.playingSinceMs) state.playingSinceMs = Date.now();
  state.status = isVault
    ? 'OFFLINE VAULT · PLAYING'
    : `ON AIR · LIVE (${(state.station && state.station.countryCode) || 'INT'})`;
  if (!isVault && state.station && state.station.streamUrl) {
    state.lastVerifiedUrl = state.station.streamUrl;
  }
  pushState();
});

audio.addEventListener('waiting', () => {
  if (userStopped || userPaused) return;
  if (rebufferDebounceTimer) return;
  // Ignore brief <4s network jitter so UI never flashes SYNCING continuously
  rebufferDebounceTimer = setTimeout(() => {
    rebufferDebounceTimer = null;
    if (userStopped || userPaused || !audio.paused && audio.readyState >= 3) return;
    state.isBuffering = true;
    state.status = 'BUFFERING LIVE STREAM...';
    pushState();
  }, 4000);
});

audio.addEventListener('error', () => {
  if (userStopped || userPaused || !audio.getAttribute('src')) return;
  handleStreamFailure(playSessionId, 'STREAM ERROR');
});

audio.addEventListener('ended', () => {
  if (userStopped || userPaused) return;
  const isVault = state.station && String(state.station.streamUrl || '').startsWith('idb://');
  if (!isVault) {
    handleStreamFailure(playSessionId, 'STREAM ENDED');
  }
});

/* ── Message Handler from Service Worker ────────────────────────── */
chrome.runtime.onMessage.addListener((msg, _sender, sendResponse) => {
  if (!msg || msg.target !== 'offscreen') return false;

  switch (msg.type) {
    case 'REQUEST_STATE':
      sendResponse({ ok: true, state: Object.assign({}, state) });
      return false;
    case 'PLAY_STATION':
      playStation(msg.station, false);
      sendResponse({ ok: true });
      return false;
    case 'TOGGLE_PLAY_PAUSE':
      handleTogglePlayPause();
      sendResponse({ ok: true });
      return false;
    case 'STOP':
      stopAll(msg.reason || 'STOPPED');
      sendResponse({ ok: true });
      return false;
    case 'SET_VOLUME': {
      const v = Math.max(0, Math.min(1, Number(msg.volume)));
      state.volume = Number.isFinite(v) ? v : 0.8;
      audio.volume = state.volume;
      if (synthGain) synthGain.gain.value = state.volume <= 0 ? 0 : Math.max(0.04, state.volume * 0.35);
      sendResponse({ ok: true });
      return false;
    }
    case 'SET_QUEUE':
      if (Array.isArray(msg.queue)) queue = msg.queue.filter((s) => s && s.streamUrl);
      sendResponse({ ok: true });
      return false;
    case 'STEP_STATION':
      stepQueue(Number(msg.delta || 1));
      sendResponse({ ok: true });
      return false;
    case 'AUTO_TUNE_NOW': {
      const cc = String(msg.countryCode || 'ALL').toUpperCase();
      const pool = (cc && cc !== 'ALL')
        ? queue.filter((s) => String(s.countryCode || '').toUpperCase() === cc)
        : queue;
      const list = pool.length ? pool : queue;
      if (list.length) {
        const curUrl = state.station ? state.station.streamUrl : '';
        const idx = list.findIndex((s) => s.streamUrl === curUrl);
        const pick = list[(idx === -1 ? 0 : (idx + 1) % list.length)];
        playStation(pick, false);
      }
      sendResponse({ ok: true });
      return false;
    }
    case 'SET_AUTO_TUNE':
      state.autoSwitchOnError = !!msg.enabled;
      pushState();
      sendResponse({ ok: true });
      return false;
    case 'START_SYNTH':
      startSynth(msg.channel);
      sendResponse({ ok: true });
      return false;
    case 'STOP_SYNTH':
      stopSynthInternal(!!msg.silent);
      sendResponse({ ok: true });
      return false;
    case 'PLAY_VAULT_ID':
      playVaultById(msg.id, msg.meta);
      sendResponse({ ok: true });
      return false;
    case 'SYNC_SLEEP_META':
      state.sleepEndsAt = Number(msg.sleepEndsAt || 0);
      sendResponse({ ok: true });
      return false;
    default:
      sendResponse({ ok: false });
      return false;
  }
});
