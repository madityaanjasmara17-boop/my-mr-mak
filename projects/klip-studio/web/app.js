// App shell: state, server sync (SSE), commands, keyboard, dialogs.
import { projectDuration, fmtTime, ASPECTS, RESOLUTIONS, RES_LABEL, FPS_LIST, outputSize, withDefaults } from '/shared/core.mjs';
import { Player } from './player.js';
import { Timeline } from './timeline.js';
import { renderInspector } from './inspector.js';
import { renderPanel, TABS, initPanels } from './panels.js';

export const $ = (s, r = document) => r.querySelector(s);
export function h(tag, attrs = {}, ...kids) {
  const el = document.createElement(tag);
  for (const [k, v] of Object.entries(attrs || {})) {
    if (v == null || v === false) continue;
    if (k.startsWith('on')) el.addEventListener(k.slice(2), v);
    else if (k === 'style' && typeof v === 'object') Object.assign(el.style, v);
    else if (k in el && k !== 'list' && typeof v !== 'string') el[k] = v;
    else el.setAttribute(k, v === true ? '' : v);
  }
  for (const c of kids.flat()) if (c != null && c !== false) el.append(c instanceof Node ? c : document.createTextNode(c));
  return el;
}

export const S = {
  p: null, locks: {}, jobs: {}, config: {}, activity: [], formats: {}, help: [],
  sel: new Set(), playhead: 0, playing: false, tab: 'media', snap: true, zoom: 80,
  inTab: null, chat: [], refs: [],
};
const listeners = new Set();
export const onChange = (f) => listeners.add(f);
// coalesce many refresh() calls into one update; 'all' wins over lighter updates
let pendingWhat = null;
const rank = { time: 0, jobs: 1, all: 2 };
export function refresh(what = 'all') {
  if (pendingWhat) { if (rank[what] > rank[pendingWhat]) pendingWhat = what; return; }
  pendingWhat = what;
  setTimeout(() => { const w = pendingWhat; pendingWhat = null; for (const f of listeners) f(w); }, 0);
}

// ---------- server API ----------
export async function api(method, url, body) {
  const r = await fetch(url, { method, headers: { 'content-type': 'application/json' }, body: body ? JSON.stringify(body) : undefined });
  const j = await r.json().catch(() => ({}));
  if (!r.ok) throw new Error(j.error || r.statusText);
  return j;
}
export async function ops(list, label) {
  try {
    const r = await api('POST', '/api/ops', { ops: list, actor: 'user', baseRev: S.p.rev, label });
    if (r.notes?.length) toast(r.notes.join('\n'));
    return r;
  } catch (e) {
    toast(e.message, true);
    if (/konflik/.test(e.message)) await loadState();
    throw e;
  }
}
export const opsSafe = (l, label) => ops(l, label).catch(() => null);
export async function runAI(task, args) {
  try { const r = await api('POST', '/api/ai', { task, args, actor: 'user' }); toast('Dimulai: ' + task); return r.job; }
  catch (e) { toast(e.message, true); }
}

export function toast(msg, err) {
  const d = h('div', { class: err ? 'err' : '' }, msg);
  $('#toast').append(d); setTimeout(() => d.remove(), err ? 6000 : 3000);
}

async function loadState() {
  const s = await api('GET', '/api/state');
  S.p = s.project; S.locks = s.locks; S.config = s.config; S.activity = s.activity; S.formats = s.formats; S.help = s.help;
  for (const j of s.jobs) S.jobs[j.id] = j;
  applyTheme(localStorage.getItem('klip-theme') || S.config.theme || 'dark');
  refresh();
}

