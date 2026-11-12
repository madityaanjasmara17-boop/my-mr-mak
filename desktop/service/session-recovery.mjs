import { readdir, readFile, rename, stat, unlink } from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { readJson, readJsonState, saveJson } from './util.mjs';
import { readAntigravityConversation } from './antigravity.mjs';
import { opencodeStatePath } from './opencode.mjs';

// Every file the service keeps for one chat. Deleting a chat removes all of
// them; a saved screen without a History entry is a chat whose entry was lost.
const uuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
export const screenPath = (stateDir, id) => path.join(stateDir, `screen-${id}.json`);
export const deletedPath = stateDir => path.join(stateDir, 'deleted-chats.json');

export async function chatFiles(stateDir, id) {
  const files = [screenPath(stateDir, id), opencodeStatePath(stateDir, id), path.join(stateDir, 'antigravity', `${id}.log`)];
  // IDE briefs and workspaces: <id>.brief.md(.used), <id>.started, <name>-<id8>.code-workspace.
  const ide = path.join(stateDir, 'ide');
  for (const name of await readdir(ide).catch(() => [])) {
    if (name.startsWith(`${id}.`) || name.endsWith(`-${id.slice(0, 8)}.code-workspace`)) files.push(path.join(ide, name));
  }
  return files;
}

// Removes one chat's files and records its id, so a file Windows kept locked
// can never bring the deleted chat back as a recovered one.
export async function forgetChats(stateDir, ids) {
  if (!ids.length) return;
  const deleted = new Set(await readJson(deletedPath(stateDir), []));
  for (const id of ids) deleted.add(id);
  await saveJson(deletedPath(stateDir), [...deleted]);
  const links = await readJson(path.join(stateDir, 'switch-links.json'), null);
  if (links && typeof links === 'object' && ids.some(id => id in links)) {
    for (const id of ids) delete links[id];
    await saveJson(path.join(stateDir, 'switch-links.json'), links);
  }
  for (const id of ids) for (const file of await chatFiles(stateDir, id)) await unlink(file).catch(() => {});
}

// Reads sessions.json, falling back to its backup. A damaged file is kept
// beside it for inspection and is never silently treated as an empty History.
export async function loadSessionList(stateDir) {
  const file = path.join(stateDir, 'sessions.json');
  const main = await readJsonState(file);
  if (main.state === 'ok' && Array.isArray(main.value)) return { list: main.value, source: 'main' };
  const backup = await readJsonState(`${file}.bak`);
  if (main.state !== 'missing') {
    await rename(file, path.join(stateDir, `sessions.damaged-${new Date().toISOString().replace(/[:.]/g, '-')}.json`)).catch(() => {});
  }
  if (backup.state === 'ok' && Array.isArray(backup.value)) return { list: backup.value, source: 'backup' };
  return { list: [], source: main.state === 'missing' ? 'new' : 'damaged' };
}

