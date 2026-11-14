// How an AI reaches the user's AdFree Browser. AdFree Browser has its own local
// control API (127.0.0.1, random port, a token in %APPDATA%\adfree-browser\
// mcp.json that only this user can read; requests from web pages are refused).
// This client speaks to that API and adds what the API itself lacks (refs,
// upload, save, hover, key combos) through its eval command. AdFree Browser is
// started only here, on the first real command from an AI, never when Mr. Mak
// or a chat starts.
import { execFile, spawn } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, renameSync, writeFileSync } from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { promisify } from 'node:util';
import * as page from './page.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const run = promisify(execFile);
const sleep = ms => new Promise(resolve => setTimeout(resolve, ms));

export const MCP_NAME = 'mrmak-adfree';
export const SETUP_HINT = `node "${path.join(here, '..', 'adfree.mjs')}" setup`;
const EXE_NAME = process.platform === 'win32' ? 'AdFree Browser.exe' : 'adfree-browser';

// The folder AdFree Browser keeps its data in (same rule as its own MCP server).
export function userDataDir(env = process.env) {
  if (env.ADFREE_USER_DATA) return path.resolve(env.ADFREE_USER_DATA);
  const home = os.homedir();
  const base = process.platform === 'win32'
    ? (env.APPDATA || path.join(home, 'AppData', 'Roaming'))
    : process.platform === 'darwin' ? path.join(home, 'Library', 'Application Support') : (env.XDG_CONFIG_HOME || path.join(home, '.config'));
  return path.join(base, 'adfree-browser');
}

const readJson = file => { try { return JSON.parse(readFileSync(file, 'utf8')); } catch { return null; } };
export const readInfo = (env = process.env) => readJson(path.join(userDataDir(env), 'mcp.json'));

// AdFree Browser writes launch.json with its own exe; else the usual install folder.
export function adfreeExecutable(env = process.env) {
  const launch = readJson(path.join(userDataDir(env), 'launch.json'));
  if (launch?.exe && existsSync(launch.exe)) return launch.exe;
  if (process.platform === 'win32') {
    const file = path.join(env.LOCALAPPDATA || path.join(os.homedir(), 'AppData', 'Local'), 'Programs', 'AdFree Browser', EXE_NAME);
    return existsSync(file) ? file : null;
  }
  return null;
}

export async function adfreeRunning() {
  if (process.platform === 'win32') {
    const { stdout = '' } = await run('tasklist', ['/FI', `IMAGENAME eq ${EXE_NAME}`, '/NH'], { windowsHide: true }).catch(() => ({}));
    return stdout.toLowerCase().includes(EXE_NAME.toLowerCase());
  }
  return run('pgrep', ['-f', EXE_NAME]).then(() => true, () => false);
}

export function startAdfree(args = [], env = process.env) {
  const file = adfreeExecutable(env);
  if (!file) throw new Error('BLOCKED: AdFree Browser is not installed on this computer. Install it from projects/adfree-browser (npm run dist) and open it once.');
  const clean = Object.fromEntries(Object.entries(env).filter(([name]) => !/^(ELECTRON_RUN_AS_NODE|VSCODE_.*)$/i.test(name)));
  const extra = env.ADFREE_USER_DATA ? [`--user-data=${env.ADFREE_USER_DATA}`] : [];
  const child = spawn(file, [...args, ...extra], { cwd: path.dirname(file), detached: true, stdio: 'ignore', env: clean });
  child.on('error', () => {});
  child.unref();
}

// Each chat remembers its own tab across commands (every terminal command is a
// new process), and forgets it when AdFree Browser restarts.
export const stateDir = (env = process.env) => env.MRMAK_ADFREE_DIR || path.join(os.homedir(), '.mrmak', 'adfree');
const tabsFile = env => path.join(stateDir(env), 'tabs.json');
function remember(env, client, tabId, pid) {
  const file = tabsFile(env);
  const all = readJson(file) || {};
  if (tabId === null) delete all[client]; else all[client] = { tabId, pid };
  mkdirSync(path.dirname(file), { recursive: true });
  const temp = `${file}.${process.pid}.tmp`;
  writeFileSync(temp, JSON.stringify(all, null, 1));
  renameSync(temp, file);
}
const recall = (env, client, pid) => {
  const entry = (readJson(tabsFile(env)) || {})[client];
  return entry && (!pid || !entry.pid || entry.pid === pid) ? entry.tabId : undefined;
};

const sameAddress = (a, b) => { try { const x = new URL(a), y = new URL(b); return x.origin === y.origin && x.pathname === y.pathname; } catch { return false; } };

