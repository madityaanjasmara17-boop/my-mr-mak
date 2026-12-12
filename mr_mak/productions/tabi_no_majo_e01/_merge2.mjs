// Insert the missing S04A scene (the failed first attempt) before S04, tune the
// holds so the episode is exactly 21:00, and renumber every cut in film order.
import { readFile, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const dir = path.dirname(fileURLToPath(import.meta.url));
const kontePath = path.join(dir, 'konte.json');
const konte = JSON.parse(await readFile(kontePath, 'utf8'));
const extra = JSON.parse(await readFile(path.join(dir, '_extra_scenes.json'), 'utf8'));

const s04a = extra.scenes.find((s) => s.id === 'S04A');
const { insertAfter, ...s04aScene } = s04a;

const scenes = [];
for (const scene of konte.scenes) {
  if (scene.id === 'S04') scenes.push(s04aScene);
  scenes.push(scene);
}

// tune by current cut id (before renumbering): +10 s on real holds
const tune = { C001: 10, C043: 13, C159: 9, C181: 10 };
let n = 0;
let total = 0;
for (const scene of scenes) {
  for (const cut of scene.cuts) {
    if (Object.prototype.hasOwnProperty.call(tune, cut.id)) cut.seconds = tune[cut.id];
    n += 1;
    cut.id = `C${String(n).padStart(3, '0')}`;
    total += cut.seconds;
  }
}
konte.scenes = scenes;
await writeFile(kontePath, JSON.stringify(konte, null, 2) + '\n', 'utf8');
console.log(`scenes ${scenes.length}, cuts ${n}, total ${total} s = ${Math.floor(total / 60)}:${String(total % 60).padStart(2, '0')}, avg ${(total / n).toFixed(2)} s`);
