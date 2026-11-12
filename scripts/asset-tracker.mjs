#!/usr/bin/env node
// Asset tracker: where every asset of every project stands in the pipeline
//   Ref (Flow) → Model (Hyper3D / Blender / Studio) → Check → Rig → Anim → Export → Roblox ID
// and one Workspace page that shows it (workspace/2026-11-13_asset-tracker/index.html).
//
//   npm run assets                          scan every project card, update its assets.json, rebuild the page
//   npm run assets -- scan --card <id>      only one card
//   npm run assets -- list [--card <id>]    summary in the terminal
//   npm run assets -- add <card> <asset> [--route hyper3d|blender|studio] [--kind character|prop|world]
//   npm run assets -- set <card> <asset> model=done rig=doing [--route …] [--kind …] [--id 123] [--note "…"]
//   npm run assets -- build                 rebuild the page only
//
// Status values: todo · doing · done · skip · blocked. The truth lives in
// workspace/<card>/assets.json. A scan only adds assets and turns a "todo" stage
// into "done" when a file proves it; it never lowers or overrides what an agent
// or the user set by hand.

import { existsSync, mkdirSync, readdirSync, readFileSync, renameSync, writeFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const repo = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const WS = path.join(repo, 'workspace');
const TRACKER_ID = 'asset-tracker';
const TRACKER_FOLDER = '2026-11-13_asset-tracker';

export const STAGES = ['ref', 'model', 'check', 'rig', 'anim', 'export', 'roblox'];
export const STATUSES = ['todo', 'doing', 'done', 'skip', 'blocked'];
const ROUTES = ['hyper3d', 'blender', 'studio'];
const KINDS = ['character', 'prop', 'world'];
const IMAGE = /\.(png|jpe?g|webp)$/i;
const MODEL = /\.(glb|gltf|fbx|obj|blend|stl|usdz?)$/i;
const NOT_ASSET_DIRS = new Set(['3d', 'parts', 'reference', 'references', 'ref', 'alternates', 'alt', 'rejected', 'review', 'source', 'old', 'tmp', 'temp', 'concept', 'concepts', 'ui', 'maps', 'map']);
const SKIP_WALK = new Set(['node_modules', '.git', '_rejected', 'rejected']);

const rel = p => path.relative(repo, p).split(path.sep).join('/');
const readJson = file => { try { return JSON.parse(readFileSync(file, 'utf8')); } catch { return null; } };
const writeJson = (file, data) => {
  const tmp = `${file}.${process.pid}.tmp`;
  writeFileSync(tmp, `${JSON.stringify(data, null, 2)}\n`);
  renameSync(tmp, file);
};
export const slugify = s => String(s).toLowerCase().normalize('NFKD').replace(/[̀-ͯ]/g, '')
  .replace(/[^a-z0-9]+/g, '_').replace(/^_+|_+$/g, '');
const pretty = slug => slug.replace(/_/g, ' ').replace(/\b\w/g, c => c.toUpperCase());

function walk(dir, out = [], depth = 0) {
  if (!existsSync(dir) || depth > 6) return out;
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    if (SKIP_WALK.has(entry.name.toLowerCase())) continue;
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) walk(full, out, depth + 1);
    else out.push(full);
  }
  return out;
}

// ---------- Route and kind ----------
export function routeOf(text) {
  const t = String(text).toLowerCase();
  if (/hyper3d|rodin|hunyuan|ai 3d/.test(t)) return 'hyper3d';
  if (/studio/.test(t)) return 'studio';
  if (/blender/.test(t)) return 'blender';
  return null;
}
const kindOf = route => (route === 'studio' ? 'world' : route === 'hyper3d' ? 'character' : 'prop');
// Stages that do not apply to a kind start as "skip" (can be changed with set).
const SKIPPED = { world: ['rig', 'anim', 'export'], prop: ['rig', 'anim'], character: [] };