// Electron key names for AdFree's key command.
const KEYS = {
  enter: 'Enter', tab: 'Tab', escape: 'Escape', esc: 'Escape', backspace: 'Backspace', delete: 'Delete',
  arrowup: 'Up', up: 'Up', arrowdown: 'Down', down: 'Down', arrowleft: 'Left', left: 'Left', arrowright: 'Right', right: 'Right',
  home: 'Home', end: 'End', pageup: 'PageUp', pagedown: 'PageDown', space: 'Space',
};
const DOM_KEYS = { Up: 'ArrowUp', Down: 'ArrowDown', Left: 'ArrowLeft', Right: 'ArrowRight', Space: ' ' };
const EDIT_COMMANDS = { a: 'selectAll', c: 'copy', x: 'cut', z: 'undo', y: 'redo' };

const NO_TAB_NEEDED = new Set(['ping', 'tabs', 'open', 'profiles']);
const TRACKS_TAB = new Set(['open', 'tab_select']);
const PART = 4 * 1024 * 1024;

export class Bridge {
  constructor({ client, env = process.env } = {}) {
    this.env = env;
    this.client = client || env.MRMAK_SESSION_ID || 'default';
    this.info = null;
  }

  async raw(info, name, args = {}, timeoutMs = 45000) {
    const response = await fetch(`http://127.0.0.1:${info.port}/api/${name}`, {
      method: 'POST',
      headers: { 'content-type': 'application/json', authorization: `Bearer ${info.token}` },
      body: JSON.stringify(args),
      signal: AbortSignal.timeout(timeoutMs),
    });
    if (response.status === 403) throw Object.assign(new Error('AdFree Browser refused the token.'), { code: 'AUTH' });
    const out = await response.json();
    if (!out.ok) throw new Error(out.error || `AdFree Browser could not run ${name}.`);
    return out.result;
  }

  async tryConnect() {
    const info = readInfo(this.env);
    if (!info?.port || !info?.token) return (this.info = null);
    try { await this.raw(info, 'ping', {}, 3000); this.info = info; } catch { this.info = null; }
    return this.info;
  }

  // Connect, starting AdFree Browser when it is closed.
  async ensure({ startIfClosed = true } = {}) {
    if (this.info || await this.tryConnect()) return this.info;
    const running = await adfreeRunning();
    if (!running && startIfClosed) startAdfree([], this.env);
    const end = Date.now() + (running ? 8000 : 30000);
    while (Date.now() < end) {
      await sleep(400);
      if (await this.tryConnect()) return this.info;
    }
    throw new Error(running
      ? 'BLOCKED: AdFree Browser is open but its AI control is off. Turn it on in AdFree Browser: Settings → AI & MCP.'
      : `BLOCKED: AdFree Browser did not start. Open it once by hand, then check with ${SETUP_HINT.replace(/ setup$/, ' status')}.`);
  }

  async api(name, args = {}, timeoutMs = 45000) {
    const info = await this.ensure();
    try { return await this.raw(info, name, args, timeoutMs); } catch (error) {
      if (error.code === 'AUTH' || error.name === 'TypeError') { this.info = null; return this.raw(await this.ensure(), name, args, timeoutMs); }
      if (/^tab \d+ tidak ada/.test(error.message)) {
        if (recall(this.env, this.client) === args.tabId) remember(this.env, this.client, null);
        throw new Error(`Tab ${args.tabId} is gone. Open one with adfree_open, or choose one with adfree_tabs and adfree_tab_select.`);
      }
      throw error;
    }
  }

  async evalIn(tabId, fn, arg, timeoutMs) {
    const { result } = await this.api('eval', { tabId, script: page.script(fn, arg) }, timeoutMs);
    if (result?.error !== undefined) throw new Error(result.error);
    return result?.ok;
  }

  // Nothing stays open between calls (plain HTTP); kept for callers that close.
  close() { this.info = null; }

  async tabs() {
    const state = await this.api('state');
    // owner "ai": the AI window's tabs. owner "user": the user's own tabs, which
    // AdFree never brings to the front for an AI.
    return state.windows.flatMap(w => w.tabs.map(t => ({ tabId: t.tabId, url: t.url, title: t.title, active: t.active && (w.focused || !!w.agent), owner: w.agent ? 'ai' : 'user', windowId: w.windowId, account: w.profile?.email || w.profile?.name || '', incognito: w.incognito })));
  }

