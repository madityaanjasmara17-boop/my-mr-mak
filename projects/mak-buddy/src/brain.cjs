'use strict';
// The character's brain is an AI CLI the user picks. A chat message runs the CLI
// once in print mode, in an empty folder so it loads no project context, and the
// reply comes back as one line of JSON (see brain/reply-contract.md).
const { spawn } = require('node:child_process');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { ROOT, DATA_DIR } = require('./store.cjs');

const isWindows = process.platform === 'win32';
// The repository this project sits in, when it is inside Mr. Mak Workspace.
const REPO = fs.existsSync(path.join(ROOT, '..', '..', 'scripts', 'switch.mjs')) ? path.resolve(ROOT, '..', '..') : null;
const BRAIN_DIR = path.join(os.homedir(), '.mak-buddy', 'brain');
// Antigravity CLI waits for every MCP server in the user's global config before
// it answers (a closed Roblox Studio held a reply for minutes). Chat needs no
// tools, so chat runs see a private home whose MCP list is empty. Sign-in is not
// stored in the home folder, and the user's own config is never touched.
const QUIET_HOME = path.join(os.homedir(), '.mak-buddy', 'agy-home');
function quietHome() {
  const config = path.join(QUIET_HOME, '.gemini', 'config', 'mcp_config.json');
  if (!fs.existsSync(config)) { fs.mkdirSync(path.dirname(config), { recursive: true }); fs.writeFileSync(config, JSON.stringify({ mcpServers: {} })); }
  return { USERPROFILE: QUIET_HOME, HOME: QUIET_HOME };
}
const CONTRACT_FILE = path.join(ROOT, 'brain', 'reply-contract.md');

// chat: arguments for one non-interactive answer. task: arguments that open the
// CLI's own interactive session with a first message. switchId: Mr. Mak's name.
const AGENTS = [
  { id: 'antigravity', label: 'Antigravity', command: 'agy', switchId: 'antigravity-cli',
    chat: (prompt, model) => ({ args: ['-p', prompt, '--output-format', 'text', '--model', model || 'gemini-3.8-flash-low'], env: quietHome() }),
    task: prompt => ['-i', prompt] },
  { id: 'claude', label: 'Claude Code', command: 'claude', switchId: 'claude',
    chat: (prompt, model) => ({ args: ['-p', '--output-format', 'text', '--model', model || 'haiku', '--strict-mcp-config'], stdin: prompt }),
    task: prompt => [prompt] },
  { id: 'opencode', label: 'OpenCode', command: 'opencode', switchId: 'opencode',
    chat: (prompt, model) => ({ args: ['run', ...(model ? ['--model', model] : []), prompt] }),
    task: prompt => ['--prompt', prompt] },
  { id: 'commandcode', label: 'Command Code', command: 'command-code', switchId: 'command-code',
    chat: (prompt, model) => ({ args: ['-p', prompt, '--skip-onboarding', '--no-session', ...(model ? ['--model', model] : [])] }),
    task: prompt => [prompt] },
  { id: 'codex', label: 'Codex', command: 'codex', switchId: 'codex',
    chat: (prompt, model) => ({ args: ['exec', '--skip-git-repo-check', ...(model ? ['--model', model] : []), prompt] }),
    task: prompt => [prompt] },
  { id: 'custom', label: 'Custom command', command: '', switchId: '' },
];

// How each CLI lists its models, and the fast one chat uses when none is picked.
const MODEL_LISTS = {
  antigravity: { args: ['models'], parse: line => { const [id, name] = line.split('\t'); return /^[\w.-]+$/.test(id || '') && name ? { id, label: name.trim() } : null; } },
  opencode: { args: ['models'], parse: line => (/^[\w.@-]+\/[\w.:@-]+$/.test(line.trim()) ? { id: line.trim(), label: line.trim() } : null) },
  commandcode: { args: ['--list-models'], parse: line => { const match = /^([a-z0-9][\w.-]*\/[\w.:-]+)\s+(.*)$/i.exec(line.trim()); return match ? { id: match[1], label: `${match[1]} - ${match[2].trim()}` } : null; } },
};
const STATIC_MODELS = {
  claude: [{ id: 'haiku', label: 'Haiku (fast)' }, { id: 'sonnet', label: 'Sonnet' }, { id: 'opus', label: 'Opus' }],
  codex: [],
  custom: [],
};
const DEFAULT_MODEL = { antigravity: 'gemini-3.8-flash-low', claude: 'haiku' };

const isFile = file => { try { return fs.statSync(file).isFile(); } catch { return false; } };

