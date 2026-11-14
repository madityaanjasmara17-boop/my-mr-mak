import assert from 'node:assert/strict';
import { execFileSync, spawn } from 'node:child_process';
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import http from 'node:http';
import os from 'node:os';
import path from 'node:path';
import test from 'node:test';
import { fileURLToPath } from 'node:url';
import { Bridge } from '../../../scripts/adfree-bridge/client.mjs';
import { codexToml, commandCodeEntry, installAgents } from '../../../scripts/adfree-bridge/install.mjs';
import { terminalCommand } from '../agents.mjs';

const repo = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..', '..');
const temp = () => mkdtempSync(path.join(os.tmpdir(), 'mrmak-adfree-'));

test('nothing that starts Mr. Mak or a chat can open the browser', () => {
  const sessions = readFileSync(path.join(repo, 'desktop', 'service', 'sessions.mjs'), 'utf8');
  const ide = readFileSync(path.join(repo, 'desktop', 'service', 'ide.mjs'), 'utf8');
  assert.doesNotMatch(sessions, /ensureChrome|startAdfree/);
  assert.doesNotMatch(ide, /chrome\.exe|AdFree Browser\.exe/);
  // The MCP server contacts AdFree Browser only inside a tool call.
  const mcp = readFileSync(path.join(repo, 'scripts', 'adfree-bridge', 'mcp.mjs'), 'utf8');
  assert.doesNotMatch(mcp, /startAdfree|ensure\(/);
  assert.ok(!terminalCommand.toString().includes('--chrome'));
});

test('no project MCP list starts or reaches a separate Chrome', () => {
  assert.doesNotMatch(readFileSync(path.join(repo, '.agents', 'mcp_config.json'), 'utf8'), /chrome-devtools|mrmak-chrome/);
  const claude = JSON.parse(readFileSync(path.join(repo, '.mcp.json'), 'utf8')).mcpServers;
  assert.ok(!claude['chrome-devtools'] && !claude['mrmak-chrome']);
  assert.deepEqual(claude['mrmak-adfree'].args, ['scripts/adfree-bridge/mcp.mjs']);
});

test('installing registers every AI present, removes the Chrome tools and keeps the rest', () => {
  const home = temp();
  try {
    mkdirSync(path.join(home, '.gemini', 'config'), { recursive: true });
    writeFileSync(path.join(home, '.gemini', 'config', 'mcp_config.json'), JSON.stringify({ mcpServers: { blender: { command: 'uv' }, 'chrome-devtools': { command: 'npx' }, 'mrmak-chrome': { command: 'node' } } }));
    writeFileSync(path.join(home, '.gemini', 'config', 'config.json'), JSON.stringify({ plugins: { 'chrome-devtools-plugin': { enabled: true }, firebase: { enabled: true } } }));
    writeFileSync(path.join(home, '.claude.json'), JSON.stringify({ numStartups: 5, mcpServers: { rea: { command: 'x' } } }));
    mkdirSync(path.join(home, '.commandcode'));
    mkdirSync(path.join(home, '.codex'));
    writeFileSync(path.join(home, '.codex', 'config.toml'), "model = \"x\"\n\n[mcp_servers.mrmak-chrome]\ncommand = 'node'\nargs = ['old.mjs']\n");
    const env = { APPDATA: path.join(home, 'none'), XDG_CONFIG_HOME: path.join(home, 'none') };
    const { done, skipped } = installAgents({ node: 'C:\\node\\node.exe', home, env });
    assert.deepEqual(done, ['Antigravity (CLI and IDE)', 'Command Code', 'Codex']);
    assert.deepEqual(skipped, ['Kimi', 'OpenCode', 'VS Code']);
    const gemini = JSON.parse(readFileSync(path.join(home, '.gemini', 'config', 'mcp_config.json'), 'utf8')).mcpServers;
    assert.deepEqual(Object.keys(gemini).sort(), ['blender', 'mrmak-adfree']);
    const plugins = JSON.parse(readFileSync(path.join(home, '.gemini', 'config', 'config.json'), 'utf8')).plugins;
    assert.equal(plugins['chrome-devtools-plugin'].enabled, false);
    assert.equal(plugins.firebase.enabled, true);
    // Claude Code's own settings are never touched.
    assert.deepEqual(JSON.parse(readFileSync(path.join(home, '.claude.json'), 'utf8')), { numStartups: 5, mcpServers: { rea: { command: 'x' } } });
    const toml = readFileSync(path.join(home, '.codex', 'config.toml'), 'utf8');
    assert.match(toml, /model = "x"[\s\S]*\[mcp_servers\.mrmak-adfree\]/);
    assert.doesNotMatch(toml, /mrmak-chrome|old\.mjs/);
    // Repeating changes nothing, and a broken file is left alone.
    const before = readFileSync(path.join(home, '.gemini', 'config', 'mcp_config.json'), 'utf8');
    installAgents({ node: 'C:\\node\\node.exe', home, env });
    assert.equal(readFileSync(path.join(home, '.gemini', 'config', 'mcp_config.json'), 'utf8'), before);
    writeFileSync(path.join(home, '.commandcode', 'mcp.json'), '{broken');
    const again = installAgents({ node: 'C:\\node\\node.exe', home, env });
    assert.equal(readFileSync(path.join(home, '.commandcode', 'mcp.json'), 'utf8'), '{broken');
    assert.ok(again.skipped.some(item => item.startsWith('Command Code')));
  } finally { rmSync(home, { recursive: true, force: true }); }
});

test('Command Code gets paths with spaces quoted on Windows, where it starts servers through cmd.exe', () => {
  const script = 'D:\\Data Dari C\\mr-mak-workspace - update\\scripts\\adfree-bridge\\mcp.mjs';
  const win = commandCodeEntry('C:\\Program Files\\nodejs\\node.exe', [script, 'mcp'], 'win32');
  assert.equal(win.command, '"C:\\Program Files\\nodejs\\node.exe"');
  assert.deepEqual(win.args, [`"${script}"`, 'mcp']);
  assert.deepEqual(commandCodeEntry(win.command, win.args, 'win32'), win);
  assert.deepEqual(commandCodeEntry('/usr/bin/node', ['/a b/mcp.mjs'], 'linux').args, ['/a b/mcp.mjs']);
  // The quoted entry really starts on Windows the way Command Code spawns it.
  if (process.platform === 'win32') {
    const dir = mkdtempSync(path.join(os.tmpdir(), 'mrmak cc '));
    try {
      const file = path.join(dir, 'echo.mjs');
      writeFileSync(file, "process.stdout.write('ok')");
      const entry = commandCodeEntry(process.execPath, [file], 'win32');
      const out = execFileSync(`${entry.command} ${entry.args.join(' ')}`, { shell: true, encoding: 'utf8' });
      assert.equal(out, 'ok');
    } finally { rmSync(dir, { recursive: true, force: true }); }
  }
});

test('the Codex block is replaced in place, not repeated', () => {
  const once = codexToml('a = 1\n', 'C:\\old\\node.exe');
  const twice = codexToml(`${once}\n[other]\nb = 2\n`, 'C:\\new\\node.exe');
  assert.equal(twice.match(/\[mcp_servers\.mrmak-adfree\]/g).length, 1);
  assert.match(twice, /C:\\new\\node\.exe/);
  assert.doesNotMatch(twice, /C:\\old/);
  assert.match(twice, /\[other\]\nb = 2/);
});

// A stand-in for AdFree Browser's control API: 127.0.0.1, a token in mcp.json.
async function withAdfree(run) {
  const data = temp();
  const state = temp();
  const token = 'secret-token';
  const seen = [];
  // The user's own window, and the AI window that AdFree opens AI tabs in.
  const tabs = [{ tabId: 2, title: 'Home', url: 'adfree://home/', active: true }, { tabId: 3, title: 'Mine', url: 'https://mine.test/', active: false }];
  const aiTabs = [];
  const server = http.createServer(async (request, response) => {
    let body = '';
    for await (const chunk of request) body += chunk;
    const reply = (status, value) => { response.writeHead(status, { 'content-type': 'application/json' }); response.end(JSON.stringify(value)); };
    if (request.headers.authorization !== `Bearer ${token}`) return reply(403, { error: 'forbidden' });
    const name = request.url.replace('/api/', '');
    const args = body ? JSON.parse(body) : {};
    seen.push({ name, args });
    if (name === 'ping') return reply(200, { ok: true, result: { app: 'AdFree Browser', windows: 1 } });
    if (name === 'state') return reply(200, { ok: true, result: { windows: [
      { windowId: 1, focused: true, incognito: false, profile: { name: 'Profil 1' }, tabs },
      ...(aiTabs.length ? [{ windowId: 2, focused: false, incognito: false, agent: true, profile: { name: 'Profil 1' }, tabs: aiTabs }] : []),
    ] } });
    if (name === 'open') { const tab = { tabId: 41 + aiTabs.length, title: 'Example', url: args.url, active: true }; aiTabs.push(tab); return reply(200, { ok: true, result: tab }); }
    if (name === 'eval') {
      if (![...tabs, ...aiTabs].some(tab => tab.tabId === args.tabId)) return reply(200, { ok: false, error: `tab ${args.tabId} tidak ada (lihat browser_state)` });
      return reply(200, { ok: true, result: { result: { ok: { url: 'https://example.test/', title: 'Example', viewport: { width: 800, height: 600 }, truncated: false, text: `tab ${args.tabId}` } } } });
    }
    return reply(200, { ok: true, result: { ok: true } });
  });
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  writeFileSync(path.join(data, 'mcp.json'), JSON.stringify({ port: server.address().port, token, pid: 1 }));
  const env = { ...process.env, ADFREE_USER_DATA: data, MRMAK_ADFREE_DIR: state };
  try { await run({ env, seen, data }); } finally {
    server.close();
    rmSync(data, { recursive: true, force: true });
    rmSync(state, { recursive: true, force: true });
  }
}

test('each chat keeps its own tab, and a chat without one is told to open it', async () => {
  await withAdfree(async ({ env, seen }) => {
    const bridge = new Bridge({ client: 'one', env });
    await assert.rejects(bridge.call('snapshot'), /No tab yet/);
    assert.ok(!seen.some(item => item.name === 'eval'));
    await bridge.call('open', { url: 'https://example.test/' });
    assert.equal((await bridge.call('snapshot')).text, 'tab 41');
    // A second command is a new process: the tab is remembered on disk.
    assert.equal((await new Bridge({ client: 'one', env }).call('snapshot')).text, 'tab 41');
    // An AI tab already at that address is reused, not opened again.
    await bridge.call('open', { url: 'https://example.test/' });
    assert.equal(seen.filter(item => item.name === 'open').length, 1);
    // A user's tab at the address is never taken over: the AI gets its own.
    const mine = await bridge.call('open', { url: 'https://mine.test/' });
    assert.equal(seen.filter(item => item.name === 'open').length, 2);
    assert.equal(mine.owner, 'ai');
    assert.ok(!seen.some(item => item.name === 'tab' && item.args.tabId === 3));
    const other = new Bridge({ client: 'two', env });
    await assert.rejects(other.call('snapshot'), /No tab yet/);
    assert.equal((await other.call('snapshot', { tabId: 2 })).text, 'tab 2');
    await assert.rejects(other.call('snapshot', { tabId: 9 }), /Tab 9 is gone/);
  });
});

test('a wrong token is refused and the bridge does not count as connected', async () => {
  await withAdfree(async ({ env, data }) => {
    const info = JSON.parse(readFileSync(path.join(data, 'mcp.json'), 'utf8'));
    writeFileSync(path.join(data, 'mcp.json'), JSON.stringify({ ...info, token: 'wrong' }));
    assert.equal(await new Bridge({ client: 'x', env }).tryConnect(), null);
  });
});

test('the MCP server answers without contacting AdFree Browser', async () => {
  const mcp = spawn(process.execPath, [path.join(repo, 'scripts', 'adfree-bridge', 'mcp.mjs')], { env: { ...process.env, ADFREE_USER_DATA: temp(), MRMAK_ADFREE_DIR: temp() }, stdio: ['pipe', 'pipe', 'inherit'] });
  const replies = [];
  let buffer = '', wake = () => {};
  mcp.stdout.on('data', chunk => { buffer += chunk; let i; while ((i = buffer.indexOf('\n')) >= 0) { replies.push(JSON.parse(buffer.slice(0, i))); buffer = buffer.slice(i + 1); wake(); } });
  const next = () => replies.length ? Promise.resolve(replies.shift()) : new Promise(resolve => { wake = () => resolve(replies.shift()); });
  mcp.stdin.write(`${JSON.stringify({ jsonrpc: '2.0', id: 1, method: 'initialize', params: { protocolVersion: '2025-06-18' } })}\n`);
  assert.equal((await next()).result.protocolVersion, '2025-06-18');
  mcp.stdin.write(`${JSON.stringify({ jsonrpc: '2.0', id: 2, method: 'tools/list' })}\n`);
  const { tools } = (await next()).result;
  for (const name of ['adfree_open', 'adfree_snapshot', 'adfree_upload', 'adfree_save']) assert.ok(tools.some(tool => tool.name === name), name);
  for (const tool of tools) assert.equal(tool.inputSchema.type, 'object');
  mcp.stdin.end();
});
