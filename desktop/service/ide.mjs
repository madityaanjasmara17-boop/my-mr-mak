import { execFile, spawn } from 'node:child_process';
import { existsSync, readFileSync } from 'node:fs';
import { mkdir, readdir, readFile, writeFile } from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { promisify } from 'node:util';
import { deflateRawSync } from 'node:zlib';
import { resolveCommand } from './platform.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const EXTENSION = path.join(here, 'ide-extension');
const EXTENSION_ID = 'mrmak.mrmak-ide';
export const IDE_AGENT_IDS = ['antigravity-ide', 'vscode', 'claude-ide'];
export const isIde = agent => IDE_AGENT_IDS.includes(agent);

// Where each IDE is installed. Windows installs per user under Programs; other
// systems use the command on PATH.
const IDES = {
  'antigravity-ide': { label: 'Antigravity IDE', folder: 'Antigravity IDE', exe: 'Antigravity IDE.exe', command: 'antigravity-ide', data: '.antigravity-ide' },
  vscode: { label: 'VS Code', folder: 'Microsoft VS Code', exe: 'Code.exe', command: 'code', data: '.vscode' },
};

// The executable and its command-line script. The Windows .cmd runs the IDE as
// Node with its cli.js; doing the same here avoids a shell.
export function ideInstall(agent, env = process.env) {
  // Claude Code IDE: Claude Code fills an IDE window (Antigravity IDE, else VS
  // Code) and reaches the user's own Chrome through Claude in Chrome.
  if (agent === 'claude-ide') {
    const host = ideInstall('antigravity-ide', env) || ideInstall('vscode', env), claude = resolveCommand('claude', env);
    return host && claude ? { ...host, label: `Claude Code in ${host.label}`, claude } : null;
  }
  const ide = IDES[agent];
  if (!ide) return null;
  if (process.platform === 'win32') {
    const root = path.join(env.LOCALAPPDATA || '', 'Programs', ide.folder);
    const exe = path.join(root, ide.exe), cmd = path.join(root, 'bin', `${ide.command}.cmd`);
    if (!existsSync(exe)) return null;
    let cli = null;
    try { const match = /"%~dp0\.\.\\([^"]+cli\.js)"/.exec(readFileSync(cmd, 'utf8')); if (match) cli = path.join(root, match[1]); } catch { /* No CLI script. */ }
    return { ...ide, exe, cli: cli && existsSync(cli) ? cli : null, extensions: path.join(os.homedir(), ide.data, 'extensions') };
  }
  const command = resolveCommand(ide.command, env);
  return command ? { ...ide, exe: command, cli: null, extensions: path.join(os.homedir(), ide.data, 'extensions') } : null;
}

// A minimal ZIP writer (deflate), enough for a VSIX.
const crcTable = Array.from({ length: 256 }, (_, n) => { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1; return c >>> 0; });
const crc32 = buffer => { let c = 0xffffffff; for (const byte of buffer) c = crcTable[(c ^ byte) & 0xff] ^ (c >>> 8); return (c ^ 0xffffffff) >>> 0; };
export function zip(entries) {
  const files = [], central = [];
  let offset = 0;
  for (const [name, content] of entries) {
    const data = Buffer.from(content), packed = deflateRawSync(data), title = Buffer.from(name), crc = crc32(data);
    const local = Buffer.alloc(30); local.writeUInt32LE(0x04034b50, 0); local.writeUInt16LE(20, 4); local.writeUInt16LE(0x0800, 6); local.writeUInt16LE(8, 8);
    local.writeUInt32LE(crc, 14); local.writeUInt32LE(packed.length, 18); local.writeUInt32LE(data.length, 22); local.writeUInt16LE(title.length, 26);
    const entry = Buffer.alloc(46); entry.writeUInt32LE(0x02014b50, 0); entry.writeUInt16LE(20, 4); entry.writeUInt16LE(20, 6); entry.writeUInt16LE(0x0800, 8); entry.writeUInt16LE(8, 10);
    entry.writeUInt32LE(crc, 16); entry.writeUInt32LE(packed.length, 20); entry.writeUInt32LE(data.length, 24); entry.writeUInt16LE(title.length, 28); entry.writeUInt32LE(offset, 42);
    files.push(local, title, packed); central.push(entry, title);
    offset += local.length + title.length + packed.length;
  }
  const directory = Buffer.concat(central), end = Buffer.alloc(22);
  end.writeUInt32LE(0x06054b50, 0); end.writeUInt16LE(entries.length, 8); end.writeUInt16LE(entries.length, 10); end.writeUInt32LE(directory.length, 12); end.writeUInt32LE(offset, 16);
  return Buffer.concat([...files, directory, end]);
}

