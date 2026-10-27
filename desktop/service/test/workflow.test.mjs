import test from 'node:test';
import assert from 'node:assert/strict';
import { EventEmitter } from 'node:events';
import { mkdtemp, mkdir, readFile, writeFile, stat } from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { Sessions } from '../sessions.mjs';
import { transcriptContext } from '../mobile-transcript.mjs';
import { checkProjectCard, scaffoldProjectCard, TODO_MARKER } from '../project-card.mjs';
import { ApiKeys } from '../api-keys.mjs';
import { WorkGuard, guardElapsed } from '../work-guard.mjs';
import { briefPrompt, previousChat, writeDigest } from '../chat-digest.mjs';
import { initialPromptArgument, terminalCommand } from '../agents.mjs';
import { Workspace } from '../workspace.mjs';

const temp = prefix => mkdtemp(path.join(os.tmpdir(), prefix));

test('context usage comes from Codex token counts and Claude reply usage', () => {
  const codex = [{ type: 'event_msg', payload: { type: 'token_count', info: { last_token_usage: { total_tokens: 191000 }, model_context_window: 272000 } } }];
  assert.deepEqual(transcriptContext(codex, 'codex'), { used: 191000, window: 272000, percent: 70 });
  const reply = (input, read) => ({ type: 'assistant', message: { model: 'claude-opus-5-5', usage: { input_tokens: input, cache_read_input_tokens: read, cache_creation_input_tokens: 0, output_tokens: 1000 } } });
  assert.deepEqual(transcriptContext([reply(10, 100000), reply(10, 139000)], 'claude'), { used: 140010, window: 200000, percent: 70 });
  // A reply past 200K means a 1M window; the setting overrides the guess.
  assert.equal(transcriptContext([reply(10, 300000), reply(10, 100000)], 'claude').window, 1000000);
  assert.equal(transcriptContext([reply(10, 100000)], 'claude', 1000000).percent, 10);
  assert.equal(transcriptContext([{ type: 'assistant', isSidechain: true, message: { usage: { input_tokens: 5 } } }], 'claude'), null);
  assert.equal(transcriptContext([], 'opencode'), null);
});

test('a project card gets all five documents and reports what is missing or unfinished', async () => {
  const repo = await temp('mrmak-card-');
  await mkdir(path.join(repo, 'workspace'), { recursive: true });
  await writeFile(path.join(repo, 'workspace', 'workspace.json'), JSON.stringify({ entities: [{ id: 'old', title: 'Old', type: 'group', category: 'project', created: '2026-10-01', folder: 'old', steps: [{ name: 'GDD', path: 'index.html' }, { name: 'Map', path: 'map.html' }], defaultStep: 1, status: 'active' }] }));
  await mkdir(path.join(repo, 'workspace', 'old'));
  await writeFile(path.join(repo, 'workspace', 'old', 'index.html'), '<p>Real GDD</p>');
  await writeFile(path.join(repo, 'workspace', 'old', 'map.html'), '<p>Map</p>');
  const before = await checkProjectCard(repo, JSON.parse(await readFile(path.join(repo, 'workspace', 'workspace.json'), 'utf8')).entities[0]);
  assert.deepEqual(before.missing, ['2 · Visuals & models', '3 · Execution log', '5 · Execution plan']);

  const { created, entity, check } = await scaffoldProjectCard(repo, { id: 'old', chatGroup: 'Race' });
  assert.equal(created, false);
  assert.deepEqual(entity.steps.map(step => step.path), ['index.html', 'visuals.html', 'execution-log.md', 'map.html', 'execution-plan.md']);
  assert.equal(entity.steps[entity.defaultStep].path, 'map.html', 'the default tab stays the same tab');
  assert.equal(entity.chatGroup, 'Race');
  assert.equal(await readFile(path.join(repo, 'workspace', 'old', 'index.html'), 'utf8'), '<p>Real GDD</p>', 'existing files are kept');
  assert.deepEqual(check.missing, []);
  assert.ok(check.unfinished.includes('2 · Visuals & models') && check.unfinished.includes('5 · Execution plan'));
  assert.ok(check.plan.total > 0 && check.plan.done === 0 && check.plan.next === 'GDD');

  const fresh = await scaffoldProjectCard(repo, { title: 'War Game' });
  assert.equal(fresh.created, true);
  assert.equal(fresh.entity.steps.length, 5);
  const visuals = await readFile(path.join(repo, 'workspace', fresh.entity.folder, 'visuals.html'), 'utf8');
  assert.match(visuals, /data-mak-report="document"/);
  await writeFile(path.join(repo, 'workspace', fresh.entity.folder, 'visuals.html'), visuals.replace(TODO_MARKER, 'done'));
  assert.ok((await checkProjectCard(repo, fresh.entity)).unfinished.includes('2 · Visuals & models (no images yet)'), 'visuals need real images');
});