// Route lines in the execution plan: `- <names> · <Hyper3D / Blender / Studio> · <reason>`
export function parsePlan(text) {
  const out = [];
  for (const raw of String(text).split(/\r?\n/)) {
    const line = raw.trim();
    if (!/^[-*]\s/.test(line) || !line.includes(' · ')) continue;
    const body = line.replace(/^[-*]\s+(\[[ xX]\]\s+)?/, '');
    const [names, route] = body.split(' · ');
    const r = routeOf(route || '');
    if (!r || (route || '').length > 60) continue;
    const ticks = [...names.matchAll(/`([^`]+)`/g)].map(m => m[1]);
    const list = ticks.length ? ticks : names.split(/,|\band\b/).map(s => s.trim()).filter(s => s && s.length <= 40 && !/\d+\s/.test(s));
    for (const n of list) { const slug = slugify(n); if (slug) out.push({ slug, name: ticks.length ? pretty(slug) : n, route: r }); }
  }
  return out;
}

// ---------- Which files belong to which asset ----------
const norm = p => p.toLowerCase().replace(/[-\s]+/g, '_');
const tokenMatch = (haystack, slug) => new RegExp(`(^|[^a-z0-9])${slug.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}([^a-z0-9]|$)`).test(haystack);
// Each file goes to the asset with the longest matching slug, so "bed" does not take "bed_frame".
function owner(file, slugs) {
  const h = norm(file);
  let best = null;
  for (const s of slugs) if (tokenMatch(h, s) && (!best || s.length > best.length)) best = s;
  return best;
}

function stagesFor(file) {
  const f = file.toLowerCase();
  const name = path.basename(f);
  const stages = [];
  if (IMAGE.test(f) && /(^|\/)(visuals|ref|reference|references)\//.test(f) && !/\/review\//.test(f)) stages.push('ref');
  if (MODEL.test(f)) stages.push('model');
  if (IMAGE.test(f) && /\/review\//.test(f)) stages.push('check');
  // Whole words only: "RightUpperArm" must not count as "rig", "brunette" not as "run".
  if (/(^|[^a-z])rig(ged|ging)?([^a-z]|$)/.test(name) && /\.(blend|fbx|glb)$/.test(name)) stages.push('rig');
  if (/(^|[^a-z])(anim\w*|clips?|actions?|walk|idle|run)([^a-z]|$)/.test(name) && /\.(blend|fbx|glb|json)$/.test(name)) stages.push('anim');
  if (/\.(fbx|glb|gltf|obj)$/.test(name) && /(export|for_roblox|roblox|r15)/.test(f)) stages.push('export');
  return stages;
}

// Roblox IDs from roblox-ids.md tables or lists: a line naming the asset with a long number.
function robloxIds(dirs) {
  const lines = [];
  for (const d of dirs) {
    const file = path.join(d, 'roblox-ids.md');
    if (existsSync(file)) lines.push(...readFileSync(file, 'utf8').split(/\r?\n/));
  }
  return slug => {
    for (const line of lines) {
      const id = line.match(/\b(\d{6,})\b/);
      if (id && tokenMatch(norm(line), slug)) return id[1];
    }
    return null;
  };
}

// assets/<dir> folders that belong to a card: listed in assets.json, or the
// folder name and the card id start the same way (midnight-mart ↔ midnight-mart-tycoon-defense).
function assetDirsFor(card, manifest) {
  if (manifest?.assetDirs?.length) return manifest.assetDirs.map(d => path.join(repo, d)).filter(existsSync);
  const root = path.join(repo, 'assets');
  if (!existsSync(root)) return [];
  return readdirSync(root, { withFileTypes: true }).filter(e => e.isDirectory())
    .filter(e => { const a = slugify(e.name), b = slugify(card.id); return a === b || b.startsWith(`${a}_`) || a.startsWith(`${b}_`); })
    .map(e => path.join(root, e.name));
}

function emptyAsset(slug, name, route) {
  const kind = kindOf(route);
  const stages = Object.fromEntries(STAGES.map(s => [s, SKIPPED[kind].includes(s) ? 'skip' : 'todo']));
  return { id: slug, name, kind, route: route || null, stages, evidence: {}, robloxId: null, note: '' };
}

// ---------- Scan one card ----------
export function scanCard(card) {
  const dir = path.join(WS, card.folder);
  const file = path.join(dir, 'assets.json');
  const manifest = readJson(file) || { card: card.id, assetDirs: [], assets: [] };
  const byId = new Map(manifest.assets.map(a => [a.id, a]));
  const found = new Map();
  const propose = (slug, name, route) => {
    if (!slug || slug.length < 2) return;
    const prev = found.get(slug);
    if (!prev) found.set(slug, { name, route });
    else if (!prev.route && route) prev.route = route;
  };

  // 1. route lines in the plan
  const plan = path.join(dir, 'execution-plan.md');
  if (existsSync(plan)) for (const a of parsePlan(readFileSync(plan, 'utf8'))) propose(a.slug, a.name, a.route);
  // 2. visuals/<asset>/ folders that hold images
  const visuals = path.join(dir, 'visuals');
  if (existsSync(visuals)) {
    for (const e of readdirSync(visuals, { withFileTypes: true })) {
      if (!e.isDirectory() || e.name.startsWith('_') || NOT_ASSET_DIRS.has(e.name.toLowerCase())) continue;
      if (walk(path.join(visuals, e.name)).some(f => IMAGE.test(f))) propose(slugify(e.name), pretty(slugify(e.name)), null);
    }
  }
  // 3. models in the card's 3d/ folder
  const card3d = path.join(dir, '3d');
  if (existsSync(card3d)) {
    for (const f of readdirSync(card3d)) if (MODEL.test(f)) propose(slugify(path.parse(f).name.replace(/[_-](rodin|pbr|shaded|raw|v\d+|final|rigged|lowpoly|highpoly)\b.*$/i, '')), null, null);
  }
  const dirs = assetDirsFor(card, manifest);
  // 4. assets/<game>/<asset>/ folders
  for (const d of dirs) {
    for (const e of readdirSync(d, { withFileTypes: true })) {
      if (e.isDirectory() && !NOT_ASSET_DIRS.has(e.name.toLowerCase()) && !/^(audio|r15|export|npc|textures?|blender)/i.test(e.name)) {
        if (walk(path.join(d, e.name)).some(f => MODEL.test(f) || IMAGE.test(f))) propose(slugify(e.name), pretty(slugify(e.name)), null);
      }
    }
    // Exported models lying directly in assets/<game>/ or one folder below
    // (assets/midnight-mart/r15/karen.fbx → "karen"); .blend files hold many assets, so not those.
    const exports = [d, ...readdirSync(d, { withFileTypes: true }).filter(e => e.isDirectory()).map(e => path.join(d, e.name))]
      .flatMap(x => readdirSync(x, { withFileTypes: true }).filter(e => e.isFile()).map(e => e.name))
      .filter(n => /\.(fbx|glb|gltf|obj)$/i.test(n));
    for (const n of exports) {
      const slug = slugify(path.parse(n).name.replace(/[_-](rodin|pbr|shaded|raw|v\d+|final|rigged|lowpoly|highpoly|export)\b.*$/i, ''));
      if (slug && !/^(characters?|preview|lineup|template|r15|scene|untitled|export|model|\d+)$/.test(slug)) propose(slug, pretty(slug), null);
    }
  }

  for (const [slug, info] of found) {
    if (!byId.has(slug)) {
      const a = emptyAsset(slug, info.name || pretty(slug), info.route);
      a.auto = true;
      byId.set(slug, a);
      manifest.assets.push(a);
    } else if (!byId.get(slug).route && info.route) {
      const a = byId.get(slug);
      a.route = info.route;
    }
  }
  if (!manifest.assets.length) return null;

  // Evidence: every file in the card and its asset folders, given to its asset.
  const files = [...walk(dir), ...dirs.flatMap(d => walk(d))].map(rel).filter(f => !/assets\.json$|\.(md|html|txt|log)$/i.test(f));
  const slugs = manifest.assets.map(a => a.id);
  const ids = robloxIds([dir, ...dirs]);
  for (const a of manifest.assets) a.evidence = {};
  for (const f of files) {
    const s = owner(f.slice(f.indexOf('/') + 1), slugs);
    if (!s) continue;
    const a = byId.get(s);
    for (const stage of stagesFor(f)) (a.evidence[stage] ||= []).push(f);
  }
  for (const a of manifest.assets) {
    a.stages = { ...Object.fromEntries(STAGES.map(s => [s, 'todo'])), ...a.stages };
    // A found asset that lives in a rig / R15 folder is a character: it needs a rig and animations.
    const files = Object.values(a.evidence).flat();
    if (a.auto && a.kind !== 'character' && files.some(f => /(^|[/_-])(r15|rig|rigged|skeleton|humanoid)([/_.-]|$)/i.test(f))) {
      a.kind = 'character';
      for (const s of ['rig', 'anim', 'export']) if (a.stages[s] === 'skip') a.stages[s] = 'todo';
    }
    const id = ids(a.id);
    if (id && !a.robloxId) a.robloxId = id;
    if (a.robloxId) a.evidence.roblox = [`roblox-ids.md · ${a.robloxId}`];
    for (const stage of STAGES) if (a.stages[stage] === 'todo' && a.evidence[stage]?.length) a.stages[stage] = 'done';
    // Thumbnail: a front view if there is one, a .webp (synced with git) before a .png.
    const refs = (a.evidence.ref || []).filter(f => f.startsWith(`workspace/${card.folder}/`));
    const score = f => (/front/i.test(f) ? 0 : 2) + (/\.webp$/i.test(f) ? 0 : 1);
    a.thumb = refs.sort((x, y) => score(x) - score(y))[0] || null;
  }
  manifest.card = card.id;
  manifest.title = card.title;
  manifest.folder = card.folder;
  manifest.assetDirs = dirs.map(rel);
  manifest.scanned = new Date().toISOString();
  return { file, manifest };
}

function cards() {
  const state = readJson(path.join(WS, 'workspace.json')) || { entities: [] };
  return state.entities.filter(e => e.folder && e.id !== TRACKER_ID && existsSync(path.join(WS, e.folder)));
}
const findCard = id => cards().find(c => c.id === id || c.folder === id) || (() => { throw new Error(`Kartu tidak ditemukan: ${id}`); })();

// ---------- Page ----------
const NEXT = {
  ref: 'Make the reference in Google Flow',
  model: { hyper3d: 'Generate in Hyper3D (Rodin)', blender: 'Model part by part in Blender', studio: 'Build it in Roblox Studio', null: 'Pick a route and model it' },
  check: 'Compare beside the reference in Blender',
  rig: 'Rig in Blender',
  anim: 'Key the animations by hand in Blender',
  export: 'Export for Roblox',
  roblox: 'Upload and record the asset ID',
};
export function nextStep(a) {
  const blocked = STAGES.find(s => a.stages[s] === 'blocked');
  if (blocked) return { stage: blocked, text: `Blocked at ${blocked}${a.note ? ` — ${a.note}` : ''}`, blocked: true };
  const s = STAGES.find(st => !['done', 'skip'].includes(a.stages[st]));
  if (!s) return { stage: null, text: a.robloxId ? `In Roblox · ${a.robloxId}` : 'Finished' };
  const t = NEXT[s];
  return { stage: s, text: `${a.stages[s] === 'doing' ? 'In progress: ' : ''}${typeof t === 'string' ? t : t[a.route] || t.null}` };
}

const esc = s => String(s ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

export function buildPage(manifests) {
  const outDir = path.join(WS, TRACKER_FOLDER);
  mkdirSync(outDir, { recursive: true });
  const data = manifests.map(m => ({
    card: m.card, title: m.title, folder: m.folder,
    assets: m.assets.map(a => ({
      id: a.id, name: a.name, kind: a.kind, route: a.route, stages: a.stages, robloxId: a.robloxId, note: a.note,
      thumb: a.thumb ? `../${a.thumb.replace(/^workspace\//, '')}` : null,
      evidence: a.evidence, next: nextStep(a),
    })),
  }));
  const template = readFileSync(path.join(path.dirname(fileURLToPath(import.meta.url)), 'asset-tracker', 'page.html'), 'utf8');
  const html = template
    .replace('/*__DATA__*/null', JSON.stringify({ built: new Date().toISOString(), stages: STAGES, projects: data }).replace(/</g, '\\u003c'));
  writeFileSync(path.join(outDir, 'index.html'), html);
  registerCard();
  return path.join(outDir, 'index.html');
}

