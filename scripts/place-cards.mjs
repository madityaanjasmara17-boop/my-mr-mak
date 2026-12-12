#!/usr/bin/env node
// Unified Place & Game ZIP project manager for Mr. Mak Workspace.
//
// Preferred (ZIP bundle containing GDDs, visuals, audio/SFX/voices, maps, etc.):
//   node scripts/place-cards.mjs "C:\path\to\Game_Bundle.zip" [--game "<Game Title>"] [--group "<chat group>"]
//
// Query & open Places (supports shorthand p1, p2, ..., place 1, or numbers 1, 2):
//   node scripts/place-cards.mjs --game "<game>" --list
//   node scripts/place-cards.mjs --game "<game>" --gdd p1
//   node scripts/place-cards.mjs --game "<game>" --gdd 2
//
// Legacy PDF-only fallback (still supported if user sends loose PDFs without a ZIP):
//   node scripts/place-cards.mjs --game "<game>" "<GDD_Place1_....pdf>" "<GDD_Place2_....pdf>" ...
import { copyFile, mkdir, readFile, rename, stat, unlink, writeFile } from 'node:fs/promises';
import { createHash } from 'node:crypto';
import { createReadStream } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { TODO_MARKER, checkProjectCard, scaffoldProjectCard, slug } from '../desktop/service/project-card.mjs';
import { parsePlaceFromPath, parsePlaceRef } from '../desktop/service/places.mjs';
import { appendExecutionLog, formatDuration, localDay, localTimestamp } from '../desktop/service/realtime-log.mjs';
import { importGameZip } from '../desktop/service/zip-import.mjs';
import { saveJson } from '../desktop/service/util.mjs';

const repo = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const registryFile = path.join(repo, 'workspace', 'workspace.json');
const args = { files: [] };
for (let index = 2; index < process.argv.length; index++) {
  const item = process.argv[index];
  if (!item.startsWith('--')) { args.files.push(item); continue; }
  const next = process.argv[index + 1];
  if (next !== undefined && !next.startsWith('--')) { args[item.slice(2)] = next; index++; }
  else args[item.slice(2)] = true;
}
const text = value => (typeof value === 'string' ? value.trim() : '');
const fail = message => { console.error(message); process.exit(1); };
const usage = `Usage: node scripts/place-cards.mjs "<Game_Bundle.zip>" [--game "<title>"] [--group "<chat group>"]
       node scripts/place-cards.mjs --game "<game>" --list
       node scripts/place-cards.mjs --game "<game>" --gdd <p1|p2|1|2>
       node scripts/place-cards.mjs --game "<game>" <GDD_Place1_....pdf> [<GDD_Place2_....pdf> ...]`;

const loadRegistry = async () => JSON.parse((await readFile(registryFile, 'utf8').catch(() => '{"entities":[]}')).replace(/^\uFEFF/, ''));
const fileStamp = () => { const d = new Date(), p = n => String(n).padStart(2, '0'); return `${d.getFullYear()}${p(d.getMonth() + 1)}${p(d.getDate())}-${p(d.getHours())}${p(d.getMinutes())}${p(d.getSeconds())}`; };
const sha = file => new Promise((resolve, reject) => { const hash = createHash('sha256'); createReadStream(file).on('data', chunk => hash.update(chunk)).on('end', () => resolve(hash.digest('hex'))).on('error', reject); });

// If a ZIP bundle is passed, delegate directly to the full ZIP project importer!
const zipInput = args.zip || args.files.find(f => /\.zip$/i.test(f));
if (zipInput) {
  const zipPath = path.resolve(zipInput);
  if (!(await stat(zipPath).catch(() => null))?.isFile()) fail(`ZIP file not found: ${zipPath}`);
  const result = await importGameZip(repo, {
    zipPath,
    title: text(args.game || args.title) || undefined,
    id: text(args.id) || undefined,
    group: text(args.group) || undefined,
    description: text(args.description) || undefined,
    trigger: 'User',
  });
  console.log(JSON.stringify({
    mode: 'zip-bundle',
    created: result.created,
    id: result.entity.id,
    title: result.entity.title,
    folder: result.folder,
    assetsFolder: result.assetsFolder,
    duration: result.duration,
    counts: result.counts,
    places: result.places,
    tabs: result.entity.steps.map(s => `${s.name} -> ${s.path}`),
  }, null, 2));
  process.exit(0);
}