function connect() {
  const es = new EventSource('/api/events');
  es.addEventListener('state', (e) => {
    const d = JSON.parse(e.data);
    const prevId = S.p?.id;
    S.p = d.project; S.locks = d.locks; S.activity = d.activity || S.activity;
    if (prevId !== S.p.id) { S.sel.clear(); S.playhead = 0; }
    for (const id of [...S.sel]) if (!S.p.clips[id]) S.sel.delete(id);
    if (d.actor && d.actor !== 'user') presence[d.actor] = Date.now();
    refresh();
  });
  es.addEventListener('job', (e) => {
    const j = JSON.parse(e.data); const prev = S.jobs[j.id]; S.jobs[j.id] = j;
    if (j.actor !== 'user' && j.actor !== 'system') presence[j.actor] = Date.now();
    if (prev?.status !== j.status && (j.status === 'done' || j.status === 'error') && j.actor !== 'system') toast(`${j.label}: ${j.status === 'done' ? 'selesai' : 'gagal – ' + j.error}`, j.status === 'error');
    refresh('jobs');
  });
  es.onerror = () => { $('#presence').innerHTML = '<span class="pill" style="color:var(--err)">server terputus…</span>'; };
  es.addEventListener('hello', () => loadState());
}

// ---------- theme ----------
function applyTheme(t) {
  $('#themeSel').value = t;
  const dark = t === 'system' ? matchMedia('(prefers-color-scheme: dark)').matches : t === 'dark';
  document.documentElement.dataset.theme = dark ? 'dark' : 'light';
}
$('#themeSel').onchange = (e) => { localStorage.setItem('klip-theme', e.target.value); applyTheme(e.target.value); api('POST', '/api/config', { theme: e.target.value }); };
matchMedia('(prefers-color-scheme: dark)').addEventListener('change', () => applyTheme($('#themeSel').value));

// ---------- presence (who else is editing) ----------
const presence = {};
setInterval(() => {
  const now = Date.now(), el = $('#presence'); el.innerHTML = '';
  const names = { mcp: 'Claude (MCP) sedang mengedit', 'local-ai': 'AI lokal bekerja' };
  for (const [a, t] of Object.entries(presence)) if (now - t < 6000 && names[a]) el.append(h('span', { class: 'pill' }, h('i', { class: 'dot' }), names[a]));
  const running = Object.values(S.jobs).filter((j) => j.status === 'running' && j.lane !== 'media');
  for (const j of running) el.append(h('span', { class: 'pill' }, h('i', { class: 'dot' }), `${j.label} ${Math.round(j.progress * 100)}%`));
}, 500);

// ---------- selection helpers ----------
export const selClips = () => [...S.sel].map((id) => S.p.clips[id]).filter(Boolean);
export const trackOf = (id) => S.p.tracks.find((t) => t.id === id);
export const fullClip = (c) => withDefaults(c, trackOf(c.trackId));
export function select(id, add) { if (!add) S.sel.clear(); if (id) { if (add && S.sel.has(id)) S.sel.delete(id); else S.sel.add(id); } S.inTab = null; refresh(); }
export function seek(t) { S.playhead = Math.max(0, Math.min(t, Math.max(projectDuration(S.p), 0))); player.seek(S.playhead); refresh('time'); }
export const isLocked = (c) => !!(S.locks['t:' + c.trackId] || S.locks['c:' + c.id]);

// ---------- commands ----------
export const cmd = {
  undo: () => opsSafe([{ op: 'undo' }]),
  redo: () => opsSafe([{ op: 'redo' }]),
  split: () => { const ids = [...S.sel]; opsSafe([{ op: 'split', at: S.playhead, ...(ids.length ? { ids } : {}) }]); },
  delete: (ripple) => { if (S.sel.size) opsSafe([{ op: 'delete', ids: [...S.sel], ripple: !!ripple }]); },
  ripple: () => cmd.delete(true),
  duplicate: () => { const c = selClips()[0]; if (c) opsSafe([{ op: 'duplicate', id: c.id }]); },
  freeze: () => { const c = selClips().find((x) => x.kind === 'video'); if (c) opsSafe([{ op: 'freeze', id: c.id, at: Math.min(Math.max(S.playhead, c.start), c.start + c.dur - 0.01) }]); else toast('Pilih klip video'); },
  reverse: () => { const l = selClips().filter((x) => x.kind === 'video' || x.kind === 'audio'); if (l.length) opsSafe([{ op: 'set', ids: l.map((c) => c.id), reverse: !l[0].reverse }]); },
  detach: () => { const c = selClips().find((x) => x.kind === 'video'); if (c) opsSafe([{ op: 'detach_audio', id: c.id }]); },
  marker: () => opsSafe([{ op: 'marker', t: S.playhead }]),
  addtrack: (e) => menu(e, [['Track video/overlay', () => opsSafe([{ op: 'add_track', type: 'video' }])], ['Track audio', () => opsSafe([{ op: 'add_track', type: 'audio' }])], ['Track teks', () => opsSafe([{ op: 'add_track', type: 'text' }])]]),
  fit: () => timeline.fit(),
};

