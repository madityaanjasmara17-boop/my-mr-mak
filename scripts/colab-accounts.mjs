#!/usr/bin/env node
// Google Colab account rotation for GPU usage limits and accounts in use.
//
// An account is a Google account already signed in to the user's own AdFree Browser,
// named by its authuser number: Colab opens it at
// colab.research.google.com/?authuser=0, ?authuser=1, ?authuser=3 and so on.
// No password or email is needed, because AdFree Browser keeps the sign-in.
//
// When Colab says the GPU usage limit is reached on one account, that account
// is written to the limit log and the work moves to the next account in the
// list. A limited account is removed from the log, and can be used again, as
// soon as 24 hours have passed in real time.
//
// Accounts in use are never taken: before Colab is opened, the Colab tabs in the
// user's AdFree Browser are read. An account with another agent's colab-mcp page, or a
// notebook whose runtime is running or starting (the user's own work, or an
// agent's), counts as in use, and the next free account is chosen instead, so a
// running session is never disturbed. An account just picked by another agent
// is held for the 60 seconds colab-mcp waits for its page to open.
//
// Real time, not laptop time: every limit is stored as an absolute UTC moment
// taken from an internet clock (the HTTP Date header of Google and Cloudflare),
// and expiry is checked against that clock again. Nothing here counts uptime,
// timers or how long a process has run, so time keeps passing while the laptop
// sleeps, is shut down or its clock is wrong. Without internet the system's
// calendar clock (which also keeps running while the laptop is off) is used,
// corrected by the last offset measured against the internet clock.
//
// State (personal, never in Git): %USERPROFILE%/.mrmak/colab/
//   accounts.json   accounts in rotation order, the current one, the limit log
//   history.jsonl   every add, limit, switch and release, one JSON line each
//
// Usage: node scripts/colab-accounts.mjs <command>     (<akun> = authuser number, e.g. 1)
//   list                              accounts, in use, the limit log and time left (default)
//   add <N> [<N> …] [--email E]       add authuser numbers at the end of the rotation
//   remove <akun>                     take an account out of the rotation
//   current [--authuser]              the account a new Colab connection gets now
//   use <akun>                        make an account the current one by hand
//   limit [akun] [--reason TEXT] [--close-tab]
//                                     log a GPU limit (default: the current account)
//                                     and switch to the next free account
//   detect [--close-tab]              read the open Colab tabs in AdFree; on a GPU
//                                     limit message: limit + switch; on "too many
//                                     sessions": switch away without a limit
//   close-tabs [akun]                 close that account's colab-mcp tab (default: the
//                                     last limited account) so colab-mcp can reconnect;
//                                     the user's own notebooks are never closed
//   release <akun>                    remove an account from the limit log by hand
//   prune                             remove limits older than 24 hours now
//   json                              the whole state with real time, for tools
//   time                              show the real time and where it came from
// Exit codes: 0 fine, 2 wrong usage, 3 BLOCKED (no free account or none set).
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

export const LIMIT_MS = 24 * 60 * 60 * 1000;
// colab-mcp waits 60 s for its page (UI_CONNECTION_TIMEOUT); a fresh pick is held that long.
export const CLAIM_MS = 60 * 1000;
export const stateDir = (env = process.env) => env.MRMAK_COLAB_DIR || path.join(os.homedir(), '.mrmak', 'colab');
const stateFile = env => path.join(stateDir(env), 'accounts.json');
const historyFile = env => path.join(stateDir(env), 'history.jsonl');

// Colab's own words for the GPU usage limit (English and Indonesian UI). Kept
// strict so that ordinary cell output does not count as a limit.
export const LIMIT_PATTERN = /cannot connect to (a )?GPU|can't connect to (a )?GPU|GPU backend|GPU due to usage limits?|usage limits? in Colab|reached your usage limit|tidak dapat terhubung ke (backend )?GPU|batas penggunaan( di)? Colab|batas penggunaan GPU/i;
// The account is already running sessions elsewhere: switch away, but it is not a limit.
export const BUSY_PATTERN = /too many (active )?sessions|terlalu banyak sesi/i;

