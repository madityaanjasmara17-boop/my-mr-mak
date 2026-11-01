import test from 'node:test';
import assert from 'node:assert/strict';
import { Workspace } from '../workspace.mjs';
import { mkdtemp, mkdir, readFile, writeFile } from 'node:fs/promises';
import path from 'node:path';
import os from 'node:os';

async function fixture() {
  const repo = await mkdtemp(path.join(os.tmpdir(), 'mrmak-delete-'));
  for (const folder of ['workspace/2026-11-01_game', 'workspace/2026-11-01_shared', 'projects/game', 'assets/game']) await mkdir(path.join(repo, folder), { recursive: true });
  for (const file of ['gdd.html', 'plan.md']) await writeFile(path.join(repo, 'workspace/2026-11-01_game', file), 'x');
  const steps = [{ name: 'GDD', path: 'gdd.html' }, { name: 'Plan', path: 'plan.md' }, { name: 'Plan again', path: 'plan.md?view=2' }];
  await writeFile(path.join(repo, 'workspace/workspace.json'), JSON.stringify({ entities: [
    { id: 'game', title: 'Game', description: '', type: 'group', category: 'project', created: '2026-11-01', folder: '2026-11-01_game', steps, defaultStep: 2, status: 'active', chatGroup: 'Game' },
    { id: 'one', title: 'One', description: '', type: 'group', category: 'project', created: '2026-11-01', folder: '2026-11-01_shared', steps: [], status: 'active' },
    { id: 'two', title: 'Two', description: '', type: 'group', category: 'project', created: '2026-11-01', folder: '2026-11-01_shared', steps: [], status: 'active' },
  ] }));
  return { repo, workspace: new Workspace(repo) };
}

test('deleting a project lists its own folder and same-named project and asset folders', async () => {
  const { repo, workspace } = await fixture();
  const plan = await workspace.deletionPlan('game');
  assert.deepEqual(plan.folders, [path.join('workspace', '2026-11-01_game'), path.join('projects', 'game'), path.join('assets', 'game')]);
  assert.equal(plan.chatGroup, 'Game');
  // A folder another card still uses is never offered.
  assert.deepEqual((await workspace.deletionPlan('one')).folders, []);
  await workspace.remove('game');
  const { entities } = JSON.parse(await readFile(path.join(repo, 'workspace/workspace.json'), 'utf8'));
  assert.deepEqual(entities.map(item => item.id), ['one', 'two']);
  await assert.rejects(workspace.remove('game'), /not found/);
});

test('deleting a tab keeps a file another tab opens and moves the default tab', async () => {
  const { repo, workspace } = await fixture();
  const kept = await workspace.removeStep('game', 1, 'plan.md');
  assert.equal(kept.file, null);
  assert.deepEqual(kept.steps.map(step => step.name), ['GDD', 'Plan again']);
  const { entities } = JSON.parse(await readFile(path.join(repo, 'workspace/workspace.json'), 'utf8'));
  assert.equal(entities[0].defaultStep, 1);
  const removed = await workspace.removeStep('game', 0, 'gdd.html');
  assert.equal(path.basename(removed.file), 'gdd.html');
  await assert.rejects(workspace.removeStep('game', 0, 'gdd.html'), /changed/);
});
