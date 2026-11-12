import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import test from 'node:test';
import {
  BUSY_PATTERN, CLAIM_MS, LIMIT_MS, LIMIT_PATTERN, accountOfTab, authuserInUrl, chooseForConnection, findAccount,
  isMcpTab, limitAndSwitch, loadState, makeAccount, measureOffset, nextUsable, pickCurrent, prune, recordLimit,
  refresh, refreshIfDue, saveState, switchAway,
} from '../colab-accounts.mjs';

const tempEnv = () => ({ MRMAK_COLAB_DIR: fs.mkdtempSync(path.join(os.tmpdir(), 'colab-accounts-')) });
// A fake internet clock: every source answers with this Date header.
const clockAt = ms => async () => ({ headers: new Map([['date', new Date(ms).toUTCString()]]) });
// Accounts by authuser number, as the user signs them in to AdFree Browser.
const accounts = numbers => ({ version: 2, accounts: numbers.map(n => makeAccount(n)), current: String(numbers[0]), limits: [], claims: [], clock: null });

test('an account is its authuser number', () => {
  assert.deepEqual(makeAccount('3', { now: 0 }), { id: '3', authuser: '3', email: null, addedAt: new Date(0).toISOString() });
  assert.equal(makeAccount('akun'), null);
  const state = accounts([0, 1, 3]);
  assert.equal(findAccount(state, 'authuser=3').id, '3');
  assert.equal(authuserInUrl('https://colab.research.google.com/drive/1x?authuser=3#scroll'), '3');
  assert.equal(authuserInUrl('https://colab.research.google.com/drive/1x'), '0');
  assert.equal(accountOfTab(state, { url: 'https://colab.research.google.com/notebooks/empty.ipynb?authuser=1#mcpProxyToken=a' }, null), '1');
});

test('the GPU limit message is recognised and plain output is not', () => {
  assert.match('You cannot currently connect to a GPU due to usage limits in Colab.', LIMIT_PATTERN);
  assert.match('Cannot connect to GPU backend', LIMIT_PATTERN);
  assert.match('Tidak dapat terhubung ke backend GPU', LIMIT_PATTERN);
  assert.doesNotMatch('Tesla T4, 15360 MiB, CUDA 12.2', LIMIT_PATTERN);
  assert.doesNotMatch('memory usage: 3.1 GB', LIMIT_PATTERN);
});

test('rotation goes to the next usable account and wraps around', () => {
  const state = accounts([0, 1, 3]);
  recordLimit(state, '0', 0);
  assert.equal(pickCurrent(state).id, '1');
  recordLimit(state, '1', 0);
  assert.equal(nextUsable(state, '1').id, '3');
  state.current = '3';
  recordLimit(state, '3', 0);
  assert.equal(pickCurrent(state), null);
});

test('a limit stays exactly until 24 hours have passed', () => {
  const state = accounts([0]);
  recordLimit(state, '0', 1000);
  assert.equal(prune(state, 1000 + LIMIT_MS - 1).length, 0);
  assert.equal(state.limits.length, 1);
  assert.equal(prune(state, 1000 + LIMIT_MS).length, 1);
  assert.equal(state.limits.length, 0);
});

test('expiry follows the internet clock, not the laptop clock', async () => {
  const env = tempEnv();
  const start = Date.UTC(2026, 10, 8, 10, 0, 0);
  saveState(accounts([0, 1]), env);
  const limited = await limitAndSwitch(null, { env, fetchImpl: clockAt(start) });
  assert.equal(limited.ok, true);
  assert.equal(limited.next.id, '1');
  assert.equal(limited.entry.account, '0');
  assert.ok(Math.abs(Date.parse(limited.entry.limitedAt) - start) < 2000, limited.entry.limitedAt);
  assert.equal(limited.entry.timeSource, 'internet');

  // Laptop clock unchanged, but the internet says 23 h 59 m later: still limited.
  let r = await refresh({ env, fetchImpl: clockAt(start + LIMIT_MS - 60000) });
  assert.equal(r.state.limits.length, 1);
  // One day and a bit later in real time (laptop was off): released and logged.
  r = await refresh({ env, fetchImpl: clockAt(start + LIMIT_MS + 1000) });
  assert.equal(r.released.length, 1);
  assert.equal(loadState(env).limits.length, 0);
  const history = fs.readFileSync(path.join(env.MRMAK_COLAB_DIR, 'history.jsonl'), 'utf8').trim().split('\n').map(JSON.parse);
  assert.deepEqual(history.map(h => h.event), ['limit', 'switch', 'release']);
});

