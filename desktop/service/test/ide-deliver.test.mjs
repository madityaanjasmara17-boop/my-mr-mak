import test from 'node:test';
import assert from 'node:assert/strict';
import { createRequire } from 'node:module';
import { mkdir, mkdtemp, writeFile } from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';

const { conversationFolders, conversationStarted, deliverBrief } = createRequire(import.meta.url)('../ide-extension/deliver.js');
const wait = () => Promise.resolve();

test('the brief is sent again until the agent starts a conversation', async () => {
  let sends = 0;
  // The panel drops the first two sends; the conversation appears after the third.
  const started = () => sends >= 3;
  assert.equal(await deliverBrief({ send: () => { sends++; }, started, wait, first: 0, every: 3000, until: 60000 }), true);
  assert.equal(sends, 3);
});

test('a conversation the user started stops the sends; a panel that never answers gives up', async () => {
  let sends = 0;
  assert.equal(await deliverBrief({ send: () => { sends++; }, started: () => true, wait, first: 0 }), true);
  assert.equal(sends, 0);
  assert.equal(await deliverBrief({ send: () => { sends++; }, started: () => false, wait, first: 5000, every: 5000, until: 20000 }), false);
  assert.equal(sends, 3);
});

test('without a conversation store the brief is sent once', async () => {
  let sends = 0;
  assert.equal(await deliverBrief({ send: () => { sends++; }, started: null, wait }), null);
  assert.equal(sends, 1);
});

test('a new conversation entry counts, its database side files do not', async () => {
  const home = await mkdtemp(path.join(os.tmpdir(), 'mrmak-deliver-'));
  const [conversations, brain] = conversationFolders(home);
  assert.equal(conversationStarted([conversations, brain]), null);
  await mkdir(conversations, { recursive: true });
  await writeFile(path.join(conversations, 'old.db'), '');
  const started = conversationStarted([conversations, brain]);
  assert.equal(started(), false);
  await writeFile(path.join(conversations, 'old.db-wal'), '');
  assert.equal(started(), false);
  await writeFile(path.join(conversations, 'new.db'), '');
  assert.equal(started(), true);
});