export async function buildVsix(target) {
  const manifest = JSON.parse(await readFile(path.join(EXTENSION, 'package.json'), 'utf8'));
  const vsixManifest = `<?xml version="1.0" encoding="utf-8"?>
<PackageManifest Version="2.0.0" xmlns="http://schemas.microsoft.com/developer/vsx-schema/2011" xmlns:d="http://schemas.microsoft.com/developer/vsx-schema-design/2011">
  <Metadata>
    <Identity Language="en-US" Id="${manifest.name}" Version="${manifest.version}" Publisher="${manifest.publisher}" />
    <DisplayName>${manifest.displayName}</DisplayName>
    <Description xml:space="preserve">${manifest.description}</Description>
    <Categories>Other</Categories>
    <Properties><Property Id="Microsoft.VisualStudio.Code.Engine" Value="${manifest.engines.vscode}" /></Properties>
  </Metadata>
  <Installation><InstallationTarget Id="Microsoft.VisualStudio.Code"/></Installation>
  <Dependencies/>
  <Assets><Asset Type="Microsoft.VisualStudio.Code.Manifest" Path="extension/package.json" Addressable="true" /></Assets>
</PackageManifest>
`;
  const types = '<?xml version="1.0" encoding="utf-8"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension=".json" ContentType="application/json"/><Default Extension=".js" ContentType="application/javascript"/><Default Extension=".vsixmanifest" ContentType="text/xml"/></Types>';
  const entries = [['[Content_Types].xml', types], ['extension.vsixmanifest', vsixManifest]];
  for (const name of await readdir(EXTENSION)) entries.push([`extension/${name}`, await readFile(path.join(EXTENSION, name))]);
  await mkdir(path.dirname(target), { recursive: true });
  await writeFile(target, zip(entries));
  return { file: target, version: manifest.version };
}

// Installs the helper into the IDE once per version.
export async function ensureHelper(install, stateDir) {
  const { version } = JSON.parse(await readFile(path.join(EXTENSION, 'package.json'), 'utf8'));
  const installed = (await readdir(install.extensions).catch(() => [])).some(name => name.toLowerCase().startsWith(`${EXTENSION_ID}-${version}`));
  if (installed) return { installed: true, changed: false };
  if (!install.cli) throw new Error(`Install the Mr. Mak IDE helper in ${install.label} from ${stateDir}: its command line was not found.`);
  const { file } = await buildVsix(path.join(stateDir, 'ide', `mrmak-ide-${version}.vsix`));
  await promisify(execFile)(install.exe, [install.cli, '--install-extension', file, '--force'], { env: { ...guiEnvironment(), ELECTRON_RUN_AS_NODE: '1' }, windowsHide: true, timeout: 120000 });
  return { installed: true, changed: true };
}

// Named after the chat, so the IDE's recent list and title stay readable.
export const workspacePath = (stateDir, session) => path.join(stateDir, 'ide', `${(session.name.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '') || 'chat').slice(0, 40)}-${session.id.slice(0, 8)}.code-workspace`);

// A workspace per chat: the project folder plus the handoff folder, set to show
// only the agent chat. Mr. Mak's own rules travel in the brief, not in files
// added to the project.
export async function writeWorkspace({ stateDir, repo, session, brief, terminal = null }) {
  const folder = path.join(stateDir, 'ide');
  await mkdir(folder, { recursive: true });
  const briefFile = path.join(folder, `${session.id}.brief.md`);
  if (brief) await writeFile(briefFile, brief, 'utf8');
  const handoffs = path.join(repo, 'inbox', 'handoffs');
  await mkdir(handoffs, { recursive: true });
  const workspace = {
    folders: [{ path: session.cwd }, ...(path.resolve(session.cwd) === path.resolve(repo) ? [] : [{ path: handoffs, name: 'Mr. Mak handoffs' }])],
    settings: {
      'mrmak.chatOnly': true, 'mrmak.chatName': session.name, 'mrmak.briefFile': brief ? briefFile : '', 'mrmak.terminal': terminal,
      'window.title': `${session.name} · Mr. Mak`,
      'workbench.startupEditor': 'none', 'workbench.activityBar.location': 'hidden', 'workbench.statusBar.visible': false,
      'workbench.layoutControl.enabled': false, 'workbench.editor.showTabs': 'none', 'breadcrumbs.enabled': false,
      'workbench.tips.enabled': false, 'workbench.welcomePage.walkthroughs.openOnInstall': false, 'chat.commandCenter.enabled': false,
    },
  };
  const file = workspacePath(stateDir, session);
  await writeFile(file, `${JSON.stringify(workspace, null, 2)}\n`, 'utf8');
  return file;
}

