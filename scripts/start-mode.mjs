#!/usr/bin/env node
// Chooses the default agent for New chat before Mr. Mak starts:
//   node scripts/start-mode.mjs gemini     Antigravity IDE (chat only, your AdFree Browser)
//   node scripts/start-mode.mjs vscode     VS Code (chat only)
//   node scripts/start-mode.mjs terminal   Claude Code in Mr. Mak (your AdFree Browser)
// The old modes ide and app (Claude Code IDE, Claude app) were removed; they
// choose Claude Code too.
// Mr. Mak keeps its settings in memory while it runs, so the change applies when
// it is closed; a running Mr. Mak is left alone (exit code 2).
import { execFileSync } from 'node:child_process';
import { mkdir, readFile, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const agents = { app: 'claude', ide: 'claude', gemini: 'antigravity-ide', vscode: 'vscode', terminal: 'claude' };
const mode = process.argv[2];
if (!agents[mode]) { console.log('Usage: node scripts/start-mode.mjs terminal|gemini|vscode'); process.exit(1); }
const repo = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const running = process.platform === 'win32' && /mrmak-workspace\.exe/i.test(execFileSync('tasklist', ['/FI', 'IMAGENAME eq mrmak-workspace.exe', '/NH'], { encoding: 'utf8', windowsHide: true }));
if (running) {
  console.log(`Mr. Mak is already open. In New chat, choose ${{ terminal: 'Claude Code', vscode: 'VS Code', gemini: 'Antigravity IDE', ide: 'Claude Code', app: 'Claude Code' }[mode]}; it is remembered for the next chats.`);
  process.exit(2);
}
const file = path.join(repo, '.mrmak', 'settings.json');
let settings = {};
try { settings = JSON.parse(await readFile(file, 'utf8')); } catch { /* First start. */ }
settings.defaultAgent = agents[mode];
await mkdir(path.dirname(file), { recursive: true });
await writeFile(file, `${JSON.stringify(settings, null, 2)}\n`);
console.log(`New chats start with ${settings.defaultAgent}.`);
