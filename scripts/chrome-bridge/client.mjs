// How an AI reaches the user's Chrome. Chrome is started only here, on the first
// real command from an AI, never when Mr. Mak or a chat starts.
import { execFile, spawn } from 'node:child_process';
import { existsSync, readFileSync } from 'node:fs';
import net from 'node:net';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { promisify } from 'node:util';
import { lineReader, pipePath, tokenFile } from './protocol.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const run = promisify(execFile);
const sleep = ms => new Promise(resolve => setTimeout(resolve, ms));

export const SETUP_HINT = `node "${path.join(here, '..', 'chrome.mjs')}" setup`;

export function chromeExecutable(env = process.env) {
  if (process.platform === 'win32') {
    return [
      path.join(env.ProgramFiles || 'C:\\Program Files', 'Google', 'Chrome', 'Application', 'chrome.exe'),
      path.join(env['ProgramFiles(x86)'] || 'C:\\Program Files (x86)', 'Google', 'Chrome', 'Application', 'chrome.exe'),
      path.join(env.LOCALAPPDATA || '', 'Google', 'Chrome', 'Application', 'chrome.exe'),
    ].find(file => existsSync(file)) || null;
  }
  if (process.platform === 'darwin') {
    const file = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
    return existsSync(file) ? file : null;
  }
  return ['/usr/bin/google-chrome', '/usr/bin/google-chrome-stable', '/opt/google/chrome/chrome'].find(file => existsSync(file)) || null;
}

export async function chromeRunning() {
  if (process.platform === 'win32') {
    const { stdout = '' } = await run('tasklist', ['/FI', 'IMAGENAME eq chrome.exe', '/NH'], { windowsHide: true }).catch(() => ({}));
    return /chrome\.exe/i.test(stdout);
  }
  const name = process.platform === 'darwin' ? 'Google Chrome' : 'chrome';
  return run('pgrep', ['-x', name]).then(() => true, () => false);
}

// Plain Chrome with the user's own profile: no debugging or automation switches.
export function startChrome(args = [], env = process.env) {
  const file = chromeExecutable(env);
  if (!file) throw new Error('BLOCKED: Google Chrome is not installed on this computer.');
  const clean = Object.fromEntries(Object.entries(env).filter(([name]) => !/^(ELECTRON_RUN_AS_NODE|VSCODE_.*)$/i.test(name)));
  const child = spawn(file, args, { detached: true, stdio: 'ignore', env: clean });
  child.on('error', () => {});
  child.unref();
}

function connectOnce(key, env) {
  return new Promise((resolve, reject) => {
    let token;
    try { token = readFileSync(tokenFile(env), 'utf8').trim(); } catch { reject(new Error('no token')); return; }
    const socket = net.connect(pipePath(env));
    const fail = error => { socket.destroy(); reject(error); };
    const pending = new Map();
    let ready = false;
    socket.once('error', fail);
    socket.once('close', () => {
      if (!ready) reject(new Error('The bridge closed the connection.'));
      for (const { reject: stop, timer } of pending.values()) { clearTimeout(timer); stop(new Error('BLOCKED: Chrome closed while this command ran.')); }
      pending.clear();
    });
    socket.on('data', lineReader(line => {
      const message = JSON.parse(line);
      if (!ready) {
        if (!message.ready) { fail(new Error('The bridge refused this client.')); return; }
        ready = true;
        socket.removeListener('error', fail);
        socket.on('error', () => {});
        resolve({ socket, pending });
        return;
      }
      const request = pending.get(message.id);
      if (!request) return;
      pending.delete(message.id);
      clearTimeout(request.timer);
      if (message.ok) request.resolve(message.result);
      else request.reject(new Error(message.error));
    }));
    socket.once('connect', () => socket.write(`${JSON.stringify({ token, client: key })}\n`));
  });
}

export class Bridge {
  constructor({ client, env = process.env } = {}) {
    this.env = env;
    this.client = client || env.MRMAK_SESSION_ID || 'default';
    this.link = null;
    this.nextId = 1;
  }

  async tryConnect() {
    if (this.link && !this.link.socket.destroyed) return this.link;
    this.link = await connectOnce(this.client, this.env).catch(() => null);
    return this.link;
  }

  // Connect, starting the user's Chrome when it is closed.
  async ensure({ startIfClosed = true } = {}) {
    if (await this.tryConnect()) return this.link;
    const running = await chromeRunning();
    if (!running && startIfClosed) startChrome([], this.env);
    const end = Date.now() + (running ? 8000 : 25000);
    while (Date.now() < end) {
      await sleep(400);
      if (await this.tryConnect()) return this.link;
    }
    throw new Error(`BLOCKED: the Mr. Mak Chrome Bridge extension is not connected in Chrome. One-time setup: run ${SETUP_HINT} and follow its 3 clicks.`);
  }

  async call(command, args = {}, { timeoutMs = 45000 } = {}) {
    const { socket, pending } = await this.ensure();
    const id = this.nextId++;
    return new Promise((resolve, reject) => {
      const timer = setTimeout(() => { pending.delete(id); reject(new Error(`Chrome did not answer ${command} within ${Math.round(timeoutMs / 1000)} s.`)); }, timeoutMs);
      timer.unref?.();
      pending.set(id, { resolve, reject, timer });
      socket.write(`${JSON.stringify({ id, command, args })}\n`);
    });
  }

  close() { this.link?.socket.destroy(); this.link = null; }
}
