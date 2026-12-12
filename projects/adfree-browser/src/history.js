'use strict';
// Browsing history and typed searches per profile, for the suggestions under
// the address bar. Same ranking as the Android version (History.java).
// Stored in profiles/<id>/history.json. Incognito windows never record.

const fs = require('node:fs');
const path = require('node:path');

const norm = (s) => String(s).trim().replace(/\s+/g, ' ').toLowerCase();
const bare = (url) => String(url).replace(/^https?:\/\//i, '').replace(/^www\./, '').replace(/\/$/, '');

/** The query of a search results page (Google, Bing, Brave, DuckDuckGo), or null. */
function searchQuery(url) {
  try {
    const u = new URL(url);
    const h = u.hostname;
    const p = u.pathname;
    const engine = (/(^|\.)google\.[a-z.]+$/.test(h) && p.startsWith('/search'))
      || (h.endsWith('bing.com') && p.startsWith('/search'))
      || (h === 'search.brave.com' && p.startsWith('/search'))
      || (h.endsWith('duckduckgo.com') && p === '/');
    const q = engine ? (u.searchParams.get('q') || '').trim() : '';
    return q || null;
  } catch { return null; }
}

function match(q, main, title) {
  if (!q) return 1;
  if (main.startsWith(q)) return 6;
  const i = main.indexOf(q);
  // A word start, but not the ".com" / ".id" ending of a site name.
  const tld = i > 0 && main[i - 1] === '.' && /^[a-z]{2,6}(\/|$)/.test(main.slice(i));
  if (i > 0 && !/[a-z0-9]/i.test(main[i - 1]) && !tld) return 4;
  if (title) {
    if (title.startsWith(q)) return 3.5;
    const j = title.indexOf(q);
    if (j > 0 && !/[a-z0-9]/i.test(title[j - 1])) return 3;
  }
  if (i > 0) return 2;
  if (title && title.includes(q)) return 1.5;
  const all = `${main} ${title || ''}`;
  return q.split(' ').every((w) => all.includes(w)) ? 1 : 0;
}

const rank = (it, now) => (1 + Math.log(1 + it.n)) / (1 + Math.max(0, (now - it.l) / 86400000) / 7);

class History {
  constructor(store) {
    this.store = store;
    this.cache = new Map();
  }

  file(id) { return this.store.file('profiles', id, 'history.json'); }

  data(id) {
    if (!this.cache.has(id)) {
      let d = { pages: [], searches: [] };
      try { d = { ...d, ...JSON.parse(fs.readFileSync(this.file(id), 'utf8')) }; } catch { /* new */ }
      this.cache.set(id, {
        pages: new Map(d.pages.map((x) => [x.u, x])),
        searches: new Map(d.searches.map((x) => [norm(x.q), x])),
      });
    }
    return this.cache.get(id);
  }

  save(id) {
    const file = this.file(id);
    this.store.writeLater(file, () => {
      const d = this.data(id);
      return { pages: [...d.pages.values()], searches: [...d.searches.values()] };
    });
  }

  /** Writes every loaded history now (before quit, ahead of Store.flush which drops pending writes). */
  flush() {
    for (const [id, d] of this.cache) {
      try {
        fs.mkdirSync(path.dirname(this.file(id)), { recursive: true });
        fs.writeFileSync(this.file(id), JSON.stringify({ pages: [...d.pages.values()], searches: [...d.searches.values()] }));
      } catch { /* profile removed */ }
    }
  }

  visit(id, url, title) {
    if (!/^https?:\/\//i.test(url || '')) return;
    const q = searchQuery(url);
    if (q) { this.search(id, q); return; }
    if (/^https?:\/\/(www\.)?google\.[a-z.]+\/sorry\//i.test(url)) return; // Google's robot check
    const d = this.data(id);
    const now = Date.now();
    const it = d.pages.get(url) || { u: url, t: '', n: 0, l: now };
    d.pages.delete(url);
    if (now - it.l > 60000 || it.n === 0) it.n += 1; // a reload within a minute is not a new visit
    it.l = now;
    if (title) it.t = title;
    d.pages.set(url, it);
    this.save(id);
  }

  title(id, url, title) {
    const it = this.data(id).pages.get(url);
    if (it && title && it.t !== title) { it.t = title; this.save(id); }
  }

  search(id, q) {
    const k = norm(q);
    if (!k) return;
    const d = this.data(id);
    const now = Date.now();
    const it = d.searches.get(k) || { q: q.trim(), n: 0, l: now };
    d.searches.delete(k);
    if (now - it.l > 5000 || it.n === 0) it.n += 1;
    it.l = now;
    d.searches.set(k, it);
    this.save(id);
  }

  remove(id, search, key) {
    const d = this.data(id);
    if (search) d.searches.delete(norm(key)); else d.pages.delete(key);
    this.save(id);
  }

  clear(id) {
    this.cache.set(id, { pages: new Map(), searches: new Map() });
    fs.rmSync(this.file(id), { force: true });
  }

  /** Matches for the typed text, best first. Empty text: most recent first. */
  suggest(id, text) {
    const q = norm(text);
    const min = q && q.length < 3 ? 2.5 : 0; // one or two letters: start of a word only
    const d = this.data(id);
    const now = Date.now();
    const out = [];
    for (const it of d.searches.values()) {
      const k = norm(it.q);
      const m = match(q, k, null);
      if (m > min && k !== q) out.push({ search: true, key: it.q, title: '', last: it.l, score: m * rank(it, now) * 1.15 });
    }
    for (const it of d.pages.values()) {
      const m = match(q, bare(it.u).toLowerCase(), it.t ? it.t.toLowerCase() : null);
      if (m > min) out.push({ search: false, key: it.u, title: it.t || '', host: bare(it.u), last: it.l, score: m * rank(it, now) });
    }
    out.sort(q ? (a, b) => b.score - a.score : (a, b) => b.last - a.last);
    return out;
  }
}

module.exports = { History, bare };