// ---- Real time --------------------------------------------------------------

const TIME_SOURCES = [
  ['https://www.google.com/generate_204', 'HEAD'],
  ['https://colab.research.google.com/', 'HEAD'],
  ['https://www.cloudflare.com/cdn-cgi/trace', 'GET'],
];

// Offset between the internet clock and this computer's calendar clock, as the
// median of the sources that answered. The Date header is cut to whole seconds,
// so half a second is added back.
export async function measureOffset({ timeoutMs = 5000, fetchImpl = globalThis.fetch } = {}) {
  const answers = await Promise.allSettled(TIME_SOURCES.map(async ([url, method]) => {
    const response = await fetchImpl(url, { method, redirect: 'manual', cache: 'no-store', signal: AbortSignal.timeout(timeoutMs) });
    const local = Date.now();
    const remote = Date.parse(response.headers.get('date') || '');
    if (!Number.isFinite(remote)) throw new Error(`${url}: no Date header`);
    return remote + 500 - local;
  }));
  const offsets = answers.filter(a => a.status === 'fulfilled').map(a => a.value).sort((a, b) => a - b);
  if (!offsets.length) return null;
  return offsets[Math.floor(offsets.length / 2)];
}

// Real "now" in ms since 1970 UTC, plus where it came from.
export async function realNow(state, options = {}) {
  const offset = await measureOffset(options).catch(() => null);
  if (offset !== null) {
    const now = Date.now() + offset;
    state.clock = { offsetMs: Math.round(offset), checkedAt: new Date(now).toISOString(), source: 'internet' };
    return { now, source: 'internet', offsetMs: offset };
  }
  const saved = Number(state.clock?.offsetMs) || 0;
  return { now: Date.now() + saved, source: state.clock ? 'system clock + last internet offset' : 'system clock', offsetMs: saved };
}

// ---- State ------------------------------------------------------------------

const emptyState = () => ({ version: 2, accounts: [], current: null, limits: [], claims: [], clock: null });
const norm = value => String(value ?? '').trim().toLowerCase();
const iso = ms => new Date(ms).toISOString();

// Version 1 named accounts by email; keep such entries working with the email as id.
const upgrade = state => ({
  ...emptyState(), ...state, version: 2,
  accounts: (state.accounts || []).map(a => ({ ...a, id: String(a.id ?? a.authuser ?? a.email), authuser: a.authuser ?? null, email: a.email ?? null })),
  limits: (state.limits || []).map(l => ({ ...l, account: String(l.account ?? l.email) })),
  claims: (state.claims || []).map(c => ({ ...c, account: String(c.account ?? c.email) })),
});

export function loadState(env = process.env) {
  try { return upgrade(JSON.parse(fs.readFileSync(stateFile(env), 'utf8'))); } catch { return emptyState(); }
}

export function saveState(state, env = process.env) {
  fs.mkdirSync(stateDir(env), { recursive: true });
  const file = stateFile(env);
  const temp = `${file}.${process.pid}.tmp`;
  fs.writeFileSync(temp, `${JSON.stringify(state, null, 2)}\n`);
  fs.renameSync(temp, file);
}

export function logHistory(event, env = process.env) {
  fs.mkdirSync(stateDir(env), { recursive: true });
  fs.appendFileSync(historyFile(env), `${JSON.stringify(event)}\n`);
}

// ---- Accounts -----------------------------------------------------------------

// A new account from an authuser number ("3") or, for the old way, an email.
export function makeAccount(value, { email = null, now = Date.now() } = {}) {
  const text = String(value).trim();
  if (/^\d+$/.test(text)) return { id: text, authuser: text, email: email ? norm(email) : null, addedAt: iso(now) };
  if (text.includes('@')) return { id: norm(text), authuser: null, email: norm(text), addedAt: iso(now) };
  return null;
}