test('API keys are written to .env without showing their values', async () => {
  const repo = await temp('mrmak-keys-');
  await writeFile(path.join(repo, '.env'), '# keep me\nOTHER=1\nELEVENLABS_API_KEY=old\n');
  const keys = new ApiKeys(repo);
  const saved = await keys.set('ELEVENLABS_API_KEY', 'sk_abcdefgh1234');
  assert.deepEqual([saved.configured, saved.hint], [true, '••••1234']);
  await keys.set('ROBLOX_CREATOR_ID', '42');
  assert.equal(await readFile(path.join(repo, '.env'), 'utf8'), '# keep me\nOTHER=1\nELEVENLABS_API_KEY=sk_abcdefgh1234\nROBLOX_CREATOR_ID=42\n');
  await keys.set('ELEVENLABS_API_KEY', '');
  assert.equal((await keys.list()).find(item => item.name === 'ELEVENLABS_API_KEY').configured, false);
  await assert.rejects(keys.set('PATH', 'x'), /listed keys/);
  await assert.rejects(keys.set('ROBLOX_CREATOR_ID', 'abc'), /numeric/);
  await assert.rejects(keys.set('FAL_KEY', 'a\nB=c'), /one line/);
  assert.ok(!JSON.stringify(await keys.list()).includes('sk_abcdefgh'));
});

test('deleting a group with its chats removes them from Mr. Mak and keeps the folders', async () => {
  const repo = await temp('mrmak-purge-');
  const state = path.join(repo, '.mrmak');
  const sessions = await new Sessions(repo, state).init();
  const removed = [];
  sessions.on('removed', ({ id }) => removed.push(id));
  try {
    for (const [id, group, open] of [['a', 'Race', true], ['b', 'Race', false], ['c', null, true]]) sessions.items.set(id, sessions.make({ id, name: id, agent: 'codex', cwd: repo, group, open, status: 'stopped', createdAt: '2026-10-27', updatedAt: '2026-10-27', cols: 80, rows: 25 }));
    await sessions.persist();
    await writeFile(path.join(state, 'screen-a.json'), '{}');
    assert.deepEqual(await sessions.deleteGroup('Race', { chats: true }), { removed: 2, deleted: ['a', 'b'] });
    assert.deepEqual(sessions.list().map(item => item.id), ['c']);
    assert.deepEqual(removed, ['a', 'b']);
    assert.equal(await stat(path.join(state, 'screen-a.json')).catch(() => null), null);
    assert.deepEqual(JSON.parse(await readFile(path.join(state, 'sessions.json'), 'utf8')).map(item => item.id), ['c']);
    assert.ok((await stat(repo)).isDirectory(), 'the project folder stays');
  } finally { await sessions.close(); }
});

