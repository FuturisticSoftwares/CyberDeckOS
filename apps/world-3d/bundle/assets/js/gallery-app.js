/* ============================================================================
 * FuturisticSoftwares — Interactive Crafts & Content Niche Gallery Engine
 * Hydrates from Admin-published CMS state (assets/data/cms-published.js) with
 * full support for uploaded images & videos + fallback holographic CAD SVG.
 * ============================================================================ */

(function initGalleryApp(global) {
  'use strict';

  const SEC = global.FS_SECURITY;
  const SVG_NS = 'http://www.w3.org/2000/svg';

  function svgEl(tag, attrs, children) {
    const node = document.createElementNS(SVG_NS, tag);
    if (attrs) {
      Object.keys(attrs).forEach((k) => node.setAttribute(k, String(attrs[k])));
    }
    if (Array.isArray(children)) {
      children.forEach((c) => {
        if (c) node.appendChild(c);
      });
    }
    return node;
  }

  function buildBlueprintSvg(type, code) {
    const svg = svgEl('svg', { viewBox: '0 0 400 225', role: 'img', 'aria-label': `Holographic schematic for ${code}` });

    const gridGroup = svgEl('g', { stroke: 'currentColor', 'stroke-opacity': '0.13', 'stroke-width': '0.75' });
    for (let x = 40; x < 400; x += 40) {
      gridGroup.appendChild(svgEl('line', { x1: x, y1: 0, x2: x, y2: 225 }));
    }
    for (let y = 37.5; y < 225; y += 37.5) {
      gridGroup.appendChild(svgEl('line', { x1: 0, y1: y, x2: 400, y2: y }));
    }
    svg.appendChild(gridGroup);

    svg.appendChild(svgEl('rect', {
      x: 16, y: 14, width: 368, height: 197,
      fill: 'none', stroke: 'currentColor', 'stroke-opacity': '0.24', 'stroke-width': '1'
    }));

    const accent = '#38ecff';
    const emerald = '#2ef2a4';
    const amber = '#ffb648';

    if (type === 'radar') {
      svg.appendChild(svgEl('circle', { cx: 200, cy: 112, r: 72, fill: 'none', stroke: accent, 'stroke-opacity': '0.48', 'stroke-width': '1.2' }));
      svg.appendChild(svgEl('circle', { cx: 200, cy: 112, r: 46, fill: 'none', stroke: accent, 'stroke-opacity': '0.35', 'stroke-dasharray': '5 4' }));
      svg.appendChild(svgEl('circle', { cx: 200, cy: 112, r: 20, fill: 'none', stroke: emerald, 'stroke-opacity': '0.75' }));
      svg.appendChild(svgEl('path', { d: 'M200 112 L254 68 A72 72 0 0 1 272 112 Z', fill: accent, 'fill-opacity': '0.15' }));
      svg.appendChild(svgEl('line', { x1: 115, y1: 112, x2: 285, y2: 112, stroke: accent, 'stroke-opacity': '0.28' }));
      svg.appendChild(svgEl('line', { x1: 200, y1: 30, x2: 200, y2: 194, stroke: accent, 'stroke-opacity': '0.28' }));
      svg.appendChild(svgEl('circle', { cx: 236, cy: 84, r: 3.5, fill: amber }));
      svg.appendChild(svgEl('circle', { cx: 168, cy: 136, r: 3, fill: emerald }));
    } else if (type === 'hud') {
      svg.appendChild(svgEl('polygon', { points: '54,40 346,40 360,54 360,174 346,188 54,188 40,174 40,54', fill: 'rgba(56,236,255,0.06)', stroke: accent, 'stroke-width': '1.4' }));
      svg.appendChild(svgEl('rect', { x: 56, y: 58, width: 120, height: 64, fill: 'none', stroke: emerald, 'stroke-opacity': '0.68' }));
      svg.appendChild(svgEl('rect', { x: 188, y: 58, width: 154, height: 112, fill: 'none', stroke: accent, 'stroke-opacity': '0.58' }));
      svg.appendChild(svgEl('rect', { x: 56, y: 132, width: 120, height: 38, fill: 'none', stroke: amber, 'stroke-opacity': '0.62' }));
      svg.appendChild(svgEl('polyline', { points: '202,142 228,118 256,128 286,88 326,98', fill: 'none', stroke: accent, 'stroke-width': '2' }));
    } else if (type === 'network') {
      const nodes = [[90, 112], [170, 62], [170, 162], [250, 112], [322, 68], [322, 156]];
      const edges = [[0, 1], [0, 2], [1, 3], [2, 3], [1, 2], [3, 4], [3, 5], [4, 5]];
      edges.forEach(([a, b]) => {
        svg.appendChild(svgEl('line', {
          x1: nodes[a][0], y1: nodes[a][1], x2: nodes[b][0], y2: nodes[b][1],
          stroke: emerald, 'stroke-opacity': '0.55', 'stroke-width': '1.3'
        }));
      });
      nodes.forEach(([nx, ny], idx) => {
        svg.appendChild(svgEl('circle', {
          cx: nx, cy: ny, r: idx === 3 ? 11 : 7,
          fill: '#04121f', stroke: idx === 3 ? amber : accent, 'stroke-width': '1.8'
        }));
      });
    } else if (type === 'prism') {
      svg.appendChild(svgEl('polygon', { points: '200,36 286,176 114,176', fill: 'rgba(56,236,255,0.07)', stroke: accent, 'stroke-width': '1.8' }));
      svg.appendChild(svgEl('polygon', { points: '200,66 254,158 146,158', fill: 'none', stroke: amber, 'stroke-opacity': '0.72', 'stroke-width': '1.2' }));
      svg.appendChild(svgEl('line', { x1: 42, y1: 126, x2: 162, y2: 108, stroke: '#ffffff', 'stroke-opacity': '0.75', 'stroke-width': '2' }));
      svg.appendChild(svgEl('line', { x1: 238, y1: 104, x2: 362, y2: 80, stroke: accent, 'stroke-width': '1.8' }));
      svg.appendChild(svgEl('line', { x1: 244, y1: 112, x2: 362, y2: 114, stroke: emerald, 'stroke-width': '1.8' }));
      svg.appendChild(svgEl('line', { x1: 248, y1: 120, x2: 362, y2: 148, stroke: amber, 'stroke-width': '1.8' }));
    } else if (type === 'globe') {
      svg.appendChild(svgEl('circle', { cx: 200, cy: 112, r: 70, fill: 'none', stroke: accent, 'stroke-width': '1.5' }));
      svg.appendChild(svgEl('ellipse', { cx: 200, cy: 112, rx: 70, ry: 24, fill: 'none', stroke: accent, 'stroke-opacity': '0.45' }));
      svg.appendChild(svgEl('ellipse', { cx: 200, cy: 112, rx: 32, ry: 70, fill: 'none', stroke: emerald, 'stroke-opacity': '0.52' }));
      svg.appendChild(svgEl('path', { d: 'M140 82 Q200 44 264 92', fill: 'none', stroke: amber, 'stroke-width': '1.6', 'stroke-dasharray': '4 3' }));
      svg.appendChild(svgEl('circle', { cx: 140, cy: 82, r: 3.5, fill: amber }));
      svg.appendChild(svgEl('circle', { cx: 264, cy: 92, r: 3.5, fill: emerald }));
    } else if (type === 'chip') {
      svg.appendChild(svgEl('rect', { x: 144, y: 56, width: 112, height: 112, fill: 'rgba(255,182,72,0.06)', stroke: amber, 'stroke-width': '1.8' }));
      svg.appendChild(svgEl('rect', { x: 164, y: 76, width: 72, height: 72, fill: 'none', stroke: accent, 'stroke-width': '1.3' }));
      for (let i = 0; i < 5; i += 1) {
        const p = 72 + i * 20;
        svg.appendChild(svgEl('line', { x1: 118, y1: p, x2: 144, y2: p, stroke: accent, 'stroke-width': '1.5' }));
        svg.appendChild(svgEl('line', { x1: 256, y1: p, x2: 282, y2: p, stroke: accent, 'stroke-width': '1.5' }));
      }
      svg.appendChild(svgEl('polyline', { points: '174,114 188,114 195,94 205,132 213,114 226,114', fill: 'none', stroke: emerald, 'stroke-width': '2' }));
    } else if (type === 'template') {
      // Responsive Website & Mobile App Template Wireframe Schematic
      svg.appendChild(svgEl('rect', { x: 40, y: 36, width: 230, height: 152, rx: 4, fill: 'rgba(56,236,255,0.06)', stroke: accent, 'stroke-width': '1.4' }));
      svg.appendChild(svgEl('line', { x1: 40, y1: 58, x2: 270, y2: 58, stroke: accent, 'stroke-opacity': '0.5' }));
      svg.appendChild(svgEl('circle', { cx: 52, cy: 47, r: 2.5, fill: amber }));
      svg.appendChild(svgEl('circle', { cx: 62, cy: 47, r: 2.5, fill: emerald }));
      svg.appendChild(svgEl('circle', { cx: 72, cy: 47, r: 2.5, fill: accent }));
      svg.appendChild(svgEl('rect', { x: 54, y: 70, width: 202, height: 42, fill: 'rgba(46,242,164,0.08)', stroke: emerald, 'stroke-opacity': '0.7' }));
      svg.appendChild(svgEl('rect', { x: 54, y: 122, width: 62, height: 52, fill: 'none', stroke: accent, 'stroke-opacity': '0.55' }));
      svg.appendChild(svgEl('rect', { x: 124, y: 122, width: 62, height: 52, fill: 'none', stroke: accent, 'stroke-opacity': '0.55' }));
      svg.appendChild(svgEl('rect', { x: 194, y: 122, width: 62, height: 52, fill: 'none', stroke: amber, 'stroke-opacity': '0.65' }));
      // Companion Mobile App Template Frame
      svg.appendChild(svgEl('rect', { x: 286, y: 58, width: 74, height: 130, rx: 8, fill: 'rgba(255,182,72,0.06)', stroke: amber, 'stroke-width': '1.4' }));
      svg.appendChild(svgEl('rect', { x: 296, y: 74, width: 54, height: 34, fill: 'rgba(56,236,255,0.1)', stroke: accent, 'stroke-opacity': '0.65' }));
      svg.appendChild(svgEl('rect', { x: 296, y: 116, width: 54, height: 24, fill: 'none', stroke: emerald, 'stroke-opacity': '0.6' }));
      svg.appendChild(svgEl('rect', { x: 296, y: 148, width: 54, height: 24, fill: 'none', stroke: accent, 'stroke-opacity': '0.5' }));
    } else if (type === 'pipeline') {
      [68, 168, 268].forEach((bx, idx) => {
        svg.appendChild(svgEl('rect', {
          x: bx, y: 84, width: 64, height: 56,
          fill: 'rgba(46,242,164,0.06)',
          stroke: idx === 1 ? accent : emerald,
          'stroke-width': '1.5'
        }));
      });
      svg.appendChild(svgEl('line', { x1: 132, y1: 112, x2: 168, y2: 112, stroke: amber, 'stroke-width': '2' }));
      svg.appendChild(svgEl('line', { x1: 232, y1: 112, x2: 268, y2: 112, stroke: amber, 'stroke-width': '2' }));
    } else {
      svg.appendChild(svgEl('polygon', { points: '200,34 274,72 274,152 200,190 126,152 126,72', fill: 'rgba(56,236,255,0.07)', stroke: accent, 'stroke-width': '1.8' }));
      svg.appendChild(svgEl('polygon', { points: '200,58 250,84 250,140 200,166 150,140 150,84', fill: 'none', stroke: emerald, 'stroke-width': '1.3', 'stroke-dasharray': '6 3' }));
      svg.appendChild(svgEl('circle', { cx: 200, cy: 112, r: 16, fill: 'none', stroke: amber, 'stroke-width': '2' }));
    }

    return svg;
  }

  function renderMediaPreviewNode(mediaItem, title, interactiveControls) {
    if (!mediaItem || !mediaItem.url) return null;
    const safeUrl = SEC.sanitizeUrl(mediaItem.url);
    if (safeUrl === '#') return null;

    if (mediaItem.kind === 'video') {
      const videoAttrs = {
        src: safeUrl,
        className: 'holo-media-video',
        preload: 'metadata',
        playsinline: true
      };
      if (interactiveControls) {
        videoAttrs.controls = true;
      } else {
        videoAttrs.muted = true;
        videoAttrs.loop = true;
      }
      return SEC.el('video', videoAttrs);
    }

    return SEC.el('img', {
      src: safeUrl,
      alt: `${title} media preview`,
      className: 'holo-media-img',
      loading: 'lazy'
    });
  }

  function getPublishedNiches() {
    const cms = global.FS_CMS_PUBLISHED;
    if (cms && Array.isArray(cms.niches)) {
      return cms.niches.filter((n) => n.publishState !== 'draft' && n.visibility !== 'hidden');
    }
    return (global.FS_PROJECTS || []).filter((n) => n.publishState !== 'draft' && n.visibility !== 'hidden');
  }

  function ensureInspectorModal() {
    let overlay = document.getElementById('hud-inspector-modal');
    if (overlay) return overlay;

    const body = SEC.el('div', { id: 'hud-inspector-body', className: 'hud-window__body' });
    const win = SEC.el('div', {
      className: 'hud-window',
      role: 'dialog',
      'aria-modal': 'true',
      'aria-labelledby': 'inspector-win-title'
    }, [
      SEC.el('div', { className: 'hud-window__titlebar' }, [
        SEC.el('div', { className: 'hud-window__titlegroup' }, [
          SEC.el('span', { className: 'hud-diode hud-diode--cyan' }),
          SEC.el('span', { id: 'inspector-win-title', text: 'CRAFT INSPECTOR // BLUEPRINT TELEMETRY' })
        ]),
        SEC.el('button', {
          type: 'button',
          className: 'hud-window__close',
          text: 'CLOSE [ESC]',
          onClick: () => global.FS_HUD.closeOverlay(overlay)
        })
      ]),
      body
    ]);

    overlay = SEC.el('div', { id: 'hud-inspector-modal', className: 'hud-overlay' }, [win]);
    overlay.addEventListener('click', (e) => {
      if (e.target === overlay) global.FS_HUD.closeOverlay(overlay);
    });
    document.body.appendChild(overlay);
    return overlay;
  }

  function openProjectInspector(project) {
    const overlay = ensureInspectorModal();
    const titleEl = document.getElementById('inspector-win-title');
    const body = document.getElementById('hud-inspector-body');
    if (!body) return;

    if (titleEl) titleEl.textContent = `${project.code} // ${project.title.toUpperCase()}`;
    body.textContent = '';

    const mediaList = Array.isArray(project.media) ? project.media : [];
    const stageWrap = SEC.el('div', { className: 'inspector-blueprint' });

    function showMediaAt(index) {
      stageWrap.textContent = '';
      if (index === -1 || !mediaList[index]) {
        stageWrap.appendChild(buildBlueprintSvg(project.blueprintType, project.code));
      } else {
        const node = renderMediaPreviewNode(mediaList[index], project.title, true);
        stageWrap.appendChild(node || buildBlueprintSvg(project.blueprintType, project.code));
      }
    }

    showMediaAt(mediaList.length > 0 ? 0 : -1);

    const mediaStrip = SEC.el('div', { className: 'inspector-media-strip' });
    if (mediaList.length > 0) {
      mediaList.forEach((m, idx) => {
        const btn = SEC.el('button', {
          type: 'button',
          className: `inspector-media-thumb${idx === 0 ? ' is-active' : ''}`,
          text: `${m.kind === 'video' ? 'VIDEO' : 'IMG'} 0${idx + 1}`,
          onClick: () => {
            mediaStrip.querySelectorAll('.inspector-media-thumb').forEach((b) => b.classList.remove('is-active'));
            btn.classList.add('is-active');
            showMediaAt(idx);
          }
        });
        mediaStrip.appendChild(btn);
      });
      const bpBtn = SEC.el('button', {
        type: 'button',
        className: 'inspector-media-thumb',
        text: 'CAD SCHEMATIC',
        onClick: () => {
          mediaStrip.querySelectorAll('.inspector-media-thumb').forEach((b) => b.classList.remove('is-active'));
          bpBtn.classList.add('is-active');
          showMediaAt(-1);
        }
      });
      mediaStrip.appendChild(bpBtn);
    }

    const metrics = project.metrics || { speed: '98%', security: '100%', stability: '98%' };
    const metricEntries = [
      ['Performance Index', metrics.speed || '98%'],
      ['Security Posture', metrics.security || '100%'],
      ['Build Stability', metrics.stability || '98%']
    ];

    const metricsBox = SEC.el('div', { className: 'inspector-metrics' }, metricEntries.map(([label, pct]) => {
      const fill = SEC.el('div', { className: 'hud-meter__fill' });
      fill.style.width = pct;
      return SEC.el('div', { className: 'inspector-metric-row' }, [
        SEC.el('div', { className: 'inspector-metric-head' }, [
          SEC.el('span', { text: label }),
          SEC.el('span', { text: pct })
        ]),
        SEC.el('div', { className: 'hud-meter' }, [fill])
      ]);
    }));

    const leftCol = SEC.el('div', {}, [
      stageWrap,
      mediaList.length > 0 ? mediaStrip : null,
      metricsBox,
      SEC.el('div', { className: 'holo-card__tags mt-md' }, (project.stack || []).map((tech) =>
        SEC.el('span', { className: 'hud-tag hud-tag--accent', text: tech })
      ))
    ]);

    const highlightsList = SEC.el('ul', { className: 'inspector-list' }, (project.highlights || []).map((h) =>
      SEC.el('li', { text: h })
    ));

    const links = project.links || {};
    const actions = SEC.el('div', { className: 'holo-card__actions' }, [
      links.store ? SEC.el('a', {
        href: links.store,
        className: 'hud-btn hud-btn--primary hud-btn--sm',
        text: 'Access Store / Release'
      }) : null,
      links.repo ? SEC.el('a', {
        href: links.repo,
        className: 'hud-btn hud-btn--sm',
        text: 'GitHub Channel'
      }) : null,
      links.demo ? SEC.el('a', {
        href: links.demo,
        className: 'hud-btn hud-btn--ghost hud-btn--sm',
        text: 'Explore Module'
      }) : null
    ]);

    const rightCol = SEC.el('div', {}, [
      SEC.el('div', { className: 'holo-card__meta' }, [
        SEC.el('span', { text: `${project.categoryLabel || project.category} // ${project.platform || 'Cross-Platform'}` }),
        SEC.el('span', { className: 'hud-tag hud-tag--emerald', text: project.status || 'PUBLISHED' })
      ]),
      SEC.el('h2', { text: project.title }),
      SEC.el('p', { className: 'holo-card__subtitle', text: project.subtitle || '' }),
      SEC.el('p', { text: project.summary || '' }),
      project.architecture ? SEC.el('h3', { text: 'System Architecture' }) : null,
      project.architecture ? SEC.el('p', { text: project.architecture }) : null,
      (project.highlights && project.highlights.length) ? SEC.el('h3', { text: 'Key Engineering Capabilities' }) : null,
      (project.highlights && project.highlights.length) ? highlightsList : null,
      actions
    ]);

    body.appendChild(SEC.el('div', { className: 'inspector-grid' }, [leftCol, rightCol]));
    global.FS_HUD.openOverlay(overlay);
  }

  function createProjectCard(project) {
    const statusClass =
      project.accent === 'emerald'
        ? 'hud-tag hud-tag--emerald'
        : project.accent === 'amber'
        ? 'hud-tag hud-tag--amber'
        : 'hud-tag hud-tag--accent';

    const mediaList = Array.isArray(project.media) ? project.media : [];
    const primaryVisual = mediaList.length > 0
      ? (renderMediaPreviewNode(mediaList[0], project.title, false) || buildBlueprintSvg(project.blueprintType, project.code))
      : buildBlueprintSvg(project.blueprintType, project.code);

    return SEC.el('article', { className: 'holo-card' }, [
      SEC.el('div', { className: 'holo-card__visual' }, [
        SEC.el('span', { className: 'holo-card__code', text: project.code || 'CRAFT' }),
        SEC.el('span', { className: `holo-card__status ${statusClass}`, text: project.status || 'RELEASE' }),
        primaryVisual
      ]),
      SEC.el('div', { className: 'holo-card__body' }, [
        SEC.el('div', { className: 'holo-card__meta' }, [
          SEC.el('span', { text: project.categoryLabel || project.category }),
          SEC.el('span', { text: project.platform || 'Software' })
        ]),
        SEC.el('h3', { className: 'holo-card__title', text: project.title }),
        SEC.el('p', { className: 'holo-card__subtitle', text: project.subtitle || '' }),
        SEC.el('p', { className: 'holo-card__summary', text: project.summary || '' }),
        SEC.el('div', { className: 'holo-card__tags' }, (project.stack || []).slice(0, 4).map((t) =>
          SEC.el('span', { className: 'hud-tag', text: t })
        )),
        SEC.el('div', { className: 'holo-card__actions' }, [
          SEC.el('button', {
            type: 'button',
            className: 'hud-btn hud-btn--primary hud-btn--sm',
            text: 'Inspect Blueprint',
            onClick: () => openProjectInspector(project)
          }),
          SEC.el('a', {
            href: (project.links && project.links.store) || 'store.html',
            className: 'hud-btn hud-btn--ghost hud-btn--sm',
            text: 'Store / Build'
          })
        ])
      ])
    ]);
  }

  function bootGallery() {
    const projects = getPublishedNiches();

    // Update Hero published count dynamically if present
    const countStat = document.getElementById('hero-crafts-stat');
    if (countStat) {
      countStat.textContent = `${String(projects.length).padStart(2, '0')}+ CRAFTS`;
    }

    const featuredMount = document.getElementById('featured-crafts-grid');
    if (featuredMount) {
      featuredMount.textContent = '';
      const featuredList = projects.filter((p) => p.featured);
      (featuredList.length ? featuredList : projects.slice(0, 4)).forEach((proj) => {
        featuredMount.appendChild(createProjectCard(proj));
      });
      if (global.FS_HOLO) global.FS_HOLO.attachHoloCardPhysics(featuredMount);
      if (global.FS_KINETIC) global.FS_KINETIC.observe(featuredMount);
    }

    const galleryMount = document.getElementById('gallery-projects-grid');
    if (!galleryMount) return;

    const filterBtns = Array.from(document.querySelectorAll('[data-gallery-filter]'));
    const searchInput = document.getElementById('gallery-search-input');
    const countLabel = document.getElementById('gallery-count-readout');

    const urlParams = new URLSearchParams(global.location.search || '');
    const initialFilter = (urlParams.get('category') || '').trim().toLowerCase();
    let activeCategory = filterBtns.some((b) => b.dataset.galleryFilter === initialFilter) ? initialFilter : 'all';
    if (activeCategory !== 'all') {
      filterBtns.forEach((b) => b.classList.toggle('is-active', b.dataset.galleryFilter === activeCategory));
    }
    let queryText = '';

    function renderList() {
      const q = queryText.toLowerCase();
      const filtered = projects.filter((p) => {
        const matchCat = activeCategory === 'all'
          || p.category === activeCategory
          || (activeCategory === 'softwares' && (p.category === 'desktop' || p.category === 'softwares'));
        const haystack = `${p.title} ${p.subtitle || ''} ${p.summary || ''} ${p.platform || ''} ${(p.stack || []).join(' ')}`.toLowerCase();
        const matchQuery = !q || haystack.includes(q);
        return matchCat && matchQuery;
      });

      galleryMount.textContent = '';
      if (countLabel) {
        countLabel.textContent = `DISPLAYING ${filtered.length} OF ${projects.length} PUBLISHED CRAFTS`;
      }

      if (filtered.length === 0) {
        const isTemplatesEmpty = activeCategory === 'templates' && !q;
        galleryMount.appendChild(
          SEC.el('div', { className: 'hud-panel' }, [
            SEC.el('h3', { text: isTemplatesEmpty ? 'WEBSITE THEME & TEMPLATES // READY FOR PUBLICATION' : 'NO MATCHING CRAFTS DETECTED' }),
            SEC.el('p', {
              text: isTemplatesEmpty
                ? 'Ready-made website & application themes and templates published manually from your Secured Admin CMS will display here automatically.'
                : 'Adjust your sector filter or clear the search query to restore all published builds.'
            })
          ])
        );
        return;
      }

      filtered.forEach((proj) => galleryMount.appendChild(createProjectCard(proj)));
      if (global.FS_HOLO) global.FS_HOLO.attachHoloCardPhysics(galleryMount);
      if (global.FS_KINETIC) global.FS_KINETIC.observe(galleryMount);
    }

    filterBtns.forEach((btn) => {
      btn.addEventListener('click', () => {
        activeCategory = btn.dataset.galleryFilter || 'all';
        filterBtns.forEach((b) => b.classList.toggle('is-active', b === btn));
        renderList();
      });
    });

    if (searchInput) {
      searchInput.addEventListener('input', () => {
        queryText = SEC.sanitizeText(searchInput.value, 60);
        renderList();
      });
    }

    renderList();
  }

  document.addEventListener('DOMContentLoaded', bootGallery);
})(window);
