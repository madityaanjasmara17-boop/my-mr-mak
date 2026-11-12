#!/usr/bin/env node
// Google Drive for every Mr. Mak AI: an MCP server (stdio) and the same tools as a command.
// Talks to the Drive API v3 with the user's own OAuth client (Desktop app) from their Google
// Cloud project. A Google API key (AIza…) cannot write to Drive, so it is not used here.
//
// Files (outside the repository, never committed):
//   %USERPROFILE%/.mrmak/gdrive/client.json  OAuth client downloaded from Google Cloud (Desktop app)
//   %USERPROFILE%/.mrmak/gdrive/token.json   refresh token written by `login`
//   MRMAK_GDRIVE_DIR overrides that folder.
//
// Usage (from the repository root):
//   node scripts/gdrive.mjs login                 opens Google's consent page in the user's AdFree Browser
//   node scripts/gdrive.mjs status
//   node scripts/gdrive.mjs upload <file>... --folder "Mr-Mak/hasil" [--name x.png]
//   node scripts/gdrive.mjs mkdir "Mr-Mak-Colab/ai-3d"
//   node scripts/gdrive.mjs list ["Mr-Mak-Colab/ai-3d"] [--limit 50]
//   node scripts/gdrive.mjs search "goblin"
//   node scripts/gdrive.mjs download <fileId|folder/path/name> <out-file>
//   node scripts/gdrive.mjs colab-secrets         the 3 values for Colab Secrets (GDRIVE_*), for the user to paste
//   node scripts/gdrive.mjs mcp                   MCP server (used by .mcp.json)
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import http from 'node:http';
import crypto from 'node:crypto';
import { spawn } from 'node:child_process';

const DIR = process.env.MRMAK_GDRIVE_DIR || path.join(os.homedir(), '.mrmak', 'gdrive');
const CLIENT_FILE = path.join(DIR, 'client.json');
const TOKEN_FILE = path.join(DIR, 'token.json');
const SCOPE = 'https://www.googleapis.com/auth/drive';
const API = 'https://www.googleapis.com/drive/v3';
const UPLOAD = 'https://www.googleapis.com/upload/drive/v3/files';
const FOLDER = 'application/vnd.google-apps.folder';
const REPO = path.resolve(import.meta.dirname, '..');
const FIELDS = 'id,name,mimeType,size,modifiedTime,webViewLink,parents';

const MIME = {
  png: 'image/png', jpg: 'image/jpeg', jpeg: 'image/jpeg', webp: 'image/webp', gif: 'image/gif',
  mp4: 'video/mp4', webm: 'video/webm', mov: 'video/quicktime', mp3: 'audio/mpeg', wav: 'audio/wav',
  glb: 'model/gltf-binary', gltf: 'model/gltf+json', fbx: 'application/octet-stream', obj: 'text/plain',
  json: 'application/json', md: 'text/markdown', txt: 'text/plain', ipynb: 'application/x-ipynb+json',
  pdf: 'application/pdf', zip: 'application/zip', blend: 'application/octet-stream',
};
const mimeOf = (f) => MIME[path.extname(f).slice(1).toLowerCase()] || 'application/octet-stream';

// ---------- OAuth ----------
function readClient() {
  if (!fs.existsSync(CLIENT_FILE)) throw new Error(`OAuth client belum ada: simpan JSON client (Desktop app) di ${CLIENT_FILE}`);
  const j = JSON.parse(fs.readFileSync(CLIENT_FILE, 'utf8'));
  const c = j.installed || j.web || j;
  if (!c.client_id || !c.client_secret) throw new Error(`${CLIENT_FILE} tidak berisi client_id/client_secret`);
  return c;
}
const saveToken = (t) => { fs.mkdirSync(DIR, { recursive: true }); fs.writeFileSync(TOKEN_FILE, JSON.stringify(t, null, 1), { mode: 0o600 }); };

async function tokenRequest(body) {
  const r = await fetch('https://oauth2.googleapis.com/token', { method: 'POST', headers: { 'content-type': 'application/x-www-form-urlencoded' }, body: new URLSearchParams(body) });
  const j = await r.json();
  if (!r.ok) throw new Error(`token Google ditolak: ${j.error} ${j.error_description || ''}`.trim());
  return j;
}

