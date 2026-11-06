// Project state, the single serialized edit queue, per-actor undo, locks and conflict checks.
// Every change (user UI, MCP agent, local AI) goes through applyBatch(), one batch at a time.
import fs from 'node:fs';
import path from 'node:path';
import { EventEmitter } from 'node:events';
import { SETTINGS_DEFAULTS, TRACK_DEFAULTS, CLIP_DEFAULTS, isObj, round3, projectDuration } from '../shared/core.mjs';
import { OPS } from './ops.mjs';

export const DATA = path.resolve(process.env.KLIP_DATA || path.join(import.meta.dirname, '..', 'data'));
export const events = new EventEmitter();
events.setMaxListeners(100);

const state = { project: null, locks: {}, meta: {}, undo: {}, redo: {}, activity: [], presence: {} };
let saveTimer = null;
let queue = Promise.resolve();

export const projectDir = (id) => path.join(DATA, 'projects', id);
export const getProject = () => state.project;
export const getLocks = () => state.locks;
export const getActivity = () => state.activity;
export const getPresence = () => state.presence;

const uid = (p) => p + Math.random().toString(36).slice(2, 7);
export function newId(prefix) {
  const p = state.project;
  let id;
  do id = uid(prefix); while (p && (p.clips[id] || p.media[id] || p.tracks.some((t) => t.id === id)));
  return id;
}

export function listProjects() {
  const dir = path.join(DATA, 'projects');
  if (!fs.existsSync(dir)) return [];
  return fs.readdirSync(dir).filter((d) => fs.existsSync(path.join(dir, d, 'project.json'))).map((d) => {
    const j = JSON.parse(fs.readFileSync(path.join(dir, d, 'project.json'), 'utf8'));
    return { id: d, name: j.settings?.name, updated: j.updated, duration: projectDuration(j) };
  }).sort((a, b) => (b.updated || 0) - (a.updated || 0));
}

export function createProject(name = 'Proyek Baru', settings = {}) {
  const id = 'p' + Date.now().toString(36);
  const p = {
    id, rev: 0, updated: Date.now(),
    settings: { ...SETTINGS_DEFAULTS, name, ...settings },
    media: {}, clips: {}, markers: [],
    tracks: [{ id: 'v1', type: 'video', name: 'Utama', main: true }, { id: 'a1', type: 'audio', name: 'Audio' }],
  };
  fs.mkdirSync(path.join(projectDir(id), 'media'), { recursive: true });
  openProjectObject(p);
  saveNow();
  return p;
}

export function openProject(id) {
  const f = path.join(projectDir(id), 'project.json');
  const p = JSON.parse(fs.readFileSync(f, 'utf8'));
  openProjectObject(p);
  return p;
}

function openProjectObject(p) {
  state.project = p; state.locks = {}; state.meta = {}; state.undo = {}; state.redo = {}; state.activity = [];
  events.emit('change', { type: 'open', rev: p.rev });
}

export function saveNow() {
  const p = state.project; if (!p) return;
  p.updated = Date.now();
  const dir = projectDir(p.id);
  fs.mkdirSync(dir, { recursive: true });
  const tmp = path.join(dir, 'project.json.tmp');
  fs.writeFileSync(tmp, JSON.stringify(p));
  fs.renameSync(tmp, path.join(dir, 'project.json'));
}
function scheduleSave() { clearTimeout(saveTimer); saveTimer = setTimeout(saveNow, 400); }

// ---------- entity helpers (entity keys: settings, tracks, markers, c:<id>, m:<id>) ----------
export function entityKeyOf(id) {
  const p = state.project;
  if (id === 'settings') return 'settings';
  if (p.clips[id]) return 'c:' + id;
  if (p.media[id]) return 'm:' + id;
  if (p.tracks.some((t) => t.id === id)) return 'tracks';
  return null;
}
function readEntity(key) {
  const p = state.project;
  if (key === 'settings' || key === 'tracks' || key === 'markers') return p[key] === undefined ? undefined : structuredClone(p[key]);
  const [k, id] = key.split(':');
  const v = (k === 'c' ? p.clips : p.media)[id];
  return v === undefined ? undefined : structuredClone(v);
}
function writeEntity(key, val) {
  const p = state.project;
  if (key === 'settings' || key === 'tracks' || key === 'markers') { p[key] = val; return; }
  const [k, id] = key.split(':');
  const map = k === 'c' ? p.clips : p.media;
  if (val === undefined) delete map[id]; else map[id] = val;
}