// Find by id, authuser number or known email; "authuser=3" works too.
export const findAccount = (state, value) => {
  const key = norm(String(value ?? '').replace(/^authuser=/i, ''));
  if (!key) return null;
  return state.accounts.find(a => norm(a.id) === key) || state.accounts.find(a => norm(a.authuser) === key || (a.email && norm(a.email) === key)) || null;
};
export const idOf = (state, value) => findAccount(state, value)?.id ?? (value == null ? null : String(value));
export const authuserOf = account => (account?.authuser ?? account?.email ?? null);
export const labelOf = (state, value) => {
  const a = typeof value === 'object' && value ? value : findAccount(state, value);
  if (!a) return String(value);
  if (a.authuser == null) return a.email;
  return a.email ? `authuser=${a.authuser} (${a.email})` : `authuser=${a.authuser}`;
};
export const limitOf = (state, value) => { const id = idOf(state, value); return state.limits.find(l => norm(l.account) === norm(id)) || null; };
const usable = (state, account, busy) => !limitOf(state, account.id) && !busy?.has(norm(account.id));

// ---- Rotation logic (pure: give it the real "now" and who is busy) -----------

// Remove every limit whose 24 hours are over. Returns the removed entries.
export function prune(state, now) {
  const released = state.limits.filter(l => Date.parse(l.until) <= now);
  state.limits = state.limits.filter(l => Date.parse(l.until) > now);
  state.claims = (state.claims || []).filter(c => now - Date.parse(c.at) < CLAIM_MS);
  return released;
}

// The next account after `value` that is neither limited nor busy, going round once.
export function nextUsable(state, value, busy = new Map()) {
  const list = state.accounts;
  if (!list.length) return null;
  const from = findAccount(state, value);
  const start = from ? list.indexOf(from) : -1;
  for (let step = 1; step <= list.length; step++) {
    const candidate = list[(start + step + list.length) % list.length];
    if (usable(state, candidate, busy)) return candidate;
  }
  return null;
}

// The account to use: the current one while it is free, else the next free one.
export function pickCurrent(state, busy = new Map()) {
  const current = findAccount(state, state.current);
  if (current && usable(state, current, busy)) return current;
  return nextUsable(state, current ? current.id : null, busy);
}

export function recordLimit(state, value, now, { reason = '', timeSource = '' } = {}) {
  const id = idOf(state, value);
  state.limits = state.limits.filter(l => norm(l.account) !== norm(id));
  const entry = { account: id, limitedAt: iso(now), until: iso(now + LIMIT_MS), reason: String(reason).slice(0, 300), timeSource };
  state.limits.push(entry);
  return entry;
}

// Accounts another agent picked in the last 60 s count as busy.
export function claimedBusy(state, now, busy = new Map()) {
  for (const claim of state.claims || []) {
    if (now - Date.parse(claim.at) < CLAIM_MS && !busy.has(norm(claim.account))) busy.set(norm(claim.account), 'baru dipilih agent lain');
  }
  return busy;
}

export const soonestFree = state => state.limits.map(l => l.until).sort()[0] || null;

// ---- Output -----------------------------------------------------------------

const localTime = value => new Date(value).toLocaleString('id-ID', { dateStyle: 'medium', timeStyle: 'short' });
const left = (value, now) => {
  const ms = Math.min(LIMIT_MS, Math.max(0, Date.parse(value) - now));
  return `${Math.floor(ms / 3600000)}j ${Math.floor((ms % 3600000) / 60000)}m`;
};

export function blockedLine(state, now, busy = new Map()) {
  if (!state.accounts.length) return 'BLOCKED: belum ada akun Colab di rotasi. Tambahkan nomor authuser-nya, misalnya: node scripts/colab-accounts.mjs add 0 1 2';
  const inUse = state.accounts.filter(a => busy.has(norm(a.id)) && !limitOf(state, a.id)).length;
  const free = soonestFree(state);
  const when = free ? ` Limit paling cepat lewat ${localTime(free)} (sisa ${left(free, now)}).` : '';
  if (inUse) return `BLOCKED: tidak ada akun Colab yang bebas: ${inUse} sedang dipakai (agent lain atau pengguna), ${state.limits.length} kena limit GPU.${when}`;
  return `BLOCKED: semua akun Colab (${state.accounts.length}) kena limit GPU.${when}`;
}

