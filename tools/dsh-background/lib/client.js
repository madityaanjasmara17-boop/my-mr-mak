// Mr. Mak background plugin for DeepSeek Harness, browser half.
//
// Adds a "Latar" row to the dsh sidebar. Its page shows every background as a
// live miniature of the dsh window, so you see the result before choosing.
// Presets are drawn in CSS/SVG (no downloads); your own image is kept in this
// browser's IndexedDB, the other choices in localStorage.
//
// The background sits in a fixed layer under #root. dsh paints its window with
// the --dsw-alias-bg-base and --dsw-specific-sidebar-fill tokens; while a
// background is on, those two tokens become see-through versions of their own
// current values (read again whenever the light/dark theme changes), so menus,
// dialogs, the composer and cards keep their solid surfaces.
window.__ModuleLoader__.load({
  id: 'mrmak-dsh-background',
  factory: (require) => {
    const React = require('react');
    const h = React.createElement;
    const { useEffect, useRef, useState, useSyncExternalStore } = React;

    const PANEL_ID = 'mrmak-background';
    const STORE_KEY = 'mrmak.background.v1';
    const DB_NAME = 'mrmak-background';

    // ── presets ─────────────────────────────────────────────────────────────
    const svg = (markup) => `url("data:image/svg+xml,${encodeURIComponent(markup)}")`;

    function seeded(seed) {
      let value = seed;
      return () => ((value = (value * 16807) % 2147483647) - 1) / 2147483646;
    }

    function bokeh() {
      const random = seeded(1307);
      const colors = ['255,179,71', '255,90,78', '90,209,255', '255,236,200', '255,140,60'];
      const dots = [];
      for (let index = 0; index < 34; index++) {
        const x = Math.round(random() * 100), y = Math.round(28 + random() * 64);
        const size = Math.round(18 + random() * 70), alpha = (0.12 + random() * 0.32).toFixed(2);
        const color = colors[Math.floor(random() * colors.length)];
        dots.push(`radial-gradient(circle at ${x}% ${y}%, rgba(${color},${alpha}) 0, rgba(${color},0) ${size}px)`);
      }
      return [
        'repeating-linear-gradient(102deg, rgba(255,255,255,.035) 0 1px, transparent 1px 11px)',
        ...dots,
        'radial-gradient(ellipse 120% 60% at 50% 100%, rgba(255,120,60,.18), transparent 70%)',
        'linear-gradient(180deg, #06070b 0%, #0d1019 60%, #161320 100%)',
      ].join(', ');
    }

    const kawung = svg(`<svg xmlns='http://www.w3.org/2000/svg' width='72' height='72' viewBox='0 0 72 72'><g fill='none' stroke='#d8b46a' stroke-width='1.1' stroke-opacity='.26'><ellipse cx='36' cy='15' rx='8.5' ry='14'/><ellipse cx='36' cy='57' rx='8.5' ry='14'/><ellipse cx='15' cy='36' rx='14' ry='8.5'/><ellipse cx='57' cy='36' rx='14' ry='8.5'/><circle cx='36' cy='36' r='2.6'/><circle cx='0' cy='0' r='2.6'/><circle cx='72' cy='0' r='2.6'/><circle cx='0' cy='72' r='2.6'/><circle cx='72' cy='72' r='2.6'/></g><g fill='#d8b46a' fill-opacity='.08'><ellipse cx='36' cy='15' rx='3' ry='7'/><ellipse cx='36' cy='57' rx='3' ry='7'/><ellipse cx='15' cy='36' rx='7' ry='3'/><ellipse cx='57' cy='36' rx='7' ry='3'/></g></svg>`);

    const bromo = svg(`<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 1600 900' preserveAspectRatio='xMidYMid slice'><defs><linearGradient id='s' x1='0' y1='0' x2='0' y2='1'><stop offset='0' stop-color='#0c1f3d'/><stop offset='.45' stop-color='#33405e'/><stop offset='.68' stop-color='#c5603f'/><stop offset='.8' stop-color='#f3a65a'/></linearGradient><radialGradient id='g' cx='.66' cy='.7' r='.35'><stop offset='0' stop-color='#ffd9a0' stop-opacity='.75'/><stop offset='1' stop-color='#ffd9a0' stop-opacity='0'/></radialGradient></defs><rect width='1600' height='900' fill='url(#s)'/><rect width='1600' height='900' fill='url(#g)'/><circle cx='1060' cy='628' r='70' fill='#ffe2b0' fill-opacity='.92'/><path d='M0 660 L180 590 L360 628 L560 520 L760 600 L960 548 L1180 612 L1380 560 L1600 618 V900 H0Z' fill='#6b3f45'/><path d='M0 720 L240 650 L470 700 L700 610 L790 600 L1010 690 L1250 640 L1600 700 V900 H0Z' fill='#3a2836'/><path d='M640 724 Q700 560 742 552 L812 552 Q850 560 920 724Z' fill='#2a1d2a'/><path d='M760 552 q-16 -40 8 -70 q22 -30 6 -64' fill='none' stroke='#efe2d0' stroke-opacity='.28' stroke-width='14' stroke-linecap='round'/><path d='M0 790 L300 742 L620 780 L900 736 L1220 786 L1600 744 V900 H0Z' fill='#17111b'/></svg>`);

    const caustics = svg(`<svg xmlns='http://www.w3.org/2000/svg' width='640' height='640'><filter id='c'><feTurbulence type='fractalNoise' baseFrequency='.011 .028' numOctaves='3' seed='7'/><feColorMatrix values='0 0 0 0 .55  0 0 0 0 .95  0 0 0 0 1  0 0 0 2.6 -1.35'/></filter><rect width='100%' height='100%' filter='url(#c)' opacity='.55'/></svg>`);

    const washiFibers = svg(`<svg xmlns='http://www.w3.org/2000/svg' width='420' height='420'><filter id='f'><feTurbulence type='fractalNoise' baseFrequency='.9 .045' numOctaves='2' seed='3'/><feColorMatrix values='0 0 0 0 .45  0 0 0 0 .36  0 0 0 0 .25  0 0 0 .55 -.18'/></filter><rect width='100%' height='100%' filter='url(#f)'/></svg>`);

    const PRESETS = [
      { id: 'aurora', name: 'Aurora Selatan', mood: 'Pita cahaya hijau di langit kutub', tone: 'dark',
        art: 'radial-gradient(ellipse 60% 22% at 30% 22%, rgba(110,255,200,.70), transparent 70%), radial-gradient(ellipse 18% 55% at 18% 30%, rgba(52,211,153,.55), transparent 70%), radial-gradient(ellipse 22% 60% at 52% 26%, rgba(45,212,191,.55), transparent 70%), radial-gradient(ellipse 50% 20% at 70% 14%, rgba(250,204,21,.32), transparent 70%), radial-gradient(ellipse 16% 50% at 82% 30%, rgba(244,114,182,.28), transparent 70%), radial-gradient(ellipse 100% 45% at 50% 108%, rgba(13,148,136,.45), transparent 70%), linear-gradient(180deg, #021019 0%, #052230 55%, #08161a 100%)' },
      { id: 'bromo', name: 'Fajar Bromo', mood: 'Matahari terbit di balik kaldera', tone: 'dark', art: `${bromo} center / cover no-repeat, #1c1420` },
      { id: 'kota', name: 'Kota Hujan', mood: 'Lampu jalan kabur di kaca basah', tone: 'dark', art: bokeh() },
      { id: 'laut', name: 'Laut Dalam', mood: 'Cahaya menembus air biru tua', tone: 'dark',
        art: `${caustics} center / 640px repeat, radial-gradient(ellipse 80% 50% at 50% -10%, rgba(125,211,252,.35), transparent 70%), linear-gradient(180deg, #06425a 0%, #032a40 45%, #01121f 100%)` },
      { id: 'kawung', name: 'Batik Kawung', mood: 'Garis emas di atas arang', tone: 'dark',
        art: `radial-gradient(ellipse 80% 60% at 50% 40%, rgba(216,180,106,.10), transparent 70%), ${kawung} center / 72px repeat, linear-gradient(160deg, #1a1611 0%, #120f0c 100%)` },
      { id: 'kode', name: 'Malam Kode', mood: 'Kisi hijau terminal tengah malam', tone: 'dark',
        art: 'radial-gradient(ellipse 60% 45% at 50% 0%, rgba(74,222,128,.20), transparent 70%), linear-gradient(rgba(74,222,128,.07) 1px, transparent 1px) 0 0 / 32px 32px, linear-gradient(90deg, rgba(74,222,128,.07) 1px, transparent 1px) 0 0 / 32px 32px, linear-gradient(180deg, #050a08 0%, #07110d 100%)' },
      { id: 'washi', name: 'Kertas Washi', mood: 'Serat kertas hangat, cocok mode terang', tone: 'light',
        art: `${washiFibers} center / 420px repeat, radial-gradient(ellipse 90% 70% at 50% 40%, #f8f3e9, #e9dfcd 100%)` },
    ];

    // ── state ───────────────────────────────────────────────────────────────
    const DEFAULTS = { preset: 'none', customUrl: '', customFile: false, customTone: 'dark', dim: 0, blur: 0, glass: 40, motion: false, matchTheme: true };
    let state = load();
    let fileUrl = null;
    let themeService = null;
    const listeners = new Set();

    // A dark background under the light theme turns milky grey, and the other
    // way round; so choosing a background also picks the matching mode unless
    // "Sesuaikan mode" is off.
    function toneOf(id, current = state) {
      if (id === 'custom') return current.customTone;
      return PRESETS.find((preset) => preset.id === id)?.tone || null;
    }
    function matchTheme(id, current = state) {
      const tone = toneOf(id, current);
      if (!themeService || !current.matchTheme || !tone) return;
      try {
        const active = themeService.getTheme().active.colorScheme;
        if (active !== tone) themeService.setTheme(tone);
      } catch { /* Theme service busy or missing: the background still applies. */ }
    }
    function choose(id) {
      update({ preset: id });
      matchTheme(id);
    }

    // Average brightness of the chosen image, sampled small.
    function measureTone(src) {
      return new Promise((resolve) => {
        const image = new Image();
        image.crossOrigin = 'anonymous';
        image.onload = () => {
          try {
            const canvas = document.createElement('canvas');
            canvas.width = 24; canvas.height = 24;
            const context = canvas.getContext('2d');
            context.drawImage(image, 0, 0, 24, 24);
            const data = context.getImageData(0, 0, 24, 24).data;
            let sum = 0;
            for (let index = 0; index < data.length; index += 4) sum += 0.2126 * data[index] + 0.7152 * data[index + 1] + 0.0722 * data[index + 2];
            resolve(sum / (data.length / 4) > 150 ? 'light' : 'dark');
          } catch { resolve('dark'); }
        };
        image.onerror = () => resolve('dark');
        image.src = src;
      });
    }

    function load() {
      try { return { ...DEFAULTS, ...JSON.parse(localStorage.getItem(STORE_KEY) || '{}') }; } catch { return { ...DEFAULTS }; }
    }
    function save() {
      try { localStorage.setItem(STORE_KEY, JSON.stringify(state)); } catch { /* Private window: the choice lasts for this page only. */ }
    }
    function update(patch) {
      state = { ...state, ...patch };
      save();
      paint();
      listeners.forEach((listener) => listener());
    }
    const subscribe = (listener) => { listeners.add(listener); return () => listeners.delete(listener); };
    const snapshot = () => state;
    const useStore = () => useSyncExternalStore(subscribe, snapshot);

    function db() {
      return new Promise((resolve, reject) => {
        const request = indexedDB.open(DB_NAME, 1);
        request.onupgradeneeded = () => request.result.createObjectStore('images');
        request.onsuccess = () => resolve(request.result);
        request.onerror = () => reject(request.error);
      });
    }
    async function storeImage(blob) {
      const handle = await db();
      await new Promise((resolve, reject) => {
        const tx = handle.transaction('images', 'readwrite');
        tx.objectStore('images').put(blob, 'custom');
        tx.oncomplete = resolve; tx.onerror = () => reject(tx.error);
      });
    }
    async function readImage() {
      const handle = await db();
      return new Promise((resolve) => {
        const request = handle.transaction('images').objectStore('images').get('custom');
        request.onsuccess = () => resolve(request.result || null);
        request.onerror = () => resolve(null);
      });
    }
    async function restoreFile() {
      if (!state.customFile) return;
      try {
        const blob = await readImage();
        if (blob) { fileUrl = URL.createObjectURL(blob); paint(); listeners.forEach((listener) => listener()); }
      } catch { /* IndexedDB blocked: the preset stays off until a new image is chosen. */ }
    }

    function customArt(current = state) {
      const source = current.customFile && fileUrl ? fileUrl : current.customUrl;
      return source ? `url("${source.replace(/"/g, '%22')}") center / cover no-repeat, #111` : '';
    }
    function artFor(id, current = state) {
      if (id === 'custom') return customArt(current);
      return PRESETS.find((preset) => preset.id === id)?.art || '';
    }

    // ── painting the window ────────────────────────────────────────────────
    const TOKENS = ['--dsw-alias-bg-base', '--dsw-specific-sidebar-fill'];
    let layer, overrideStyle, originals = {}, themeObserver;

    function readOriginals() {
      if (!document.body) return;
      if (overrideStyle) overrideStyle.disabled = true;
      const computed = getComputedStyle(document.body);
      originals = Object.fromEntries(TOKENS.map((token) => [token, computed.getPropertyValue(token).trim() || (document.body.hasAttribute('data-ds-dark-theme') ? '#16171a' : '#ffffff')]));
      if (overrideStyle) overrideStyle.disabled = false;
    }

    function ensureLayer() {
      if (!document.getElementById('mrmak-bg-base')) {
        const base = document.createElement('style');
        base.id = 'mrmak-bg-base';
        base.textContent = BASE_CSS;
        document.head.appendChild(base);
      }
      if (!overrideStyle) {
        overrideStyle = document.createElement('style');
        overrideStyle.id = 'mrmak-bg-tokens';
        document.head.appendChild(overrideStyle);
      }
      if (!layer || !layer.isConnected) {
        layer = document.createElement('div');
        layer.id = 'mrmak-bg';
        layer.setAttribute('aria-hidden', 'true');
        layer.innerHTML = '<div class="mrmak-bg-art"></div><div class="mrmak-bg-scrim"></div>';
        document.body.prepend(layer);
      }
      if (!themeObserver) {
        themeObserver = new MutationObserver(() => { readOriginals(); paint(); });
        themeObserver.observe(document.body, { attributes: true, attributeFilter: ['data-ds-dark-theme'] });
      }
    }

    function paint() {
      if (!document.body) return;
      ensureLayer();
      const art = state.preset === 'none' ? '' : artFor(state.preset);
      if (!art) {
        document.body.removeAttribute('data-mrmak-bg');
        overrideStyle.textContent = '';
        return;
      }
      if (!originals[TOKENS[0]]) readOriginals();
      const dark = document.body.hasAttribute('data-ds-dark-theme');
      document.body.setAttribute('data-mrmak-bg', state.preset);
      document.body.toggleAttribute('data-mrmak-bg-motion', !!state.motion);
      layer.style.setProperty('--mrmak-bg-art', art);
      layer.style.setProperty('--mrmak-bg-blur', `${state.blur}px`);
      layer.style.setProperty('--mrmak-bg-dim', String(state.dim / 100));
      layer.style.setProperty('--mrmak-bg-scrim', dark ? '0 0 0' : '255 255 255');
      const glass = Math.max(0, Math.min(100, state.glass));
      const sidebar = Math.min(100, glass + 8);
      overrideStyle.textContent = `html body[data-mrmak-bg] {
  ${TOKENS[0]}: color-mix(in srgb, ${originals[TOKENS[0]]} ${glass}%, transparent) !important;
  ${TOKENS[1]}: color-mix(in srgb, ${originals[TOKENS[1]]} ${sidebar}%, transparent) !important;
}`;
    }

    const BASE_CSS = `
#mrmak-bg { position: fixed; inset: 0; z-index: 0; pointer-events: none; display: none; overflow: hidden; }
body[data-mrmak-bg] #mrmak-bg { display: block; }
body[data-mrmak-bg] { background: transparent !important; }
body[data-mrmak-bg] > #root { position: relative; z-index: 1; }
html:has(body[data-mrmak-bg]) { background: #0b0c10; }
.mrmak-bg-art { position: absolute; inset: calc(var(--mrmak-bg-blur, 0px) * -2 - 24px); background: var(--mrmak-bg-art); filter: blur(var(--mrmak-bg-blur, 0px)); }
.mrmak-bg-scrim { position: absolute; inset: 0; background: rgb(var(--mrmak-bg-scrim, 0 0 0) / var(--mrmak-bg-dim, 0)); }
@keyframes mrmak-bg-drift { from { transform: scale(1.04) translate3d(-1.2%, -0.8%, 0); } to { transform: scale(1.1) translate3d(1.2%, 0.8%, 0); } }
body[data-mrmak-bg-motion] .mrmak-bg-art { animation: mrmak-bg-drift 48s ease-in-out infinite alternate; will-change: transform; }
@media (prefers-reduced-motion: reduce) { body[data-mrmak-bg-motion] .mrmak-bg-art { animation: none; } }

.mrmak-bgp { --mrmak-r-lg: 12px; --mrmak-r-md: 8px; --mrmak-r-sm: 4px; height: 100%; overflow-y: auto; color: var(--dsw-alias-label-primary); font-family: var(--dsw-font-family); }
.mrmak-bgp-inner { max-width: 1040px; margin: 0 auto; padding: 40px 32px 72px; }
.mrmak-bgp-head { display: flex; align-items: flex-end; justify-content: space-between; gap: 24px; margin-bottom: 28px; }
.mrmak-bgp h1 { font-size: 26px; line-height: 1.15; letter-spacing: -0.02em; font-weight: 600; margin: 0 0 8px; text-wrap: balance; }
.mrmak-bgp-lede { margin: 0; color: var(--dsw-alias-label-secondary); font-size: 14px; line-height: 1.55; max-width: 56ch; }
.mrmak-bgp-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(212px, 1fr)); gap: 16px; }
.mrmak-bgp-card { all: unset; box-sizing: border-box; cursor: pointer; display: flex; flex-direction: column; gap: 10px; border-radius: var(--mrmak-r-lg); padding: 6px 6px 10px; transition: background-color .16s ease-out; }
.mrmak-bgp-card:hover { background: var(--dsw-alias-bg-module-platform); }
.mrmak-bgp-card:focus-visible { outline: 2px solid var(--dsw-alias-state-business-primary); outline-offset: 2px; }
.mrmak-bgp-mini { position: relative; aspect-ratio: 16 / 10; border-radius: var(--mrmak-r-md); overflow: hidden; box-shadow: 0 0 0 .5px var(--dsw-alias-border-l3); background: #1b1d22; }
.mrmak-bgp-card[aria-pressed="true"] .mrmak-bgp-mini { box-shadow: 0 0 0 2px var(--dsw-alias-state-business-primary), 0 0 0 5px color-mix(in srgb, var(--dsw-alias-state-business-primary) 22%, transparent); }
.mrmak-bgp-mini-art { position: absolute; inset: 0; background-size: cover; }
.mrmak-bgp-mini-ui { position: absolute; inset: 9px; display: grid; grid-template-columns: 26% 1fr; border-radius: var(--mrmak-r-sm); overflow: hidden; }
.mrmak-bgp-mini-side { background: rgb(255 255 255 / .16); backdrop-filter: blur(6px); padding: 7px 6px; display: flex; flex-direction: column; gap: 4px; }
.mrmak-bgp-mini-main { background: rgb(255 255 255 / .07); padding: 9px 10px; display: flex; flex-direction: column; gap: 5px; }
.mrmak-bgp-mini[data-tone="light"] .mrmak-bgp-mini-side { background: rgb(255 255 255 / .55); }
.mrmak-bgp-mini[data-tone="light"] .mrmak-bgp-mini-main { background: rgb(255 255 255 / .35); }
.mrmak-bgp-bar { height: 4px; border-radius: var(--mrmak-r-sm); background: rgb(255 255 255 / .55); }
.mrmak-bgp-mini[data-tone="light"] .mrmak-bgp-bar { background: rgb(40 30 20 / .35); }
.mrmak-bgp-bubble { align-self: flex-end; width: 42%; height: 9px; border-radius: var(--mrmak-r-sm); background: rgb(255 255 255 / .8); }
.mrmak-bgp-composer { margin-top: auto; height: 13px; border-radius: var(--mrmak-r-sm); background: rgb(255 255 255 / .92); }
.mrmak-bgp-upload { position: absolute; inset: 0; display: grid; place-items: center; align-content: center; gap: 6px; background: repeating-linear-gradient(135deg, var(--dsw-alias-bg-module-platform) 0 10px, var(--dsw-alias-bg-base) 10px 20px); color: var(--dsw-alias-label-secondary); font-size: 12px; text-align: center; }
.mrmak-bgp-upload svg { color: var(--dsw-alias-label-primary); }
.mrmak-bgp-meta { padding: 0 4px; display: flex; flex-direction: column; gap: 2px; }
.mrmak-bgp-name { font-size: 14px; font-weight: 600; display: flex; align-items: center; gap: 6px; }
.mrmak-bgp-name svg { color: var(--dsw-alias-state-business-primary); }
.mrmak-bgp-mood { font-size: 12px; color: var(--dsw-alias-label-tertiary); line-height: 1.4; }
.mrmak-bgp-section { margin-top: 36px; padding-top: 28px; border-top: .5px solid var(--dsw-alias-border-l3); display: grid; grid-template-columns: minmax(0, 220px) minmax(0, 1fr); gap: 24px 40px; }
.mrmak-bgp-section h2 { font-size: 15px; font-weight: 600; margin: 0 0 6px; }
.mrmak-bgp-section p { margin: 0; font-size: 13px; line-height: 1.5; color: var(--dsw-alias-label-secondary); }
.mrmak-bgp-controls { display: flex; flex-direction: column; gap: 20px; }
.mrmak-bgp-row { display: grid; grid-template-columns: 150px minmax(0, 1fr) 52px; align-items: center; gap: 16px; font-size: 13px; }
.mrmak-bgp-row label { color: var(--dsw-alias-label-primary); }
.mrmak-bgp-row output { text-align: right; font-variant-numeric: tabular-nums; color: var(--dsw-alias-label-secondary); }
.mrmak-bgp-row input[type=range] { width: 100%; accent-color: var(--dsw-alias-state-business-primary); }
.mrmak-bgp-row input[type=range]:disabled { opacity: .4; }
.mrmak-bgp-switch { display: flex; align-items: center; gap: 10px; font-size: 13px; cursor: pointer; }
.mrmak-bgp-switch input { width: 16px; height: 16px; accent-color: var(--dsw-alias-state-business-primary); }
.mrmak-bgp-url { display: flex; gap: 8px; }
.mrmak-bgp-url input { flex: 1; min-width: 0; height: 34px; padding: 0 12px; border-radius: var(--mrmak-r-md); border: .5px solid var(--dsw-alias-border-l4); background: var(--dsw-alias-bg-layer-1); color: var(--dsw-alias-label-primary); font: inherit; font-size: 13px; }
.mrmak-bgp-url input:focus-visible { outline: 2px solid var(--dsw-alias-state-business-primary); outline-offset: 1px; }
.mrmak-bgp-btn { all: unset; box-sizing: border-box; height: 34px; padding: 0 14px; border-radius: var(--mrmak-r-md); font-size: 13px; font-weight: 500; cursor: pointer; display: inline-flex; align-items: center; gap: 6px; border: .5px solid var(--dsw-alias-border-l4); color: var(--dsw-alias-label-primary); background: var(--dsw-alias-bg-layer-1); transition: background-color .14s ease-out; white-space: nowrap; }
.mrmak-bgp-btn:hover { background: var(--dsw-alias-bg-module-platform); }
.mrmak-bgp-btn:disabled { opacity: .45; cursor: default; background: var(--dsw-alias-bg-layer-1); }
.mrmak-bgp-btn:focus-visible { outline: 2px solid var(--dsw-alias-state-business-primary); outline-offset: 2px; }
.mrmak-bgp-btn[data-primary] { background: var(--dsw-alias-label-primary); color: var(--dsw-alias-label-primary-inverted); border-color: transparent; }
.mrmak-bgp-btn[data-primary]:hover { opacity: .88; }
.mrmak-bgp-error { font-size: 12px; color: var(--dsw-alias-state-error-primary); margin-top: 6px; }
@media (max-width: 767px) {
  .mrmak-bgp-inner { padding: 24px 16px 56px; }
  .mrmak-bgp-head { flex-direction: column; align-items: flex-start; }
  .mrmak-bgp-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 10px; }
  .mrmak-bgp-section { grid-template-columns: 1fr; gap: 16px; }
  .mrmak-bgp-row { grid-template-columns: 1fr 44px; }
  .mrmak-bgp-row input[type=range] { grid-column: 1 / -1; grid-row: 2; }
}`;

    // ── page ────────────────────────────────────────────────────────────────
    function Icon({ size = 16 }) {
      return h('svg', { width: size, height: size, viewBox: '0 0 24 24', fill: 'none', stroke: 'currentColor', strokeWidth: 1.6, strokeLinecap: 'round', strokeLinejoin: 'round', 'aria-hidden': true },
        h('rect', { x: 3, y: 4, width: 18, height: 16, rx: 3 }),
        h('path', { d: 'M3 16.5l5.2-5.2a1.6 1.6 0 0 1 2.3 0L17 18' }),
        h('path', { d: 'M14 15l1.8-1.8a1.6 1.6 0 0 1 2.3 0L21 16' }),
        h('circle', { cx: 15.5, cy: 8.5, r: 1.6 }));
    }
    const Check = () => h('svg', { width: 14, height: 14, viewBox: '0 0 16 16', fill: 'none', stroke: 'currentColor', strokeWidth: 2, strokeLinecap: 'round', strokeLinejoin: 'round', 'aria-hidden': true }, h('path', { d: 'M3.5 8.5l3 3 6-7' }));
    const Plus = () => h('svg', { width: 20, height: 20, viewBox: '0 0 24 24', fill: 'none', stroke: 'currentColor', strokeWidth: 1.6, strokeLinecap: 'round', 'aria-hidden': true }, h('path', { d: 'M12 5v14M5 12h14' }));

    function MiniWindow({ art, tone }) {
      return h('div', { className: 'mrmak-bgp-mini', 'data-tone': tone },
        h('div', { className: 'mrmak-bgp-mini-art', style: { background: art } }),
        h('div', { className: 'mrmak-bgp-mini-ui' },
          h('div', { className: 'mrmak-bgp-mini-side' },
            h('div', { className: 'mrmak-bgp-bar', style: { width: '80%' } }),
            h('div', { className: 'mrmak-bgp-bar', style: { width: '60%', opacity: 0.6 } }),
            h('div', { className: 'mrmak-bgp-bar', style: { width: '70%', opacity: 0.6 } })),
          h('div', { className: 'mrmak-bgp-mini-main' },
            h('div', { className: 'mrmak-bgp-bubble' }),
            h('div', { className: 'mrmak-bgp-bar', style: { width: '78%' } }),
            h('div', { className: 'mrmak-bgp-bar', style: { width: '56%' } }),
            h('div', { className: 'mrmak-bgp-composer' }))));
    }

    function Card({ selected, onSelect, name, mood, children }) {
      return h('button', { type: 'button', className: 'mrmak-bgp-card', 'aria-pressed': selected, onClick: onSelect },
        children,
        h('span', { className: 'mrmak-bgp-meta' },
          h('span', { className: 'mrmak-bgp-name' }, name, selected ? h(Check) : null),
          h('span', { className: 'mrmak-bgp-mood' }, mood)));
    }

    function Slider({ id, label, value, min, max, unit, disabled, onChange }) {
      return h('div', { className: 'mrmak-bgp-row' },
        h('label', { htmlFor: id }, label),
        h('input', { id, type: 'range', min, max, value, disabled, onChange: (event) => onChange(Number(event.target.value)) }),
        h('output', { htmlFor: id }, `${value}${unit}`));
    }

    function BackgroundPage() {
      const current = useStore();
      const fileInput = useRef(null);
      const [url, setUrl] = useState(current.customUrl);
      const [error, setError] = useState('');
      useEffect(() => setUrl(current.customUrl), [current.customUrl]);
      const off = current.preset === 'none';
      const hasCustom = !!customArt(current);

      async function pickFile(event) {
        const file = event.target.files && event.target.files[0];
        event.target.value = '';
        if (!file) return;
        if (!file.type.startsWith('image/')) { setError('Pilih file gambar (JPG, PNG, WebP atau GIF).'); return; }
        try {
          await storeImage(file);
          if (fileUrl) URL.revokeObjectURL(fileUrl);
          fileUrl = URL.createObjectURL(file);
          setError('');
          const customTone = await measureTone(fileUrl);
          update({ preset: 'custom', customFile: true, customUrl: '', customTone });
          matchTheme('custom');
        } catch {
          setError('Gambar tidak bisa disimpan di browser ini. Coba tempel tautan gambar.');
        }
      }
      async function useUrl(event) {
        event.preventDefault();
        const value = url.trim();
        if (!/^(https?:|data:image\/)/i.test(value)) { setError('Tautan harus diawali https:// (atau http://).'); return; }
        setError('');
        const customTone = await measureTone(value);
        update({ preset: 'custom', customUrl: value, customFile: false, customTone });
        matchTheme('custom');
      }

      return h('div', { className: 'mrmak-bgp' },
        h('div', { className: 'mrmak-bgp-inner' },
          h('div', { className: 'mrmak-bgp-head' },
            h('div', null,
              h('h1', null, 'Latar belakang'),
              h('p', { className: 'mrmak-bgp-lede' }, 'Pilih suasana jendela DeepSeek Harness. Setiap kartu adalah jendela ini dalam versi kecil, jadi yang kamu lihat di kartu itulah hasilnya. Tersimpan otomatis di perangkat ini.')),
            h('button', { type: 'button', className: 'mrmak-bgp-btn', disabled: off, 'aria-disabled': off, onClick: () => update({ preset: 'none' }) }, off ? 'Latar mati' : 'Matikan latar')),
          h('div', { className: 'mrmak-bgp-grid', role: 'group', 'aria-label': 'Pilihan latar' },
            ...PRESETS.map((preset) => h(Card, { key: preset.id, selected: current.preset === preset.id, onSelect: () => choose(preset.id), name: preset.name, mood: preset.mood },
              h(MiniWindow, { art: preset.art, tone: preset.tone }))),
            h(Card, {
              selected: current.preset === 'custom',
              onSelect: () => (hasCustom ? choose('custom') : fileInput.current && fileInput.current.click()),
              name: 'Gambar sendiri',
              mood: hasCustom ? (current.customFile ? 'Dari file kamu' : 'Dari tautan') : 'Foto, wallpaper atau gambar Flow kamu',
            }, hasCustom ? h(MiniWindow, { art: customArt(current), tone: current.customTone }) : h('div', { className: 'mrmak-bgp-mini' }, h('div', { className: 'mrmak-bgp-upload' }, h(Plus), 'Pilih gambar')))),
          h('input', { ref: fileInput, type: 'file', accept: 'image/*', hidden: true, onChange: pickFile }),

          h('section', { className: 'mrmak-bgp-section' },
            h('div', null, h('h2', null, 'Gambar sendiri'), h('p', null, 'Pakai file dari komputer, atau tempel tautan gambar. File disimpan di browser ini saja, tidak diunggah ke mana pun.')),
            h('div', { className: 'mrmak-bgp-controls' },
              h('div', null, h('button', { type: 'button', className: 'mrmak-bgp-btn', 'data-primary': true, onClick: () => fileInput.current && fileInput.current.click() }, h(Icon, { size: 15 }), current.customFile ? 'Ganti gambar' : 'Pilih gambar dari komputer')),
              h('form', { className: 'mrmak-bgp-url', onSubmit: useUrl },
                h('input', { type: 'url', placeholder: 'https://… tautan gambar', value: url, onChange: (event) => setUrl(event.target.value), 'aria-label': 'Tautan gambar' }),
                h('button', { type: 'submit', className: 'mrmak-bgp-btn' }, 'Pakai tautan')),
              error ? h('div', { className: 'mrmak-bgp-error', role: 'alert' }, error) : null)),

          h('section', { className: 'mrmak-bgp-section' },
            h('div', null, h('h2', null, 'Atur tampilan'), h('p', null, off ? 'Pilih latar dulu, lalu atur seberapa terang, kabur dan tembus pandang panelnya.' : 'Kalau tulisan susah dibaca, naikkan Redupkan atau Kepekatan panel.')),
            h('div', { className: 'mrmak-bgp-controls' },
              h(Slider, { id: 'mrmak-bg-dim', label: 'Redupkan latar', value: current.dim, min: 0, max: 85, unit: '%', disabled: off, onChange: (dim) => update({ dim }) }),
              h(Slider, { id: 'mrmak-bg-blur', label: 'Kaburkan latar', value: current.blur, min: 0, max: 24, unit: 'px', disabled: off, onChange: (blur) => update({ blur }) }),
              h(Slider, { id: 'mrmak-bg-glass', label: 'Kepekatan panel', value: current.glass, min: 25, max: 100, unit: '%', disabled: off, onChange: (glass) => update({ glass }) }),
              h('label', { className: 'mrmak-bgp-switch' },
                h('input', { type: 'checkbox', checked: current.matchTheme, onChange: (event) => { update({ matchTheme: event.target.checked }); if (event.target.checked && !off) matchTheme(current.preset, { ...current, matchTheme: true }); } }),
                'Sesuaikan mode terang/gelap dengan latar (latar gelap memakai mode gelap, supaya tulisan tetap jelas)'),
              h('label', { className: 'mrmak-bgp-switch' },
                h('input', { type: 'checkbox', checked: current.motion, disabled: off, onChange: (event) => update({ motion: event.target.checked }) }),
                'Gerak halus (latar bergeser pelan; mati otomatis kalau Windows minta animasi dikurangi)')))));
    }

    // ── plugin ──────────────────────────────────────────────────────────────
    const inject = ['slots', 'theme'];
    function apply(ctx) {
      themeService = ctx.theme || null;
      paint();
      restoreFile();
      ctx.slots.inject('main', () => ctx.slots.register({ name: 'main', key: PANEL_ID }, BackgroundPage));
      ctx.slots.inject('sidebar.panellist', () => ctx.slots.register({ name: 'sidebar.panellist', id: PANEL_ID, order: 40, label: 'Latar' }, Icon));
    }

    return { apply, inject, name: 'mrmak-dsh-background' };
  },
});
