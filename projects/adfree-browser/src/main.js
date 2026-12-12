'use strict';
const fs = require('node:fs');
const path = require('node:path');
const { Readable } = require('node:stream');
const {
  app, BaseWindow, WebContentsView, ipcMain, session, Menu, clipboard, shell, nativeTheme,
  protocol, dialog, net, screen,
} = require('electron');
const { pathToFileURL } = require('node:url');
const { AdBlock } = require('./blocker');
const { Store, COLORS, SEARCH_ENGINES } = require('./store');
const { History } = require('./history');
const { ControlServer } = require('./control');
const { makeHandlers } = require('./agent');
const { mcpInfo } = require('./mcp-info');

const UI_HEIGHT = 80;
const HOME = 'adfree://home/';
const PAGES = path.join(__dirname, 'pages');

const argv = process.argv.slice(1);
const SELFTEST = argv.includes('--selftest');
const argValue = (name) => {
  const a = argv.find((x) => x.startsWith(`--${name}=`));
  return a ? a.slice(name.length + 3) : null;
};
const log = (...a) => console.log('[adfree]', ...a);
// Same data folder for the installed app and the source version.
if (argValue('user-data')) app.setPath('userData', path.resolve(argValue('user-data')));
else app.setPath('userData', path.join(app.getPath('appData'), 'adfree-browser'));

protocol.registerSchemesAsPrivileged([{
  scheme: 'adfree',
  privileges: { standard: true, secure: true, supportFetchAPI: true, stream: true },
}]);

// Keep pages rendering when the window is covered by other windows, so an AI
// (MCP) can still take screenshots and pages behave the same in the background.
app.commandLine.appendSwitch('disable-features', 'CalculateNativeWinOcclusion');

// Look like a regular Chrome: drop the Electron and app tokens from the UA.
app.userAgentFallback = app.userAgentFallback
  .replace(/\s?Electron\/\S+/i, '')
  .replace(new RegExp(`\\s?${app.getName()}\\/\\S+`, 'i'), '');

let store;
let history;
const hostOf = (url) => { try { return new URL(url).hostname; } catch { return ''; } };
const siteKey = (url) => hostOf(url).replace(/^www\./, '');
const isAllowed = (url) => {
  const h = siteKey(url || '');
  return Boolean(h) && store.settings.allowlist.some((d) => h === d || h.endsWith(`.${d}`));
};

// A tab's webContents, or null once it is gone (closed by the page itself).
const liveWc = (tab) => {
  const wc = tab?.view.webContents;
  return wc && !wc.isDestroyed() ? wc : null;
};

// webContents.id -> { win, tab } for every tab of every window
const owners = new Map();
const windows = new Set();

const adblock = new AdBlock(log, {
  isAllowed,
  pageUrlFor: (wcId) => owners.get(wcId)?.tab.view.webContents.getURL(),
  onBlocked: (wcId) => {
    const o = owners.get(wcId);
    if (o) { o.tab.blocked += 1; o.win.scheduleSync(); }
    store.settings.totalBlocked += 1;
    store.saveSettings();
  },
});

function normalizeInput(text) {
  const s = text.trim();
  if (!s) return HOME;
  if (/^(https?|file|about|data|adfree):/i.test(s)) return s;
  if (/^localhost(:\d+)?(\/|$)/i.test(s)) return `http://${s}`;
  if (!/\s/.test(s) && /^[^/]+\.[a-z]{2,}(:\d+)?(\/.*)?$/i.test(s)) return `https://${s}`;
  return store.searchUrl() + encodeURIComponent(s);
}
const displayUrl = (url) => (url.startsWith(HOME) ? '' : url);

// ---------------------------------------------------------------- sessions
const readySessions = new WeakSet();
let incognitoCount = 0;

function mimeOf(file) {
  const ext = path.extname(file).toLowerCase();
  return {
    '.html': 'text/html; charset=utf-8', '.css': 'text/css', '.js': 'text/javascript', '.svg': 'image/svg+xml',
    '.png': 'image/png', '.jpg': 'image/jpeg', '.jpeg': 'image/jpeg', '.gif': 'image/gif', '.webp': 'image/webp',
    '.avif': 'image/avif', '.bmp': 'image/bmp', '.mp4': 'video/mp4', '.webm': 'video/webm', '.mov': 'video/mp4',
    '.m4v': 'video/mp4', '.mkv': 'video/webm', '.ogv': 'video/ogg',
  }[ext] || 'application/octet-stream';
}

// Serves a local file with Range support, so background videos loop smoothly.
function serveFile(file, request) {
  let stat;
  try { stat = fs.statSync(file); } catch { return new Response('Not found', { status: 404 }); }
  const type = mimeOf(file);
  const range = /bytes=(\d*)-(\d*)/.exec(request.headers.get('range') || '');
  if (range) {
    const start = range[1] ? Number(range[1]) : 0;
    const end = range[2] ? Math.min(Number(range[2]), stat.size - 1) : stat.size - 1;
    return new Response(Readable.toWeb(fs.createReadStream(file, { start, end })), {
      status: 206,
      headers: {
        'Content-Type': type, 'Accept-Ranges': 'bytes',
        'Content-Range': `bytes ${start}-${end}/${stat.size}`, 'Content-Length': String(end - start + 1),
      },
    });
  }
  return new Response(Readable.toWeb(fs.createReadStream(file)), {
    headers: { 'Content-Type': type, 'Accept-Ranges': 'bytes', 'Content-Length': String(stat.size) },
  });
}

const FIREFOX_UA = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:145.0) Gecko/20100101 Firefox/145.0';
const SIGNIN_MODE = process.env.ADFREE_SIGNIN || 'chrome';

// ---------------------------------------------------------------- Google account of a profile
const LOGIN_URL = 'https://accounts.google.com/ServiceLogin?continue=https%3A%2F%2Fwww.google.com%2F';
const ADD_LOGIN_URL = 'https://accounts.google.com/AddSession?continue=https%3A%2F%2Fwww.google.com%2F';
const AUTH_COOKIES = new Set(['SID', 'SAPISID', '__Secure-1PSID', '__Secure-3PSID', 'LSID', '__Host-GAPS']);

/** Parses Google's ListAccounts answer (the same call Chrome uses). */
function parseAccounts(text) {
  const data = JSON.parse(String(text).replace(/^\)\]\}'\s*/, ''));
  return (Array.isArray(data?.[1]) ? data[1] : []).map((a) => ({
    name: typeof a[2] === 'string' ? a[2] : '',
    email: typeof a[3] === 'string' && a[3].includes('@') ? a[3] : (a.find((x) => typeof x === 'string' && x.includes('@')) || ''),
    photo: typeof a[4] === 'string' && /^https:/.test(a[4]) ? a[4] : '',
    valid: a[9] === undefined ? true : a[9] === 1,
    signedOut: a[14] === 1,
  })).filter((a) => a.email && a.valid && !a.signedOut);
}

const accountTimers = new Map();
function scheduleAccountCheck(profileId, ses, delay = 1500) {
  clearTimeout(accountTimers.get(profileId));
  accountTimers.set(profileId, setTimeout(() => checkAccount(profileId, ses), delay));
}

async function checkAccount(profileId, ses) {
  if (!store.profile(profileId)) return null;
  try {
    const res = await ses.fetch('https://accounts.google.com/ListAccounts?gpsia=1&source=ChromiumBrowser&json=standard', {
      method: 'POST', credentials: 'include', body: '',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    });
    const accounts = parseAccounts(await res.text());
    if (!accounts.length) return [];
    // The first signed-in account is Google's default one (authuser=0):
    // it becomes this profile's email and name.
    const p = store.setAccount(profileId, { ...accounts[0], all: accounts.map((a) => a.email) });
    if (p) {
      log('profile', profileId, 'now follows', p.email);
      profileChanged(profileId);
    }
    return accounts;
  } catch (e) {
    log('account check failed', e.message);
    return null;
  }
}

function profileChanged(profileId) {
  const p = store.profile(profileId);
  for (const w of windows) {
    if (p && w.profileId === profileId) w.win.setTitle(w.titleFor(p));
    w.scheduleSync();
    for (const t of w.tabs) if (t.view.webContents.getURL().startsWith('adfree://')) t.view.webContents.send('adfree:refresh');
  }
}

