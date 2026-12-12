'use strict';
// Ad blocking engine: Ghostery's open-source filter engine with uBlock Origin,
// EasyList and Indonesian (ABPindo) lists.
//
// Staying unnoticed by anti-adblock scripts:
//  - ad scripts are redirected to harmless stand-ins (uBO redirect resources)
//    instead of failing, so "did adsbygoogle.js load?" checks pass;
//  - first-party "bait" files (site.com/ads.js) that only a generic pattern
//    matches are allowed: real ads come from third-party ad servers;
//  - generic hiding rules make elements invisible with opacity instead of
//    display:none, so bait elements keep their size (offsetHeight checks);
//  - all CSS is added as a user stylesheet the page cannot read;
//  - uBO's anti-adblock scriptlets defuse the known detector scripts.

const fs = require('node:fs');
const path = require('node:path');
const http = require('node:http');
const { app, ipcMain } = require('electron');
const { parse } = require('tldts-experimental');
const {
  ElectronBlocker,
  fetchResources,
  fromElectronDetails,
  fullLists,
  Request,
} = require('@ghostery/adblocker-electron');

const GHOSTERY_PRELOAD = path.resolve(require.resolve('@ghostery/adblocker-electron-preload'));

// uBO quick-fixes is updated several times a week with the newest YouTube and
// anti-adblock fixes, so it is read live from uBO's own site.
const EXTRA_LISTS = [
  'https://ublockorigin.github.io/uAssets/filters/quick-fixes.txt',
  'https://raw.githubusercontent.com/ABPindo/indonesianadblockrules/master/subscriptions/abpindo.txt',
];

const REFRESH_MS = 12 * 60 * 60 * 1000;

const ENGINE_CONFIG = {
  enableCompression: true,
  enableMutationObserver: true,
  loadCosmeticFilters: true,
  loadNetworkFilters: true,
  loadExtendedSelectors: true,
  loadGenericCosmeticsFilters: true,
  guessRequestTypeFromUrl: true,
};

const cachePath = () => path.join(app.getPath('userData'), 'engine.bin');

async function fetchText(url) {
  const res = await fetch(url);
  if (!res.ok) throw new Error(`HTTP ${res.status}`);
  return res.text();
}

async function buildEngine(log) {
  const urls = [...fullLists, ...EXTRA_LISTS];
  log(`building filter engine from ${urls.length} lists`);
  const texts = await Promise.all(urls.map((u) => fetchText(u).catch((e) => {
    log(`skip list ${u}: ${e.message}`);
    return '';
  })));
  const resources = await fetchResources(fetch);
  const engine = ElectronBlocker.parse(texts.join('\n'), ENGINE_CONFIG);
  engine.updateResources(resources, String(resources.length));
  await fs.promises.writeFile(cachePath(), engine.serialize());
  log('filter engine built and cached');
  return engine;
}

async function loadEngine(log) {
  try {
    const engine = ElectronBlocker.deserialize(new Uint8Array(await fs.promises.readFile(cachePath())));
    log('filter engine loaded from cache');
    return engine;
  } catch {
    return buildEngine(log);
  }
}

function cacheAge() {
  try { return Date.now() - fs.statSync(cachePath()).mtimeMs; } catch { return Infinity; }
}

// Chromium refuses to follow a redirect to a data: URL, so stand-in
// resources are served from a tiny local HTTP server instead.
const BLANK_PNG = Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAYAAABytg0kAAAAC0lEQVR4nGNgQAcAABIAAXfx+gAAAAAASUVORK5CYII=', 'base64');

class StandIns {
  constructor() {
    this.items = new Map([
      ['blank.png', { type: 'image/png', body: BLANK_PNG }],
      ['noop.js', { type: 'text/javascript', body: Buffer.alloc(0) }],
    ]);
    this.base = '';
  }

  start() {
    return new Promise((resolve) => {
      this.server = http.createServer((req, res) => {
        const item = this.items.get(decodeURIComponent((req.url || '').split('?')[0].replace('/r/', '')));
        const origin = req.headers.origin;
        const headers = {
          'Access-Control-Allow-Origin': origin || '*',
          'Access-Control-Allow-Private-Network': 'true',
          'Cache-Control': 'public, max-age=86400',
          Vary: 'Origin',
        };
        if (origin) headers['Access-Control-Allow-Credentials'] = 'true';
        if (req.method === 'OPTIONS') {
          headers['Access-Control-Allow-Methods'] = req.headers['access-control-request-method'] || 'GET';
          if (req.headers['access-control-request-headers']) headers['Access-Control-Allow-Headers'] = req.headers['access-control-request-headers'];
          res.writeHead(204, headers);
          res.end();
          return;
        }
        if (!item) { res.writeHead(404, headers); res.end(); return; }
        res.writeHead(200, { ...headers, 'Content-Type': item.type, 'Content-Length': item.body.length });
        res.end(req.method === 'HEAD' ? undefined : item.body);
      });
      this.server.listen(0, '127.0.0.1', () => {
        this.origin = `http://127.0.0.1:${this.server.address().port}`;
        this.base = `${this.origin}/r/`;
        resolve();
      });
    });
  }

