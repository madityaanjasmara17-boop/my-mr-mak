import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import test from 'node:test';
import { fileURLToPath } from 'node:url';
import { Bridge } from '../../../scripts/chrome-bridge/client.mjs';
import { codexToml, installAgents } from '../../../scripts/chrome-bridge/install.mjs';
import { encodeFrame, frameReader, toExtensionFrames } from '../../../scripts/chrome-bridge/protocol.mjs';
import { terminalCommand } from '../agents.mjs';

const repo = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..', '..');
const temp = () => mkdtempSync(path.join(os.tmpdir(), 'mrmak-bridge-'));

test('nothing that starts Mr. Mak or a chat can open Chrome', () => {
  const sessions = readFileSync(path.join(repo, 'desktop', 'service', 'sessions.mjs'), 'utf8');
  const ide = readFileSync(path.join(repo, 'desktop', 'service', 'ide.mjs'), 'utf8');
  assert.doesNotMatch(sessions, /ensureChrome/);
  assert.doesNotMatch(ide, /chrome\.exe/);
  // The MCP server contacts Chrome only inside a tool call.
  const mcp = readFileSync(path.join(repo, 'scripts', 'chrome-bridge', 'mcp.mjs'), 'utf8');
  assert.doesNotMatch(mcp, /startChrome|ensure\(/);
  assert.ok(terminalCommand);
});

test('Antigravity\'s project list has no browser that starts a separate Chrome', () => {
  assert.doesNotMatch(readFileSync(path.join(repo, '.agents', 'mcp_config.json'), 'utf8'), /chrome-devtools/);
});

test('messages over the 1 MB native limit go in parts that rebuild exactly', () => {
  const message = { id: 1, command: 'upload', args: { data: 'é'.repeat(1500000) } };
  const frames = toExtensionFrames(message, 7);
  assert.ok(frames.length > 1);
  const list = [];
  for (const frame of frames) {
    assert.ok(frame.length < 1024 * 1024);
    frameReader(part => { list[part.i] = part.data; })(frame);
  }
  assert.deepEqual(JSON.parse(list.join('')), message);
  assert.equal(toExtensionFrames({ id: 2 }, 8).length, 1);
});

test('installing registers every AI present, removes chrome-devtools and keeps the rest', () => {
  const home = temp();
  try {
    mkdirSync(path.join(home, '.gemini', 'config'), { recursive: true });
    writeFileSync(path.join(home, '.gemini', 'config', 'mcp_config.json'), JSON.stringify({ mcpServers: { blender: { command: 'uv' }, 'chrome-devtools': { command: 'npx' } } }));
    writeFileSync(path.join(home, '.gemini', 'config', 'config.json'), JSON.stringify({ plugins: { 'chrome-devtools-plugin': { enabled: true }, firebase: { enabled: true } } }));
    writeFileSync(path.join(home, '.claude.json'), JSON.stringify({ numStartups: 5, mcpServers: { rea: { command: 'x' } } }));
    mkdirSync(path.join(home, '.commandcode'));
    mkdirSync(path.join(home, '.codex'));
    writeFileSync(path.join(home, '.codex', 'config.toml'), 'model = "x"\n');
    const env = { APPDATA: path.join(home, 'none'), XDG_CONFIG_HOME: path.join(home, 'none') };
    const { done, skipped } = installAgents({ node: 'C:\\node\\node.exe', home, env });
    assert.deepEqual(done, ['Antigravity (CLI and IDE)', 'Command Code', 'Codex']);
    assert.deepEqual(skipped, ['Kimi', 'OpenCode', 'VS Code']);
    const gemini = JSON.parse(readFileSync(path.join(home, '.gemini', 'config', 'mcp_config.json'), 'utf8')).mcpServers;
    assert.deepEqual(Object.keys(gemini).sort(), ['blender', 'mrmak-chrome']);
    const plugins = JSON.parse(readFileSync(path.join(home, '.gemini', 'config', 'config.json'), 'utf8')).plugins;
    assert.equal(plugins['chrome-devtools-plugin'].enabled, false);
    assert.equal(plugins.firebase.enabled, true);
    // Claude Code's own settings are never touched.
    assert.deepEqual(JSON.parse(readFileSync(path.join(home, '.claude.json'), 'utf8')), { numStartups: 5, mcpServers: { rea: { command: 'x' } } });
    assert.match(readFileSync(path.join(home, '.codex', 'config.toml'), 'utf8'), /model = "x"[\s\S]*\[mcp_servers\.mrmak-chrome\]/);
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

test('the Codex block is replaced in place, not repeated', () => {
  const once = codexToml('a = 1\n', 'C:\\old\\node.exe');
  const twice = codexToml(`${once}\n[other]\nb = 2\n`, 'C:\\new\\node.exe');
  assert.equal(twice.match(/\[mcp_servers\.mrmak-chrome\]/g).length, 1);
  assert.match(twice, /C:\\new\\node\.exe/);
  assert.doesNotMatch(twice, /C:\\old/);
  assert.match(twice, /\[other\]\nb = 2/);
});

// The real host, with a stand-in for the extension on its stdio.
async function withHost(run) {
  const dir = temp();
  const env = { ...process.env, MRMAK_CHROME_DIR: dir, MRMAK_CHROME_PIPE: process.platform === 'win32' ? `\\\\.\\pipe\\mrmak-test-${process.pid}-${Date.now()}` : path.join(dir, 'pipe.sock') };
  const host = spawn(process.execPath, [path.join(repo, 'scripts', 'chrome-bridge', 'host.mjs')], { env, stdio: ['pipe', 'pipe', 'inherit'] });
  const seen = [];
  host.stdout.on('data', frameReader(message => {
    seen.push(message);
    const result = message.command === 'open' ? { tabId: 41, url: message.args.url } : { echoed: message.args };
    host.stdin.write(encodeFrame({ id: message.id, ok: true, result }));
  }));
  const closed = new Promise(resolve => host.once('exit', resolve));
  try {
    let connected = null;
    const end = Date.now() + 10000;
    const bridge = new Bridge({ client: 'one', env });
    while (Date.now() < end && !connected) { connected = await bridge.tryConnect(); if (!connected) await new Promise(resolve => setTimeout(resolve, 100)); }
    assert.ok(connected, 'client reached the host');
    await run({ bridge, env, seen, host, closed });
    bridge.close();
  } finally {
    host.stdin.end();
    await closed;
    rmSync(dir, { recursive: true, force: true });
  }
}

test('each chat keeps its own tab, and a chat without one is told to open it', async () => {
  await withHost(async ({ bridge, env, seen }) => {
    await assert.rejects(bridge.call('snapshot'), /No tab yet/);
    assert.equal(seen.length, 0);
    await bridge.call('open', { url: 'https://example.test/' });
    const { echoed } = await bridge.call('snapshot');
    assert.equal(echoed.tabId, 41);
    const other = new Bridge({ client: 'two', env });
    await assert.rejects(other.call('snapshot'), /No tab yet/);
    assert.equal((await other.call('snapshot', { tabId: 9 })).echoed.tabId, 9);
    other.close();
  });
});

test('a client with the wrong token is refused, and the host ends with Chrome', async () => {
  await withHost(async ({ env, host, closed }) => {
    const denied = new Bridge({ client: 'x', env: { ...env, MRMAK_CHROME_DIR: temp() } });
    writeFileSync(path.join(denied.env.MRMAK_CHROME_DIR, 'token'), 'wrong');
    assert.equal(await denied.tryConnect(), null);
    rmSync(denied.env.MRMAK_CHROME_DIR, { recursive: true, force: true });
    host.stdin.end();
    assert.equal(await closed, 0);
  });
});

test('the MCP server answers without contacting Chrome', async () => {
  const mcp = spawn(process.execPath, [path.join(repo, 'scripts', 'chrome-bridge', 'mcp.mjs')], { env: { ...process.env, MRMAK_CHROME_PIPE: process.platform === 'win32' ? '\\\\.\\pipe\\mrmak-test-none' : '/tmp/mrmak-test-none', MRMAK_CHROME_DIR: temp() }, stdio: ['pipe', 'pipe', 'inherit'] });
  const replies = [];
  let buffer = '', wake = () => {};
  mcp.stdout.on('data', chunk => { buffer += chunk; let i; while ((i = buffer.indexOf('\n')) >= 0) { replies.push(JSON.parse(buffer.slice(0, i))); buffer = buffer.slice(i + 1); wake(); } });
  const next = () => replies.length ? Promise.resolve(replies.shift()) : new Promise(resolve => { wake = () => resolve(replies.shift()); });
  mcp.stdin.write(`${JSON.stringify({ jsonrpc: '2.0', id: 1, method: 'initialize', params: { protocolVersion: '2025-06-18' } })}\n`);
  assert.equal((await next()).result.protocolVersion, '2025-06-18');
  mcp.stdin.write(`${JSON.stringify({ jsonrpc: '2.0', id: 2, method: 'tools/list' })}\n`);
  const { tools } = (await next()).result;
  assert.ok(tools.some(tool => tool.name === 'chrome_open'));
  for (const tool of tools) assert.equal(tool.inputSchema.type, 'object');
  mcp.stdin.end();
});
