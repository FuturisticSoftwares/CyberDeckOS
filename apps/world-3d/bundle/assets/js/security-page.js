/* ============================================================================
 * FuturisticSoftwares — Live Security Portal Hydrator (security.html)
 * Renders live document/runtime security checks + client-side SHA-256 verifier.
 * ============================================================================ */

(function initSecurityPortal(global) {
  'use strict';

  const SEC = global.FS_SECURITY;

  function renderLiveChecks() {
    const mount = document.getElementById('security-live-matrix');
    if (!mount || !SEC) return;
    mount.textContent = '';

    const checks = SEC.runDiagnostics();
    checks.forEach((item) => {
      const badgeClass =
        item.level === 'ok'
          ? 'hud-tag hud-tag--emerald'
          : item.level === 'amber'
          ? 'hud-tag hud-tag--amber'
          : 'hud-tag hud-tag--accent';

      mount.appendChild(
        SEC.el('div', { className: 'diag-item' }, [
          SEC.el('div', {}, [
            SEC.el('div', { className: 'diag-item__title', text: item.name }),
            SEC.el('p', { className: 'diag-item__detail', text: item.detail })
          ]),
          SEC.el('span', { className: badgeClass, text: item.status })
        ])
      );
    });
  }

  function initHashVerifier() {
    const fileInput = document.getElementById('sha256-file-input');
    const output = document.getElementById('sha256-output');
    if (!fileInput || !output) return;

    fileInput.addEventListener('change', async () => {
      const file = fileInput.files && fileInput.files[0];
      if (!file) return;
      if (!global.crypto || !global.crypto.subtle) {
        output.textContent = 'Web Crypto SHA-256 requires a secure HTTPS or localhost origin.';
        return;
      }
      output.textContent = `Computing local SHA-256 digest for "${SEC.sanitizeText(file.name, 80)}"...`;
      try {
        const buffer = await file.arrayBuffer();
        const digest = await global.crypto.subtle.digest('SHA-256', buffer);
        const hex = Array.from(new Uint8Array(digest))
          .map((b) => b.toString(16).padStart(2, '0'))
          .join('');
        output.textContent = `SHA-256 (${file.name}): ${hex}`;
      } catch (_err) {
        output.textContent = 'Unable to hash selected file locally.';
      }
    });
  }

  document.addEventListener('DOMContentLoaded', () => {
    renderLiveChecks();
    initHashVerifier();
    const refreshBtn = document.getElementById('security-rerun-btn');
    if (refreshBtn) {
      refreshBtn.addEventListener('click', () => {
        renderLiveChecks();
        if (global.FS_HUD) global.FS_HUD.showToast('Live security verification refreshed');
      });
    }
  });
})(window);
