import test from 'node:test';
import assert from 'node:assert/strict';
import { EventEmitter } from 'node:events';
import { mkdtemp, mkdir, readFile, writeFile, stat } from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { Sessions } from '../sessions.mjs';
import { transcriptContext } from '../mobile-transcript.mjs';
import { checkProjectCard, detectCardType, scaffoldProjectCard, TODO_MARKER } from '../project-card.mjs';
import { ApiKeys } from '../api-keys.mjs';
import { AutoHandoff } from '../auto-handoff.mjs';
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

test('a flexible game project card guarantees its 3 mandatory realtime core docs and preserves custom tabs', async () => {
  const repo = await temp('mrmak-card-');
  await mkdir(path.join(repo, 'workspace'), { recursive: true });
  await writeFile(path.join(repo, 'workspace', 'workspace.json'), JSON.stringify({ entities: [{ id: 'old', title: 'Old', type: 'group', category: 'project', created: '2026-10-01', folder: 'old', steps: [{ name: 'GDD', path: 'index.html' }, { name: 'Map', path: 'map.html' }], defaultStep: 1, status: 'active' }] }));
  await mkdir(path.join(repo, 'workspace', 'old'));
  await writeFile(path.join(repo, 'workspace', 'old', 'index.html'), '<p>Real GDD</p>');
  await writeFile(path.join(repo, 'workspace', 'old', 'map.html'), '<p>Map</p>');
  const before = await checkProjectCard(repo, JSON.parse(await readFile(path.join(repo, 'workspace', 'workspace.json'), 'utf8')).entities[0]);
  assert.equal(before.flexible, true);
  assert.deepEqual(before.missing, ['Execution plan', 'Execution log']);

  const { created, entity, check } = await scaffoldProjectCard(repo, { id: 'old', chatGroup: 'Race' });
  assert.equal(created, false);
  assert.deepEqual(entity.steps.map(step => step.path), ['index.html', 'map.html', 'execution-plan.md', 'execution-log.md']);
  assert.equal(entity.steps[entity.defaultStep].path, 'map.html', 'the default tab stays the same tab');
  assert.equal(entity.chatGroup, 'Race');
  assert.equal(await readFile(path.join(repo, 'workspace', 'old', 'index.html'), 'utf8'), '<p>Real GDD</p>', 'existing files are kept');
  assert.deepEqual(check.missing, []);
  assert.ok(check.unfinished.includes('Execution plan') && check.unfinished.includes('Execution log'));
  assert.ok(check.plan.total > 0 && check.plan.done === 0);

  const fresh = await scaffoldProjectCard(repo, { title: 'War Game' });
  assert.equal(fresh.created, true);
  assert.equal(fresh.entity.steps.length, 3, 'flexible game card starts only with mandatory GDD, Execution plan, and Execution log');
  assert.equal(fresh.entity.cardType, 'game');
  const gdd = await readFile(path.join(repo, 'workspace', fresh.entity.folder, 'gdd.html'), 'utf8');
  assert.match(gdd, /data-mak-report="document"/);
  const log = await readFile(path.join(repo, 'workspace', fresh.entity.folder, 'execution-log.md'), 'utf8');
  assert.match(log, /\| Time \| Duration \| Trigger \| Done \| Files \/ assets \| Checked \| Next \|/);
});