export function menu(e, items) {
  document.querySelectorAll('.menu').forEach((m) => m.remove());
  const m = h('div', { class: 'menu' }, items.map(([label, fn]) => h('button', { onclick: () => { m.remove(); fn(); } }, label)));
  document.body.append(m);
  const x = Math.min(e.clientX, innerWidth - 200), y = Math.min(e.clientY, innerHeight - items.length * 32 - 10);
  Object.assign(m.style, { left: x + 'px', top: y + 'px' });
  setTimeout(() => addEventListener('pointerdown', (ev) => { if (!m.contains(ev.target)) m.remove(); }, { once: true }), 0);
}

export function modal(build) {
  const d = $('#dialog'); d.innerHTML = ''; d.append(...[build(close)].flat());
  $('#modal').hidden = false;
  function close() { $('#modal').hidden = true; }
  $('#modal').onclick = (e) => { if (e.target.id === 'modal') close(); };
  return close;
}

// ---------- export dialog ----------
function exportDialog() {
  const st = S.p.settings;
  const o = JSON.parse(localStorage.getItem('klip-export') || '{}');
  const res = h('select', {}, RESOLUTIONS.map((r) => { const s = outputSize(st, r); return h('option', { value: r }, `${RES_LABEL[r]} — ${s.w}×${s.h}`); }));
  res.value = o.res ?? 1080;
  const fps = h('select', {}, [h('option', { value: '' }, `Proyek (${st.fps})`), ...FPS_LIST.map((f) => h('option', { value: f }, f + ' fps'))]); fps.value = o.fps ?? '';
  const fmt = h('select', {}, Object.entries(S.formats).map(([k, v]) => h('option', { value: k }, v.label))); fmt.value = o.format || 'mp4';
  const q = h('select', {}, ['low', 'medium', 'high', 'max'].map((k) => h('option', { value: k }, { low: 'Rendah (kecil)', medium: 'Sedang', high: 'Tinggi', max: 'Maksimal' }[k]))); q.value = o.quality || 'high';
  const br = h('input', { type: 'number', min: 0, step: 1, placeholder: 'otomatis', style: { width: '90px' } }); br.value = o.bitrate || '';
  const enc = h('select', {}, [['cpu', 'CPU (x264, paling kompatibel)'], ['qsv', 'Intel Quick Sync'], ['nvenc', 'NVIDIA NVENC'], ['amf', 'AMD AMF']].map(([k, l]) => h('option', { value: k }, l))); enc.value = o.encoder || 'cpu';
  const out = h('input', { type: 'text', placeholder: 'otomatis: data/exports/…', style: { flex: 1 } }); out.value = o.out || '';
  const speed = h('select', {}, [['auto', 'Otomatis (cepat untuk 2K/4K)'], ['veryfast', 'Sangat cepat'], ['medium', 'Seimbang'], ['slow', 'Kualitas terbaik (lambat)']].map(([k, l]) => h('option', { value: k }, l))); speed.value = o.preset || 'auto';
  const status = h('div');
  return (close) => [
    h('h2', {}, 'Ekspor video'),
    h('div', { class: 'row' }, h('label', {}, 'Resolusi'), res),
    h('div', { class: 'row' }, h('label', {}, 'Frame rate'), fps),
    h('div', { class: 'row' }, h('label', {}, 'Format'), fmt),
    h('div', { class: 'row' }, h('label', {}, 'Kualitas'), q),
    h('div', { class: 'row' }, h('label', {}, 'Bitrate Mbps'), br, h('span', { class: 'muted small' }, 'kosong = sesuai kualitas')),
    h('div', { class: 'row' }, h('label', {}, 'Encoder'), enc),
    h('div', { class: 'row' }, h('label', {}, 'Kecepatan'), speed),
    h('div', { class: 'row' }, h('label', {}, 'Simpan ke'), out),
    h('p', { class: 'muted small' }, `Durasi ${fmtTime(projectDuration(S.p))}. Export memakai FFmpeg lokal; hasilnya sama persis dengan mode "Akurat".`),
    status,
    h('div', { class: 'row' }, h('div', { class: 'grow' }), h('button', { onclick: close }, 'Tutup'), h('button', {
      class: 'primary', onclick: async () => {
        const opts = { res: res.value === 'original' ? 'original' : Number(res.value), fps: fps.value ? Number(fps.value) : undefined, format: fmt.value, quality: q.value, bitrate: br.value ? Number(br.value) : undefined, encoder: enc.value, preset: speed.value, out: out.value || undefined };
        localStorage.setItem('klip-export', JSON.stringify(opts));
        try { const r = await api('POST', '/api/export', opts); watchJob(r.job, status); } catch (e) { toast(e.message, true); }
      },
    }, 'Mulai ekspor')),
  ];
}
export function watchJob(id, el) {
  const draw = () => {
    const j = S.jobs[id]; if (!j) return;
    el.innerHTML = '';
    el.append(h('div', { class: 'job' }, h('div', { class: 't' }, h('b', {}, j.label), h('span', {}, j.status === 'running' ? Math.round(j.progress * 100) + '%' : j.status)), h('div', { class: 'bar' }, h('div', { style: { width: j.progress * 100 + '%' } })), j.msg ? h('div', { class: 'muted small' }, j.msg) : null, j.error ? h('div', { style: { color: 'var(--err)' } }, j.error) : null));
    if (j.status === 'running' || j.status === 'queued') el.append(h('button', { onclick: () => api('POST', '/api/job/cancel', { id }) }, 'Batalkan'));
    if (j.status === 'done' && j.result?.path) el.append(h('div', { class: 'row' }, h('a', { href: `/api/file?download=1&path=${encodeURIComponent(j.result.path)}`, class: 'primary' }, h('button', { class: 'primary' }, '⬇ Unduh')), h('span', { class: 'muted small mono' }, j.result.path)));
  };
  draw(); onChange((w) => { if (w === 'jobs' || w === 'all') draw(); });
}

