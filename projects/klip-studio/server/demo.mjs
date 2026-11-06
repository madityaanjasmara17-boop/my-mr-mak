// Short looping demo clips for the panels (transitions, animations, effects, filters, text animations).
// Rendered once by the real export engine, so they show exactly what the export will look like.
import fs from 'node:fs';
import path from 'node:path';
import { CACHE, FFMPEG, run } from './media.mjs';
import { exportVideo } from './render.mjs';

const DIR = path.join(CACHE, 'demos');
const VERSION = 'v1';
const W = 320, H = 180;
fs.mkdirSync(DIR, { recursive: true });

let sources = null;
async function src() {
  if (sources) return sources;
  const a = path.join(DIR, 'srcA.png'), b = path.join(DIR, 'srcB.png'), v = path.join(DIR, 'srcV.mp4');
  if (!fs.existsSync(a)) await run(FFMPEG, ['-hide_banner', '-y', '-f', 'lavfi', '-i', `testsrc2=s=${W}x${H}`, '-frames:v', '1', a]);
  if (!fs.existsSync(b)) await run(FFMPEG, ['-hide_banner', '-y', '-f', 'lavfi', '-i', `mandelbrot=s=${W}x${H}`, '-frames:v', '1', b]);
  if (!fs.existsSync(v)) await run(FFMPEG, ['-hide_banner', '-y', '-f', 'lavfi', '-i', `testsrc2=s=${W}x${H}:r=25:d=2.4`, '-c:v', 'libx264', '-pix_fmt', 'yuv420p', v]);
  sources = {
    A: { id: 'A', name: 'A', path: a, type: 'image', w: W, h: H, dur: 0 },
    B: { id: 'B', name: 'B', path: b, type: 'image', w: W, h: H, dur: 0 },
    V: { id: 'V', name: 'V', path: v, type: 'video', w: W, h: H, dur: 2.4, fps: 25 },
  };
  return sources;
}

function project(media, clips, tracks) {
  return { id: 'demo', rev: 0, settings: { name: 'demo', w: W, h: H, fps: 25, bg: '#111111', aspect: '16:9' }, media, markers: [],
    tracks: tracks || [{ id: 'v1', type: 'video', main: true }, { id: 't1', type: 'text' }], clips: Object.fromEntries(clips.map((c) => [c.id, c])) };
}

function build(kind, type, S) {
  switch (kind) {
    case 'transition': return project({ A: S.A, B: S.B }, [
      { id: 'a', kind: 'image', mediaId: 'A', trackId: 'v1', start: 0, dur: 1.2 },
      { id: 'b', kind: 'image', mediaId: 'B', trackId: 'v1', start: 1.2, dur: 1.3, transition: { type, dur: 0.9 } }]);
    case 'anim': return project({ B: S.B }, [{ id: 'a', kind: 'image', mediaId: 'B', trackId: 'v1', start: 0, dur: 2.2, scale: 0.7, animIn: { type, dur: 0.8 } }]);
    case 'animout': return project({ B: S.B }, [{ id: 'a', kind: 'image', mediaId: 'B', trackId: 'v1', start: 0, dur: 2.2, scale: 0.7, animOut: { type, dur: 0.8 } }]);
    case 'effect': return project({ V: S.V }, [{ id: 'a', kind: 'video', mediaId: 'V', trackId: 'v1', start: 0, dur: 2.4, effects: [{ type, intensity: 0.7 }] }]);
    case 'filter': return project({ B: S.B }, [{ id: 'a', kind: 'image', mediaId: 'B', trackId: 'v1', start: 0, dur: 1, filter: { name: type, intensity: 1 } }]);
    case 'textanim': return project({}, [{ id: 'a', kind: 'text', trackId: 't1', start: 0, dur: 2.4, text: type === 'karaoke' ? 'Kata menyala satu per satu' : 'Halo Klip!', size: 0.16, textAnimIn: { type, dur: type === 'typewriter' ? 1.2 : 0.6 } }]);
  }
  throw new Error('jenis demo tidak dikenal');
}

const inflight = new Map(); let running = 0; const queue = [];
const limit = (fn) => new Promise((res, rej) => { queue.push([fn, res, rej]); pump(); });
function pump() { while (running < 2 && queue.length) { const [fn, res, rej] = queue.shift(); running++; fn().then(res, rej).finally(() => { running--; pump(); }); } }

export function demoFile(kind, type) {
  if (!/^[\w-]+$/.test(kind) || !/^[\w-]+$/.test(type)) throw new Error('nama demo tidak valid');
  const out = path.join(DIR, `${VERSION}-${kind}-${type}.mp4`);
  if (fs.existsSync(out)) return Promise.resolve(out);
  if (!inflight.has(out)) {
    inflight.set(out, limit(async () => {
      const p = build(kind, type, await src());
      await exportVideo(p, { res: 'original', format: 'mp4', quality: 'medium', preset: 'veryfast', out: out + '.part.mp4' });
      fs.renameSync(out + '.part.mp4', out);
      return out;
    }).finally(() => inflight.delete(out)));
  }
  return inflight.get(out);
}
