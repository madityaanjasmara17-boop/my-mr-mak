// Native messaging host. Chrome starts it for the Mr. Mak extension and ends it
// when Chrome closes. It joins the extension (stdin/stdout) with every AI client
// (a pipe only this user can open, with a token only this user can read).
import { randomBytes } from 'node:crypto';
import { mkdirSync, rmSync, writeFileSync } from 'node:fs';
import net from 'node:net';
import { frameReader, lineReader, pipePath, stateDir, toExtensionFrames, tokenFile } from './protocol.mjs';

const token = randomBytes(24).toString('hex');
const pipe = pipePath();
const pending = new Map();
const clientTabs = new Map();
let nextId = 1;
let listening = false;

const toExtension = message => { for (const frame of toExtensionFrames(message, nextId++)) process.stdout.write(frame); };

process.stdin.on('data', frameReader(message => {
  const request = pending.get(message.id);
  if (!request) return;
  pending.delete(message.id);
  if (message.ok && request.tracksTab && Number.isInteger(message.result?.tabId)) clientTabs.set(request.client, message.result.tabId);
  if (message.ok && request.command === 'tab_close' && clientTabs.get(request.client) === message.result?.closed) clientTabs.delete(request.client);
  request.reply({ id: request.clientId, ok: message.ok, result: message.result, error: message.error });
}));
process.stdin.on('end', () => process.exit(0));
process.stdin.on('error', () => process.exit(0));
process.stdout.on('error', () => process.exit(0));

const NO_TAB_NEEDED = new Set(['ping', 'tabs', 'open']);
const TRACKS_TAB = new Set(['open', 'tab_select']);

function serve(socket) {
  let client = null;
  const reply = value => { if (!socket.destroyed) socket.write(`${JSON.stringify(value)}\n`); };
  socket.on('error', () => {});
  socket.on('data', lineReader(line => {
    let message;
    try { message = JSON.parse(line); } catch { socket.destroy(); return; }
    if (client === null) {
      if (message.token !== token) { socket.destroy(); return; }
      client = String(message.client || 'default');
      reply({ ready: true });
      return;
    }
    const args = { ...message.args };
    if (!NO_TAB_NEEDED.has(message.command) && args.tabId === undefined) {
      const tabId = clientTabs.get(client);
      if (tabId === undefined && message.command === 'fetch_file') { /* http(s) needs no tab. */ }
      else if (tabId === undefined) { reply({ id: message.id, ok: false, error: 'No tab yet. Open one with chrome_open, or choose one with chrome_tabs and chrome_tab_select.' }); return; }
      else args.tabId = tabId;
    }
    const id = nextId++;
    pending.set(id, { client, clientId: message.id, command: message.command, tracksTab: TRACKS_TAB.has(message.command), reply });
    toExtension({ id, command: message.command, args });
  }));
}

const server = net.createServer(serve);
server.on('error', error => {
  // Another Chrome profile holds the pipe. Stay ready and take over when it closes.
  if (error.code === 'EADDRINUSE') { setTimeout(listen, 5000); return; }
  process.exit(1);
});
function listen() {
  if (listening) return;
  if (process.platform !== 'win32') {
    const probe = net.connect(pipe);
    probe.on('connect', () => { probe.destroy(); setTimeout(listen, 5000); });
    probe.on('error', () => { try { rmSync(pipe, { force: true }); } catch { /* Nothing to clean. */ } server.listen(pipe); });
    return;
  }
  server.listen(pipe);
}
server.on('listening', () => {
  listening = true;
  mkdirSync(stateDir(), { recursive: true });
  writeFileSync(tokenFile(), token, { mode: 0o600 });
});
listen();
