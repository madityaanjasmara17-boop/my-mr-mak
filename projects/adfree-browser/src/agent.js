'use strict';
// Commands an AI agent can run through the MCP server (see control.js).
// Clicks and key presses are sent as real input events, so pages treat them
// like a person using the mouse and keyboard.
//
// The AI works in its own window ("Jendela AI", one per profile, shown without
// focus). It never switches, focuses or navigates the user's windows: a user's
// tab can still be read when the AI names its tabId, but it is not brought to
// the front.

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

function makeHandlers(ctx) {
  const { windows, store, openWindow, agentWindow, addAccount, adblock, normalizeInput, siteKey, isAllowed, profileChanged } = ctx;

  const allTabs = () => [...windows].flatMap((w) => w.tabs.map((t) => ({ w, t })));
  // The profile the user is browsing with right now, for a new AI window.
  const userProfileId = () => {
    const user = [...windows].filter((w) => !w.agent && !w.incognito);
    return (user.find((w) => w.win.isFocused()) || user[0])?.profileId || store.startProfile().id;
  };
  const agentWins = () => [...windows].filter((w) => w.agent);

  function findTab(tabId) {
    if (tabId !== undefined && tabId !== null) {
      const hit = allTabs().find(({ t }) => t.wcId === Number(tabId));
      if (!hit) throw new Error(`tab ${tabId} tidak ada (lihat browser_state)`);
      return hit;
    }
    const w = agentWins().find((x) => x.activeTab());
    if (!w) throw new Error('belum ada tab AI: buka dulu dengan browser_open (tab pengguna tidak dipakai tanpa tabId)');
    return { w, t: w.activeTab() };
  }

  const describeTab = (w, t) => ({
    tabId: t.wcId,
    title: t.title,
    url: t.view.webContents.getURL(),
    active: t.id === w.activeId,
    owner: w.agent ? 'ai' : 'user',
    loading: t.loading,
    adsBlocked: t.blocked,
    audible: t.audible,
  });

  async function waitLoad(t, timeout = 15000) {
    const wc = t.view.webContents;
    const end = Date.now() + timeout;
    await sleep(150);
    while (wc.isLoading() && Date.now() < end) await sleep(150);
  }

  async function inPage(t, fn, arg) {
    return t.view.webContents.executeJavaScript(`(${fn.toString()})(${JSON.stringify(arg ?? null)})`, true);
  }

  // Makes the tab visible inside the AI window only. A user's window keeps the
  // tab the user is looking at, and no window takes the keyboard focus.
  function bringToFront(w, t) {
    if (!w.agent) return;
    if (w.activeId !== t.id) w.activateTab(t.id);
    if (w.win.isMinimized() || !w.win.isVisible()) w.win.showInactive();
  }

  // Keyboard focus for the page, except in an AI window the user is not in:
  // focusing it there would pull the user's keyboard away from their window.
  function focusPage(w, wc) {
    if (!w.agent || w.win.isFocused()) wc.focus();
  }

  // Runs inside the page: finds an element by CSS selector or visible text.
  function locate(q) {
    const visible = (el) => {
      const r = el.getBoundingClientRect();
      const s = getComputedStyle(el);
      return r.width > 0 && r.height > 0 && s.visibility !== 'hidden' && s.display !== 'none';
    };
    let el = null;
    if (q.selector) {
      const list = [...document.querySelectorAll(q.selector)];
      el = list.filter(visible)[q.index || 0] || list[q.index || 0] || null;
    } else if (q.text) {
      const want = q.text.trim().toLowerCase();
      const cands = [...document.querySelectorAll('a, button, input[type=submit], input[type=button], [role=button], [role=link], [role=tab], [role=menuitem], [onclick], label, summary, li, span, div')]
        .filter(visible);
      const label = (e) => (e.innerText || e.value || e.getAttribute('aria-label') || e.title || '').trim().toLowerCase();
      el = cands.find((e) => label(e) === want)
        || cands.filter((e) => label(e).includes(want)).sort((a, b) => label(a).length - label(b).length)[q.index || 0]
        || null;
    }
    if (!el) return null;
    el.scrollIntoView({ block: 'center', inline: 'center' });
    const r = el.getBoundingClientRect();
    if (q.focus) { el.focus(); if (q.clear && 'value' in el) { el.select?.(); } }
    return {
      x: Math.round(r.left + r.width / 2), y: Math.round(r.top + r.height / 2),
      tag: el.tagName.toLowerCase(), text: (el.innerText || el.value || el.getAttribute('aria-label') || '').trim().slice(0, 80),
    };
  }

  function readPage(opts) {
    const clean = (s) => (s || '').replace(/\s+/g, ' ').trim();
    const links = [...document.querySelectorAll('a[href]')]
      .map((a) => ({ text: clean(a.innerText || a.getAttribute('aria-label')).slice(0, 80), href: a.href }))
      .filter((l) => l.text && /^https?:/.test(l.href)).slice(0, opts.links);
    const inputs = [...document.querySelectorAll('input:not([type=hidden]), textarea, select, [contenteditable=true]')]
      .slice(0, 30).map((e) => ({
        tag: e.tagName.toLowerCase(), type: e.type || '', name: e.name || '', id: e.id || '',
        placeholder: e.placeholder || e.getAttribute('aria-label') || '',
      }));
    const buttons = [...document.querySelectorAll('button, [role=button], input[type=submit]')]
      .map((b) => clean(b.innerText || b.value || b.getAttribute('aria-label'))).filter(Boolean).slice(0, 40);
    return {
      title: document.title, url: location.href,
      text: clean(document.body ? document.body.innerText : '').slice(0, opts.maxChars),
      links, inputs, buttons,
    };
  }

  const key = async (wc, keyCode) => {
    wc.sendInputEvent({ type: 'keyDown', keyCode });
    if (keyCode === 'Enter') wc.sendInputEvent({ type: 'char', keyCode: '\r' });
    wc.sendInputEvent({ type: 'keyUp', keyCode });
  };

  const profileInfo = (p) => ({
    id: p.id, name: p.pending ? 'Akun baru (menunggu login)' : p.name, email: p.email, accounts: p.accounts || (p.email ? [p.email] : []),
    isDefault: p.id === store.defaultId, isLast: p.id === store.lastId, pending: Boolean(p.pending),
    open: [...windows].some((w) => w.profileId === p.id && !w.incognito),
  });

  return {
    ping: () => ({ app: 'AdFree Browser', windows: windows.size }),

    state: () => ({
      windows: [...windows].map((w) => ({
        windowId: w.win.id,
        focused: w.win.isFocused(),
        incognito: w.incognito,
        agent: w.agent,
        profile: profileInfo(w.profile),
        tabs: w.tabs.map((t) => describeTab(w, t)),
      })),
      totalAdsBlocked: store.settings.totalBlocked,
    }),

    async open({ url, newTab = true, windowId, profileId, background = false, wait = true }) {
      let w = windowId ? [...windows].find((x) => x.win.id === Number(windowId)) : null;
      if (profileId && !store.profile(profileId)) throw new Error(`profil ${profileId} tidak ada`);
      if (!w) w = agentWindow(profileId || userProfileId());
      const target = normalizeInput(String(url || ''));
      let t;
      // In a user's window a new tab opens behind the one the user is on.
      if (newTab || !w.agent || !w.activeTab()) t = w.createTab(target, { background: background || !w.agent });
      else { t = w.activeTab(); t.view.webContents.loadURL(target); }
      if (wait) await waitLoad(t);
      return describeTab(w, t);
    },

    async navigate({ tabId, url, action, wait = true }) {
      const { w, t } = findTab(tabId);
      const wc = t.view.webContents;
      if (url) wc.loadURL(normalizeInput(String(url)));
      else if (action === 'back') { if (wc.navigationHistory.canGoBack()) wc.navigationHistory.goBack(); }
      else if (action === 'forward') { if (wc.navigationHistory.canGoForward()) wc.navigationHistory.goForward(); }
      else if (action === 'reload') wc.reload();
      else if (action === 'stop') wc.stop();
      else throw new Error('isi url atau action: back|forward|reload|stop');
      if (wait) await waitLoad(t);
      return describeTab(w, t);
    },

    tab({ tabId, action }) {
      const { w, t } = findTab(tabId);
      if (action === 'activate') bringToFront(w, t);
      else if (action === 'close') w.closeTab(t.id);
      else if (action === 'mute') t.view.webContents.setAudioMuted(true);
      else if (action === 'unmute') t.view.webContents.setAudioMuted(false);
      else throw new Error('action: activate|close|mute|unmute');
      w.scheduleSync();
      return { ok: true };
    },

    async read({ tabId, maxChars = 6000, links = 40 }) {
      const { t } = findTab(tabId);
      await waitLoad(t, 8000);
      return inPage(t, readPage, { maxChars, links });
    },

    async screenshot({ tabId, width = 1024 }) {
      const { w, t } = findTab(tabId);
      if (!w.agent && w.activeId !== t.id) throw new Error('tab ini milik pengguna dan sedang tidak tampil; buka alamatnya di tab AI sendiri dengan browser_open');
      bringToFront(w, t);
      await sleep(250);
      let img;
      for (let i = 0; i < 3 && !img; i++) {
        try { img = await t.view.webContents.capturePage(); } catch (e) {
          if (i === 2) throw new Error(`tangkapan layar gagal: ${e.message}`);
          // A minimized window has nothing to capture: show it without stealing focus.
          if (w.win.isMinimized()) w.win.restore();
          w.win.showInactive();
          await sleep(400);
        }
      }
      const size = img.getSize();
      if (size.width > width) img = img.resize({ width, quality: 'good' });
      return { mime: 'image/jpeg', data: img.toJPEG(75).toString('base64'), width: img.getSize().width, height: img.getSize().height };
    },

    async click({ tabId, selector, text, index = 0, wait = true }) {
      if (!selector && !text) throw new Error('isi selector atau text');
      const { w, t } = findTab(tabId);
      bringToFront(w, t);
      const hit = await inPage(t, locate, { selector, text, index });
      if (!hit) throw new Error(`elemen tidak ditemukan: ${selector || text}`);
      await sleep(120);
      const wc = t.view.webContents;
      wc.sendInputEvent({ type: 'mouseMove', x: hit.x, y: hit.y });
      wc.sendInputEvent({ type: 'mouseDown', x: hit.x, y: hit.y, button: 'left', clickCount: 1 });
      wc.sendInputEvent({ type: 'mouseUp', x: hit.x, y: hit.y, button: 'left', clickCount: 1 });
      if (wait) { await sleep(400); await waitLoad(t, 10000); }
      return { clicked: hit, tab: describeTab(w, t) };
    },

    async type({ tabId, selector, text, clear = true, submit = false }) {
      const { w, t } = findTab(tabId);
      bringToFront(w, t);
      const wc = t.view.webContents;
      if (selector) {
        const hit = await inPage(t, locate, { selector, focus: true, clear });
        if (!hit) throw new Error(`elemen tidak ditemukan: ${selector}`);
        wc.sendInputEvent({ type: 'mouseDown', x: hit.x, y: hit.y, button: 'left', clickCount: 1 });
        wc.sendInputEvent({ type: 'mouseUp', x: hit.x, y: hit.y, button: 'left', clickCount: 1 });
        await sleep(80);
        if (clear) await inPage(t, (s) => { const e = document.querySelector(s); if (e && 'select' in e) e.select(); }, selector);
      }
      focusPage(w, wc);
      await wc.insertText(String(text ?? ''));
      if (submit) {
        const before = wc.getURL();
        await key(wc, 'Enter');
        await sleep(700);
        // Some pages ignore a synthetic Enter: submit the field's form instead.
        if (wc.getURL() === before && !wc.isLoading()) {
          await inPage(t, () => {
            const el = document.activeElement;
            const form = el && el.form;
            if (form) { if (form.requestSubmit) form.requestSubmit(); else form.submit(); return true; }
            return false;
          });
          await sleep(400);
        }
        await waitLoad(t);
      }
      return { typed: String(text ?? '').length, tab: describeTab(w, t) };
    },

    async key({ tabId, key: k }) {
      const { w, t } = findTab(tabId);
      const wc = t.view.webContents;
      focusPage(w, wc);
      await key(wc, String(k || 'Enter'));
      return { ok: true };
    },

    async scroll({ tabId, y = 600, to }) {
      const { t } = findTab(tabId);
      return inPage(t, (a) => {
        if (a.to === 'top') window.scrollTo(0, 0);
        else if (a.to === 'bottom') window.scrollTo(0, document.documentElement.scrollHeight);
        else window.scrollBy(0, a.y);
        return { scrollY: Math.round(window.scrollY), height: document.documentElement.scrollHeight };
      }, { y, to });
    },

    async wait({ tabId, selector, ms = 1000, timeout = 15000 }) {
      const { t } = findTab(tabId);
      if (!selector) { await sleep(Math.min(Number(ms) || 0, 60000)); await waitLoad(t, timeout); return { ok: true }; }
      const end = Date.now() + timeout;
      while (Date.now() < end) {
        if (await inPage(t, (s) => Boolean(document.querySelector(s)), selector)) return { found: true };
        await sleep(250);
      }
      return { found: false };
    },

    async eval({ tabId, script }) {
      const { t } = findTab(tabId);
      const result = await t.view.webContents.executeJavaScript(String(script), true);
      return { result: result === undefined ? null : result };
    },

    profiles({ action = 'list', id }) {
      if (action === 'list') return store.profiles.map(profileInfo);
      if (action === 'open') {
        if (!store.profile(id)) throw new Error(`profil ${id} tidak ada`);
        const w = openWindow(id);
        return { windowId: w.win.id };
      }
      if (action === 'add_email') {
        const p = addAccount();
        return { profileId: p.id, note: 'Jendela login Google terbuka. Pengguna sendiri yang mengetik email dan sandi; nama dan email profil mengikuti akun setelah login.' };
      }
      if (action === 'set_default') { store.setDefault(id); profileChanged(id); return { ok: true }; }
      throw new Error('action: list|open|add_email|set_default');
    },

    async adblock({ action = 'status', site }) {
      if (action === 'status') return { totalAdsBlocked: store.settings.totalBlocked, disabledOn: store.settings.allowlist };
      if (action === 'toggle_site') {
        const key = siteKey(site && /^https?:/.test(site) ? site : `https://${site}`);
        if (!key) throw new Error('isi site, mis. example.com');
        const list = store.settings.allowlist;
        const i = list.indexOf(key);
        if (i >= 0) list.splice(i, 1); else list.push(key);
        store.saveSettings();
        return { site: key, blocking: !isAllowed(`https://${key}`) };
      }
      if (action === 'update_filters') { await adblock.refresh(); return { ok: true }; }
      throw new Error('action: status|toggle_site|update_filters');
    },
  };
}

module.exports = { makeHandlers };
