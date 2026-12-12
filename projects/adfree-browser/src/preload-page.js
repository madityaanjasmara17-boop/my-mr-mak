'use strict';
// Runs in every frame of every tab before the page's own scripts. Sandboxed
// preloads cannot require local files, so everything lives in this one file.
//
// YouTube: a guard is placed in the page's own JavaScript world synchronously
// (contextBridge.executeInMainWorld), early enough to catch the player data
// embedded in the HTML. It leaves no globals, DOM nodes or <style> tags.
//
// Internal pages (adfree://home, adfree://settings) get a small API.

const { contextBridge, ipcRenderer } = require('electron');

const YT_HOST = /(^|\.)(youtube\.com|youtube-nocookie\.com)$/;

function youtubeGuard(opts) {
  const AD_KEYS = ['adPlacements', 'adSlots', 'playerAds'];

  // Hooks are Proxies of the real functions: same name, length and prototype.
  const hook = (owner, name, handler) => {
    const original = owner[name];
    if (typeof original !== 'function') return;
    const desc = Object.getOwnPropertyDescriptor(owner, name);
    Object.defineProperty(owner, name, { ...desc, value: new Proxy(original, { apply: handler }) });
  };

  const strip = (o) => {
    if (!o || typeof o !== 'object') return;
    for (const k of AD_KEYS) if (k in o) delete o[k];
  };
  const prune = (data) => {
    try {
      if (Array.isArray(data)) { data.forEach(prune); return data; }
      if (!data || typeof data !== 'object') return data;
      strip(data);
      if (data.playerResponse) strip(data.playerResponse);
      if (data.response && data.response.playerResponse) strip(data.response.playerResponse);
    } catch { /* never break the page */ }
    return data;
  };

  if (opts.prune) {
    hook(JSON, 'parse', (target, self, args) => prune(Reflect.apply(target, self, args)));
    hook(Response.prototype, 'json', (target, self, args) => Reflect.apply(target, self, args).then(prune));
    let value;
    try {
      Object.defineProperty(window, 'ytInitialPlayerResponse', {
        configurable: true,
        enumerable: true,
        get: () => value,
        set: (v) => { value = prune(v); },
      });
    } catch { /* already defined */ }
  }

  // Fallback: an ad that still plays is muted and jumped to its end.
  const saved = new WeakMap();
  const SKIP = '.ytp-ad-skip-button-modern, .ytp-ad-skip-button, .ytp-skip-ad-button';
  const onScreen = (el) => {
    const r = el.getBoundingClientRect();
    return r.width > 4 && r.height > 4;
  };

  // An ad whose media request was refused never loads: the player stays in
  // "ad-showing" behind a black picture at 0:00 / 0:00 and waits for an ad
  // that will never arrive, so the video never starts. Nothing in the player
  // ends that state on its own. Jumping to video.duration - 0.1 is no help
  // either: with SABR the same <video> element already holds the real video,
  // so that seek would land at the end of the content instead of the ad.
  const AD_MAX_SECONDS = 180; // longer than any real in-stream ad
  const deadAdKey = () => `adfree-deadad:${location.pathname}${location.search}`;
  const deadAdTries = () => { try { return Number(sessionStorage.getItem(deadAdKey()) || 0); } catch { return 0; } };
  const setDeadAdTries = (n) => { try { sessionStorage.setItem(deadAdKey(), String(n)); } catch { /* ignore */ } };

  // loadVideoById restarts the player without reloading the page (and without
  // losing the page), which clears the dead ad. The page reload is the backup.
  // resuming keeps the place in the video when a mid-roll ad was the dead one.
  const restartPlayer = (resuming) => {
    const player = document.querySelector('#movie_player, .html5-video-player');
    const id = (/[?&]v=([\w-]{11})/.exec(location.search) || [])[1];
    if (!player || !id || typeof player.loadVideoById !== 'function') return false;
    try { if (resuming > 1) player.loadVideoById(id, resuming); else player.loadVideoById(id); return true; } catch { return false; }
  };

  // Restarting the video is the player's own way back to the content, and it
  // keeps the page. Only a second dead ad on the same page reloads, so the
  // first one never costs the page.
  const escapeDeadAd = (resumeAt = 0) => {
    const tries = deadAdTries();
    setDeadAdTries(tries + 1);
    if (tries === 0) { restartPlayer(resumeAt); return; }
    if (tries === 1) location.reload();
  };

  let stuckAdSince = 0;
  let clearedFor = '';
  let lastGoodTime = 0;

  const tick = () => {
    const player = document.querySelector('#movie_player, .html5-video-player');
    if (player) {
      const video = player.querySelector('video');
      const ad = player.classList.contains('ad-showing') || player.classList.contains('ad-interrupting');
      if (video && ad) {
        if (!saved.has(video)) saved.set(video, { muted: video.muted, rate: video.playbackRate });
        video.muted = true;
        // Only seek when the length proves it is the ad: with SABR the same
        // element carries the real video, and seeking that would skip content.
        const adLength = Number.isFinite(video.duration) && video.duration > 0.5 && video.duration <= AD_MAX_SECONDS ? video.duration : 0;
        if (adLength && video.currentTime < adLength - 0.3) video.currentTime = adLength - 0.1;
        for (const b of document.querySelectorAll(SKIP)) if (onScreen(b)) b.click();
        // A playing ad moves its clock; one that was never delivered does not.
        // Three seconds with no length and no progress means it will never
        // arrive, so step out of it. A video the owner paused is left alone.
        if (video.paused) stuckAdSince = 0;
        else if (video.readyState === 0 || !(video.duration > 0)) {
          if (!stuckAdSince) stuckAdSince = Date.now();
          else if (Date.now() - stuckAdSince > 3000) {
            stuckAdSince = 0;
            escapeDeadAd(lastGoodTime);
            return;
          }
        } else stuckAdSince = 0;
      } else if (video && saved.has(video)) {
        const s = saved.get(video);
        saved.delete(video);
        video.muted = s.muted;
        video.playbackRate = s.rate;
        stuckAdSince = 0;
      }
      // Playback is healthy for this video: remember the place (so a dead
      // mid-roll ad can be stepped over without losing it) and let a later
      // stall recover twice again.
      if (video && !ad && video.currentTime > 1) {
        // +2 s: resuming exactly on the ad break would place the ad again.
        lastGoodTime = video.currentTime + 2;
        const u = location.pathname + location.search;
        if (clearedFor !== u) { clearedFor = u; setDeadAdTries(0); }
      }
    }
    // "Ad blockers are not allowed" dialog: remove it and resume playback.
    const wall = document.querySelector('ytd-enforcement-message-view-model');
    if (wall) {
      (wall.closest('tp-yt-paper-dialog') || wall).remove();
      document.querySelectorAll('tp-yt-iron-overlay-backdrop').forEach((n) => n.remove());
      const v = document.querySelector('#movie_player video');
      if (v && v.paused) v.play().catch(() => {});
    }
  };
  setInterval(tick, 250);

  // YouTube's segmented stream (SABR) sometimes gets stuck in a retry loop:
  // the server keeps answering "sabr.malformed_config", the player never
  // leaves 0:00 and shows "Experiencing interruptions?" forever. The player
  // does not recover on its own. Restarting the video in place fixes it
  // without losing the page; a reload is the backup. At most twice per video,
  // and never while an ad plays (the ad path above owns that state).
  let watchUrl = '';
  let watchAt = 0;
  const watchdog = () => {
    if (!/^\/(watch|embed)(\/|$)/.test(location.pathname)) { watchUrl = ''; return; }
    const url = location.pathname + location.search;
    const now = Date.now();
    if (url !== watchUrl) { watchUrl = url; watchAt = now + 8000; return; }
    if (now < watchAt) return;
    watchAt = now + 2000;
    const player = document.querySelector('#movie_player');
    const video = player && player.querySelector('video');
    if (!player || !video) return;
    if (video.currentTime > 1 || video.readyState >= 3) {
      try { sessionStorage.removeItem(`adfree-stall:${url}`); } catch { /* ignore */ }
      return;
    }
    let state = null;
    try { state = player.getPlayerState ? player.getPlayerState() : null; } catch { /* ignore */ }
    if (video.paused && state !== 3) return;
    const cls = typeof player.className === 'string' ? player.className : '';
    if (/ad-showing|ad-interrupting/.test(cls)) return;
    let res = null;
    try { res = player.getPlayerResponse ? player.getPlayerResponse() : null; } catch { /* ignore */ }
    if (res && res.videoDetails && res.videoDetails.isLive) return;
    let stats = null;
    try { stats = player.getStatsForNerds ? player.getStatsForNerds() : null; } catch { /* ignore */ }
    const stuck = stats
      ? stats.buffer_health_seconds === '0.00 s' && stats.resolution === '0x0'
      : video.readyState === 0;
    if (!stuck) return;
    try {
      const key = `adfree-stall:${url}`;
      const tries = Number(sessionStorage.getItem(key) || 0);
      if (tries >= 2) return;
      sessionStorage.setItem(key, String(tries + 1));
      if (tries === 0 && restartPlayer(0)) return;
      location.reload();
    } catch { /* ignore */ }
  };
  setInterval(watchdog, 2000);
  let pending = false;
  const soon = () => {
    if (pending) return;
    pending = true;
    setTimeout(() => { pending = false; tick(); }, 30);
  };
  const watch = () => {
    if (!document.documentElement) return setTimeout(watch, 50);
    new MutationObserver(soon).observe(document.documentElement, {
      subtree: true, attributes: true, attributeFilter: ['class'], childList: true,
    });
  };
  watch();
}

