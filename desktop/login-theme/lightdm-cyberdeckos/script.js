(() => {
  'use strict';
  const canvas = document.getElementById('holo-bg');
  const ctx = canvas.getContext('2d');
  const clockEl = document.getElementById('clock');
  const statusEl = document.getElementById('status');
  const form = document.getElementById('login-form');
  const userIn = document.getElementById('username');
  const passIn = document.getElementById('password');
  let t = 0;

  function resize() {
    canvas.width = window.innerWidth;
    canvas.height = window.innerHeight;
  }
  window.addEventListener('resize', resize);
  resize();

  function draw() {
    t += 0.018;
    const w = canvas.width, h = canvas.height, cx = w / 2, cy = h / 2;
    ctx.fillStyle = '#000014';
    ctx.fillRect(0, 0, w, h);

    ctx.strokeStyle = 'rgba(0, 240, 255, 0.08)';
    ctx.lineWidth = 1;
    for (let x = 0; x < w; x += 50) { ctx.beginPath(); ctx.moveTo(x, 0); ctx.lineTo(x, h); ctx.stroke(); }
    for (let y = 0; y < h; y += 50) { ctx.beginPath(); ctx.moveTo(0, y); ctx.lineTo(w, y); ctx.stroke(); }

    const R = Math.min(w, h) * 0.34;
    ctx.save(); ctx.translate(cx, cy); ctx.rotate(t * 0.55);
    ctx.strokeStyle = 'rgba(0, 240, 255, 0.58)'; ctx.lineWidth = 3;
    for (let i = 0; i < 6; i++) { ctx.beginPath(); ctx.arc(0, 0, R, i * Math.PI / 3, i * Math.PI / 3 + 0.72); ctx.stroke(); }
    ctx.restore();

    ctx.save(); ctx.translate(cx, cy); ctx.rotate(-t * 0.85);
    ctx.strokeStyle = 'rgba(155, 0, 255, 0.58)'; ctx.lineWidth = 2.5;
    for (let j = 0; j < 8; j++) { ctx.beginPath(); ctx.arc(0, 0, R * 0.86, j * Math.PI / 4, j * Math.PI / 4 + 0.5); ctx.stroke(); }
    ctx.restore();
    requestAnimationFrame(draw);
  }
  requestAnimationFrame(draw);

  setInterval(() => {
    const d = new Date();
    if (clockEl) clockEl.textContent = `${d.toTimeString().slice(0, 8)}  •  ${d.toDateString().toUpperCase()}`;
  }, 1000);

  // LightDM Web-Greeter native API hooks (safe no-op if previewed in browser)
  window.authentication_complete = () => {
    if (window.lightdm && window.lightdm.is_authenticated) {
      statusEl.textContent = 'ACCESS GRANTED — LAUNCHING CYBERDECK OS...';
      window.lightdm.start_session(window.lightdm.default_session || 'plasma');
    } else {
      statusEl.textContent = 'ACCESS DENIED — INVALID PASSPHRASE';
      passIn.value = '';
      passIn.focus();
    }
  };

  form?.addEventListener('submit', (e) => {
    e.preventDefault();
    const u = (userIn.value || '').trim();
    const p = passIn.value || '';
    if (window.lightdm) {
      statusEl.textContent = 'VERIFYING CREDENTIALS...';
      window.lightdm.authenticate(u);
      setTimeout(() => { window.lightdm.respond(p); }, 180);
    } else {
      statusEl.textContent = 'PREVIEW MODE — READY FOR LIGHTDM WEB-GREETER';
    }
  });
  document.getElementById('btn-reboot')?.addEventListener('click', () => window.lightdm?.restart?.());
  document.getElementById('btn-shutdown')?.addEventListener('click', () => window.lightdm?.shutdown?.());
})();