function printList(state, now, source, busy, live) {
  const next = pickCurrent(state, busy);
  console.log(`Waktu nyata: ${localTime(now)} (sumber: ${source})`);
  if (!state.accounts.length) { console.log('Belum ada akun. Tambahkan nomor authuser-nya: node scripts/colab-accounts.mjs add 0 1 2'); return; }
  state.accounts.forEach((account, i) => {
    const limit = limitOf(state, account.id);
    const mark = norm(state.current) === norm(account.id) ? '*' : ' ';
    const status = limit ? `LIMIT sejak ${localTime(limit.limitedAt)}, bisa lagi ${localTime(limit.until)} (sisa ${left(limit.until, now)})`
      : busy.has(norm(account.id)) ? `DIPAKAI: ${busy.get(norm(account.id))}` : 'siap';
    console.log(`${mark} ${i + 1}. ${labelOf(state, account)}  ${status}`);
  });
  console.log(live ? `Koneksi Colab baru akan memakai: ${next ? labelOf(state, next) : '-'}` : 'AdFree Browser tidak tersambung: akun yang sedang dipakai tidak bisa dicek sekarang.');
  if (!next) console.log(blockedLine(state, now, busy));
}

// ---- Shared steps for other scripts -----------------------------------------

// Load, prune with real time, keep `current` on a usable account, save. Busy
// accounts do not move `current` here: only a new connection skips them.
export async function refresh({ env = process.env, timeoutMs = 5000, fetchImpl } = {}) {
  const state = loadState(env);
  const { now, source } = await realNow(state, { timeoutMs, fetchImpl });
  const released = prune(state, now);
  for (const entry of released) logHistory({ event: 'release', account: entry.account, at: iso(now), limitedAt: entry.limitedAt, timeSource: source }, env);
  const current = pickCurrent(state);
  if (current && norm(current.id) !== norm(state.current)) {
    logHistory({ event: 'switch', from: state.current, to: current.id, at: iso(now), why: 'current account limited or unset' }, env);
    state.current = current.id;
  }
  if (state.accounts.length || state.limits.length || state.clock) saveState(state, env);
  return { state, now, source, released, current };
}

// Cheap check for hooks: only asks the internet clock when a limit may be over.
export async function refreshIfDue(options = {}) {
  const env = options.env || process.env;
  const state = loadState(env);
  if (!state.limits.length) return null;
  const guess = Date.now() + (Number(state.clock?.offsetMs) || 0);
  const due = state.limits.some(l => Date.parse(l.until) <= guess + 10 * 60 * 1000);
  return due ? refresh(options) : null;
}

// For a new Colab connection: the first free account (not limited, not in use,
// not just picked by another agent), made current and held for 60 s.
export async function chooseForConnection({ env = process.env, timeoutMs = 5000, fetchImpl, busy = new Map() } = {}) {
  const { state, now } = await refresh({ env, timeoutMs, fetchImpl });
  claimedBusy(state, now, busy);
  const chosen = pickCurrent(state, busy);
  if (chosen) {
    if (norm(chosen.id) !== norm(state.current)) {
      const skipped = state.current && busy.has(norm(state.current)) ? `${labelOf(state, state.current)} ${busy.get(norm(state.current))}` : 'current account limited or unset';
      logHistory({ event: 'switch', from: state.current, to: chosen.id, at: iso(now), why: skipped }, env);
      state.current = chosen.id;
    }
    state.claims.push({ account: chosen.id, at: iso(now) });
    saveState(state, env);
  }
  return { chosen, state, now, busy, line: chosen ? null : blockedLine(state, now, busy) };
}

export async function limitAndSwitch(value, { reason = '', env = process.env, fetchImpl, busy = new Map() } = {}) {
  const { state, now, source } = await refresh({ env, fetchImpl });
  const who = value ?? state.current;
  if (who == null) return { ok: false, line: blockedLine(state, now, busy), state, now };
  const entry = recordLimit(state, who, now, { reason, timeSource: source });
  logHistory({ event: 'limit', account: entry.account, at: entry.limitedAt, until: entry.until, reason: entry.reason, timeSource: source }, env);
  const next = nextUsable(state, entry.account, claimedBusy(state, now, busy));
  if (next) {
    logHistory({ event: 'switch', from: entry.account, to: next.id, at: iso(now), why: `GPU limit on ${labelOf(state, entry.account)}` }, env);
    state.current = next.id;
  }
  saveState(state, env);
  const line = next
    ? `SWITCH: ${labelOf(state, entry.account)} kena limit GPU (bisa lagi ${localTime(entry.until)}). Akun berikutnya: ${labelOf(state, next)}.`
    : blockedLine(state, now, busy);
  return { ok: Boolean(next), line, entry, next, state, now };
}

