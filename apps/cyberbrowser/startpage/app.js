(function initCyberBrowserStartPage() {
  'use strict';

  const clockEl = document.getElementById('cb-clock');
  const envEl = document.getElementById('cb-env');
  const formEl = document.getElementById('cb-search-form');
  const engineEl = document.getElementById('cb-engine');
  const pillsWrap = document.getElementById('cb-engine-pills');
  const queryEl = document.getElementById('cb-query');
  const clearBtn = document.getElementById('cb-clear-btn');
  const statusEl = document.getElementById('cb-search-status');
  const recentWrap = document.getElementById('cb-recent-wrap');
  const recentList = document.getElementById('cb-recent-list');
  const recentClear = document.getElementById('cb-recent-clear');

  const RECENT_KEY = 'cb_startpage_recent_v24';
  const ENGINE_KEY = 'cb_startpage_engine_v24';

  const ENGINES = {
    bing:       { label: 'BING',       url: (q) => `https://www.bing.com/search?q=${encodeURIComponent(q)}`, placeholder: 'Search with Bing or enter any URL (e.g., github.com, 127.0.0.1:8765)...' },
    ddg:        { label: 'DUCKDUCKGO', url: (q) => `https://duckduckgo.com/?q=${encodeURIComponent(q)}`, placeholder: 'Private search with DuckDuckGo or enter any URL...' },
    google:     { label: 'GOOGLE',     url: (q) => `https://www.google.com/search?q=${encodeURIComponent(q)}`, placeholder: 'Search with Google or enter any URL...' },
    github:     { label: 'GITHUB',     url: (q) => `https://github.com/search?q=${encodeURIComponent(q)}`, placeholder: 'Search GitHub repositories, code & security tools...' },
    youtube:    { label: 'YOUTUBE',    url: (q) => `https://www.youtube.com/results?search_query=${encodeURIComponent(q)}`, placeholder: 'Search YouTube videos, tutorials & live streams...' },
    wikipedia:  { label: 'WIKIPEDIA',  url: (q) => `https://en.wikipedia.org/w/index.php?search=${encodeURIComponent(q)}`, placeholder: 'Search Wikipedia encyclopedia articles...' },
    shodan:     { label: 'SHODAN',     url: (q) => `https://www.shodan.io/search?query=${encodeURIComponent(q)}`, placeholder: 'Search Shodan passive internet exposure telemetry...' },
    crtsh:      { label: 'CRT.SH',     url: (q) => `https://crt.sh/?q=${encodeURIComponent(q)}`, placeholder: 'Inspect Certificate Transparency logs for a domain...' },
    virustotal: { label: 'VIRUSTOTAL', url: (q) => `https://www.virustotal.com/gui/search/${encodeURIComponent(q)}`, placeholder: 'Check domain, IPv4, URL or file SHA-256 on VirusTotal...' }
  };

  function resolveTargetUrl(rawInput, engineKey) {
    const raw = String(rawInput || '').trim();
    if (!raw) return '';
    if (/^(https?|file):\/\//i.test(raw)) return raw;
    if (/^(localhost|127\.0\.0\.1)(:\d+)?(\/.*)?$/i.test(raw)) return `http://${raw}`;
    // Direct domain or IPv4 without spaces (e.g., futuristicsoftwares.github.io or 1.1.1.1)
    if (!/\s/.test(raw) && (/^([a-z0-9-]+\.)+[a-z]{2,}(:\d+)?(\/.*)?$/i.test(raw) || /^\d{1,3}(\.\d{1,3}){3}(:\d+)?(\/.*)?$/.test(raw))) {
      return `https://${raw}`;
    }
    const spec = ENGINES[engineKey] || ENGINES.bing;
    return spec.url(raw);
  }

  function setActiveEngine(key) {
    const k = ENGINES[key] ? key : 'bing';
    if (engineEl) engineEl.value = k;
    if (queryEl) queryEl.placeholder = ENGINES[k].placeholder;
    if (statusEl) statusEl.textContent = `ENGINE: ${ENGINES[k].label} • ENTER TO SEARCH • CTRL+ENTER FOR NEW TAB`;
    if (pillsWrap) {
      pillsWrap.querySelectorAll('.cb-epill').forEach((btn) => {
        const active = btn.getAttribute('data-engine') === k;
        btn.classList.toggle('is-active', active);
        btn.setAttribute('aria-selected', active ? 'true' : 'false');
      });
    }
    try { localStorage.setItem(ENGINE_KEY, k); } catch (_e) { /* storage disabled */ }
  }

  function loadRecent() {
    try {
      const parsed = JSON.parse(localStorage.getItem(RECENT_KEY) || '[]');
      return Array.isArray(parsed) ? parsed.slice(0, 6) : [];
    } catch (_e) {
      return [];
    }
  }

  function saveRecent(query) {
    const clean = String(query || '').trim().slice(0, 72);
    if (!clean) return;
    const list = [clean, ...loadRecent().filter((x) => x.toLowerCase() !== clean.toLowerCase())].slice(0, 6);
    try { localStorage.setItem(RECENT_KEY, JSON.stringify(list)); } catch (_e) { /* ignore */ }
    renderRecent();
  }

  function renderRecent() {
    if (!recentWrap || !recentList) return;
    const items = loadRecent();
    recentList.textContent = '';
    if (!items.length) {
      recentWrap.hidden = true;
      return;
    }
    recentWrap.hidden = false;
    items.forEach((txt) => {
      const chip = document.createElement('button');
      chip.type = 'button';
      chip.className = 'cb-recent-chip';
      chip.textContent = txt;
      chip.addEventListener('click', () => {
        if (queryEl) queryEl.value = txt;
        executeSearch(false);
      });
      recentList.appendChild(chip);
    });
  }

  function executeSearch(openInNewTab) {
    const raw = String(queryEl ? queryEl.value : '').trim();
    if (!raw) {
      if (queryEl) queryEl.focus();
      return;
    }
    const eng = engineEl ? engineEl.value : 'bing';
    const target = resolveTargetUrl(raw, eng);
    if (!target) return;
    saveRecent(raw);
    if (statusEl) statusEl.textContent = `NAVIGATING -> ${target.slice(0, 78)}`;
    if (openInNewTab) {
      const pop = window.open(target, '_blank', 'noopener,noreferrer');
      if (!pop) window.location.assign(target);
    } else {
      window.location.assign(target);
    }
  }

  // Wire engine pills + dropdown sync
  if (pillsWrap) {
    pillsWrap.addEventListener('click', (e) => {
      const btn = e.target.closest('.cb-epill');
      if (!btn) return;
      setActiveEngine(btn.getAttribute('data-engine'));
      if (queryEl) queryEl.focus();
    });
  }
  if (engineEl) {
    engineEl.addEventListener('change', () => setActiveEngine(engineEl.value));
  }

  // Wire search submit, Ctrl+Enter new tab, clear button & '/' shortcut
  if (formEl) {
    formEl.addEventListener('submit', (e) => {
      e.preventDefault();
      executeSearch(false);
    });
  }
  if (queryEl) {
    queryEl.addEventListener('input', () => {
      if (clearBtn) clearBtn.hidden = !queryEl.value;
    });
    queryEl.addEventListener('keydown', (e) => {
      if (e.key === 'Enter' && (e.ctrlKey || e.metaKey)) {
        e.preventDefault();
        executeSearch(true);
      }
    });
  }
  if (clearBtn) {
    clearBtn.addEventListener('click', () => {
      if (queryEl) {
        queryEl.value = '';
        queryEl.focus();
      }
      clearBtn.hidden = true;
    });
  }
  if (recentClear) {
    recentClear.addEventListener('click', () => {
      try { localStorage.removeItem(RECENT_KEY); } catch (_e) { /* ignore */ }
      renderRecent();
    });
  }
  document.addEventListener('keydown', (e) => {
    if (e.key === '/' && document.activeElement !== queryEl && !e.ctrlKey && !e.metaKey && !e.altKey) {
      e.preventDefault();
      if (queryEl) {
        queryEl.focus();
        queryEl.select();
      }
    }
  });

  // Live Dual Clock + Environment Telemetry
  function tick() {
    const d = new Date();
    const loc = d.toTimeString().slice(0, 8);
    const utc = d.toISOString().slice(11, 19);
    if (clockEl) clockEl.textContent = `${loc} LOC • ${utc} UTC`;
  }
  if (envEl) {
    envEl.textContent = `PLATFORM: ${navigator.platform || 'CyberDeckOS'} • ONLINE: ${navigator.onLine ? 'YES' : 'OFFLINE'}`;
  }
  window.addEventListener('online', () => {
    if (envEl) envEl.textContent = `PLATFORM: ${navigator.platform || 'CyberDeckOS'} • ONLINE: YES`;
  });
  window.addEventListener('offline', () => {
    if (envEl) envEl.textContent = `PLATFORM: ${navigator.platform || 'CyberDeckOS'} • ONLINE: OFFLINE`;
  });

  // Lightweight Holographic Orbital Background Canvas
  (function initHoloCanvas() {
    const cv = document.getElementById('cb-bg-canvas');
    if (!cv || !cv.getContext) return;
    const ctx = cv.getContext('2d');
    let w = 0;
    let h = 0;
    const nodes = [];
    const resize = () => {
      w = cv.width = window.innerWidth || 1280;
      h = cv.height = window.innerHeight || 720;
    };
    resize();
    window.addEventListener('resize', resize);
    for (let i = 0; i < 42; i += 1) {
      nodes.push({
        x: Math.random() * w,
        y: Math.random() * h,
        vx: (Math.random() - 0.5) * 0.35,
        vy: (Math.random() - 0.5) * 0.35,
        r: 1.2 + Math.random() * 1.8
      });
    }
    let ang = 0;
    let lastTs = 0;
    const frame = (ts) => {
      window.requestAnimationFrame(frame);
      if (ts - lastTs < 34) return;
      lastTs = ts;
      ang += 0.004;
      ctx.clearRect(0, 0, w, h);

      // Subtle holographic orbital arcs behind hero
      const cx = w * 0.5;
      const cy = Math.min(260, h * 0.34);
      ctx.save();
      ctx.strokeStyle = 'rgba(56, 236, 255, 0.14)';
      ctx.lineWidth = 1.2;
      ctx.beginPath();
      ctx.arc(cx, cy, 220, ang, ang + Math.PI * 1.35);
      ctx.stroke();
      ctx.strokeStyle = 'rgba(106, 255, 156, 0.12)';
      ctx.beginPath();
      ctx.arc(cx, cy, 310, -ang * 0.7, -ang * 0.7 + Math.PI * 1.15);
      ctx.stroke();
      ctx.restore();

      // Drifting telemetry constellation
      for (let i = 0; i < nodes.length; i += 1) {
        const n = nodes[i];
        n.x = (n.x + n.vx + w) % w;
        n.y = (n.y + n.vy + h) % h;
        ctx.fillStyle = i % 3 === 0 ? 'rgba(106, 255, 156, 0.55)' : 'rgba(56, 236, 255, 0.55)';
        ctx.beginPath();
        ctx.arc(n.x, n.y, n.r, 0, Math.PI * 2);
        ctx.fill();
        for (let j = i + 1; j < nodes.length; j += 1) {
          const m = nodes[j];
          const d = Math.hypot(n.x - m.x, n.y - m.y);
          if (d < 130) {
            ctx.strokeStyle = `rgba(56, 236, 255, ${((1 - d / 130) * 0.12).toFixed(3)})`;
            ctx.lineWidth = 0.8;
            ctx.beginPath();
            ctx.moveTo(n.x, n.y);
            ctx.lineTo(m.x, m.y);
            ctx.stroke();
          }
        }
      }
    };
    window.requestAnimationFrame(frame);
  })();

  let savedEng = 'bing';
  try { savedEng = localStorage.getItem(ENGINE_KEY) || 'bing'; } catch (_e) { /* ignore */ }
  setActiveEngine(savedEng);
  renderRecent();
  tick();
  setInterval(tick, 1000);
})();
