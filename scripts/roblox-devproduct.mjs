#!/usr/bin/env node
// Creates (or finds) a Developer Product for an experience with Open Cloud and prints its product ID.
// An existing product with the same name is reused, so running it twice never makes a duplicate.
// The key comes from the repository .env (API keys button in Mr. Mak) and needs the
// developer-product:read and developer-product:write permissions. It is never printed.
//
//   node scripts/roblox-devproduct.mjs --universe 10773928428 --name "Revive Semua" --price 49 --description "..."
import { readFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const repo = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const args = Object.fromEntries(process.argv.slice(2).reduce((pairs, value, index, list) => (value.startsWith('--') ? [...pairs, [value.slice(2), list[index + 1]?.startsWith('--') ? true : list[index + 1] ?? true]] : pairs), []));
if (!args.universe || !args.name || args.help) {
  console.log('Usage: node scripts/roblox-devproduct.mjs --universe <universeId> --name "<name>" --price <robux> [--description "..."]');
  process.exit(args.help ? 0 : 1);
}

function env() {
  const values = {};
  try {
    for (const line of readFileSync(path.join(repo, '.env'), 'utf8').split(/\r?\n/)) {
      const match = /^\s*(?:export\s+)?([A-Z0-9_]+)\s*=\s*(.*)$/.exec(line);
      if (match) values[match[1]] = match[2].trim().replace(/^(["'])(.*)\1$/, '$2');
    }
  } catch { /* No .env yet. */ }
  return { ...values, ...Object.fromEntries(Object.entries(process.env).filter(([name]) => name.startsWith('ROBLOX_'))) };
}
const blocked = message => { console.error(`BLOCKED: ${message}`); process.exit(2); };

const key = env().ROBLOX_OPEN_CLOUD_API_KEY;
if (!key) blocked('No Roblox Open Cloud key. Add it with the API keys button in Mr. Mak (ROBLOX_OPEN_CLOUD_API_KEY).');
const base = `https://apis.roblox.com/developer-products/v2/universes/${encodeURIComponent(args.universe)}/developer-products`;

const call = async (url, options = {}) => {
  const response = await fetch(url, { ...options, headers: { 'x-api-key': key, ...(options.headers || {}) } });
  const text = await response.text();
  let value; try { value = JSON.parse(text); } catch { value = { errorMessage: text.slice(0, 300) }; }
  if (response.status === 401 || response.status === 403) blocked(`The API key may not manage developer products of universe ${args.universe} (${response.status}: ${value.errorMessage || value.message || ''}). Give the key developer-product:read and developer-product:write for this experience.`);
  if (response.status === 429) blocked('Roblox rate limit reached (429). Wait and try again.');
  if (!response.ok) { console.error(`Roblox Open Cloud ${response.status}: ${value.errorMessage || value.message || text.slice(0, 300)}`); process.exit(1); }
  return value;
};

// reuse a product with the same name
let token = '';
do {
  const page = await call(`${base}/creator?pageSize=50${token ? `&pageToken=${encodeURIComponent(token)}` : ''}`);
  const found = (page.developerProducts || []).find(p => p.name === args.name);
  if (found) {
    console.log(JSON.stringify({ productId: found.productId, name: found.name, isForSale: found.isForSale, created: false }, null, 2));
    process.exit(0);
  }
  token = page.nextPageToken || '';
} while (token);

const form = new FormData();
form.append('name', String(args.name));
if (args.description && args.description !== true) form.append('description', String(args.description));
form.append('isForSale', 'true');
form.append('price', String(Number(args.price) || 0));
const made = await call(base, { method: 'POST', body: form });
console.log(JSON.stringify({ productId: made.productId, name: made.name, isForSale: made.isForSale, price: Number(args.price) || 0, created: true }, null, 2));