let cached;
async function accessToken() {
  if (cached && cached.expires_at > Date.now() + 60_000) return cached.access_token;
  if (!fs.existsSync(TOKEN_FILE)) throw new Error('Belum login ke Google Drive: jalankan `node scripts/gdrive.mjs login`');
  const t = JSON.parse(fs.readFileSync(TOKEN_FILE, 'utf8'));
  if (t.access_token && t.expires_at > Date.now() + 60_000) return (cached = t).access_token;
  const c = readClient();
  let j;
  try { j = await tokenRequest({ client_id: c.client_id, client_secret: c.client_secret, refresh_token: t.refresh_token, grant_type: 'refresh_token' }); }
  catch (e) { throw new Error(`${e.message}. Login ulang: node scripts/gdrive.mjs login`); }
  cached = { ...t, access_token: j.access_token, expires_at: Date.now() + j.expires_in * 1000 };
  saveToken(cached);
  return cached.access_token;
}

function openInAdfree(url) {
  // The user's own AdFree Browser (processes/adfree-live.md), never a separate browser.
  const p = spawn(process.execPath, [path.join(REPO, 'scripts', 'adfree.mjs'), 'open', url], { stdio: 'ignore', detached: true, windowsHide: true });
  p.on('error', () => {}); p.unref();
}

async function login({ open = true } = {}) {
  const c = readClient();
  const verifier = crypto.randomBytes(32).toString('base64url');
  const challenge = crypto.createHash('sha256').update(verifier).digest('base64url');
  const state = crypto.randomBytes(12).toString('hex');
  const server = http.createServer();
  await new Promise((r) => server.listen(0, '127.0.0.1', r));
  const redirect = `http://127.0.0.1:${server.address().port}`;
  const url = 'https://accounts.google.com/o/oauth2/v2/auth?' + new URLSearchParams({
    client_id: c.client_id, redirect_uri: redirect, response_type: 'code', scope: SCOPE,
    access_type: 'offline', prompt: 'consent', state, code_challenge: challenge, code_challenge_method: 'S256',
  });
  console.error(`Buka halaman izin Google (AdFree Browser):\n${url}`);
  if (open) openInAdfree(url);
  const code = await new Promise((resolve, reject) => {
    const timer = setTimeout(() => reject(new Error('Login kelamaan (10 menit), jalankan ulang')), 600_000);
    server.on('request', (req, res) => {
      const q = new URL(req.url, redirect).searchParams;
      if (!q.get('code') && !q.get('error')) { res.writeHead(404).end(); return; }
      const ok = q.get('state') === state && q.get('code');
      res.writeHead(200, { 'content-type': 'text/html; charset=utf-8' }).end(ok
        ? '<h2>Mr. Mak tersambung ke Google Drive.</h2><p>Tab ini boleh ditutup.</p>'
        : `<h2>Login gagal: ${q.get('error') || 'state tidak cocok'}</h2>`);
      clearTimeout(timer);
      ok ? resolve(q.get('code')) : reject(new Error(`Login gagal: ${q.get('error') || 'state tidak cocok'}`));
    });
  }).finally(() => server.close());
  const j = await tokenRequest({ client_id: c.client_id, client_secret: c.client_secret, code, code_verifier: verifier, redirect_uri: redirect, grant_type: 'authorization_code' });
  if (!j.refresh_token) throw new Error('Google tidak mengirim refresh token; cabut akses di myaccount.google.com/permissions lalu login ulang');
  cached = { refresh_token: j.refresh_token, access_token: j.access_token, expires_at: Date.now() + j.expires_in * 1000, scope: j.scope };
  saveToken(cached);
  return status();
}

