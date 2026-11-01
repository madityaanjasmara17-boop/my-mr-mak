// Real built UI and isolated service; never mutates the user's Workspace.
import { expect } from '@playwright/test';
import assert from 'node:assert/strict';
import { mkdtemp, mkdir, writeFile, readFile, cp } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createService } from '../server.mjs';
import { localDay } from '../workspace.mjs';
import { launchBrowser } from './browser.mjs';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../..');
await mkdir(path.join(root, '.cache'), { recursive: true });
const repo = await mkdtemp(path.join(root, '.cache', 'workspace-delete-ui-'));
await mkdir(path.join(repo, 'workspace', 'game'), { recursive: true });
await mkdir(path.join(repo, 'projects', 'game'), { recursive: true });
for (const name of ['gdd', 'plan']) await writeFile(path.join(repo, 'workspace', 'game', `${name}.html`), `<h1>${name}</h1>`);
const file = path.join(repo, 'workspace', 'workspace.json');
const card = { id: 'game', title: 'Delete Me Game', description: 'A project to delete.', category: 'project', type: 'group', folder: 'game', status: 'active', created: localDay(), steps: [{ name: 'GDD', path: 'gdd.html' }, { name: 'Plan', path: 'plan.html' }], chatGroup: 'Delete Me' };
await writeFile(file, JSON.stringify({ entities: [card, { ...card, id: 'kept', title: 'Kept project', folder: 'kept', chatGroup: undefined }] }));
await cp(path.join(root, 'public', 'assets'), path.join(root, 'dist', 'assets'), { recursive: true });
const service = await createService({ repo, uiDir: path.join(root, 'dist') });
let browser;
try {
  browser = await launchBrowser();
  const page = await (await browser.newContext({ viewport: { width: 1100, height: 820 } })).newPage();
  const errors = []; page.on('pageerror', error => errors.push(error.message));
  await page.goto(`${service.urls.workspace}#/game/1`);
  const tabs = page.locator('.step-tabs');
  await expect(tabs.getByRole('tab', { name: 'Plan' })).toHaveAttribute('aria-selected', 'true');
  await tabs.locator('.step-tab-item').first().hover();
  await tabs.getByRole('button', { name: 'Delete GDD' }).click();
  await page.screenshot({ path: path.join(repo, 'tab-confirm.png') });
  await tabs.getByRole('group', { name: 'Delete GDD' }).getByRole('button', { name: 'Delete', exact: true }).click();
  await expect(tabs.getByRole('tab')).toHaveCount(1);
  await expect(tabs.getByRole('tab', { name: 'Plan' })).toHaveAttribute('aria-selected', 'true');
  assert.deepEqual(JSON.parse(await readFile(file, 'utf8')).entities[0].steps.map(step => step.name), ['Plan']);

  const menu = page.getByRole('dialog', { name: 'Card settings: Delete Me Game' });
  await page.locator('.topbar .entity-status-button').click();
  await menu.getByRole('button', { name: 'Delete project…' }).click();
  const confirm = menu.getByRole('group', { name: 'Delete Delete Me Game' });
  await expect(confirm).toContainText(path.join('workspace', 'game'));
  await expect(confirm).toContainText(path.join('projects', 'game'));
  await expect(confirm).toContainText('Delete Me');
  await page.screenshot({ path: path.join(repo, 'project-confirm.png') });
  await confirm.getByRole('button', { name: 'Delete', exact: true }).click();
  await expect(menu).toHaveCount(0);
  await expect.poll(() => new URL(page.url()).hash).toBe('');
  await expect(page.locator('.home [data-card="game"]')).toHaveCount(0);
  await expect(page.locator('.home [data-card="kept"]')).toBeVisible();
  assert.deepEqual(JSON.parse(await readFile(file, 'utf8')).entities.map(item => item.id), ['kept']);
  assert.deepEqual(errors, []);
  console.log(`Workspace deletion passed: tab delete keeps the open tab, project delete lists linked folders and group, returns home. Screenshots: ${repo}`);
} finally { await browser?.close(); await service.close(); }
