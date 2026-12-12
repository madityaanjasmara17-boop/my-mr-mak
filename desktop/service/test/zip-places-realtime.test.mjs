import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdir, mkdtemp, readFile, stat, writeFile } from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { deflateRawSync } from 'node:zlib';
import { readZipBuffer } from '../zip-extract.mjs';
import { importGameZip } from '../zip-import.mjs';
import { parsePlaceFromPath, parsePlaceRef } from '../places.mjs';
import { appendExecutionLog, parseLatestLogEntry, updateExecutionPlan } from '../realtime-log.mjs';
import { QuickActions } from '../quick-actions.mjs';
import { Workspace } from '../workspace.mjs';
import { createService } from '../server.mjs';

const temp = prefix => mkdtemp(path.join(os.tmpdir(), prefix));

// Minimal valid ZIP builder (supports Stored=0 and Deflate=8) for self-contained tests.
function makeZip(files, { compress = true } = {}) {
  const crcTable = new Uint32Array(256);
  for (let i = 0; i < 256; i++) {
    let c = i;
    for (let k = 0; k < 8; k++) c = (c & 1) ? (0xedb88320 ^ (c >>> 1)) : (c >>> 1);
    crcTable[i] = c >>> 0;
  }
  const crc32 = buf => {
    let c = 0xffffffff;
    for (const byte of buf) c = crcTable[(c ^ byte) & 0xff] ^ (c >>> 8);
    return (c ^ 0xffffffff) >>> 0;
  };
  const locals = [];
  const centrals = [];
  let offset = 0;
  for (const [name, raw] of files) {
    const nameBuf = Buffer.from(name, 'utf8');
    const data = Buffer.isBuffer(raw) ? raw : Buffer.from(raw, 'utf8');
    const payload = compress ? deflateRawSync(data) : data;
    const method = compress ? 8 : 0;
    const crc = crc32(data);
    const lfh = Buffer.alloc(30);
    lfh.writeUInt32LE(0x04034b50, 0);
    lfh.writeUInt16LE(20, 4);
    lfh.writeUInt16LE(0x0800, 6);
    lfh.writeUInt16LE(method, 8);
    lfh.writeUInt32LE(crc, 14);
    lfh.writeUInt32LE(payload.length, 18);
    lfh.writeUInt32LE(data.length, 22);
    lfh.writeUInt16LE(nameBuf.length, 26);
    locals.push(lfh, nameBuf, payload);

    const cdfh = Buffer.alloc(46);
    cdfh.writeUInt32LE(0x02014b50, 0);
    cdfh.writeUInt16LE(20, 4);
    cdfh.writeUInt16LE(20, 6);
    cdfh.writeUInt16LE(0x0800, 8);
    cdfh.writeUInt16LE(method, 10);
    cdfh.writeUInt32LE(crc, 16);
    cdfh.writeUInt32LE(payload.length, 20);
    cdfh.writeUInt32LE(data.length, 24);
    cdfh.writeUInt16LE(nameBuf.length, 28);
    cdfh.writeUInt32LE(offset, 42);
    centrals.push(cdfh, nameBuf);
    offset += lfh.length + nameBuf.length + payload.length;
  }
  const cdBuf = Buffer.concat(centrals);
  const eocd = Buffer.alloc(22);
  eocd.writeUInt32LE(0x06054b50, 0);
  eocd.writeUInt16LE(files.length, 8);
  eocd.writeUInt16LE(files.length, 10);
  eocd.writeUInt32LE(cdBuf.length, 12);
  eocd.writeUInt32LE(offset, 16);
  return Buffer.concat([...locals, cdBuf, eocd]);
}