// Passkeys / security keys off (default): a site asking for one would open
// the Windows Security "Making sure it's you" window every time. Without
// WebAuthn, sites such as Google simply offer the password instead.
function noPasskeys() {
  try { delete window.PublicKeyCredential; } catch { /* ignore */ }
  try { Object.defineProperty(window, 'PublicKeyCredential', { value: undefined, configurable: true, writable: true }); } catch { /* ignore */ }
  const creds = navigator.credentials;
  if (!creds) return;
  for (const name of ['get', 'create']) {
    const original = creds[name];
    if (typeof original !== 'function') continue;
    const wrapped = new Proxy(original, {
      apply(target, self, args) {
        if (args[0] && args[0].publicKey) return Promise.reject(new DOMException('The operation is not supported.', 'NotSupportedError'));
        return Reflect.apply(target, self, args);
      },
    });
    try { Object.defineProperty(Object.getPrototypeOf(creds), name, { value: wrapped, configurable: true, writable: true }); } catch { /* ignore */ }
  }
}

// On Google's sign-in pages the page's JavaScript must agree with the Firefox
// identity sent in the request headers (see main.js).
function firefoxIdentity(ua) {
  const nav = Navigator.prototype;
  const set = (key, value) => { try { Object.defineProperty(nav, key, { get: () => value, configurable: true, enumerable: true }); } catch { /* ignore */ } };
  set('userAgent', ua);
  set('appVersion', '5.0 (Windows)');
  set('vendor', '');
  set('productSub', '20100101');
  set('oscpu', 'Windows NT 10.0; Win64; x64');
  set('buildID', '20181001000000');
  set('userAgentData', undefined);
  try { delete window.chrome; } catch { /* ignore */ }
}
const GOOGLE_SIGNIN = /^accounts\.(google|youtube)\.com$/;

