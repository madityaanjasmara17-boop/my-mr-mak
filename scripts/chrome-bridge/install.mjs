// Registers the native host with Chrome and the browser tools with every AI.
// Safe to repeat: it writes only what is missing or out of date, and never opens
// Chrome. Removes chrome-devtools-mcp, which starts a separate automated Chrome.
import { execFile, execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, writeFileSync, copyFileSync, renameSync } from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { promisify } from 'node:util';
import { EXTENSION_ID, HOST_NAME, MCP_NAME, stateDir } from './protocol.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const run = promisify(execFile);
export const extensionDir = path.join(here, 'extension');
const hostScript = path.join(here, 'host.mjs');
const mcpScript = path.join(here, 'mcp.mjs');

// Chrome keeps the host's node running, so it must not be the app's own node:
// a running node.exe could not be replaced when Mr. Mak updates.
export function stableNode({ execPath = process.execPath, repo = path.resolve(here, '..', '..') } = {}) {
  const insideApp = file => /[\\/]runtime[\\/]node(\.exe)?$/i.test(file) || file.toLowerCase().startsWith(path.join(repo, 'app-update').toLowerCase());
  if (!insideApp(execPath)) return execPath;
  try {
    const found = execFileSync(process.platform === 'win32' ? 'where' : 'which', ['node'], { encoding: 'utf8', windowsHide: true }).split(/\r?\n/).map(line => line.trim()).filter(Boolean);
    const real = found.find(file => (process.platform !== 'win32' || /\.exe$/i.test(file)) && !insideApp(file));
    if (real) return real;
  } catch { /* No node on PATH: the app's node still works. */ }
  return execPath;
}

function readJson(file, fallback = {}) {
  try { return JSON.parse(readFileSync(file, 'utf8').replace(/^﻿/, '')); } catch (error) {
    if (error.code === 'ENOENT') return fallback;
    throw new Error(`${file} is not valid JSON, so it was left alone.`);
  }
}

function writeJsonIfChanged(file, value, original) {
  const text = `${JSON.stringify(value, null, 2)}\n`;
  if (JSON.stringify(value) === JSON.stringify(original)) return false;
  mkdirSync(path.dirname(file), { recursive: true });
  if (existsSync(file) && !existsSync(`${file}.before-mrmak-chrome`)) copyFileSync(file, `${file}.before-mrmak-chrome`);
  const temp = `${file}.mrmak-tmp`;
  writeFileSync(temp, text);
  renameSync(temp, file);
  return true;
}

export async function installHost({ node = stableNode(), env = process.env, home = os.homedir() } = {}) {
  const dir = stateDir(env);
  mkdirSync(dir, { recursive: true });
  const windows = process.platform === 'win32';
  const launcher = path.join(dir, windows ? 'host.cmd' : 'host.sh');
  writeFileSync(launcher, windows ? `@echo off\r\n"${node}" "${hostScript}"\r\n` : `#!/bin/sh\nexec "${node}" "${hostScript}"\n`, { mode: 0o755 });
  const manifest = { name: HOST_NAME, description: 'Mr. Mak Chrome Bridge', path: launcher, type: 'stdio', allowed_origins: [`chrome-extension://${EXTENSION_ID}/`] };
  if (windows) {
    const file = path.join(dir, `${HOST_NAME}.json`);
    writeFileSync(file, `${JSON.stringify(manifest, null, 2)}\n`);
    await run('reg', ['add', `HKCU\\Software\\Google\\Chrome\\NativeMessagingHosts\\${HOST_NAME}`, '/ve', '/t', 'REG_SZ', '/d', file, '/f'], { windowsHide: true });
    return { manifest: file, launcher };
  }
  const folder = process.platform === 'darwin' ? path.join(home, 'Library', 'Application Support', 'Google', 'Chrome', 'NativeMessagingHosts') : path.join(home, '.config', 'google-chrome', 'NativeMessagingHosts');
  mkdirSync(folder, { recursive: true });
  const file = path.join(folder, `${HOST_NAME}.json`);
  writeFileSync(file, `${JSON.stringify(manifest, null, 2)}\n`);
  return { manifest: file, launcher };
}