// Finds a command on PATH. On Windows only real programs and npm .cmd shims count.
function which(name, env = process.env) {
  if (!name) return null;
  if (path.isAbsolute(name)) return isFile(name) ? name : null;
  const extensions = isWindows ? ['.exe', '.cmd', '.bat'] : [''];
  for (const dir of String(env.PATH || env.Path || '').split(path.delimiter).filter(Boolean)) {
    for (const extension of extensions) {
      const file = path.join(dir, name + extension);
      if (isFile(file)) return file;
    }
  }
  return null;
}

// An npm .cmd shim cannot take arbitrary text as an argument safely, so the
// program behind it is started directly: a native .exe, or node with a script.
function resolveProgram(file) {
  if (!isWindows || /\.exe$/i.test(file)) return { file, prefix: [], env: {} };
  let text = '';
  try { text = fs.readFileSync(file, 'utf8'); } catch { return null; }
  const match = /"%dp0%\\([^"\r\n]+)"\s+%\*/.exec(text);
  if (!match) return null;
  const dir = path.dirname(file);
  const target = path.join(dir, match[1]);
  if (!isFile(target)) return null;
  if (/\.exe$/i.test(target)) return { file: target, prefix: [], env: {} };
  const localNode = path.join(dir, 'node.exe');
  if (isFile(localNode)) return { file: localNode, prefix: [target], env: {} };
  // Electron can stand in for node when no node.exe sits next to the shim.
  return { file: process.execPath, prefix: [target], env: { ELECTRON_RUN_AS_NODE: '1' } };
}

function splitCommand(text) {
  const out = [];
  String(text || '').replace(/"([^"]*)"|'([^']*)'|(\S+)/g, (_, a, b, c) => { out.push(a ?? b ?? c); return ''; });
  return out;
}

function inventory(settings = {}) {
  return AGENTS.map(agent => {
    if (agent.id === 'custom') {
      const [command] = splitCommand(settings.customCommand);
      return { id: agent.id, label: agent.label, available: !!(command && which(command)) };
    }
    const file = which(agent.command);
    return { id: agent.id, label: agent.label, available: !!(file && resolveProgram(file)) };
  });
}

// Other agents' session markers must not leak into the CLI this app starts.
function childEnv(extra = {}) {
  const env = { ...process.env, ...extra };
  for (const key of Object.keys(env)) {
    if (/^(CLAUDECODE|CLAUDE_CODE_ENTRYPOINT|CLAUDE_CODE_SSE_PORT|CODEX_THREAD_ID|CODEX_TURN_ID|CODEX_SHELL|ANTIGRAVITY_AGENT|MRMAK_TOKEN|MRMAK_PARENT_PID|MRMAK_SESSION_ID|ELECTRON_NO_ATTACH_CONSOLE)$/.test(key)) delete env[key];
  }
  if (!extra.ELECTRON_RUN_AS_NODE) delete env.ELECTRON_RUN_AS_NODE;
  return env;
}

function command(agentId, settings, kind, prompt) {
  const agent = AGENTS.find(item => item.id === agentId);
  if (!agent) throw new Error(`Unknown AI CLI "${agentId}".`);
  if (agent.id === 'custom') {
    const parts = splitCommand(settings.customCommand);
    if (!parts.length) throw new Error('The custom command is empty. Set it in Settings, for example: mycli -p {prompt}');
    const file = which(parts[0]);
    const program = file && resolveProgram(file);
    if (!program) throw new Error(`"${parts[0]}" is not installed on this computer.`);
    const usesPlaceholder = parts.slice(1).some(part => part.includes('{prompt}'));
    return { ...program, args: [...program.prefix, ...parts.slice(1).map(part => part.replaceAll('{prompt}', prompt))], stdin: usesPlaceholder ? undefined : prompt };
  }
  const file = which(agent.command);
  const program = file && resolveProgram(file);
  if (!program) throw new Error(`${agent.label} (${agent.command}) is not installed on this computer.`);
  if (kind === 'task') return { ...program, args: [...program.prefix, ...agent.task(prompt)] };
  const built = agent.chat(prompt, String(settings.agentModel || '').trim());
  return { ...program, args: [...program.prefix, ...built.args], stdin: built.stdin, env: { ...program.env, ...built.env } };
}