const gameName = text(args.game || args.title);
if (!gameName) fail(`${usage}\n\nProvide a .zip bundle or --game "<game name>".`);
const gameKey = slug(gameName).slice(0, 50).replace(/-$/, '');

function findMatchingPlaces(registry) {
  const entities = registry.entities || [];
  // 1. Unified multi-place card (new ZIP / embedded places model)
  const unified = entities.find(item =>
    Array.isArray(item.places) && item.places.length && (
      item.id === gameKey
      || slug(item.title) === gameKey
      || item.title?.toLowerCase().includes(gameName.toLowerCase())
      || item.id.includes(gameKey)
    )
  );
  if (unified) {
    return {
      mode: 'unified',
      card: unified,
      places: [...unified.places]
        .sort((a, b) => a.number - b.number)
        .map(p => ({
          place: p.number,
          code: p.code || `p${p.number}`,
          name: p.name || `Place ${p.number}`,
          role: p.role || '',
          id: unified.id,
          title: unified.title,
          folder: `workspace/${unified.folder}`,
          gddRel: p.gddPath || '',
          gddSource: p.gddSource || '',
        })),
    };
  }
  // 2. Legacy sibling per-place cards (placeGame + placeNumber)
  const siblings = entities
    .filter(item => (item.placeGame === gameKey || slug(item.placeGameName || '') === gameKey) && Number.isInteger(item.placeNumber))
    .sort((a, b) => a.placeNumber - b.placeNumber);
  return {
    mode: 'sibling',
    card: null,
    places: siblings.map(item => {
      const gdd = (item.steps || []).find(step => /\.pdf$/i.test(String(step.path)) && /\bgdd\b/i.test(step.name || ''));
      return {
        place: item.placeNumber,
        code: `p${item.placeNumber}`,
        name: item.placeName || '',
        role: '',
        id: item.id,
        title: item.title,
        folder: `workspace/${item.folder}`,
        gddRel: gdd?.path || '',
        gddSource: item.gddSource || '',
      };
    }),
  };
}

if (args.list) {
  const registry = await loadRegistry();
  const { mode, places } = findMatchingPlaces(registry);
  console.log(JSON.stringify({
    game: gameName,
    mode,
    places: places.map(p => ({
      place: p.place,
      code: p.code,
      name: p.name,
      ...(p.role ? { role: p.role } : {}),
      id: p.id,
      title: p.title,
      folder: p.folder,
      gdd: p.gddRel ? `${p.folder}/${p.gddRel}` : 'missing',
    })),
  }, null, 2));
  if (!places.length) console.error(`No places found for "${gameName}" yet.`);
  process.exit(0);
}

if (args.gdd !== undefined) {
  const number = parsePlaceRef(args.gdd);
  if (!number) fail(`--gdd takes a place shorthand like p1, p2, or place number (1, 2). Got "${args.gdd}".`);
  const registry = await loadRegistry();
  const { mode, places } = findMatchingPlaces(registry);
  const found = places.find(item => item.place === number);
  if (!found) fail(`No Place ${number} (p${number}) for "${gameName}". Available: ${places.map(item => `${item.code} (${item.name})`).join(', ') || 'none'}.`);
  if (!found.gddRel) fail(`Place ${number} (${found.code}) has no GDD file yet.`);
  console.log(JSON.stringify({
    game: gameName,
    mode,
    place: number,
    code: found.code,
    name: found.name,
    card: found.id,
    gdd: path.join(repo, found.folder, found.gddRel),
    gddSource: found.gddSource || path.basename(found.gddRel),
  }, null, 2));
  process.exit(0);
}

if (!args.files.length) fail(usage);

