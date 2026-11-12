// Registers the AdFree Browser tools (mrmak-adfree) with every AI that is
// installed. Safe to repeat: it writes only what is missing or out of date, and
// never opens the browser. It also removes what started or reached a Chrome:
// the old mrmak-chrome bridge and chrome-devtools-mcp.
import { execFileSync } from 'node:child_process';
import { copyFileSync, existsSync, mkdirSync, readFileSync, renameSync, writeFileSync } from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { MCP_NAME } from './client.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const mcpScript = path.join(here, 'mcp.mjs');
const REMOVED = ['mrmak-chrome', 'chrome-devtools'];

// The MCP server must not run on the app's own node: a running node.exe could
// not be replaced when Mr. Mak updates.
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
  if (existsSync(file) && !existsSync(`${file}.before-mrmak-adfree`)) copyFileSync(file, `${file}.before-mrmak-adfree`);
  const temp = `${file}.mrmak-tmp`;
  writeFileSync(temp, text);
  renameSync(temp, file);
  return true;
}

// Each AI keeps its MCP list in its own place and format.
function upsertJson(file, key, entry, remove = REMOVED) {
  const original = readJson(file);
  const value = JSON.parse(JSON.stringify(original));
  value[key] ||= {};
  for (const name of remove) delete value[key][name];
  value[key][MCP_NAME] = entry;
  return writeJsonIfChanged(file, value, original);
}

const tomlBlock = name => new RegExp(`\\[mcp_servers\\.${name}\\]\\r?\\n(?:(?!\\[)[^\\r\\n]*\\r?\\n?)*`);

export function codexToml(text, node) {
  const quote = value => `'${value}'`;
  const block = `[mcp_servers.${MCP_NAME}]\ncommand = ${quote(node)}\nargs = [${quote(mcpScript)}]\n`;
  let next = text;
  for (const name of REMOVED) next = next.replace(tomlBlock(name), '');
  if (tomlBlock(MCP_NAME).test(next)) return next.replace(tomlBlock(MCP_NAME), block);
  return `${next.replace(/\s*$/, '')}\n\n${block}`;
}

// Command Code starts stdio MCP servers with `shell: true` on Windows: command
// and args are joined with spaces and run through cmd.exe, so a path with a
// space ("D:\Data Dari C\...") is cut at the space and the server never starts.
// Quote such parts there; elsewhere they are passed as they are.
export function commandCodeEntry(command, args, platform = process.platform) {
  const quote = value => (platform === 'win32' && /\s/.test(value) && !/^".*"$/.test(value) ? `"${value}"` : value);
  return { transport: 'stdio', enabled: true, command: quote(command), args: args.map(quote) };
}

export function installAgents({ node = stableNode(), home = os.homedir(), env = process.env } = {}) {
  const done = [];
  const skipped = [];
  const attempt = (name, present, write) => {
    if (!present) { skipped.push(name); return; }
    try { write(); done.push(name); } catch (error) { skipped.push(`${name} (${error.message})`); }
  };
  const plain = { command: node, args: [mcpScript] };

  // Claude Code is not listed: the repository's .mcp.json gives it mrmak-adfree,
  // and its own user settings stay the user's to change.
  attempt('Antigravity (CLI and IDE)', existsSync(path.join(home, '.gemini')), () => {
    upsertJson(path.join(home, '.gemini', 'config', 'mcp_config.json'), 'mcpServers', plain);
    // Antigravity's own plugin starts a separate automated Chrome.
    const settings = path.join(home, '.gemini', 'config', 'config.json');
    const original = readJson(settings);
    if (original.plugins?.['chrome-devtools-plugin']?.enabled) {
      const value = JSON.parse(JSON.stringify(original));
      value.plugins['chrome-devtools-plugin'].enabled = false;
      writeJsonIfChanged(settings, value, original);
    }
  });
  attempt('Command Code', existsSync(path.join(home, '.commandcode')), () => {
    upsertJson(path.join(home, '.commandcode', 'mcp.json'), 'mcpServers', commandCodeEntry(node, [mcpScript]));
  });
  attempt('Codex', existsSync(path.join(home, '.codex')), () => {
    const file = path.join(home, '.codex', 'config.toml');
    const text = existsSync(file) ? readFileSync(file, 'utf8') : '';
    const next = codexToml(text, node);
    if (next !== text) {
      if (text && !existsSync(`${file}.before-mrmak-adfree`)) copyFileSync(file, `${file}.before-mrmak-adfree`);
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
  return { agents: installAgents(options) };
}
