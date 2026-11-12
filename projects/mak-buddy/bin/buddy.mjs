#!/usr/bin/env node
// Command line for the running Mak Buddy app: any AI CLI or script can make the
// character speak, play an animation or reload her files.
//
//   node bin/buddy.mjs start                       opens the app when it is closed
//   node bin/buddy.mjs state                       character, animations, moods
//   node bin/buddy.mjs say "<text>" [--mood <id>] [--anim <id>] [--go cursor|left|right|center]   text + animation, no voice
//   node bin/buddy.mjs line <greet|pat|lift|drop|wake|task|done|error>   a recorded template line, with her voice
//   node bin/buddy.mjs anim <animation id>         plays it once, then she is idle again
//   node bin/buddy.mjs ask "<text>"                sends a chat message through the chosen AI CLI
//   node bin/buddy.mjs reload | show | hide | panel [tab] | character <id>
import { spawn } from 'node:child_process';
import { existsSync, readFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const dataDir = process.env.MAK_BUDDY_DATA || path.join(root, 'data');
const fail = (message, code = 1) => { console.error(`buddy: ${message}`); process.exit(code); };

const [command, ...rest] = process.argv.slice(2);
const positional = [], options = {};
for (let index = 0; index < rest.length; index++) {
  if (rest[index].startsWith('--')) options[rest[index].slice(2)] = rest[index + 1] && !rest[index + 1].startsWith('--') ? rest[++index] : true;
  else positional.push(rest[index]);
}

function connection() {
  try {
    const info = JSON.parse(readFileSync(path.join(dataDir, 'api.json'), 'utf8'));
    process.kill(info.pid, 0); // throws when the app that wrote the file is gone
    return info;
  } catch { return null; }
}

async function request(method, name, body) {
  const info = connection();
  if (!info) fail('Mak Buddy is not running. Start it with: node projects/mak-buddy/bin/buddy.mjs start', 2);
  const response = await fetch(`http://127.0.0.1:${info.port}/${name}`, { method, headers: { 'x-buddy-token': info.token, 'content-type': 'application/json' }, body: body ? JSON.stringify(body) : undefined });
  const result = await response.json().catch(() => ({}));
  if (!response.ok) fail(result.error || `request failed (${response.status})`);
  return result;
}

const text = positional.join(' ').trim();
const print = value => console.log(JSON.stringify(value, null, 2));

switch (command) {
  case 'start': {
    if (connection()) { console.log('buddy: already running'); break; }
    const electron = path.join(root, 'node_modules', 'electron', 'dist', process.platform === 'win32' ? 'electron.exe' : 'electron');
    if (!existsSync(electron)) fail('Electron is not installed yet. Run "npm install" in projects/mak-buddy first.');
    const env = { ...process.env };
    delete env.ELECTRON_RUN_AS_NODE;
    spawn(electron, [root], { detached: true, stdio: 'ignore', env, cwd: root }).unref();
    for (let tries = 0; tries < 40 && !connection(); tries++) await new Promise(resolve => setTimeout(resolve, 250));
    console.log(connection() ? 'buddy: started' : 'buddy: starting (not answering yet)');
    break;
  }
  case 'state': print(await request('GET', 'state')); break;
  case 'say':
    if (!text) fail('usage: buddy say "<text>" [--mood <id>] [--anim <id>] [--go cursor|left|right|center]');
    print(await request('POST', 'say', { text, mood: options.mood || 'normal', anim: options.anim || '', go: options.go || '' }));
    break;
  case 'line':
    if (!text) fail('usage: buddy line <greet|pat|lift|drop|wake|task|done|error>');
    print(await request('POST', 'line', { kind: text }));
    break;
  case 'anim':
    if (!text) fail('usage: buddy anim <animation id>');
    print(await request('POST', 'anim', { id: text }));
    break;
  case 'ask':
    if (!text) fail('usage: buddy ask "<text>"');
    print(await request('POST', 'ask', { text }));
    break;
  case 'reload': case 'show': case 'hide': case 'quit': print(await request('POST', command)); break;
  case 'panel': print(await request('POST', 'panel', { tab: text || 'characters' })); break;
  case 'character':
    if (!text) fail('usage: buddy character <id>');
    print(await request('POST', 'character', { id: text }));
    break;
  // Only answered when the app was started with MAK_BUDDY_DEBUG=1.
  case 'shot': print(await request('POST', 'shot', { win: text || 'pet' })); break;
  case 'metrics': print(await request('GET', 'metrics')); break;
  default:
    fail('usage: buddy <start|state|say|line|anim|ask|reload|show|hide|panel|character> ... (see the top of bin/buddy.mjs)');
}
