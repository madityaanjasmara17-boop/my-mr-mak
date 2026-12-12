// Pelindung rahasia: Host plugin of the Mr. Mak bundle "mrmak-secret-guard".
//
// While its switch in Plugins is on, every tool call of every DeepSeek Harness
// agent passes two checks:
//   1. a guard (ctx.tools.guard) refuses calls whose arguments reach for secrets:
//      .env files, credential/token/auth files, the Mr. Mak vault and key stores,
//      SSH keys, environment dumps and DPAPI decryption;
//   2. a tools/post-execute listener replaces every known secret value, and its
//      base64/hex/url-encoded forms, with [RAHASIA] in the result before the
//      model sees it.
// Scripts that need keys run through deepseek projek's scripts/secret-run.mjs,
// which gives them the keys without showing them to the agent.
//
// The known secret values are read here, in the Host process, from the DPAPI
// vault, ~/.dsh/.credentials.yaml, ~/.mrmak key stores, CLI auth files and any
// .env files of the configured folders, and refreshed when those files change.
// They never leave this process.
import { execFileSync } from 'node:child_process';
import { existsSync, readdirSync, readFileSync, statSync } from 'node:fs';
import os from 'node:os';
import path from 'node:path';

export const name = 'mrmak-secret-guard';
export const inject = ['tools'];

const home = os.homedir();
const local = process.env.LOCALAPPDATA || path.join(home, 'AppData', 'Local');
const VAULT = path.join(local, 'MrMak', 'vault', 'vault.dpapi');