// "Too many sessions" or similar: the account is busy elsewhere. Move on without a limit.
export async function switchAway(value, { why = '', env = process.env, fetchImpl, busy = new Map() } = {}) {
  const { state, now } = await refresh({ env, fetchImpl });
  const who = idOf(state, value ?? state.current);
  if (who != null) busy.set(norm(who), why || 'dipakai di tempat lain');
  const next = nextUsable(state, who, claimedBusy(state, now, busy));
  if (next) {
    logHistory({ event: 'switch', from: who, to: next.id, at: iso(now), why: `${labelOf(state, who)} in use: ${why}`.slice(0, 300) }, env);
    state.current = next.id;
    saveState(state, env);
  }
  const line = next ? `SWITCH: ${labelOf(state, who)} sedang dipakai di tempat lain. Akun berikutnya: ${labelOf(state, next)}.` : blockedLine(state, now, busy);
  return { ok: Boolean(next), line, next, state, now, entry: who != null ? { account: who } : null };
}

// ---- AdFree Browser: read and close Colab tabs -------------------------------

const isColab = url => /^https:\/\/colab\.(research\.)?google\.com\//.test(url || '');
// A colab-mcp page: the token the server put in the address, or its scratch notebook.
export const isMcpTab = url => /mcpProxyToken=|\/notebooks\/empty\.ipynb/.test(url || '');
const isNotebookTab = url => isColab(url) && /\/(drive|notebooks|github|gist|fileId)[/=]/.test(url);

// The authuser number in a Colab address; none means the default account, 0.
export const authuserInUrl = url => decodeURIComponent((String(url).split('#')[0].match(/[?&]authuser=([^&]+)/) || [])[1] || '0');

// Runs in the page: Colab's GPU limit or busy message in open dialogs, alerts
// and toasts (also inside shadow roots), the runtime state from the connect
// button, and the signed-in account's email from the Google account button.
const pageCheck = () => `(() => {
  const limitRe = new RegExp(${JSON.stringify(LIMIT_PATTERN.source)}, 'i');
  const busyRe = new RegExp(${JSON.stringify(BUSY_PATTERN.source)}, 'i');
  const parts = [];
  let button = null;
  const visible = el => { const b = el.getBoundingClientRect(); return b.width > 0 && b.height > 0; };
  const textOf = el => el.shadowRoot ? [...el.shadowRoot.children].map(c => c.innerText || c.textContent || '').join(' ') + ' ' + (el.innerText || '') : (el.innerText || el.textContent || '');
  const walk = root => {
    for (const el of root.querySelectorAll('*')) {
      if (el.shadowRoot) walk(el.shadowRoot);
      const tag = el.tagName.toLowerCase();
      if (tag === 'colab-connect-button' && !button) button = el;
      const dialog = /dialog|toast|snackbar|notification/.test(tag) || ['dialog', 'alertdialog', 'alert', 'status'].includes(el.getAttribute('role'));
      if (dialog && (el.open || el.hasAttribute('open') || visible(el))) parts.push(el.innerText || el.textContent || '');
    }
  };
  walk(document);
  const text = parts.join('\\n').replace(/\\s+/g, ' ');
  const snip = m => m ? text.slice(Math.max(0, m.index - 80), m.index + 200).trim() : null;
  let runtime = 'unknown';
  if (button) {
    const t = textOf(button).replace(/\\s+/g, ' ').trim();
    if (/connecting|allocating|initializing|menghubungkan|mengalokasikan|memulai/i.test(t)) runtime = 'connecting';
    else if (/RAM|Disk|connected|terhubung/i.test(t) && !/^(re)?connect\\b|^hubungkan|^sambungkan/i.test(t)) runtime = 'connected';
    else if (/^(re)?connect\\b|^hubungkan|^sambungkan/i.test(t)) runtime = 'disconnected';
  }
  const labels = [...document.querySelectorAll('[aria-label]')].map(e => e.getAttribute('aria-label')).join(' ');
  const email = (labels.match(/[\\w.+-]+@[\\w-]+(\\.[\\w-]+)+/) || [])[0] || null;
  return { limit: snip(text.match(limitRe)), busy: snip(text.match(busyRe)), runtime, email };
})()`;