function registerCard() {
  const file = path.join(WS, 'workspace.json');
  const state = readJson(file);
  if (!state) return;
  const d = new Date(); const today = `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`; // local date, not UTC
  let card = state.entities.find(e => e.id === TRACKER_ID);
  if (!card) {
    card = {
      id: TRACKER_ID, title: 'Asset Tracker',
      description: 'Where every asset of every project stands: reference in Flow, model in Hyper3D, Blender or Studio, check, rig, animation, export and Roblox ID. Rebuilt with npm run assets.',
      type: 'group', category: 'dev', created: today, updated: today, folder: TRACKER_FOLDER,
      steps: [{ name: 'Assets', path: 'index.html' }], status: 'active', pinned: false, defaultStep: 0,
    };
    state.entities.unshift(card);
  } else card.updated = today;
  writeJson(file, state);
}

// ---------- CLI ----------
function parseArgs(argv) {
  const pos = []; const opt = {};
  for (let i = 0; i < argv.length; i++) {
    if (argv[i].startsWith('--')) { const k = argv[i].slice(2); opt[k] = argv[i + 1] && !argv[i + 1].startsWith('--') ? argv[++i] : true; } else pos.push(argv[i]);
  }
  return { pos, opt };
}

function loadAll() {
  return cards().map(c => readJson(path.join(WS, c.folder, 'assets.json'))).filter(m => m?.assets?.length);
}

