import { readFile, writeFile } from 'node:fs/promises';
const p = 'mr_mak/productions/tabi_no_majo_e01/konte.json';
const k = JSON.parse(await readFile(p, 'utf8'));
const sceneById = (id) => k.scenes.find((s) => s.id === id);
const cutById = (id) => {
  for (const s of k.scenes) {
    const i = s.cuts.findIndex((c) => c.id === id);
    if (i >= 0) return { scene: s, index: i, cut: s.cuts[i] };
  }
  return null;
};

// 1. S03B needs Fio staged
const s03b = sceneById('S03B');
s03b.staging.fio = { location: [1.4, 0.2], facing: 270 };
s03b.staging.hero = { location: [-1, 0.4], facing: 0 };

// 2. split the three 15 s cuts into two shots each (camera must change in under 15 s)
const splits = {
  C086: { size: 'LS', angle: 'low', purpose: 'closer: the still sails, and the silence around them', action: 'Low angle up the dead sails; the canvas hangs slack instead of snapping', sfx: 'wind, slack canvas' },
  C099: { size: 'MS', angle: 'high', purpose: 'the sleeper seen from above: she has no roof', action: 'Elia asleep sitting up, the white ash of the fire beside her boot', sfx: 'dawn birds, wind' },
  C208: { size: 'CU', angle: 'high', purpose: 'the record on her chest: the only thing that stayed awake', action: 'The open notebook rising and falling with her breath, the pencil still in the gutter', sfx: 'wind, mill, a far bell' },
};
for (const [id, spec] of Object.entries(splits)) {
  const hit = cutById(id);
  if (!hit) continue;
  const first = hit.cut;
  first.seconds = 8;
  const second = {
    ...JSON.parse(JSON.stringify(first)),
    id: `${id}B`,
    seconds: 7,
    size: spec.size,
    angle: spec.angle,
    move: 'fix',
    devices: [],
    purpose: spec.purpose,
    action: spec.action,
    sfx: spec.sfx,
  };
  delete second.dialogue;
  hit.scene.cuts.splice(hit.index + 1, 0, second);
}

// 3. jump cuts: change the angle of the second of the pair
const c040 = cutById('C040');
if (c040) { c040.cut.angle = 'low'; c040.cut.purpose = 'low angle on the hourglass: it is already heavier than it looks'; }
const c171 = cutById('C171');
if (c171) { c171.cut.angle = 'high'; c171.cut.size = 'CU'; c171.cut.purpose = 'from above: she is being watched by her own record'; }

// 4. S02 has too many pillow shots: keep two, make the others plain establishing shots
const s02 = sceneById('S02');
let seen = 0;
for (const cut of s02.cuts) {
  if ((cut.devices ?? []).includes('pillow_shot')) {
    seen += 1;
    if (seen > 2) cut.devices = cut.devices.filter((d) => d !== 'pillow_shot');
  }
}

// 5. beats: give the short scenes a kyu, and establish S04A on space
for (const [sceneId, indexes] of Object.entries({ S01B: [10, 11], S02: [-2, -1], S03: [-2, -1] })) {
  const scene = sceneById(sceneId);
  for (const i of indexes) {
    const cut = scene.cuts.at(i);
    if (cut) cut.beat = 'kyu';
  }
}
const s04a = sceneById('S04A');
if (s04a) {
  s04a.cuts[0].size = 'LS';
  s04a.cuts[0].purpose = 'establish the platform and the drop before the failed spell';
  s04a.cuts[3].seconds = 2;
  s04a.cuts[7].seconds = 10;
}

// renumber in film order and check the total
let n = 0;
let total = 0;
for (const scene of k.scenes) {
  for (const cut of scene.cuts) {
    cut.id = `C${String(++n).padStart(3, '0')}`;
    total += cut.seconds;
  }
}
k.scenes.find((s) => s.id === 'S03B').cuts.forEach((c) => { if (c.dialogue) c.carry = false; });
await writeFile(p, JSON.stringify(k, null, 2) + '\n', 'utf8');
console.log('cuts', n, 'total', total, 'avg', (total / n).toFixed(2));
