(function initCyberBrowserStartPage() {
  'use strict';

  const clockEl = document.getElementById('cb-clock');
  const envEl = document.getElementById('cb-env');
  const formEl = document.getElementById('cb-search-form');
  const engineEl = document.getElementById('cb-engine');
  const queryEl = document.getElementById('cb-query');

  const ENGINES = {
    bing: (q) => `https://www.bing.com/search?q=${encodeURIComponent(q)}`,
    ddg: (q) => `https://duckduckgo.com/?q=${encodeURIComponent(q)}`,
    google: (q) => `https://www.google.com/search?q=${encodeURIComponent(q)}`,
    github: (q) => `https://github.com/search?q=${encodeURIComponent(q)}`,
    shodan: (q) => `https://www.shodan.io/search?query=${encodeURIComponent(q)}`,
    crtsh: (q) => `https://crt.sh/?q=${encodeURIComponent(q)}`,
    virustotal: (q) => `https://www.virustotal.com/gui/search/${encodeURIComponent(q)}`
  };

  function tick() {
    const d = new Date();
    if (clockEl) clockEl.textContent = `${d.toISOString().replace('T', ' ').slice(0, 19)} UTC`;
  }

  if (envEl) {
    envEl.textContent = `PLATFORM: ${navigator.platform || 'WebOS'} • ONLINE: ${navigator.onLine ? 'YES' : 'OFFLINE'}`;
  }

  if (formEl) {
    formEl.addEventListener('submit', (e) => {
      e.preventDefault();
      const raw = String(queryEl.value || '').trim();
      if (!raw) return;
      if (/^https?:\/\//i.test(raw)) {
        window.open(raw, '_blank', 'noopener,noreferrer');
        return;
      }
      const fn = ENGINES[engineEl.value] || ENGINES.bing;
      window.open(fn(raw), '_blank', 'noopener,noreferrer');
    });
  }

  tick();
  setInterval(tick, 1000);
})();