// The brief an IDE chat starts from: the workflow rules themselves (the project
// folder may not contain AGENTS.md) and, when there is one, the previous chat.
export async function ideBrief({ repo, digest, previous }) {
  const rules = await readFile(path.join(repo, 'processes', 'mandatory-workflow.md'), 'utf8').catch(() => '');
  return [
    'Mr. Mak start brief. Follow these rules for all work in this chat.',
    '',
    digest ? `First read only the digest of the previous chat "${previous.name}": ${digest}\nReply in my language with at most 6 short lines: what that chat did, where it stopped and the next step. Do not explore or read other files now. Then wait for my task.` : 'Do not explore or read other files now. Reply "Ready" and wait for my task.',
    '',
    'Use your browser tool for Google Flow, Hunyuan 3D and ElevenLabs. If a site needs a sign-in, a captcha or credits, reply with one line starting with BLOCKED: and stop.',
    '',
    rules,
  ].join('\n');
}

// The IDE as a GUI: Electron runs as plain Node whenever ELECTRON_RUN_AS_NODE is
// set at all, even empty, so it and other IDE CLI variables are removed.
export const guiEnvironment = (env = process.env) => Object.fromEntries(Object.entries(env).filter(([name]) => !/^(ELECTRON_RUN_AS_NODE|VSCODE_(DEV|CWD|IPC_HOOK.*|PID|NLS_CONFIG|HANDLES_.*|ESM_ENTRYPOINT|CODE_CACHE_PATH|CRASH_REPORTER.*))$/i.test(name)));

export function openIde(install, workspaceFile) {
  const child = spawn(install.exe, [workspaceFile], { detached: true, stdio: 'ignore', windowsHide: false, env: guiEnvironment() });
  child.on('error', () => {});
  child.unref();
}

// The tab's process: a small script that opens the IDE and reopens it on Enter.
export function ideTerminalCommand({ install, workspaceFile, name, open }) {
  return { file: process.execPath, args: [path.join(here, 'ide-chat.mjs'), '--label', install.label, '--name', name, '--exe', install.exe, '--workspace', workspaceFile, ...(open ? ['--open'] : [])] };
}

// Claude in Chrome works only while the user's Chrome runs. Start it, with the
// user's own profile, when a Claude Code chat starts and Chrome is closed.
export function chromeExecutable(env = process.env) {
  if (process.platform !== 'win32') return null;
  return [path.join(env.ProgramFiles || 'C:\\Program Files', 'Google', 'Chrome', 'Application', 'chrome.exe'), path.join(env['ProgramFiles(x86)'] || 'C:\\Program Files (x86)', 'Google', 'Chrome', 'Application', 'chrome.exe'), path.join(env.LOCALAPPDATA || '', 'Google', 'Chrome', 'Application', 'chrome.exe')].find(file => existsSync(file)) || null;
}
export async function ensureChrome(env = process.env) {
  const chrome = chromeExecutable(env);
  if (!chrome) return { started: false, reason: 'Chrome is not installed' };
  const { stdout = '' } = await promisify(execFile)('tasklist', ['/FI', 'IMAGENAME eq chrome.exe', '/NH'], { windowsHide: true }).catch(() => ({}));
  if (/chrome\.exe/i.test(stdout)) return { started: false, running: true };
  const child = spawn(chrome, [], { detached: true, stdio: 'ignore', env: guiEnvironment(env) });
  child.on('error', () => {});
  child.unref();
  return { started: true };
}
