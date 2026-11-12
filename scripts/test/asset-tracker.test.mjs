import assert from 'node:assert/strict';
import test from 'node:test';
import { nextStep, parsePlan, routeOf, slugify, STAGES } from '../asset-tracker.mjs';

const stages = (over = {}) => ({ ...Object.fromEntries(STAGES.map(s => [s, 'todo'])), ...over });

test('route words map to the three tools', () => {
  assert.equal(routeOf('Hyper3D → Blender'), 'hyper3d');
  assert.equal(routeOf('Hunyuan 3D'), 'hyper3d');
  assert.equal(routeOf('Studio'), 'studio');
  assert.equal(routeOf('Blender'), 'blender');
  assert.equal(routeOf('somewhere else'), null);
});

test('plan route lines give assets, headings do not', () => {
  const plan = [
    '## Phase 3 · Grey box (Roblox Studio, no final art)',
    '- `gulungan_kaleng`, `gulungan_emas`, `galah` · Blender · simple hand props',
    '- [ ] pocong · Hyper3D → Blender · organic, cloth folds; rig and animate after',
    '- rumah warga · Studio · building the player walks into',
    '- Fix the bug · today',
  ].join('\n');
  const out = parsePlan(plan);
  assert.deepEqual(out.map(a => [a.slug, a.route]), [
    ['gulungan_kaleng', 'blender'], ['gulungan_emas', 'blender'], ['galah', 'blender'],
    ['pocong', 'hyper3d'], ['rumah_warga', 'studio'],
  ]);
});

test('slugs are plain and stable', () => {
  assert.equal(slugify('Kak Rara'), 'kak_rara');
  assert.equal(slugify('kite-bulan purnama!'), 'kite_bulan_purnama');
  assert.equal(slugify('Café'), 'cafe');
});

test('next step follows the first unfinished stage and the route', () => {
  assert.match(nextStep({ route: 'hyper3d', stages: stages() }).text, /Google Flow/);
  assert.match(nextStep({ route: 'hyper3d', stages: stages({ ref: 'done' }) }).text, /Hyper3D/);
  assert.match(nextStep({ route: 'studio', stages: stages({ ref: 'done' }) }).text, /Roblox Studio/);
  assert.match(nextStep({ route: 'blender', stages: stages({ ref: 'done', model: 'doing' }) }).text, /^In progress: .*Blender/);
  const blocked = nextStep({ route: 'blender', note: 'no credits', stages: stages({ ref: 'done', model: 'blocked' }) });
  assert.equal(blocked.blocked, true);
  assert.match(blocked.text, /no credits/);
  const all = Object.fromEntries(STAGES.map(s => [s, 'done']));
  assert.equal(nextStep({ route: 'blender', robloxId: '123456', stages: all }).stage, null);
});
