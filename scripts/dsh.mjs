#!/usr/bin/env node
// DeepSeek Harness (dsh) for Mr. Mak: the official desktop app as the one dsh,
// working in its own folder, "deepseek projek", the Mr. Mak way.
//
//   npm run dsh:install   install (or repair) DeepSeek Harness Desktop + the setup below
//   npm run dsh:update    newest DeepSeek Harness Desktop + the setup below again
//   npm run dsh           open DeepSeek Harness Desktop (it opens deepseek projek)
//   node scripts/dsh.mjs setup    only the setup below (no download)
//   node scripts/dsh.mjs status   what is installed and where
//
// The setup:
//   - a `dsh` command on PATH that runs the desktop app's own CLI (same version as the app)
//   - deepseek projek (MRMAK_DSH_PROJECT, default: the folder "deepseek projek" beside this
//     repository) as dsh's default workspace
//   - every skill: this repo's .agents/skills plus Claude's own user skills, copied to ~/.dsh/skills
//     (deepseek projek's own .agents/skills is read by dsh directly)
//   - the MCP servers of deepseek projek's .mcp.json plus the `agents` server (OpenCode and
//     Command Code), in ~/.dsh/cordis.patch.yml
//   - the plugins in the desktop and web profiles: Latar (tools/dsh-background) and
//     Workspace (tools/dsh-workspace), the project board of deepseek projek
//   - tuned defaults, written once so a later choice in the app is kept: DeepSeek V4 Pro at high
//     effort for new sessions, and the official session titles, session search and Auto review
//     bundles switched on
//
// The app installer comes only from download.deepseek.com and must carry a valid
// Authenticode signature from Hangzhou DeepSeek before it runs. The desktop app
// also updates itself.
import { execFileSync, spawn } from 'node:child_process';
import { randomUUID } from 'node:crypto';
import { existsSync, readFileSync } from 'node:fs';
import { cp, mkdir, readFile, readdir, rm, writeFile } from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const repo = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const isWindows = process.platform === 'win32';
const home = os.homedir();
const local = process.env.LOCALAPPDATA || path.join(home, 'AppData', 'Local');
const dshHome = process.env.DSH_HOME || path.join(home, '.dsh');
const project = path.resolve(process.env.MRMAK_DSH_PROJECT || path.join(repo, '..', 'deepseek projek'));
const appDir = path.join(local, 'Programs', 'DeepSeek Harness');
const appExe = path.join(appDir, 'DeepSeek Harness.exe');
const appCli = path.join(appDir, 'resources', 'runtime', 'cli', 'bin', 'dsh.cmd');
const binDir = path.join(local, 'MrMak', 'dsh', 'bin');
const installerUrl = 'https://download.deepseek.com/desktop/dsh-latest-windows-x64.exe';
const signer = 'Hangzhou DeepSeek Artificial Intelligence Co., Ltd.';
const PLUGINS = [
  { name: 'mrmak-dsh-background', id: 'mrmak-background', source: path.join(repo, 'tools', 'dsh-background') },
  { name: 'mrmak-dsh-workspace', id: 'mrmak-workspace', source: path.join(repo, 'tools', 'dsh-workspace') },
];
const BUNDLES = ['@deepseek-ai/dsh-experimental-session-titles-bundle', '@deepseek-ai/dsh-experimental-session-search', '@deepseek-ai/dsh-experimental-auto-review'];
const DEFAULT_MODEL = { provider: 'deepseek-official', model: 'deepseek-v4-pro', reasoningEffort: 'high' };
const BEGIN = '# >>> mrmak (written by scripts/dsh.mjs; edit outside this block)';
const END = '# <<< mrmak';
const ONCE_BEGIN = '# >>> mrmak-defaults (written once by scripts/dsh.mjs; change freely)';
const ONCE_END = '# <<< mrmak-defaults';

const log = line => console.log(`[dsh] ${line}`);

function installedVersion() {
  if (!existsSync(appCli)) return null;
  try { return execFileSync('cmd.exe', ['/d', '/c', appCli, '--version'], { encoding: 'utf8', windowsHide: true }).trim(); } catch { return null; }
}

function powershell(script, env = {}) {
  return execFileSync('powershell', ['-NoProfile', '-NonInteractive', '-Command', script], { encoding: 'utf8', windowsHide: true, env: { ...process.env, ...env } }).trim();
}

function appRunning() {
  if (!isWindows) return false;
  return /DeepSeek Harness\.exe/i.test(execFileSync('tasklist', ['/FI', 'IMAGENAME eq DeepSeek Harness.exe', '/NH'], { encoding: 'utf8', windowsHide: true }));
}

// ── desktop app ────────────────────────────────────────────────────────────
async function latestRelease() {
  const response = await fetch(installerUrl, { method: 'HEAD', redirect: 'follow' });
  if (!response.ok) throw new Error(`download.deepseek.com answered ${response.status}`);
  const name = /filename="?([^";]+)"?/i.exec(response.headers.get('content-disposition') || '')?.[1] || 'deepseek-harness-latest-win-x64.exe';
  return { name, version: /harness-(.+?)-win/i.exec(name)?.[1] || null, size: Number(response.headers.get('content-length') || 0) };
}

