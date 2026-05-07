/**
 * spa.js — Routeur SPA pour Gestion Scolaire
 * ─────────────────────────────────────────────────────────────────────────────
 */

(function () {
    'use strict';

    /* ── Références DOM fixes du shell ── */
    const spaContent    = document.getElementById('spa-content');
    const spaModals     = document.getElementById('spa-modals');
    const dynTitle      = document.getElementById('dynPageTitle');
    const dynBreadcrumb = document.getElementById('dynBreadcrumb');
    const spinner       = document.getElementById('spinnerOverlay');

    /* ── Configuration ── */
    const BASE_PATH = '/pages/';
    
    /* ── Cache avec TTL (5 minutes) ── */
    const PAGE_CACHE_TTL = 5 * 60 * 1000;
    const pageCache = {};

    /* ── Guard navigation concurrente ── */
    let navigating = false;
    
    /* ── Stocker le chemin de la page courante ── */
    let currentPagePath = '';

    /* ══════════════════════════════════════════════════════
       1.  NAVIGATION PRINCIPALE
    ══════════════════════════════════════════════════════ */

    async function navigateTo(href, push = true) {
        if (!href) return;
        if (navigating) return;
        navigating = true;
        showSpinner();

        try {
            // Stocker le chemin de la page pour les ressources
            currentPagePath = href.substring(0, href.lastIndexOf('/') + 1);
            
            // Construire l'URL complète
            let url = href;
            if (!url.startsWith('/') && !url.startsWith('http')) {
                url = BASE_PATH + href;
            }
            if (!url.includes('.aspx') && !url.includes('.ashx') && !url.includes('?')) {
                url = url + '.aspx';
            }
            
            console.log('[SPA] Navigation vers:', url);
            console.log('[SPA] Chemin de la page:', currentPagePath);
            
            const html = await fetchPage(url);
            if (!html) return;

            const doc = new DOMParser().parseFromString(html, 'text/html');
            const pageName = slugFromHref(href);
            
            // Passer le chemin de la page à swapPageResources
            await swapPageResources(doc, pageName, currentPagePath);

            const fragment = doc.getElementById('spa-fragment');
            if (fragment) {
                spaContent.innerHTML = fragment.innerHTML;
            } else {
                spaContent.innerHTML = '<div class="alert alert-danger">Erreur: Contenu non trouvé</div>';
            }

            const modalsFrag = doc.getElementById('spa-modals-frag');
            if (spaModals && modalsFrag) {
                spaModals.innerHTML = modalsFrag.innerHTML;
            } else if (spaModals) {
                spaModals.innerHTML = '';
            }

            executeInlineScripts(spaContent);
            if (spaModals) executeInlineScripts(spaModals);

            const meta = getPageMeta(doc);
            updateChrome(meta.title, meta.breadcrumb);
            setActiveLink(href);

            if (push) {
                history.pushState({ href }, meta.title, '?page=' + encodeURIComponent(href));
            }

        } catch (err) {
            console.error('[SPA] Erreur de navigation :', err);
            if (spaContent) {
                spaContent.innerHTML = `
                    <div style="padding:2rem;text-align:center;color:#dc3545;">
                        <i class="fas fa-exclamation-triangle fa-2x"></i>
                        <p style="margin-top:1rem;">Impossible de charger la page.<br>
                        <small>${escHtml(err.message)}</small></p>
                        <button type="button" onclick="window.spaNavigate('${escHtml(href)}')"
                            style="margin-top:1rem;padding:8px 20px;background:#007bff;color:#fff;border:none;border-radius:6px;cursor:pointer;">
                            <i class="fas fa-redo"></i> Réessayer
                        </button>
                    </div>`;
            }
        } finally {
            hideSpinner();
            navigating = false;
        }
    }

    /* ══════════════════════════════════════════════════════
       2.  FETCH AVEC CACHE TTL
    ══════════════════════════════════════════════════════ */

    async function fetchPage(href) {
        const now = Date.now();
        const cached = pageCache[href];

        if (cached && (now - cached.ts) < PAGE_CACHE_TTL) {
            return cached.html;
        }

        const res = await fetch(href, {
            headers: { 'X-SPA-Request': '1' },
            credentials: 'same-origin',
            cache: 'no-store'
        });

        if (res.redirected && res.url.toLowerCase().includes('login')) {
            window.location.href = res.url;
            return null;
        }

        if (!res.ok) throw new Error(`HTTP ${res.status} — ${href}`);

        const text = await res.text();
        pageCache[href] = { html: text, ts: now };
        return text;
    }

    function invalidateCache(href) {
        if (href) {
            delete pageCache[href];
        } else {
            Object.keys(pageCache).forEach(k => delete pageCache[k]);
        }
    }

    /* ══════════════════════════════════════════════════════
       3.  GESTION DES RESSOURCES CSS / JS
    ══════════════════════════════════════════════════════ */

    async function swapPageResources(doc, pageName, pagePath) {
        // Supprimer les anciennes ressources
        document.querySelectorAll('[data-spa-page]').forEach(el => el.remove());

        // Ajouter les nouvelles CSS
        doc.querySelectorAll('link[rel="stylesheet"][data-spa-page]').forEach(link => {
            const el = document.createElement('link');
            el.rel = 'stylesheet';
            let href = link.getAttribute('href');
            
            // Résoudre le chemin CSS relativement au chemin de la page
            if (href && !href.startsWith('/') && !href.startsWith('http')) {
                href = BASE_PATH + pagePath + href;
            } else if (href && href.startsWith('../../')) {
                // Garder tel quel
            }
            
            el.href = href;
            el.setAttribute('data-spa-page', pageName);
            document.head.appendChild(el);
            console.log('[SPA] CSS chargé:', href);
        });

        // Ajouter les scripts séquentiellement
        const scripts = Array.from(doc.querySelectorAll('script[data-spa-page]'));
        for (const s of scripts) {
            const src = s.getAttribute('src');
            let scriptSrc = src;
            
            if (src && !src.startsWith('/') && !src.startsWith('http')) {
                // Construire le chemin complet
                scriptSrc = BASE_PATH + pagePath + src;
            } else if (src && src.startsWith('../../')) {
                // Garder tel quel
            }
            
            console.log('[SPA] Chargement script:', scriptSrc);
            await loadScript(scriptSrc || null, src ? null : s.textContent, pageName);
        }
    }

    function resolveHref(raw) {
        if (!raw) return '';
        if (raw.startsWith('/') || raw.startsWith('./') || raw.startsWith('../') || !raw.includes('://')) {
            return raw;
        }
        try {
            const u = new URL(raw);
            return u.pathname + u.search;
        } catch {
            return raw;
        }
    }

    function loadScript(src, inline, pageName) {
        return new Promise((resolve) => {
            const el = document.createElement('script');
            el.setAttribute('data-spa-page', pageName);
            if (src) {
                el.src = src;
                el.onload = () => {
                    console.log('[SPA] Script chargé:', src);
                    resolve();
                };
                el.onerror = () => {
                    console.warn('[SPA] Script non chargé :', src);
                    resolve();
                };
            } else {
                el.textContent = inline || '';
                resolve();
            }
            document.body.appendChild(el);
        });
    }

    function executeInlineScripts(container) {
        if (!container) return;
        container.querySelectorAll('script').forEach(oldScript => {
            // Ne pas réexécuter les scripts avec data-spa-page (déjà chargés)
            if (oldScript.hasAttribute('data-spa-page')) return;
            
            const newScript = document.createElement('script');
            Array.from(oldScript.attributes).forEach(attr => {
                newScript.setAttribute(attr.name, attr.value);
            });
            newScript.textContent = oldScript.textContent;
            oldScript.replaceWith(newScript);
        });
    }

    /* ══════════════════════════════════════════════════════
       4.  META INFORMATIONS DE LA PAGE
    ══════════════════════════════════════════════════════ */

    function getPageMeta(doc) {
        const titleMeta = doc.querySelector('meta[name="spa-title"]');
        const breadcrumbMeta = doc.querySelector('meta[name="spa-breadcrumb"]');
        const docTitle = doc.querySelector('title');
        return {
            title: titleMeta?.content || docTitle?.textContent?.split('—')[0]?.trim() || 'Gestion Scolaire',
            breadcrumb: breadcrumbMeta?.content || titleMeta?.content || 'Page'
        };
    }

    function updateChrome(title, breadcrumb) {
        if (dynTitle) dynTitle.textContent = title;
        if (dynBreadcrumb) dynBreadcrumb.textContent = breadcrumb;
        document.title = title + ' — Gestion Scolaire';
    }

    /* ══════════════════════════════════════════════════════
       5.  LIEN ACTIF DANS LE SIDEBAR
    ══════════════════════════════════════════════════════ */

    function setActiveLink(href) {
        const normalized = decodeURIComponent(href).toLowerCase();
        document.querySelectorAll('[data-spa-href]').forEach(a => {
            const aHref = decodeURIComponent(a.dataset.spaHref || '').toLowerCase();
            a.classList.toggle('active', aHref === normalized);
        });
    }

    /* ══════════════════════════════════════════════════════
       6.  UTILITAIRES
    ══════════════════════════════════════════════════════ */

    function slugFromHref(href) {
        return href.replace(/[^a-z0-9]/gi, '_').toLowerCase();
    }

    function showSpinner() {
        if (spinner) { 
            spinner.style.display = 'flex'; 
            spinner.style.visibility = 'visible'; 
            spinner.style.opacity = '1'; 
        }
    }
    
    function hideSpinner() {
        if (spinner) { 
            spinner.style.display = 'none'; 
            spinner.style.visibility = 'hidden'; 
            spinner.style.opacity = '0'; 
        }
    }

    function escHtml(str) {
        if (!str) return '';
        return String(str).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;');
    }

    /* ══════════════════════════════════════════════════════
       7.  INTERCEPTION DES CLICS SIDEBAR
    ══════════════════════════════════════════════════════ */

    document.addEventListener('click', function (e) {
        const link = e.target.closest('[data-spa-href]');
        if (!link) return;
        e.preventDefault();
        e.stopPropagation();
        const href = link.dataset.spaHref;
        if (href) navigateTo(href);
    });

    /* ══════════════════════════════════════════════════════
       8.  BOUTON PRÉCÉDENT / SUIVANT
    ══════════════════════════════════════════════════════ */

    window.addEventListener('popstate', function (e) {
        if (e.state && e.state.href) {
            navigateTo(e.state.href, false);
        }
    });

    /* ══════════════════════════════════════════════════════
       9.  CHARGEMENT INITIAL
    ══════════════════════════════════════════════════════ */

    function getInitialPage() {
        const params = new URLSearchParams(window.location.search);
        const fromUrl = params.get('page');
        if (fromUrl) return fromUrl;
        const bodyDefault = document.body.dataset.spaDefault;
        if (bodyDefault) return bodyDefault;
        return 'accueil/dashboards/index.aspx';
    }

    /* ── API publique ── */
    window.spaNavigate = navigateTo;
    window.spaInvalidate = invalidateCache;

    /* Démarrage */
    navigateTo(getInitialPage(), false);

})();