function setupSession(ses, profileId, { incognito = false } = {}) {
  if (readySessions.has(ses)) return ses;
  readySessions.add(ses);
  if (!incognito) {
    ses.cookies.on('changed', (_e, cookie, _cause, removed) => {
      if (!removed && /(^|\.)google\.com$/.test(cookie.domain.replace(/^\./, '')) && AUTH_COOKIES.has(cookie.name)) {
        scheduleAccountCheck(profileId, ses);
      }
    });
    scheduleAccountCheck(profileId, ses, 4000);
  }
  ses.setUserAgent(app.userAgentFallback);
  ses.setPermissionRequestHandler((_wc, perm, cb) => cb([
    'fullscreen', 'clipboard-sanitized-write', 'media', 'notifications', 'pointerLock', 'geolocation',
  ].includes(perm)));
  adblock.attach(ses);
  // Google refuses sign-in from browsers built on Electron ("This browser or
  // app may not be secure"). On its sign-in pages this browser fills in what
  // a real Chrome has and Electron lacks ("chrome" mode, tested: Google goes
  // on to the account step). ADFREE_SIGNIN=firefox|none switches it for tests.
  ses.webRequest.onBeforeSendHeaders({ urls: ['https://accounts.google.com/*', 'https://accounts.youtube.com/*'] }, (details, callback) => {
    const headers = { ...details.requestHeaders };
    if (SIGNIN_MODE === 'firefox') {
      for (const k of Object.keys(headers)) if (/^sec-ch-ua/i.test(k)) delete headers[k];
      headers['User-Agent'] = FIREFOX_UA;
    } else if (SIGNIN_MODE === 'chrome') {
      // Same Chrome as everywhere, but with the "Google Chrome" brand that
      // real Chrome sends and Electron leaves out.
      const major = (/Chrome\/(\d+)/.exec(headers['User-Agent'] || app.userAgentFallback) || [])[1] || '140';
      const full = (/Chrome\/([\d.]+)/.exec(headers['User-Agent'] || app.userAgentFallback) || [])[1] || `${major}.0.0.0`;
      for (const k of Object.keys(headers)) {
        if (/^sec-ch-ua$/i.test(k)) headers[k] = `"Google Chrome";v="${major}", "Chromium";v="${major}", "Not_A Brand";v="24"`;
        if (/^sec-ch-ua-full-version-list$/i.test(k)) headers[k] = `"Google Chrome";v="${full}", "Chromium";v="${full}", "Not_A Brand";v="24.0.0.0"`;
      }
    }
    callback({ requestHeaders: headers });
  });
  ses.registerPreloadScript({ type: 'frame', filePath: path.join(__dirname, 'preload-page.js') });
  ses.protocol.handle('adfree', (request) => {
    const u = new URL(request.url);
    if (u.host === 'media') {
      return serveFile(path.join(store.mediaDir(profileId), path.basename(decodeURIComponent(u.pathname))), request);
    }
    if (u.host === 'assets') return serveFile(path.join(PAGES, 'assets', path.basename(u.pathname)), request);
    const page = { home: 'home.html', settings: 'settings.html' }[u.host];
    if (!page) return new Response('Not found', { status: 404 });
    return net.fetch(pathToFileURL(path.join(PAGES, page)).toString());
  });
  ses.on('will-download', (_e, item, wc) => {
    const o = owners.get(wc?.id);
    const w = o?.win || [...windows].find((x) => x.ses === ses);
    if (w) w.trackDownload(item);
  });
  return ses;
}

// ---------------------------------------------------------------- window
class BrowserWin {
  constructor(profileId, { incognito = false, urls = null, agent = false } = {}) {
    this.profileId = profileId;
    this.incognito = incognito;
    // The AI's own window: AI agents open and use tabs here, so the user's
    // windows and tabs are never switched, focused or navigated by an AI.
    this.agent = agent;
    this.tabs = [];
    this.activeId = null;
    this.nextId = 1;
    this.closed = [];
    this.downloads = [];
    this.fullscreen = false;
    this.findText = '';
    const partition = incognito ? `incognito-${++incognitoCount}` : `persist:profile-${profileId}`;
    this.ses = setupSession(session.fromPartition(partition), profileId, { incognito });
    windows.add(this);

    const profile = store.profile(profileId);
    // Never bigger than the screen: on small displays a 1280x820 window used to
    // come up looking fullscreen.
    const work = screen.getPrimaryDisplay().workAreaSize;
    this.win = new BaseWindow({
      width: Math.min(1280, work.width), height: Math.min(820, work.height), minWidth: 480, minHeight: 360,
      show: !agent,
      title: this.titleFor(profile),
      backgroundColor: incognito || nativeTheme.shouldUseDarkColors ? '#1f2023' : '#ffffff',
      icon: path.join(__dirname, '..', 'build', 'icon.png'),
      autoHideMenuBar: true,
    });
    this.win.setMenu?.(null);
    // The browser opens filling the screen, as the owner asked.
    if (!agent && !SELFTEST) this.win.maximize();
    this.ui = new WebContentsView({
      webPreferences: { preload: path.join(__dirname, 'preload-ui.js'), contextIsolation: true, sandbox: true },
    });
    this.ui.webContents.on('before-input-event', (e, input) => { if (this.handleShortcut(input)) e.preventDefault(); });
    this.win.contentView.addChildView(this.ui);
    this.ui.webContents.loadFile(path.join(__dirname, 'ui', 'index.html'));
    this.win.on('resize', () => this.layout());
    this.win.on('enter-full-screen', () => this.layout());
    this.win.on('leave-full-screen', () => { this.fullscreen = false; this.layout(); });
    this.win.on('close', () => this.saveSession());
    this.win.on('focus', () => { if (!this.incognito && !this.agent) store.setLast(this.profileId); });
    this.win.on('closed', () => {
      for (const t of this.tabs) owners.delete(t.wcId);
      windows.delete(this);
      if (incognito) this.ses.clearStorageData().catch(() => {});
      // "Tambahkan email" window closed before signing in: drop the empty profile.
      const p = store.profile(this.profileId);
      if (!incognito && p?.pending && ![...windows].some((w) => w.profileId === p.id)) {
        this.ses.clearStorageData().catch(() => {});
        store.removeProfile(p.id);
        profileChanged(null);
      }
    });
    if (!incognito && !agent) store.setLast(profileId);
    this.layout();
    // Shown without taking the keyboard focus from the window the user is in.
    if (agent) this.win.showInactive();
    const start = urls && urls.length ? urls : agent ? [] : [HOME];
    start.forEach((u, i) => this.createTab(u, { background: i > 0 }));
  }

  titleFor(p) {
    if (this.incognito) return 'AdFree — Penyamaran';
    return this.agent ? `AdFree — Jendela AI · ${p.name}` : `AdFree — ${p.name}`;
  }

  get profile() { return store.profile(this.profileId) || store.defaultProfile(); }
  activeTab() { return this.tabs.find((t) => t.id === this.activeId); }
  activeWc() { return liveWc(this.activeTab()); }

  saveSession() {
    if (this.incognito || this.agent || SELFTEST || !store.profile(this.profileId)) return;
    const urls = this.tabs.map((t) => liveWc(t)?.getURL() || '').filter((u) => /^https?:/.test(u));
    // The last window of a profile to close decides what reopens next time.
    store.profileData(this.profileId).lastTabs = urls;
    store.saveData(this.profileId);
  }

  // ------------------------------------------------------------ UI sync
  scheduleSync() {
    if (this.syncTimer) return;
    this.syncTimer = setTimeout(() => { this.syncTimer = null; this.sync(); }, 80);
  }

  sync() {
    if (this.ui.webContents.isDestroyed()) return;
    const t = this.activeTab();
    const wc = liveWc(t);
    const url = wc ? wc.getURL() : '';
    const p = this.profile;
    const data = store.profileData(this.profileId);
    this.ui.webContents.send('state', {
      tabs: this.tabs.map((x) => ({
        id: x.id, title: x.title, favicon: x.favicon, loading: x.loading, active: x.id === this.activeId,
        audible: x.audible, muted: Boolean(liveWc(x)?.isAudioMuted()),
      })),
      url: displayUrl(url),
      canGoBack: Boolean(wc?.navigationHistory.canGoBack()),
      canGoForward: Boolean(wc?.navigationHistory.canGoForward()),
      loading: Boolean(t?.loading),
      blocked: t?.blocked || 0,
      totalBlocked: store.settings.totalBlocked,
      site: siteKey(url),
      allowed: isAllowed(url),
      bookmarked: data.bookmarks.some((b) => b.url === url),
      canBookmark: /^https?:/.test(url),
      profile: { name: p.name, email: p.email, color: p.color, photo: p.photo || '', pending: Boolean(p.pending), initial: (p.name || '?').trim().charAt(0).toUpperCase() },
      incognito: this.incognito,
      agent: this.agent,
      downloads: this.downloads.filter((d) => d.state === 'progressing').map((d) => d.percent),
      hasDownloads: this.downloads.length > 0,
      zoom: wc ? Math.round(100 * 1.2 ** wc.getZoomLevel()) : 100,
    });
  }

