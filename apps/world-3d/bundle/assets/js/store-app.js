/* ============================================================================
 * FuturisticSoftwares — Storefronts Hub & Software Catalog Renderer
 * Safe outbound storefront routing with zero payment or credential exposure.
 * ============================================================================ */

(function initStoreApp(global) {
  'use strict';

  const SEC = global.FS_SECURITY;

  function bootStore() {
    const cmsStore = global.FS_CMS_PUBLISHED && global.FS_CMS_PUBLISHED.storeCatalog;
    const baseStore = global.FS_STORE || { storefronts: [], products: [] };
    const storefronts = cmsStore && Array.isArray(cmsStore.storefronts) ? cmsStore.storefronts : (baseStore.storefronts || []);
    const products = cmsStore && Array.isArray(cmsStore.products) ? cmsStore.products : (baseStore.products || []);
    const storeData = { storefronts, products };

    const channelsMount = document.getElementById('storefronts-grid');
    if (channelsMount) {
      channelsMount.textContent = '';
      storeData.storefronts.forEach((sf) => {
        const card = SEC.el('article', { id: sf.id, className: 'hud-panel storefront-card' }, [
          SEC.el('div', {}, [
            SEC.el('div', { className: 'storefront-card__header' }, [
              SEC.el('span', { className: 'hud-tag hud-tag--accent', text: sf.badge }),
              SEC.el('span', { className: 'hud-tag hud-tag--emerald', text: sf.status })
            ]),
            SEC.el('h3', { text: sf.name, className: 'mt-sm' }),
            SEC.el('p', { className: 'holo-card__subtitle', text: sf.subtitle }),
            SEC.el('p', { text: sf.description, className: 'mt-sm' })
          ]),
          SEC.el('div', { className: 'holo-card__actions' }, [
            SEC.el('a', {
              href: sf.url,
              className: 'hud-btn hud-btn--primary hud-btn--sm',
              text: `${sf.ctaLabel} ↗`
            })
          ])
        ]);
        channelsMount.appendChild(card);
      });
    }

    const productsMount = document.getElementById('store-products-grid');
    if (!productsMount) return;

    const filterBtns = Array.from(document.querySelectorAll('[data-store-filter]'));
    let activeCat = 'all';

    function renderProducts() {
      const items = storeData.products.filter((p) => activeCat === 'all' || p.category === activeCat);
      productsMount.textContent = '';

      items.forEach((prod) => {
        const cardChildren = [
          SEC.el('div', { className: 'hud-panel__bar' }, [
            SEC.el('span', { text: `${prod.sku} // ${prod.categoryLabel}` }),
            SEC.el('span', { className: 'store-product-card__price', text: prod.priceLabel })
          ])
        ];
        if (prod.image) {
          const safeImg = SEC.sanitizeUrl(prod.image);
          if (safeImg !== '#') {
            cardChildren.push(
              SEC.el('div', { className: 'holo-card__preview mt-sm' }, [
                SEC.el('img', { src: safeImg, alt: `${prod.name} preview`, className: 'holo-media-img', loading: 'lazy' })
              ])
            );
          }
        }
        cardChildren.push(
          SEC.el('h3', { text: prod.name }),
          SEC.el('p', { className: 'holo-card__subtitle', text: `${prod.tier} • ${prod.delivery}` }),
          SEC.el('p', { text: prod.summary }),
          SEC.el('ul', { className: 'store-feature-list' }, (prod.features || []).map((f) => SEC.el('li', { text: f }))),
          SEC.el('div', { className: 'holo-card__actions' }, [
            SEC.el('a', {
              href: prod.storeUrl,
              className: 'hud-btn hud-btn--primary hud-btn--sm',
              text: prod.isInternal ? prod.storeName : `Acquire via ${prod.storeName} ↗`
            })
          ])
        );
        productsMount.appendChild(SEC.el('article', { id: prod.id, className: 'hud-panel store-product-card' }, cardChildren));
      });
    }

    filterBtns.forEach((btn) => {
      btn.addEventListener('click', () => {
        activeCat = btn.dataset.storeFilter || 'all';
        filterBtns.forEach((b) => b.classList.toggle('is-active', b === btn));
        if (global.FS_HUD) global.FS_HUD.playHudBeep(720, 0.05);
        renderProducts();
      });
    });

    renderProducts();
  }

  document.addEventListener('DOMContentLoaded', bootStore);
})(window);
