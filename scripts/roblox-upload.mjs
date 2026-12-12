#!/usr/bin/env node
// Uploads a model, mesh, audio file or image to Roblox with Open Cloud and prints
// the asset ID. The key comes from the repository .env (API keys button in
// Mr. Mak) or, on Windows, from the DPAPI file in ~/.roblox-opencloud. It is
// never printed.
//
//   node scripts/roblox-upload.mjs --file assets/models/zombie.fbx --type Model --name "Zombie"
//   node scripts/roblox-upload.mjs --file assets/audio/hit.mp3 --type Audio --name "Hit"
//   node scripts/roblox-upload.mjs --file visuals/logo.png --type Decal --name "Logo"
import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync } from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const repo = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const args = Object.fromEntries(process.argv.slice(2).reduce((pairs, value, index, list) => (value.startsWith('--') ? [...pairs, [value.slice(2), list[index + 1]?.startsWith('--') ? true : list[index + 1] ?? true]] : pairs), []));
if (!args.file || args.help) {
  console.log('Usage: node scripts/roblox-upload.mjs --file <path> --type Model|Audio|Decal --name "<display name>" [--description "..."] [--creator <id>] [--group]');
  process.exit(args.help ? 0 : 1);
}

function env() {
  const values = Object.fromEntries(Object.entries(process.env).filter(([name]) => name.startsWith('ROBLOX_')));
  try {
    for (const line of readFileSync(path.join(repo, '.env'), 'utf8').replace(/^\uFEFF/, '').split(/\r?\n/)) {
      const match = /^\s*(?:export\s+)?([A-Z0-9_]+)\s*=\s*(.*)$/.exec(line);
      if (match) values[match[1]] = match[2].trim().replace(/^(["'])(.*)\1$/, '$2');
    }
  } catch { /* No .env yet. */ }
  return values;
}
function apiKey(values) {
  if (values.ROBLOX_OPEN_CLOUD_API_KEY) return values.ROBLOX_OPEN_CLOUD_API_KEY;
  const file = path.join(os.homedir(), '.roblox-opencloud', 'apikey.dpapi');
  if (process.platform === 'win32' && existsSync(file)) {
    const script = `$s = Get-Content -LiteralPath '${file.replaceAll("'", "''")}' | ConvertTo-SecureString; [Runtime.InteropServices.Marshal]::PtrToStringBSTR([Runtime.InteropServices.Marshal]::SecureStringToBSTR($s))`;
    return execFileSync('powershell.exe', ['-NoProfile', '-NonInteractive', '-Command', script], { encoding: 'utf8', windowsHide: true }).trim();
  }
  return null;
}
const blocked = message => { console.error(`BLOCKED: ${message}`); process.exit(2); };

const values = env();
const key = apiKey(values);
if (!key) blocked('No Roblox Open Cloud key. Add it with the API keys button in Mr. Mak (ROBLOX_OPEN_CLOUD_API_KEY).');
const creator = String(args.creator || values.ROBLOX_CREATOR_ID || '').trim();
if (!/^\d+$/.test(creator)) blocked('No Roblox creator ID. Add ROBLOX_CREATOR_ID with the API keys button, or pass --creator <id>.');
const asGroup = args.group === true || String(values.ROBLOX_CREATOR_TYPE || '').toLowerCase() === 'group';

const file = path.resolve(String(args.file));
if (!existsSync(file)) { console.error(`File not found: ${file}`); process.exit(1); }
const types = {
  '.fbx': ['Model', 'model/fbx'], '.glb': ['Model', 'model/gltf-binary'], '.gltf': ['Model', 'model/gltf+json'], '.obj': ['Model', 'model/obj'], '.rbxm': ['Model', 'model/x-rbxm'], '.rbxmx': ['Model', 'model/x-rbxm'],
  '.mp3': ['Audio', 'audio/mpeg'], '.ogg': ['Audio', 'audio/ogg'], '.wav': ['Audio', 'audio/wav'], '.flac': ['Audio', 'audio/flac'],
  '.png': ['Decal', 'image/png'], '.jpg': ['Decal', 'image/jpeg'], '.jpeg': ['Decal', 'image/jpeg'], '.bmp': ['Decal', 'image/bmp'], '.tga': ['Decal', 'image/tga'],
};
const [defaultType, contentType] = types[path.extname(file).toLowerCase()] || [];
if (!contentType) { console.error(`Unsupported file type: ${path.extname(file)}`); process.exit(1); }
const assetType = String(args.type && args.type !== true ? args.type : defaultType);
const displayName = String(args.name && args.name !== true ? args.name : path.basename(file, path.extname(file))).slice(0, 50);

const request = { assetType, displayName, description: String(args.description && args.description !== true ? args.description : displayName).slice(0, 1000), creationContext: { creator: asGroup ? { groupId: creator } : { userId: creator } } };
const form = new FormData();
form.append('request', JSON.stringify(request));
form.append('fileContent', new Blob([readFileSync(file)], { type: contentType }), path.basename(file));

const call = async (url, options = {}) => {
  const response = await fetch(url, { ...options, headers: { 'x-api-key': key, ...options.headers } });
  const text = await response.text();
  let value; try { value = JSON.parse(text); } catch { value = { message: text.slice(0, 300) }; }
  if (response.status === 401 || response.status === 403) blocked(`Roblox refused the key (${response.status}). Check its permissions (asset read/write) and allowed IPs.`);
  if (response.status === 429) blocked('Roblox upload limit reached (429). Wait and try again later.');
  if (!response.ok) { console.error(`Roblox Open Cloud ${response.status}: ${value.message || value.error || text.slice(0, 300)}`); process.exit(1); }
  return value;
};

let operation = await call('https://apis.roblox.com/assets/v1/assets', { method: 'POST', body: form });
const id = String(operation.path || operation.operationId || '').split('/').pop();
for (let attempt = 0; !operation.done && id && attempt < 60; attempt++) {
  await new Promise(resolve => setTimeout(resolve, Math.min(10000, 1000 * (attempt + 1))));
  operation = await call(`https://apis.roblox.com/assets/v1/operations/${id}`);
}
const assetId = operation.response?.assetId;
if (!assetId) { console.error(`Upload accepted but not finished yet. Operation: ${id}. Check again later; do not upload the file twice.`); process.exit(3); }
const status = operation.response?.moderationResult?.moderationState;
console.log(JSON.stringify({ assetId, assetType, displayName, file: path.relative(repo, file), moderation: status || null, uri: `rbxassetid://${assetId}` }, null, 2));