  // ------------------------------------------------------------ layout
  layout() {
    const { width, height } = this.win.getContentBounds();
    const top = this.fullscreen ? 0 : UI_HEIGHT;
    // The address suggestions hang below the toolbar, over the page.
    const drop = this.fullscreen ? 0 : Math.min(this.dropdown || 0, Math.max(0, height - UI_HEIGHT));
    this.ui.setBounds({ x: 0, y: 0, width, height: this.fullscreen ? 0 : UI_HEIGHT + drop });
    for (const t of this.tabs) {
      t.view.setVisible(t.id === this.activeId);
      if (t.id === this.activeId) t.view.setBounds({ x: 0, y: top, width, height: Math.max(0, height - top) });
    }
  }

  setDropdown(px) {
    const h = Math.max(0, Math.round(Number(px) || 0));
    if (h === (this.dropdown || 0)) return;
    this.dropdown = h;
    if (h) this.win.contentView.addChildView(this.ui); // keep the toolbar view above the page
    this.layout();
  }

  // ------------------------------------------------------------ tabs
  createTab(url = HOME, { background = false } = {}) {
    const view = new WebContentsView({
      webPreferences: { session: this.ses, sandbox: true, contextIsolation: true, nodeIntegration: false },
    });
    const tab = {
      id: this.nextId++, view, wcId: view.webContents.id, title: 'Tab baru', favicon: '', loading: true, blocked: 0, audible: false,
    };
    this.tabs.push(tab);
    owners.set(tab.wcId, { win: this, tab });
    this.win.contentView.addChildView(view);
    this.wireTab(tab);
    view.webContents.loadURL(url);
    if (!background || !this.activeId) this.activateTab(tab.id);
    else this.layout();
    this.scheduleSync();
    return tab;
  }

  activateTab(id) {
    if (this.findText) this.stopFind();
    this.activeId = id;
    this.layout();
    // The AI window never pulls the keyboard focus away from the user.
    if (!this.agent || this.win.isFocused()) this.activeWc()?.focus();
    this.scheduleSync();
  }

  closeTab(id) {
    const tab = this.tabs.find((t) => t.id === id);
    if (!tab) return;
    const wc = liveWc(tab);
    const url = wc ? wc.getURL() : '';
    if (/^https?:/.test(url)) this.closed.push(url);
    this.dropTab(tab);
    if (wc) wc.close();
  }

  // Takes a tab out of the window. Also runs when a page closes itself
  // (window.close(), e.g. a Google sign-in tab after login): its webContents
  // is gone, and a tab left in the list would crash the next sync.
  dropTab(tab) {
    const i = this.tabs.indexOf(tab);
    if (i < 0) return;
    this.tabs.splice(i, 1);
    owners.delete(tab.wcId);
    if (this.win.isDestroyed()) return;
    this.win.contentView.removeChildView(tab.view);
    const id = tab.id;
    if (!this.tabs.length) {
      if (!SELFTEST) this.win.close();
      return;
    }
    if (this.activeId === id) this.activateTab(this.tabs[Math.min(i, this.tabs.length - 1)].id);
    this.scheduleSync();
  }

  wireTab(tab) {
    const wc = tab.view.webContents;
    const sync = () => this.scheduleSync();
    wc.on('page-title-updated', (_e, title) => { tab.title = title; if (!this.incognito) history.title(this.profileId, wc.getURL(), title); sync(); });
    wc.on('page-favicon-updated', (_e, icons) => { tab.favicon = icons[0] || ''; sync(); });
    wc.on('did-start-loading', () => { tab.loading = true; sync(); });
    wc.on('did-stop-loading', () => { tab.loading = false; sync(); });
    wc.on('did-start-navigation', (d) => {
      if (d.isMainFrame && !d.isSameDocument) { tab.blocked = 0; tab.favicon = ''; }
      sync();
    });
    wc.on('did-navigate', (_e, url) => {
      this.injectSiteCss(tab);
      if (!this.incognito && !SELFTEST) history.visit(this.profileId, url, ''); // title follows in page-title-updated
      sync();
    });
    wc.on('did-navigate-in-page', sync);
    // A page that could not load (typo, offline) is not suggested later. -3 = navigation replaced.
    wc.on('did-fail-load', (_e, code, _desc, url, isMain) => { if (isMain && code !== -3 && !this.incognito) history.remove(this.profileId, false, url); });
    wc.on('audio-state-changed', (e) => { tab.audible = e.audible; sync(); });
    wc.on('enter-html-full-screen', () => {
      // Only the tab the user is looking at may turn the whole window into
      // fullscreen: a video or ad in a background tab must not do it.
      if (tab.id !== this.activeId || !this.win.isFocused()) {
        wc.executeJavaScript('document.exitFullscreen && document.exitFullscreen()').catch(() => {});
        return;
      }
      this.fullscreen = true;
      this.win.setFullScreen(true);
      this.layout();
    });
    wc.on('leave-html-full-screen', () => {
      if (tab.id !== this.activeId) return;
      this.fullscreen = false;
      if (this.win.isFullScreen()) this.win.setFullScreen(false);
      this.layout();
    });
    wc.on('before-input-event', (e, input) => { if (this.handleShortcut(input)) e.preventDefault(); });
    wc.on('context-menu', (_e, p) => this.showContextMenu(tab, p));
    wc.on('found-in-page', (_e, r) => {
      if (tab.id === this.activeId) this.ui.webContents.send('find-result', { active: r.activeMatchOrdinal, total: r.matches });
    });
    wc.on('zoom-changed', sync);
    wc.once('destroyed', () => { this.dropTab(tab); });

    // New windows open as tabs; ad pop-ups / pop-unders are dropped silently.
    // A sized pop-up (window.open with features, like "Sign in with Google")
    // opens as a real pop-up window so it keeps window.opener and can hand
    // the login back to the page, as in Chrome.
    wc.setWindowOpenHandler(({ url, disposition }) => {
      if (!isAllowed(wc.getURL()) && adblock.isAdUrl(url, wc.getURL())) {
        log('blocked pop-up', url);
        tab.blocked += 1;
        store.settings.totalBlocked += 1;
        sync();
        return { action: 'deny' };
      }
      if (disposition === 'new-window') {
        return {
          action: 'allow',
          overrideBrowserWindowOptions: { autoHideMenuBar: true, backgroundColor: '#ffffff' },
        };
      }
      if (url && url !== 'about:blank') this.createTab(url, { background: disposition === 'background-tab' });
      return { action: 'deny' };
    });
    // Links a pop-up opens go to tabs of this window instead of more windows.
    wc.on('did-create-window', (child) => {
      child.setMenuBarVisibility(false);
      child.webContents.setWindowOpenHandler(({ url }) => {
        if (!this.win.isDestroyed() && url && url !== 'about:blank') this.createTab(url);
        return { action: 'deny' };
      });
    });
  }

  injectSiteCss(tab) {
    const wc = tab.view.webContents;
    const url = wc.getURL();
    if (isAllowed(url)) return;
    if (/(^|\.)youtube\.com$/.test(hostOf(url))) wc.insertCSS(YT_CSS, { cssOrigin: 'user' }).catch(() => {});
  }

  navigate(text) {
    const wc = this.activeWc();
    if (!wc) return;
    wc.loadURL(normalizeInput(text));
    wc.focus();
  }

  toggleSite() {
    const wc = this.activeWc();
    const key = wc && siteKey(wc.getURL());
    if (!key) return;
    const list = store.settings.allowlist;
    const i = list.indexOf(key);
    if (i >= 0) list.splice(i, 1); else list.push(key);
    store.saveSettings();
    wc.reload();
    this.scheduleSync();
  }

  toggleBookmark() {
    const t = this.activeTab();
    const url = t?.view.webContents.getURL();
    if (!url || !/^https?:/.test(url)) return;
    const data = store.profileData(this.profileId);
    const i = data.bookmarks.findIndex((b) => b.url === url);
    if (i >= 0) data.bookmarks.splice(i, 1);
    else data.bookmarks.unshift({ title: t.title || url, url, favicon: t.favicon || '' });
    store.saveData(this.profileId);
    this.scheduleSync();
  }

