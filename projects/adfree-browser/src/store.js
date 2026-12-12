'use strict';
// Profiles (one per account/email, as many as the user wants), global
// settings and per-profile data (bookmarks, shortcuts, background, last tabs).
// Every profile has its own browser storage, so each can stay signed in to a
// different Google (or any other) account at the same time.

const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');

const COLORS = ['#2f6fed', '#138a4b', '#c2410c', '#9333ea', '#db2777', '#0e7490', '#a16207', '#475569'];

const SEARCH_ENGINES = {
  google: { name: 'Google', url: 'https://www.google.com/search?q=' },
  duckduckgo: { name: 'DuckDuckGo', url: 'https://duckduckgo.com/?q=' },
  bing: { name: 'Bing', url: 'https://www.bing.com/search?q=' },
  brave: { name: 'Brave Search', url: 'https://search.brave.com/search?q=' },
};

function readJson(file, fallback) {
  try { return { ...fallback, ...JSON.parse(fs.readFileSync(file, 'utf8')) }; } catch { return { ...fallback }; }
}

class Store {
  constructor(root) {
    this.root = root;
    this.timers = new Map();
    this.settings = readJson(this.file('settings.json'), {
      allowlist: [], totalBlocked: 0, searchEngine: 'google', restoreTabs: true, ytPrune: true, startProfile: 'last', mcpEnabled: true,
    });
    const p = readJson(this.file('profiles.json'), { profiles: [], defaultId: null, lastId: null });
    this.profiles = p.profiles;
    this.defaultId = p.defaultId;
    this.lastId = p.lastId;
    // A profile made for "Tambahkan email" whose sign-in never finished.
    this.leftoverPending = this.profiles.filter((x) => x.pending).map((x) => x.id);
    this.profiles = this.profiles.filter((x) => !x.pending);
    if (!this.profiles.length) {
      const first = this.addProfile({ name: 'Profil 1', email: '' });
      this.defaultId = first.id;
      this.saveProfiles();
    }
    if (!this.profiles.some((x) => x.id === this.defaultId)) this.defaultId = this.profiles[0].id;
    this.data = new Map();
  }

  file(...parts) { return path.join(this.root, ...parts); }

  writeLater(file, getData) {
    clearTimeout(this.timers.get(file));
    this.timers.set(file, setTimeout(() => {
      this.timers.delete(file);
      fs.mkdirSync(path.dirname(file), { recursive: true });
      fs.writeFileSync(file, JSON.stringify(getData(), null, 2));
    }, 300));
  }

  flush() {
    for (const [file, t] of this.timers) { clearTimeout(t); this.timers.delete(file); }
    fs.writeFileSync(this.file('settings.json'), JSON.stringify(this.settings, null, 2));
    fs.writeFileSync(this.file('profiles.json'), JSON.stringify(this.profilesJson(), null, 2));
    for (const [id, d] of this.data) {
      fs.mkdirSync(this.file('profiles', id), { recursive: true });
      fs.writeFileSync(this.file('profiles', id, 'data.json'), JSON.stringify(d, null, 2));
    }
  }

  saveSettings() { this.writeLater(this.file('settings.json'), () => this.settings); }
  saveProfiles() { this.writeLater(this.file('profiles.json'), () => this.profilesJson()); }

  profilesJson() { return { profiles: this.profiles, defaultId: this.defaultId, lastId: this.lastId }; }

  /** Profile to open at start: the last one used, or the default one. */
  startProfile() {
    if (this.settings.startProfile !== 'default') {
      const last = this.profile(this.lastId);
      if (last && !last.pending) return last;
    }
    return this.defaultProfile();
  }

  setLast(id) {
    const p = this.profile(id);
    if (!p || p.pending || this.lastId === id) return;
    this.lastId = id;
    this.saveProfiles();
  }

  searchUrl() { return (SEARCH_ENGINES[this.settings.searchEngine] || SEARCH_ENGINES.google).url; }

  // ------------------------------------------------------------ profiles
  profile(id) { return this.profiles.find((p) => p.id === id); }
  defaultProfile() { return this.profile(this.defaultId) || this.profiles[0]; }

  addProfile({ name, email, color, pending }) {
    const p = {
      id: crypto.randomBytes(5).toString('hex'),
      name: String(name || '').trim() || `Profil ${this.profiles.length + 1}`,
      email: String(email || '').trim(),
      color: color || COLORS[this.profiles.length % COLORS.length],
      photo: '',
      created: new Date().toISOString(),
    };
    if (pending) p.pending = true;
    this.profiles.push(p);
    this.saveProfiles();
    return p;
  }

  updateProfile(id, patch) {
    const p = this.profile(id);
    if (!p) throw new Error('Profil tidak ditemukan');
    if (typeof patch.name === 'string' && patch.name.trim() !== p.name) p.nameLocked = true;
    for (const k of ['name', 'email', 'color']) if (typeof patch[k] === 'string') p[k] = patch[k].trim();
    if (!p.name) { p.name = 'Tanpa nama'; p.nameLocked = false; }
    this.saveProfiles();
    return p;
  }

  /**
   * The Google account signed in to a profile: its email becomes the
   * profile's email and its name the profile's name (unless the user renamed
   * the profile by hand).
   */
  setAccount(id, account) {
    const p = this.profile(id);
    if (!p) return null;
    const before = JSON.stringify(p);
    p.email = account.email;
    if (!p.nameLocked && account.name) p.name = account.name;
    p.photo = account.photo || '';
    p.accounts = account.all || [account.email];
    delete p.pending;
    if (JSON.stringify(p) === before) return null;
    this.saveProfiles();
    return p;
  }

  removeProfile(id) {
    if (this.profiles.filter((p) => !p.pending).length <= 1 && !this.profile(id)?.pending) throw new Error('Harus ada minimal satu profil.');
    this.profiles = this.profiles.filter((p) => p.id !== id);
    if (this.defaultId === id) this.defaultId = (this.profiles.find((p) => !p.pending) || this.profiles[0]).id;
    if (this.lastId === id) this.lastId = null;
    this.data.delete(id);
    fs.rmSync(this.file('profiles', id), { recursive: true, force: true });
    this.saveProfiles();
  }

  setDefault(id) {
    if (!this.profile(id)) throw new Error('Profil tidak ditemukan');
    this.defaultId = id;
    this.saveProfiles();
  }

  // ------------------------------------------------------------ per-profile data
  profileData(id) {
    if (!this.data.has(id)) {
      this.data.set(id, readJson(this.file('profiles', id, 'data.json'), {
        bookmarks: [],
        shortcuts: [
          { title: 'YouTube', url: 'https://www.youtube.com/' },
          { title: 'Google', url: 'https://www.google.com/' },
          { title: 'Gmail', url: 'https://mail.google.com/' },
        ],
        background: { type: 'gradient', gradient: 0, file: '', dim: 25, blur: 0 },
        lastTabs: [],
      }));
    }
    return this.data.get(id);
  }

  saveData(id) { this.writeLater(this.file('profiles', id, 'data.json'), () => this.profileData(id)); }
  mediaDir(id) { return this.file('profiles', id, 'media'); }
}

module.exports = { Store, COLORS, SEARCH_ENGINES };
