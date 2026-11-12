import test from 'node:test';
import assert from 'node:assert/strict';
import { EventEmitter } from 'node:events';
import { mkdtemp, readdir, readFile, writeFile } from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { initialPromptArgument } from '../agents.mjs';
import { SwitchRequests, briefFile, parseSwitch, switchAgent, switchBrief } from '../switch.mjs';

test('a /switch line names the agent, the quoted title and the whole task', () => {
  assert.deepEqual(parseSwitch('/switch antigravity "gambar cewe" buatkan karakter cewe\nrambut putih'), { agent: 'antigravity', title: 'gambar cewe', task: 'buatkan karakter cewe\nrambut putih' });
  assert.deepEqual(parseSwitch("/switch Claude 'report' done"), { agent: 'claude', title: 'report', task: 'done' });
  assert.throws(() => parseSwitch('/switch antigravity gambar cewe'), /\/switch <agent> "<title>"/);
});

test('claude is Mr. Mak\'s Claude Code chat; gemini is the Antigravity IDE chat', () => {
  assert.equal(switchAgent('claude'), 'claude');
  assert.equal(switchAgent('Gemini'), 'antigravity-ide');
  assert.equal(switchAgent('command-code'), 'commandcode');
  assert.equal(switchAgent('cmdc'), 'commandcode');
  assert.throws(() => switchAgent('claude-ide'), /Unknown agent/);
  assert.throws(() => switchAgent('gpt'), /Unknown agent/);
});

test('a worker brief hands back to Claude only on the user\'s word; a Claude brief makes Claude the finisher', () => {
  const chatId = '11111111-2222-4333-8444-555566667777';
  const worker = switchBrief({ repo: '/repo', title: 'girl', task: 'four views', agent: 'antigravity-ide', from: { name: 'Plan', agent: 'claude' }, chatId });
  assert.match(worker, /Only when the user tells you to hand it back/);
  assert.match(worker, /scripts[\\/]switch\.mjs" claude "girl · report" --from 11111111-2222-4333-8444-555566667777 --file/);
  assert.match(worker, /BLOCKED:/);
  assert.doesNotMatch(worker, /hand back at once/);
  const claude = switchBrief({ repo: '/repo', title: 'girl · report', task: 'all done', agent: 'claude', from: null, chatId, digest: '/repo/inbox/handoffs/d.md' });
  assert.match(claude, /Only you report the final result/);
  assert.match(claude, /only when the user tells you to/);
  assert.doesNotMatch(claude, /switch\.mjs/);
  assert.match(claude, /d\.md/);
});

test('a terminal chat gets a safe one-line first message that points to the brief file', async () => {
  const repo = await mkdtemp(path.join(os.tmpdir(), 'mrmak-switch-'));
  const { file, prompt } = await briefFile(repo, 'Girl "concept"', '# Brief\n\nline two');
  assert.equal(initialPromptArgument(prompt), prompt);
  assert.ok(prompt.includes(file));
  assert.equal(await readFile(file, 'utf8'), '# Brief\n\nline two\n');
});

test('a request file opens a chat in the sender\'s group and returns a result file', async () => {
  const stateDir = await mkdtemp(path.join(os.tmpdir(), 'mrmak-switch-state-'));
  const sessions = Object.assign(new EventEmitter(), {
    items: [{ id: 'aaaaaaaa-0000-4000-8000-000000000001', name: 'Plan', agent: 'claude', cwd: stateDir, group: 'Game', hasConversation: false }],
    list() { return this.items; }, get(id) { return this.items.find(item => item.id === id); },
  });
  const opened = [];
  const switches = new SwitchRequests({
    repo: stateDir, stateDir, sessions, transcripts: null, settings: () => ({ defaultAgent: 'claude' }),
    open: async options => { const id = 'bbbbbbbb-0000-4000-8000-000000000002'; opened.push({ ...options, text: options.brief(id) }); return { id, name: options.name }; },
  });
  await switches.start();
  try {
    await writeFile(path.join(stateDir, 'switch', 'x.request.json'), JSON.stringify({ agent: 'gemini', title: 'Gambar cewé', task: 'four views', from: sessions.items[0].id }));
    await switches.scan();
    const result = JSON.parse(await readFile(path.join(stateDir, 'switch', 'x.result.json'), 'utf8'));
    assert.deepEqual(result, { ok: true, sessionId: 'bbbbbbbb-0000-4000-8000-000000000002', name: 'Gambar cewe', agent: 'antigravity-ide', from: sessions.items[0].id });
    assert.equal(opened[0].group, 'Game');
    assert.match(opened[0].text, /four views/);
    await writeFile(path.join(stateDir, 'switch', 'y.request.json'), JSON.stringify({ text: '/switch gemini nope' }));
    await switches.scan();
    assert.equal(JSON.parse(await readFile(path.join(stateDir, 'switch', 'y.result.json'), 'utf8')).ok, false);
    assert.deepEqual((await readdir(path.join(stateDir, 'switch'))).filter(name => name.endsWith('.request.json')), []);
  } finally { switches.close(); }
});