// Fills in the parts of a real Chrome that Electron leaves out (window.chrome
// app/csi/loadTimes/runtime and the "Google Chrome" brand), on sign-in pages.
function chromeIdentity() {
  const major = (/Chrome\/(\d+)/.exec(navigator.userAgent) || [])[1] || '140';
  const full = (/Chrome\/([\d.]+)/.exec(navigator.userAgent) || [])[1] || `${major}.0.0.0`;
  const c = window.chrome || {};
  if (!c.app) {
    c.app = {
      isInstalled: false,
      InstallState: { DISABLED: 'disabled', INSTALLED: 'installed', NOT_INSTALLED: 'not_installed' },
      RunningState: { CANNOT_RUN: 'cannot_run', READY_TO_RUN: 'ready_to_run', RUNNING: 'running' },
      getDetails() { return null; },
      getIsInstalled() { return false; },
      runningState() { return 'cannot_run'; },
    };
  }
  if (!c.csi) c.csi = function csi() { return { startE: Math.round(performance.timeOrigin), onloadT: Date.now(), pageT: performance.now(), tran: 15 }; };
  if (!c.loadTimes) {
    c.loadTimes = function loadTimes() {
      const t = performance.timeOrigin / 1000;
      return {
        requestTime: t, startLoadTime: t, commitLoadTime: t + 0.05, finishDocumentLoadTime: t + 0.2, finishLoadTime: t + 0.3,
        firstPaintTime: t + 0.15, firstPaintAfterLoadTime: 0, navigationType: 'Other', wasFetchedViaSpdy: true,
        wasNpnNegotiated: true, npnNegotiatedProtocol: 'h2', wasAlternateProtocolAvailable: false, connectionInfo: 'h2',
      };
    };
  }
  if (!c.runtime) {
    c.runtime = {
      OnInstalledReason: { CHROME_UPDATE: 'chrome_update', INSTALL: 'install', SHARED_MODULE_UPDATE: 'shared_module_update', UPDATE: 'update' },
      OnRestartRequiredReason: { APP_UPDATE: 'app_update', OS_UPDATE: 'os_update', PERIODIC: 'periodic' },
      PlatformArch: { ARM: 'arm', ARM64: 'arm64', X86_32: 'x86-32', X86_64: 'x86-64' },
      PlatformOs: { ANDROID: 'android', CROS: 'cros', LINUX: 'linux', MAC: 'mac', WIN: 'win' },
      connect() { throw new TypeError('Error in invocation of runtime.connect'); },
      sendMessage() { throw new TypeError('Error in invocation of runtime.sendMessage'); },
    };
  }
  try { Object.defineProperty(window, 'chrome', { value: c, writable: true, configurable: true, enumerable: true }); } catch { /* ignore */ }
  const uad = navigator.userAgentData;
  if (uad) {
    const brands = [{ brand: 'Google Chrome', version: major }, { brand: 'Chromium', version: major }, { brand: 'Not_A Brand', version: '24' }];
    const fullList = [{ brand: 'Google Chrome', version: full }, { brand: 'Chromium', version: full }, { brand: 'Not_A Brand', version: '24.0.0.0' }];
    const proto = Object.getPrototypeOf(uad);
    try { Object.defineProperty(proto, 'brands', { get: () => brands, configurable: true }); } catch { /* ignore */ }
    const original = proto.getHighEntropyValues;
    if (typeof original === 'function') {
      try {
        Object.defineProperty(proto, 'getHighEntropyValues', {
          configurable: true,
          writable: true,
          value: new Proxy(original, {
            apply(target, self, args) {
              return Reflect.apply(target, self, args).then((v) => ({ ...v, brands, fullVersionList: fullList }));
            },
          }),
        });
      } catch { /* ignore */ }
    }
  }
}