  async call(command, args = {}, { timeoutMs = 45000 } = {}) {
    const handler = this.handlers[command];
    if (!handler) throw new Error(`Unknown command ${command}.`);
    const info = await this.ensure();
    const input = { ...args };
    if (!NO_TAB_NEEDED.has(command) && input.tabId === undefined) {
      const tabId = recall(this.env, this.client, info.pid);
      if (tabId === undefined && command !== 'fetch_file') throw new Error('No tab yet. Open one with adfree_open, or choose one with adfree_tabs and adfree_tab_select.');
      input.tabId = tabId;
    }
    const result = await Promise.race([
      handler.call(this, input),
      new Promise((_, reject) => setTimeout(() => reject(new Error(`AdFree Browser did not answer ${command} within ${Math.round(timeoutMs / 1000)} s.`)), timeoutMs).unref?.()),
    ]);
    if (TRACKS_TAB.has(command) && Number.isInteger(result?.tabId)) remember(this.env, this.client, result.tabId, info.pid);
    if (command === 'tab_close' && recall(this.env, this.client) === result?.closed) remember(this.env, this.client, null);
    return result;
  }

  // A real mouse click through AdFree where it can reach the element, else
  // synthetic events (inside shadow roots, right and double clicks).
  async clickTarget(tabId, target, { count = 1, button = 'left' } = {}) {
    const hit = await this.evalIn(tabId, page.pageMark, target);
    let trusted = false;
    if (!hit.shadow && button === 'left') {
      await this.api('click', { tabId, selector: hit.selector, wait: false });
      trusted = true;
      if (Number(count) === 2) await this.evalIn(tabId, page.pageSynthetic, { mark: hit.mark, kind: 'double', x: hit.x, y: hit.y });
    } else {
      await this.evalIn(tabId, page.pageSynthetic, { mark: hit.mark, kind: button === 'right' ? 'right' : Number(count) === 2 ? 'double' : 'click', x: hit.x, y: hit.y });
    }
    return { ...hit, trusted };
  }

  async pressOne(tabId, combo) {
    const pieces = String(combo).split('+').map(part => part.trim()).filter(Boolean);
    const name = pieces.pop();
    const mods = Object.fromEntries(pieces.map(piece => {
      const key = { control: 'ctrl', cmd: 'meta' }[piece.toLowerCase()] || piece.toLowerCase();
      if (!['ctrl', 'alt', 'shift', 'meta'].includes(key)) throw new Error(`Unknown modifier ${piece}.`);
      return [key, true];
    }));
    const lower = name.toLowerCase();
    const known = KEYS[lower] || (/^f\d{1,2}$/i.test(name) ? name.toUpperCase() : null);
    const modified = mods.ctrl || mods.alt || mods.meta;
    if (!modified && known && !mods.shift) return this.api('key', { tabId, key: known });
    if (!modified && name.length === 1) return this.api('type', { tabId, text: mods.shift ? name.toUpperCase() : name, clear: false });
    if (!known && name.length !== 1) throw new Error(`Unknown key ${name}.`);
    const key = known ? (DOM_KEYS[known] || known) : name;
    const code = known ? key : /[a-z]/i.test(name) ? `Key${name.toUpperCase()}` : /\d/.test(name) ? `Digit${name}` : '';
    const command = mods.ctrl && !mods.alt && !mods.meta ? EDIT_COMMANDS[lower] : undefined;
    return this.evalIn(tabId, page.pageKey, { key, code, ...mods, command });
  }

  async fetchFile(tabId, url) {
    const read = async (id, self) => {
      const { size, mime } = await this.evalIn(id, page.pageFetchStart, { url, self }, 300000);
      const parts = [];
      for (let start = 0; start < size || (size === 0 && start === 0); start += PART) {
        parts.push(Buffer.from(await this.evalIn(id, page.pageFetchPart, { start, end: Math.min(size, start + PART) }, 120000), 'base64'));
        if (size === 0) break;
      }
      return { mime, data: Buffer.concat(parts) };
    };
    if (tabId !== undefined) {
      try { return await read(tabId, false); } catch (error) {
        if (!/^https?:/i.test(url) || /HTTP \d+/.test(error.message)) throw error;
      }
    } else if (!/^https?:/i.test(url)) throw new Error('No tab yet. A blob: or data: address lives in its page: open it with adfree_open first.');
    // Another site's file: the page may not read it (CORS), so it is read in a
    // background tab of its own, with the user's sign-in, and that tab is closed.
    const opened = await this.api('open', { url, newTab: true, background: true }, 60000);
    try { return await read(opened.tabId, true); } finally { await this.api('tab', { tabId: opened.tabId, action: 'close' }).catch(() => {}); }
  }
}

