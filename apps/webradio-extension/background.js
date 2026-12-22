'use strict';

/**
 * WebRadio Extension — MV3 Service Worker
 * Manages the continuous background audio Offscreen Document, toolbar badge,
 * sleep timer alarms, keyboard shortcuts, and context menus.
 * Developed by: FuturisticSoftwares | Owner: Cabin Castle
 */

const OFFSCREEN_URL = 'offscreen.html';
const SLEEP_ALARM = 'webradio_sleep_stop';

let creatingOffscreen = null;
let latestState = {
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
  vizStyle: 'neon_bars'
};

async function hasOffscreenDocument() {
  if (chrome.runtime && typeof chrome.runtime.getContexts === 'function') {
    const contexts = await chrome.runtime.getContexts({
      contextTypes: ['OFFSCREEN_DOCUMENT'],
      documentUrls: [chrome.runtime.getURL(OFFSCREEN_URL)]
    });
    return contexts.length > 0;
  }
  return false;
}

async function ensureOffscreen() {
  if (await hasOffscreenDocument()) return;
  if (creatingOffscreen) {
    await creatingOffscreen;
    return;
  }
  creatingOffscreen = chrome.offscreen.createDocument({
    url: OFFSCREEN_URL,
    reasons: ['AUDIO_PLAYBACK'],
    justification: 'Continuous live international web radio, offline audio vault, and ambient synth playback when popup is closed.'
  }).catch((err) => {
    if (!String(err && err.message || err).includes('Only a single offscreen')) {
      throw err;
    }
  }).finally(() => {
    creatingOffscreen = null;
  });
  await creatingOffscreen;
}

function updateBadge(st) {
  try {
    if (!chrome.action) return;
    if (st.isPlaying) {
      chrome.action.setBadgeText({ text: st.activeSynthId ? 'DSP' : 'ON' });
      chrome.action.setBadgeBackgroundColor({ color: '#10b981' });
      if (chrome.action.setBadgeTextColor) chrome.action.setBadgeTextColor({ color: '#02150e' });
      const titleName = (st.station && st.station.name) ? st.station.name : 'Live Radio';
      chrome.action.setTitle({ title: `WebRadio — Playing: ${titleName}` });
    } else if (st.isBuffering) {
      chrome.action.setBadgeText({ text: '...' });
      chrome.action.setBadgeBackgroundColor({ color: '#06b6d4' });
      if (chrome.action.setBadgeTextColor) chrome.action.setBadgeTextColor({ color: '#02131d' });
      chrome.action.setTitle({ title: 'WebRadio — Connecting...' });
    } else {
      chrome.action.setBadgeText({ text: '' });
      chrome.action.setTitle({ title: 'WebRadio — Global FM & Tuner' });
    }
  } catch (_) {}
}

function persistSessionState() {
  try {
    if (chrome.storage && chrome.storage.session) {
      chrome.storage.session.set({ wr_runtime_state: latestState }).catch(() => {});
    }
  } catch (_) {}
}

async function forwardToOffscreen(payload) {
  await ensureOffscreen();
  return new Promise((resolve) => {
    chrome.runtime.sendMessage(Object.assign({ target: 'offscreen' }, payload), (resp) => {
      if (chrome.runtime.lastError) {
        resolve({ ok: false, error: chrome.runtime.lastError.message });
      } else {
        resolve(resp || { ok: true });
      }
    });
  });
}

function broadcastStateToViews() {
  chrome.runtime.sendMessage({ target: 'ui', type: 'STATE_UPDATE', state: latestState }).catch(() => {});
}

function setupContextMenus() {
  if (!chrome.contextMenus) return;
  chrome.contextMenus.removeAll(() => {
    const items = [
      { id: 'wr_open_panel', title: 'Open WebRadio Side Panel', contexts: ['action'] },
      { id: 'wr_open_tab', title: 'Open WebRadio in Full Tab', contexts: ['action'] },
      { id: 'wr_sep', type: 'separator', contexts: ['action'] },
      { id: 'wr_toggle', title: 'Play / Pause Radio', contexts: ['action'] },
      { id: 'wr_next', title: 'Next Station', contexts: ['action'] },
      { id: 'wr_stop', title: 'Stop Playback', contexts: ['action'] }
    ];
    for (const item of items) {
      try { chrome.contextMenus.create(item); } catch (_) {}
    }
  });
}

chrome.runtime.onInstalled.addListener(() => {
  setupContextMenus();
  if (chrome.sidePanel && chrome.sidePanel.setPanelBehavior) {
    // Keep popup on left-click; users can dock Side Panel from header button, shortcut, or context menu
    chrome.sidePanel.setPanelBehavior({ openPanelOnActionClick: false }).catch(() => {});
  }
});

chrome.runtime.onStartup.addListener(() => {
  setupContextMenus();
  updateBadge(latestState);
});

if (chrome.contextMenus) {
  chrome.contextMenus.onClicked.addListener(async (info, tab) => {
    if (info.menuItemId === 'wr_open_panel') {
      if (chrome.sidePanel && tab && tab.windowId !== undefined) {
        chrome.sidePanel.open({ windowId: tab.windowId }).catch(() => {});
      }
    } else if (info.menuItemId === 'wr_open_tab') {
      chrome.tabs.create({ url: chrome.runtime.getURL('player.html?mode=tab') }).catch(() => {});
    } else if (info.menuItemId === 'wr_toggle') {
      if (await hasOffscreenDocument()) forwardToOffscreen({ type: 'TOGGLE_PLAY_PAUSE' });
    } else if (info.menuItemId === 'wr_next') {
      if (await hasOffscreenDocument()) forwardToOffscreen({ type: 'STEP_STATION', delta: 1 });
    } else if (info.menuItemId === 'wr_stop') {
      if (await hasOffscreenDocument()) forwardToOffscreen({ type: 'STOP' });
      chrome.alarms.clear(SLEEP_ALARM).catch(() => {});
    }
  });
}