const plain = text => String(text || '')
  .replace(/\x1b\][^\x07\x1b]*(?:\x07|\x1b\\)/g, '')
  .replace(/\x1b\[[0-9;?]*[ -/]*[@-~]/g, '')
  .replace(/\x1b[()][0-9A-Za-z]/g, '')
  .replace(/[\x00-\x08\x0b-\x1f\x7f]/g, '');

// A Claude Code conversation records its working folder and the title Claude
// gave it (the latest one wins).
async function claudeConversation(nativeId) {
  const root = path.join(process.env.CLAUDE_CONFIG_DIR || path.join(os.homedir(), '.claude'), 'projects');
  const parse = value => { try { return JSON.parse(value); } catch { return null; } };
  for (const folder of await readdir(root).catch(() => [])) {
    const file = path.join(root, folder, `${nativeId}.jsonl`);
    if (!(await stat(file).catch(() => null))) continue;
    const text = await readFile(file, 'utf8').catch(() => '');
    const cwd = /"cwd":("(?:[^"\\]|\\.)*")/.exec(text)?.[1];
    const title = [...text.matchAll(/"(?:customTitle|aiTitle)":("(?:[^"\\]|\\.)*")/g)].at(-1)?.[1];
    return { cwd: cwd ? parse(cwd) : null, title: title ? parse(title) : null };
  }
  return {};
}

const englishOnly = value => /^[\x20-\x7e·–—]+$/.test(value) ? value : null;

// What a saved screen says about its chat: the title the service printed for an
// IDE chat, the agent's banner, and the resume command a CLI printed on exit.
export function describeScreen(screen) {
  const text = plain(screen);
  const lines = text.split(/\r?\n/).map(line => line.trim()).filter(Boolean);
  const meta = {};
  const ide = lines.findIndex(line => /^This chat runs in /.test(line));
  if (ide > 0) {
    meta.name = englishOnly(lines[ide - 1].replace(/\s{2,}/g, ' · ').slice(0, 100));
    meta.agent = /Claude Code in Antigravity IDE|Claude app/.test(lines[ide]) ? 'claude' : /Antigravity IDE/.test(lines[ide]) ? 'antigravity-ide' : /VS Code/.test(lines[ide]) ? 'vscode' : undefined;
  }
  let match;
  if ((match = /claude[^\n]*?--resume\s+([0-9a-f-]{36})/i.exec(text))) { meta.agent ??= 'claude'; meta.nativeId = match[1]; }
  else if ((match = /agy[^\n]*?--conversation=([0-9a-f-]{36})/i.exec(text))) { meta.agent = 'antigravity'; meta.nativeId = match[1]; }
  else if ((match = /codex resume ([0-9a-f-]{36})/i.exec(text))) { meta.agent = 'codex'; meta.nativeId = match[1]; }
  if (!meta.agent) {
    if (/Antigravity CLI \d/.test(text)) meta.agent = 'antigravity';
    else if (/Command Code v\d|\btaste on\b|taste-\d/.test(text)) meta.agent = 'commandcode';
    else if (/Claude Code\s*v?\d|Claude Code's fullscreen|with (?:low|medium|high|xhigh|max) effort\s+Claude (?:Pro|Max|Team|Enterprise)|bypass permissions on \(shift\+tab to cycle\)/.test(text)) meta.agent = 'claude';
    else if (/OpenAI Codex|codex resume/i.test(text)) meta.agent = 'codex';
  }
  if (meta.agent === 'claude' && meta.nativeId && !uuid.test(meta.nativeId)) delete meta.nativeId;
  return meta;
}

// History entries for saved screens that have none, unless that chat was
// deleted. `previous` holds older entries (an old backup) to restore names,
// groups and folders from. Recovered chats are closed and resume on demand.
export async function recoverChats({ stateDir, repo, known, previous = [] }) {
  const deleted = new Set(await readJson(deletedPath(stateDir), []));
  const older = new Map(previous.filter(item => uuid.test(item?.id || '')).map(item => [item.id, item]));
  const recovered = [];
  for (const name of await readdir(stateDir).catch(() => [])) {
    const id = /^screen-(.{36})\.json$/.exec(name)?.[1];
    if (!id || !uuid.test(id) || known.has(id) || deleted.has(id)) continue;
    const file = screenPath(stateDir, id);
    const [info, saved] = await Promise.all([stat(file).catch(() => null), readJson(file, null)]);
    const screen = typeof saved?.data === 'string' ? saved.data : '';
    if (!info || !plain(screen).trim()) continue;
    const at = info.mtime.toISOString();
    const old = older.get(id);
    if (old) {
      const agent = ['claude-ide', 'claude-desktop'].includes(old.agent) ? 'claude' : old.agent;
      recovered.push({ ...old, agent, open: false, status: 'stopped', updatedAt: old.updatedAt || at });
      continue;
    }
    const meta = describeScreen(screen);
    const opencode = await readJson(opencodeStatePath(stateDir, id), null);
    if (opencode?.nativeId) { meta.agent = 'opencode'; meta.nativeId = opencode.nativeId; }
    const antigravity = await readAntigravityConversation(stateDir, id);
    if (antigravity) { meta.agent = 'antigravity'; meta.nativeId = antigravity; }
    if (!meta.agent) meta.agent = 'shell';
    const claude = meta.agent === 'claude' && meta.nativeId ? await claudeConversation(meta.nativeId) : {};
    const cwd = typeof claude.cwd === 'string' && path.isAbsolute(claude.cwd) ? claude.cwd : repo;
    meta.name ||= typeof claude.title === 'string' ? englishOnly(claude.title.trim().slice(0, 100)) : null;
    const day = at.slice(0, 16).replace('T', ' ');
    recovered.push({
      id, agent: meta.agent, name: meta.name || `Recovered chat ${day}`, cwd, nativeId: meta.nativeId || null,
      hasConversation: !!meta.nativeId, open: false, pinned: false, group: null, status: 'stopped',
      createdAt: at, updatedAt: at, lastOutputAt: at, cols: 90, rows: 32,
    });
  }
  return recovered.sort((a, b) => String(a.createdAt).localeCompare(String(b.createdAt)));
}
