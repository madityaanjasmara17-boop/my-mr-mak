// Exercise the workflow controls in the real windows: a Workspace card's
// "Open group" and five-document badge, the API keys panel, and the
// IDE agents in New chat. Terminals are fakes; no user chats, keys or logins.
import assert from 'node:assert/strict';
import { mkdtemp, mkdir, readFile, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createService } from '../server.mjs';
import { launchBrowser } from './browser.mjs';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../..');
await mkdir(path.join(root, '.cache'), { recursive: true });
const repo = await mkdtemp(path.join(root, '.cache/workflow-ui-'));
const chats = [['w-0', 'Track builder', 'Lomba Mobil', true, 'claude'], ['w-1', 'Car physics', 'Lomba Mobil', false, 'codex'], ['w-2', 'Other', null, true, 'codex']].map(([id, name, group, open, agent], tabOrder) => ({
  id, name, group, tabOrder, agent, cwd: repo, nativeId: null, hasConversation: false, open, pinned: false, status: 'stopped', createdAt: '2026-10-27T08:00:00Z', updatedAt: `2026-10-27T08:0${tabOrder}:00Z`, cols: 80, rows: 24,
}));
await mkdir(path.join(repo, 'workspace', 'race'), { recursive: true });
await writeFile(path.join(repo, 'workspace/race/gdd.html'), '<p>GDD</p>');
await writeFile(path.join(repo, 'workspace/workspace.json'), JSON.stringify({ entities: [{ id: 'race', title: 'Race', description: 'Racing game', type: 'group', category: 'project', created: '2026-10-27', updated: '2026-10-27', folder: 'race', steps: [{ name: '1 · GDD', path: 'gdd.html' }], status: 'active' }] }));
await mkdir(path.join(repo, '.mrmak'));
await writeFile(path.join(repo, '.mrmak/sessions.json'), JSON.stringify(chats));
await writeFile(path.join(repo, '.env'), 'OTHER=1\n');
let service, browser;
try {
  service = await createService({ repo, uiDir: path.join(root, 'dist'), mcpOptions: { home: repo, env: {} } });
  service.sessions.launch = session => {
    session.status = 'running'; session.restoreError = null;
    session.process = { resize() {}, write() {}, onExit() { return { dispose() {} }; }, kill() { session.process = null; session.status = 'stopped'; } };
    service.sessions.changed(session);
  };
  browser = await launchBrowser();
  const page = await browser.newPage({ viewport: { width: 1280, height: 760 } });
  page.setDefaultTimeout(8000);
  const errors = []; page.on('pageerror', error => errors.push(error.message));

  // Workspace: link the card to the group, then open every chat of it.
  await page.goto(`${service.urls.workspace}#/race`);
  await page.locator('.open-group-button').waitFor();
  assert.match(await page.locator('.workflow-badge').textContent(), /1\/3 core · Game/);
  await page.locator('.open-group-button').click();
  await page.locator('.open-group-menu button', { hasText: 'Lomba Mobil' }).click();
  await page.locator('.open-group-button', { hasText: 'Open group · Lomba Mobil' }).waitFor();
  assert.equal(JSON.parse(await readFile(path.join(repo, 'workspace/workspace.json'), 'utf8')).entities[0].chatGroup, 'Lomba Mobil');
  await page.screenshot({ path: path.join(repo, 'workspace-open-group.png') });
  await page.locator('.open-group-button').click();
  await page.waitForFunction(() => true);
  for (let attempt = 0; attempt < 40 && !service.sessions.get('w-1').open; attempt++) await new Promise(resolve => setTimeout(resolve, 100));
  assert.ok(service.sessions.get('w-1').open, 'the History chat of the group is reopened');
  // The badge adds the missing documents.
  await page.locator('.workflow-badge').click();
  await page.locator('.workflow-badge', { hasText: '3/3 core' }).waitFor();
  // Change the card's type from its menu: the new type's documents are added.
  await page.locator('.open-group-more').click();
  await page.locator('.open-group-types button', { hasText: 'Animation' }).click();
  await page.locator('.workflow-badge', { hasText: 'Animation' }).waitFor();
  assert.ok((await readFile(path.join(repo, 'workspace/race/characters.html'), 'utf8')).includes('MRMAK-TODO'), 'the animation set is added');
  assert.equal(JSON.parse(await readFile(path.join(repo, 'workspace/workspace.json'), 'utf8')).entities[0].cardType, 'animation');

  // API keys: saved to .env, shown only as set.
  await page.locator('.rail-tool[aria-label="Toggle API keys"]').click();
  await page.locator('.api-key input[aria-label="ElevenLabs"]').fill('sk_test_value_9876');
  await page.locator('.api-key', { hasText: 'ElevenLabs' }).locator('button[type=submit]').click();
  await page.locator('.api-key', { hasText: 'ElevenLabs' }).locator('h3 span.set').waitFor();
  assert.match(await readFile(path.join(repo, '.env'), 'utf8'), /^ELEVENLABS_API_KEY=sk_test_value_9876$/m);
  assert.doesNotMatch(await page.content(), /sk_test_value/);
  await page.screenshot({ path: path.join(repo, 'api-keys.png') });

  // New chat offers the IDE agents; choosing one explains the chat-only window and hides CLI-only options.
  const chats = await browser.newPage({ viewport: { width: 1000, height: 640 } });
  chats.on('pageerror', error => errors.push(error.message));
  await chats.goto(service.urls.chats);
  await chats.locator('.chat-tab', { hasText: 'Track builder' }).click();
  await chats.locator('.new-chat-button').click();
  const ide = chats.locator('.agent-choice', { hasText: 'Antigravity IDE' });
  assert.equal(await ide.count(), 1);
  if (await ide.isEnabled()) {
    await ide.click();
    await chats.locator('.ide-note').waitFor();
    assert.equal(await chats.locator('.desk-check').count(), 0, 'no CLI permission bypass for an IDE chat');
    assert.match(await chats.locator('.desk-primary').textContent(), /Open in Antigravity IDE/);
    await chats.screenshot({ path: path.join(repo, 'new-ide-chat.png') });
  }

  assert.deepEqual(errors, []);
  console.log(`Workflow UI passed: Workspace link and Open group, the card's documents and card type, API keys, IDE agents in New chat. Screenshots: ${repo}`);
} finally {
  await browser?.close(); await service?.close();
}
