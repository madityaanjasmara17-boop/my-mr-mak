(function () {
  if (window.__afYT) return;
  try { Object.defineProperty(window, '__afYT', { value: true, enumerable: false }); } catch (e) { return; }
  var AD_KEYS = ['adPlacements', 'adSlots', 'playerAds', 'adBreakHeartbeatParams', 'adBreakParams'];
  function strip(o) { if (!o || typeof o !== 'object') return; for (var i = 0; i < AD_KEYS.length; i++) if (AD_KEYS[i] in o) delete o[AD_KEYS[i]]; }
  function prune(d) {
    try {
      if (Array.isArray(d)) { d.forEach(prune); return d; }
      if (!d || typeof d !== 'object') return d;
      strip(d);
      if (d.playerResponse) strip(d.playerResponse);
      if (d.response && d.response.playerResponse) strip(d.response.playerResponse);
    } catch (e) { }
    return d;
  }
  function hook(owner, name, handler) {
    var orig = owner[name];
    if (typeof orig !== 'function') return;
    var desc = Object.getOwnPropertyDescriptor(owner, name) || { writable: true, configurable: true };
    desc.value = new Proxy(orig, { apply: handler });
    try { Object.defineProperty(owner, name, desc); } catch (e) { }
  }
  hook(JSON, 'parse', function (t, s, a) { return prune(Reflect.apply(t, s, a)); });
  if (window.Response) hook(Response.prototype, 'json', function (t, s, a) { return Reflect.apply(t, s, a).then(prune); });
  ['ytInitialPlayerResponse'].forEach(function (name) {
    var value = window[name] ? prune(window[name]) : undefined;
    try {
      Object.defineProperty(window, name, { configurable: true, enumerable: true, get: function () { return value; }, set: function (v) { value = prune(v); } });
    } catch (e) { }
  });

  var saved = new WeakMap();
  var SKIP = '.ytp-skip-ad-button, .ytp-ad-skip-button, .ytp-ad-skip-button-modern, .ytp-ad-skip-button-container button, .ytm-skip-ad-button, button.ytp-ad-skip-button-slot';
  function tick() {
    var player = document.querySelector('#movie_player, .html5-video-player');
    if (player) {
      var video = player.querySelector('video');
      var ad = player.classList.contains('ad-showing') || player.classList.contains('ad-interrupting');
      if (video && ad) {
        if (!saved.has(video)) saved.set(video, { muted: video.muted, rate: video.playbackRate });
        video.muted = true;
        if (isFinite(video.duration) && video.duration > 0.5 && video.currentTime < video.duration - 0.3) video.currentTime = video.duration - 0.1;
        else if (video.playbackRate < 16) video.playbackRate = 16;
        document.querySelectorAll(SKIP).forEach(function (b) { b.click(); });
      } else if (video && saved.has(video)) {
        var s = saved.get(video);
        saved.delete(video);
        video.muted = s.muted;
        video.playbackRate = s.rate;
      }
    }
    var wall = document.querySelector('ytd-enforcement-message-view-model, ytm-enforcement-message-view-model');
    if (wall) {
      (wall.closest('tp-yt-paper-dialog, bottom-sheet-container, ytm-popup-container') || wall).remove();
      document.querySelectorAll('tp-yt-iron-overlay-backdrop').forEach(function (n) { n.remove(); });
      var v = document.querySelector('video');
      if (v && v.paused) v.play().catch(function () {});
    }
  }
  setInterval(tick, 250);
  var pending = false;
  function soon() { if (pending) return; pending = true; setTimeout(function () { pending = false; tick(); }, 30); }
  (function watch() {
    if (!document.documentElement) return setTimeout(watch, 50);
    new MutationObserver(soon).observe(document.documentElement, { subtree: true, attributes: true, attributeFilter: ['class'], childList: true });
  })();
})();