  url(name) { return this.base + name; }

  /** A uBO redirect resource (e.g. googlesyndication_adsbygoogle.js). */
  forRedirect(redirect) {
    const name = redirect.filename || 'noop.js';
    if (!this.items.has(name)) {
      const [type, enc] = String(redirect.contentType || 'text/plain').split(';');
      const body = enc === 'base64' ? Buffer.from(redirect.body || '', 'base64') : Buffer.from(redirect.body || '', 'utf8');
      this.items.set(name, { type, body });
    }
    return this.url(name);
  }
}

const CSP_DIRECTIVES = new Set([
  'default-src', 'script-src', 'script-src-elem', 'img-src', 'connect-src', 'media-src', 'frame-src', 'style-src', 'style-src-elem',
]);

// YouTube's own playback telemetry must always go through. When these beacons
// fail, YouTube decides the connection is broken: it holds the video at 0:00
// with "Experiencing interruptions?" and starts it only after a long retry.
// They carry no ads. (Tested: blocking them stalls playback 15-25 s or longer;
// letting them load starts the same videos in 2-5 s.)
const YT_TELEMETRY = /^https:\/\/(?:www|m)\.youtube\.com\/(?:api\/stats\/qoe|ptracking|youtubei\/v1\/log_event)(?:[/?]|$)/;

const HIDE = /display\s*:\s*none\s*!important/g;
const stealthHide = (css) => css.replace(HIDE, 'opacity: 0 !important; pointer-events: none !important');

/**
 * hooks.isAllowed(pageUrl) -> true when the user turned blocking off for that site.
 * hooks.onBlocked(webContentsId, url) -> counts blocked requests per tab.
 * hooks.pageUrlFor(webContentsId) -> top-level URL of the tab that made a request.
 */
class AdBlock {
  constructor(log, hooks) {
    this.log = log;
    this.hooks = hooks;
    this.engine = null;
    this.sessions = new WeakSet();
    this.standIns = new StandIns();
    // Tabs whose page CSP ignores host allow-lists for scripts ('strict-dynamic'):
    // a script stand-in would be refused there, so scripts are just cancelled.
    this.strictCsp = new Map();
  }

  async init() {
    await this.standIns.start();
    this.engine = await loadEngine(this.log);
    if (cacheAge() > REFRESH_MS) this.refresh();
    setInterval(() => this.refresh(), REFRESH_MS).unref?.();

    ipcMain.handle('@ghostery/adblocker/inject-cosmetic-filters', (event, url, msg) => {
      if (!this.engine || this.hooks.isAllowed(event.sender.getURL())) return;
      try { this.injectCosmetics(event, url, msg); } catch (e) { this.log('cosmetics', e.message); }
    });
    ipcMain.handle('@ghostery/adblocker/is-mutation-observer-enabled', () => true);
  }

  async refresh() {
    try { this.engine = await buildEngine(this.log); } catch (e) { this.log(`refresh failed: ${e.message}`); }
  }

  /** Would loading this URL as a frame be blocked? Used to stop ad pop-ups. */
  isAdUrl(url, sourceUrl) {
    if (!this.engine) return false;
    const { match, redirect } = this.engine.match(Request.fromRawDetails({ url, sourceUrl, type: 'sub_frame' }));
    return Boolean(match || redirect);
  }

  injectCosmetics(event, url, msg) {
    const parsed = parse(url);
    const base = {
      domain: parsed.domain || '',
      hostname: parsed.hostname || '',
      url,
      classes: msg?.classes,
      hrefs: msg?.hrefs,
      ids: msg?.ids,
      getExtendedRules: false,
      callerContext: { frameId: event.frameId, processId: event.processId, lifecycle: msg?.lifecycle },
    };
    const css = [];
    const scripts = [];
    if (msg === undefined) {
      // Site-specific rules: hidden for real, plus the scriptlets.
      const site = this.engine.getCosmeticsFilters({
        ...base, getBaseRules: false, getInjectionRules: true, getRulesFromHostname: true, getRulesFromDOM: false,
      });
      if (site.active === false) return;
      css.push(site.styles);
      scripts.push(...site.scripts);
      // Generic rules: invisible but keep their size.
      const generic = this.engine.getCosmeticsFilters({
        ...base, getBaseRules: true, getInjectionRules: false, getRulesFromHostname: false, getRulesFromDOM: false,
      });
      css.push(stealthHide(generic.styles));
    } else {
      const dom = this.engine.getCosmeticsFilters({
        ...base, getBaseRules: false, getInjectionRules: false, getRulesFromHostname: false, getRulesFromDOM: true,
      });
      if (dom.active === false) return;
      css.push(stealthHide(dom.styles));
    }
    const styles = css.filter(Boolean).join('\n');
    if (styles) event.sender.insertCSS(styles, { cssOrigin: 'user' }).catch(() => {});
    const frame = event.senderFrame;
    for (const script of scripts) {
      // A block keeps each scriptlet's top-level names private, so two
      // scriptlets never clash ("Identifier has already been declared").
      (frame || event.sender).executeJavaScript(`{\n${script}\n}`, true).catch(() => {});
    }
  }