// ---------- Drive API ----------
async function drive(method, url, { query, json, body, headers = {}, raw = false } = {}) {
  const u = new URL(url.startsWith('http') ? url : API + url);
  for (const [k, v] of Object.entries(query || {})) if (v !== undefined) u.searchParams.set(k, v);
  u.searchParams.set('supportsAllDrives', 'true');
  const h = { authorization: `Bearer ${await accessToken()}`, ...headers };
  if (json) h['content-type'] = 'application/json; charset=UTF-8';
  const r = await fetch(u, { method, headers: h, body: json ? JSON.stringify(json) : body });
  if (raw) { if (!r.ok) throw new Error(`Drive ${r.status}: ${await r.text()}`); return r; }
  const text = await r.text();
  const j = text ? JSON.parse(text) : {};
  if (!r.ok) throw new Error(`Drive ${r.status}: ${j.error?.message || text}`);
  return j;
}

const esc = (s) => s.replace(/\\/g, '\\\\').replace(/'/g, "\\'");
const parts = (p) => String(p || '').replace(/\\/g, '/').split('/').map((s) => s.trim()).filter(Boolean)
  .filter((s, i) => !(i === 0 && /^(my ?drive|drive saya)$/i.test(s)));

async function child(parent, name, mime) {
  const q = [`name='${esc(name)}'`, `'${parent}' in parents`, 'trashed=false', mime ? `mimeType='${mime}'` : null].filter(Boolean).join(' and ');
  const { files } = await drive('GET', '/files', { query: { q, fields: `files(${FIELDS})`, pageSize: 10, includeItemsFromAllDrives: 'true' } });
  return files[0];
}

// Folder path like "Mr-Mak-Colab/ai-3d" (a leading "MyDrive/" is ignored) or a folder id.
async function folderId(p, create = false) {
  if (!p) return 'root';
  if (/^[A-Za-z0-9_-]{20,}$/.test(p) && !p.includes('/')) return p;
  let id = 'root';
  for (const name of parts(p)) {
    const f = await child(id, name, FOLDER);
    if (f) { id = f.id; continue; }
    if (!create) throw new Error(`folder tidak ada di Drive: ${p}`);
    id = (await drive('POST', '/files', { query: { fields: 'id' }, json: { name, mimeType: FOLDER, parents: [id] } })).id;
  }
  return id;
}

async function fileByPath(p) {
  if (/^[A-Za-z0-9_-]{20,}$/.test(p) && !p.includes('/')) return drive('GET', `/files/${p}`, { query: { fields: FIELDS } });
  const ps = parts(p); const name = ps.pop();
  const f = await child(await folderId(ps.join('/')), name);
  if (!f) throw new Error(`file tidak ada di Drive: ${p}`);
  return f;
}

async function uploadOne(file, parent, name) {
  const abs = path.resolve(file);
  if (!fs.statSync(abs).isFile()) throw new Error(`bukan file: ${file}`);
  const mime = mimeOf(abs); const size = fs.statSync(abs).size;
  // Resumable session: works for any size, keeps the original type (no Google Docs conversion).
  const start = await drive('POST', UPLOAD, { raw: true, query: { uploadType: 'resumable', fields: FIELDS },
    json: { name: name || path.basename(abs), parents: [parent] }, headers: { 'x-upload-content-type': mime, 'x-upload-content-length': String(size) } });
  const loc = start.headers.get('location');
  const r = await fetch(loc, { method: 'PUT', headers: { 'content-type': mime, 'content-length': String(size) }, body: fs.readFileSync(abs) });
  const j = await r.json();
  if (!r.ok) throw new Error(`upload ${path.basename(abs)} gagal: ${j.error?.message || r.status}`);
  return j;
}

const brief = (f) => ({ id: f.id, name: f.name, folder: f.mimeType === FOLDER, size: f.size ? Number(f.size) : undefined, modified: f.modifiedTime, link: f.webViewLink });

async function status() {
  const a = await drive('GET', '/about', { query: { fields: 'user(displayName,emailAddress),storageQuota(limit,usage)' } });
  const gb = (n) => (n ? (Number(n) / 1e9).toFixed(1) + ' GB' : 'tak terbatas');
  return { account: a.user.emailAddress, name: a.user.displayName, used: gb(a.storageQuota.usage), limit: gb(a.storageQuota.limit), token: TOKEN_FILE };
}
async function upload({ paths, path: one, folder, name }) {
  const files = [].concat(paths || [], one || []);
  if (!files.length) throw new Error('butuh path file');
  const parent = await folderId(folder, true);
  const out = [];
  for (const f of files) out.push(brief(await uploadOne(f, parent, files.length === 1 ? name : undefined)));
  return { folder: folder || 'MyDrive', uploaded: out };
}
async function mkdir({ path: p }) { const id = await folderId(p, true); return brief(await drive('GET', `/files/${id}`, { query: { fields: FIELDS } })); }
async function list({ folder, limit = 50 }) {
  const id = await folderId(folder);
  const { files } = await drive('GET', '/files', { query: { q: `'${id}' in parents and trashed=false`, orderBy: 'folder,modifiedTime desc', pageSize: Math.min(Number(limit) || 50, 1000), fields: `files(${FIELDS})` } });
  return { folder: folder || 'MyDrive', files: files.map(brief) };
}
async function search({ text, limit = 30 }) {
  const { files } = await drive('GET', '/files', { query: { q: `name contains '${esc(text)}' and trashed=false`, orderBy: 'modifiedTime desc', pageSize: Math.min(Number(limit) || 30, 1000), fields: `files(${FIELDS})` } });
  return { files: files.map(brief) };
}
async function download({ file, out }) {
  const f = await fileByPath(file);
  if (f.mimeType.startsWith('application/vnd.google-apps')) throw new Error(`${f.name} adalah file Google (${f.mimeType}); unduh lewat ekspor di Drive`);
  const r = await drive('GET', `/files/${f.id}`, { raw: true, query: { alt: 'media' } });
  const dest = path.resolve(out || f.name);
  fs.mkdirSync(path.dirname(dest), { recursive: true });
  fs.writeFileSync(dest, Buffer.from(await r.arrayBuffer()));
  return { saved: dest, bytes: fs.statSync(dest).size, from: brief(f) };
}

// ---------- MCP ----------
const TOOLS = [
  { name: 'gdrive_status', description: 'Akun Google Drive yang tersambung dan kuotanya. Gagal = belum login (node scripts/gdrive.mjs login).', inputSchema: { type: 'object', properties: {} } },
  { name: 'gdrive_upload', description: 'Upload file lokal (gambar, video, .glb, .ipynb, apa saja) ke folder Google Drive; folder dibuat bila belum ada. Tipe asli dipertahankan. Hasil: id + link tiap file.', inputSchema: { type: 'object', properties: { paths: { type: 'array', items: { type: 'string' }, description: 'path file lokal' }, folder: { type: 'string', description: 'folder Drive, mis. "Mr-Mak-Colab/ai-3d/hasil" (awalan MyDrive/ boleh) atau id folder; kosong = MyDrive' }, name: { type: 'string', description: 'nama di Drive (hanya untuk 1 file)' } }, required: ['paths'] } },
  { name: 'gdrive_mkdir', description: 'Pastikan folder Drive ada (buat bertingkat bila perlu). Hasil: id + link.', inputSchema: { type: 'object', properties: { path: { type: 'string' } }, required: ['path'] } },
  { name: 'gdrive_list', description: 'Isi folder Drive, terbaru dulu.', inputSchema: { type: 'object', properties: { folder: { type: 'string', description: 'path atau id; kosong = MyDrive' }, limit: { type: 'number' } } } },
  { name: 'gdrive_search', description: 'Cari file Drive berdasarkan nama.', inputSchema: { type: 'object', properties: { text: { type: 'string' }, limit: { type: 'number' } }, required: ['text'] } },
  { name: 'gdrive_download', description: 'Unduh file Drive (id atau path "folder/nama") ke file lokal.', inputSchema: { type: 'object', properties: { file: { type: 'string' }, out: { type: 'string', description: 'path lokal tujuan' } }, required: ['file', 'out'] } },
];
const HANDLERS = { gdrive_status: status, gdrive_upload: upload, gdrive_mkdir: mkdir, gdrive_list: list, gdrive_search: search, gdrive_download: download };

function serveMcp() {
  let buf = '';
  const send = (m) => process.stdout.write(JSON.stringify(m) + '\n');
  process.stdin.setEncoding('utf8');
  process.stdin.on('data', (d) => {
    buf += d; let i;
    while ((i = buf.indexOf('\n')) >= 0) { const line = buf.slice(0, i).trim(); buf = buf.slice(i + 1); if (line) handle(line); }
  });
  async function handle(line) {
    let msg; try { msg = JSON.parse(line); } catch { return; }
    const { id, method, params } = msg;
    if (id === undefined) return;
    if (method === 'initialize') return send({ jsonrpc: '2.0', id, result: { protocolVersion: params?.protocolVersion || '2025-06-18', capabilities: { tools: {} }, serverInfo: { name: 'gdrive', version: '1.0.0' },
      instructions: 'Google Drive pengguna lewat Drive API (OAuth akun sendiri). gdrive_upload mengirim file lokal langsung dari disk. Belum login → minta jalankan `node scripts/gdrive.mjs login`.' } });
    if (method === 'ping') return send({ jsonrpc: '2.0', id, result: {} });
    if (method === 'tools/list') return send({ jsonrpc: '2.0', id, result: { tools: TOOLS } });
    if (method === 'tools/call') {
      const fn = HANDLERS[params?.name];
      try {
        if (!fn) throw new Error(`tool tidak dikenal: ${params?.name}`);
        return send({ jsonrpc: '2.0', id, result: { content: [{ type: 'text', text: JSON.stringify(await fn(params.arguments || {}), null, 1) }] } });
      } catch (e) { return send({ jsonrpc: '2.0', id, result: { content: [{ type: 'text', text: 'ERROR: ' + e.message }], isError: true } }); }
    }
    send({ jsonrpc: '2.0', id, error: { code: -32601, message: 'method not found' } });
  }
}

// ---------- CLI ----------
const [cmd, ...rest] = process.argv.slice(2);
const flag = (f) => { const i = rest.indexOf(f); if (i < 0) return undefined; const v = rest[i + 1]; rest.splice(i, 2); return v; };
const print = (o) => console.log(JSON.stringify(o, null, 1));
const run = {
  mcp: () => serveMcp(),
  login: async () => print(await login({ open: !rest.includes('--no-open') })),
  status: async () => print(await status()),
  upload: async () => { const folder = flag('--folder'); const name = flag('--name'); print(await upload({ paths: rest, folder, name })); },
  mkdir: async () => print(await mkdir({ path: rest[0] })),
  list: async () => { const limit = flag('--limit'); print(await list({ folder: rest[0], limit })); },
  search: async () => print(await search({ text: rest.join(' ') })),
  download: async () => print(await download({ file: rest[0], out: rest[1] })),
  // For the user's own terminal only: Colab notebooks upload with these through the Drive API.
  // An agent never reads or types them; the user pastes each into Colab's Secrets panel.
  'colab-secrets': async () => {
    const c = readClient();
    await accessToken();  // fails here with "login ulang" when the sign-in has expired
    const t = JSON.parse(fs.readFileSync(TOKEN_FILE, 'utf8'));
    console.log('Tempel di Colab → ikon kunci (Secrets) → Add new secret, lalu nyalakan Notebook access:\n');
    console.log(`GDRIVE_CLIENT_ID\n${c.client_id}\n`);
    console.log(`GDRIVE_CLIENT_SECRET\n${c.client_secret}\n`);
    console.log(`GDRIVE_REFRESH_TOKEN\n${t.refresh_token}\n`);
    console.log('Rahasia: jangan dibagikan. Setelah `login` ulang, perbarui GDRIVE_REFRESH_TOKEN.');
  },
};
if (!run[cmd]) { console.log(fs.readFileSync(import.meta.filename, 'utf8').split('\n').filter((l) => l.startsWith('//')).slice(0, 20).map((l) => l.slice(3)).join('\n')); process.exit(cmd ? 1 : 0); }
Promise.resolve(run[cmd]()).catch((e) => { console.error('gdrive: ' + e.message); process.exit(1); });