if (location.protocol === 'adfree:') {
  contextBridge.exposeInMainWorld('adfree', {
    call: (method, ...args) => ipcRenderer.invoke('adfree:api', method, ...args),
    on: (channel, fn) => ipcRenderer.on(`adfree:${channel}`, (_e, data) => fn(data)),
  });
} else {
  let config = { enabled: true, ytPrune: true };
  try { config = ipcRenderer.sendSync('adfree:page-config', location.href) || config; } catch { /* default */ }
  if (GOOGLE_SIGNIN.test(location.hostname)) {
    try {
      if (config.signinMode === 'firefox' && config.firefoxUa) contextBridge.executeInMainWorld({ func: firefoxIdentity, args: [config.firefoxUa] });
      else if (config.signinMode === 'chrome') contextBridge.executeInMainWorld({ func: chromeIdentity });
    } catch { /* ignore */ }
  }
  if (!config.passkeys) {
    try { contextBridge.executeInMainWorld({ func: noPasskeys }); } catch { /* ignore */ }
  }
  if (config.enabled && YT_HOST.test(location.hostname)) {
    try {
      contextBridge.executeInMainWorld({ func: youtubeGuard, args: [{ prune: config.ytPrune !== false }] });
    } catch (e) {
      console.debug('adfree: youtube guard failed', e);
    }
  }
}