  // ------------------------------------------------------------ find in page
  find(text, { forward = true, next = false } = {}) {
    const wc = this.activeWc();
    if (!wc) return;
    this.findText = text;
    if (!text) { wc.stopFindInPage('clearSelection'); this.ui.webContents.send('find-result', { active: 0, total: 0 }); return; }
    wc.findInPage(text, { forward, findNext: !next });
  }

  stopFind() {
    this.findText = '';
    this.activeWc()?.stopFindInPage('keepSelection');
  }

  // ------------------------------------------------------------ downloads
  trackDownload(item) {
    const d = { name: item.getFilename(), state: 'progressing', percent: 0, path: '', item };
    this.downloads.unshift(d);
    item.on('updated', (_e, state) => {
      d.state = state === 'interrupted' ? 'interrupted' : 'progressing';
      const total = item.getTotalBytes();
      d.percent = total ? Math.round((item.getReceivedBytes() / total) * 100) : -1;
      this.scheduleSync();
    });
    item.once('done', (_e, state) => {
      d.state = state;
      d.path = item.getSavePath();
      this.scheduleSync();
    });
    this.scheduleSync();
  }

  // ------------------------------------------------------------ zoom / PiP
  zoom(delta) {
    const wc = this.activeWc();
    if (!wc) return;
    wc.setZoomLevel(delta === 0 ? 0 : wc.getZoomLevel() + delta);
    this.scheduleSync();
  }

  pictureInPicture() {
    this.activeWc()?.executeJavaScript(`(() => {
      if (document.pictureInPictureElement) return document.exitPictureInPicture();
      const vids = [...document.querySelectorAll('video')];
      const v = vids.find((x) => !x.paused) || vids.sort((a, b) => b.clientWidth - a.clientWidth)[0];
      if (v) { v.disablePictureInPicture = false; return v.requestPictureInPicture(); }
    })()`, true).catch(() => {});
  }

  // ------------------------------------------------------------ input
  handleShortcut(input) {
    if (input.type !== 'keyDown') return false;
    const ctrl = input.control || input.meta;
    const k = input.key.toLowerCase();
    const t = this.activeTab();
    const wc = t?.view.webContents;
    if (ctrl && input.shift && k === 'n') { openWindow(this.profileId, { incognito: true }); return true; }
    if (ctrl && input.shift && k === 't') { const u = this.closed.pop(); if (u) this.createTab(u); return true; }
    if (ctrl && k === 'n') { openWindow(this.profileId); return true; }
    if (ctrl && k === 't') { this.newTab(); return true; }
    if (ctrl && k === 'w') { if (t) this.closeTab(t.id); return true; }
    if (ctrl && k === 'l') { this.focusAddress(); return true; }
    if (ctrl && k === 'd') { this.toggleBookmark(); return true; }
    if (ctrl && k === 'f') { this.ui.webContents.focus(); this.ui.webContents.send('open-find'); return true; }
    if ((ctrl && k === 'r') || k === 'f5') { wc?.reload(); return true; }
    if (input.alt && k === 'arrowleft') { if (wc?.navigationHistory.canGoBack()) wc.navigationHistory.goBack(); return true; }
    if (input.alt && k === 'arrowright') { if (wc?.navigationHistory.canGoForward()) wc.navigationHistory.goForward(); return true; }
    if (input.alt && k === 'home') { wc?.loadURL(HOME); return true; }
    if (ctrl && k === 'tab') {
      const i = this.tabs.findIndex((x) => x.id === this.activeId);
      const n = this.tabs.length;
      if (n > 1) this.activateTab(this.tabs[(i + (input.shift ? n - 1 : 1)) % n].id);
      return true;
    }
    if (ctrl && /^[1-9]$/.test(k)) {
      const target = k === '9' ? this.tabs[this.tabs.length - 1] : this.tabs[Number(k) - 1];
      if (target) this.activateTab(target.id);
      return true;
    }
    if (k === 'f12') { wc?.toggleDevTools(); return true; }
    if (k === 'f11') { this.win.setFullScreen(!this.win.isFullScreen()); return true; }
    if (ctrl && (k === '=' || k === '+')) { this.zoom(0.5); return true; }
    if (ctrl && k === '-') { this.zoom(-0.5); return true; }
    if (ctrl && k === '0') { this.zoom(0); return true; }
    if (k === 'escape' && wc?.isLoading()) { wc.stop(); return false; }
    return false;
  }

  focusAddress(text) {
    this.ui.webContents.focus();
    this.ui.webContents.send('focus-address', typeof text === 'string' ? text : null);
  }

  // A new tab, as in Chrome: the address bar is ready to type in, and stays so
  // after the new tab page loads (a loading page can take the focus).
  newTab() {
    const tab = this.createTab();
    this.focusAddress();
    tab.view.webContents.once('did-finish-load', () => {
      if (this.activeId === tab.id && this.win.isFocused() && !this.ui.webContents.isFocused()) this.focusAddress();
    });
    return tab;
  }

  popup(items, at) {
    const menu = Menu.buildFromTemplate(items);
    menu.popup({ window: this.win, ...(at ? { x: Math.round(at.x), y: Math.round(at.y) } : {}) });
  }

  showContextMenu(tab, p) {
    const wc = tab.view.webContents;
    const items = [];
    if (p.linkURL) {
      items.push(
        { label: 'Buka link di tab baru', click: () => this.createTab(p.linkURL, { background: true }) },
        { label: 'Buka link di jendela penyamaran', click: () => openWindow(this.profileId, { incognito: true, urls: [p.linkURL] }) },
        { label: 'Salin alamat link', click: () => clipboard.writeText(p.linkURL) },
        { type: 'separator' },
      );
    }
    if (p.srcURL && p.mediaType === 'image') {
      items.push(
        { label: 'Buka gambar di tab baru', click: () => this.createTab(p.srcURL, { background: true }) },
        { label: 'Simpan gambar…', click: () => wc.downloadURL(p.srcURL) },
        { label: 'Salin alamat gambar', click: () => clipboard.writeText(p.srcURL) },
        { type: 'separator' },
      );
    }
    if (p.mediaType === 'video') items.push({ label: 'Picture-in-Picture', click: () => this.pictureInPicture() }, { type: 'separator' });
    if (p.selectionText) {
      items.push({ label: 'Salin', role: 'copy' }, {
        label: `Cari "${p.selectionText.slice(0, 30)}"`,
        click: () => this.createTab(store.searchUrl() + encodeURIComponent(p.selectionText)),
      });
    }
    if (p.isEditable) items.push({ label: 'Potong', role: 'cut' }, { label: 'Tempel', role: 'paste' });
    if (items.length && items[items.length - 1].type !== 'separator') items.push({ type: 'separator' });
    items.push(
      { label: 'Kembali', enabled: wc.navigationHistory.canGoBack(), click: () => wc.navigationHistory.goBack() },
      { label: 'Maju', enabled: wc.navigationHistory.canGoForward(), click: () => wc.navigationHistory.goForward() },
      { label: 'Muat ulang', click: () => wc.reload() },
      { type: 'separator' },
      { label: 'Inspect', click: () => wc.inspectElement(p.x, p.y) },
    );
    this.popup(items);
  }

  profileMenu(at) {
    const items = store.profiles.filter((p) => !p.pending || p.id === this.profileId).map((p) => ({
      label: `${p.pending ? 'Akun baru (menunggu login)' : p.name}${p.email ? `  (${p.email})` : ''}${p.id === store.defaultId ? '  — default' : ''}`,
      type: 'checkbox',
      checked: p.id === this.profileId && !this.incognito,
      click: () => openWindow(p.id),
    }));
    items.push(
      { type: 'separator' },
      { label: 'Tambahkan email…', click: () => addAccount() },
      { label: 'Kelola akun…', click: () => this.openInternal('adfree://settings/#profiles') },
      { label: this.profile.email ? 'Tambah email lain di profil ini' : 'Masuk dengan email di profil ini', click: () => this.createTab(this.profile.email ? ADD_LOGIN_URL : LOGIN_URL) },
      { type: 'separator' },
      { label: 'Jendela penyamaran baru', accelerator: 'Ctrl+Shift+N', click: () => openWindow(this.profileId, { incognito: true }) },
    );
    this.popup(items, at);
  }

