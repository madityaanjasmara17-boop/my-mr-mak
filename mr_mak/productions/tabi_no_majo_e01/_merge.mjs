// Merge the extra scenes into the Episode 1 konte, renumber the cuts in film order,
// and tune a few holds so the episode lands on exactly 21:00 (1260 s).
// Run: node mr_mak/productions/tabi_no_majo_e01/_merge.mjs
import { readFile, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const dir = path.dirname(fileURLToPath(import.meta.url));
const kontePath = path.join(dir, 'konte.json');
const extraPath = path.join(dir, '_extra_scenes.json');

const konte = JSON.parse(await readFile(kontePath, 'utf8'));
const extra = JSON.parse(await readFile(extraPath, 'utf8'));

// rooms
Object.assign(konte.rooms, extra.rooms);

// seconds tuning, keyed by the cut ids used while writing (before renumbering)
const tune = {
  X025: 12, C059: 11, C143: 11, C074: 12, C098: 8,
  C122: 10, X065: 12, C043: 11, C020: 11, X064: 8, C010: 8,
};

const scenes = [];
for (const scene of konte.scenes) {
  scenes.push(scene);
  for (const ex of extra.scenes) {
    if (ex.insertAfter === scene.id) {
      const { insertAfter, ...rest } = ex;
      scenes.push(rest);
    }
  }
}

let n = 0;
let total = 0;
for (const scene of scenes) {
  for (const cut of scene.cuts) {
    n += 1;
    const key = cut.id;
    if (Object.prototype.hasOwnProperty.call(tune, key)) cut.seconds = tune[key];
    cut.id = `C${String(n).padStart(3, '0')}`;
    total += cut.seconds;
  }
}

konte.scenes = scenes;
await writeFile(kontePath, JSON.stringify(konte, null, 2) + '\n', 'utf8');
console.log(`scenes ${scenes.length}, cuts ${n}, total ${total} s (${Math.floor(total / 60)}:${String(total % 60).padStart(2, '0')}), avg ${(total / n).toFixed(1)} s`);
