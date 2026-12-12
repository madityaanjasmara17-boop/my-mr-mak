'use strict';
const $ = (id) => document.getElementById(id);
const B = window.browser;
const address = $('address');
let editing = false;

const SPEAKER = '<svg viewBox="0 0 16 16"><path d="M2.5 6h2.5L8.5 3v10L5 10H2.5zM11 5.5a3.5 3.5 0 0 1 0 5M12.8 3.8a6 6 0 0 1 0 8.4"/></svg>';
const MUTED = '<svg viewBox="0 0 16 16"><path d="M2.5 6h2.5L8.5 3v10L5 10H2.5zM11 6l3.5 4M14.5 6 11 10"/></svg>';

const anchor = (el) => {
  const r = el.getBoundingClientRect();
  return { x: r.left, y: r.bottom + 2 };
};

function tabEl(t) {
  const el = document.createElement('div');
  el.className = `tab${t.active ? ' active' : ''}`;
  el.title = t.title;
  let icon;
  if (t.loading) { icon = document.createElement('span'); icon.className = 'spin'; }
  else if (t.favicon) {
    icon = document.createElement('img');
    icon.src = t.favicon;
    icon.onerror = () => icon.replaceWith(Object.assign(document.createElement('span'), { className: 'dot' }));
  } else { icon = document.createElement('span'); icon.className = 'dot'; }
  const title = document.createElement('span');
  title.className = 'title';
  title.textContent = t.title || 'Tab baru';
  el.append(icon, title);
  if (t.audible || t.muted) {
    const audio = document.createElement('button');
    audio.className = 'audio';
    audio.title = t.muted ? 'Bunyikan tab' : 'Bisukan tab';
    audio.innerHTML = t.muted ? MUTED : SPEAKER;
    audio.onmousedown = (e) => e.stopPropagation();
    audio.onclick = (e) => { e.stopPropagation(); B.muteTab(t.id); };
    el.append(audio);
  }
  const close = document.createElement('button');
  close.className = 'close';
  close.title = 'Tutup tab (Ctrl+W)';
  close.innerHTML = '<svg viewBox="0 0 16 16"><path d="m3 3 10 10M13 3 3 13"/></svg>';
  close.onmousedown = (e) => e.stopPropagation();
  close.onclick = (e) => { e.stopPropagation(); B.closeTab(t.id); };
  el.append(close);
  el.onmousedown = (e) => {
    if (e.button === 1) { e.preventDefault(); B.closeTab(t.id); }
    else if (e.button === 0) B.activateTab(t.id);
  };
  return el;
}

B.onState((s) => {
  document.body.classList.toggle('incognito', s.incognito);
  document.body.classList.toggle('agent', Boolean(s.agent));
  $('incognito-badge').hidden = !s.incognito;
  $('agent-badge').hidden = !s.agent;
  $('tabs').replaceChildren(...s.tabs.map(tabEl));
  if (!editing) address.value = s.url;
  $('back').disabled = !s.canGoBack;
  $('forward').disabled = !s.canGoForward;
  $('reload').classList.toggle('loading', s.loading);

  const star = $('star');
  star.hidden = !s.canBookmark;
  star.classList.toggle('on', s.bookmarked);
  star.title = s.bookmarked ? 'Hapus bookmark (Ctrl+D)' : 'Bookmark halaman ini (Ctrl+D)';
  $('zoom').hidden = s.zoom === 100;
  $('zoom').textContent = `${s.zoom}%`;

  const shield = $('shield');
  shield.classList.toggle('off', s.allowed);
  $('count').textContent = s.allowed ? 'mati' : String(s.blocked);
  shield.title = s.site
    ? (s.allowed
      ? `Pemblokir iklan MATI untuk ${s.site}. Klik untuk menyalakan.`
      : `${s.blocked} iklan/pelacak diblokir di halaman ini (${s.totalBlocked} total). Klik untuk mematikan di ${s.site}.`)
    : `${s.totalBlocked} iklan/pelacak diblokir sejak awal.`;

  $('downloads').hidden = !s.hasDownloads;
  const pct = s.downloads.filter((x) => x >= 0);
  $('dlpct').textContent = s.downloads.length ? (pct.length ? `${Math.round(pct.reduce((a, b) => a + b, 0) / pct.length)}%` : '…') : '';

  const av = $('avatar');
  av.textContent = s.incognito ? '?' : s.profile.initial;
  av.style.background = s.incognito ? '#5f6368' : s.profile.color;
  if (!s.incognito && s.profile.photo) {
    const img = document.createElement('img');
    img.src = s.profile.photo;
    img.alt = '';
    img.onerror = () => { av.textContent = s.profile.initial; };
    av.replaceChildren(img);
  }
  $('profile').title = s.incognito
    ? 'Jendela penyamaran — riwayat dan login dihapus saat ditutup'
    : `${s.profile.name}${s.profile.email ? ` — ${s.profile.email}` : ''}\nKlik untuk ganti atau tambah akun`;
});