async function projectsMenu(e) {
  const list = await api('GET', '/api/projects');
  menu(e, [['＋ Proyek baru', async () => { const name = prompt('Nama proyek', 'Proyek Baru'); if (name) { const r = await api('POST', '/api/projects', { name }); toast('Dibuat: ' + name); void r; } }],
    ...list.filter((x) => x.id !== S.p.id).slice(0, 15).map((x) => [`📂 ${x.name} (${fmtTime(x.duration, false)})`, () => api('POST', '/api/projects/open', { id: x.id })])]);
}

function activityDialog() {
  return () => [h('h2', {}, 'Aktivitas terakhir'), h('p', { class: 'muted small' }, 'Semua edit lewat satu antrean: user, Claude (mcp) dan AI lokal tidak bisa saling menimpa. Item yang sedang dikerjakan AI lokal dikunci sampai selesai; undo hanya membatalkan edit milik aktor itu sendiri.'),
    h('div', { class: 'list' }, [...S.activity].reverse().map((a) => h('div', {}, h('span', { class: 'muted mono small' }, new Date(a.t).toLocaleTimeString() + ' '), h('b', {}, { user: 'Kamu', mcp: 'Claude', 'local-ai': 'AI lokal', system: 'Sistem' }[a.actor] || a.actor), ' — ', a.text)))];
}

// ---------- boot ----------
export const player = new Player($('#preview'), $('#accurate'));
export const timeline = new Timeline();

function buildTabs() {
  const nav = $('#tabs'); nav.innerHTML = '';
  for (const [k, icon, label] of TABS) nav.append(h('button', { class: S.tab === k ? 'on' : '', onclick: () => { S.tab = k; buildTabs(); document.activeElement?.blur(); renderPanel(true); } }, h('span', {}, icon), label));
}

function topbar() {
  const n = $('#projName'); if (document.activeElement !== n) n.value = S.p.settings.name;
  const a = $('#aspectSel');
  if (!a.options.length) { a.append(h('option', { value: 'original' }, 'Asli'), ...Object.keys(ASPECTS).map((k) => h('option', { value: k }, k))); a.onchange = () => opsSafe([{ op: 'settings', aspect: a.value }]); }
  a.value = S.p.settings.aspect;
  $('#tc').textContent = `${fmtTime(S.playhead)} / ${fmtTime(projectDuration(S.p))}`;
  $('#btnPlay').textContent = S.playing ? '❚❚' : '▶';
}