test('without internet the last measured offset corrects the system clock', async () => {
  const env = tempEnv();
  const offline = async () => { throw new Error('offline'); };
  const state = accounts([0]);
  state.clock = { offsetMs: 2 * LIMIT_MS, checkedAt: new Date().toISOString(), source: 'internet' };
  recordLimit(state, '0', Date.now());
  saveState(state, env);
  const r = await refresh({ env, fetchImpl: offline });
  assert.equal(r.source, 'system clock + last internet offset');
  assert.equal(r.released.length, 1);
});

test('measureOffset takes the median of the sources', async () => {
  let n = 0;
  const skews = [10000, -5000, 30000];
  const fake = async () => ({ headers: new Map([['date', new Date(Date.now() + skews[n++]).toUTCString()]]) });
  const offset = await measureOffset({ fetchImpl: fake });
  assert.ok(Math.abs(offset - 10000) < 2000, `offset ${offset}`);
});

test('refreshIfDue does not ask the internet while no limit can be over', async () => {
  const env = tempEnv();
  const state = accounts([0]);
  recordLimit(state, '0', Date.now());
  saveState(state, env);
  let asked = false;
  const r = await refreshIfDue({ env, fetchImpl: async () => { asked = true; throw new Error('x'); } });
  assert.equal(r, null);
  assert.equal(asked, false);
});

test('an account in use is skipped for a new connection, without touching it', async () => {
  const env = tempEnv();
  const now = Date.UTC(2026, 10, 8, 12, 0, 0);
  saveState(accounts([0, 1, 3]), env);
  // The user runs their own notebook on authuser=0.
  const busy = () => new Map([['0', 'notebook Colab dengan runtime berjalan']]);
  const first = await chooseForConnection({ env, fetchImpl: clockAt(now), busy: busy() });
  assert.equal(first.chosen.id, '1');
  assert.equal(loadState(env).limits.length, 0, 'being in use is not a GPU limit');
  // A second agent a few seconds later: authuser=1 was just picked, so it gets 3.
  const second = await chooseForConnection({ env, fetchImpl: clockAt(now + 5000), busy: busy() });
  assert.equal(second.chosen.id, '3');
  // A third agent finds nothing free: blocked, and nothing is opened.
  const third = await chooseForConnection({ env, fetchImpl: clockAt(now + 6000), busy: busy() });
  assert.equal(third.chosen, null);
  assert.match(third.line, /^BLOCKED: tidak ada akun Colab yang bebas/);
  // After the 60 s hold the picks are only busy if their tabs are seen in AdFree Browser.
  const later = await chooseForConnection({ env, fetchImpl: clockAt(now + CLAIM_MS + 7000), busy: new Map([['0', 'x'], ['1', 'x']]) });
  assert.equal(later.chosen.id, '3');
});

test('after a limit the next account skips accounts in use', async () => {
  const env = tempEnv();
  saveState(accounts([0, 1, 3]), env);
  const r = await limitAndSwitch('0', { env, fetchImpl: clockAt(Date.UTC(2026, 10, 8)), busy: new Map([['1', 'x']]) });
  assert.equal(r.next.id, '3');
});

test('"too many sessions" switches away without a limit entry', async () => {
  const env = tempEnv();
  saveState(accounts([0, 1]), env);
  assert.match('You have too many active sessions', BUSY_PATTERN);
  const r = await switchAway(null, { env, fetchImpl: clockAt(Date.UTC(2026, 10, 8)), why: 'too many sessions' });
  assert.equal(r.next.id, '1');
  assert.equal(loadState(env).current, '1');
  assert.equal(loadState(env).limits.length, 0);
});

test('only colab-mcp pages count as agent tabs', () => {
  assert.equal(isMcpTab('https://colab.research.google.com/notebooks/empty.ipynb?authuser=1#mcpProxyToken=abc&mcpProxyPort=1'), true);
  assert.equal(isMcpTab('https://colab.research.google.com/drive/1AbC?authuser=1'), false);
});

test('a version-1 state named by email still loads', () => {
  const env = tempEnv();
  fs.writeFileSync(path.join(env.MRMAK_COLAB_DIR, 'accounts.json'), JSON.stringify({ version: 1, accounts: [{ email: 'a@x.com', authuser: null }], current: 'a@x.com', limits: [{ email: 'a@x.com', limitedAt: 'x', until: 'y' }] }));
  const state = loadState(env);
  assert.equal(state.accounts[0].id, 'a@x.com');
  assert.equal(state.limits[0].account, 'a@x.com');
});