// ---- address bar
// Works like Chrome's: suggestions from the first letter (history, well-known
// sites and the search engine's own suggestions), the best site completed
// inline, arrows walk the list and show the pick in the box.
B.onFocusAddress((text) => {
  closeFind();
  address.focus();
  if (text) { address.value = text; userText = text; typed = true; suggest(text, true); }
  else address.select();
});
address.addEventListener('focus', () => { editing = true; typed = false; userText = ''; setTimeout(() => address.select(), 0); suggest('', false); });
address.addEventListener('blur', () => { editing = false; hideSuggest(); });
$('addressform').addEventListener('submit', (e) => {
  e.preventDefault();
  const pick = rows[sel];
  B.navigate(pick && !pick.typed ? pick.key : address.value);
  address.blur();
});
address.addEventListener('input', (e) => {
  typed = true;
  userText = address.value;
  // Completing inline only while letters are added at the end, never after Backspace or Delete.
  const atEnd = address.selectionStart === address.value.length;
  suggest(userText, atEnd && /^insert/.test(e.inputType || 'insertText') && e.inputType !== 'insertFromPaste');
});
address.addEventListener('keydown', (e) => {
  if (e.key === 'Escape') {
    if (!$('suggest').hidden && typed) {
      if (address.value !== userText) { address.value = userText; inline = null; }
      hideSuggest();
      return;
    }
    address.blur();
    return;
  }
  if (e.key === 'ArrowDown' || e.key === 'ArrowUp') {
    if (!rows.length) return;
    e.preventDefault();
    moved = true;
    sel = (sel + (e.key === 'ArrowDown' ? 1 : -1) + rows.length) % rows.length;
    showPick();
    paintSel(true);
  }
  // Shift+Delete removes the highlighted history row, as in Chrome.
  if (e.key === 'Delete' && e.shiftKey && rows[sel] && isHistory(rows[sel])) { e.preventDefault(); removeRow(sel); }
});

// ---- suggestions
const ICONS = {
  search: '<svg viewBox="0 0 16 16"><circle cx="7" cy="7" r="4.5"/><path d="m10.5 10.5 3.5 3.5"/></svg>',
  clock: '<svg viewBox="0 0 16 16"><circle cx="8" cy="8" r="6"/><path d="M8 4.8V8l2.2 1.4"/></svg>',
  page: '<svg viewBox="0 0 16 16"><circle cx="8" cy="8" r="6"/><path d="M2 8h12M8 2c1.7 1.8 2.5 3.8 2.5 6s-.8 4.2-2.5 6c-1.7-1.8-2.5-3.8-2.5-6S6.3 3.8 8 2z"/></svg>',
  star: '<svg viewBox="0 0 16 16"><path d="m8 1.8 1.9 3.9 4.3.6-3.1 3 .7 4.3L8 11.6l-3.8 2 .7-4.3-3.1-3 4.3-.6z"/></svg>',
  x: '<svg viewBox="0 0 16 16"><path d="m4 4 8 8M12 4l-8 8"/></svg>',
};
const MAX_ROWS = 9;
let typed = false;
let userText = '';
let inline = null; // { key, value } of the site completed inline
let moved = false;
let rows = [];
let sel = -1;
let seq = 0;