function run({ file, args, env, stdin }, { cwd, timeoutMs = 90000 } = {}) {
  return new Promise((resolve, reject) => {
    const child = spawn(file, args, { cwd, env: childEnv(env), windowsHide: true, stdio: ['pipe', 'pipe', 'pipe'] });
    let out = '', err = '', finished = false;
    const timer = setTimeout(() => { if (!finished) { finished = true; child.kill(); reject(new Error('The AI CLI took too long to answer.')); } }, timeoutMs);
    child.stdout.on('data', chunk => { if (out.length < 400000) out += chunk; });
    child.stderr.on('data', chunk => { if (err.length < 20000) err += chunk; });
    child.on('error', error => { if (!finished) { finished = true; clearTimeout(timer); reject(error); } });
    child.on('close', code => {
      if (finished) return;
      finished = true; clearTimeout(timer);
      if (code !== 0 && !out.trim()) reject(new Error((err.trim().split(/\r?\n/).pop() || `The AI CLI stopped with code ${code}.`).slice(0, 300)));
      else resolve(out);
    });
    child.stdin.on('error', () => { /* A CLI that does not read stdin closes it early. */ });
    child.stdin.end(stdin ?? '');
  });
}

const FALLBACK_CONTRACT = [
  'You are voicing a character who lives on the user\'s desktop. Answer as her, out loud, like a real person: one or two short spoken sentences, no markdown, no emoji, never like an AI assistant. Use no tools.',
  'Reply with exactly one line of JSON: {"say":"...","mood":"<mood id>","anim":"<animation id or empty>","go":""}',
].join('\n');

function contract() {
  try { return fs.readFileSync(CONTRACT_FILE, 'utf8').replace(/^﻿/, '').trim(); } catch { return FALLBACK_CONTRACT; }
}

const SPOKEN_TYPES = new Set(['fidget', 'dance', 'emote', 'greet', 'pat']);

function buildPrompt({ settings, character, text, history = [], event }) {
  const moods = settings.moods.map(mood => `- ${mood.id}: ${mood.hint || mood.label}`).join('\n');
  const animations = character.animations.filter(animation => SPOKEN_TYPES.has(animation.type) && !animation.missing)
    .map(animation => `- ${animation.id}: ${animation.label || animation.id}${animation.moods?.length ? ` (${animation.moods.join(', ')})` : ''}`).join('\n');
  const now = new Date();
  const lines = [
    contract().replaceAll('{language}', settings.language || 'Indonesian'),
    '',
    '# Character',
    `Name: ${character.name}`,
    character.persona ? `Persona: ${character.persona}` : '',
    `Reply language: ${settings.language || 'Indonesian'} unless the user writes in another language.`,
    `Now: ${now.toLocaleDateString('en-GB', { weekday: 'long' })} ${String(now.getHours()).padStart(2, '0')}:${String(now.getMinutes()).padStart(2, '0')}`,
    '',
    '# Moods (pick one id)',
    moods,
    '',
    '# Animations (pick one id, or empty)',
    animations || '(none yet: leave "anim" empty)',
    '',
  ];
  if (history.length) {
    lines.push('# Conversation so far');
    for (const turn of history.slice(-8)) lines.push(`User: ${turn.user}`, `${character.name}: ${turn.say}`);
    lines.push('');
  }
  if (event) lines.push('# What just happened', event, 'React to it in one short line. The user said nothing.');
  else lines.push('# New message', `User: ${String(text).slice(0, 2000)}`);
  lines.push('', 'Answer now with the one JSON line only.');
  return lines.filter(line => line !== undefined).join('\n');
}

const stripAnsi = text => text.replace(/\u001b\[[0-9;?]*[ -/]*[@-~]/g, '').replace(/\u001b\][^\u0007]*\u0007/g, '');