// Never starts AdFree Browser: without it running there are no Colab tabs.
async function withBridge(fn, bridge = null) {
  if (bridge) return fn(bridge);
  const { Bridge } = await import('./adfree-bridge/client.mjs');
  const own = new Bridge({ client: 'colab-accounts' });
  try {
    if (!(await own.tryConnect())) throw new Error('AdFree Browser tidak terbuka, atau kontrol AI-nya mati (Pengaturan → AI & MCP)');
    return await fn(own);
  } finally { own.close(); }
}

const unwrap = raw => raw?.result ?? raw?.value ?? raw;

const tabList = async bridge => {
  const tabs = await bridge.call('tabs', {}, { timeoutMs: 10000 });
  return (Array.isArray(tabs) ? tabs : tabs?.tabs || tabs?.result || []).filter(t => isColab(t.url));
};

const readTab = async (bridge, tab) => unwrap(await bridge.call('evaluate', { tabId: tab.tabId, expression: pageCheck() }, { timeoutMs: 10000 }).catch(() => null));

// Which rotation account a tab belongs to: the authuser number in its address
// (none = 0), else the email Colab shows when it is known for an account.
export const accountOfTab = (state, tab, pageEmail, fallback = state.current) => {
  const byNumber = findAccount(state, authuserInUrl(tab.url));
  if (byNumber) return byNumber.id;
  const byEmail = pageEmail ? state.accounts.find(a => a.email && norm(a.email) === norm(pageEmail)) : null;
  return byEmail ? byEmail.id : fallback;
};

// Accounts in use right now, from the Colab tabs in the user's AdFree Browser:
// a colab-mcp page (another agent holds it) always, a notebook when its runtime
// is running, starting or cannot be read. A notebook whose runtime is plainly
// disconnected uses no GPU and does not count.
export async function busyAccounts(state, { bridge = null } = {}) {
  return withBridge(async b => {
    const busy = new Map();
    for (const tab of await tabList(b)) {
      const mcp = isMcpTab(tab.url);
      if (!mcp && !isNotebookTab(tab.url)) continue;
      const page = await readTab(b, tab);
      if (!mcp && page?.runtime === 'disconnected') continue;
      const owner = accountOfTab(state, tab, page?.email, null);
      if (owner == null || busy.has(norm(owner))) continue;
      busy.set(norm(owner), mcp ? 'tab colab-mcp sebuah agent terbuka' : `notebook Colab dengan runtime ${page?.runtime === 'unknown' || !page ? 'yang tidak terbaca (dianggap jalan)' : page.runtime === 'connected' ? 'berjalan' : 'sedang menyambung'}`);
    }
    return busy;
  }, bridge);
}

// Close the colab-mcp tabs of an account after the notebook was saved, so
// colab-mcp can connect again with the next account (it serves one Colab page
// at a time). Only colab-mcp pages are closed, never a notebook the user opened.
export async function closeColabTabs(value, state) {
  const id = idOf(state, value);
  return withBridge(async bridge => {
    const closed = [];
    for (const tab of await tabList(bridge)) {
      if (!isMcpTab(tab.url)) continue;
      const page = await readTab(bridge, tab);
      if (norm(accountOfTab(state, tab, page?.email, id)) !== norm(id)) continue;
      await bridge.call('tab_close', { tabId: tab.tabId });
      closed.push(tab.url.replace(/mcpProxyToken=[^&]+/, 'mcpProxyToken=***'));
    }
    return closed;
  });
}