// Each AI keeps its MCP list in its own place and format.
function upsertJson(file, key, entry, remove = []) {
  const original = readJson(file);
  const value = JSON.parse(JSON.stringify(original));
  value[key] ||= {};
  for (const name of remove) delete value[key][name];
  value[key][MCP_NAME] = entry;
  return writeJsonIfChanged(file, value, original);
}

export function codexToml(text, node) {
  const quote = value => `'${value}'`;
  const block = `[mcp_servers.${MCP_NAME}]\ncommand = ${quote(node)}\nargs = [${quote(mcpScript)}]\n`;
  const pattern = new RegExp(`\\[mcp_servers\\.${MCP_NAME}\\]\\r?\\n(?:(?!\\[)[^\\r\\n]*\\r?\\n?)*`);
  if (pattern.test(text)) return text.replace(pattern, block);
  return `${text.replace(/\s*$/, '')}\n\n${block}`;
}

export function installAgents({ node = stableNode(), home = os.homedir(), env = process.env } = {}) {
  const done = [];
  const skipped = [];
  const attempt = (name, present, write) => {
    if (!present) { skipped.push(name); return; }
    try { write(); done.push(name); } catch (error) { skipped.push(`${name} (${error.message})`); }
  };
  const plain = { command: node, args: [mcpScript] };

  // Claude Code is not listed: it has Claude in Chrome and can run scripts/chrome.mjs,
  // and its own tool settings stay the user's to change.
  attempt('Antigravity (CLI and IDE)', existsSync(path.join(home, '.gemini')), () => {
    upsertJson(path.join(home, '.gemini', 'config', 'mcp_config.json'), 'mcpServers', plain, ['chrome-devtools']);
    // Antigravity's own plugin also starts a separate automated Chrome.
    const settings = path.join(home, '.gemini', 'config', 'config.json');
    const original = readJson(settings);
    if (original.plugins?.['chrome-devtools-plugin']?.enabled) {
      const value = JSON.parse(JSON.stringify(original));
      value.plugins['chrome-devtools-plugin'].enabled = false;
      writeJsonIfChanged(settings, value, original);
    }
  });
  attempt('Command Code', existsSync(path.join(home, '.commandcode')), () => {
    upsertJson(path.join(home, '.commandcode', 'mcp.json'), 'mcpServers', { transport: 'stdio', enabled: true, ...plain }, ['chrome-devtools']);
  });
  attempt('Codex', existsSync(path.join(home, '.codex')), () => {
    const file = path.join(home, '.codex', 'config.toml');
    const text = existsSync(file) ? readFileSync(file, 'utf8') : '';
    const next = codexToml(text, node);
    if (next !== text) {
      if (text && !existsSync(`${file}.before-mrmak-chrome`)) copyFileSync(file, `${file}.before-mrmak-chrome`);
      writeFileSync(file, next);
    }
  });
  attempt('Kimi', existsSync(path.join(home, '.kimi')), () => {
    upsertJson(path.join(home, '.kimi', 'mcp.json'), 'mcpServers', plain);
  });
  const opencode = path.join(env.XDG_CONFIG_HOME || path.join(home, '.config'), 'opencode');
  attempt('OpenCode', existsSync(opencode), () => {
    upsertJson(path.join(opencode, 'opencode.json'), 'mcp', { type: 'local', command: [node, mcpScript], enabled: true });
  });
  const vscode = process.platform === 'win32' ? path.join(env.APPDATA || path.join(home, 'AppData', 'Roaming'), 'Code', 'User') : process.platform === 'darwin' ? path.join(home, 'Library', 'Application Support', 'Code', 'User') : path.join(home, '.config', 'Code', 'User');
  attempt('VS Code', existsSync(vscode), () => {
    upsertJson(path.join(vscode, 'mcp.json'), 'servers', { type: 'stdio', ...plain });
  });
  return { done, skipped };
}

export async function install(options = {}) {
  const host = await installHost(options);
  return { host, agents: installAgents(options) };
}
