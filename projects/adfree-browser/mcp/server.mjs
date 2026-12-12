#!/usr/bin/env node
// MCP server (stdio, JSON-RPC) for AdFree Browser. Talks to the browser's
// local control API (127.0.0.1 + token from mcp.json) and starts the browser
// itself when it is not running.
import { spawn } from 'node:child_process';
import { createRequire } from 'node:module';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';

const ROOT = path.resolve(import.meta.dirname, '..');
const require = createRequire(import.meta.url);

function userDataDir() {
  if (process.env.ADFREE_USER_DATA) return path.resolve(process.env.ADFREE_USER_DATA);
  const base = process.platform === 'win32'
    ? (process.env.APPDATA || path.join(os.homedir(), 'AppData', 'Roaming'))
    : process.platform === 'darwin'
      ? path.join(os.homedir(), 'Library', 'Application Support')
      : (process.env.XDG_CONFIG_HOME || path.join(os.homedir(), '.config'));
  return path.join(base, 'adfree-browser');
}
const INFO_FILE = path.join(userDataDir(), 'mcp.json');

function readInfo() { try { return JSON.parse(fs.readFileSync(INFO_FILE, 'utf8')); } catch { return null; } }

async function rawCall(info, name, args) {
  const r = await fetch(`http://127.0.0.1:${info.port}/api/${name}`, {
    method: 'POST',
    headers: { 'content-type': 'application/json', authorization: `Bearer ${info.token}` },
    body: JSON.stringify(args || {}),
    signal: AbortSignal.timeout(120000),
  });
  const out = await r.json();
  if (r.status === 403) throw Object.assign(new Error('forbidden'), { code: 'AUTH' });
  if (!out.ok) throw new Error(out.error || 'gagal');
  return out.result;
}

async function alive() {
  const info = readInfo();
  if (!info) return null;
  try { await rawCall(info, 'ping', {}); return info; } catch { return null; }
}

let starting = null;
async function ensureBrowser() {
  const info = await alive();
  if (info) return info;
  if (!starting) {
    starting = (async () => {
      // launch.json (written by the browser) says how to start it: the
      // installed AdFree Browser.exe, or Electron + the source folder.
      let exe;
      let args;
      try {
        const launch = JSON.parse(fs.readFileSync(path.join(userDataDir(), 'launch.json'), 'utf8'));
        if (launch.exe && fs.existsSync(launch.exe)) { exe = launch.exe; args = launch.args || []; }
      } catch { /* not written yet */ }
      if (!exe) {
        // Installed app: <install>/resources/app.asar.unpacked/mcp/server.mjs
        const installed = path.resolve(ROOT, '..', '..', process.platform === 'win32' ? 'AdFree Browser.exe' : 'adfree-browser');
        if (ROOT.includes('app.asar.unpacked') && fs.existsSync(installed)) { exe = installed; args = []; }
      }
      if (!exe) {
        try { exe = require('electron'); args = [ROOT]; } catch { throw new Error(`AdFree Browser tidak ditemukan. Buka AdFree Browser sekali, atau jalankan "npm install" di ${ROOT}`); }
      }
      if (process.env.ADFREE_USER_DATA) args = [...args, `--user-data=${process.env.ADFREE_USER_DATA}`];
      const env = { ...process.env };
      delete env.ELECTRON_RUN_AS_NODE;
      spawn(exe, args, { cwd: path.dirname(exe), detached: true, stdio: 'ignore', env }).unref();
      for (let i = 0; i < 240; i++) {
        await new Promise((r) => setTimeout(r, 250));
        const ok = await alive();
        if (ok) return ok;
      }
      throw new Error('AdFree Browser tidak bisa dibuka, atau kontrol AI (MCP) dimatikan di Pengaturan → AI & MCP.');
    })().finally(() => { starting = null; });
  }
  return starting;
}

async function api(name, args) {
  const info = await ensureBrowser();
  return rawCall(info, name, args);
}