test('a card has one of three types, and the type decides its documents', async () => {
  const repo = await temp('mrmak-types-');
  await mkdir(path.join(repo, 'workspace'));

  // The user did not name a type: the first message decides it.
  assert.equal(detectCardType('buat anime novel lalu manga, 6 episode per arc'), 'animation');
  assert.equal(detectCardType('buatkan gdd game roblox horor di rumah sitaan'), 'game');
  assert.equal(detectCardType('pelajari skill blender ini, baca link yang saya kirim'), 'other');

  const series = await scaffoldProjectCard(repo, { title: 'Hujan di Menara', request: 'buat anime dari novel' });
  assert.equal(series.entity.cardType, 'animation');
  assert.deepEqual(series.entity.steps.map(step => step.path), ['characters.html', 'novel.html', 'manga.html', 'anime.html', 'series.md', 'execution-log.md', 'execution-plan.md', 'cast.html']);
  assert.deepEqual([series.check.type, series.check.label, series.check.total, series.check.done, series.check.missing.length], ['animation', 'Animation', 8, 8, 0]);
  assert.ok(series.check.unfinished.includes('1 · Characters & roles'));
  const charactersFile = path.join(repo, 'workspace', series.entity.folder, 'characters.html');
  await writeFile(charactersFile, (await readFile(charactersFile, 'utf8')).replace(TODO_MARKER, 'done'));
  assert.ok((await checkProjectCard(repo, series.entity)).unfinished.includes('1 · Characters & roles (no images yet)'), 'a character list needs images');
  const anime = await readFile(path.join(repo, 'workspace', series.entity.folder, 'anime.html'), 'utf8');
  assert.match(anime, /Episode titles|episode index/i, 'the anime tab lists arcs and episode titles before the episodes');
  const novel = await readFile(path.join(repo, 'workspace', series.entity.folder, 'novel.html'), 'utf8');
  assert.match(novel, /Arc and episode index/, 'the novel tab lists arcs and episode titles first');
  const cast = await readFile(path.join(repo, 'workspace', series.entity.folder, 'cast.html'), 'utf8');
  assert.match(cast, /first voice that character had in the first generated video/, 'the cast tab keeps each character first voice as its sample');

  const other = await scaffoldProjectCard(repo, { title: 'Belajar Blender', request: 'pelajari skill blender' });
  assert.equal(other.entity.cardType, 'other');
  assert.deepEqual(other.entity.steps.map(step => step.path), ['notes.md', 'sources.md', 'execution-log.md', 'execution-plan.md']);
  assert.deepEqual([other.check.total, other.check.done], [4, 4]);

  // An explicit type wins over the guess, and changing it adds that type's documents.
  const forced = await scaffoldProjectCard(repo, { id: 'belajar-blender', cardType: 'animation' });
  assert.equal(forced.created, false);
  assert.equal(forced.entity.cardType, 'animation');
  assert.ok(forced.entity.steps.some(step => step.path === 'novel.html'), 'the animation set is added');
  assert.ok(forced.entity.steps.some(step => step.path === 'notes.md'), 'the other tabs are kept');
  await assert.rejects(scaffoldProjectCard(repo, { id: 'belajar-blender', cardType: 'film' }), /card types/);
  const kept = await readFile(path.join(repo, 'workspace', forced.entity.folder, 'notes.md'), 'utf8');
  assert.ok(kept.includes(TODO_MARKER), 'existing files are never overwritten');
});

