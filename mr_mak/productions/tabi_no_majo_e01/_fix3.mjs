import { readFile, writeFile } from 'node:fs/promises';
const p = 'mr_mak/productions/tabi_no_majo_e01/konte.json';
const k = JSON.parse(await readFile(p, 'utf8'));
const cuts = k.scenes.flatMap((s) => s.cuts);

const c202 = cuts.find((c) => c.id === 'C202');
if (c202) { c202.size = 'CU'; c202.angle = 'eye'; }

let total = cuts.reduce((a, c) => a + c.seconds, 0);
const delta = total - 1260;
const first = cuts[0];
if (delta !== 0) first.seconds = Math.max(2, Math.min(14, first.seconds - delta));
total = cuts.reduce((a, c) => a + c.seconds, 0);
console.log('cuts', cuts.length, 'total', total, 'first cut', first.seconds + 's');
await writeFile(p, JSON.stringify(k, null, 2) + '\n', 'utf8');
