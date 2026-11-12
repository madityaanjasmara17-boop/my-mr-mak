import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import test from 'node:test';
import {
  KeysBlocked, classify, firstOfNextMonth, idOfKey, loadState, monthOf, pickKey, poolOf, recordExhausted,
  resetMonthly, saveState, withKey,
} from '../elevenlabs/keys.mjs';

const KEY = n => `sk_${String(n).repeat(40).slice(0, 40)}`;
const tempEnv = (extra = {}) => ({ MRMAK_ELEVENLABS_DIR: fs.mkdtempSync(path.join(os.tmpdir(), 'elevenlabs-keys-')), ...extra });
// A fake internet clock answering with this moment.
const clockAt = ms => async () => ({ headers: new Map([['date', new Date(ms).toUTCString()]]) });
const withPool = (env, keys) => saveState({ ...loadState(env), keys: keys.map(key => ({ id: idOfKey(key), key })) }, env);
const quota = () => Object.assign(new Error('Status code: 401'), {
  statusCode: 401,
  body: { detail: { status: 'quota_exceeded', message: 'This request exceeds your quota of 10000. You have 3 credits remaining, while 40 credits are required for this request.' } },
});
const quiet = () => {};

test('ElevenLabs errors are sorted by what they mean for the key', () => {
  assert.equal(classify(quota()), 'exhausted');
  assert.equal(classify({ statusCode: 401, body: { detail: { status: 'invalid_api_key', message: 'Invalid API key' } } }), 'refused');
  assert.equal(classify({ statusCode: 401, body: { detail: { status: 'detected_unusual_activity' } } }), 'refused');
  assert.equal(classify({ statusCode: 429, body: { detail: { status: 'too_many_concurrent_requests' } } }), 'busy');
  assert.equal(classify({ statusCode: 422, body: { detail: 'bad voice' } }), 'other');
  assert.equal(classify({ statusCode: 402, body: { detail: { status: 'paid_plan_required' } } }), 'other');
});

test('a used-up key is logged and the next key takes over for the same request', async () => {
  const env = tempEnv();
  withPool(env, [KEY(1), KEY(2), KEY(3)]);
  const used = [];
  const result = await withKey(async (_client, key) => {
    used.push(key.last4);
    if (key.last4 === '…1111') throw quota();
    return 'audio';
  }, { env, log: quiet, clientFor: async () => ({}), fetchImpl: clockAt(Date.UTC(2026, 10, 11, 5)) });
  assert.equal(result, 'audio');
  assert.deepEqual(used, ['…1111', '…2222']);
  const state = loadState(env);
  assert.equal(state.current, idOfKey(KEY(2)));
  assert.equal(state.exhausted.length, 1);
  assert.equal(state.exhausted[0].last4, '…1111');
  assert.equal(state.exhausted[0].month, '2026-11');
  assert.match(fs.readFileSync(path.join(env.MRMAK_ELEVENLABS_DIR, 'history.jsonl'), 'utf8'), /"event":"exhausted"/);
  assert.doesNotMatch(fs.readFileSync(path.join(env.MRMAK_ELEVENLABS_DIR, 'history.jsonl'), 'utf8'), /sk_/);
});

test('the used-up log stays for the rest of the month and is emptied on the 1st', async () => {
  const env = tempEnv();
  withPool(env, [KEY(1), KEY(2)]);
  const state = loadState(env);
  recordExhausted(state, { id: idOfKey(KEY(1)), key: KEY(1) }, new Date(2026, 10, 11).getTime(), 'quota');
  saveState(state, env);

  const late = await withKey(async (_c, key) => key.last4, { env, log: quiet, clientFor: async () => ({}), fetchImpl: clockAt(new Date(2026, 10, 30, 23, 0).getTime()) });
  assert.equal(late, '…2222');
  assert.equal(loadState(env).exhausted.length, 1);

  const first = new Date(2026, 11, 1, 0, 5).getTime();
  const s = loadState(env);
  assert.equal(resetMonthly(structuredClone(s), first).length, 1);
  await withKey(async () => 'ok', { env, log: quiet, clientFor: async () => ({}), fetchImpl: clockAt(first) });
  assert.equal(loadState(env).exhausted.length, 0);
  assert.match(fs.readFileSync(path.join(env.MRMAK_ELEVENLABS_DIR, 'history.jsonl'), 'utf8'), /"event":"reset"/);
});

test('when every key is used up the run stops with a BLOCKED line naming the 1st', async () => {
  const env = tempEnv();
  withPool(env, [KEY(1), KEY(2)]);
  await assert.rejects(
    withKey(async () => { throw quota(); }, { env, log: quiet, clientFor: async () => ({}), fetchImpl: clockAt(new Date(2026, 10, 11).getTime()) }),
    error => error instanceof KeysBlocked && /^BLOCKED: semua API key ElevenLabs habis/.test(error.message) && /1 Desember 2026/.test(error.message),
  );
  assert.equal(loadState(env).exhausted.length, 2);
});

test('a refused key is skipped and is not brought back on the 1st', async () => {
  const env = tempEnv();
  withPool(env, [KEY(1), KEY(2)]);
  const refused = Object.assign(new Error('401'), { statusCode: 401, body: { detail: { status: 'invalid_api_key', message: 'Invalid API key' } } });
  const key = await withKey(async (_c, k) => { if (k.last4 === '…1111') throw refused; return k.last4; },
    { env, log: quiet, clientFor: async () => ({}), fetchImpl: clockAt(new Date(2026, 10, 11).getTime()) });
  assert.equal(key, '…2222');
  await withKey(async () => 'ok', { env, log: quiet, clientFor: async () => ({}), fetchImpl: clockAt(new Date(2026, 11, 2).getTime()) });
  assert.equal(loadState(env).refused.length, 1);
});

test('a rate limit is retried and never logged as used up', async () => {
  const env = tempEnv();
  withPool(env, [KEY(1)]);
  let calls = 0;
  const out = await withKey(async () => {
    calls += 1;
    if (calls === 1) throw Object.assign(new Error('429'), { statusCode: 429, body: { detail: { status: 'system_busy' } } });
    return 'ok';
  }, { env, log: quiet, clientFor: async () => ({}), fetchImpl: clockAt(Date.now()) });
  assert.equal(out, 'ok');
  assert.equal(calls, 2);
  assert.equal(loadState(env).exhausted.length, 0);
});

test('the .env.local key leads the pool and duplicates are dropped', () => {
  const env = tempEnv({ ELEVENLABS_API_KEY: KEY(9) });
  const state = { ...loadState(env), keys: [{ id: idOfKey(KEY(9)), key: KEY(9) }, { id: idOfKey(KEY(1)), key: KEY(1) }] };
  const pool = poolOf(state, env);
  assert.deepEqual(pool.map(p => p.source), ['.env.local', 'pool']);
  state.current = idOfKey(KEY(1));
  assert.equal(pickKey(state, pool).key, KEY(1));
});

test('month boundaries follow the local calendar', () => {
  assert.equal(monthOf(new Date(2026, 11, 31, 23, 59).getTime()), '2026-12');
  assert.equal(firstOfNextMonth(new Date(2026, 11, 15).getTime()).getTime(), new Date(2027, 0, 1).getTime());
});
