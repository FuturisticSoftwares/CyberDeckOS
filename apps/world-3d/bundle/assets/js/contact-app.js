/* ============================================================================
 * FuturisticSoftwares — Zero-Leak Email Dispatch Composer
 * Operates 100% client-side with honeypot protection, strict email & length
 * validation, direct mailto: launch (with Gmail Web & Copy fallbacks), and
 * zero exposed public database.
 * ============================================================================ */

(function initContactApp(global) {
  'use strict';

  const SEC = global.FS_SECURITY;
  const CFG = global.FS_SITE_CONFIG;
  const DEVELOPER_EMAIL = 'n0ns3ns31988@gmail.com';

  function bootContact() {
    const form = document.getElementById('fs-contact-form');
    if (!form) return;

    const openedAt = Date.now();
    let lastDispatch = 0;

    const statusBox = document.getElementById('contact-status-box');
    const copyBtn = document.getElementById('contact-copy-btn');
    const gmailBtn = document.getElementById('contact-gmail-btn');

    function setStatus(msg, isError) {
      if (!statusBox) return;
      statusBox.textContent = msg;
      statusBox.className = isError ? 'hud-tag hud-tag--amber' : 'hud-tag hud-tag--emerald';
    }

    function buildPayload() {
      const hp = form.querySelector('[name="website_hp"]');
      if (hp && hp.value.trim() !== '') {
        return { error: 'Automated bot submission blocked by honeypot guard.' };
      }
      if (Date.now() - openedAt < 1200) {
        return { error: 'Please complete the inquiry fields before transmitting.' };
      }
      if (Date.now() - lastDispatch < 3500) {
        return { error: 'Cooldown active (3.5s) to prevent duplicate transmissions.' };
      }

      const emailField = form.querySelector('[name="sender_email"]') || form.querySelector('[name="sender_name"]');
      const senderEmail = SEC.sanitizeText(emailField ? emailField.value : '', 120).toLowerCase();
      const topic = SEC.sanitizeText(form.querySelector('[name="topic"]').value, 60);
      const message = SEC.sanitizeText(form.querySelector('[name="message"]').value, 1800);

      if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(senderEmail)) {
        return { error: 'Enter a valid email address (e.g. your.email@example.com).' };
      }
      if (message.length < 10) {
        return { error: 'Enter a clear message (at least 10 characters).' };
      }

      const targetEmail = (CFG && CFG.contact && CFG.contact.publicEmail) || DEVELOPER_EMAIL;
      const subject = `[FuturisticSoftwares // ${topic}] from ${senderEmail}`;
      const body = [
        `Transmission Target: ${(CFG && CFG.brand && CFG.brand.name) || 'FuturisticSoftwares'} (${(CFG && CFG.brand && CFG.brand.owner) || 'Cabin Castle'})`,
        `Reply-To Sender Email: ${senderEmail}`,
        `Category: ${topic}`,
        `Timestamp (UTC): ${new Date().toISOString()}`,
        '----------------------------------------',
        message
      ].join('\n');

      return { targetEmail, senderEmail, subject, body };
    }

    form.addEventListener('submit', (e) => {
      e.preventDefault();
      const res = buildPayload();
      if (res.error) {
        setStatus(res.error, true);
        return;
      }
      lastDispatch = Date.now();
      // Keep @ unencoded in mailto recipient so Outlook / Windows Mail / Apple Mail always populate To: cleanly!
      const mailtoHref = `mailto:${res.targetEmail}?subject=${encodeURIComponent(res.subject)}&body=${encodeURIComponent(res.body)}`;
      setStatus(`Launching mail client addressed to ${res.targetEmail} — click Send in your mail app to deliver.`, false);
      if (global.FS_HUD) global.FS_HUD.showToast(`Mail composer ready → ${res.targetEmail}`);
      global.location.href = mailtoHref;
    });

    if (gmailBtn) {
      gmailBtn.addEventListener('click', () => {
        const res = buildPayload();
        if (res.error) {
          setStatus(res.error, true);
          return;
        }
        lastDispatch = Date.now();
        const gmailUrl = `https://mail.google.com/mail/?view=cm&fs=1&to=${encodeURIComponent(res.targetEmail)}&su=${encodeURIComponent(res.subject)}&body=${encodeURIComponent(res.body)}`;
        setStatus(`Opening Gmail Web compose addressed to ${res.targetEmail}.`, false);
        global.open(gmailUrl, '_blank', 'noopener,noreferrer');
      });
    }

    if (copyBtn) {
      copyBtn.addEventListener('click', () => {
        const res = buildPayload();
        if (res.error) {
          setStatus(res.error, true);
          return;
        }
        const packet = `To: ${res.targetEmail}\nFrom: ${res.senderEmail}\nSubject: ${res.subject}\n\n${res.body}`;
        if (navigator.clipboard && navigator.clipboard.writeText) {
          navigator.clipboard.writeText(packet).then(() => {
            setStatus(`Formatted message copied (To: ${res.targetEmail}).`, false);
            if (global.FS_HUD) global.FS_HUD.showToast('Transmission packet copied to clipboard');
          }).catch(() => {
            setStatus('Clipboard access blocked by browser. Use Launch Mail Client instead.', true);
          });
        } else {
          setStatus('Clipboard API unavailable in this browser context.', true);
        }
      });
    }
  }

  document.addEventListener('DOMContentLoaded', bootContact);
})(window);