// ---------- locks ----------
export function lock(keys, owner, actor, reason) {
  for (const k of keys) state.locks[k] = { owner, actor, reason };
  events.emit('change', { type: 'locks' });
}
export function unlock(owner) {
  for (const [k, v] of Object.entries(state.locks)) if (v.owner === owner) delete state.locks[k];
  events.emit('change', { type: 'locks' });
}
function lockFor(key, clipTrack) {
  return state.locks[key] || (clipTrack && state.locks['t:' + clipTrack]) || null;
}

// ---------- the context passed to every op ----------
function makeCtx(actor, opts) {
  const touched = new Map(); // key -> before value
  const p = state.project;
  const ctx = {
    p, actor, notes: [],
    touch(key) {
      if (!touched.has(key)) {
        const L = lockFor(key, key.startsWith('c:') ? p.clips[key.slice(2)]?.trackId : null);
        if (L && L.owner !== opts.lockOwner && !opts.force) throw new Error(`terkunci oleh ${L.actor} (${L.reason}); tunggu job ${L.owner} selesai`);
        const m = state.meta[key];
        if (opts.baseRev != null && m && m.rev > opts.baseRev && m.actor !== actor && !opts.force)
          throw new Error(`konflik: ${key} diubah oleh ${m.actor} di rev ${m.rev} (rev dasar ${opts.baseRev}); ambil state terbaru`);
        touched.set(key, readEntity(key));
      }
    },
    clip(id) { const c = p.clips[id]; if (!c) throw new Error(`klip ${id} tidak ada`); ctx.touch('c:' + id); return c; },
    track(id) { const t = p.tracks.find((x) => x.id === id); if (!t) throw new Error(`track ${id} tidak ada`); ctx.checkTrack(id); ctx.touch('tracks'); return t; },
    putClip(c) { ctx.checkTrack(c.trackId); ctx.touch('c:' + c.id); p.clips[c.id] = c; },
    checkTrack(tid) {
      const L = state.locks['t:' + tid];
      if (L && L.owner !== opts.lockOwner && !opts.force) throw new Error(`track ${tid} terkunci oleh ${L.actor} (${L.reason})`);
    },
    delClip(id) { ctx.touch('c:' + id); delete p.clips[id]; },
    putMedia(m) { ctx.touch('m:' + m.id); p.media[m.id] = m; },
    newId,
    touched,
  };
  return ctx;
}

// Remove values equal to defaults so the stored project stays small.
export function compactClip(c) {
  for (const [k, v] of Object.entries(c)) {
    if (['id', 'trackId', 'start', 'dur', 'kind', 'mediaId'].includes(k)) continue;
    const d = CLIP_DEFAULTS[k];
    if (v === null && (d === null || d === undefined)) { delete c[k]; continue; }
    if (d === undefined) continue;
    if (isObj(d) && isObj(v)) {
      for (const [kk, vv] of Object.entries(v)) if (vv === d[kk] || vv === null) delete v[kk];
      if (!Object.keys(v).length) delete c[k];
    } else if (JSON.stringify(v) === JSON.stringify(d)) delete c[k];
  }
  if (c.keyframes) for (const [k, v] of Object.entries(c.keyframes)) if (!v || !v.length) delete c.keyframes[k];
  if (c.keyframes && !Object.keys(c.keyframes).length) delete c.keyframes;
  for (const k of ['start', 'dur', 'in']) if (typeof c[k] === 'number') c[k] = round3(c[k]);
  return c;
}

/**
 * Apply a batch of ops atomically. actor: 'user' | 'mcp' | 'local-ai' | job id.
 * opts: { baseRev, force, lockOwner, label, undoable=true }
 * Ops may reference ids created earlier in the batch as "$0", "$1" (result index).
 */
export function applyBatch(ops, actor = 'user', opts = {}) {
  const run = queue.then(() => applyNow(ops, actor, opts));
  queue = run.catch(() => {});
  return run;
}