// Finds the last JSON object with a "say" field; anything else is plain speech.
function parseReply(raw, { moods = [], animations = [] } = {}) {
  const text = stripAnsi(String(raw || '')).replace(/```(?:json)?/gi, '').trim();
  let reply = null;
  for (let start = text.lastIndexOf('{'); start >= 0 && !reply; start = start > 0 ? text.lastIndexOf('{', start - 1) : -1) {
    for (let end = text.indexOf('}', start); end >= 0; end = text.indexOf('}', end + 1)) {
      try {
        const value = JSON.parse(text.slice(start, end + 1));
        if (value && typeof value.say === 'string') { reply = value; break; }
      } catch { /* Not a complete object yet. */ }
    }
  }
  if (!reply) {
    const plain = text.split(/\r?\n/).map(line => line.trim()).filter(Boolean).pop() || '';
    reply = { say: plain };
  }
  const say = String(reply.say || '').replace(/[*_`#>]/g, '').replace(/\s+/g, ' ').trim().slice(0, 400);
  const mood = moods.includes(reply.mood) ? reply.mood : (moods[0] || 'normal');
  const anim = animations.includes(reply.anim) ? reply.anim : '';
  const go = ['cursor', 'left', 'right', 'center'].includes(reply.go) ? reply.go : '';
  return { say, mood, anim, go };
}

async function ask({ settings, character, text, history, event }) {
  fs.mkdirSync(BRAIN_DIR, { recursive: true });
  const prompt = buildPrompt({ settings, character, text, history, event });
  const started = Date.now();
  const raw = await run(command(settings.agent, settings, 'chat', prompt), { cwd: BRAIN_DIR });
  const reply = parseReply(raw, { moods: settings.moods.map(mood => mood.id), animations: character.animations.map(animation => animation.id) });
  if (!reply.say) throw new Error('The AI CLI answered with nothing to say.');
  return { ...reply, ms: Date.now() - started, agent: settings.agent };
}

// A task (for example "make a new animation") needs tools, the skills and the
// browser, so it runs as the agent's own visible session in the repository:
// a new Mr. Mak chat when Mr. Mak is running, otherwise a terminal window.
async function startTask({ settings, title, brief }) {
  const cwd = REPO || ROOT;
  const taskDir = path.join(DATA_DIR, 'tasks');
  fs.mkdirSync(taskDir, { recursive: true });
  const briefFile = path.join(taskDir, `${new Date().toISOString().replace(/[:.]/g, '-')}.md`);
  fs.writeFileSync(briefFile, brief);
  const agent = AGENTS.find(item => item.id === settings.agent);
  if (!agent || agent.id === 'custom') throw new Error('Pick one of the listed AI CLIs for tasks; a custom command can only chat.');

  if (REPO && settings.taskRunner !== 'terminal' && agent.switchId) {
    try {
      const out = await run({ file: process.execPath, args: [path.join(REPO, 'scripts', 'switch.mjs'), agent.switchId, title, '--file', briefFile], env: { ELECTRON_RUN_AS_NODE: '1' } }, { cwd: REPO, timeoutMs: 25000 });
      return { via: 'mrmak', detail: out.trim().split(/\r?\n/).pop() || '', briefFile };
    } catch (error) {
      if (settings.taskRunner === 'mrmak') throw new Error(`Mr. Mak did not open the chat: ${error.message}`);
    }
  }
  const relative = path.relative(cwd, briefFile).replaceAll('\\', '/');
  const prompt = `Read the task brief in ${relative} and do it from start to finish.`;
  const built = command(settings.agent, settings, 'task', prompt);
  if (!isWindows) throw new Error('Opening a terminal window is only set up for Windows. Use Mr. Mak for tasks.');
  const child = spawn('cmd.exe', ['/d', '/c', 'start', `Mak Buddy - ${title}`.replace(/["&|<>^%]/g, ' '), '/D', cwd, built.file, ...built.args], { cwd, env: childEnv(built.env), detached: true, stdio: 'ignore', windowsHide: false });
  child.unref();
  return { via: 'terminal', detail: agent.label, briefFile };
}

const modelCache = new Map();
async function listModels(agentId, { refresh = false } = {}) {
  if (STATIC_MODELS[agentId]) return { models: STATIC_MODELS[agentId], fallback: DEFAULT_MODEL[agentId] || '' };
  const lister = MODEL_LISTS[agentId];
  if (!lister) return { models: [], fallback: '' };
  if (!refresh && modelCache.has(agentId)) return modelCache.get(agentId);
  fs.mkdirSync(BRAIN_DIR, { recursive: true });
  const agent = AGENTS.find(item => item.id === agentId);
  const file = which(agent.command);
  const program = file && resolveProgram(file);
  if (!program) return { models: [], fallback: '', error: `${agent.label} is not installed.` };
  try {
    const out = await run({ ...program, args: [...program.prefix, ...lister.args], env: agentId === 'antigravity' ? quietHome() : program.env }, { cwd: BRAIN_DIR, timeoutMs: 60000 });
    const seen = new Set();
    const models = stripAnsi(out).split(/\r?\n/).map(lister.parse).filter(model => model && !seen.has(model.id) && seen.add(model.id));
    const result = { models, fallback: DEFAULT_MODEL[agentId] || '' };
    if (models.length) modelCache.set(agentId, result);
    return result;
  } catch (error) { return { models: [], fallback: DEFAULT_MODEL[agentId] || '', error: error.message }; }
}

module.exports = { listModels, AGENTS, REPO, BRAIN_DIR, which, resolveProgram, inventory, buildPrompt, parseReply, ask, startTask, command, run };
