import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdtemp, mkdir, readFile, readdir, rm, writeFile } from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { saveJson } from '../util.mjs';
import { Sessions } from '../sessions.mjs';
import { describeScreen } from '../session-recovery.mjs';
import { Workspace } from '../workspace.mjs';

const ids = { a: '11111111-1111-4111-8111-111111111111', b: '22222222-2222-4222-8222-222222222222', c: '33333333-3333-4333-8333-333333333333' };
async function directory(t) {
  const root = await mkdtemp(path.join(os.tmpdir(), 'mrmak-recovery-'));
  t.after(() => rm(root, { recursive: true, force: true }));
  return root;
}
async function open(t, root) {
  const sessions = await new Sessions(root, root).init();
  clearInterval(sessions.timer);
  t.after(() => { for (const session of sessions.items.values()) session.terminal?.dispose(); });
  return sessions;
}
const entry = (id, name) => ({ id, name, agent: 'shell', cwd: os.tmpdir(), open: false, createdAt: '2026-11-01T00:00:00.000Z' });

test('History saves keep a backup that survives a damaged sessions.json', async t => {
  const root = await directory(t);
  const sessions = await open(t, root);
  sessions.items.set(ids.a, sessions.make(entry(ids.a, 'Kept chat')));
  await sessions.persist();
  assert.deepEqual(JSON.parse(await readFile(path.join(root, 'sessions.json.bak'), 'utf8')).map(item => item.id), [ids.a]);
  // A forced restart can leave the replaced file full of NULs.
  await writeFile(path.join(root, 'sessions.json'), Buffer.alloc(4096));
  const reopened = await open(t, root);
  assert.equal(reopened.recovery.source, 'backup');
  assert.deepEqual(reopened.list().map(item => item.name), ['Kept chat']);
  assert.ok((await readdir(root)).some(name => /^sessions\.damaged-.*\.json$/.test(name)), 'the damaged file is kept aside');
});

test('chats whose History entry was lost come back from their saved screens', async t => {
  const root = await directory(t);
  await saveJson(path.join(root, 'sessions.json'), [entry(ids.a, 'Still listed')]);
  await saveJson(path.join(root, `screen-${ids.b}.json`), { data: 'Bertahan 100 Hari · images\r\nThis chat runs in Antigravity IDE, with only the agent chat on screen.\r\n' });
  await saveJson(path.join(root, `screen-${ids.c}.json`), { data: '\x1b[1mResume this session with:\x1b[0m\r\nclaude --resume 44444444-4444-4444-8444-444444444444\r\n' });
  await saveJson(path.join(root, 'sessions.backup-old.json'), [{ ...entry(ids.c, 'Horror game'), agent: 'claude', group: 'Horror' }]);
  const sessions = await open(t, root);
  const list = sessions.list();
  assert.equal(sessions.recovery.recovered, 2);
  assert.deepEqual(list.find(item => item.id === ids.b) && { name: list.find(item => item.id === ids.b).name, agent: list.find(item => item.id === ids.b).agent, open: list.find(item => item.id === ids.b).open }, { name: 'Bertahan 100 Hari · images', agent: 'antigravity-ide', open: false });
  assert.deepEqual(['name', 'group', 'agent'].map(key => list.find(item => item.id === ids.c)[key]), ['Horror game', 'Horror', 'claude']);
});

test('a deleted chat leaves no files and never returns as a recovered chat', async t => {
  const root = await directory(t);
  const sessions = await open(t, root);
  sessions.items.set(ids.a, sessions.make(entry(ids.a, 'Delete me')));
  await sessions.persist();
  await mkdir(path.join(root, 'ide'), { recursive: true });
  await mkdir(path.join(root, 'antigravity'), { recursive: true });
  const leftovers = [`screen-${ids.a}.json`, `opencode-${ids.a}.json`, `antigravity/${ids.a}.log`, `ide/${ids.a}.brief.md.used`, `ide/delete-me-${ids.a.slice(0, 8)}.code-workspace`];
  for (const name of leftovers) await writeFile(path.join(root, name), '{"data":"x"}');
  await saveJson(path.join(root, 'switch-links.json'), { [ids.a]: { from: null }, [ids.b]: { from: null } });
  await sessions.purge(ids.a);
  for (const name of leftovers) await assert.rejects(readFile(path.join(root, name)), { code: 'ENOENT' }, name);
  assert.deepEqual(Object.keys(JSON.parse(await readFile(path.join(root, 'switch-links.json'), 'utf8'))), [ids.b]);
  // Even a screen Windows kept locked during the delete stays deleted.
  await saveJson(path.join(root, `screen-${ids.a}.json`), { data: 'locked copy' });
  assert.equal((await open(t, root)).list().length, 0);
});

