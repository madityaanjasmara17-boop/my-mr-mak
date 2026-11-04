#!/usr/bin/env node
// Releases a Roblox game with Open Cloud: game passes and developer products with regional
// pricing on, the experience name and description, and the place publish. Every command can
// run twice: items are found by name and updated, never duplicated. The key comes from the
// repository .env (API keys button in Mr. Mak) or the DPAPI file and is never printed.
//
//   node scripts/roblox-release.mjs monetize assets/<game>/release.json [--dry-run]
//   node scripts/roblox-release.mjs experience assets/<game>/release.json [--dry-run]
//   node scripts/roblox-release.mjs publish assets/<game>/release.json --file <place.rbxlx> [--dry-run]
//   node scripts/roblox-release.mjs public assets/<game>/release.json [--dry-run]
//   node scripts/roblox-release.mjs status assets/<game>/release.json
//
// Key permissions: game-pass:read/write, developer-product:read/write, universe-places:write,
// universe:read/write, legacy-universe:manage. Manifest: .agents/skills/roblox-gdd-ship/references/release.md
import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const API = 'https://apis.roblox.com';
const MARKER = 'STUDIO_ONLY_ADMIN_PANEL';
const repo = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const [command, manifestArg, ...rest] = process.argv.slice(2);
const flag = name => rest.includes(`--${name}`);
const option = name => { const at = rest.indexOf(`--${name}`); return at >= 0 ? rest[at + 1] : undefined; };
const dryRun = flag('dry-run');

if (!['monetize', 'experience', 'publish', 'public', 'status'].includes(command) || !manifestArg) {
  console.log('Usage: node scripts/roblox-release.mjs monetize|experience|publish|public|status <release.json> [--file <place.rbxlx>] [--strip-verified] [--dry-run]');
  process.exit(command ? 1 : 0);
}

const blocked = message => { console.error(`BLOCKED: ${message}`); process.exit(2); };
const fail = message => { console.error(message); process.exit(1); };

