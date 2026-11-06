// Run: npm test   (uses its own data folder, renders with the bundled FFmpeg)
import test from 'node:test';
import assert from 'node:assert';
import fs from 'node:fs';
import path from 'node:path';
process.env.KLIP_DATA = path.join(import.meta.dirname, '..', 'data-test');
fs.rmSync(process.env.KLIP_DATA, { recursive: true, force: true });
const store = await import('../server/store.mjs');
const { renderFrame, exportVideo } = await import('../server/render.mjs');
const { summary } = await import('../server/summary.mjs');
const { guessLang } = await import('../server/ai/index.mjs');
const M = (f) => path.join(import.meta.dirname, 'media', f);
const OUT = path.join(import.meta.dirname, 'out'); fs.mkdirSync(OUT, { recursive: true });

test('edit, render frames, export, per-actor undo, locks, conflicts', async () => {
  store.createProject('Tes');
  const r = await store.applyBatch([{ op: 'import', paths: [M('a.mp4'), M('b.mp4'), M('c.png')] }, { op: 'add_clip', media: '$0', start: 0, dur: 3 }], 'mcp');
  const p = store.getProject();
  const [, mb, mc] = r.results[0].ids;
  await store.applyBatch([
    { op: 'add_clip', media: mb, start: 'end', transition: { type: 'wipeleft', dur: 0.8 }, animIn: { type: 'zoom-in', dur: 0.5 }, filter: { name: 'vivid' } },
    { op: 'add_clip', media: mc, start: 1, dur: 3, scale: 0.4, x: 0.3, y: -0.2, chroma: { color: '#00ff00', similarity: 0.3 }, keyframes: { rotation: [[0, 0], [3, 90]] }, animOut: { type: 'fade', dur: 0.5 } },
    { op: 'add_text', text: 'Karaoke kata demi kata', start: 3, dur: 2, textAnimIn: { type: 'karaoke' }, bg: '#000000' },
    { op: 'add_text', text: 'Mesin ketik', start: 0.5, dur: 3, textAnimIn: { type: 'typewriter', dur: 1 } },
    { op: 'split', at: 2 },
  ], 'mcp');
  // split keeps the interpolated keyframe value on both sides
  const img = Object.values(p.clips).filter((c) => c.mediaId === mc).sort((a, b) => a.start - b.start);
  assert.equal(img.length, 2); assert.ok(Math.abs(img[0].keyframes.rotation.at(-1)[1] - 23.333) < 0.01); assert.equal(img[1].keyframes.rotation[0][1], img[0].keyframes.rotation.at(-1)[1]);
  for (const t of [1.2, 2.95, 3.4]) fs.writeFileSync(path.join(OUT, `f${t}.jpg`), await renderFrame(p, t, { width: 480 }));
  const ex = await exportVideo(p, { res: 360, fps: 30, format: 'mp4', out: path.join(OUT, 'e.mp4') });
  assert.ok(fs.statSync(ex.path).size > 1000); assert.equal(ex.h, 360);
  assert.match(summary(p), /wipeleft/);
  // undo is per actor
  assert.match((await store.applyBatch([{ op: 'undo' }], 'user')).notes[0], /tidak ada/);
  assert.equal((await store.applyBatch([{ op: 'undo' }], 'mcp')).results[0].steps, 1);
  // a local-AI lock blocks other actors on that track only
  const tid = p.tracks[0].id; store.lock(['t:' + tid], 'job1', 'local-ai', 'subtitle');
  await assert.rejects(store.applyBatch([{ op: 'add_clip', media: mc, track: tid, start: 20 }], 'mcp'), /terkunci/);
  await store.applyBatch([{ op: 'add_text', text: 'boleh', start: 9 }], 'mcp'); // other tracks still editable
  store.unlock('job1');
  // stale baseRev on an item another actor changed → conflict
  const cid = Object.keys(p.clips)[0], base = p.rev;
  await store.applyBatch([{ op: 'set', id: cid, volume: 0.5 }], 'mcp');
  await assert.rejects(store.applyBatch([{ op: 'set', id: cid, volume: 0.8 }], 'user', { baseRev: base }), /konflik/);
  // failed batch rolls back completely
  const before = JSON.stringify(p.clips);
  await assert.rejects(store.applyBatch([{ op: 'set', id: cid, opacity: 0.3 }, { op: 'delete', id: 'nope' }], 'mcp'));
  assert.equal(JSON.stringify(p.clips), before);
});

test('language guess', () => {
  assert.equal(guessLang('hari ini kita akan memasak nasi goreng yang enak'), 'id');
  assert.equal(guessLang('today we are going to cook and it is fun'), 'en');
  assert.equal(guessLang('今日はご飯を作ります'), 'ja');
});
