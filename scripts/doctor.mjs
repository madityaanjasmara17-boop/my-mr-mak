#!/usr/bin/env node
// Mr. Mak doctor: checks every connection an agent depends on, in one go, and
// says how to fix what is broken — before the work starts, not halfway through.
//
//   npm run doctor                 everything (starts each MCP server once to test it)
//   npm run doctor -- --quick      config, apps and keys only; no MCP server is started
//   npm run doctor -- --only blender,roblox   only the MCP servers whose name matches
//   npm run doctor -- --json       machine-readable result
//
// Read-only: it never opens AdFree Browser, never changes a key, account or
// setting, and never prints a secret (keys are only counted). Exit code 1 when
// something is broken (✗), 0 when everything works or only has warnings (⚠).

import { execFile, spawn } from 'node:child_process';
import { existsSync, readFileSync, statSync } from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { promisify } from 'node:util';

const run = promisify(execFile);
const repo = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const args = process.argv.slice(2);
const flag = name => args.includes(`--${name}`);
const option = name => { const i = args.indexOf(`--${name}`); return i >= 0 ? args[i + 1] : null; };
const QUICK = flag('quick');
const JSON_OUT = flag('json');
const ONLY = (option('only') || '').split(',').map(s => s.trim().toLowerCase()).filter(Boolean);
const isWin = process.platform === 'win32';

