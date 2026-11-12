#!/usr/bin/env node
// Workspace tidy: finds leftovers and clears them safely.
//
//   npm run tidy                     show what would be cleaned (changes nothing)
//   npm run tidy -- --apply          do it: deleted files go to the Recycle Bin (restorable),
//                                    root screenshots move to mr_mak/temp_disposable/root-screenshots/
//   npm run tidy -- --only blend,fake   only some kinds (blend, empty, fake, dupe, shots)
//   npm run tidy -- --json
//
// Never touches files tracked by git, .env files, node_modules, .git, or the
// .claude/.agents skill copies. Loose documents in the root and the scratch/
// folder are only listed under "check yourself", never moved or deleted.
// Everything --apply does is written to ~/.mrmak/tidy/history.jsonl.

import { execFile, execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { appendFileSync, closeSync, existsSync, mkdirSync, openSync, readdirSync, readFileSync, readSync, renameSync, statSync } from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { promisify } from 'node:util';

const run = promisify(execFile);
// MRMAK_TIDY_ROOT points it at another folder (used by the tests).
const repo = process.env.MRMAK_TIDY_ROOT ? path.resolve(process.env.MRMAK_TIDY_ROOT) : path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const args = process.argv.slice(2);
const APPLY = args.includes('--apply');
const JSON_OUT = args.includes('--json');
const onlyIdx = args.indexOf('--only');
const ONLY = onlyIdx >= 0 ? (args[onlyIdx + 1] || '').split(',').map(s => s.trim()).filter(Boolean) : [];
const want = kind => !ONLY.length || ONLY.includes(kind);
const isWin = process.platform === 'win32';

const rel = p => path.relative(repo, p).split(path.sep).join('/');
const size = n => (n >= 1 << 20 ? `${(n / (1 << 20)).toFixed(1)} MB` : n >= 1024 ? `${Math.round(n / 1024)} KB` : `${n} B`);
const NEVER_WALK = new Set(['node_modules', '.git', '.claude', '.agents', '.codex', '.commandcode', 'dist', 'target', '.cache']);
const PROTECTED = /^\.env(\..*)?$|^desktop\.ini$/i;

// Files git tracks are never touched.
let tracked = new Set();
try {
  tracked = new Set(execFileSync('git', ['ls-files', '-z'], { cwd: repo, encoding: 'utf8', maxBuffer: 64 << 20, stdio: ['ignore', 'pipe', 'ignore'] }).split('\0').filter(Boolean));
} catch { /* not a git checkout: rely on the other rules */ }

function walk(dir, out = []) {
  for (const e of readdirSync(dir, { withFileTypes: true })) {
    if (NEVER_WALK.has(e.name)) continue;
    const full = path.join(dir, e.name);
    if (e.isDirectory()) walk(full, out);
    else if (e.isFile()) out.push(full);
  }
  return out;
}

function head(file, n = 16) {
  const buf = Buffer.alloc(n);
  const fd = openSync(file, 'r');
  try { readSync(fd, buf, 0, n, 0); } finally { closeSync(fd); }
  return buf;
}
const isRealImage = (file, b = head(file)) =>
  (b[0] === 0x89 && b[1] === 0x50 && b[2] === 0x4e && b[3] === 0x47) || // PNG
  (b[0] === 0xff && b[1] === 0xd8) || // JPEG
  (b.toString('ascii', 0, 4) === 'RIFF' && b.toString('ascii', 8, 12) === 'WEBP');
const sha = file => createHash('sha256').update(readFileSync(file)).digest('hex');

const items = []; // { kind, file, bytes, action: 'recycle' | 'move' | 'review', to?, why }
const add = (kind, file, action, why, to = null) => items.push({ kind, file: rel(file), bytes: statSync(file).size, action, why, to: to && rel(to) });

const all = walk(repo).filter(f => !tracked.has(rel(f)) && !PROTECTED.test(path.basename(f)));
const rootFiles = all.filter(f => path.dirname(f) === repo);

// 1. Blender's automatic backup copies (.blend1, .blend2 …) — the .blend beside them is the real file.
if (want('blend')) for (const f of all) if (/\.blend\d+$/i.test(f)) add('blend', f, 'recycle', 'Blender backup copy');

// 2. Empty files in the root with odd names (left by a mistyped shell redirect, like "m[1])").
if (want('empty')) for (const f of rootFiles) if (statSync(f).size === 0) add('empty', f, 'recycle', 'empty file');

// 3. "Images" that are really a saved web page (a sign-in or error page downloaded as .png).
if (want('fake')) {
  for (const f of all) {
    if (!/\.(png|jpe?g|webp)$/i.test(f) || !/^(workspace|assets|mr_mak|projects)\//.test(rel(f))) continue;
    if (statSync(f).size === 0 || !isRealImage(f)) add('fake', f, 'recycle', 'not a real image (saved web page or empty)');
  }
}

// 4. Identical big files in the root: keep the one with the most descriptive name.
if (want('dupe')) {
  const bySize = new Map();
  for (const f of rootFiles) { const s = statSync(f).size; if (s >= 1 << 20) bySize.set(s, [...(bySize.get(s) || []), f]); }
  for (const group of bySize.values()) {
    if (group.length < 2) continue;
    const byHash = new Map();
    for (const f of group) { const h = sha(f); byHash.set(h, [...(byHash.get(h) || []), f]); }
    for (const same of byHash.values()) {
      if (same.length < 2) continue;
      const keep = [...same].sort((a, b) => path.basename(b).length - path.basename(a).length)[0];
      for (const f of same) if (f !== keep) add('dupe', f, 'recycle', `isinya sama dengan ${path.basename(keep)}`);
    }
  }
}

// 5. Screenshots lying in the root: disposable working images.
if (want('shots')) {
  const dest = path.join(repo, 'mr_mak', 'temp_disposable', 'root-screenshots');
  for (const f of rootFiles) if (/\.(png|jpe?g|webp)$/i.test(f) && !items.some(i => i.file === rel(f))) add('shots', f, 'move', 'screenshot in the root', path.join(dest, path.basename(f)));
}

// Only listed: loose documents in the root and the scratch folder.
const review = [];
for (const f of rootFiles) {
  if (items.some(i => i.file === rel(f)) || statSync(f).size === 0) continue;
  if (/\.(pdf|md|docx?|txt|exe|zip|blend)$/i.test(f)) review.push({ file: rel(f), bytes: statSync(f).size, why: /\.exe$/i.test(f) ? 'installer di root (folder build-nya dist/)' : 'file lepas di root: pindahkan ke kartu proyeknya, atau biarkan' });
}
const scratch = path.join(repo, 'scratch');
if (existsSync(scratch)) {
  const files = walk(scratch);
  if (files.length) review.push({ file: 'scratch/', bytes: files.reduce((n, f) => n + statSync(f).size, 0), why: `${files.length} file kerja agen; kosongkan sendiri saat tidak ada agen yang jalan` });
}

// ---------- Apply ----------
async function recycle(files) {
  if (!files.length) return;
  if (isWin) {
    const script = 'Add-Type -AssemblyName Microsoft.VisualBasic; $p = $env:TIDY_PATHS | ConvertFrom-Json; foreach ($x in $p) { [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile($x, "OnlyErrorDialogs", "SendToRecycleBin") }';
    await run('powershell.exe', ['-NoProfile', '-NonInteractive', '-Command', script], {
      windowsHide: true, env: { ...process.env, TIDY_PATHS: JSON.stringify(files.map(f => path.join(repo, f))) },
    });
  } else {
    const bin = path.join(repo, 'mr_mak', 'temp_disposable', '_trash', new Date().toISOString().slice(0, 10));
    mkdirSync(bin, { recursive: true });
    for (const f of files) renameSync(path.join(repo, f), path.join(bin, path.basename(f)));
  }
}

const total = items.reduce((n, i) => n + i.bytes, 0);
if (APPLY && items.length) {
  await recycle(items.filter(i => i.action === 'recycle').map(i => i.file));
  for (const i of items.filter(x => x.action === 'move')) {
    mkdirSync(path.dirname(path.join(repo, i.to)), { recursive: true });
    renameSync(path.join(repo, i.file), path.join(repo, i.to));
  }
  const logDir = path.join(os.homedir(), '.mrmak', 'tidy');
  mkdirSync(logDir, { recursive: true });
  const at = new Date().toISOString();
  for (const i of items) appendFileSync(path.join(logDir, 'history.jsonl'), `${JSON.stringify({ at, repo, ...i })}\n`);
}

if (JSON_OUT) {
  console.log(JSON.stringify({ applied: APPLY, total, items, review }, null, 2));
} else {
  const color = process.stdout.isTTY && !process.env.NO_COLOR;
  const paint = (c, s) => (color ? `\x1b[${c}m${s}\x1b[0m` : s);
  const TITLE = { blend: 'Backup Blender (.blend1)', empty: 'File kosong', fake: 'Gambar palsu (halaman web tersimpan)', dupe: 'File kembar', shots: 'Screenshot di root' };
  console.log(paint(1, `\nMr. Mak tidy — ${APPLY ? 'DIJALANKAN' : 'pratinjau, belum ada yang diubah'}`));
  if (!items.length) console.log('\nTidak ada yang perlu dibersihkan.');
  for (const kind of Object.keys(TITLE)) {
    const list = items.filter(i => i.kind === kind);
    if (!list.length) continue;
    console.log(`\n${paint(1, TITLE[kind])}`);
    for (const i of list) console.log(`  ${i.action === 'move' ? '→' : '🗑'} ${i.file} ${paint(90, `(${size(i.bytes)}${i.to ? ` → ${i.to}` : ''}${kind === 'dupe' ? `, ${i.why}` : ''})`)}`);
  }
  if (review.length) {
    console.log(`\n${paint(1, 'Periksa sendiri (tidak diubah)')}`);
    for (const r of review) console.log(`  · ${r.file} ${paint(90, `(${size(r.bytes)}) ${r.why}`)}`);
  }
  const verb = APPLY ? 'Dibersihkan' : 'Bisa dibersihkan';
  console.log(`\n${verb}: ${items.length} file, ${size(total)}.${APPLY ? ' File yang dihapus ada di Recycle Bin.' : items.length ? ' Jalankan dengan --apply untuk melakukannya (yang dihapus masuk Recycle Bin).' : ''}\n`);
}