function apiKey() {
  const values = {};
  try {
    for (const line of readFileSync(path.join(repo, '.env'), 'utf8').split(/\r?\n/)) {
      const match = /^\s*(?:export\s+)?([A-Z0-9_]+)\s*=\s*(.*)$/.exec(line);
      if (match) values[match[1]] = match[2].trim().replace(/^(["'])(.*)\1$/, '$2');
    }
  } catch { /* No .env yet. */ }
  const key = process.env.ROBLOX_OPEN_CLOUD_API_KEY || values.ROBLOX_OPEN_CLOUD_API_KEY;
  if (key) return key;
  const file = path.join(os.homedir(), '.roblox-opencloud', 'apikey.dpapi');
  if (process.platform === 'win32' && existsSync(file)) {
    const script = `$s = Get-Content -LiteralPath '${file.replaceAll("'", "''")}' | ConvertTo-SecureString; [Runtime.InteropServices.Marshal]::PtrToStringBSTR([Runtime.InteropServices.Marshal]::SecureStringToBSTR($s))`;
    return execFileSync('powershell.exe', ['-NoProfile', '-NonInteractive', '-Command', script], { encoding: 'utf8', windowsHide: true }).trim();
  }
  return null;
}

const manifestPath = path.resolve(manifestArg);
if (!existsSync(manifestPath)) fail(`Manifest not found: ${manifestPath}`);
const manifest = JSON.parse(readFileSync(manifestPath, 'utf8'));
const manifestDir = path.dirname(manifestPath);
const universe = String(manifest.universeId || '');
const place = String(manifest.placeId || '');
if (!/^\d+$/.test(universe)) fail('The manifest needs universeId (game.GameId in Studio).');

const key = dryRun ? 'dry-run' : apiKey();
if (!key) blocked('No Roblox Open Cloud key. Add it with the API keys button in Mr. Mak (ROBLOX_OPEN_CLOUD_API_KEY).');

async function call(url, options = {}, scope = '') {
  const response = await fetch(url, { ...options, headers: { 'x-api-key': key, ...(options.headers || {}) } });
  const text = await response.text();
  let value = {};
  if (text) { try { value = JSON.parse(text); } catch { value = { message: text.slice(0, 300) }; } }
  const detail = value.errorMessage || value.message || value.errorCode || text.slice(0, 300);
  if (response.status === 401 || response.status === 403) blocked(`The API key may not do this for universe ${universe} (${response.status}: ${detail}). Give the key ${scope} for this experience.`);
  if (response.status === 429) blocked('Roblox rate limit reached (429). Wait and run the same command again.');
  if (response.status === 409 && String(url).includes('/places/')) fail(`Roblox refused the publish (409: ${detail}). Turn Team Create off for this place, or publish from Studio.`);
  if (!response.ok) { const error = new Error(`Roblox Open Cloud ${response.status}: ${detail}`); error.status = response.status; throw error; }
  return value;
}

const kinds = {
  gamePasses: {
    label: 'game pass', idField: 'gamePassId', listField: 'gamePasses', scope: 'game-pass:read and game-pass:write',
    base: `${API}/game-passes/v1/universes/${universe}/game-passes`,
  },
  developerProducts: {
    label: 'developer product', idField: 'productId', listField: 'developerProducts', scope: 'developer-product:read and developer-product:write',
    base: `${API}/developer-products/v2/universes/${universe}/developer-products`,
  },
};

async function listAll(kind) {
  const items = [];
  let token = '';
  do {
    const page = await call(`${kind.base}/creator?pageSize=50${token ? `&pageToken=${encodeURIComponent(token)}` : ''}`, {}, kind.scope);
    items.push(...(page[kind.listField] || []));
    token = page.nextPageToken || '';
  } while (token);
  return items;
}

function validate(kindName, item) {
  const where = `${kindName} "${item.name}"`;
  if (!item.name) fail(`A ${kindName} item has no name.`);
  if (!Number.isInteger(item.price) || item.price < 1) fail(`${where}: price must be a whole number of Robux, at least 1.`);
  if (item.image && !existsSync(path.resolve(manifestDir, item.image))) fail(`${where}: image not found: ${item.image}`);
}

function form(item) {
  const body = new FormData();
  body.append('name', item.name);
  if (item.description) body.append('description', item.description);
  body.append('price', String(item.price));
  body.append('isForSale', 'true');
  body.append('isRegionalPricingEnabled', 'true');
  body.append('isManagedPricingEnabled', 'true');
  if (item.image) {
    const file = path.resolve(manifestDir, item.image);
    const type = path.extname(file).toLowerCase() === '.png' ? 'image/png' : 'image/jpeg';
    body.append('imageFile', new Blob([readFileSync(file)], { type }), path.basename(file));
  }
  return body;
}

// What Roblox reports back is the proof; what was sent is not.
function check(found, item) {
  const features = found?.priceInformation?.enabledFeatures;
  const regional = Array.isArray(features) ? features.includes('RegionalPricing') : found?.isRegionalPricingEnabled;
  const price = found?.priceInformation?.defaultPriceInRobux ?? found?.defaultPriceInRobux ?? found?.price;
  const problems = [];
  if (!found) problems.push('not found');
  if (found && found.isForSale !== true) problems.push('not for sale');
  if (found && regional !== true) problems.push(regional === undefined ? 'regional pricing not reported by Roblox' : 'regional pricing off');
  if (item && price !== undefined && price !== item.price) problems.push(`price is ${price}, should be ${item.price}`);
  return { regional: regional ?? null, managed: found?.isManagedPricingEnabled ?? null, price: price ?? null, problems };
}

async function report() {
  const rows = [];
  for (const [name, kind] of Object.entries(kinds)) {
    const wanted = manifest[name] || [];
    if (!wanted.length && command !== 'status') continue;
    const live = await listAll(kind);
    const names = new Set(wanted.map(item => item.name));
    for (const item of wanted) {
      const found = live.find(entry => entry.name === item.name);
      rows.push({ kind: kind.label, name: item.name, id: found?.[kind.idField] ?? null, ...check(found, item) });
    }
    for (const found of live.filter(entry => !names.has(entry.name))) {
      rows.push({ kind: kind.label, name: found.name, id: found[kind.idField], ...check(found), notInManifest: true });
    }
  }
  return rows;
}

function saveIds(rows) {
  const out = path.join(manifestDir, 'roblox-ids.json');
  let current = {};
  if (existsSync(out)) { try { current = JSON.parse(readFileSync(out, 'utf8')); } catch { /* Rewritten below. */ } }
  const ids = { ...current, universeId: Number(universe), placeId: Number(place) || null, gamePasses: {}, developerProducts: {} };
  for (const row of rows.filter(entry => entry.id && !entry.notInManifest)) {
    ids[row.kind === 'game pass' ? 'gamePasses' : 'developerProducts'][row.name] = row.id;
  }
  writeFileSync(out, `${JSON.stringify(ids, null, 2)}\n`);
  return path.relative(repo, out);
}

async function monetize() {
  for (const name of Object.keys(kinds)) for (const item of manifest[name] || []) validate(name, item);
  const actions = [];
  for (const [name, kind] of Object.entries(kinds)) {
    const wanted = manifest[name] || [];
    if (!wanted.length) continue;
    if (dryRun) { for (const item of wanted) actions.push({ kind: kind.label, name: item.name, price: item.price, regional: true, image: item.image || null }); continue; }
    const live = await listAll(kind);
    for (const item of wanted) {
      const found = live.find(entry => entry.name === item.name);
      if (found) await call(`${kind.base}/${found[kind.idField]}`, { method: 'PATCH', body: form(item) }, kind.scope);
      else await call(kind.base, { method: 'POST', body: form(item) }, kind.scope);
      actions.push({ kind: kind.label, name: item.name, action: found ? 'updated' : 'created' });
    }
  }
  if (dryRun) return console.log(JSON.stringify({ dryRun: true, universe, actions }, null, 2));
  let rows = await report();
  if (rows.some(row => row.problems.length)) { // Roblox can take a moment to report new settings.
    await new Promise(resolve => setTimeout(resolve, 5000));
    rows = await report();
  }
  const ids = saveIds(rows);
  console.log(JSON.stringify({ actions, ids, items: rows }, null, 2));
  if (rows.some(row => row.problems.length && !row.notInManifest)) fail('Some items did not pass the check. Fix them and run monetize again.');
}

async function experience() {
  const fields = Object.fromEntries(['displayName', 'description'].filter(name => manifest.experience?.[name]).map(name => [name, manifest.experience[name]]));
  if (!Object.keys(fields).length) fail('The manifest has no experience.displayName or experience.description.');
  if (dryRun) return console.log(JSON.stringify({ dryRun: true, universe, fields }, null, 2));
  const mask = Object.keys(fields).join(',');
  const made = await call(`${API}/cloud/v2/universes/${universe}?updateMask=${mask}`, { method: 'PATCH', headers: { 'content-type': 'application/json' }, body: JSON.stringify(fields) }, 'universe:write');
  console.log(JSON.stringify({ displayName: made.displayName, description: made.description, visibility: made.visibility ?? null }, null, 2));
}

async function publish() {
  if (!/^\d+$/.test(place)) fail('The manifest needs placeId (game.PlaceId in Studio).');
  const file = path.resolve(option('file') || '');
  if (!option('file') || !existsSync(file)) fail('Pass the place file with --file <place.rbxlx>.');
  const extension = path.extname(file).toLowerCase();
  if (!['.rbxl', '.rbxlx'].includes(extension)) fail('Roblox publishes only .rbxl and .rbxlx files.');
  const bytes = readFileSync(file);
  if (extension === '.rbxlx') {
    if (bytes.includes(MARKER)) fail(`Refusing to publish: ${path.basename(file)} still contains the Studio-only admin panel (${MARKER}). Run the release gate first.`);
  } else if (!flag('strip-verified')) {
    // .rbxl is compressed, so the marker cannot be searched for here.
    fail('A .rbxl file cannot be scanned for the admin panel. Export .rbxlx, or pass --strip-verified after the release gate reported 0 items.');
  }
  if (dryRun) return console.log(JSON.stringify({ dryRun: true, universe, place, file: path.basename(file), bytes: bytes.length, adminPanelFound: false }, null, 2));
  const type = extension === '.rbxl' ? 'application/octet-stream' : 'application/xml';
  const send = url => call(`${url}?versionType=Published`, { method: 'POST', headers: { 'content-type': type }, body: bytes }, 'universe-places:write');
  let result;
  try {
    result = await send(`${API}/universes/v1/${universe}/places/${place}/versions`);
  } catch (error) {
    if (error.status !== 404) throw error;
    result = await send(`${API}/cloud/v2/universes/${universe}/places/${place}/versions`);
  }
  console.log(JSON.stringify({ published: true, place, versionNumber: result.versionNumber ?? null }, null, 2));
}

async function goPublic() {
  if (dryRun) return console.log(JSON.stringify({ dryRun: true, universe, action: 'activate' }, null, 2));
  await call(`${API}/legacy-develop/v1/universes/${universe}/activate`, { method: 'POST' }, 'legacy-universe:manage');
  const now = await call(`${API}/cloud/v2/universes/${universe}`, {}, 'universe:read');
  console.log(JSON.stringify({ activated: true, visibility: now.visibility ?? null }, null, 2));
}

async function status() {
  const now = await call(`${API}/cloud/v2/universes/${universe}`, {}, 'universe:read');
  const rows = await report();
  if (rows.length) saveIds(rows);
  console.log(JSON.stringify({ universe, displayName: now.displayName, visibility: now.visibility ?? null, items: rows }, null, 2));
  if (rows.some(row => row.problems.length)) process.exitCode = 1;
}

try {
  await { monetize, experience, publish, public: goPublic, status }[command]();
} catch (error) {
  fail(error.message);
}
