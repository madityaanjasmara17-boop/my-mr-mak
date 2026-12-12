import { readFile, writeFile } from 'node:fs/promises';
const p = 'mr_mak/productions/tabi_no_majo_e01/konte.json';
const k = JSON.parse(await readFile(p, 'utf8'));
const scene = (id) => k.scenes.find((s) => s.id === id);
const all = () => k.scenes.flatMap((s) => s.cuts);

// land on exactly 21:00
const first = scene('S01').cuts[0];
first.seconds = 11;

// one pillow shot too many in S01
const s01Pillows = scene('S01').cuts.filter((c) => (c.devices ?? []).includes('pillow_shot'));
if (s01Pillows.length > 2) s01Pillows[2].devices = s01Pillows[2].devices.filter((d) => d !== 'pillow_shot');

// S05B: give the promise a listener cut (Fio on the ladder, hearing it)
const s05b = scene('S05B');
const fioCut = s05b.cuts.find((c) => c.id === 'C202') ?? s05b.cuts[9];
if (fioCut) {
  fioCut.subject = 'fio';
  fioCut.size = 'MCU';
  fioCut.angle = 'low';
  fioCut.view = 'single';
  fioCut.purpose = 'reaction: she hears the promise and does not turn round, so nobody sees her face';
  fioCut.action = 'Fio frozen on the ladder with one hand on the hatch, her shoulders up';
  delete fioCut.dialogue;
}

// record the conscious decisions for the solo scenes
scene('S01B').purpose = 'One private minute before she is a traveller: she chooses what to carry and what to leave. She is alone in the room, so there is no listener to cut to: by design the reaction is her own hands and the objects, not a face.';
scene('S02').purpose = 'Get her out of the building and onto the road; show that the world does not notice her leaving. Solo stretch: the only listener is the tower she is talking to, so the reaction cuts are of what she looks at, not of a face.';
scene('S02C').purpose = 'Freedom turns into fear in the dark; the thousand cities become a number she has to sleep with. Solo night: no second person exists, so the listener is the fire and the dark, and the silent cuts carry the reaction.';

const cuts = all();
console.log('cuts', cuts.length, 'total', cuts.reduce((a, c) => a + c.seconds, 0));
await writeFile(p, JSON.stringify(k, null, 2) + '\n', 'utf8');