test('screen descriptions find the agent and its native conversation', () => {
  assert.deepEqual(describeScreen('Antigravity CLI 1.5.0 | user\r\nResume with -c (or command below):\r\nagy --conversation=5cded990-0be4-4b0a-8b45-b1758ea04000\r\n'), { agent: 'antigravity', nativeId: '5cded990-0be4-4b0a-8b45-b1758ea04000' });
  assert.deepEqual(describeScreen('# Command Code v1.88.5\r\n'), { agent: 'commandcode' });
});

test('deleting a project also offers the project and asset folders its chats worked in', async t => {
  const repo = await directory(t);
  for (const folder of ['workspace/2026-10-28_parasite', 'projects/bertahan-100-hari/src', 'assets/bertahan-100-hari', 'projects/shared-game', 'projects/other']) await mkdir(path.join(repo, folder), { recursive: true });
  await writeFile(path.join(repo, 'workspace/workspace.json'), JSON.stringify({ entities: [
    { id: 'parasite', title: 'Parasite', folder: '2026-10-28_parasite', steps: [], status: 'active', chatGroup: 'Parasite' },
    { id: 'other', title: 'Other', folder: '2026-10-29_other', steps: [], status: 'active' },
  ] }));
  const plan = await new Workspace(repo).deletionPlan('parasite', {
    chatFolders: [path.join(repo, 'projects/bertahan-100-hari/src'), path.join(repo, 'projects/shared-game'), path.join(repo, 'projects/other'), repo],
    otherChatFolders: [path.join(repo, 'projects/shared-game')],
  });
  // shared-game is used by a chat outside the project; other belongs to another card.
  assert.deepEqual(plan.folders, [path.join('workspace', '2026-10-28_parasite'), path.join('projects', 'bertahan-100-hari'), path.join('assets', 'bertahan-100-hari')]);
});

test('deleting a project removes its chats, including ones in its folders or with a differently cased group', async () => {
  const { createService } = await import('../server.mjs');
  const { fileURLToPath } = await import('node:url');
  const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../..');
  await mkdir(path.join(root, '.cache'), { recursive: true });
  const repo = await mkdtemp(path.join(root, '.cache', 'project-delete-test-'));
  for (const folder of ['ui', 'workspace/2026-10-28_parasite', 'projects/bertahan-100-hari', 'projects/keep']) await mkdir(path.join(repo, folder), { recursive: true });
  await writeFile(path.join(repo, 'ui', 'index.html'), '<html>Fixture</html>');
  await writeFile(path.join(repo, 'workspace/workspace.json'), JSON.stringify({ entities: [{ id: 'parasite', title: 'Parasite', folder: '2026-10-28_parasite', steps: [], status: 'active', chatGroup: 'Bertahan dari Parasite' }] }));
  const chat = (id, name, cwd, group = null) => ({ id, name, agent: 'shell', cwd, group, open: false, createdAt: '2026-11-01T00:00:00.000Z' });
  const stateDir = path.join(repo, '.mrmak');
  await saveJson(path.join(stateDir, 'sessions.json'), [
    chat(ids.a, 'Group chat', path.join(repo, 'projects', 'bertahan-100-hari'), 'bertahan dari parasite'),
    chat(ids.b, 'Folder chat', path.join(repo, 'projects', 'bertahan-100-hari')),
    chat(ids.c, 'Other chat', path.join(repo, 'projects', 'keep')),
  ]);
  await saveJson(path.join(stateDir, 'settings.json'), { collapsedGroups: ['bertahan dari parasite', 'Other'], pinnedProjects: [path.join(repo, 'projects', 'bertahan-100-hari')] });
  for (const id of [ids.a, ids.b]) await saveJson(path.join(stateDir, `screen-${id}.json`), { data: 'old screen' });
  const service = await createService({ repo, uiDir: path.join(repo, 'ui'), stateDir });
  const headers = { Authorization: `Bearer ${service.token}`, 'Content-Type': 'application/json', Origin: service.origin };
  try {
    const plan = await (await fetch(`${service.origin}/api/workspace/entities/parasite`, { headers })).json();
    assert.equal(plan.chats, 2, JSON.stringify({ plan, list: service.sessions.list().map(item => [item.name, item.group, item.cwd]) }));
    assert.deepEqual(plan.folders, [path.join('workspace', '2026-10-28_parasite'), path.join('projects', 'bertahan-100-hari')]);
    const result = await (await fetch(`${service.origin}/api/workspace/entities/parasite`, { method: 'DELETE', headers, body: '{}' })).json();
    assert.equal(result.chats, 2);
    assert.deepEqual(service.sessions.list().map(item => item.name), ['Other chat']);
    for (const id of [ids.a, ids.b]) await assert.rejects(readFile(path.join(stateDir, `screen-${id}.json`)), { code: 'ENOENT' });
    await new Promise(resolve => setTimeout(resolve, 700));
    const settings = JSON.parse(await readFile(path.join(stateDir, 'settings.json'), 'utf8'));
    assert.deepEqual(settings.collapsedGroups, ['Other']);
    assert.deepEqual(settings.pinnedProjects, []);
  } finally { await service.close(); await rm(repo, { recursive: true, force: true }).catch(() => {}); }
});