async function applyNow(ops, actor, opts) {
  if (!state.project) throw new Error('tidak ada proyek terbuka');
  if (!Array.isArray(ops)) ops = [ops];
  const p = state.project;
  // undo / redo are special single ops
  if (ops.length === 1 && (ops[0].op === 'undo' || ops[0].op === 'redo')) return undoRedo(ops[0].op, actor, ops[0].steps || 1);
  const ctx = makeCtx(actor, opts);
  const results = [];
  const subst = (v) => {
    if (typeof v === 'string' && /^\$\d+$/.test(v)) { const r = results[+v.slice(1)]; return r?.id ?? r?.ids?.[0] ?? v; }
    if (Array.isArray(v)) return v.map(subst);
    if (isObj(v)) return Object.fromEntries(Object.entries(v).map(([k, x]) => [k, subst(x)]));
    return v;
  };
  try {
    for (const raw of ops) {
      const op = subst(raw);
      const fn = OPS[op.op];
      if (!fn) throw new Error(`op tidak dikenal: ${op.op}. Lihat klip_help`);
      results.push((await fn(ctx, op)) ?? {});
    }
    for (const key of ctx.touched.keys()) if (key.startsWith('c:') && p.clips[key.slice(2)]) compactClip(p.clips[key.slice(2)]);
  } catch (e) {
    for (const [key, before] of ctx.touched) writeEntity(key, before); // roll back the whole batch
    e.message = `op #${results.length} (${ops[results.length]?.op}): ${e.message}`;
    throw e;
  }
  if (!ctx.touched.size) return { rev: p.rev, results, notes: ctx.notes };
  p.rev++;
  const changes = [];
  for (const [key, before] of ctx.touched) {
    const after = readEntity(key);
    if (JSON.stringify(after) === JSON.stringify(before)) continue;
    changes.push({ key, before, after });
    state.meta[key] = { rev: p.rev, actor };
  }
  if (opts.undoable !== false && changes.length) {
    (state.undo[actor] ||= []).push({ label: opts.label || ops.map((o) => o.op).join(','), changes });
    if (state.undo[actor].length > 300) state.undo[actor].shift();
    state.redo[actor] = [];
  }
  log(actor, opts.label || ops.map((o) => o.op).join(', '));
  scheduleSave();
  events.emit('change', { type: 'edit', rev: p.rev, actor, keys: changes.map((c) => c.key) });
  return { rev: p.rev, results, notes: ctx.notes };
}

// Undo only touches the entities this actor changed, and only if nobody changed them since.
function undoRedo(kind, actor, steps) {
  const p = state.project;
  const from = kind === 'undo' ? state.undo : state.redo, to = kind === 'undo' ? state.redo : state.undo;
  let n = 0; const skipped = [];
  for (let i = 0; i < steps; i++) {
    const entry = (from[actor] || []).pop();
    if (!entry) break;
    const target = kind === 'undo' ? 'before' : 'after', expect = kind === 'undo' ? 'after' : 'before';
    for (const ch of entry.changes) {
      const cur = readEntity(ch.key);
      if (JSON.stringify(cur) !== JSON.stringify(ch[expect])) { skipped.push(ch.key); continue; }
      if (state.locks[ch.key]) { skipped.push(ch.key); continue; }
      writeEntity(ch.key, structuredClone(ch[target]));
      state.meta[ch.key] = { rev: p.rev + 1, actor };
    }
    (to[actor] ||= []).push(entry); n++;
  }
  if (!n) return { rev: p.rev, results: [], notes: [`tidak ada yang bisa di-${kind}`] };
  p.rev++;
  log(actor, `${kind} ×${n}`);
  scheduleSave();
  events.emit('change', { type: 'edit', rev: p.rev, actor });
  return { rev: p.rev, results: [{ steps: n }], notes: skipped.length ? [`dilewati (sudah diubah aktor lain): ${skipped.join(', ')}`] : [] };
}

export function log(actor, text) {
  state.activity.push({ t: Date.now(), actor, text });
  if (state.activity.length > 200) state.activity.shift();
  state.presence[actor] = Date.now();
}

export function trackOf(id) { return state.project.tracks.find((t) => t.id === id); }
export function clipsOn(trackId) {
  return Object.values(state.project.clips).filter((c) => c.trackId === trackId).sort((a, b) => a.start - b.start);
}