const bareUrl = (u) => String(u).replace(/^https?:\/\//i, '').replace(/^www\./i, '').replace(/\/$/, '');
const hostOf = (u) => { try { return new URL(u).hostname.replace(/^www\./, ''); } catch { return ''; } };
const isHistory = (r) => !r.typed && !r.remote && !r.popular;
const rowId = (r) => (r.typed ? 'typed' : `${r.search ? 's' : 'p'}:${String(r.key).toLowerCase()}`);

// The site to complete inline: the best history match, else a well-known site.
function completion(list, text) {
  const q = text.toLowerCase();
  if (!q || /\s/.test(q) || q.length > 60) return null;
  for (const r of list) {
    if (r.typed || r.search || (r.popular && q.length < 3)) continue;
    const host = hostOf(r.key);
    const full = bareUrl(r.key).toLowerCase();
    const done = host.startsWith(q) ? host : full.startsWith(q) ? bareUrl(r.key) : null;
    if (done && done.length > q.length) return { row: r, value: text + done.slice(text.length) };
  }
  return null;
}

async function suggest(text, allowInline) {
  const n = ++seq;
  moved = false;
  const local = await B.suggest(typed ? text : '');
  if (n !== seq || !editing) return;
  const typedRow = local.find((r) => r.typed);
  let rest = local.filter((r) => !r.typed);
  inline = null;
  const done = allowInline && typed ? completion(rest, text) : null;
  if (done && address.value === text) {
    inline = { key: done.row.key, value: done.value };
    address.value = done.value;
    address.setSelectionRange(text.length, done.value.length);
    rest = rest.filter((r) => r !== done.row);
  }
  const head = [...(done ? [done.row] : []), ...(typedRow ? [typedRow] : [])];
  rows = [...head, ...rest].slice(0, MAX_ROWS);
  sel = rows.length && (done || typedRow) ? 0 : -1;
  render();
  if (!typed || !text.trim()) return;

  const remote = await B.suggestRemote(text);
  if (n !== seq || !editing || !remote.length) return;
  const picked = rows[sel] ? rowId(rows[sel]) : null;
  const seen = new Set([text.trim().toLowerCase()]);
  for (const r of rows) if (r.search) seen.add(String(r.key).toLowerCase());
  const hosts = new Set(rows.filter((r) => !r.search && !r.typed).map((r) => hostOf(r.key)));
  const queries = [];
  const sites = [];
  for (const s of remote) {
    if (s.nav) {
      const h = hostOf(s.url);
      if (h && !hosts.has(h)) { hosts.add(h); sites.push({ search: false, remote: true, key: s.url, title: s.title || h, host: bareUrl(s.url) }); }
    } else if (!seen.has(s.text.toLowerCase())) {
      seen.add(s.text.toLowerCase());
      queries.push({ search: true, remote: true, key: s.text });
    }
  }
  // Chrome's order: the top match, a few from history, then what people search for.
  const hist = rows.filter((r) => !head.includes(r) && !r.popular);
  const popular = rows.filter((r) => !head.includes(r) && r.popular);
  const merged = [...head, ...hist.slice(0, 3), ...queries.slice(0, 6), ...popular, ...sites.slice(0, 2), ...hist.slice(3)];
  rows = merged.slice(0, MAX_ROWS);
  const keep = picked && moved ? rows.findIndex((r) => rowId(r) === picked) : -1;
  sel = keep >= 0 ? keep : rows.length && head.length ? 0 : -1;
  render();
}

// The picked row's text in the box, as Chrome shows it while walking the list.
function showPick() {
  const r = rows[sel];
  if (!r) return;
  if (r.typed) address.value = userText;
  else if (inline && r.key === inline.key) { address.value = inline.value; address.setSelectionRange(userText.length, inline.value.length); return; }
  else address.value = r.search ? r.key : r.key;
  address.setSelectionRange(address.value.length, address.value.length);
}

// Letters the user typed stay plain; the rest of the suggestion is bold.
function labelEl(text, match) {
  const tx = document.createElement('span');
  tx.className = 'tx';
  const m = match && text.toLowerCase().startsWith(match.toLowerCase()) ? match.length : 0;
  if (m && m < text.length) {
    const b = document.createElement('b');
    b.textContent = text.slice(m);
    tx.append(document.createTextNode(text.slice(0, m)), b);
  } else tx.textContent = text;
  return tx;
}

function render() {
  const box = $('suggest');
  if (!rows.length) { hideSuggest(); return; }
  const q = typed ? userText.trim() : '';
  box.replaceChildren(...rows.map((r, i) => {
    const el = document.createElement('div');
    el.className = `sg${r.search ? '' : ' site'}`;
    el.setAttribute('role', 'option');
    let label;
    let sub = '';
    if (r.typed) {
      label = r.search ? r.key : r.key.replace(/^https?:\/\//, '');
      sub = r.search ? `Telusuri dengan ${r.engine}` : 'Buka situs';
    } else if (r.search) label = r.key;
    else { label = r.title || r.host; sub = r.host; }
    el.innerHTML = r.search ? (r.remote || r.typed ? ICONS.search : ICONS.clock) : r.popular ? ICONS.star : ICONS.page;
    const tx = r.search ? labelEl(label, q) : labelEl(label, '');
    if (sub && sub !== label) {
      const sm = document.createElement('small');
      sm.textContent = sub;
      tx.append(sm);
    }
    el.append(tx);
    if (isHistory(r)) {
      const rm = document.createElement('button');
      rm.className = 'rm';
      rm.title = 'Hapus dari riwayat (Shift+Delete)';
      rm.innerHTML = ICONS.x;
      rm.onmousedown = (e) => { e.preventDefault(); e.stopPropagation(); removeRow(i); };
      el.append(rm);
    }
    el.onmouseenter = () => { sel = i; paintSel(false); };
    el.onmousedown = (e) => { e.preventDefault(); B.navigate(r.key); address.blur(); };
    return el;
  }));
  const r = $('addressform').getBoundingClientRect();
  box.style.left = `${r.left}px`;
  box.style.width = `${r.width}px`;
  box.hidden = false;
  paintSel(false);
  B.dropdown(Math.ceil(box.getBoundingClientRect().bottom - 80 + 14));
}
function paintSel(scroll) {
  [...$('suggest').children].forEach((el, i) => el.classList.toggle('sel', i === sel));
  if (scroll && $('suggest').children[sel]) $('suggest').children[sel].scrollIntoView({ block: 'nearest' });
}
function removeRow(i) {
  const r = rows[i];
  B.removeHistory(r.search, r.key);
  rows.splice(i, 1);
  if (sel >= rows.length) sel = rows.length - 1;
  render();
}
function hideSuggest() {
  seq += 1;
  rows = [];
  sel = -1;
  if (!$('suggest').hidden) { $('suggest').hidden = true; B.dropdown(0); }
}
window.addEventListener('blur', () => { if (!$('suggest').hidden) hideSuggest(); });
window.addEventListener('resize', () => { if (!$('suggest').hidden) { const r = $('addressform').getBoundingClientRect(); $('suggest').style.left = `${r.left}px`; $('suggest').style.width = `${r.width}px`; } });

// ---- find in page
const findInput = $('findinput');
function openFind() {
  $('addressform').hidden = true;
  $('findform').hidden = false;
  findInput.focus();
  findInput.select();
  if (findInput.value) B.find(findInput.value, {});
}
function closeFind() {
  if ($('findform').hidden) return;
  $('findform').hidden = true;
  $('addressform').hidden = false;
  B.findStop();
}
B.onOpenFind(openFind);
B.onFindResult((r) => { $('findcount').textContent = `${r.active}/${r.total}`; });
findInput.addEventListener('input', () => B.find(findInput.value, {}));
$('findform').addEventListener('submit', (e) => e.preventDefault());
findInput.addEventListener('keydown', (e) => {
  if (e.key === 'Enter') { e.preventDefault(); B.find(findInput.value, { forward: !e.shiftKey, next: true }); }
  if (e.key === 'Escape') closeFind();
});
$('findnext').onclick = () => B.find(findInput.value, { forward: true, next: true });
$('findprev').onclick = () => B.find(findInput.value, { forward: false, next: true });
$('findclose').onclick = closeFind;

// ---- buttons
$('newtab').onclick = () => B.newTab();
$('newwindow').onclick = () => B.newWindow();
$('back').onclick = () => B.back();
$('forward').onclick = () => B.forward();
$('reload').onclick = () => B.reload();
$('home').onclick = () => B.home();
$('star').onclick = () => B.bookmark();
$('shield').onclick = () => B.toggleSite();
$('profile').onclick = () => B.profileMenu(anchor($('profile')));
$('menu').onclick = () => B.mainMenu(anchor($('menu')));
$('downloads').onclick = () => B.downloads(anchor($('downloads')));
$('tabstrip').addEventListener('dblclick', (e) => { if (e.target.id === 'tabstrip' || e.target.id === 'tabs') B.newTab(); });

B.ready();