const tab = { tabId: { type: 'number', description: 'Id tab dari browser_state. Kosong = tab aktif di Jendela AI (tab pengguna hanya dengan tabId, dan tidak pernah dipindah ke depan).' } };
const TOOLS = [
  { name: 'browser_state', description: 'Semua jendela, tab (tabId, judul, url, iklan diblokir) dan akun/profil tiap jendela.', inputSchema: { type: 'object', properties: {} } },
  { name: 'browser_open', description: 'Buka alamat atau kata pencarian di tab baru Jendela AI (jendela sendiri tanpa mencuri fokus; tab dan jendela pengguna tidak disentuh). profileId untuk membuka di akun tertentu.', inputSchema: { type: 'object', properties: { url: { type: 'string', description: 'URL atau kata kunci pencarian' }, newTab: { type: 'boolean', description: 'default true' }, profileId: { type: 'string' }, windowId: { type: 'number' }, background: { type: 'boolean' } }, required: ['url'] } },
  { name: 'browser_navigate', description: 'Di tab yang ada: buka url, atau action back | forward | reload | stop.', inputSchema: { type: 'object', properties: { ...tab, url: { type: 'string' }, action: { type: 'string', enum: ['back', 'forward', 'reload', 'stop'] } } } },
  { name: 'browser_tab', description: 'Kelola tab: activate | close | mute | unmute.', inputSchema: { type: 'object', properties: { ...tab, action: { type: 'string', enum: ['activate', 'close', 'mute', 'unmute'] } }, required: ['action'] } },
  { name: 'browser_read', description: 'Baca isi halaman: judul, url, teks, link, kolom input, tombol.', inputSchema: { type: 'object', properties: { ...tab, maxChars: { type: 'number', description: 'default 6000' }, links: { type: 'number', description: 'jumlah link, default 40' } } } },
  { name: 'browser_screenshot', description: 'Tangkapan layar tab (JPEG).', inputSchema: { type: 'object', properties: { ...tab, width: { type: 'number', description: 'lebar maks px, default 1024' } } } },
  { name: 'browser_click', description: 'Klik elemen (klik mouse sungguhan) lewat CSS selector atau teks yang terlihat.', inputSchema: { type: 'object', properties: { ...tab, selector: { type: 'string' }, text: { type: 'string' }, index: { type: 'number', description: 'urutan jika ada beberapa yang cocok, mulai 0' } } } },
  { name: 'browser_type', description: 'Ketik teks (ketikan sungguhan) ke elemen selector, atau ke elemen yang sedang fokus. submit=true menekan Enter. Jangan untuk sandi/OTP/kartu.', inputSchema: { type: 'object', properties: { ...tab, selector: { type: 'string' }, text: { type: 'string' }, clear: { type: 'boolean', description: 'default true' }, submit: { type: 'boolean' } }, required: ['text'] } },
  { name: 'browser_key', description: 'Tekan satu tombol: Enter, Escape, Tab, Backspace, ArrowDown, PageDown, Space, …', inputSchema: { type: 'object', properties: { ...tab, key: { type: 'string' } }, required: ['key'] } },
  { name: 'browser_scroll', description: 'Gulir halaman: y piksel (negatif = ke atas) atau to: top | bottom.', inputSchema: { type: 'object', properties: { ...tab, y: { type: 'number' }, to: { type: 'string', enum: ['top', 'bottom'] } } } },
  { name: 'browser_wait', description: 'Tunggu sampai selector muncul (timeout ms), atau tunggu ms.', inputSchema: { type: 'object', properties: { ...tab, selector: { type: 'string' }, ms: { type: 'number' }, timeout: { type: 'number' } } } },
  { name: 'browser_eval', description: 'Jalankan JavaScript di halaman dan kembalikan hasilnya (harus bisa diubah ke JSON).', inputSchema: { type: 'object', properties: { ...tab, script: { type: 'string' } }, required: ['script'] } },
  { name: 'browser_profiles', description: 'Akun/profil: list | open {id} | add_email (buka jendela login Google; pengguna sendiri yang login) | set_default {id}.', inputSchema: { type: 'object', properties: { action: { type: 'string', enum: ['list', 'open', 'add_email', 'set_default'] }, id: { type: 'string' } } } },
  { name: 'browser_adblock', description: 'Pemblokir iklan: status | toggle_site {site} (matikan/nyalakan di satu situs) | update_filters.', inputSchema: { type: 'object', properties: { action: { type: 'string', enum: ['status', 'toggle_site', 'update_filters'] }, site: { type: 'string' } } } },
];

const text = (t) => ({ content: [{ type: 'text', text: typeof t === 'string' ? t : JSON.stringify(t, null, 1) }] });

async function call(name, a = {}) {
  const cmd = name.replace(/^browser_/, '');
  if (!TOOLS.some((t) => t.name === name)) throw new Error(`tool tidak dikenal: ${name}`);
  const result = await api(cmd, a);
  if (cmd === 'screenshot') {
    return { content: [{ type: 'image', data: result.data, mimeType: result.mime }, { type: 'text', text: `${result.width}x${result.height}` }] };
  }
  return text(result);
}

// ---------- JSON-RPC over stdio (newline-delimited) ----------
let buf = '';
process.stdin.setEncoding('utf8');
process.stdin.on('data', (d) => {
  buf += d;
  let i;
  while ((i = buf.indexOf('\n')) >= 0) {
    const line = buf.slice(0, i).trim();
    buf = buf.slice(i + 1);
    if (line) handle(line);
  }
});
const send = (m) => process.stdout.write(`${JSON.stringify(m)}\n`);

async function handle(line) {
  let msg;
  try { msg = JSON.parse(line); } catch { return; }
  const { id, method, params } = msg;
  if (id === undefined) return;
  try {
    let result;
    if (method === 'initialize') {
      result = {
        protocolVersion: params?.protocolVersion || '2025-06-18',
        capabilities: { tools: {} },
        serverInfo: { name: 'adfree-browser', version: '0.2.0' },
        instructions: 'Mengendalikan AdFree Browser milik pengguna (browser tanpa iklan). Mulai dengan browser_state. Jangan mengetik sandi, OTP atau data pembayaran; minta pengguna melakukannya.',
      };
    } else if (method === 'tools/list') result = { tools: TOOLS };
    else if (method === 'tools/call') {
      try { result = await call(params.name, params.arguments || {}); } catch (e) { result = { ...text(`Error: ${e.message}`), isError: true }; }
    } else if (method === 'ping') result = {};
    else { send({ jsonrpc: '2.0', id, error: { code: -32601, message: `Method not found: ${method}` } }); return; }
    send({ jsonrpc: '2.0', id, result });
  } catch (e) {
    send({ jsonrpc: '2.0', id, error: { code: -32603, message: e.message } });
  }
}
