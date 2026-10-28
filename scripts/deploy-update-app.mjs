#!/usr/bin/env node
// Windows: puts this repository's service and UI into a separate copy of the
// installed desktop app in `app-update/` (Git ignores it), so the original
// installation and its runtime stay unchanged. Run `npm run build` first.
// "Start Mr. Mak.cmd" in this repository opens that copy.
//
// The copy lives in the repository, not in %LOCALAPPDATA%: a packaged app such
// as Claude desktop sees a private, redirected AppData, so a copy written there
// from an agent's terminal is invisible to Explorer.
import { access, cp, mkdir, rm } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const repo = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const local = process.env.LOCALAPPDATA;
if (process.platform !== 'win32' || !local) throw new Error('This script prepares the Windows desktop app.');
const installed = path.join(local, 'Mr. Mak Workspace');
const target = path.join(repo, 'app-update');
await access(path.join(installed, 'mrmak-workspace.exe')).catch(() => { throw new Error(`Install Mr. Mak first: ${installed} was not found.`); });
await access(path.join(repo, 'dist', 'index.html')).catch(() => { throw new Error('Run npm run build first.'); });

await mkdir(path.join(target, 'runtime'), { recursive: true });
await cp(path.join(installed, 'mrmak-workspace.exe'), path.join(target, 'mrmak-workspace.exe'));
for (const file of ['node.exe', 'NODE-LICENSE.txt', 'README.txt']) await cp(path.join(installed, 'runtime', file), path.join(target, 'runtime', file)).catch(() => {});

// Same steps as desktop/prepare.mjs: the service without tests, its installed
// dependencies (the lockfile is unchanged), and the built UI.
const service = path.join(target, 'runtime', 'service'), source = path.join(repo, 'desktop', 'service');
await rm(service, { recursive: true, force: true });
await cp(source, service, { recursive: true, filter: file => !path.relative(source, file).split(path.sep).some(part => ['node_modules', 'test', '.cache'].includes(part)) });
await cp(path.join(installed, 'runtime', 'service', 'node_modules'), path.join(service, 'node_modules'), { recursive: true });
const ui = path.join(target, 'runtime', 'ui');
await rm(ui, { recursive: true, force: true });
await cp(path.join(repo, 'dist'), ui, { recursive: true });
await cp(path.join(repo, 'public', 'assets'), path.join(ui, 'assets'), { recursive: true }).catch(() => {});
console.log(`Mr. Mak Update app prepared in ${target}. Quit the running Mr. Mak, then open "Start Mr. Mak.cmd" in this repository.`);