const text = async (bridge, tabId, maxChars) => bridge.evalIn(tabId, page.pageText, Number(maxChars));

Bridge.prototype.handlers = {
  async ping() {
    const info = await this.api('ping');
    return { ...info, pid: this.info?.pid, port: this.info?.port };
  },

  async tabs() { return this.tabs(); },
  async profiles() { return this.api('profiles', { action: 'list' }); },

  async open({ url, newTab = false, background = false, profileId }) {
    if (!url) throw new Error('Give a url.');
    // Only a tab of the AI window is reused; the user's tabs are never taken over.
    let tab = newTab || profileId ? null : (await this.tabs()).find(item => item.owner === 'ai' && sameAddress(item.url, url));
    if (tab) {
      if (!background) await this.api('tab', { tabId: tab.tabId, action: 'activate' });
      return tab;
    }
    const made = await this.api('open', { url, newTab: true, background, ...(profileId ? { profileId } : {}) }, 60000);
    tab = (await this.tabs()).find(item => item.tabId === made.tabId);
    return tab || { tabId: made.tabId, url: made.url, title: made.title, active: made.active };
  },

  async tab_select({ tabId }) {
    await this.api('tab', { tabId: Number(tabId), action: 'activate' });
    return (await this.tabs()).find(item => item.tabId === Number(tabId)) || { tabId: Number(tabId) };
  },

  async tab_close({ tabId }) {
    await this.api('tab', { tabId: Number(tabId), action: 'close' });
    return { closed: Number(tabId) };
  },

  async navigate({ tabId, url }) {
    if (!url) throw new Error('Give a url, back, forward or reload.');
    const action = ['back', 'forward', 'reload'].includes(url) ? url : undefined;
    const tab = await this.api('navigate', { tabId, ...(action ? { action } : { url }) }, 60000);
    return { tabId: tab.tabId, url: tab.url, title: tab.title };
  },

  async snapshot({ tabId, all = false, maxChars = 60000 }) {
    return this.evalIn(tabId, page.pageSnapshot, { interactive: !all, maxChars: Number(maxChars) });
  },

  async find({ tabId, query, maxChars = 200000 }) {
    if (!query) throw new Error('Give a query.');
    const snapshot = await this.evalIn(tabId, page.pageSnapshot, { interactive: true, maxChars: Number(maxChars) });
    const wanted = String(query).toLowerCase();
    return { url: snapshot.url, matches: snapshot.text.split('\n').filter(line => line.toLowerCase().includes(wanted)).slice(0, 40).map(line => line.trim()) };
  },

  async text({ tabId, maxChars = 50000 }) { return text(this, tabId, maxChars); },

  async screenshot({ tabId }) {
    // One image pixel is one CSS pixel, so x and y from the image click exactly there.
    const size = await this.api('eval', { tabId, script: '({ width: innerWidth, height: innerHeight })' });
    const shot = await this.api('screenshot', { tabId, width: size.result?.width || 1024 });
    return { data: shot.data, mime: shot.mime, width: shot.width, height: shot.height };
  },

  async click(args) {
    const { tabId, count = 1, button = 'left' } = args;
    const hit = await this.clickTarget(tabId, { ref: args.ref, selector: args.selector, text: args.text, x: args.x, y: args.y }, { count, button });
    return { clicked: true, x: Math.round(hit.x), y: Math.round(hit.y), realMouse: hit.trusted };
  },

  async hover(args) {
    const hit = await this.evalIn(args.tabId, page.pageMark, { ref: args.ref, selector: args.selector, x: args.x, y: args.y });
    await this.evalIn(args.tabId, page.pageSynthetic, { mark: hit.mark, kind: 'hover', x: hit.x, y: hit.y });
    return { x: Math.round(hit.x), y: Math.round(hit.y) };
  },

  async drag(args) {
    const { tabId, toX, toY, toRef, toSelector } = args;
    const from = await this.evalIn(tabId, page.pageMark, { ref: args.ref, selector: args.selector, x: args.x, y: args.y });
    const fromMark = from.mark;
    // pageMark keeps one mark in the DOM, but every mark stays reachable by reference.
    const to = await this.evalIn(tabId, page.pageMark, { ref: toRef, selector: toSelector, x: toX, y: toY });
    await this.evalIn(tabId, page.pageSynthetic, { mark: fromMark, toMark: to.mark, kind: 'drag', x: from.x, y: from.y, toX: to.x, toY: to.y });
    return { dragged: true };
  },

  async type(args) {
    const { tabId, text: value, clear = false, submit = false, paste = false } = args;
    if (typeof value !== 'string') throw new Error('Give text.');
    let mark = null;
    if (args.ref || args.selector || args.x !== undefined) mark = (await this.clickTarget(tabId, { ref: args.ref, selector: args.selector, x: args.x, y: args.y })).mark;
    await sleep(120);
    await this.evalIn(tabId, page.pageFocus, { mark, clear: !!clear }).catch(() => {});
    let pasted = false;
    if (paste) pasted = await this.evalIn(tabId, page.pagePaste, { text: value });
    if (!pasted) await this.api('type', { tabId, text: value, clear: false });
    await sleep(150);
    const sample = value.trim().split('\n')[0].slice(0, 40);
    if (sample && !await this.evalIn(tabId, page.pageHolds, { mark, sample })) throw new Error('The text did not reach the box, and nothing was submitted. Take a new adfree_snapshot and try again with its ref.');
    if (submit) await this.api('key', { tabId, key: 'Enter' });
    return { typed: value.length, pasted, verified: true };
  },

  async press({ tabId, keys, repeat = 1 }) {
    if (!keys) throw new Error('Give keys, for example enter or ctrl+a.');
    for (let i = 0; i < Number(repeat); i++) for (const combo of String(keys).split(/\s+/)) await this.pressOne(tabId, combo);
    return { pressed: keys };
  },

  async scroll(args) {
    const { tabId, deltaX = 0, deltaY = 0 } = args;
    let mark = null;
    if (args.ref || args.selector) mark = (await this.evalIn(tabId, page.pageMark, { ref: args.ref, selector: args.selector })).mark;
    return this.evalIn(tabId, page.pageScroll, { mark, x: args.x, y: args.y, deltaX: Number(deltaX), deltaY: Number(deltaY) });
  },

  async wait({ tabId, text: wanted, selector, gone = false, timeoutMs = 60000 }) {
    if (!wanted && !selector) throw new Error('Give text or selector.');
    const end = Date.now() + Number(timeoutMs);
    while (Date.now() < end) {
      const done = await this.evalIn(tabId, page.pageWait, { text: wanted, selector, gone }).catch(() => false);
      if (done) return { found: !gone, gone: !!gone };
      await sleep(500);
    }
    throw new Error(`Timed out after ${timeoutMs} ms waiting for ${wanted ? `the text "${wanted}"` : selector}${gone ? ' to go away' : ''}.`);
  },

  async evaluate({ tabId, expression }) {
    if (!expression) throw new Error('Give an expression.');
    // As one expression first, so a thrown error keeps its message; a script of
    // several statements cannot be wrapped and runs as it is.
    const wrapped = `(async () => { try { return { ok: await (${expression}\n) }; } catch (error) { return { error: String(error && error.message || error) }; } })()`;
    let result;
    try { ({ result } = await this.api('eval', { tabId, script: wrapped }, 120000)); } catch {
      ({ result } = await this.api('eval', { tabId, script: String(expression) }, 120000));
      return { value: result === undefined ? null : result };
    }
    if (result?.error !== undefined) throw new Error(result.error);
    return { value: result?.ok === undefined ? null : result.ok };
  },

  async dialog() {
    return { open: false, note: 'AdFree Browser shows alert, confirm and prompt windows itself. Ask the user to answer one if it blocks the page.' };
  },

  async upload({ tabId, ref, selector, files, clickRef, clickText }) {
    if (!clickRef && !clickText) {
      const mark = ref || selector ? (await this.evalIn(tabId, page.pageMark, { ref, selector })).mark : null;
      return this.evalIn(tabId, page.pageUpload, { mark, files }, 120000);
    }
    // A site's upload button opens the file window from a hidden input. The
    // page is armed first, so that input gets the files and no window opens.
    await this.evalIn(tabId, page.pageUploadArm, { files }, 120000);
    try {
      await this.clickTarget(tabId, { ref: clickRef, text: clickText });
      const end = Date.now() + 8000;
      while (Date.now() < end) {
        const state = await this.evalIn(tabId, page.pageUploadState, null).catch(() => null);
        if (state?.error) throw new Error(`The files could not be given to the page: ${state.error}`);
        if (state?.given) return { via: 'upload button', files: files.length };
        await sleep(200);
      }
      throw new Error('The click did not open a file input. Check that this is the upload button.');
    } finally {
      await this.evalIn(tabId, page.pageUploadDisarm, null).catch(() => {});
    }
  },

  async fetch_file({ tabId, url }) {
    if (!url) throw new Error('Give a url.');
    const { mime, data } = await this.fetchFile(tabId, url);
    return { mime, data: data.toString('base64') };
  },
};