test('place shorthand parser recognizes p1, P2, place 3, tempat 4, and filenames', () => {
  assert.equal(parsePlaceRef('p1'), 1);
  assert.equal(parsePlaceRef('P2'), 2);
  assert.equal(parsePlaceRef('p03'), 3);
  assert.equal(parsePlaceRef('place 4'), 4);
  assert.equal(parsePlaceRef('tempat-5'), 5);
  assert.equal(parsePlaceRef('2'), 2);
  assert.equal(parsePlaceRef('invalid'), null);
  assert.deepEqual(parsePlaceFromPath('pdfs/GDD_Place1_Lobby_Menara_Cakra.pdf'), { number: 1, code: 'p1', name: 'Lobby Menara Cakra' });
  assert.deepEqual(parsePlaceFromPath('audio/sfx/sfx_p2_panel_unlock.wav'), { number: 2, code: 'p2', name: 'panel unlock' });
  assert.deepEqual(parsePlaceFromPath('images/place2_gameplay/01_backdrop.jpg'), { number: 2, code: 'p2', name: 'gameplay' });
});

test('pure-Node ZIP reader extracts Deflate/Stored entries and rejects Zip-Slip', () => {
  const ok = makeZip([['a/hello.txt', 'world'], ['b.bin', Buffer.from([1, 2, 3])]]);
  const entries = readZipBuffer(ok);
  assert.equal(entries.length, 2);
  assert.equal(entries[0].data.toString('utf8'), 'world');
  assert.deepEqual(entries[1].data, Buffer.from([1, 2, 3]));

  const bad = makeZip([['../escape.txt', 'nope']], { compress: false });
  assert.throws(() => readZipBuffer(bad), /Unsafe path/);
});

test('importGameZip builds a unified flexible game card with Places P1/P2, visuals, audio, and realtime log', async () => {
  const repo = await temp('mrmak-zip-import-');
  await mkdir(path.join(repo, 'workspace'), { recursive: true });
  await writeFile(path.join(repo, 'workspace', 'workspace.json'), JSON.stringify({ entities: [] }));

  const bundle = makeZip([
    ['ASSET_MANIFEST.txt', '==================================\nLANTAI 10: PERMAINAN LIFT — ASSET & GDD MANIFEST\n==================================\nPlace 1 (Start Place: Lobby)\nPlace 2 (Sub-Place: Gameplay)\n'],
    ['pdfs/GDD_Place1_Lobby_Menara_Cakra.pdf', Buffer.from('%PDF-1.4\n1 0 obj<<>>endobj\n%%EOF')],
    ['pdfs/GDD_Place2_Gameplay_Menara_Sungsang.pdf', Buffer.from('%PDF-1.4\n1 0 obj<<>>endobj\n%%EOF')],
    ['images/place1_lobby/01_thumbnail_key_art.jpg', Buffer.from([0xff, 0xd8, 0xff, 0xd9])],
    ['images/place2_gameplay/08_peta_topdown_taktis.jpg', Buffer.from([0xff, 0xd8, 0xff, 0xd9])],
    ['audio/bgm/bgm_p1_lobby_menara_cakra.mp3', Buffer.from('ID3mock')],
    ['audio/sfx/sfx_p2_panel_unlock.wav', Buffer.from('RIFFmock')],
  ]);

  const result = await importGameZip(repo, { zipBuffer: bundle, zipName: 'Lantai10_Bundle.zip' });
  assert.equal(result.created, true);
  assert.equal(result.entity.title, 'Lantai 10: Permainan Lift');
  assert.equal(result.places.length, 2);
  assert.deepEqual(result.places.map(p => p.code), ['p1', 'p2']);
  assert.equal(result.counts.visuals, 2);
  assert.equal(result.counts.audio, 2);
  assert.equal(result.check.missing.length, 0);
  assert.equal(result.check.unfinished.length, 0);
  assert.ok(result.check.lastLog?.duration && result.check.lastLog.trigger === 'User');
  assert.ok((await stat(path.join(repo, result.folder, 'places/p1/gdd.pdf'))).isFile());
  assert.ok((await stat(path.join(repo, result.folder, 'places/p2/gdd.pdf'))).isFile());
  assert.ok((await stat(path.join(repo, result.assetsFolder, 'audio/bgm/bgm_p1_lobby_menara_cakra.mp3'))).isFile());

  // Realtime log & execution plan updates work immediately.
  const logRes = await appendExecutionLog(repo, result.entity.id, {
    duration: '12s',
    trigger: 'AI',
    place: 'p2',
    done: 'Tuned P2 audio table',
    files: 'places/p2/audio.html',
    checked: 'HTML checked',
    next: 'Open Studio',
  });
  assert.equal(logRes.latest.duration, '12s');
  assert.equal(logRes.latest.trigger, 'AI');
  assert.match(logRes.latest.done, /\[P2\] Tuned P2 audio table/);

  const planRes = await updateExecutionPlan(repo, result.entity.id, {
    tick: 'Read and verify full GDD',
    add: 'Test ReservedServer teleport between P1 and P2',
    phase: 'Phase 4',
  });
  assert.equal(planRes.changed, true);
  assert.ok(planRes.done >= 3);

  // QuickActions understands p1 and p2 shorthand navigation.
  const calls = [];
  const workspace = new Workspace(repo);
  const quick = await new QuickActions({
    stateDir: path.join(repo, '.mrmak'),
    workspace,
    context: () => ({ chats: [], route: `#/${result.entity.id}` }),
    execute: async (name, args) => { calls.push({ name, args }); return { ok: true }; },
    completed: () => {},
  }).init();

  const op1 = await quick.ask({ id: 'op-p2', text: 'buka p2' });
  assert.equal(op1.status, 'completed');
  assert.deepEqual(calls.at(-1), { name: 'show_workspace', args: { entityId: result.entity.id, place: 'p2' } });

  const op2 = await quick.ask({ id: 'op-p1', text: 'p1' });
  assert.equal(op2.status, 'completed');
  assert.deepEqual(calls.at(-1), { name: 'show_workspace', args: { entityId: result.entity.id, place: 'p1' } });
});