  mainMenu(at) {
    const data = store.profileData(this.profileId);
    const bookmarks = data.bookmarks.length
      ? data.bookmarks.slice(0, 50).map((b) => ({ label: b.title.slice(0, 60), click: () => this.createTab(b.url) }))
      : [{ label: '(belum ada bookmark — tekan Ctrl+D)', enabled: false }];
    const downloads = this.downloads.length
      ? this.downloads.slice(0, 15).map((d) => ({
        label: `${d.name} — ${d.state === 'completed' ? 'selesai' : d.state === 'progressing' ? `${d.percent >= 0 ? d.percent : '…'}%` : 'gagal'}`,
        enabled: d.state === 'completed',
        click: () => shell.showItemInFolder(d.path),
      }))
      : [{ label: '(belum ada unduhan)', enabled: false }];
    const wc = this.activeWc();
    this.popup([
      { label: 'Tab baru', accelerator: 'Ctrl+T', click: () => this.newTab() },
      { label: 'Jendela baru', accelerator: 'Ctrl+N', click: () => openWindow(this.profileId) },
      { label: 'Jendela penyamaran baru', accelerator: 'Ctrl+Shift+N', click: () => openWindow(this.profileId, { incognito: true }) },
      { label: 'Buka lagi tab yang ditutup', accelerator: 'Ctrl+Shift+T', enabled: this.closed.length > 0, click: () => this.createTab(this.closed.pop()) },
      { type: 'separator' },
      { label: 'Bookmark', submenu: bookmarks },
      { label: 'Unduhan', submenu: [...downloads, { type: 'separator' }, { label: 'Buka folder unduhan', click: () => shell.openPath(app.getPath('downloads')) }] },
      { type: 'separator' },
      { label: 'Cari di halaman…', accelerator: 'Ctrl+F', click: () => { this.ui.webContents.focus(); this.ui.webContents.send('open-find'); } },
      { label: 'Picture-in-Picture video', click: () => this.pictureInPicture() },
      {
        label: `Zoom (${wc ? Math.round(100 * 1.2 ** wc.getZoomLevel()) : 100}%)`,
        submenu: [
          { label: 'Perbesar', accelerator: 'Ctrl+=', click: () => this.zoom(0.5) },
          { label: 'Perkecil', accelerator: 'Ctrl+-', click: () => this.zoom(-0.5) },
          { label: 'Normal', accelerator: 'Ctrl+0', click: () => this.zoom(0) },
        ],
      },
      { label: 'Layar penuh', accelerator: 'F11', click: () => this.win.setFullScreen(!this.win.isFullScreen()) },
      { label: 'Cetak…', accelerator: 'Ctrl+P', click: () => wc?.print() },
      { type: 'separator' },
      { label: 'Pengaturan', click: () => this.openInternal('adfree://settings/') },
      { label: 'Developer tools', accelerator: 'F12', click: () => wc?.toggleDevTools() },
    ], at);
  }

  openInternal(url) {
    const t = this.tabs.find((x) => x.view.webContents.getURL().startsWith(url.split('#')[0]));
    if (t) { t.view.webContents.loadURL(url); this.activateTab(t.id); return; }
    this.createTab(url);
  }
}

// YouTube ad slots hidden with a user stylesheet the page cannot read.
const YT_CSS = `
ytd-ad-slot-renderer, ytd-in-feed-ad-layout-renderer, ytd-promoted-sparkles-web-renderer,
ytd-promoted-video-renderer, ytd-display-ad-renderer, ytd-banner-promo-renderer,
ytd-statement-banner-renderer, ytd-companion-slot-renderer, ytd-action-companion-ad-renderer,
ytd-player-legacy-desktop-watch-ads-renderer, ytd-merch-shelf-renderer, ytd-enforcement-message-view-model,
ytd-rich-item-renderer:has(ytd-ad-slot-renderer), ytd-rich-section-renderer:has(ytd-statement-banner-renderer),
ytd-reel-video-renderer:has(ytd-ad-slot-renderer), ytd-engagement-panel-section-list-renderer[target-id="engagement-panel-ads"],
#masthead-ad, #player-ads, .ytp-ad-overlay-container, .ytp-ad-image-overlay, .ytp-suggested-action,
.ytp-ad-player-overlay-layout { display: none !important; }
#toast:has(> #text-container > yt-formatted-string#text.yt-notification-action-renderer) { display: none !important; }
`;

/** "Tambahkan email": a new profile that takes the name and email of the account signed in to it. */
function addAccount() {
  const p = store.addProfile({ name: 'Akun baru', pending: true });
  openWindow(p.id, { urls: [LOGIN_URL] });
  return p;
}

function openWindow(profileId, opts = {}) {
  if (!opts.incognito && !opts.urls) {
    const existing = [...windows].find((w) => w.profileId === profileId && !w.incognito && !w.agent);
    if (existing && opts.focusExisting) { existing.win.focus(); return existing; }
  }
  return new BrowserWin(profileId, opts);
}

/** The AI's window for a profile: made on first use, shown without focus. */
function agentWindow(profileId) {
  return [...windows].find((w) => w.agent && w.profileId === profileId) || new BrowserWin(profileId, { agent: true });
}

// Sites offered (and completed as you type) before they are in the history.
const POPULAR_SITES = [
  ['google.com', 'Google'], ['youtube.com', 'YouTube'], ['chatgpt.com', 'ChatGPT'], ['claude.ai', 'Claude'],
  ['gemini.google.com', 'Gemini'], ['mail.google.com', 'Gmail'], ['drive.google.com', 'Google Drive'],
  ['docs.google.com', 'Google Docs'], ['maps.google.com', 'Google Maps'], ['translate.google.com', 'Google Terjemahan'],
  ['colab.research.google.com', 'Google Colab'], ['labs.google', 'Google Labs (Flow)'], ['web.whatsapp.com', 'WhatsApp Web'],
  ['instagram.com', 'Instagram'], ['facebook.com', 'Facebook'], ['tiktok.com', 'TikTok'], ['x.com', 'X'],
  ['shopee.co.id', 'Shopee'], ['tokopedia.com', 'Tokopedia'], ['lazada.co.id', 'Lazada'], ['wikipedia.org', 'Wikipedia'],
  ['github.com', 'GitHub'], ['netflix.com', 'Netflix'], ['spotify.com', 'Spotify'], ['detik.com', 'detikcom'],
  ['kompas.com', 'Kompas.com'], ['cnnindonesia.com', 'CNN Indonesia'], ['roblox.com', 'Roblox'], ['create.roblox.com', 'Roblox Creator Hub'],
  ['canva.com', 'Canva'], ['linkedin.com', 'LinkedIn'], ['reddit.com', 'Reddit'], ['twitch.tv', 'Twitch'],
  ['hyper3d.ai', 'Hyper3D'], ['elevenlabs.io', 'ElevenLabs'], ['minimax.io', 'MiniMax'], ['huggingface.co', 'Hugging Face'],
].map(([host, title]) => ({ host, title }));