// Colab tabs that show the GPU limit or the busy message, with their account.
export async function detect(state) {
  return withBridge(async bridge => {
    const found = [];
    for (const tab of await tabList(bridge)) {
      const page = await readTab(bridge, tab);
      if (page?.limit || page?.busy) found.push({ tabId: tab.tabId, mcp: isMcpTab(tab.url), account: accountOfTab(state, tab, page.email), kind: page.limit ? 'limit' : 'busy', message: page.limit || page.busy });
    }
    // colab-mcp pages first: those are the agents' sessions.
    return found.sort((a, b) => Number(b.mcp) - Number(a.mcp));
  });
}

// ---- CLI ----------------------------------------------------------------------

function parse(argv) {
  const args = { _: [] };
  for (let i = 0; i < argv.length; i++) {
    const word = argv[i];
    if (word.startsWith('--')) {
      const key = word.slice(2);
      const value = argv[i + 1] && !argv[i + 1].startsWith('--') ? argv[++i] : true;
      args[key] = value;
    } else args._.push(word);
  }
  return args;
}

const liveBusy = async state => {
  try { return { busy: await busyAccounts(state), live: true }; } catch { return { busy: new Map(), live: false }; }
};

async function closeAfter(result, args) {
  if (!result.entry || !args['close-tab']) return;
  const closed = await closeColabTabs(result.entry.account, result.state).catch(error => { console.log(`Tab colab-mcp tidak bisa ditutup: ${error.message}`); return []; });
  if (closed.length) console.log(`Tab colab-mcp ditutup: ${closed.length}. Panggil open_colab_browser_connection lagi.`);
}