test('HTTP /api/workspace/import-zip and /api/workspace/entities/:id/log work end to end', async () => {
  const repo = await temp('mrmak-http-zip-');
  await mkdir(path.join(repo, 'workspace'), { recursive: true });
  await mkdir(path.join(repo, 'ui'), { recursive: true });
  await writeFile(path.join(repo, 'ui', 'index.html'), '<html>OK</html>');
  await writeFile(path.join(repo, 'workspace', 'workspace.json'), JSON.stringify({ entities: [] }));

  const service = await createService({ repo, uiDir: path.join(repo, 'ui'), mcpOptions: { home: repo, env: {} } });
  const zip = makeZip([
    ['pdfs/GDD_Place1_Lobby.pdf', Buffer.from('%PDF-1.4\n%%EOF')],
    ['images/place1_lobby/cover.png', Buffer.from([0x89, 0x50, 0x4e, 0x47])],
  ]);
  try {
    const res = await fetch(`${service.origin}/api/workspace/import-zip?name=Test_Game_Bundle.zip`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${service.token}`, Origin: service.origin, 'Content-Type': 'application/zip' },
      body: zip,
    });
    const imported = await res.json();
    assert.equal(res.status, 201, JSON.stringify(imported));
    assert.equal(imported.places.length, 1);
    assert.equal(imported.places[0].code, 'p1');

    const logRes = await fetch(`${service.origin}/api/workspace/entities/${encodeURIComponent(imported.entity.id)}/log`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${service.token}`, Origin: service.origin, 'Content-Type': 'application/json' },
      body: JSON.stringify({ duration: '5s', trigger: 'AI', place: 'p1', done: 'Verified HTTP log endpoint', files: 'execution-log.md', checked: '200 OK', next: 'Done' }),
    });
    const logged = await logRes.json();
    assert.equal(logRes.status, 200, JSON.stringify(logged));
    assert.equal(logged.log.latest.duration, '5s');
    const logContent = await readFile(path.join(repo, imported.folder, 'execution-log.md'), 'utf8');
    assert.ok(parseLatestLogEntry(logContent).done.includes('[P1] Verified HTTP log endpoint'));
  } finally {
    await service.close();
  }
});