if (chrome.commands) {
  chrome.commands.onCommand.addListener(async (command) => {
    if (command === 'toggle-play-pause') {
      if (await hasOffscreenDocument()) {
        forwardToOffscreen({ type: 'TOGGLE_PLAY_PAUSE' });
      }
    } else if (command === 'next-station') {
      if (await hasOffscreenDocument()) {
        forwardToOffscreen({ type: 'STEP_STATION', delta: 1 });
      }
    } else if (command === 'open-side-panel') {
      if (chrome.sidePanel) {
        const win = await chrome.windows.getLastFocused().catch(() => null);
        if (win && win.id !== undefined) {
          chrome.sidePanel.open({ windowId: win.id }).catch(() => {});
        }
      }
    }
  });
}

if (chrome.alarms) {
  chrome.alarms.onAlarm.addListener(async (alarm) => {
    if (alarm && alarm.name === SLEEP_ALARM) {
      latestState.sleepEndsAt = 0;
      if (await hasOffscreenDocument()) {
        await forwardToOffscreen({ type: 'STOP', reason: 'SLEEP TIMER STOPPED' });
      }
      persistSessionState();
      updateBadge(latestState);
      broadcastStateToViews();
    }
  });
}

chrome.runtime.onMessage.addListener((msg, _sender, sendResponse) => {
  if (!msg || typeof msg !== 'object') return false;

  // Ignore messages explicitly targeted at offscreen or ui
  if (msg.target === 'offscreen' || msg.target === 'ui') return false;

  if (msg.type === 'OFFSCREEN_STATE') {
    latestState = Object.assign({}, latestState, msg.state || {});
    persistSessionState();
    updateBadge(latestState);
    broadcastStateToViews();
    sendResponse({ ok: true });
    return false;
  }

  if (msg.type === 'GET_STATE') {
    (async () => {
      if (await hasOffscreenDocument()) {
        const r = await forwardToOffscreen({ type: 'REQUEST_STATE' });
        if (r && r.state) {
          latestState = Object.assign({}, latestState, r.state);
          updateBadge(latestState);
        }
      } else if (chrome.storage && chrome.storage.session) {
        const saved = await chrome.storage.session.get('wr_runtime_state').catch(() => ({}));
        if (saved && saved.wr_runtime_state) {
          latestState = Object.assign({}, latestState, saved.wr_runtime_state, {
            isPlaying: false,
            isBuffering: false
          });
        }
      }
      sendResponse({ ok: true, state: latestState });
    })();
    return true;
  }

  if (msg.type === 'SET_SLEEP_TIMER') {
    const mins = Math.max(0, Number(msg.minutes || 0));
    chrome.alarms.clear(SLEEP_ALARM).catch(() => {});
    if (mins > 0) {
      latestState.sleepEndsAt = Date.now() + mins * 60000;
      chrome.alarms.create(SLEEP_ALARM, { delayInMinutes: mins });
    } else {
      latestState.sleepEndsAt = 0;
    }
    hasOffscreenDocument().then((yes) => {
      if (yes) forwardToOffscreen({ type: 'SYNC_SLEEP_META', sleepEndsAt: latestState.sleepEndsAt });
    });
    persistSessionState();
    broadcastStateToViews();
    sendResponse({ ok: true, sleepEndsAt: latestState.sleepEndsAt });
    return false;
  }

  if (msg.type === 'OPEN_FULL_TAB') {
    chrome.tabs.create({ url: chrome.runtime.getURL('player.html?mode=tab') })
      .then(() => sendResponse({ ok: true }))
      .catch((e) => sendResponse({ ok: false, error: String(e) }));
    return true;
  }

  if (msg.type === 'OPEN_EXTERNAL_URL') {
    const u = String(msg.url || '').trim();
    if (/^https?:\/\//i.test(u)) {
      chrome.tabs.create({ url: u }).catch(() => {});
      sendResponse({ ok: true });
    } else {
      sendResponse({ ok: false, error: 'Blocked non-HTTP URL' });
    }
    return false;
  }

  if (msg.type === 'SET_VIZ_STYLE') {
    latestState.vizStyle = String(msg.styleId || 'neon_bars');
    persistSessionState();
    broadcastStateToViews();
    sendResponse({ ok: true });
    return false;
  }

  const audioCommands = new Set([
    'PLAY_STATION',
    'TOGGLE_PLAY_PAUSE',
    'STOP',
    'SET_VOLUME',
    'SET_QUEUE',
    'STEP_STATION',
    'SET_AUTO_TUNE',
    'START_SYNTH',
    'STOP_SYNTH',
    'PLAY_VAULT_ID',
    'AUTO_TUNE_NOW'
  ]);

  if (audioCommands.has(msg.type)) {
    if (msg.type === 'STOP') {
      latestState.sleepEndsAt = 0;
      chrome.alarms.clear(SLEEP_ALARM).catch(() => {});
    }
    forwardToOffscreen(msg).then(sendResponse);
    return true;
  }

  return false;
});