  attach(session) {
    if (this.sessions.has(session)) return;
    this.sessions.add(session);
    session.registerPreloadScript({ type: 'frame', filePath: GHOSTERY_PRELOAD });

    session.webRequest.onBeforeRequest({ urls: ['<all_urls>'] }, (details, callback) => {
      const engine = this.engine;
      if (!engine || details.resourceType === 'mainFrame' || !/^(https?|wss?):/.test(details.url)) return callback({});
      if (details.url.startsWith(this.standIns.base)) return callback({});
      if (YT_TELEMETRY.test(details.url)) return callback({});
      const pageUrl = this.hooks.pageUrlFor(details.webContentsId) || details.referrer;
      if (this.hooks.isAllowed(pageUrl)) return callback({});
      const req = Request.fromRawDetails({
        requestId: `${details.id}`,
        url: details.url,
        sourceUrl: details.referrer || pageUrl,
        tabId: details.webContentsId,
        type: details.resourceType || 'other',
      });
      if (req.type === 'other') req.guessTypeOfRequest();
      const { redirect, match, filter } = engine.match(req);
      const strict = this.strictCsp.get(details.webContentsId);
      if (redirect) {
        this.hooks.onBlocked(details.webContentsId, details.url);
        if (strict && req.type === 'script') return callback({ cancel: true });
        return callback({ redirectURL: this.standIns.forRedirect(redirect) });
      }
      if (match) {
        const bait = !req.isThirdParty && filter && !filter.isHostnameAnchor() && !filter.hasDomains();
        if (bait) return callback({});
        this.hooks.onBlocked(details.webContentsId, details.url);
        // Instead of a failed load (which detectors watch for), images get an
        // invisible 2x2 picture and scripts an empty script that "loads" fine.
        if (req.type === 'image') return callback({ redirectURL: this.standIns.url('blank.png') });
        if (req.type === 'script' && !strict) return callback({ redirectURL: this.standIns.url('noop.js') });
        return callback({ cancel: true });
      }
      callback({});
    });

    session.webRequest.onHeadersReceived({ urls: ['<all_urls>'] }, (details, callback) => {
      if (!this.engine) return callback({});
      if (details.resourceType !== 'mainFrame' && details.resourceType !== 'subFrame') return callback({});
      if (this.hooks.isAllowed(details.url)) return callback({});
      const headers = { ...(details.responseHeaders || {}) };
      let changed = false;
      if (details.resourceType === 'mainFrame') {
        const all = Object.entries(headers).filter(([n]) => n.toLowerCase() === 'content-security-policy').flatMap(([, v]) => v).join(';');
        this.strictCsp.set(details.webContentsId, /'strict-dynamic'/i.test(all));
      }
      let cspKey = null;
      for (const name of Object.keys(headers)) {
        const lower = name.toLowerCase();
        if (lower === 'content-security-policy' || lower === 'content-security-policy-report-only') {
          // Let the page load our stand-ins, so no CSP violation (and no
          // violation report to the site) ever happens.
          headers[name] = headers[name].map((v) => this.patchCsp(v));
          changed = true;
          if (lower === 'content-security-policy') cspKey = name;
        }
      }
      const extra = this.engine.getCSPDirectives(fromElectronDetails(details));
      if (extra) {
        if (cspKey) headers[cspKey] = [...headers[cspKey], extra];
        else headers['Content-Security-Policy'] = [extra];
        changed = true;
      }
      callback(changed ? { responseHeaders: headers } : {});
    });
  }

  patchCsp(value) {
    const origin = this.standIns.origin;
    if (!origin) return value;
    return value.split(';').map((d) => {
      const name = d.trim().split(/\s+/)[0]?.toLowerCase();
      return CSP_DIRECTIVES.has(name) ? `${d} ${origin}` : d;
    }).join(';');
  }
}

module.exports = { AdBlock };