const results = [];
const add = (group, name, status, detail, fix = '') => results.push({ group, name, status, detail, fix });
const readJson = file => { try { return JSON.parse(readFileSync(file, 'utf8')); } catch { return null; } };
const readEnv = file => {
  const out = {};
  try {
    for (const line of readFileSync(file, 'utf8').split(/\r?\n/)) {
      const m = line.match(/^\s*([A-Z0-9_]+)\s*=\s*(.*)\s*$/i);
      if (m) out[m[1]] = m[2].replace(/^["']|["']$/g, '');
    }
  } catch { /* no file */ }
  return out;
};
const norm = p => path.resolve(p).toLowerCase().replace(/\\/g, '/');

// ---------- MCP servers: where Claude Code reads them from ----------
function mcpServers() {
  const list = [];
  const claudeJson = readJson(path.join(os.homedir(), '.claude.json')) || {};
  for (const [name, cfg] of Object.entries(claudeJson.mcpServers || {})) list.push({ name, cfg, source: '~/.claude.json (user)' });
  for (const [dir, project] of Object.entries(claudeJson.projects || {})) {
    if (norm(dir) !== norm(repo)) continue;
    for (const [name, cfg] of Object.entries(project.mcpServers || {})) list.push({ name, cfg, source: '~/.claude.json (proyek ini)' });
  }
  for (const [name, cfg] of Object.entries(readJson(path.join(repo, '.mcp.json'))?.mcpServers || {})) list.push({ name, cfg, source: '.mcp.json' });
  // The later source wins in Claude Code's own order (project > user); keep the last one per name.
  const byName = new Map();
  for (const s of list) byName.set(s.name, s);
  return [...byName.values()];
}

async function which(command) {
  if (path.isAbsolute(command)) return existsSync(command) ? command : null;
  try {
    const { stdout } = await run(isWin ? 'where' : 'which', [command], { windowsHide: true });
    return stdout.split(/\r?\n/).find(Boolean) || null;
  } catch { return null; }
}

// Arguments that are clearly file paths on this computer and are missing.
function missingPaths(cfg) {
  const out = [];
  for (const a of [cfg.command, ...(cfg.args || [])]) {
    if (typeof a !== 'string' || a.includes('%') || a.includes('$')) continue;
    const looksAbsolute = /^[a-z]:[\\/]/i.test(a) || (a.startsWith('/') && !isWin);
    const looksRelativeFile = /^[\w.-]+[\\/].+\.(m?js|py|cjs|ts)$/i.test(a);
    if (looksAbsolute && !existsSync(a)) out.push(a);
    else if (looksRelativeFile && !existsSync(path.join(repo, a))) out.push(a);
  }
  return out;
}

// Minimal MCP client over stdio (newline-delimited JSON-RPC).
function stdioSession(cfg, timeoutMs) {
  const child = spawn(cfg.command, cfg.args || [], {
    cwd: repo, env: { ...process.env, ...(cfg.env || {}) }, windowsHide: true, stdio: ['pipe', 'pipe', 'pipe'],
  });
  let buffer = '';
  let stderr = '';
  let nextId = 1;
  const waiting = new Map();
  let dead = null;
  child.stdout.on('data', chunk => {
    buffer += chunk;
    let i;
    while ((i = buffer.indexOf('\n')) >= 0) {
      const line = buffer.slice(0, i).trim();
      buffer = buffer.slice(i + 1);
      if (!line) continue;
      let msg; try { msg = JSON.parse(line); } catch { continue; }
      if (msg.id != null && waiting.has(msg.id)) { waiting.get(msg.id)(msg); waiting.delete(msg.id); }
    }
  });
  child.stderr.on('data', chunk => { stderr = (stderr + chunk).slice(-4000); });
  const fail = reason => { dead ??= reason; for (const resolve of waiting.values()) resolve({ error: { message: dead } }); waiting.clear(); };
  child.on('error', e => fail(e.message));
  child.on('exit', code => fail(`server berhenti (exit ${code})`));
  const request = (method, params = {}, ms = timeoutMs) => new Promise(resolve => {
    if (dead) return resolve({ error: { message: dead } });
    const id = nextId++;
    const timer = setTimeout(() => { waiting.delete(id); resolve({ error: { message: `tidak menjawab dalam ${Math.round(ms / 1000)} dtk` } }); }, ms);
    waiting.set(id, msg => { clearTimeout(timer); resolve(msg); });
    child.stdin.write(`${JSON.stringify({ jsonrpc: '2.0', id, method, params })}\n`);
  });
  const notify = method => { if (!dead) child.stdin.write(`${JSON.stringify({ jsonrpc: '2.0', method })}\n`); };
  const close = () => {
    try { child.stdin.end(); } catch { /* closed */ }
    if (isWin && child.pid) execFile('taskkill', ['/PID', String(child.pid), '/T', '/F'], { windowsHide: true }, () => {});
    else child.kill();
  };
  return { request, notify, close, stderr: () => stderr.trim().split(/\r?\n/).filter(Boolean).slice(-2).join(' | ') };
}

const INIT = { protocolVersion: '2025-06-18', capabilities: {}, clientInfo: { name: 'mrmak-doctor', version: '1.0.0' } };
const toolText = res => (res?.result?.content || []).map(c => c.text || '').join(' ').trim();

// Extra live probes for servers that start fine even when their app is closed.
const PROBES = {
  blender: async (session, tools) => {
    const tool = tools.find(t => t.name === 'execute_blender_code');
    if (!tool) return null;
    const field = Object.keys(tool.inputSchema?.properties || {})[0] || 'code';
    const res = await session.request('tools/call', { name: tool.name, arguments: { [field]: 'result = {"version": bpy.app.version_string}' } }, 15000);
    const text = toolText(res) || res.error?.message || '';
    if (res.error || res.result?.isError || !/\d+\.\d+/.test(text)) {
      // Refused connection = Blender closed or its add-on off: a warning, not a broken setup.
      return { status: /cannot connect|refused|ECONNREFUSED/i.test(text) ? 'warn' : 'fail', detail: `server jalan, tapi Blender tidak menjawab (${text.slice(0, 120) || 'tanpa jawaban'})`, fix: 'Buka Blender dan nyalakan add-on MCP-nya (Edit → Preferences → Add-ons), lalu klik Connect.' };
    }
    return { status: 'ok', detail: `Blender ${text.match(/\d+\.\d+(\.\d+)?/)[0]} terhubung` };
  },
  roblox_studio: async (session, tools) => {
    if (!tools.some(t => t.name === 'list_roblox_studios')) return null;
    const res = await session.request('tools/call', { name: 'list_roblox_studios', arguments: {} }, 15000);
    const text = toolText(res) || res.error?.message || '';
    if (res.error || res.result?.isError || /no (roblox )?studio|not (found|connected|running)|tidak ada|\[\s*\]|^\s*0\b/i.test(text) || !text) {
      return { status: 'warn', detail: `server jalan, tapi tidak ada Roblox Studio yang terhubung (${text.replace(/\s+/g, ' ').slice(0, 90) || 'kosong'})`, fix: 'Buka Roblox Studio dan place-nya; plugin MCP di Studio harus aktif.' };
    }
    return { status: 'ok', detail: `Studio terbuka: ${text.replace(/\s+/g, ' ').slice(0, 100)}` };
  },
};

async function checkStdio({ name, cfg, source }) {
  const group = 'MCP server';
  const missing = missingPaths(cfg);
  if (missing.length) {
    return add(group, name, 'fail', `file/folder tidak ada: ${missing.join(', ')}`,
      `Hapus "${name}" dari ${source} kalau sudah tidak dipakai, atau kembalikan foldernya.`);
  }
  if (!await which(cfg.command)) {
    return add(group, name, 'fail', `perintah "${cfg.command}" tidak ditemukan`, `Pasang ${cfg.command} atau perbaiki path-nya di ${source}.`);
  }
  if (QUICK) return add(group, name, 'skip', 'konfigurasi benar (tidak diuji: --quick)');
  const timeout = Math.max(25000, Number(cfg.timeout) || 0);
  const session = stdioSession(cfg, timeout);
  const started = Date.now();
  try {
    const init = await session.request('initialize', INIT);
    if (init.error) {
      return add(group, name, 'fail', `gagal start: ${init.error.message}${session.stderr() ? ` — ${session.stderr()}` : ''}`,
        `Jalankan perintahnya sendiri untuk melihat errornya: ${cfg.command} ${(cfg.args || []).join(' ')}`);
    }
    session.notify('notifications/initialized');
    const list = await session.request('tools/list');
    const tools = list.result?.tools || [];
    const secs = ((Date.now() - started) / 1000).toFixed(1);
    const probe = PROBES[name.toLowerCase()];
    const extra = probe ? await probe(session, tools) : null;
    if (extra) return add(group, name, extra.status, `${tools.length} tools · ${extra.detail}`, extra.fix || '');
    add(group, name, tools.length ? 'ok' : 'warn', `${tools.length} tools, siap dalam ${secs} dtk`, tools.length ? '' : 'Server jalan tapi tidak memberi tools.');
  } finally {
    session.close();
  }
}

async function checkHttp({ name, cfg }) {
  const group = 'MCP server';
  if (QUICK) return add(group, name, 'skip', `${cfg.url} (tidak diuji: --quick)`);
  try {
    const res = await fetch(cfg.url, {
      method: 'POST',
      headers: { 'content-type': 'application/json', accept: 'application/json, text/event-stream' },
      body: JSON.stringify({ jsonrpc: '2.0', id: 1, method: 'initialize', params: INIT }),
      signal: AbortSignal.timeout(15000),
    });
    if (res.ok) return add(group, name, 'ok', `${new URL(cfg.url).host} menjawab`);
    if (res.status === 401 || res.status === 403) {
      return add(group, name, 'ok', `${new URL(cfg.url).host} menjawab (login lewat Claude Code, bukan dicek di sini)`);
    }
    add(group, name, 'warn', `${new URL(cfg.url).host} menjawab HTTP ${res.status}`, 'Coba lagi nanti; kalau tetap, cek status layanannya.');
  } catch (e) {
    add(group, name, 'fail', `${cfg.url} tidak bisa dihubungi (${e.cause?.code || e.name})`, 'Cek koneksi internet.');
  }
}

// ---------- Apps ----------
async function processRunning(exe) {
  if (!isWin) return run('pgrep', ['-if', exe.replace(/\.exe$/, '')]).then(() => true, () => false);
  const { stdout = '' } = await run('tasklist', ['/FI', `IMAGENAME eq ${exe}`, '/NH'], { windowsHide: true }).catch(() => ({}));
  return stdout.toLowerCase().includes(exe.toLowerCase());
}

async function checkApps() {
  const group = 'Aplikasi';
  // AdFree Browser: checked without starting it (the bridge starts it only for real work).
  try {
    const bridge = await import('./adfree-bridge/client.mjs');
    const exe = bridge.adfreeExecutable();
    if (!exe) add(group, 'AdFree Browser', 'fail', 'belum terpasang', 'Pasang dari projects/adfree-browser (npm run dist) lalu buka sekali.');
    else if (!await bridge.adfreeRunning()) add(group, 'AdFree Browser', 'ok', 'terpasang, sedang tertutup (dibuka otomatis saat agen memakainya)');
    else {
      const info = bridge.readInfo();
      let alive = false;
      if (info?.port && info?.token) {
        alive = await fetch(`http://127.0.0.1:${info.port}/api/ping`, {
          method: 'POST', headers: { 'content-type': 'application/json', authorization: `Bearer ${info.token}` }, body: '{}', signal: AbortSignal.timeout(3000),
        }).then(r => r.ok, () => false);
      }
      add(group, 'AdFree Browser', alive ? 'ok' : 'fail', alive ? 'terbuka, kontrol AI aktif' : 'terbuka, tapi kontrol AI mati',
        alive ? '' : 'Di AdFree Browser: Settings → AI & MCP → nyalakan.');
    }
  } catch (e) {
    add(group, 'AdFree Browser', 'warn', `tidak bisa dicek (${e.message})`);
  }
  const blender = await processRunning(isWin ? 'blender.exe' : 'blender');
  add(group, 'Blender', blender ? 'ok' : 'warn', blender ? 'terbuka' : 'tertutup', blender ? '' : 'Buka Blender sebelum tugas 3D/animasi (agen selalu memakai Blender yang terbuka).');
  const studio = await processRunning(isWin ? 'RobloxStudioBeta.exe' : 'RobloxStudio');
  add(group, 'Roblox Studio', studio ? 'ok' : 'warn', studio ? 'terbuka' : 'tertutup', studio ? '' : 'Buka Roblox Studio dan place-nya sebelum tugas Roblox.');
}

// ---------- Keys and accounts (counted, never printed) ----------
async function checkKeys() {
  const group = 'Kunci & akun';
  const env = { ...readEnv(path.join(repo, '.env')), ...readEnv(path.join(repo, '.env.local')) };
  const has = k => Boolean(env[k] || process.env[k]);

  const robloxKey = has('ROBLOX_OPEN_CLOUD_API_KEY') || has('ROBLOX_API_KEY');
  const creator = has('ROBLOX_CREATOR_ID');
  add(group, 'Roblox Open Cloud', robloxKey && creator ? 'ok' : 'warn',
    robloxKey && creator ? 'API key dan creator ID ada' : `${robloxKey ? '' : 'API key belum ada'}${!robloxKey && !creator ? ', ' : ''}${creator ? '' : 'creator ID belum ada'}`,
    robloxKey && creator ? '' : 'Isi lewat tombol API keys di Mr. Mak (ROBLOX_OPEN_CLOUD_API_KEY, ROBLOX_CREATOR_ID).');

  try {
    const keys = await import('./elevenlabs/keys.mjs');
    const state = keys.loadState();
    const pool = keys.poolOf(state, { ...process.env, ELEVENLABS_API_KEY: env.ELEVENLABS_API_KEY || process.env.ELEVENLABS_API_KEY });
    const thisMonth = keys.monthOf(Date.now());
    const exhausted = state.exhausted.filter(e => e.month >= thisMonth).map(e => e.id);
    const refused = state.refused.map(e => e.id);
    const usable = pool.filter(p => !exhausted.includes(p.id) && !refused.includes(p.id)).length;
    const detail = `${usable} dari ${pool.length} key bisa dipakai${exhausted.length ? ` · ${exhausted.length} habis bulan ini` : ''}${refused.length ? ` · ${refused.length} ditolak` : ''}`;
    add(group, 'ElevenLabs', !pool.length ? 'warn' : usable ? 'ok' : 'fail', pool.length ? detail : 'belum ada API key',
      !pool.length || !usable ? 'Tambah key: npm run voices -- keys add' : refused.length ? 'Ganti key yang ditolak: npm run voices -- keys' : '');
  } catch (e) {
    add(group, 'ElevenLabs', 'warn', `tidak bisa dicek (${e.message})`);
  }

  const colab = readJson(path.join(process.env.MRMAK_COLAB_DIR || path.join(os.homedir(), '.mrmak', 'colab'), 'accounts.json'));
  if (!colab?.accounts?.length) add(group, 'Google Colab', 'warn', 'belum ada akun di rotasi', 'Tambah akun: node scripts/colab-accounts.mjs add <authuser|email>');
  else {
    const now = Date.now();
    const limited = (colab.limits || []).filter(l => Date.parse(l.until) > now);
    const free = colab.accounts.length - new Set(limited.map(l => String(l.account).toLowerCase())).size;
    const soonest = limited.map(l => l.until).sort()[0];
    add(group, 'Google Colab', free > 0 ? 'ok' : 'warn',
      `${free} dari ${colab.accounts.length} akun bebas limit GPU${limited.length ? ` · ${limited.length} kena limit` : ''}`,
      free > 0 ? '' : `Semua akun kena limit; paling cepat bebas ${new Date(soonest).toLocaleString('id-ID')}.`);
  }

  const gdriveToken = path.join(process.env.MRMAK_GDRIVE_DIR || path.join(os.homedir(), '.mrmak', 'gdrive'), 'token.json');
  add(group, 'Google Drive', existsSync(gdriveToken) ? 'ok' : 'warn', existsSync(gdriveToken) ? 'sudah login' : 'belum login',
    existsSync(gdriveToken) ? '' : 'node scripts/gdrive.mjs login');
}

// ---------- Tools on this computer ----------
async function checkTools() {
  const group = 'Perkakas';
  const [major, minor] = process.versions.node.split('.').map(Number);
  const nodeOk = major > 22 || (major === 22 && minor >= 20);
  add(group, 'Node.js', nodeOk ? 'ok' : 'fail', `v${process.versions.node}`, nodeOk ? '' : 'Butuh Node 22.20 atau lebih baru.');
  for (const [name, cmd, fix] of [
    ['uv', 'uv', 'Dibutuhkan colab-mcp dan Blender MCP: https://docs.astral.sh/uv/'],
    ['Git', 'git', 'Pasang Git for Windows.'],
  ]) {
    const found = await which(cmd);
    add(group, name, found ? 'ok' : 'fail', found ? 'ada' : 'tidak ditemukan', found ? '' : fix);
  }
  const nm = path.join(repo, 'node_modules');
  add(group, 'node_modules', existsSync(nm) && statSync(nm).isDirectory() ? 'ok' : 'fail',
    existsSync(nm) ? 'terpasang' : 'belum terpasang', existsSync(nm) ? '' : 'npm install');
}

// ---------- Run ----------
const servers = mcpServers().filter(s => !ONLY.length || ONLY.some(o => s.name.toLowerCase().includes(o)));
const jobs = [
  ...servers.map(s => (s.cfg.url || s.cfg.type === 'http' || s.cfg.type === 'sse' ? checkHttp(s) : checkStdio(s))
    .catch(e => add('MCP server', s.name, 'fail', e.message))),
];
if (!ONLY.length) jobs.push(checkApps(), checkKeys(), checkTools());
await Promise.all(jobs);

const ORDER = ['MCP server', 'Aplikasi', 'Kunci & akun', 'Perkakas'];
results.sort((a, b) => ORDER.indexOf(a.group) - ORDER.indexOf(b.group) || a.name.localeCompare(b.name));
const counts = { ok: 0, warn: 0, fail: 0, skip: 0 };
for (const r of results) counts[r.status]++;

if (JSON_OUT) {
  console.log(JSON.stringify({ at: new Date().toISOString(), counts, results }, null, 2));
} else {
  const color = process.stdout.isTTY && !process.env.NO_COLOR;
  const paint = (code, s) => (color ? `\x1b[${code}m${s}\x1b[0m` : s);
  const ICON = { ok: paint(32, '✓'), warn: paint(33, '⚠'), fail: paint(31, '✗'), skip: paint(90, '·') };
  const width = Math.max(...results.map(r => r.name.length));
  console.log(paint(1, `\nMr. Mak doctor — ${new Date().toLocaleString('id-ID')}${QUICK ? ' (cepat)' : ''}`));
  let current = '';
  for (const r of results) {
    if (r.group !== current) { current = r.group; console.log(`\n${paint(1, r.group)}`); }
    console.log(`  ${ICON[r.status]} ${r.name.padEnd(width)}  ${r.detail}`);
    if (r.fix && r.status !== 'ok') console.log(`${' '.repeat(width + 6)}${paint(36, `→ ${r.fix}`)}`);
  }
  console.log(`\n${paint(32, `${counts.ok} beres`)} · ${paint(33, `${counts.warn} perlu perhatian`)} · ${paint(31, `${counts.fail} rusak`)}${counts.skip ? ` · ${counts.skip} dilewati` : ''}\n`);
}
process.exitCode = counts.fail ? 1 : 0;
setTimeout(() => process.exit(process.exitCode), 500).unref();
