#!/usr/bin/env node
// Universal Roblox Open Cloud CLI for Mr. Mak Workspace.
// Reads ROBLOX_OPEN_CLOUD_API_KEY, ROBLOX_CREATOR_ID, ROBLOX_CREATOR_TYPE from .env
// (or Windows DPAPI fallback) and NEVER prints or logs the API key.
//
// Usage:
//   node scripts/roblox-opencloud.mjs whoami --universe <universeId>
//   node scripts/roblox-opencloud.mjs upload --file <path> --type Audio|Decal|Model --name "<name>" [--universe <universeId>] [--description "..."] [--creator <id>] [--group]
//   node scripts/roblox-opencloud.mjs grant-access --universe <universeId> --assets <id1,id2,...>
//   node scripts/roblox-opencloud.mjs asset-get --asset <assetId>
//   node scripts/roblox-opencloud.mjs universe-get --universe <universeId>
//   node scripts/roblox-opencloud.mjs universe-patch --universe <universeId> --mask <fields> --body '<json>'
//   node scripts/roblox-opencloud.mjs datastore-list --universe <universeId> [--store <name>] [--prefix <prefix>]
//   node scripts/roblox-opencloud.mjs datastore-get --universe <universeId> --store <name> --entry <key> [--scope global]
//   node scripts/roblox-opencloud.mjs datastore-set --universe <universeId> --store <name> --entry <key> --value '<json>' [--scope global]
//   node scripts/roblox-opencloud.mjs messaging-publish --universe <universeId> --topic <topic> --message '<text>'
//   node scripts/roblox-opencloud.mjs luau-exec --universe <universeId> --place <placeId> --script '<luau>' [--version <v>]
//   node scripts/roblox-opencloud.mjs passes-list --universe <universeId>
//   node scripts/roblox-opencloud.mjs products-list --universe <universeId>
//   node scripts/roblox-opencloud.mjs request --method GET|POST|PATCH|PUT|DELETE --endpoint </path> [--body '<json>']
import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync } from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const repo = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const argv = process.argv.slice(2);
const command = argv[0] && !argv[0].startsWith('--') ? argv[0] : 'help';
const flagArgs = argv.slice(command === 'help' ? 0 : 1);
const args = {};
for (let i = 0; i < flagArgs.length; i++) {
  const token = flagArgs[i];
  if (token.startsWith('--')) {
    const key = token.slice(2);
    const next = flagArgs[i + 1];
    if (next !== undefined && !next.startsWith('--')) {
      args[key] = next;
      i++;
    } else {
      args[key] = true;
    }
  }
}

if (command === 'help' || args.help) {
  console.log([
    'Roblox Open Cloud CLI (reads ROBLOX_OPEN_CLOUD_API_KEY from .env, never prints key)',
    'Commands:',
    '  whoami            --universe <id>                          Verify key & universe owner match',
    '  upload            --file <p> [--type Audio|Decal|Model] [--name <n>] [--universe <id>]',
    '  grant-access      --universe <id> --assets <id1,id2,...>   Grant Experience Use permission to assets',
    '  asset-get         --asset <id>                             Inspect asset metadata & moderation state',
    '  universe-get      --universe <id>                          Fetch universe metadata',
    '  universe-patch    --universe <id> --mask <m> --body <json> Update universe settings',
    '  datastore-list    --universe <id> [--store <name>]         List DataStores or entries',
    '  datastore-get     --universe <id> --store <n> --entry <k>  Read DataStore entry',
    '  datastore-set     --universe <id> --store <n> --entry <k> --value <json>',
    '  messaging-publish --universe <id> --topic <t> --message <m>',
    '  luau-exec         --universe <id> --place <id> --script <luau>',
    '  passes-list       --universe <id>                          List Game Passes',
    '  products-list     --universe <id>                          List Developer Products',
    '  request           --method <M> --endpoint </...> [--body <json>]',
  ].join('\n'));
  process.exit(0);
}