test('an anime gets a series card, a card per episode and one card for the voices', async () => {
  const repo = await temp('mrmak-scopes-');
  await mkdir(path.join(repo, 'workspace'));

  const series = await scaffoldProjectCard(repo, { title: 'Hoshi Yomi', cardType: 'animation', scope: 'series' });
  assert.deepEqual(series.check.scope, 'series');
  assert.equal(series.entity.steps.length, 8);

  // An episode card carries the episode itself, not the novel, the manga or the bible.
  const episode = await scaffoldProjectCard(repo, { id: 'hoshi-yomi-e03', title: 'Hoshi Yomi · Episode 03', cardType: 'animation', scope: 'episode' });
  assert.equal(episode.entity.cardType, 'animation', 'an episode stays an animation card');
  assert.deepEqual(episode.entity.steps.map(step => step.path), ['characters.html', 'anime.html', 'cast.html', 'execution-log.md', 'execution-plan.md']);
  assert.deepEqual([episode.check.total, episode.check.done, episode.check.missing.length, episode.check.scopeLabel], [5, 5, 0, 'Episode']);
  const episodeTab = await readFile(path.join(repo, 'workspace', episode.entity.folder, 'anime.html'), 'utf8');
  assert.match(episodeTab, /Episode index/, 'the episode tab opens with the episode index');
  assert.match(await readFile(path.join(repo, 'workspace', episode.entity.folder, 'execution-plan.md'), 'utf8'), /Cut list written/, 'the episode plan is about one episode, not the series');

  // The voices card carries the cast and its samples.
  const voices = await scaffoldProjectCard(repo, { id: 'hoshi-yomi-voices', title: 'Hoshi Yomi · Voices', cardType: 'animation', scope: 'voices' });
  assert.deepEqual(voices.entity.steps.map(step => step.path), ['characters.html', 'cast.html', 'execution-log.md', 'execution-plan.md']);
  assert.deepEqual([voices.check.total, voices.check.scope, voices.check.scopeLabel], [4, 'voices', 'Voices']);
  assert.match(await readFile(path.join(repo, 'workspace', voices.entity.folder, 'cast.html'), 'utf8'), /first generated video/, 'the voices tab keeps each character first voice as its sample');

  // A card made before scopes existed is a series card and keeps its documents.
  const legacy = await scaffoldProjectCard(repo, { id: 'old-anime', title: 'Old Anime', cardType: 'animation' });
  assert.equal(legacy.check.scope, 'series');
  assert.equal(legacy.entity.steps.length, 8);
  const picked = await scaffoldProjectCard(repo, { id: 'old-anime', scope: 'voices' });
  assert.equal(picked.check.scope, 'voices');
  assert.ok(picked.entity.steps.some(step => step.path === 'novel.html'), 'documents of the old scope are kept, never deleted');
  assert.ok(!picked.check.missing.length, 'only the voices documents are required');

  await assert.rejects(scaffoldProjectCard(repo, { title: 'War Game', cardType: 'game', scope: 'episode' }), /belong to animation cards/);
  await assert.rejects(scaffoldProjectCard(repo, { title: 'Anime', cardType: 'animation', scope: 'trailer' }), /animation scopes/);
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
  assert.equal(previousChat(list, { group: 'Race' }).id, 'old', 'the latest readable chat of its own group');
  assert.equal(previousChat(list, { group: ' race ' }).id, 'old', 'group names match like the tab groups do');
  assert.equal(previousChat(list, { group: null }), null, 'a chat without a group reads no chat, not the latest in its folder');
  assert.equal(previousChat(list, { group: 'Nobody' }), null, 'the first chat of a new group reads no chat');
  assert.equal(previousChat([...list, { id: 'race2', agent: 'claude', name: 'Race · cars', nativeId: 'n3', hasConversation: true, group: 'Race', cwd: repo, updatedAt: '2026-10-29' }], { group: 'Race' }).id, 'race2');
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

test('Claude Code chats start without Claude in Chrome; --add-dir stays last', async () => {
  const bin = await temp('mrmak-claude-');
  await writeFile(path.join(bin, process.platform === 'win32' ? 'claude.exe' : 'claude'), '', { mode: 0o755 });
  const previous = process.env.PATH;
  process.env.PATH = bin;
  try {
    const args = terminalCommand('claude', { nativeId: '019a0000-1111-4222-8333-444455556666', readDir: bin }).args;
    assert.deepEqual(args.slice(-2), ['--add-dir', bin]);
    assert.ok(!args.includes('--chrome'));
  } finally { process.env.PATH = previous; }
});

function handoffFixture({ reply = 'Finished the menu.', context = null } = {}) {
  const sessions = new EventEmitter(), attended = [], notices = [], handoffStarts = [];
  const session = { id: 'g', agent: 'claude', name: 'Race', cwd: '/p', status: 'running', activity: 'idle', completionVersion: 1, process: {} };
  sessions.items = new Map([['g', session]]);
  sessions.get = () => session;
  sessions.attend = (id, reason) => attended.push(reason);
  sessions.on('notice', notice => notices.push(notice.text));
  const handoffs = { state: () => null, start: id => handoffStarts.push(id) };
  const transcripts = { read: async () => ({ messages: [{ role: 'assistant', text: reply }], context }) };
  return { auto: new AutoHandoff({ sessions, transcripts, handoffs, settings: () => ({ autoHandoffPercent: 70 }) }), attended, notices, handoffStarts };
}

test('a finished turn never gets a reminder to keep working', async () => {
  const { auto, attended, notices, handoffStarts } = handoffFixture();
  await auto.decide('g');
  assert.deepEqual([attended, notices, handoffStarts], [[], [], []]);
});

test('a nearly full context hands the chat over, and BLOCKED alerts the user', async () => {
  const full = handoffFixture({ context: { used: 150000, window: 200000, percent: 75 } });
  await full.auto.decide('g');
  assert.deepEqual(full.handoffStarts, ['g']);
  assert.match(full.notices[0], /75% full/);
  const blocked = handoffFixture({ reply: 'BLOCKED: Google Flow shows no credits left.' });
  await blocked.auto.decide('g');
  assert.match(blocked.attended[0], /no credits/);
  assert.deepEqual(blocked.handoffStarts, []);
});

test('an IDE chat gets a chat-only workspace, a brief with the rules and a helper VSIX the IDE accepts', async () => {
  const { buildVsix, guiEnvironment, ideBrief, ideTerminalCommand, writeWorkspace, workspacePath, zip } = await import('../ide.mjs');
  const repo = await temp('mrmak-ide-');
  await mkdir(path.join(repo, 'processes'));
  await writeFile(path.join(repo, 'processes', 'mandatory-workflow.md'), '# Mandatory workflow\nFive documents.');
  const project = path.join(repo, 'race');
  await mkdir(project);
  const session = { id: '0123abcd-0000-4000-8000-000000000000', name: 'Race · Track', cwd: project };
  const file = await writeWorkspace({ stateDir: path.join(repo, '.mrmak'), repo, session, brief: 'Brief text' });
  assert.equal(file, workspacePath(path.join(repo, '.mrmak'), session));
  assert.match(path.basename(file), /^race-track-0123abcd\.code-workspace$/);
  const workspace = JSON.parse(await readFile(file, 'utf8'));
  assert.deepEqual(workspace.folders.map(item => item.path), [project, path.join(repo, 'inbox', 'handoffs')]);
  assert.equal(workspace.settings['mrmak.chatOnly'], true);
  assert.equal(workspace.settings['workbench.activityBar.location'], 'hidden');
  assert.equal(await readFile(workspace.settings['mrmak.briefFile'], 'utf8'), 'Brief text');
  const brief = await ideBrief({ repo, digest: 'D:/digest.md', previous: { name: 'Old chat' } });
  assert.match(brief, /digest of the previous chat "Old chat": D:\/digest\.md/);
  assert.match(brief, /BLOCKED:/);
  assert.match(brief, /Five documents/);
  const command = ideTerminalCommand({ install: { label: 'Antigravity IDE', exe: 'C:/ide.exe' }, workspaceFile: file, name: session.name, open: true });
  assert.equal(command.file, process.execPath);
  assert.ok(command.args[0].endsWith('ide-chat.mjs') && command.args.includes('--open') && command.args.includes(file));
  assert.ok(!ideTerminalCommand({ install: { label: 'x', exe: 'y' }, workspaceFile: file, name: 'n', open: false }).args.includes('--open'), 'a restored tab does not pop the IDE open');
  assert.deepEqual(Object.keys(guiEnvironment({ ELECTRON_RUN_AS_NODE: '', VSCODE_DEV: '', PATH: 'x' })), ['PATH'], 'even an empty ELECTRON_RUN_AS_NODE makes Electron run as Node');

  // The VSIX is a valid ZIP with the manifest, content types and the extension.
  const { file: vsix } = await buildVsix(path.join(repo, 'helper.vsix'));
  const data = await readFile(vsix);
  const end = data.lastIndexOf(Buffer.from([0x50, 0x4b, 0x05, 0x06]));
  assert.ok(end > 0);
  const names = [];
  for (let offset = data.readUInt32LE(end + 16); data.readUInt32LE(offset) === 0x02014b50; offset += 46 + data.readUInt16LE(offset + 28)) names.push(data.subarray(offset + 46, offset + 46 + data.readUInt16LE(offset + 28)).toString());
  assert.deepEqual(names.sort(), ['[Content_Types].xml', 'extension.vsixmanifest', 'extension/deliver.js', 'extension/extension.js', 'extension/package.json']);
  assert.equal(zip([['a.txt', 'hello']]).readUInt32LE(0), 0x04034b50);
});

test('IDE agents are listed and a coordinator message is refused for an IDE tab', async () => {
  const { inventory } = await import('../agents.mjs');
  const ids = inventory().map(item => item.id);
  assert.ok(ids.includes('antigravity-ide') && ids.includes('vscode'));
  assert.ok(inventory().filter(item => item.ide).every(item => typeof item.available === 'boolean'));
  const repo = await temp('mrmak-ide-input-');
  const sessions = await new Sessions(repo, path.join(repo, '.mrmak')).init();
  try {
    sessions.items.set('i', sessions.make({ id: 'i', name: 'IDE', agent: 'antigravity-ide', cwd: repo, open: true, status: 'running', createdAt: '2026-10-28', updatedAt: '2026-10-28', cols: 80, rows: 24 }));
    sessions.get('i').process = { write() {} };
    assert.throws(() => sessions.input('i', 'hello', { coordinator: true, submit: true }), /runs in the IDE/);
    sessions.input('i', '\r');
    assert.ok(!sessions.get('i').hasConversation, 'pressing Enter to reopen the IDE is not a conversation to resume');
  } finally { sessions.get('i').process = null; await sessions.close(); }
});

test('Switch to IDE continues a terminal chat as an IDE chat in the same folder and group', async t => {
  const { ideInstall } = await import('../ide.mjs');
  if (!ideInstall('antigravity-ide')) { t.skip('Antigravity IDE is not installed'); return; }
  const { createService } = await import('../server.mjs');
  const repo = await temp('mrmak-to-ide-');
  await mkdir(path.join(repo, 'workspace'));
  await writeFile(path.join(repo, 'workspace', 'workspace.json'), '{"entities":[]}');
  await mkdir(path.join(repo, '.mrmak'));
  await writeFile(path.join(repo, '.mrmak', 'sessions.json'), JSON.stringify([{ id: 'cli', name: 'Parasite Build', agent: 'antigravity', cwd: repo, group: 'Parasite', open: true, pinned: false, status: 'stopped', createdAt: '2026-10-28', updatedAt: '2026-10-28', cols: 80, rows: 24, tabOrder: 0 }]));
  const service = await createService({ repo, uiDir: path.join(repo, 'ui'), mcpOptions: { home: repo, env: {} } });
  const launched = [];
  service.sessions.launch = async session => { launched.push(session.agent); session.status = 'running'; session.process = { write() {}, resize() {}, kill() { session.process = null; }, onExit() { return { dispose() {} }; } }; service.sessions.changed(session); };
  try {
    const response = await fetch(`${service.origin}/api/sessions/cli/switch`, { method: 'POST', headers: { Authorization: `Bearer ${service.token}`, 'Content-Type': 'application/json' }, body: '{}' });
    const next = await response.json();
    assert.equal(response.status, 200, JSON.stringify(next));
    assert.deepEqual([next.agent, next.group, next.cwd, next.name], ['antigravity-ide', 'Parasite', repo, 'Parasite Build · IDE']);
    assert.equal(service.sessions.get('cli').open, false, 'the terminal tab is closed and kept in History');
    assert.deepEqual(launched, ['antigravity-ide']);
  } finally { await service.close(); }
});

test('saved Claude Code IDE and Claude app chats reopen as Claude Code chats', async () => {
  const stateDir = await temp('mrmak-removed-agents-');
  const base = { cwd: stateDir, open: false, createdAt: '2026-10-29T00:00:00Z', hasConversation: true };
  await writeFile(path.join(stateDir, 'sessions.json'), JSON.stringify([
    { ...base, id: 'aaaaaaaa-0000-4000-8000-000000000001', name: 'Race', agent: 'claude-ide', nativeId: 'bbbbbbbb-0000-4000-8000-000000000001' },
    { ...base, id: 'aaaaaaaa-0000-4000-8000-000000000002', name: 'App', agent: 'claude-desktop', nativeId: null },
  ]));
  const sessions = await new Sessions(stateDir, stateDir).init();
  try {
    const [ide, app] = ['aaaaaaaa-0000-4000-8000-000000000001', 'aaaaaaaa-0000-4000-8000-000000000002'].map(id => sessions.get(id));
    assert.deepEqual([ide.agent, ide.nativeId, ide.hasConversation], ['claude', 'bbbbbbbb-0000-4000-8000-000000000001', false], 'the IDE chat keeps its Claude Code conversation id');
    assert.equal(app.agent, 'claude');
    assert.match(app.nativeId, /^[0-9a-f-]{36}$/);
    const { inventory } = await import('../agents.mjs');
    assert.ok(!inventory().some(item => ['claude-ide', 'claude-desktop'].includes(item.id)));
  } finally { await sessions.close(); }
});