async function main(argv) {
  const args = parse(argv);
  const command = args._[0] || 'list';
  const target = args._[1];
  const fail = (message, code = 2) => { console.error(message); process.exitCode = code; };
  const known = async () => {
    const r = await refresh();
    const account = findAccount(r.state, target);
    if (!account) { fail(`${target ?? '(kosong)'} tidak ada di rotasi. Lihat: node scripts/colab-accounts.mjs list`); return null; }
    return { ...r, account };
  };

  if (command === 'time') {
    const state = loadState();
    const { now, source, offsetMs } = await realNow(state);
    if (state.accounts.length || state.clock) saveState(state);
    console.log(`${iso(now)}  (${localTime(now)}, sumber: ${source}, selisih jam laptop: ${Math.round(offsetMs / 1000)} detik)`);
    return;
  }

  if (command === 'add') {
    const values = args._.slice(1);
    if (!values.length) return fail('Pakai: add <nomor authuser> [<nomor> …], misalnya: add 0 1 3');
    const { state, now } = await refresh();
    for (const value of values) {
      const account = makeAccount(value, { email: typeof args.email === 'string' && values.length === 1 ? args.email : null, now });
      if (!account) { fail(`"${value}" bukan nomor authuser (0, 1, 2, …).`); continue; }
      if (findAccount(state, account.id)) { console.log(`${labelOf(state, account.id)} sudah ada di rotasi.`); continue; }
      state.accounts.push(account);
      if (state.current == null) state.current = account.id;
      logHistory({ event: 'add', account: account.id, at: iso(now) });
      console.log(`Ditambahkan: ${labelOf(state, account)} (urutan ${state.accounts.length}) → colab.research.google.com/?authuser=${authuserOf(account)}`);
    }
    saveState(state);
    return;
  }

  if (command === 'remove') {
    const r = await known(); if (!r) return;
    const { state, now, account } = r;
    state.accounts = state.accounts.filter(a => a !== account);
    state.limits = state.limits.filter(l => norm(l.account) !== norm(account.id));
    if (norm(state.current) === norm(account.id)) state.current = pickCurrent(state)?.id ?? null;
    saveState(state);
    logHistory({ event: 'remove', account: account.id, at: iso(now) });
    console.log(`Dihapus dari rotasi: ${labelOf(state, account)}.`);
    return;
  }

  if (command === 'use') {
    const r = await known(); if (!r) return;
    const { state, now, account } = r;
    if (limitOf(state, account.id)) console.log(`Peringatan: ${labelOf(state, account)} masih tercatat kena limit sampai ${localTime(limitOf(state, account.id).until)}.`);
    logHistory({ event: 'switch', from: state.current, to: account.id, at: iso(now), why: 'set by hand' });
    state.current = account.id;
    saveState(state);
    console.log(`Akun sekarang: ${labelOf(state, account)}.`);
    return;
  }

  if (command === 'release') {
    const r = await known(); if (!r) return;
    const { state, now, account } = r;
    const limit = limitOf(state, account.id);
    if (!limit) return fail(`${labelOf(state, account)} tidak ada di catatan limit.`);
    state.limits = state.limits.filter(l => l !== limit);
    saveState(state);
    logHistory({ event: 'release', account: account.id, at: iso(now), limitedAt: limit.limitedAt, why: 'by hand' });
    console.log(`Dihapus dari catatan limit: ${labelOf(state, account)}.`);
    return;
  }

  if (command === 'limit') {
    const state = loadState();
    if (target != null && !findAccount(state, target)) return fail(`${target} tidak ada di rotasi.`);
    const { busy } = await liveBusy(state);
    const result = await limitAndSwitch(target == null ? null : findAccount(state, target).id, { reason: typeof args.reason === 'string' ? args.reason : '', busy });
    console.log(result.line);
    await closeAfter(result, args);
    if (!result.ok) process.exitCode = 3;
    return;
  }

  if (command === 'close-tabs') {
    const { state } = await refresh();
    const latest = [...state.limits].sort((a, b) => b.limitedAt.localeCompare(a.limitedAt))[0];
    const id = target != null ? idOf(state, target) : latest?.account;
    if (id == null) return fail('Pakai: close-tabs <nomor authuser> (tidak ada akun di catatan limit).');
    const closed = await closeColabTabs(id, state);
    console.log(closed.length ? `Tab colab-mcp ${labelOf(state, id)} ditutup: ${closed.length}. Panggil open_colab_browser_connection lagi.` : `Tidak ada tab colab-mcp ${labelOf(state, id)} yang terbuka.`);
    return;
  }

  if (command === 'detect') {
    const { state } = await refresh();
    const found = await detect(state);
    if (!found.length) { console.log('OK: tidak ada pesan limit GPU atau "too many sessions" di tab Colab yang terbuka.'); return; }
    const hit = found[0];
    console.log(`${hit.kind === 'limit' ? 'LIMIT' : 'DIPAKAI'} terlihat di Colab (${hit.account != null ? labelOf(state, hit.account) : 'akun tidak diketahui'}): "${hit.message}"`);
    const { busy } = await liveBusy(state);
    const result = hit.kind === 'limit'
      ? await limitAndSwitch(hit.account, { reason: hit.message, busy })
      : await switchAway(hit.account, { why: hit.message, busy });
    console.log(result.line);
    await closeAfter(result, args);
    if (!result.ok) process.exitCode = 3;
    return;
  }

  const { state, now, source, released } = await refresh();
  for (const entry of released) console.log(`Bisa dipakai lagi (24 jam lewat): ${labelOf(state, entry.account)}`);

  if (command === 'prune') { if (!released.length) console.log('Tidak ada limit yang sudah lewat 24 jam.'); return; }
  const { busy, live } = await liveBusy(state);
  claimedBusy(state, now, busy);
  const next = pickCurrent(state, busy);
  if (command === 'json') {
    console.log(JSON.stringify({ now: iso(now), timeSource: source, browserChecked: live, busy: Object.fromEntries(busy), nextConnection: next?.id ?? null, authuser: authuserOf(next), ...state }, null, 2));
    return;
  }
  if (command === 'current') {
    if (!next) { console.log(blockedLine(state, now, busy)); process.exitCode = 3; return; }
    console.log(args.authuser ? authuserOf(next) : labelOf(state, next));
    return;
  }
  if (command === 'list') { printList(state, now, source, busy, live); return; }
  fail(`Perintah tidak dikenal: ${command}. Lihat bagian atas scripts/colab-accounts.mjs.`);
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  main(process.argv.slice(2)).catch(error => { console.error(error.message); process.exitCode = 1; });
}
