/* ============================================================================
 * FuturisticSoftwares — Looping Sci-Fi Kinetic Text Animation Engine
 * Randomly cycles headlines, headers, niche titles, and footer signatures
 * through Typewriter, Matrix Decode, Laser Swipe, Fade, Crossfade & Glitch-Lock
 * transitions in continuous, smooth, zero-CLS loops.
 * ============================================================================ */

(function initKineticText(global) {
  'use strict';

  const MATRIX_GLYPHS = '0123456789ABCDEF/#*+<>[]';
  const MODES = ['typewriter', 'matrix', 'swipe', 'fade', 'crossfade', 'glitch'];
  const boundElements = new WeakSet();
  const reducedMotion = global.matchMedia
    ? global.matchMedia('(prefers-reduced-motion: reduce)')
    : { matches: false };

  function isCalmMode() {
    return Boolean(reducedMotion.matches) || document.body.classList.contains('hud-fx-reduced');
  }

  function runTypewriter(node, text, done) {
    node.classList.add('hud-kinetic--typing');
    const len = text.length;
    const step = Math.max(1, Math.ceil(len / 28));
    let idx = 0;

    function next() {
      if (document.hidden || isCalmMode()) {
        node.textContent = text;
        node.classList.remove('hud-kinetic--typing');
        done();
        return;
      }
      idx = Math.min(len, idx + step);
      node.textContent = text.slice(0, idx);
      if (idx < len) {
        setTimeout(next, 24);
      } else {
        setTimeout(() => {
          node.classList.remove('hud-kinetic--typing');
          done();
        }, 240);
      }
    }
    next();
  }

  function runMatrixDecode(node, text, done) {
    const len = text.length;
    let frame = 0;
    const totalFrames = 14;

    function tick() {
      if (document.hidden || isCalmMode()) {
        node.textContent = text;
        done();
        return;
      }
      const revealCount = Math.floor((frame / totalFrames) * len);
      let out = '';
      for (let i = 0; i < len; i += 1) {
        const ch = text[i];
        if (ch === ' ' || i < revealCount) {
          out += ch;
        } else {
          out += MATRIX_GLYPHS[(frame * 7 + i * 13) % MATRIX_GLYPHS.length];
        }
      }
      node.textContent = out;
      frame += 1;
      if (frame <= totalFrames) {
        setTimeout(tick, 32);
      } else {
        node.textContent = text;
        done();
      }
    }
    tick();
  }

  function runCssTransition(node, className, durationMs, done) {
    node.classList.remove('hud-kinetic--swipe', 'hud-kinetic--fade', 'hud-kinetic--crossfade', 'hud-kinetic--glitch');
    // Force reflow cleanly for re-triggering CSS keyframe loop
    void node.offsetWidth;
    node.classList.add(className);
    setTimeout(() => {
      node.classList.remove(className);
      done();
    }, durationMs);
  }

  function attachKineticLoop(node, indexOffset) {
    if (!node || boundElements.has(node)) return;
    const originalText = (node.textContent || '').trim();
    if (!originalText) return;
    boundElements.add(node);
    node.classList.add('hud-kinetic');

    let busy = false;
    let lastMode = '';

    function triggerOnce() {
      if (busy || document.hidden || isCalmMode() || !document.body.contains(node)) {
        scheduleNext();
        return;
      }
      busy = true;
      const candidates = MODES.filter((m) => m !== lastMode);
      const mode = candidates[Math.floor(Math.random() * candidates.length)];
      lastMode = mode;

      const finish = () => {
        busy = false;
        scheduleNext();
      };

      if (mode === 'typewriter') {
        runTypewriter(node, originalText, finish);
      } else if (mode === 'matrix') {
        runMatrixDecode(node, originalText, finish);
      } else if (mode === 'swipe') {
        runCssTransition(node, 'hud-kinetic--swipe', 660, finish);
      } else if (mode === 'fade') {
        runCssTransition(node, 'hud-kinetic--fade', 700, finish);
      } else if (mode === 'crossfade') {
        runCssTransition(node, 'hud-kinetic--crossfade', 760, finish);
      } else {
        runCssTransition(node, 'hud-kinetic--glitch', 460, finish);
      }
    }

    function scheduleNext() {
      const delay = 4600 + Math.floor(Math.random() * 5200);
      setTimeout(triggerOnce, delay);
    }

    // Stagger initial activation so headlines & footer animate organically
    const initialDelay = 900 + ((indexOffset % 6) * 750) + Math.floor(Math.random() * 900);
    setTimeout(triggerOnce, initialDelay);
  }

  function observe(root) {
    const scope = root || document;
    const targets = scope.querySelectorAll('[data-kinetic], .holo-card__title, .hud-footer__bottom span');
    targets.forEach((node, idx) => attachKineticLoop(node, idx));
  }

  document.addEventListener('DOMContentLoaded', () => observe(document));

  global.FS_KINETIC = Object.freeze({ observe });
})(window);