function scan(opt) {
  const list = opt.card ? [findCard(opt.card)] : cards();
  let total = 0;
  for (const c of list) {
    const r = scanCard(c);
    if (!r) continue;
    total += r.manifest.assets.length;
    if (!opt.dry) writeJson(r.file, r.manifest);
    console.log(`${c.id.padEnd(32)} ${String(r.manifest.assets.length).padStart(3)} aset`);
  }
  if (opt.dry) return console.log(`\n(dry run) ${total} aset, tidak ada yang ditulis`);
  const page = buildPage(loadAll());
  console.log(`\nHalaman: ${rel(page)}`);
}

function printList(opt) {
  const all = loadAll().filter(m => !opt.card || m.card === opt.card || m.folder === opt.card);
  const MARK = { done: '●', doing: '◐', todo: '○', skip: '·', blocked: '✗' };
  for (const m of all) {
    const done = m.assets.filter(a => !nextStep(a).stage && !nextStep(a).blocked).length;
    console.log(`\n${m.title}  (${done}/${m.assets.length} selesai)`);
    console.log(`  ${''.padEnd(26)} ${STAGES.map(s => s.slice(0, 3)).join(' ')}`);
    for (const a of m.assets) console.log(`  ${a.name.slice(0, 26).padEnd(26)} ${STAGES.map(s => ` ${MARK[a.stages[s]]} `).join(' ')}  ${nextStep(a).text}`);
  }
}