test('a workspace card links one chat group; rename and delete follow it', async () => {
  const repo = await temp('mrmak-link-');
  await mkdir(path.join(repo, 'workspace'));
  await writeFile(path.join(repo, 'workspace', 'workspace.json'), JSON.stringify({ entities: [{ id: 'race', title: 'Race', folder: 'race', steps: [], status: 'active' }, { id: 'other', title: 'Other', folder: 'other', steps: [], status: 'active', chatGroup: 'lomba mobil' }] }));
  const workspace = new Workspace(repo);
  assert.equal((await workspace.update('race', { chatGroup: 'Lomba Mobil' })).chatGroup, 'Lomba Mobil');
  assert.equal((await workspace.cardForGroup('lomba mobil')).id, 'race');
  assert.equal(JSON.parse(await readFile(path.join(repo, 'workspace', 'workspace.json'), 'utf8')).entities[1].chatGroup, undefined, 'one group opens one card');
  await workspace.relinkGroup('Lomba Mobil', 'Race Team');
  assert.equal((await workspace.cardForGroup('Race Team')).id, 'race');
  await workspace.relinkGroup('Race Team', null);
  assert.equal(await workspace.cardForGroup('Race Team'), null);
  await assert.rejects(workspace.update('race', { chatGroup: 7 }), /chat group/);
});