// Legacy loose PDFs -> now unified into ONE flexible game card with embedded Places (P1, P2, ...)!
const startedAt = performance.now();
const wanted = [];
for (const entry of args.files) {
  const explicit = /^(?:p)?(\d{1,3})=(.+)$/i.exec(entry);
  const file = path.resolve(explicit ? explicit[2] : entry);
  if (!/\.pdf$/i.test(file)) fail(`Expected a .zip bundle or .pdf file: ${file}`);
  if (!(await stat(file).catch(() => null))) fail(`File not found: ${file}`);
  const parsed = parsePlaceFromPath(file);
  const number = explicit ? Number(explicit[1]) : parsed.number;
  if (!number) fail(`No place number in "${path.basename(file)}". Pass it as p1="${file}" or 1="${file}".`);
  if (wanted.some(item => item.number === number)) fail(`Two files are Place ${number} (p${number}).`);
  wanted.push({ number, code: `p${number}`, name: parsed.name || `Place ${number}`, file });
}
wanted.sort((a, b) => a.number - b.number);

const group = text(args.group) || gameName;
const scaffolded = await scaffoldProjectCard(repo, {
  id: gameKey,
  title: gameName,
  cardType: 'game',
  chatGroup: group,
  description: `${gameName}: multi-place game (${wanted.map(p => `${p.code.toUpperCase()} ${p.name}`).join(', ')}).`,
  request: `game ${gameName}`,
});

const folder = path.join(repo, 'workspace', scaffolded.entity.folder);
const registry = await loadRegistry();
const entity = registry.entities.find(item => item.id === scaffolded.entity.id);
entity.places ||= [];

const summary = { mode: 'unified-pdf', game: gameName, id: entity.id, folder: `workspace/${entity.folder}`, places: [] };
for (const place of wanted) {
  const relDir = `places/${place.code}`;
  await mkdir(path.join(folder, relDir), { recursive: true });
  const relGdd = `${relDir}/gdd.pdf`;
  const target = path.join(folder, relDir, 'gdd.pdf');
  let gddState = 'added';
  if (await stat(target).catch(() => null)) {
    if ((await sha(target)) === (await sha(place.file))) gddState = 'unchanged';
    else { await rename(target, path.join(folder, relDir, `gdd-replaced-${fileStamp()}.pdf`)); gddState = 'replaced (old kept)'; }
  }
  if (gddState !== 'unchanged') await copyFile(place.file, target);

  const meta = { number: place.number, code: place.code, name: place.name, gddPath: relGdd, gddSource: path.basename(place.file) };
  const idx = entity.places.findIndex(item => item.number === place.number);
  if (idx >= 0) entity.places[idx] = { ...entity.places[idx], ...meta };
  else entity.places.push(meta);

  const stepExists = entity.steps.find(s => s.path === relGdd);
  if (!stepExists) {
    const planIdx = entity.steps.findIndex(s => s.kind === 'plan' || s.path === 'execution-plan.md');
    const step = { name: `${place.code.toUpperCase()} · GDD`, path: relGdd, place: place.number, kind: 'gdd' };
    if (planIdx >= 0) entity.steps.splice(planIdx, 0, step);
    else entity.steps.push(step);
  }
  summary.places.push({ place: place.number, code: place.code, name: place.name, gdd: `${relGdd} (${gddState})` });
}

entity.places.sort((a, b) => a.number - b.number);
// Drop untouched starter gdd.html if place PDFs were added directly.
const starterGdd = path.join(folder, 'gdd.html');
if (await stat(starterGdd).catch(() => null)) {
  const starterText = await readFile(starterGdd, 'utf8').catch(() => '');
  if (starterText.includes(TODO_MARKER)) {
    await unlink(starterGdd).catch(() => {});
    entity.steps = entity.steps.filter(s => s.path !== 'gdd.html');
  }
}
entity.updated = localDay();
await saveJson(registryFile, registry);

const duration = formatDuration(Math.max(1, Math.round(performance.now() - startedAt)));
await appendExecutionLog(repo, entity.id, {
  time: localTimestamp(),
  duration,
  trigger: 'User',
  done: `Registered ${wanted.length} place GDD PDF(s): ${wanted.map(p => `${p.code.toUpperCase()} (${p.name})`).join(', ')}`,
  files: wanted.map(p => `places/${p.code}/gdd.pdf`).join(', '),
  checked: 'Copied PDFs byte for byte and registered Places',
  next: `Call ${wanted.map(p => p.code).join(' or ')} to work on a place`,
});

console.log(JSON.stringify({ ...summary, duration, check: await checkProjectCard(repo, entity) }, null, 2));