function edit(cmd, pos, opt) {
  const [cardId, assetName, ...pairs] = pos;
  if (!cardId || !assetName) throw new Error(`Pakai: ${cmd} <card> <asset> ${cmd === 'set' ? 'stage=status …' : ''}`);
  const card = findCard(cardId);
  const file = path.join(WS, card.folder, 'assets.json');
  const manifest = readJson(file) || { card: card.id, title: card.title, folder: card.folder, assetDirs: [], assets: [] };
  const slug = slugify(assetName);
  let a = manifest.assets.find(x => x.id === slug || slugify(x.name) === slug);
  if (opt.route && !ROUTES.includes(opt.route)) throw new Error(`Route harus salah satu: ${ROUTES.join(', ')}`);
  if (opt.kind && !KINDS.includes(opt.kind)) throw new Error(`Kind harus salah satu: ${KINDS.join(', ')}`);
  if (!a) {
    if (cmd === 'set' && !opt.create) throw new Error(`Aset "${assetName}" belum ada di ${card.id}. Tambahkan dulu: add ${card.id} "${assetName}"`);
    a = emptyAsset(slug, assetName, opt.route || null);
    if (opt.kind) { a.kind = opt.kind; a.stages = Object.fromEntries(STAGES.map(s => [s, SKIPPED[opt.kind].includes(s) ? 'skip' : 'todo'])); }
    manifest.assets.push(a);
  }
  if (opt.route) a.route = opt.route;
  if (opt.kind && opt.kind !== a.kind) {
    // Stages that only exist for some kinds follow the new kind; finished or blocked stages stay as they are.
    for (const s of STAGES) {
      if (SKIPPED[opt.kind].includes(s) && a.stages[s] === 'todo') a.stages[s] = 'skip';
      else if (!SKIPPED[opt.kind].includes(s) && a.stages[s] === 'skip') a.stages[s] = 'todo';
    }
    a.kind = opt.kind;
  }
  if (opt.id) a.robloxId = String(opt.id);
  if (typeof opt.note === 'string') a.note = opt.note;
  if (opt.name) a.name = opt.name;
  for (const p of pairs) {
    const [stage, status] = p.split('=');
    if (!STAGES.includes(stage)) throw new Error(`Stage "${stage}" tidak dikenal. Pilihan: ${STAGES.join(', ')}`);
    if (!STATUSES.includes(status)) throw new Error(`Status "${status}" tidak dikenal. Pilihan: ${STATUSES.join(', ')}`);
    a.stages[stage] = status;
  }
  delete a.auto;
  writeJson(file, manifest);
  buildPage(loadAll());
  console.log(`${card.id} · ${a.name}: ${STAGES.map(s => `${s}=${a.stages[s]}`).join(' ')}`);
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const { pos, opt } = parseArgs(process.argv.slice(2));
  const cmd = pos.shift() || 'scan';
  try {
    if (cmd === 'scan') scan(opt);
    else if (cmd === 'list') printList(opt);
    else if (cmd === 'build') console.log(rel(buildPage(loadAll())));
    else if (cmd === 'add' || cmd === 'set') edit(cmd, pos, opt);
    else throw new Error(`Perintah tidak dikenal: ${cmd}. Pilihan: scan, list, add, set, build`);
  } catch (e) {
    console.error(e.message);
    process.exitCode = 1;
  }
}

