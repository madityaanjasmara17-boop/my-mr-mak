#!/usr/bin/env node
// Hands a task to another agent in a new Mr. Mak chat:
//
//   node scripts/switch.mjs <agent> "<title>" <task summary...>
//   node scripts/switch.mjs <agent> "<title>" --file brief.md     (long or multi-line task)
//   node scripts/switch.mjs <agent> "<title>" -                   (task from stdin)
//   ... --from <Mr. Mak chat id>   the chat that switches (its group and folder are kept)
//
// Agents: claude (Mr. Mak's Claude Code chat), antigravity (= gemini, the
// Antigravity IDE chat), antigravity-cli, codex, vscode, opencode, kimi,
// command-code (= cmdc).
// Mr. Mak must be running: the request goes to its service through a file in
// .mrmak/switch/, and this script waits for the new chat.
import { randomUUID } from 'node:crypto';
import { mkdir, readFile, rename, rm, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const repo = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const args = process.argv.slice(2), positional = [], options = {};
for (let index = 0; index < args.length; index++) {
  const value = args[index];
  if (['--from', '--file', '--state'].includes(value)) options[value.slice(2)] = args[++index];
  else if (value === '-') options.stdin = true;
  else positional.push(value);
}
const fail = message => { console.error(`switch: ${message}`); process.exit(1); };
let [agent, title, ...rest] = positional;
// The whole command may also arrive as one string: "/switch antigravity \"title\" task".
if (agent && /^\/?switch\s/i.test(agent) && !title) ({ agent, title, task: rest } = (() => {
  const match = /^\/?switch\s+([\w-]+)\s+(?:"([^"]+)"|'([^']+)')\s*([\s\S]*)$/i.exec(agent) || [];
  return { agent: match[1], title: match[2] || match[3], task: [match[4] || ''] };
})());
if (!agent || !title) fail('usage: node scripts/switch.mjs <agent> "<title>" <task summary> [--file brief.md] [--from <chat id>]');
let task = rest.join(' ').trim();
if (options.file) task = [task, (await readFile(path.resolve(options.file), 'utf8').catch(() => fail(`cannot read ${options.file}`))).trim()].filter(Boolean).join('\n\n');
if (options.stdin) { const chunks = []; for await (const chunk of process.stdin) chunks.push(chunk); task = [task, Buffer.concat(chunks).toString('utf8').trim()].filter(Boolean).join('\n\n'); }
const from = options.from || process.env.MRMAK_SESSION_ID || undefined;

const stateDir = path.resolve(options.state || path.join(repo, '.mrmak'));
const runtime = JSON.parse(await readFile(path.join(stateDir, 'runtime.json'), 'utf8').catch(() => 'null'));
try { process.kill(runtime?.pid, 0); } catch { fail('Mr. Mak is not running. Open "Start Mr. Mak.cmd" (or "Start Mr. Mak IDE.cmd") first.'); }

const folder = path.join(stateDir, 'switch'), id = `${Date.now()}-${randomUUID().slice(0, 8)}`;
await mkdir(folder, { recursive: true });
const request = path.join(folder, `${id}.request.json`), result = path.join(folder, `${id}.result.json`);
await writeFile(`${request}.tmp`, JSON.stringify({ agent, title, task, from, cwd: process.cwd(), at: new Date().toISOString() }, null, 2), 'utf8');
await rename(`${request}.tmp`, request);
for (const started = Date.now(); Date.now() - started < 60000; await new Promise(resolve => setTimeout(resolve, 500))) {
  const value = JSON.parse(await readFile(result, 'utf8').catch(() => 'null'));
  if (!value) continue;
  await rm(result, { force: true });
  if (!value.ok) fail(value.error);
  console.log(`Switched: Mr. Mak opened "${value.name}" (${value.agent}, chat id ${value.sessionId}). Your part is handed over; stop here and do not continue this task in this chat.`);
  process.exit(0);
}
await rm(request, { force: true });
fail('Mr. Mak did not answer within 60 seconds. Is this the Mr. Mak Update app (Start Mr. Mak.cmd in this repository)?');