async function installDesktop({ update }) {
  if (!isWindows) throw new Error('This script installs the Windows desktop app. On macOS download it from https://www.deepseek.com/en/harness/');
  const current = installedVersion();
  const release = await latestRelease();
  if (current && (!update || current === release.version)) { log(`DeepSeek Harness Desktop ${current} is installed${update ? ' and current' : ''}`); return; }
  log(`Downloading ${release.name} (${Math.round(release.size / 1e6)} MB) from download.deepseek.com`);
  const temp = path.join(os.tmpdir(), `mrmak-dsh-${Date.now()}`);
  await mkdir(temp, { recursive: true });
  const file = path.join(temp, release.name);
  const response = await fetch(installerUrl, { redirect: 'follow' });
  if (!response.ok) throw new Error(`Download failed: ${response.status}`);
  await writeFile(file, Buffer.from(await response.arrayBuffer()));
  const signature = powershell('$s = Get-AuthenticodeSignature -LiteralPath $env:MRMAK_FILE; "$($s.Status)|$($s.SignerCertificate.Subject)"', { MRMAK_FILE: file });
  const [status, subject = ''] = signature.split('|');
  if (status !== 'Valid' || !subject.includes(signer)) {
    await rm(temp, { recursive: true, force: true });
    throw new Error(`The installer signature is not valid (${status}); it was deleted and not run.`);
  }
  log(`Signature valid (${signer}). Installing…`);
  if (appRunning()) {
    log('DeepSeek Harness is open; it is closed for the update.');
    try { execFileSync('taskkill', ['/IM', 'DeepSeek Harness.exe', '/T'], { stdio: 'ignore' }); } catch { /* Already closing. */ }
    await new Promise(resolve => setTimeout(resolve, 3000));
  }
  execFileSync(file, ['/S'], { stdio: 'inherit', windowsHide: true });
  await rm(temp, { recursive: true, force: true });
  log(`DeepSeek Harness Desktop ${installedVersion() || release.version} installed in ${appDir}`);
}

// ── dsh command ────────────────────────────────────────────────────────────
async function writeShim() {
  if (!existsSync(appCli)) throw new Error('DeepSeek Harness Desktop is not installed. Run: npm run dsh:install');
  await mkdir(binDir, { recursive: true });
  await writeFile(path.join(binDir, 'dsh.cmd'), `@echo off\r\ncall "${appCli}" %*\r\nexit /b %errorlevel%\r\n`);
  await rm(path.join(binDir, 'dsh.ps1'), { force: true });
  const userPath = powershell("[Environment]::GetEnvironmentVariable('Path','User')");
  if (!userPath.split(';').some(item => item && path.resolve(item).toLowerCase() === binDir.toLowerCase())) {
    powershell("[Environment]::SetEnvironmentVariable('Path', $env:MRMAK_NEXT_PATH, 'User')", { MRMAK_NEXT_PATH: [userPath, binDir].filter(Boolean).join(';') });
    log(`Added ${binDir} to your PATH (new terminals know \`dsh\`)`);
  }
}

// ── default workspace ──────────────────────────────────────────────────────
// dsh keeps its workspaces in ~/.dsh/storages/workspace.json. deepseek projek is
// added (once) and made the default, so the app and New Session open there.
// The app rewrites this file while it runs, so it must be closed.
async function registerWorkspace() {
  if (!existsSync(project)) { log(`No ${project}; default workspace unchanged`); return; }
  const file = path.join(dshHome, 'storages', 'workspace.json');
  let data;
  try { data = JSON.parse(await readFile(file, 'utf8')); } catch { log('Open DeepSeek Harness once, close it, then run setup again to make deepseek projek the default workspace'); return; }
  const table = data.tables?.workspaces || {};
  const same = value => path.resolve(value || '').toLowerCase() === project.toLowerCase();
  let id = Object.keys(table).find(key => same(table[key].path));
  if (id && data.global.defaultWorkspaceId === id) { log(`Default workspace: ${project}`); return; }
  if (appRunning()) { log('Close DeepSeek Harness, then run `npm run dsh:setup` again to make deepseek projek the default workspace'); return; }
  const now = new Date().toISOString();
  if (!id) {
    id = randomUUID();
    table[id] = { path: project, title: path.basename(project), sessionIds: [], createdAt: now, updatedAt: now };
    data.global.workspaceIds = [id, ...(data.global.workspaceIds || []).filter(item => item !== id)];
  }
  data.tables.workspaces = table;
  data.global.defaultWorkspaceId = id;
  await writeFile(`${file}.mrmak-tmp`, `${JSON.stringify(data, null, 2)}\n`);
  await cp(`${file}.mrmak-tmp`, file);
  await rm(`${file}.mrmak-tmp`, { force: true });
  log(`Default workspace: ${project}`);
}

// ── skills ─────────────────────────────────────────────────────────────────
// Claude's own user skills first, then this repo's skills, which win a name clash
// because .agents/skills is the maintained source. Skills this script copied
// before and that are gone now are removed; skills added to ~/.dsh/skills by
// hand are left alone.
async function skillDirs(root) {
  const found = [];
  if (!existsSync(root)) return found;
  for (const entry of await readdir(root, { withFileTypes: true })) {
    if (!entry.isDirectory() || entry.name.startsWith('.')) continue;
    const dir = path.join(root, entry.name);
    if (existsSync(path.join(dir, 'SKILL.md'))) found.push(dir);
    else if (entry.name === 'synced') for (const account of await readdir(dir, { withFileTypes: true })) if (account.isDirectory()) found.push(...await skillDirs(path.join(dir, account.name)));
  }
  return found;
}