onChange((what) => {
  if (!S.p) return;
  topbar();
  if (what !== 'time') { timeline.render(); renderInspector(); if (what !== 'jobs' || ['ai', 'ref', 'media', 'assist'].includes(S.tab)) renderPanel(); }
  else timeline.updatePlayhead();
  if (what !== 'jobs') player.draw();
});

$('#projName').onchange = (e) => opsSafe([{ op: 'settings', name: e.target.value }]);
$('#btnProjects').onclick = projectsMenu;
$('#btnExport').onclick = () => modal(exportDialog());
$('#btnActivity').onclick = () => modal(activityDialog());
$('#btnPlay').onclick = () => player.toggle();
$('#btnStart').onclick = () => seek(0);
$('#btnEnd').onclick = () => seek(projectDuration(S.p));
$('#btnPrevF').onclick = () => seek(S.playhead - 1 / S.p.settings.fps);
$('#btnNextF').onclick = () => seek(S.playhead + 1 / S.p.settings.fps);
$('#btnFull').onclick = () => $('#stage').requestFullscreen?.();
$('#chkAccurate').onchange = (e) => { player.accurate = e.target.checked; player.draw(); };
$('#chkSnap').onchange = (e) => { S.snap = e.target.checked; };
document.querySelectorAll('#tltools [data-act]').forEach((b) => (b.onclick = (e) => cmd[b.dataset.act](e)));

// timeline height splitter
{
  let start = null;
  $('#splitbar').onpointerdown = (e) => { start = [e.clientY, $('#tlwrap').offsetHeight]; e.target.setPointerCapture(e.pointerId); };
  $('#splitbar').onpointermove = (e) => { if (!start) return; const hgt = Math.max(140, Math.min(innerHeight - 260, start[1] - (e.clientY - start[0]))); document.body.style.setProperty('--tlh', hgt + 'px'); };
  $('#splitbar').onpointerup = () => { start = null; localStorage.setItem('klip-tlh', document.body.style.getPropertyValue('--tlh')); player.resize(); };
  const saved = localStorage.getItem('klip-tlh'); if (saved) document.body.style.setProperty('--tlh', saved);
}

addEventListener('keydown', (e) => {
  if (e.target.closest('input, textarea, select, [contenteditable]')) return;
  const k = e.key.toLowerCase(), ctrl = e.ctrlKey || e.metaKey;
  if (k === ' ') { e.preventDefault(); player.toggle(); }
  else if (ctrl && k === 'z') { e.preventDefault(); e.shiftKey ? cmd.redo() : cmd.undo(); }
  else if (ctrl && k === 'y') { e.preventDefault(); cmd.redo(); }
  else if ((ctrl && k === 'b') || (!ctrl && k === 's')) { e.preventDefault(); cmd.split(); }
  else if (ctrl && k === 'd') { e.preventDefault(); cmd.duplicate(); }
  else if (k === 'delete' || k === 'backspace') { e.preventDefault(); cmd.delete(e.shiftKey); }
  else if (k === 'arrowleft') { e.preventDefault(); seek(S.playhead - (e.shiftKey ? 1 : 1 / S.p.settings.fps)); }
  else if (k === 'arrowright') { e.preventDefault(); seek(S.playhead + (e.shiftKey ? 1 : 1 / S.p.settings.fps)); }
  else if (k === 'home') seek(0);
  else if (k === 'end') seek(projectDuration(S.p));
  else if (k === 'm') cmd.marker();
  else if (k === '=' || k === '+') timeline.setZoom(S.zoom * 1.25);
  else if (k === '-') timeline.setZoom(S.zoom / 1.25);
  else if (k === 'escape') select(null);
  else if (ctrl && k === 'a') { e.preventDefault(); S.sel = new Set(Object.keys(S.p.clips)); refresh(); }
});

initPanels();
buildTabs();
await loadState();
renderPanel();
connect();
addEventListener('resize', () => player.resize());
