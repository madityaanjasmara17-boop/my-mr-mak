import { watch } from 'node:fs';
import { mkdir, readdir, readFile, rename, stat, unlink, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { readJson, saveJson } from './util.mjs';
import { writeDigest } from './chat-digest.mjs';

// `/switch <agent> "<title>" <task>`: an agent (or the user) hands a task to
// another agent. Mr. Mak opens a new chat for that agent, named after the
// title, and gives it the task as its first brief. Agents reach this through
// `scripts/switch.mjs`, which drops a request file into `<state>/switch/`:
// that gives them this one action without the service token.

// Names accepted after /switch. `claude` is Mr. Mak's own Claude Code chat;
// `antigravity` and `gemini` are the Antigravity IDE chat. Every agent works in
// the user's own AdFree Browser through the mrmak-adfree tools (processes/adfree-live.md).
export const SWITCH_AGENTS = {
  claude: 'claude', 'claude-code': 'claude',
  antigravity: 'antigravity-ide', gemini: 'antigravity-ide', 'antigravity-ide': 'antigravity-ide', 'antigravity-cli': 'antigravity',
  codex: 'codex', vscode: 'vscode', opencode: 'opencode', kimi: 'kimi',
  'command-code': 'commandcode', commandcode: 'commandcode', cmdc: 'commandcode',
};
const LABELS = { claude: 'Claude Code', 'antigravity-ide': 'Antigravity IDE (Gemini)', antigravity: 'Antigravity CLI', codex: 'Codex', vscode: 'VS Code', opencode: 'OpenCode', kimi: 'Kimi', commandcode: 'Command Code' };
export const SWITCH_SYNTAX = '/switch <agent> "<title>" <task summary>';
const WORKERS = new Set(['antigravity-ide', 'antigravity', 'vscode', 'opencode', 'kimi', 'codex', 'commandcode']);
const LIMIT = { count: 8, minutes: 10 };

// `/switch antigravity "girl concept" make ...`. The title may use straight,
// single or curly quotes; the task is everything after it, line breaks included.
export function parseSwitch(text) {
  const match = /^\s*\/switch\s+([\w-]+)\s+(?:"([^"\n]+)"|'([^'\n]+)'|“([^”\n]+)”)\s*([\s\S]*)$/i.exec(String(text || ''));
  if (!match) throw new Error(`Write it as ${SWITCH_SYNTAX}, for example /switch antigravity "girl concept" make a front T-pose image of ...`);
  return { agent: match[1].toLowerCase(), title: (match[2] || match[3] || match[4]).trim(), task: match[5].trim() };
}

export function switchAgent(name) {
  const key = String(name || '').toLowerCase();
  if (!(key in SWITCH_AGENTS)) throw new Error(`Unknown agent "${name}". Use one of: ${Object.keys(SWITCH_AGENTS).join(', ')}.`);
  return SWITCH_AGENTS[key];
}

const slug = text => (String(text).toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '') || 'task').slice(0, 40);

// The first brief of the new chat: the task, the agent's role and how to hand
// the work back. `script` is the command line agents run to switch.
export function switchBrief({ repo, title, task, agent, from, chatId, digest }) {
  const script = `node "${path.join(repo, 'scripts', 'switch.mjs')}"`;
  const processes = name => path.join(repo, 'processes', name);
  const worker = WORKERS.has(agent);
  const report = path.join(repo, 'inbox', 'handoffs', `report-${slug(title)}-${chatId.slice(0, 8)}.md`);
  const back = `${script} claude "${title.replace(/"/g, "'")} · report" --from ${chatId} --file "${report}"`;
  return [
    `# Mr. Mak /switch: ${title}`, '',
    `- From: ${from ? `${from.name} (${LABELS[from.agent] || from.agent})` : 'the user'} → ${LABELS[agent] || agent}`,
    `- This chat's Mr. Mak id (use it with --from): ${chatId}`,
    digest ? `- The conversation that planned this work: read \`${digest}\` first.` : null,
    '', '## Task', '', task || '(No task text was given. Ask the chat that switched to you, or the user.)', '',
    '## Your role', '',
    ...(worker ? [
      'You are the worker. Do every step of the task yourself, in batches: submit all images (or models) of a step, wait until all of them finish, then move all of them to the next step together.',
      'Never tell the user the whole project is done: only Claude reviews and finishes the work.',
      `When every step is done, write a short report to \`${report}\` (what was made with file paths, prompts used, what failed, what Claude should check) and tell the user in one line where it is.`,
      'Do not switch to another agent by yourself. Only when the user tells you to hand it back to Claude, run:',
      '', `    ${back}`, '',
      'If you are blocked by something only the user can fix (a sign-in, a captcha, a quota, a missing app), write one line starting with BLOCKED: that says what the user must do, put it in the report too, and stop.',
    ] : [
      'You are Claude: planner, reviewer and finisher. Check the work against the GDD and the files themselves, not only the report.',
      'Not good enough: fix or regenerate it yourself. Switch work to another agent only when the user tells you to.',
      'Good: continue with the remaining steps yourself (prompts, Flow images, Blender, animation, Roblox, final checks). Only you report the final result to the user and end the work.',
    ]),
    '', '## Rules', '',
    `Follow \`${processes('mandatory-workflow.md')}\`, \`${processes('agent-roles.md')}\` and, for assets, \`${processes('asset-pipeline.md')}\`. Read the parts you need, not the whole repository.`,
  ].filter(line => line !== null).join('\n');
}