function loadEnv() {
  const values = {};
  for (const [k, v] of Object.entries(process.env)) {
    if (k.startsWith('ROBLOX_') && v) values[k] = v;
  }
  try {
    const raw = readFileSync(path.join(repo, '.env'), 'utf8').replace(/^\uFEFF/, '');
    for (const line of raw.split(/\r?\n/)) {
      const m = /^\s*(?:export\s+)?([A-Z0-9_]+)\s*=\s*(.*)$/.exec(line);
      if (m) values[m[1]] = m[2].trim().replace(/^(["'])(.*)\1$/, '$2');
    }
  } catch { /* No .env yet */ }
  return values;
}

function resolveApiKey(values) {
  if (values.ROBLOX_OPEN_CLOUD_API_KEY) return values.ROBLOX_OPEN_CLOUD_API_KEY;
  const dpapi = path.join(os.homedir(), '.roblox-opencloud', 'apikey.dpapi');
  if (process.platform === 'win32' && existsSync(dpapi)) {
    const ps = `$s = Get-Content -LiteralPath '${dpapi.replaceAll("'", "''")}' | ConvertTo-SecureString; [Runtime.InteropServices.Marshal]::PtrToStringBSTR([Runtime.InteropServices.Marshal]::SecureStringToBSTR($s))`;
    return execFileSync('powershell.exe', ['-NoProfile', '-NonInteractive', '-Command', ps], { encoding: 'utf8', windowsHide: true }).trim();
  }
  return null;
}

const env = loadEnv();
const apiKey = resolveApiKey(env);
if (!apiKey) {
  console.error('BLOCKED: ROBLOX_OPEN_CLOUD_API_KEY is missing in .env.');
  process.exit(2);
}

async function ocFetch(endpoint, options = {}) {
  const url = endpoint.startsWith('https://') ? endpoint : `https://apis.roblox.com${endpoint.startsWith('/') ? endpoint : '/' + endpoint}`;
  const headers = { 'x-api-key': apiKey, ...(options.headers || {}) };
  const res = await fetch(url, { ...options, headers });
  const text = await res.text();
  let json = null;
  try { json = text ? JSON.parse(text) : null; } catch { json = { raw: text.slice(0, 500) }; }
  if (!res.ok) {
    const detail = json?.message || json?.error || json?.errors?.[0]?.message || text.slice(0, 300);
    const err = new Error(`Open Cloud ${res.status} ${options.method || 'GET'} ${endpoint}: ${detail}`);
    err.status = res.status;
    err.body = json;
    throw err;
  }
  return json;
}

async function grantUniverseAccess(assetIds, universeId) {
  const list = Array.isArray(assetIds) ? assetIds : [assetIds];
  const body = JSON.stringify({
    subjectType: 'Universe',
    subjectId: String(universeId),
    action: 'Use',
    requests: list.map(id => ({ assetId: Number(id), grantToDependencies: true })),
  });
  return ocFetch('/asset-permissions-api/v1/assets/permissions', {
    method: 'PATCH',
    headers: { 'Content-Type': 'application/json' },
    body,
  });
}

async function uploadAsset(filePath, opts) {
  const abs = path.resolve(String(filePath));
  if (!existsSync(abs)) throw new Error(`File not found: ${abs}`);
  const creatorId = String(opts.creator || env.ROBLOX_CREATOR_ID || '').trim();
  if (!/^\d+$/.test(creatorId)) throw new Error('ROBLOX_CREATOR_ID is missing or non-numeric.');
  const asGroup = opts.group === true || String(env.ROBLOX_CREATOR_TYPE || '').toLowerCase() === 'group';

  const mimeMap = {
    '.mp3': ['Audio', 'audio/mpeg'], '.ogg': ['Audio', 'audio/ogg'], '.wav': ['Audio', 'audio/wav'], '.flac': ['Audio', 'audio/flac'],
    '.png': ['Decal', 'image/png'], '.jpg': ['Decal', 'image/jpeg'], '.jpeg': ['Decal', 'image/jpeg'], '.bmp': ['Decal', 'image/bmp'], '.tga': ['Decal', 'image/tga'],
    '.fbx': ['Model', 'model/fbx'], '.glb': ['Model', 'model/gltf-binary'], '.gltf': ['Model', 'model/gltf+json'], '.obj': ['Model', 'model/obj'], '.rbxm': ['Model', 'model/x-rbxm'], '.rbxmx': ['Model', 'model/x-rbxm'],
  };
  const ext = path.extname(abs).toLowerCase();
  const [defaultType, contentType] = mimeMap[ext] || [];
  if (!contentType) throw new Error(`Unsupported file extension: ${ext}`);

  const assetType = String(opts.type && opts.type !== true ? opts.type : defaultType);
  const displayName = String(opts.name && opts.name !== true ? opts.name : path.basename(abs, ext)).slice(0, 50);
  const description = String(opts.description && opts.description !== true ? opts.description : displayName).slice(0, 1000);

  const reqPayload = {
    assetType,
    displayName,
    description,
    creationContext: { creator: asGroup ? { groupId: creatorId } : { userId: creatorId } },
  };
  const form = new FormData();
  form.append('request', JSON.stringify(reqPayload));
  form.append('fileContent', new Blob([readFileSync(abs)], { type: contentType }), path.basename(abs));

  let op = await ocFetch('/assets/v1/assets', { method: 'POST', body: form });
  const opId = String(op.path || op.operationId || '').split('/').pop();
  for (let i = 0; !op.done && opId && i < 60; i++) {
    await new Promise(r => setTimeout(r, Math.min(5000, 1000 * (i + 1))));
    op = await ocFetch(`/assets/v1/operations/${opId}`);
  }
  const assetId = op.response?.assetId;
  if (!assetId) throw new Error(`Upload operation ${opId} did not finish with assetId: ${JSON.stringify(op).slice(0, 300)}`);

  let permissionGranted = false;
  let permissionError = null;
  if (opts.universe) {
    try {
      await grantUniverseAccess(assetId, opts.universe);
      permissionGranted = true;
    } catch (e) {
      permissionError = e.message;
    }
  }

  return {
    assetId: String(assetId),
    assetType,
    displayName,
    creatorId,
    file: path.relative(repo, abs),
    moderation: op.response?.moderationResult?.moderationState || null,
    uri: `rbxassetid://${assetId}`,
    permissionGranted,
    permissionError,
  };
}

try {
  let out;
  switch (command) {
    case 'whoami': {
      const universeId = args.universe;
      const u = universeId ? await ocFetch(`/cloud/v2/universes/${universeId}`) : null;
      const ownerStr = u?.user || u?.group || null;
      const ownerId = ownerStr ? ownerStr.split('/').pop() : null;
      out = {
        configuredCreatorId: env.ROBLOX_CREATOR_ID || null,
        configuredCreatorType: env.ROBLOX_CREATOR_TYPE || 'user',
        universe: u ? { id: universeId, displayName: u.displayName, owner: ownerStr, rootPlace: u.rootPlace, visibility: u.visibility } : null,
        creatorMatchesUniverseOwner: ownerId ? ownerId === String(env.ROBLOX_CREATOR_ID || '') : null,
      };
      break;
    }
    case 'upload': {
      if (!args.file) throw new Error('Missing --file');
      out = await uploadAsset(args.file, args);
      break;
    }
    case 'grant-access': {
      if (!args.universe || !args.assets) throw new Error('Missing --universe or --assets');
      const ids = String(args.assets).split(',').map(s => s.trim()).filter(Boolean);
      const res = await grantUniverseAccess(ids, args.universe);
      out = { universeId: String(args.universe), total: ids.length, ok: true, response: res };
      break;
    }
    case 'asset-get': {
      if (!args.asset) throw new Error('Missing --asset');
      out = await ocFetch(`/assets/v1/assets/${args.asset}`);
      break;
    }
    case 'universe-get': {
      if (!args.universe) throw new Error('Missing --universe');
      out = await ocFetch(`/cloud/v2/universes/${args.universe}`);
      break;
    }
    case 'universe-patch': {
      if (!args.universe || !args.mask || !args.body) throw new Error('Missing --universe, --mask, or --body');
      out = await ocFetch(`/cloud/v2/universes/${args.universe}?updateMask=${encodeURIComponent(args.mask)}`, {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: String(args.body),
      });
      break;
    }
    case 'datastore-list': {
      if (!args.universe) throw new Error('Missing --universe');
      if (args.store) {
        const scope = args.scope || 'global';
        const q = args.prefix ? `?filter=${encodeURIComponent(`id.startsWith("${args.prefix}")`)}` : '';
        out = await ocFetch(`/cloud/v2/universes/${args.universe}/data-stores/${encodeURIComponent(args.store)}/scopes/${encodeURIComponent(scope)}/entries${q}`);
      } else {
        out = await ocFetch(`/cloud/v2/universes/${args.universe}/data-stores`);
      }
      break;
    }
    case 'datastore-get': {
      if (!args.universe || !args.store || !args.entry) throw new Error('Missing --universe, --store, or --entry');
      const scope = args.scope || 'global';
      out = await ocFetch(`/cloud/v2/universes/${args.universe}/data-stores/${encodeURIComponent(args.store)}/scopes/${encodeURIComponent(scope)}/entries/${encodeURIComponent(args.entry)}`);
      break;
    }
    case 'datastore-set': {
      if (!args.universe || !args.store || !args.entry || args.value === undefined) throw new Error('Missing --universe, --store, --entry, or --value');
      const scope = args.scope || 'global';
      out = await ocFetch(`/cloud/v2/universes/${args.universe}/data-stores/${encodeURIComponent(args.store)}/scopes/${encodeURIComponent(scope)}/entries/${encodeURIComponent(args.entry)}?allowMissing=true`, {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ value: JSON.parse(String(args.value)) }),
      });
      break;
    }
    case 'messaging-publish': {
      if (!args.universe || !args.topic || !args.message) throw new Error('Missing --universe, --topic, or --message');
      out = await ocFetch(`/cloud/v2/universes/${args.universe}:publishMessage`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ topic: String(args.topic), message: String(args.message) }),
      });
      break;
    }
    case 'luau-exec': {
      if (!args.universe || !args.place || !args.script) throw new Error('Missing --universe, --place, or --script');
      const base = args.version
        ? `/cloud/v2/universes/${args.universe}/places/${args.place}/versions/${args.version}/luau-execution-session-tasks`
        : `/cloud/v2/universes/${args.universe}/places/${args.place}/luau-execution-session-tasks`;
      let task = await ocFetch(base, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ script: String(args.script) }),
      });
      for (let i = 0; task.state === 'PROCESSING' || task.state === 'QUEUED'; i++) {
        if (i > 40) break;
        await new Promise(r => setTimeout(r, 1000));
        task = await ocFetch(`/cloud/v2/${task.path}`);
      }
      out = task;
      break;
    }
    case 'passes-list': {
      if (!args.universe) throw new Error('Missing --universe');
      out = await ocFetch(`/game-passes/v1/universes/${args.universe}/game-passes/creator?pageSize=50`);
      break;
    }
    case 'products-list': {
      if (!args.universe) throw new Error('Missing --universe');
      out = await ocFetch(`/developer-products/v2/universes/${args.universe}/developer-products/creator?pageSize=50`);
      break;
    }
    case 'request': {
      if (!args.endpoint) throw new Error('Missing --endpoint');
      const method = String(args.method || 'GET').toUpperCase();
      const opts = { method };
      if (args.body) {
        opts.headers = { 'Content-Type': 'application/json' };
        opts.body = String(args.body);
      }
      out = await ocFetch(String(args.endpoint), opts);
      break;
    }
    default:
      throw new Error(`Unknown command: ${command}`);
  }
  console.log(JSON.stringify(out, null, 2));
} catch (err) {
  console.error(err.message || String(err));
  if (err.body) console.error(JSON.stringify(err.body, null, 2));
  process.exit(err.status === 401 || err.status === 403 ? 2 : 1);
}