// Argument text (lower case, forward slashes) that reaches for a secret.
const BLOCK = [
  [/(^|[\/\s"'`=(:,])\.env(\.(?!example\b|sample\b|template\b)[a-z0-9_-]+)?(?=$|[\/\s"'`;|&)<>,\]}])/, '.env file'],
  [/\.credentials\.ya?ml|(^|\/)\.?credentials(\.json)?(?=$|[\s"'`])|client_secret[^\/"'\s]*\.json/, 'credential file'],
  [/(^|\/)(auth|token|tokens|keys|apikey)\.(json|dpapi|txt)(?=$|[\s"'`;|&)])/, 'token or key file'],
  [/\.mrmak\/(vault|gdrive|elevenlabs|adfree|colab)|mrmak\/vault|vault\.dpapi|apikey\.dpapi|\.roblox-opencloud/, 'Mr. Mak key store'],
  [/\.claude\.json|\.codex\/auth|\.commandcode\/(auth|config)|opencode\/auth|\.config\/opencode\/auth/, 'agent login file'],
  [/\.ssh\/|id_(rsa|ed25519|ecdsa)|\.git-credentials|\.netrc|\.npmrc|\.pypirc|\.docker\/config\.json/, 'login secret'],
  [/\bprintenv\b|(^|[;&|("'`]\s*)(env|set|export -p|declare -x)\s*($|[|;&>"'`])|\b(get-childitem|gci|dir|ls)\s+env:|\[environment\]::getenvironmentvariables|get-item\s+env:|\/proc\/self\/environ/, 'environment dump'],
  [/\$env:\w*(key|token|secret|pass|credential)|process\.env\.\w*(key|token|secret|pass)|process\.env\[['"]\w*(key|token|secret|pass)|os\.environ(\.get)?\(?\[?['"]?\w*(key|token|secret|pass)|getenv\(['"]\w*(key|token|secret|pass)/, 'reading a key from the environment'],
  [/protecteddata|unprotect|convertto-securestring|securestringtobstr|cryptunprotectdata|cmdkey\b|get-storedcredential|credentialmanager/, 'decrypting stored secrets'],
];
const REASON = (what) => `Blocked by Pelindung rahasia (${what}). API keys, tokens and credential files are hidden from you on purpose; do not try another way to read them. To run a script that needs a key, use \`node scripts/secret-run.mjs <task>\` in deepseek projek (\`node scripts/secret-run.mjs --tasks\` lists them). If a key is missing, tell the user to add it with \`node scripts/secret-run.mjs --add NAME\`.`;

// ── known secret values ────────────────────────────────────────────────────
const SECRET_KEY = /(key|token|secret|pass|password|credential|refresh|access|auth|bearer|cookie|session)/i;
function forms(values) {
  const out = new Set();
  for (const value of values) {
    if (typeof value !== 'string' || value.length < 12 || /^\s|\s$/.test(value) || /^(true|false|null|\d+)$/.test(value)) continue;
    out.add(value);
    out.add(Buffer.from(value).toString('base64').replace(/=+$/, ''));
    out.add(Buffer.from(value).toString('base64url'));
    out.add(Buffer.from(value).toString('hex'));
    out.add(encodeURIComponent(value));
  }
  return [...out].filter((form) => form.length >= 12).sort((a, b) => b.length - a.length);
}
function fromJson(value, keyed, into) {
  if (typeof value === 'string') { if (keyed) into.push(value); return; }
  if (Array.isArray(value)) { for (const item of value) fromJson(item, keyed, into); return; }
  if (value && typeof value === 'object') for (const [key, item] of Object.entries(value)) fromJson(item, keyed || SECRET_KEY.test(key), into);
}
function fromEnvFile(text, into) {
  for (const line of text.split(/\r?\n/)) {
    const match = /^\s*(?:export\s+)?([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*?)\s*$/.exec(line);
    if (match && match[2] && SECRET_KEY.test(match[1])) into.push(match[2].replace(/^(['"])(.*)\1$/, '$2'));
  }
}
function fromYaml(text, into) {
  let inRefs = false;
  for (const line of text.split(/\r?\n/)) {
    if (/^\S/.test(line)) inRefs = /^refs:/.test(line);
    const match = /^\s+([A-Za-z0-9_.-]+):\s*["']?([^"'\s#][^"']*?)["']?\s*$/.exec(line);
    if (match && (inRefs || SECRET_KEY.test(match[1]))) into.push(match[2]);
  }
}
function readVault() {
  if (process.platform !== 'win32' || !existsSync(VAULT)) return [];
  const script = `$ErrorActionPreference='Stop'; $ProgressPreference='SilentlyContinue'; Add-Type -AssemblyName System.Security
$b=[IO.File]::ReadAllBytes('${VAULT.replace(/'/g, "''")}'); $d=[Security.Cryptography.ProtectedData]::Unprotect($b,[Text.Encoding]::UTF8.GetBytes('mrmak-vault-v1'),'CurrentUser')
[Console]::Out.Write([Convert]::ToBase64String($d))`;
  try {
    const out = execFileSync('powershell.exe', ['-NoProfile', '-NonInteractive', '-EncodedCommand', Buffer.from(script, 'utf16le').toString('base64')], { encoding: 'utf8', windowsHide: true, stdio: ['ignore', 'pipe', 'ignore'], timeout: 20000 });
    return Object.values(JSON.parse(Buffer.from(out.trim(), 'base64').toString('utf8')).secrets || {});
  } catch { return []; }
}
function walk(dir, depth, into) {
  if (depth < 0 || !existsSync(dir)) return;
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) walk(full, depth - 1, into);
    else if (/\.json$/i.test(entry.name) && statSync(full).size < 2e6) { try { fromJson(JSON.parse(readFileSync(full, 'utf8')), false, into); } catch { /* Not JSON. */ } }
  }
}

function sources(config) {
  const files = [VAULT, path.join(home, '.dsh', '.credentials.yaml'), path.join(home, '.claude.json'), path.join(home, '.codex', 'auth.json'), path.join(home, '.commandcode', 'auth.json'), path.join(home, '.local', 'share', 'opencode', 'auth.json')];
  for (const folder of config.folders || []) for (const name of ['.env', '.env.local', '.env.production', '.env.development']) files.push(path.join(folder, name));
  return files;
}
function stamp(config) {
  return [...sources(config), path.join(home, '.mrmak')].map((file) => { try { const s = statSync(file); return `${s.size}:${s.mtimeMs}`; } catch { return '-'; } }).join('|');
}
function collect(config) {
  const values = [...readVault()];
  for (const file of sources(config)) {
    if (file === VAULT || !existsSync(file)) continue;
    let text;
    try { text = readFileSync(file, 'utf8'); } catch { continue; }
    if (/\.ya?ml$/.test(file)) fromYaml(text, values);
    else if (/\.json$/.test(file)) { try { fromJson(JSON.parse(text), false, values); } catch { /* Not JSON. */ } }
    else fromEnvFile(text, values);
  }
  walk(path.join(home, '.mrmak'), 3, values);
  return forms(values);
}

function scrub(value, list) {
  if (typeof value === 'string') { let out = value; for (const form of list) if (out.includes(form)) out = out.split(form).join('[RAHASIA]'); return out; }
  if (Array.isArray(value)) return value.map((item) => scrub(item, list));
  if (value && typeof value === 'object') return Object.fromEntries(Object.entries(value).map(([key, item]) => [key, scrub(item, list)]));
  return value;
}
const has = (value, list) => { const text = typeof value === 'string' ? value : JSON.stringify(value ?? ''); return list.some((form) => text.includes(form)); };

export function apply(ctx, config = {}) {
  let known = collect(config), seen = stamp(config), checked = Date.now();
  const current = () => {
    if (Date.now() - checked > 5000) {
      checked = Date.now();
      const now = stamp(config);
      if (now !== seen) { seen = now; known = collect(config); }
    }
    return known;
  };

  ctx.effect(() => ctx.tools.guard((execution) => {
    let text;
    try { text = JSON.stringify(execution.arguments ?? '').replace(/\\\\/g, '/').toLowerCase(); } catch { return undefined; }
    // The broker may run (it hands keys only to its pinned scripts); whatever else
    // the same call does is still checked.
    const rest = text.replace(/node\s+[^|;&]*secret-run\.mjs[^|;&"]*/g, ' ');
    for (const [pattern, what] of BLOCK) if (pattern.test(rest)) return REASON(what);
    if (has(text, current())) return REASON('a secret value in the call');
    return undefined;
  }));

  ctx.on('tools/post-execute', async (exec, result, next) => {
    const decision = await next();
    const list = current();
    if (!list.length) return decision;
    if (decision.kind === 'block') return has(decision.feedback, list) ? { ...decision, feedback: scrub(decision.feedback, list) } : decision;
    if ('value' in decision && decision.value !== undefined) return has(decision.value, list) ? { ...decision, value: scrub(decision.value, list) } : decision;
    const content = decision.content ?? result.content;
    if (content && has(content, list)) return { ...decision, content: scrub(content, list) };
    return decision;
  });
}