function frontmatterProblem(file) {
  const text = readFileSync(file, 'utf8');
  const match = /^---\r?\n([\s\S]*?)\r?\n---/.exec(text);
  if (!match) return 'no frontmatter';
  const name = /^name:\s*["']?([^"'\r\n]+)/m.exec(match[1])?.[1]?.trim();
  if (!name || !/^[a-z0-9]+(-[a-z0-9]+)*$/.test(name)) return `name "${name || ''}" is not kebab-case`;
  if (!/^description:/m.test(match[1])) return 'no description';
  return null;
}

// ── small-window models ────────────────────────────────────────────────────
// Coarena's models have a 128k window and a 16.4k output limit per reply.
//   - The Coarena routes declare 50k more window (coarenaModels), so dsh starts
//     summarizing near 96k instead of 46k (dsh's rule, min(80% of W, W − output −
//     64k), fires at 46k for W = 128k, before a session has even started). A
//     request that still overflows comes back as CONTEXT_WINDOW_EXCEEDED, which
//     dsh answers by summarizing and retrying. Only the Coarena routes carry this,
//     so other models are never affected.
//   - "Mode tugas panjang" is a bundle with its own switch in Plugins. While it
//     is on, its Host plugin writes the small-window rules below to deepseek
//     projek's AGENTS.local.md, a local overlay dsh reads next to AGENTS.md;
//     switching it off (or closing dsh) deletes that file. OpenCode and Command
//     Code do not read AGENTS.local.md.
//   - Claude-only skills (they drive tools dsh does not have) are left out.
const CLAUDE_ONLY_SKILLS = ['built-in-browser', 'chrome-browser', 'computer-use', 'docs', 'import-memory', 'morning', 'google-workspace'];

// Older versions of this script wrote the rules into AGENTS.md itself.
const OLD_RULES = /\n*<!-- >>> mrmak long-task mode[^\n]*-->[\s\S]*?<!-- <<< mrmak long-task mode -->\n*/g;
async function removeOldRules() {
  const file = path.join(project, 'AGENTS.md');
  if (!existsSync(file)) return;
  const text = (await readFile(file, 'utf8')).replace(/\r\n/g, '\n');
  if (OLD_RULES.test(text)) await writeFile(file, text.replace(OLD_RULES, '\n\n').replace(/\n{3,}/g, '\n\n'));
}

const LONG_TASK_RULES = `# Mode tugas panjang (small-window models)

DeepSeek Harness writes this file while the "Mode tugas panjang" switch in
Plugins is on and deletes it when the switch is off. These rules apply only when
the session's model has a context window of 128K tokens or less, or an output
limit of 16K tokens or less (the Coarena models). On larger models, ignore them.

- **Memory lives on disk.** At the start of a session, and again after the
  conversation was summarized, read the project's \`execution-plan.md\` and
  \`execution-log.md\` before acting. Update the log after every finished item,
  with the decisions and file names the next session needs.
- **One plan item per session** (or a few small ones). When it is done and
  logged, tell the user to continue in a new session (Workspace → Lanjutkan di
  sesi baru) instead of starting the next large item in a full conversation.
- **Write in parts.** At most about 400 lines per file write or edit; build a
  long file section by section, appending each part.
- **Thinking counts against the 16K output limit.** Before writing a long file,
  keep the reasoning short and put the effort into the file.
- **Read in ranges.** Read a large file with offset and limit, only the part you
  need; do not re-read whole files whose content is already in the log.
- **Hand broad reading or searching to a subagent** and keep only its
  conclusion in this conversation.
`;

// "Pelindung rahasia": the Host plugin in tools/dsh-secret-guard as a bundle
// with its own switch in Plugins (on by default). It refuses tool calls that
// reach for secrets and replaces every known key in tool results with
// [RAHASIA]; scripts that need keys run through deepseek projek's
// scripts/secret-run.mjs (DPAPI vault).
async function secretGuardBundleFiles() {
  const description = 'Melindungi kunci API dari AI: membaca .env, file kredensial/token, brankas Mr. Mak, kunci SSH, isi environment atau membuka enkripsi DPAPI ditolak, dan setiap nilai kunci yang muncul di hasil tool diganti [RAHASIA] sebelum dibaca model. Script yang butuh kunci tetap jalan lewat node scripts/secret-run.mjs <tugas>. Sebaiknya selalu nyala.';
  return {
    'package.json': `${JSON.stringify({ name: 'mrmak-secret-guard', version: '1.0.0', description: 'Pelindung rahasia', icon: './icon.svg', private: true, type: 'module', exports: { '.': './index.js', './package.json': './package.json', './cordis.patch.yml': './cordis.patch.yml', './locale/*.json': './locale/*.json', './icon': './icon.svg' }, files: ['index.js', 'cordis.patch.yml', 'icon.svg', 'locale'], dsh: { bundle: { patch: './cordis.patch.yml', listedByDefault: true } } }, null, 2)}\n`,
    'index.js': await readFile(path.join(repo, 'tools', 'dsh-secret-guard', 'index.js'), 'utf8'),
    'cordis.patch.yml': `# Pelindung rahasia, written by Mr. Mak scripts/dsh.mjs\n- insert:\n    - id: mrmak-secret-guard\n      name: 'mrmak-secret-guard'\n      config:\n        folders: ${yaml([project, repo].filter(existsSync))}\n`,
    'icon.svg': '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#4176e6" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3l7 3v6c0 4.2-3 7.6-7 9-4-1.4-7-4.8-7-9V6z"/><rect x="9" y="11" width="6" height="5" rx="1"/><path d="M10.5 11V9.5a1.5 1.5 0 0 1 3 0V11"/></svg>\n',
    'locale/en.json': `${JSON.stringify({ meta: { title: 'Pelindung rahasia', description } }, null, 2)}\n`,
    'locale/id.json': `${JSON.stringify({ meta: { title: 'Pelindung rahasia', description } }, null, 2)}\n`,
  };
}

function longTaskBundleFiles() {
  const index = `// Mode tugas panjang: Host plugin of the Mr. Mak bundle "mrmak-long-task".
// While this plugin runs (its switch in Plugins is on) it keeps the small-window
// rules in deepseek projek's AGENTS.local.md; when it stops (switch off, or dsh
// closing) it deletes that file. Written by Mr. Mak scripts/dsh.mjs.
import { existsSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import path from 'node:path';

export const name = 'mrmak-long-task';
const RULES = ${JSON.stringify(LONG_TASK_RULES)};

export function apply(ctx, config) {
  const project = config && config.project;
  if (!project || !existsSync(project)) return;
  const file = path.join(project, 'AGENTS.local.md');
  const mine = () => { try { return readFileSync(file, 'utf8').startsWith('# Mode tugas panjang'); } catch { return false; } };
  if (!existsSync(file) || mine()) writeFileSync(file, RULES);
  ctx.effect(() => () => { if (mine()) rmSync(file, { force: true }); });
}
`;
  const description = 'Untuk model kecil seperti Coarena (128K konteks, 16K output): DeepSeek Harness mengikuti aturan tugas panjang (ingatan di file plan/log, satu item rencana per sesi, menulis file per bagian, membaca per potongan, subagent untuk bacaan berat). Model yang lebih besar mengabaikan aturan ini; OpenCode dan Command Code tidak terpengaruh. Berlaku untuk sesi baru.';
  return {
    'package.json': `${JSON.stringify({ name: 'mrmak-long-task', version: '1.0.0', description: 'Mode tugas panjang', icon: './icon.svg', private: true, type: 'module', exports: { '.': './index.js', './package.json': './package.json', './cordis.patch.yml': './cordis.patch.yml', './locale/*.json': './locale/*.json', './icon': './icon.svg' }, files: ['index.js', 'cordis.patch.yml', 'icon.svg', 'locale'], dsh: { bundle: { patch: './cordis.patch.yml', listedByDefault: true } } }, null, 2)}\n`,
    'index.js': index,
    'cordis.patch.yml': `# Mode tugas panjang, written by Mr. Mak scripts/dsh.mjs\n- insert:\n    - id: mrmak-long-task\n      name: 'mrmak-long-task'\n      config:\n        project: ${yaml(project)}\n`,
    'icon.svg': '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#4176e6" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M5 4h10l4 4v12H5z"/><path d="M15 4v4h4M8 12h8M8 16h5"/></svg>\n',
    'locale/en.json': `${JSON.stringify({ meta: { title: 'Mode tugas panjang', description } }, null, 2)}\n`,
    'locale/id.json': `${JSON.stringify({ meta: { title: 'Mode tugas panjang', description } }, null, 2)}\n`,
  };
}

async function importSkills() {
  const target = path.join(dshHome, 'skills');
  await mkdir(target, { recursive: true });
  const markerFile = path.join(target, '.mrmak-skills.json');
  let previous = [];
  try { previous = JSON.parse(await readFile(markerFile, 'utf8')); } catch { /* First import. */ }
  const sources = [...await skillDirs(path.join(home, '.claude', 'skills')), ...await skillDirs(path.join(repo, '.agents', 'skills'))];
  const leaveOut = CLAUDE_ONLY_SKILLS;
  const names = new Set(), problems = [];
  for (const dir of sources) {
    const name = path.basename(dir);
    if (leaveOut.includes(name)) continue;
    await rm(path.join(target, name), { recursive: true, force: true });
    await cp(dir, path.join(target, name), { recursive: true, filter: item => !/[\\/](node_modules|__pycache__|\.venv)([\\/]|$)/.test(item) });
    names.add(name);
    const problem = frontmatterProblem(path.join(dir, 'SKILL.md'));
    if (problem) problems.push(`${name}: ${problem}`);
  }
  for (const name of previous) if (!names.has(name)) await rm(path.join(target, name), { recursive: true, force: true });
  await writeFile(markerFile, `${JSON.stringify([...names].sort(), null, 2)}\n`);
  log(`${names.size} skills in ${target}${leaveOut.length ? ` (Claude-only skills left out)` : ''}`);
  for (const problem of problems) log(`  skipped by dsh until fixed: ${problem}`);
}

// ── MCP servers ────────────────────────────────────────────────────────────
// deepseek projek's .mcp.json (the same list OpenCode and Command Code use there)
// plus `agents`, the OpenCode / Command Code bridge. stdio servers only: dsh's
// MCP client has no OAuth sign-in, so Hyper3D and Kaggle stay with Claude Code.
// Without deepseek projek, Claude Code's own servers are used. A server whose
// script is missing is left out instead of failing at every start.
function mcpServers() {
  const servers = new Map();
  const base = existsSync(path.join(project, '.mcp.json')) ? project : repo;
  const add = (name, config) => {
    if (servers.has(name) || !config || config.type === 'http' || config.type === 'sse' || config.url || !config.command) return;
    const script = (config.args || []).find(arg => /\.(mjs|cjs|js|py)$/i.test(arg));
    if (script && !existsSync(path.isAbsolute(script) ? script : path.join(base, script))) return;
    if (!/^[A-Za-z0-9_-]{1,32}$/.test(name)) return;
    servers.set(name, config);
  };
  try { for (const [name, config] of Object.entries(JSON.parse(readFileSync(path.join(base, '.mcp.json'), 'utf8')).mcpServers || {})) add(name, config); } catch { /* No project servers. */ }
  if (existsSync(path.join(project, 'tools', 'agent-bridge', 'mcp.mjs'))) add('agents', { command: 'node', args: ['tools/agent-bridge/mcp.mjs'] });
  if (base === repo) {
    let user = {};
    try { user = JSON.parse(readFileSync(path.join(home, '.claude.json'), 'utf8')); } catch { /* No Claude Code config. */ }
    for (const [name, config] of Object.entries(user.mcpServers || {})) add(name, config);
    const own = Object.entries(user.projects || {}).find(([dir]) => path.resolve(dir).toLowerCase() === repo.toLowerCase())?.[1];
    for (const [name, config] of Object.entries(own?.mcpServers || {})) add(name, config);
  }
  return { servers, base };
}

const yaml = value => JSON.stringify(value);

// A patch file is a YAML sequence. Our managed entries live between the markers
// so settings dsh itself writes there (theme, fonts, model providers) are kept.
// Markers match whole lines only (`# <<< mrmak` is not `# <<< mrmak-defaults`),
// every old copy of a block is removed, and blocks go at the top of the file:
// dsh's settings pages append their rows at the end, outside our markers.
// A write-once block is added only when it is not there yet, so later edits stay.
const escapeRegex = value => value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
const blockPattern = (begin, end) => new RegExp(`^${escapeRegex(begin)}[ \\t]*\\r?\\n[\\s\\S]*?^${escapeRegex(end)}[ \\t]*(?:\\r?\\n|$)`, 'gm');

async function writeManagedBlock(file, block, { begin = BEGIN, end = END, once = false } = {}) {
  let text = '';
  try { text = await readFile(file, 'utf8'); } catch { /* New file. */ }
  if (once && new RegExp(`^${escapeRegex(begin)}[ \\t]*$`, 'm').test(text)) return false;
  text = text.replace(blockPattern(begin, end), '');
  const lines = text.replace(/\r\n/g, '\n').split('\n');
  let head = 0;
  while (head < lines.length && !/^# >>> /.test(lines[head]) && (/^\s*#/.test(lines[head]) || !lines[head].trim())) head++;
  const header = lines.slice(0, head).join('\n').replace(/\n{3,}/g, '\n\n').trim();
  let body = lines.slice(head).join('\n').replace(/\n{3,}/g, '\n\n').trim();
  if (/^\[\s*\]$/.test(body)) body = '';
  const next = [header, block ? `${begin}\n${block}\n${end}` : '', body].filter(Boolean).join('\n\n');
  await mkdir(path.dirname(file), { recursive: true });
  await writeFile(file, next ? `${next}\n` : '[]\n');
  return true;
}

// Every MCP server becomes a small configuration-only dsh bundle in each app
// profile (the way dsh's own docs connect MCP servers), so it shows up in
// Plugins with its own on/off switch. Its tools leave every request while it is
// off (Roblox Studio alone is about 21k tokens of tool schemas). A bundle is
// switched on only the first time setup adds it; after that, the user's switch
// in Plugins is kept.
const MCP_INFO = {
  'mrmak-adfree': ['AdFree Browser', 'Browser AdFree kamu (Google Flow, MiniMax Audio, Colab, Roblox Creator Hub) untuk semua pekerjaan di website.'],
  gdrive: ['Google Drive', 'Unggah dan cari file di Google Drive kamu.'],
  'klip-studio': ['Klip Studio', 'Editor video lokal Klip Studio (salinan Mr. Mak).'],
  'colab-mcp': ['Google Colab', 'Menjalankan AI di Google Colab (Whisper, upscaler, model terbuka, dan lain-lain).'],
  Blender: ['Blender', 'Blender yang sedang terbuka: modeling, rig, animasi, render.'],
  Roblox_Studio: ['Roblox Studio', 'Roblox Studio yang sedang terbuka: map, bangunan, script, test. Sekitar 21k token tool; matikan saat tidak mengerjakan Roblox.'],
  agents: ['OpenCode & Command Code', 'Menyerahkan satu tugas ke OpenCode atau Command Code, hanya saat kamu menyuruhnya.'],
};
const ICON = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#4176e6" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="4" width="18" height="16" rx="3"/><path d="M8 9l3 3-3 3M13 15h3"/></svg>\n';
const bundleName = name => `mrmak-mcp-${name.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '')}`;

async function installMcpBundles(dir) {
  const { servers, base } = mcpServers();
  const manifestFile = path.join(dir, 'package.json');
  const markerFile = path.join(dir, '.mrmak-mcp-bundles.json');
  const manifest = JSON.parse(await readFile(manifestFile, 'utf8'));
  let added = [];
  try { added = JSON.parse(await readFile(markerFile, 'utf8')); } catch { /* First run. */ }
  manifest.dependencies ||= {};
  const bundles = manifest.dsh.profile.bundles;
  const wanted = new Map([...servers].map(([name, config]) => [bundleName(name), { name, config }]));
  for (const old of Object.keys(manifest.dependencies).filter(name => name.startsWith('mrmak-mcp-') && !wanted.has(name))) {
    delete manifest.dependencies[old];
    if (bundles.includes(old)) bundles.splice(bundles.indexOf(old), 1);
    await rm(path.join(dir, 'node_modules', old), { recursive: true, force: true });
    await rm(path.join(dir, 'mrmak-bundles', old), { recursive: true, force: true });
  }
  const packages = new Map();
  for (const [pkg, { name, config }] of wanted) {
    const [title, description] = MCP_INFO[name] || [name, `MCP server ${name}.`];
    const row = [`- insert:`, `    - id: ${pkg}`, "      name: '@deepseek-ai/dsh-mcp-client'", '      config:', `        serverName: ${yaml(name)}`, '        transport: stdio',
      `        command: ${yaml(config.command)}`, `        args: ${yaml(config.args || [])}`, `        cwd: ${yaml(base)}`, '        toolCallTimeoutMs: 600000',
      ...(Object.keys(config.env || {}).length ? ['        env:', ...Object.entries(config.env).map(([key, value]) => `          ${key}: ${yaml(String(value))}`)] : [])].join('\n');
    const files = {
      'package.json': `${JSON.stringify({ name: pkg, version: '1.0.0', description: `MCP: ${title}`, icon: './icon.svg', private: true, files: ['cordis.patch.yml', 'icon.svg', 'locale'], dsh: { bundle: { patch: './cordis.patch.yml', listedByDefault: true } } }, null, 2)}\n`,
      'cordis.patch.yml': `# MCP server ${name}, written by Mr. Mak scripts/dsh.mjs\n${row}\n`,
      'icon.svg': ICON,
      'locale/en.json': `${JSON.stringify({ meta: { title: `MCP · ${title}`, description } }, null, 2)}\n`,
      'locale/id.json': `${JSON.stringify({ meta: { title: `MCP · ${title}`, description } }, null, 2)}\n`,
    };
    packages.set(pkg, files);
  }
  if (existsSync(project)) packages.set('mrmak-long-task', longTaskBundleFiles());
  if (existsSync(path.join(repo, 'tools', 'dsh-secret-guard', 'index.js'))) packages.set('mrmak-secret-guard', await secretGuardBundleFiles());
  for (const [pkg, files] of packages) {
    for (const target of [path.join(dir, 'mrmak-bundles', pkg), path.join(dir, 'node_modules', pkg)]) {
      await rm(target, { recursive: true, force: true });
      for (const [file, content] of Object.entries(files)) { await mkdir(path.dirname(path.join(target, file)), { recursive: true }); await writeFile(path.join(target, file), content); }
    }
    manifest.dependencies[pkg] = `link:./mrmak-bundles/${pkg}`;
    if (!added.includes(pkg) && !bundles.includes(pkg)) bundles.push(pkg);
  }
  await writeFile(manifestFile, `${JSON.stringify(manifest, null, 2)}\n`);
  await writeFile(markerFile, `${JSON.stringify([...new Set([...added, ...packages.keys()])], null, 2)}\n`);
  const on = [...wanted.keys()].filter(pkg => manifest.dsh.profile.bundles.includes(pkg));
  const longTask = manifest.dsh.profile.bundles.includes('mrmak-long-task');
  return `MCP bundles ${on.length}/${wanted.size} on; Mode tugas panjang ${longTask ? 'on' : 'off'}`;
}

async function setupMcp() {
  await writeManagedBlock(path.join(dshHome, 'cordis.patch.yml'), '');
  const found = mcpServers();
  log(`${found.servers.size} MCP servers (from ${found.base}): ${[...found.servers.keys()].join(', ') || 'none'}; each is a bundle with its own switch in Plugins`);
}

// ── profiles: plugins, bundles, defaults ───────────────────────────────────
async function uiProfiles() {
  const profiles = path.join(dshHome, 'profiles');
  if (!existsSync(profiles)) return [];
  return (await readdir(profiles, { withFileTypes: true }))
    .filter(entry => entry.isDirectory() && existsSync(path.join(profiles, entry.name, 'package.json')) && !['headless', 'sdk', 'sdk-minimal', 'acp'].includes(entry.name))
    .map(entry => path.join(profiles, entry.name));
}

// The plugins are copied into each profile's node_modules (where dsh resolves
// profile plugins) and mounted by rows in that profile's own patch. The
// Workspace plugin is told where deepseek projek is.
async function installPlugins(dir) {
  for (const plugin of PLUGINS) {
    if (!existsSync(plugin.source)) continue;
    const target = path.join(dir, 'node_modules', plugin.name);
    await rm(target, { recursive: true, force: true });
    await cp(plugin.source, target, { recursive: true, filter: item => !/README\.md$/.test(item) });
    const client = path.join(target, 'lib', 'client.js');
    const text = await readFile(client, 'utf8');
    if (text.includes('__MRMAK_PROJECT__')) await writeFile(client, text.replaceAll('__MRMAK_PROJECT__', JSON.stringify(project).slice(1, -1)));
  }
  const rows = PLUGINS.filter(plugin => existsSync(plugin.source)).map(plugin => `    - id: ${plugin.id}\n      name: '${plugin.name}'`).join('\n');
  await writeManagedBlock(path.join(dir, 'cordis.patch.yml'), `- insert:\n${rows}`);
  return installMcpBundles(dir);
}

// Bundles this script switched on are remembered, so one the user turns off in
// Plugins stays off.
async function enableBundles(dir) {
  const manifestFile = path.join(dir, 'package.json');
  const markerFile = path.join(dir, '.mrmak-bundles.json');
  const manifest = JSON.parse(await readFile(manifestFile, 'utf8'));
  let done = [];
  try { done = JSON.parse(await readFile(markerFile, 'utf8')); } catch { /* First run. */ }
  const bundles = manifest.dsh?.profile?.bundles || [];
  const added = BUNDLES.filter(name => !done.includes(name) && !bundles.includes(name));
  if (added.length) {
    manifest.dsh.profile.bundles = [...bundles, ...added];
    await writeFile(manifestFile, `${JSON.stringify(manifest, null, 2)}\n`);
  }
  await writeFile(markerFile, `${JSON.stringify([...new Set([...done, ...BUNDLES])], null, 2)}\n`);
  return added;
}

async function setupProfiles() {
  const dirs = await uiProfiles();
  if (!dirs.length) { log('Open DeepSeek Harness once, then run `npm run dsh:setup` again for the plugins and defaults'); return; }
  for (const dir of dirs) {
    const mcp = await installPlugins(dir);
    const added = await enableBundles(dir);
    const wrote = await writeManagedBlock(path.join(dir, 'cordis.patch.yml'), `- id: agent-default-model\n  config:\n    provider: ${DEFAULT_MODEL.provider}\n    model: ${DEFAULT_MODEL.model}\n    reasoningEffort: ${DEFAULT_MODEL.reasoningEffort}`, { begin: ONCE_BEGIN, end: ONCE_END, once: true });
    log(`Profile ${path.basename(dir)}: plugins ${PLUGINS.map(plugin => plugin.id).join(', ')}; ${mcp}${added.length ? `; bundles on: ${added.map(name => name.replace('@deepseek-ai/dsh-experimental-', '')).join(', ')}` : ''}${wrote ? `; new sessions: ${DEFAULT_MODEL.model} (${DEFAULT_MODEL.reasoningEffort})` : ''}`);
  }
}

// ── Coarena (OpenAI- and Anthropic-compatible model API) ───────────────────
// Writes two routes from Coarena's live model list into the llm-pi-ai row of
// each UI profile: `coarena` (OpenAI Chat Completions, /api/v1) and
// `coarena-anthropic` (Anthropic Messages, /api). Both read the key from the
// credential reference COARENA_API_KEY in ~/.dsh/.credentials.yaml (Settings →
// Models writes it); no key is ever written to a patch file or this repository.
// The row is a normal profile row, so Settings → Models can still edit it.
const COARENA_LEVELS = ['minimal', 'low', 'medium', 'high', 'xhigh', 'max'];
function coarenaKey() {
  try { return /COARENA_API_KEY:\s*["']?([^"'\s]+)/.exec(readFileSync(path.join(dshHome, '.credentials.yaml'), 'utf8'))?.[1] || null; } catch { return null; }
}
// In long-task mode the declared window is the real one plus 50k: dsh then
// compacts at about real − 32k (96k for 128k) instead of real − 82k (46k), and
// a request that still overflows the real window comes back as
// CONTEXT_WINDOW_EXCEEDED, which dsh answers by compacting and retrying.
function coarenaModels(models, indent, { off }) {
  const pad = ' '.repeat(indent);
  return models.map(model => {
    const real = model.context_length || model.max_input_tokens || 128000;
    const lines = [`${pad}- id: ${yaml(model.id)}`, `${pad}  name: ${yaml(model.display_name || model.id)}`,
      `${pad}  contextWindow: ${real + 50000}`,
      `${pad}  maxTokens: ${model.max_completion_tokens || model.max_tokens || 16384}`,
      `${pad}  input: ${yaml(model.capabilities?.vision ? ['text', 'image'] : ['text'])}`];
    // dsh accepts only these level names (Coarena's "none" is dsh's off). On the
    // Anthropic route Claude 5.x refuses `thinking: disabled`, which dsh sends
    // for off, so that route offers real thinking levels only.
    const efforts = (model.capabilities?.efforts || []).filter(effort => COARENA_LEVELS.includes(effort));
    if (efforts.length) {
      lines.push(`${pad}  reasoningEfforts:`);
      if (off) lines.push(`${pad}    off:`);
      for (const effort of efforts) lines.push(`${pad}    ${effort}: ${effort}`);
    }
    return lines.join('\n');
  }).join('\n');
}
async function setupCoarena() {
  const key = coarenaKey();
  if (!key) { log('Coarena: add your key in DeepSeek Harness (Settings → Models, Custom model API, reference COARENA_API_KEY), then run `npm run dsh:coarena`'); return; }
  if (appRunning()) { log('Close DeepSeek Harness, then run `npm run dsh:coarena` again'); return; }
  const response = await fetch('https://coarena.ai/api/v1/models', { headers: { authorization: `Bearer ${key}` } });
  if (!response.ok) throw new Error(`Coarena answered ${response.status} for the model list`);
  const models = (await response.json()).data.filter(model => model.lifecycle !== 'retired');
  const row = ['- id: llm-pi-ai', '  name: "@deepseek-ai/dsh-llm-pi-ai"', '  config:', '    providers:',
    '      coarena:', '        displayName: Coarena (OpenAI-compatible)', '        apiKeyEnv: COARENA_API_KEY', '        api: openai-completions', '        baseURL: https://coarena.ai/api/v1', '        models:', coarenaModels(models, 10, { off: true }),
    '      coarena-anthropic:', '        displayName: Coarena (Anthropic-compatible)', '        apiKeyEnv: COARENA_API_KEY', '        api: anthropic-messages', '        baseURL: https://coarena.ai/api', '        models:', coarenaModels(models, 10, { off: false })].join('\n');
  for (const dir of await uiProfiles()) {
    const file = path.join(dir, 'cordis.patch.yml');
    let text = (await readFile(file, 'utf8')).replace(/\r\n/g, '\n').replace(/^﻿/, '');
    const start = text.search(/^- id: llm-pi-ai\s*$/m);
    if (start !== -1) {
      const block = text.slice(start);
      const others = /^ {6}(?!coarena(?:-anthropic)?:)[\w.-]+:\s*$/m.test(block.split(/\n(?=- |# >>> |# <<< )/)[0]);
      if (others) { log(`Coarena: ${path.basename(dir)} has other custom providers; add Coarena there in Settings → Models instead`); continue; }
      const next = text.slice(start + 1).search(/^(- |# >>> |# <<< )/m);
      text = text.slice(0, start) + (next === -1 ? '' : text.slice(start + 1 + next));
    }
    await writeFile(file, `${text.replace(/\s+$/, '')}\n\n${row}\n`);
    log(`Coarena: profile ${path.basename(dir)} has coarena + coarena-anthropic (${models.length} models each, summarizing near 96k)`);
  }
}

async function setup() {
  await writeShim();
  await registerWorkspace();
  await importSkills();
  await setupMcp();
  await setupProfiles();
  await removeOldRules();
  // A rules file left by a dsh that was killed while the switch was on.
  const selected = (await uiProfiles()).some(dir => { try { return JSON.parse(readFileSync(path.join(dir, 'package.json'), 'utf8')).dsh.profile.bundles.includes('mrmak-long-task'); } catch { return false; } });
  if (!selected) await rm(path.join(project, 'AGENTS.local.md'), { force: true });
  await rm(path.join(dshHome, '.mrmak-modes.json'), { force: true });
  if (coarenaKey()) await setupCoarena();
}

function status() {
  log(`app      ${installedVersion() || 'not installed'} (${appDir})`);
  log(`command  ${path.join(binDir, 'dsh.cmd')}`);
  log(`project  ${project}${existsSync(project) ? '' : ' (missing)'}`);
  log(`home     ${dshHome}`);
  log(`skills   ${existsSync(path.join(dshHome, 'skills')) ? readdirSafe(path.join(dshHome, 'skills')).length : 0} in ~/.dsh/skills, ${existsSync(path.join(project, '.agents', 'skills')) ? readdirSafe(path.join(project, '.agents', 'skills')).length : 0} in deepseek projek`);
  log(`MCP      ${[...mcpServers().servers.keys()].join(', ')} (switch each in Plugins)`);
  log(`long-task ${existsSync(path.join(project, 'AGENTS.local.md')) ? 'on (AGENTS.local.md present)' : 'off or DeepSeek Harness closed'}; switch it in Plugins → Mode tugas panjang`);
}
function readdirSafe(dir) { try { return execFileSync('cmd.exe', ['/d', '/c', 'dir', '/b', '/ad', dir], { encoding: 'utf8', windowsHide: true }).split(/\r?\n/).filter(Boolean); } catch { return []; } }

function open() {
  if (!existsSync(appExe)) throw new Error('DeepSeek Harness Desktop is not installed. Run: npm run dsh:install');
  spawn(appExe, [], { detached: true, stdio: 'ignore', cwd: existsSync(project) ? project : repo }).unref();
  log('DeepSeek Harness opened');
}

const [command = 'status'] = process.argv.slice(2);
try {
  if (command === 'install') { await installDesktop({ update: false }); if (!existsSync(path.join(dshHome, 'profiles', 'desktop'))) { open(); await new Promise(resolve => setTimeout(resolve, 10000)); } await setup(); status(); }
  else if (command === 'update') { await installDesktop({ update: true }); await setup(); status(); }
  else if (command === 'setup') { await setup(); status(); }
  else if (command === 'status') status();
  else if (command === 'open') open();
  else if (command === 'coarena') await setupCoarena();
  else { console.log('Usage: node scripts/dsh.mjs install|update|setup|status|open|coarena'); process.exit(1); }
} catch (error) {
  console.error(`[dsh] ${error.message}`);
  process.exit(1);
}