// ---------------------------------------------------------------- UI IPC
const winOf = (event) => [...windows].find((w) => w.ui.webContents === event.sender);
const onUi = (channel, fn) => ipcMain.on(channel, (event, ...args) => { const w = winOf(event); if (w) fn(w, ...args); });
onUi('ui:ready', (w) => w.sync());
onUi('ui:new-tab', (w) => w.newTab());
onUi('ui:close-tab', (w, id) => w.closeTab(id));
onUi('ui:activate-tab', (w, id) => w.activateTab(id));
onUi('ui:mute-tab', (w, id) => {
  const t = w.tabs.find((x) => x.id === id);
  if (t) { t.view.webContents.setAudioMuted(!t.view.webContents.isAudioMuted()); w.scheduleSync(); }
});
onUi('ui:navigate', (w, text) => w.navigate(text));
onUi('ui:back', (w) => { const wc = w.activeWc(); if (wc?.navigationHistory.canGoBack()) wc.navigationHistory.goBack(); });
onUi('ui:forward', (w) => { const wc = w.activeWc(); if (wc?.navigationHistory.canGoForward()) wc.navigationHistory.goForward(); });
onUi('ui:reload', (w) => { const wc = w.activeWc(); if (!wc) return; if (wc.isLoading()) wc.stop(); else wc.reload(); });
onUi('ui:home', (w) => w.activeWc()?.loadURL(HOME));
onUi('ui:toggle-site', (w) => w.toggleSite());
onUi('ui:bookmark', (w) => w.toggleBookmark());
onUi('ui:profile-menu', (w, at) => w.profileMenu(at));
onUi('ui:main-menu', (w, at) => w.mainMenu(at));
onUi('ui:find', (w, text, opts) => w.find(text, opts));
onUi('ui:find-stop', (w) => { w.stopFind(); w.activeWc()?.focus(); });
onUi('ui:downloads', (w, at) => w.mainMenu(at));
onUi('ui:new-window', (w) => openWindow(w.profileId, { incognito: w.incognito }));
onUi('ui:dropdown', (w, px) => w.setDropdown(px));
onUi('ui:remove-history', (w, search, key) => { if (!w.incognito) history.remove(w.profileId, search, key); });
ipcMain.handle('ui:suggest', (event, text) => {
  const w = winOf(event);
  if (!w) return [];
  const t = String(text || '').trim();
  const rows = [];
  let typedUrl = null;
  if (t) {
    const target = normalizeInput(t);
    const search = target.startsWith(store.searchUrl());
    if (!search) typedUrl = target;
    rows.push({ typed: true, search, key: search ? t : target, title: '', engine: (SEARCH_ENGINES[store.settings.searchEngine] || SEARCH_ENGINES.google).name });
  }
  // incognito windows show nothing from the profile's history
  const found = w.incognito ? [] : history.suggest(w.profileId, t);
  for (const r of found) if (r.key !== typedUrl) rows.push(r);
  // Well-known sites fill in while the history has nothing for these letters.
  const q = t.toLowerCase().replace(/^https?:\/\//, '').replace(/^www\./, '');
  if (q && !/\s/.test(q)) {
    const known = new Set(found.map((r) => hostOf(r.key).replace(/^www\./, '')));
    let added = 0;
    for (const site of POPULAR_SITES) {
      if (added >= 3) break;
      if (site.host.startsWith(q) && !known.has(site.host)) { rows.push({ search: false, popular: true, key: `https://${site.host}/`, title: site.title, host: site.host }); added += 1; }
    }
  }
  return rows;
});

// Search suggestions from the chosen search engine while typing, as Chrome's
// address bar does. Asked without cookies or the profile's session; answers are
// kept briefly so typing back and forth does not ask again.
const SUGGEST_URLS = {
  google: (q) => `https://suggestqueries.google.com/complete/search?client=chrome&hl=id&gl=id&ie=utf-8&oe=utf-8&q=${q}`,
  bing: (q) => `https://api.bing.com/osjson.aspx?query=${q}`,
  brave: (q) => `https://search.brave.com/api/suggest?q=${q}`,
  duckduckgo: (q) => `https://duckduckgo.com/ac/?type=list&q=${q}`,
};
const suggestCache = new Map();
async function remoteSuggest(text) {
  const engine = SUGGEST_URLS[store.settings.searchEngine] ? store.settings.searchEngine : 'google';
  const key = `${engine}|${text.toLowerCase()}`;
  const hit = suggestCache.get(key);
  if (hit && Date.now() - hit.at < 10 * 60000) return hit.rows;
  const res = await net.fetch(SUGGEST_URLS[engine](encodeURIComponent(text)), {
    credentials: 'omit', signal: AbortSignal.timeout(2500), headers: { Accept: 'application/json' },
  });
  const data = JSON.parse(await res.text());
  const words = Array.isArray(data?.[1]) ? data[1] : [];
  const types = (data?.[4] || {})['google:suggesttype'] || [];
  const rows = [];
  words.forEach((word, i) => {
    if (typeof word !== 'string' || !word.trim()) return;
    if (types[i] === 'NAVIGATION') {
      if (/^https?:\/\//i.test(word)) rows.push({ nav: true, url: word, title: typeof data[2]?.[i] === 'string' ? data[2][i] : '' });
    } else rows.push({ nav: false, text: word });
  });
  suggestCache.set(key, { at: Date.now(), rows });
  if (suggestCache.size > 300) suggestCache.delete(suggestCache.keys().next().value);
  return rows;
}
ipcMain.handle('ui:suggest-remote', async (event, text) => {
  const t = String(text || '').trim();
  if (!t || !winOf(event) || t.length > 200) return [];
  try { return await remoteSuggest(t); } catch { return []; }
});

ipcMain.on('adfree:page-config', (event, url) => {
  const top = event.sender.getURL();
  event.returnValue = { enabled: !isAllowed(top) && !isAllowed(url), ytPrune: store.settings.ytPrune !== false, passkeys: store.settings.passkeys === true, firefoxUa: FIREFOX_UA, signinMode: SIGNIN_MODE };
});

// ---------------------------------------------------------------- internal pages API
const GRADIENTS = 8;
async function chooseBackground(w) {
  const r = await dialog.showOpenDialog(w.win, {
    title: 'Pilih foto atau video latar belakang',
    properties: ['openFile'],
    filters: [
      { name: 'Foto & video', extensions: ['jpg', 'jpeg', 'png', 'webp', 'gif', 'avif', 'bmp', 'mp4', 'webm', 'mov', 'm4v', 'ogv'] },
    ],
  });
  if (r.canceled || !r.filePaths[0]) return null;
  const src = r.filePaths[0];
  const ext = path.extname(src).toLowerCase();
  const type = ['.mp4', '.webm', '.mov', '.m4v', '.ogv'].includes(ext) ? 'video' : 'image';
  const dir = store.mediaDir(w.profileId);
  fs.mkdirSync(dir, { recursive: true });
  const name = `bg-${Date.now()}${ext}`;
  await fs.promises.copyFile(src, path.join(dir, name));
  const data = store.profileData(w.profileId);
  removeMedia(w.profileId, data.background.file);
  data.background = { ...data.background, type, file: name };
  store.saveData(w.profileId);
  return data.background;
}
function removeMedia(profileId, file) {
  if (file) fs.rm(path.join(store.mediaDir(profileId), path.basename(file)), { force: true }, () => {});
}

function publicProfile(p) { return { ...p, isDefault: p.id === store.defaultId }; }

const API = {
  home(w) {
    const data = store.profileData(w.profileId);
    return {
      profile: publicProfile(w.profile),
      incognito: w.incognito,
      background: data.background,
      shortcuts: data.shortcuts,
      bookmarks: data.bookmarks.slice(0, 12),
      totalBlocked: store.settings.totalBlocked,
      searchUrl: store.searchUrl(),
      searchName: (SEARCH_ENGINES[store.settings.searchEngine] || SEARCH_ENGINES.google).name,
      gradients: GRADIENTS,
    };
  },
  settings(w) {
    return {
      ...API.home(w),
      currentId: w.profileId,
      lastId: store.lastId,
      profiles: store.profiles.map(publicProfile),
      colors: COLORS,
      searchEngine: store.settings.searchEngine,
      engines: Object.entries(SEARCH_ENGINES).map(([id, e]) => ({ id, name: e.name })),
      restoreTabs: store.settings.restoreTabs,
      passkeys: store.settings.passkeys === true,
      startProfile: store.settings.startProfile === 'default' ? 'default' : 'last',
      ytPrune: store.settings.ytPrune !== false,
      allowlist: store.settings.allowlist,
    };
  },
  addProfile(_w, p) { return publicProfile(store.addProfile(p || {})); },
  addAccount() { return publicProfile(addAccount()); },
  updateProfile(_w, id, patch) {
    const p = store.updateProfile(id, patch || {});
    for (const x of windows) if (x.profileId === id) { x.win.setTitle(x.titleFor(p)); x.scheduleSync(); }
    return publicProfile(p);
  },
  async removeProfile(w, id) {
    if (store.profiles.length <= 1) throw new Error('Harus ada minimal satu profil.');
    const r = await dialog.showMessageBox(w.win, {
      type: 'warning', buttons: ['Hapus', 'Batal'], defaultId: 1, cancelId: 1,
      title: 'Hapus profil',
      message: `Hapus profil "${store.profile(id)?.name}"?`,
      detail: 'Semua login, cookie, riwayat, bookmark dan latar belakang profil ini akan dihapus permanen dari komputer ini.',
    });
    if (r.response !== 0) return false;
    for (const x of [...windows]) if (x.profileId === id) x.win.close();
    await session.fromPartition(`persist:profile-${id}`).clearStorageData().catch(() => {});
    store.removeProfile(id);
    return true;
  },
  setDefault(_w, id) { if (store.profile(id)?.pending) return false; store.setDefault(id); return true; },
  openProfile(_w, id, signIn) { openWindow(id, signIn ? { urls: ['https://accounts.google.com/'] } : {}); return true; },
  signIn(_w, id) {
    const p = store.profile(id);
    if (!p) return false;
    const target = [...windows].find((x) => x.profileId === id && !x.incognito && !x.agent);
    const url = p.email ? ADD_LOGIN_URL : LOGIN_URL;
    if (target) { target.createTab(url); target.win.focus(); } else openWindow(id, { urls: [url] });
    return true;
  },
  chooseBackground: (w) => chooseBackground(w),
  setBackground(w, patch) {
    const data = store.profileData(w.profileId);
    const bg = data.background;
    if (patch.type === 'gradient') { removeMedia(w.profileId, bg.file); bg.file = ''; bg.type = 'gradient'; bg.gradient = Number(patch.gradient) || 0; }
    if (patch.type === 'none') { removeMedia(w.profileId, bg.file); bg.file = ''; bg.type = 'none'; }
    if (patch.dim !== undefined) bg.dim = Math.max(0, Math.min(90, Number(patch.dim)));
    if (patch.blur !== undefined) bg.blur = Math.max(0, Math.min(40, Number(patch.blur)));
    store.saveData(w.profileId);
    return bg;
  },
  addShortcut(w, s) {
    const url = normalizeInput(String(s?.url || ''));
    if (!/^https?:/.test(url)) throw new Error('Alamat tidak valid');
    const data = store.profileData(w.profileId);
    data.shortcuts = data.shortcuts.filter((x) => x.url !== url);
    data.shortcuts.push({ title: String(s.title || '').trim() || siteKey(url), url });
    store.saveData(w.profileId);
    return data.shortcuts;
  },
  removeShortcut(w, url) {
    const data = store.profileData(w.profileId);
    data.shortcuts = data.shortcuts.filter((x) => x.url !== url);
    store.saveData(w.profileId);
    return data.shortcuts;
  },
  removeBookmark(w, url) {
    const data = store.profileData(w.profileId);
    data.bookmarks = data.bookmarks.filter((x) => x.url !== url);
    store.saveData(w.profileId);
    for (const x of windows) x.scheduleSync();
    return data.bookmarks;
  },
  setOption(_w, key, value) {
    if (key === 'searchEngine' && SEARCH_ENGINES[value]) store.settings.searchEngine = value;
    if (key === 'restoreTabs') store.settings.restoreTabs = Boolean(value);
    if (key === 'passkeys') store.settings.passkeys = Boolean(value);
    if (key === 'startProfile') store.settings.startProfile = value === 'default' ? 'default' : 'last';
    if (key === 'mcpEnabled') {
      store.settings.mcpEnabled = Boolean(value);
      if (value) control.start(); else control.stop();
    }
    if (key === 'ytPrune') store.settings.ytPrune = Boolean(value);
    store.saveSettings();
    return true;
  },
  removeAllowed(_w, domain) {
    store.settings.allowlist = store.settings.allowlist.filter((d) => d !== domain);
    store.saveSettings();
    return store.settings.allowlist;
  },
  async updateFilters() { await adblock.refresh(); return true; },
  mcp() { return { ...mcpInfo(), enabled: control.running }; },
  copyText(_w, text) { clipboard.writeText(String(text)); return true; },
  async clearData(w) {
    const r = await dialog.showMessageBox(w.win, {
      type: 'warning', buttons: ['Hapus data', 'Batal'], defaultId: 1, cancelId: 1,
      title: 'Hapus data penjelajahan',
      message: `Hapus cookie, cache dan login di profil "${w.profile.name}"?`,
      detail: 'Anda akan keluar dari semua situs di profil ini. Bookmark dan latar belakang tetap ada.',
    });
    if (r.response !== 0) return false;
    await w.ses.clearStorageData();
    await w.ses.clearCache();
    return true;
  },
  navigate(w, url) { w.activeWc()?.loadURL(normalizeInput(String(url))); return true; },
  focusAddress(w, text) { w.focusAddress(String(text || '')); return true; },
};

ipcMain.handle('adfree:api', async (event, method, ...args) => {
  const frame = event.senderFrame;
  if (!frame || frame !== event.sender.mainFrame || !frame.url.startsWith('adfree://')) throw new Error('forbidden');
  const o = owners.get(event.sender.id);
  if (!o || typeof API[method] !== 'function') throw new Error(`unknown ${method}`);
  return API[method](o.win, ...args);
});

// ---------------------------------------------------------------- self test
// ---------------------------------------------------------------- MCP control
let control;
function startControl() {
  const handlers = makeHandlers({
    windows, store, openWindow, agentWindow, addAccount, adblock, normalizeInput, siteKey, isAllowed, profileChanged,
  });
  // Only for automated tests of the toolbar (ADFREE_UI_TEST=1): run script in
  // a window's toolbar, type into it, and capture it.
  if (process.env.ADFREE_UI_TEST === '1') {
    const pick = (id) => [...windows].find((w) => (id ? w.win.id === Number(id) : !w.agent)) || [...windows][0];
    handlers.ui_eval = async ({ windowId, script }) => ({ result: await pick(windowId).ui.webContents.executeJavaScript(String(script), true) });
    handlers.ui_type = async ({ windowId, text }) => {
      const wc = pick(windowId).ui.webContents;
      for (const ch of String(text)) { wc.sendInputEvent({ type: 'char', keyCode: ch }); await new Promise((r) => setTimeout(r, 60)); }
      return { ok: true };
    };
    handlers.ui_key = async ({ windowId, key }) => {
      const wc = pick(windowId).ui.webContents;
      wc.sendInputEvent({ type: 'keyDown', keyCode: key }); wc.sendInputEvent({ type: 'keyUp', keyCode: key });
      return { ok: true };
    };
    handlers.ui_focus = ({ windowId }) => { pick(windowId).win.focus(); return { ok: true }; };
    handlers.ui_new_tab = ({ windowId }) => { pick(windowId).newTab(); return { ok: true }; };
    handlers.ui_shot = async ({ windowId }) => {
      const w = pick(windowId);
      const ui = await w.ui.webContents.capturePage();
      const page = w.activeWc() ? await w.activeWc().capturePage().catch(() => null) : null;
      return { ui: ui.toPNG().toString('base64'), page: page ? page.toPNG().toString('base64') : null, focusedWin: w.win.isFocused(), uiFocused: w.ui.webContents.isFocused() };
    };
  }
  control = new ControlServer(path.join(app.getPath('userData'), 'mcp.json'), handlers, log);
  // launch.json tells the MCP server (and AI agents) where the server file is
  // and how to start this browser; it stays after the browser closes.
  try {
    const { serverPath } = require('./mcp-info');
    fs.writeFileSync(path.join(app.getPath('userData'), 'launch.json'), JSON.stringify({
      app: 'AdFree Browser',
      server: serverPath(),
      exe: process.execPath,
      args: app.isPackaged ? [] : [app.getAppPath()],
    }, null, 2));
  } catch (e) { log('launch.json', e.message); }
  if (store.settings.mcpEnabled !== false) return control.start();
  return null;
}

async function apiTest() {
  const w = openWindow(store.defaultId);
  const r = {};
  const made = [];
  for (let i = 0; i < 12; i++) made.push(API.addProfile(w, { name: `Akun ${i + 1}`, email: `akun${i + 1}@example.com` }));
  r.profiles = store.profiles.length;
  API.setDefault(w, made[4].id);
  r.defaultIsAkun5 = store.defaultProfile().name === 'Akun 5';
  API.updateProfile(w, made[0].id, { name: 'Kerja', email: 'kerja@example.com', color: '#db2777' });
  r.edited = store.profile(made[0].id);
  const a = openWindow(made[1].id);
  const b = openWindow(made[2].id);
  await a.ses.cookies.set({ url: 'https://example.com', name: 'login', value: 'akun2' });
  r.cookieInA = (await a.ses.cookies.get({ url: 'https://example.com' })).map((c) => c.value);
  r.cookieInB = (await b.ses.cookies.get({ url: 'https://example.com' })).map((c) => c.value);
  r.separateSessions = a.ses !== b.ses && a.ses !== w.ses;
  API.addShortcut(w, { title: 'Tokopedia', url: 'tokopedia.com' });
  r.shortcuts = store.profileData(store.defaultId === w.profileId ? w.profileId : w.profileId).shortcuts.map((x) => x.url);
  const inc = openWindow(made[1].id, { incognito: true });
  r.incognitoSeparate = inc.ses !== a.ses && (await inc.ses.cookies.get({ url: 'https://example.com' })).length === 0;
  r.windows = windows.size;

  // Google account answer -> profile name/email/photo.
  const sample = JSON.stringify(['gaia.l.a.r', [
    ['gaia.l.a', 1, 'Budi Santoso', 'budi@example.com', 'https://lh3.googleusercontent.com/a/x', 1, 1, 0, null, 1, '111', null, null, null, 0],
    ['gaia.l.a', 1, 'Budi Kerja', 'budi.kerja@example.com', '', 1, 1, 0, null, 1, '222', null, null, null, 0],
    ['gaia.l.a', 1, 'Lama', 'lama@example.com', '', 1, 1, 0, null, 1, '333', null, null, null, 1],
  ]]);
  const parsed = parseAccounts(sample);
  r.parsed = parsed.map((x) => x.email);
  r.parsedEmpty = parseAccounts('["gaia.l.a.r",[]]').length;
  const pAcc = API.addAccount(w);
  r.pendingCreated = store.profile(pAcc.id)?.pending === true;
  r.pendingLoginUrl = [...windows].find((x) => x.profileId === pAcc.id)?.tabs[0].view.webContents.getURL();
  store.setAccount(pAcc.id, { ...parsed[0], all: parsed.map((x) => x.email) });
  const followed = store.profile(pAcc.id);
  r.followsAccount = { name: followed.name, email: followed.email, photo: Boolean(followed.photo), accounts: followed.accounts, pending: followed.pending };
  API.updateProfile(w, pAcc.id, { name: 'Nama Saya' });
  store.setAccount(pAcc.id, { ...parsed[1] });
  r.manualNameKept = store.profile(pAcc.id).name;
  // "Tambahkan email" then closing the window without signing in removes it.
  const pAbandon = API.addAccount(w);
  const abandonWin = [...windows].find((x) => x.profileId === pAbandon.id);
  abandonWin.win.close();
  await new Promise((res) => setTimeout(res, 500));
  r.abandonedRemoved = !store.profile(pAbandon.id);
  // Last-used account opens at start, not the default one.
  a.win.focus();
  store.setLast(made[1].id);
  r.startIsLast = store.startProfile().id === made[1].id && store.defaultId !== made[1].id;
  store.settings.startProfile = 'default';
  r.startIsDefaultWhenChosen = store.startProfile().id === store.defaultId;
  store.settings.startProfile = 'last';
  r.mcp = { running: control?.running, prompt: mcpInfo().prompt.slice(0, 60) };

  store.flush();
  r.savedProfiles = JSON.parse(fs.readFileSync(path.join(app.getPath('userData'), 'profiles.json'), 'utf8')).profiles.length;
  log('APITEST', JSON.stringify(r, null, 2));
  app.exit(0);
}

async function selftest() {
  if (argv.includes('--api')) return apiTest();
  const out = argValue('out') || path.join(__dirname, '..', 'test-output');
  fs.mkdirSync(out, { recursive: true });
  const urls = (argValue('urls') || [
    'https://adblock-tester.com/',
    'https://blockads.fivefilters.org/',
    'https://www.youtube.com/watch?v=jNQXAC9IVRw',
  ].join(',')).split(',');
  const wait = Number(argValue('wait') || 15000);
  const bgFile = argValue('bg');
  if (bgFile) {
    const dir = store.mediaDir(store.defaultId);
    fs.mkdirSync(dir, { recursive: true });
    const name = `bg-test${path.extname(bgFile)}`;
    fs.copyFileSync(bgFile, path.join(dir, name));
    const data = store.profileData(store.defaultId);
    data.background = { ...data.background, type: /.(mp4|webm|mov)$/i.test(name) ? 'video' : 'image', file: name };
  }
  const w = openWindow(store.defaultId);
  w.closeTab(w.tabs[0].id);
  const report = [];
  for (const [i, url] of urls.entries()) {
    const tab = w.createTab(url);
    const errors = [];
    tab.view.webContents.on('console-message', (e) => {
      if (e.level === 'error' && errors.length < 8) errors.push(String(e.message).slice(0, 200));
    });
    await new Promise((r) => setTimeout(r, wait));
    w.activateTab(tab.id);
    await new Promise((r) => setTimeout(r, 1000));
    const wc = tab.view.webContents;
    const probe = await wc.executeJavaScript(`(() => {
      const out = {};
      const t = (k, f) => { try { out[k] = f(); } catch (e) { out[k] = 'ERR ' + e.message; } };
      t('title', () => document.title);
      t('ytHasAds', () => { const p = window.ytInitialPlayerResponse; return p ? ['adPlacements','playerAds','adSlots'].filter(k => p[k]) : null; });
      t('adShowing', () => { const p = document.querySelector('#movie_player'); return p ? p.classList.contains('ad-showing') : null; });
      t('video', () => { const v = document.querySelector('#movie_player video'); return v ? { t: v.currentTime, paused: v.paused } : null; });
      t('enforcement', () => Boolean(document.querySelector('ytd-enforcement-message-view-model')));
      t('bgVideo', () => { const v = document.querySelector('#bgvideo'); return v && !v.hidden ? { t: v.currentTime, paused: v.paused, w: v.videoWidth } : null; });
      t('testAd', () => { const i = document.querySelector('#test-ad'); return i ? { w: i.naturalWidth, src: i.currentSrc.slice(0, 80), complete: i.complete } : null; });
      t('bodyText', () => (document.body ? document.body.innerText : '').replace(/\\s+/g, ' ').slice(0, 400));
      return out;
    })()`).catch((e) => ({ error: e.message }));
    probe.consoleErrors = errors;
    const file = path.join(out, `shot-${i + 1}.png`);
    w.win.show();
    w.win.focus();
    for (let tries = 0; tries < 5; tries++) {
      try { fs.writeFileSync(file, (await wc.capturePage()).toPNG()); delete probe.captureError; break; } catch (e) {
        probe.captureError = e.message;
        await new Promise((r) => setTimeout(r, 1000));
      }
    }
    report.push({ url, blocked: tab.blocked, screenshot: file, ...probe });
  }
  if (argv.includes('--ui')) {
    const img = await w.ui.webContents.capturePage();
    fs.writeFileSync(path.join(out, 'toolbar.png'), img.toPNG());
  }
  fs.writeFileSync(path.join(out, 'report.json'), JSON.stringify(report, null, 2));
  log('SELFTEST', JSON.stringify(report, null, 2));
  app.exit(0);
}

// ---------------------------------------------------------------- boot
const single = SELFTEST || app.requestSingleInstanceLock();
if (!single) app.quit();
app.on('second-instance', (_e, args) => {
  const url = args.find((a) => /^https?:\/\//.test(a));
  const w = [...windows].find((x) => !x.incognito && !x.agent);
  if (w) { if (url) w.createTab(url); w.win.focus(); } else if (store) openWindow(store.defaultId, url ? { urls: [url] } : {});
});

app.whenReady().then(async () => {
  store = new Store(app.getPath('userData'));
  history = new History(store);
  if (SELFTEST && argv.includes('--fresh')) {
    try { fs.rmSync(path.join(app.getPath('userData'), 'engine.bin')); } catch { /* none */ }
  }
  await adblock.init();
  await startControl();
  if (SELFTEST) { selftest().catch((e) => { log('SELFTEST FAILED', e); app.exit(1); }); return; }
  const start = argv.filter((a) => /^https?:\/\//.test(a));
  for (const id of store.leftoverPending) {
    session.fromPartition(`persist:profile-${id}`).clearStorageData().catch(() => {});
    fs.rmSync(store.file('profiles', id), { recursive: true, force: true });
  }
  if (store.leftoverPending.length) store.saveProfiles();
  const profileArg = argValue('profile');
  const profile = store.profile(profileArg) ? profileArg : store.startProfile().id;
  const last = store.settings.restoreTabs ? store.profileData(profile).lastTabs : [];
  openWindow(profile, { urls: start.length ? start : (last.length ? last : null) });
});

app.on('web-contents-created', (_e, wc) => {
  // mailto:/tel: links go to the system; any other app scheme is ignored.
  // Web pages may not open or embed the internal adfree:// pages.
  wc.on('will-frame-navigate', (e) => {
    if (/^adfree:/i.test(e.url) && (!e.isMainFrame || !/^adfree:/i.test(wc.getURL()))) e.preventDefault();
  });
  wc.on('will-navigate', (e, url) => {
    if (/^(https?|file|about|data|blob|adfree):/i.test(url)) return;
    e.preventDefault();
    if (/^(mailto|tel):/i.test(url)) shell.openExternal(url);
  });
});

app.on('before-quit', () => { for (const w of windows) w.saveSession(); history?.flush(); store?.flush(); control?.stop(); });
app.on('window-all-closed', () => { history?.flush(); store?.flush(); app.quit(); });