test('a new chat reads a bounded digest of the previous chat in its group', async () => {
  const repo = await temp('mrmak-digest-');
  const list = [
    { id: 'old', agent: 'claude', name: 'Race · map', nativeId: 'n1', hasConversation: true, group: 'Race', cwd: repo, updatedAt: '2026-10-26' },
    { id: 'newer', agent: 'codex', name: 'Other', nativeId: 'n2', hasConversation: true, group: null, cwd: repo, updatedAt: '2026-10-27' },
    { id: 'shell', agent: 'shell', name: 'Shell', group: 'Race', cwd: repo, updatedAt: '2026-10-28' },
  ];
  assert.equal(previousChat(list, { group: 'Race', cwd: repo }).id, 'old');
  assert.equal(previousChat(list, { group: null, cwd: repo }).id, 'newer');
  assert.equal(previousChat(list, { group: 'Nobody', cwd: '/elsewhere' }), null);
  const messages = [{ role: 'user', text: 'Build the track' }, { role: 'assistant', text: 'x'.repeat(5000) }, { role: 'system', text: 'Compacted' }];
  const file = await writeDigest({ repo, session: list[0], transcripts: { read: async () => ({ supported: true, messages }) }, card: { folder: 'workspace/race', plan: { path: 'workspace/race/execution-plan.md' }, log: 'workspace/race/execution-log.md' } });
  const digest = await readFile(file, 'utf8');
  assert.match(digest, /# Previous chat: Race · map/);
  assert.match(digest, /Build the track/);
  assert.match(digest, /…\[cut\]/);
  assert.doesNotMatch(digest, /Compacted/);
  const prompt = briefPrompt({ digest: file, previous: list[0], card: { plan: { path: 'workspace/race/execution-plan.md' } }, repo });
  assert.equal(initialPromptArgument(prompt), prompt, 'the brief is a valid first-message argument');
  assert.match(prompt, /do not explore or read other files/);
});

test('Claude in Chrome is a flag before the variadic --add-dir', async () => {
  const bin = await temp('mrmak-chrome-');
  await writeFile(path.join(bin, process.platform === 'win32' ? 'claude.exe' : 'claude'), '', { mode: 0o755 });
  const previous = process.env.PATH;
  process.env.PATH = bin;
  try {
    const args = terminalCommand('claude', { nativeId: '019a0000-1111-4222-8333-444455556666', chrome: true, readDir: bin }).args;
    assert.deepEqual(args.slice(-3), ['--chrome', '--add-dir', bin]);
    assert.ok(!terminalCommand('claude', { nativeId: '019a0000-1111-4222-8333-444455556666' }).args.includes('--chrome'));
  } finally { process.env.PATH = previous; }
});

function guardFixture({ reply = 'Finished the menu.', context = null, prompt = null } = {}) {
  const sessions = new EventEmitter(), inputs = [], attended = [], notices = [], handoffStarts = [];
  const session = { id: 'g', agent: 'claude', name: 'Race', cwd: '/p', status: 'running', activity: 'idle', completionVersion: 1, process: {}, workGuard: null, lastOutputAt: null, lastInputAt: null };
  sessions.items = new Map([['g', session]]);
  sessions.get = () => session;
  sessions.changed = () => {};
  sessions.input = (id, text) => inputs.push(text);
  sessions.attend = (id, reason) => attended.push(reason);
  sessions.read = async () => ({ screen: prompt || 'Done.' });
  sessions.on('notice', notice => notices.push(notice.text));
  const handoffs = { state: () => null, start: (id, options) => handoffStarts.push(options) };
  const transcripts = { read: async () => ({ messages: [{ role: 'assistant', text: reply }], context }) };
  const card = async () => ({ folder: 'workspace/race', missing: [], unfinished: ['2 · Visuals & models (no images yet)'], plan: { path: 'workspace/race/execution-plan.md', done: 3, total: 10, next: 'Lap timer' }, log: 'workspace/race/execution-log.md' });
  const guard = new WorkGuard({ repo: '/repo', sessions, transcripts, handoffs, settings: () => ({ autoHandoffPercent: 70 }), card });
  return { guard, session, inputs, attended, notices, handoffStarts };
}

test('the work guard tells an agent that stops early to continue with the plan', async () => {
  const { guard, session, inputs } = guardFixture();
  guard.set('g', 120, { active: true });
  await guard.decide('g', 'completed');
  assert.equal(inputs.length, 1);
  assert.match(inputs[0], /0 of 120 minutes worked/);
  assert.match(inputs[0], /Next unchecked item: Lap timer/);
  assert.match(inputs[0], /no images yet/);
  assert.match(inputs[0], /BLOCKED:/);
  assert.equal(session.workGuard.nudges, 1);
  // Time reached: the guard finishes instead of nudging.
  session.workGuard.workedMs = 121 * 60000;
  await guard.decide('g', 'completed');
  assert.equal(session.workGuard.status, 'done');
  assert.equal(inputs.length, 1);
});

test('the work guard stops on BLOCKED, waits for an open prompt and stays armed through the brief', async () => {
  const blocked = guardFixture({ reply: 'BLOCKED: Hunyuan 3D shows no credits left.' });
  blocked.guard.set('g', 180, { active: true });
  await blocked.guard.decide('g', 'completed');
  assert.equal(blocked.session.workGuard.status, 'blocked');
  assert.match(blocked.attended[0], /no credits/);
  assert.equal(blocked.inputs.length, 0);

  const asking = guardFixture({ prompt: 'Allow this edit?\n❯ 1. Yes\n  2. No' });
  asking.guard.set('g', 60, { active: true });
  await asking.guard.decide('g', 'completed');
  assert.equal(asking.inputs.length, 0, 'a permission prompt is the user\'s to answer');

  const brief = guardFixture();
  brief.guard.set('g', 120, { brief: true });
  assert.equal(brief.session.workGuard.status, 'armed');
  await brief.guard.decide('g', 'completed');
  assert.deepEqual([brief.session.workGuard.status, brief.session.workGuard.brief, brief.inputs.length], ['armed', false, 0]);
  assert.equal(guardElapsed(brief.session.workGuard), 0, 'the brief does not count as work');
});

test('a nearly full context hands the chat over with the remaining work time', async () => {
  const { guard, session, handoffStarts, inputs } = guardFixture({ context: { used: 150000, window: 200000, percent: 75 } });
  guard.set('g', 180, { active: true, workedMs: 60 * 60000 });
  await guard.decide('g', 'completed');
  assert.deepEqual(handoffStarts, [{ carry: { minutes: 120, active: true } }]);
  assert.equal(session.workGuard.status, 'handed-off');
  assert.equal(inputs.length, 0);
});