export class SwitchRequests {
  constructor({ repo, stateDir, sessions, transcripts, open, settings }) {
    Object.assign(this, { repo, sessions, transcripts, open, settings });
    this.folder = path.join(stateDir, 'switch');
    this.linksFile = path.join(stateDir, 'switch-links.json');
    this.recent = [];
    this.chain = Promise.resolve();
  }

  async start() {
    await mkdir(this.folder, { recursive: true });
    try { this.watcher = watch(this.folder, () => this.scan()); this.watcher.on('error', () => {}); } catch { /* The poll below still reads requests. */ }
    this.timer = setInterval(() => this.scan(), 2000); this.timer.unref();
    this.scan();
    return this;
  }
  close() { this.watcher?.close(); clearInterval(this.timer); }

  // Scans run one after another, so a request is handled once.
  scan() { this.chain = this.chain.then(() => this.scanOnce()).catch(() => {}); return this.chain; }
  async scanOnce() {
    const names = await readdir(this.folder).catch(() => []);
    for (const name of names.filter(item => item.endsWith('.request.json'))) {
      const file = path.join(this.folder, name), result = file.replace(/\.request\.json$/, '.result.json');
      let value;
      try {
        const request = JSON.parse(await readFile(file, 'utf8'));
        await unlink(file);
        value = { ok: true, ...await this.run(request) };
      } catch (error) { value = { ok: false, error: error.message }; await unlink(file).catch(() => {}); }
      await writeFile(`${result}.tmp`, JSON.stringify(value, null, 2), 'utf8').then(() => rename(`${result}.tmp`, result)).catch(() => {});
    }
    // Results nobody collected are removed after an hour.
    for (const name of names.filter(item => item.endsWith('.result.json'))) {
      const file = path.join(this.folder, name);
      if (Date.now() - ((await stat(file).catch(() => null))?.mtimeMs ?? Date.now()) > 3600000) await unlink(file).catch(() => {});
    }
  }

  // A request: { text } with the whole /switch line, or { agent, title, task };
  // `from` is the Mr. Mak id of the chat that switched, `cwd` its folder.
  async run({ text, agent, title, task, from: fromId, cwd } = {}) {
    const parsed = text ? parseSwitch(text) : { agent, title: String(title || '').trim(), task: String(task || '').trim() };
    // Chat names are plain Latin text: accents are dropped, other scripts become spaces.
    parsed.title = parsed.title.normalize('NFKD').replace(/[̀-ͯ]/g, '').replace(/[^\x20-\x7e·]/g, ' ').replace(/\s+/g, ' ').trim();
    if (!parsed.title) throw new Error(`Give the new chat a title: ${SWITCH_SYNTAX}`);
    if (parsed.title.length > 90 || parsed.task.length > 60000) throw new Error('The title must be at most 90 characters and the task at most 60,000.');
    const target = switchAgent(parsed.agent);
    // A runaway hand-back loop must not open chats without end.
    const now = Date.now();
    this.recent = this.recent.filter(at => now - at < LIMIT.minutes * 60000);
    if (this.recent.length >= LIMIT.count) throw new Error(`Mr. Mak opened ${LIMIT.count} switched chats in the last ${LIMIT.minutes} minutes. Wait, or ask the user.`);
    const from = fromId ? this.sessions.list().find(item => item.id === fromId) || null : null;
    if (fromId && !from) throw new Error(`No Mr. Mak chat has the id ${fromId}.`);
    const links = await readJson(this.linksFile, {});
    const origin = from ? this.sessions.list().find(item => item.id === (links[from.id]?.origin || from.id)) || from : null;
    // Claude and Codex continue from the conversation of the chat that planned
    // the work: the sender, or the chat that switched to the sender.
    let digest = null;
    const planner = ['claude', 'codex'].includes(target) ? [from, origin].find(item => item && ['claude', 'codex'].includes(item.agent) && item.nativeId && item.hasConversation) : null;
    if (planner) digest = await writeDigest({ repo: this.repo, session: this.sessions.get(planner.id), transcripts: this.transcripts, card: null }).catch(() => null);
    const folder = from?.cwd || (cwd && (await stat(cwd).catch(() => null))?.isDirectory() ? cwd : this.repo);
    const chat = await this.open({ agent: target, cwd: folder, group: from?.group || undefined, name: parsed.title, brief: chatId => switchBrief({ repo: this.repo, ...parsed, agent: target, from, chatId, digest }) });
    this.recent.push(now);
    links[chat.id] = { from: from?.id || null, origin: origin?.id || from?.id || null, at: new Date().toISOString() };
    await saveJson(this.linksFile, links);
    this.sessions.emit('notice', { id: `switch-${chat.id}`, sessionId: chat.id, name: chat.name, kind: 'switch', text: `${from?.name || 'You'} switched to ${LABELS[target] || target}: ${chat.name}`, at: new Date().toISOString() });
    return { sessionId: chat.id, name: chat.name, agent: target, from: from?.id || null };
  }
}

// The one-line first message of a terminal chat (it is a CLI argument), pointing
// to the brief written next to the chat digests. It avoids the word /switch,
// which Claude Code would offer to run as the slash command.
export async function briefFile(repo, title, text) {
  const folder = path.join(repo, 'inbox', 'handoffs');
  await mkdir(folder, { recursive: true });
  const file = path.join(folder, `${new Date().toISOString().slice(0, 10)}-switch-${slug(title)}-${Date.now().toString(36)}.md`);
  await writeFile(file, `${text}\n`, 'utf8');
  return { file, prompt: `Task handed over by Mr. Mak, '${title.replace(/["']/g, '')}': read only \`${file}\` and do the task in it now, following its rules.` };
}
