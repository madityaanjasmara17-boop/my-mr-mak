#!/usr/bin/env node
// Remove the translucent white ✦ watermark Google Vids puts in the bottom-right
// corner, by reversing the alpha blend (no blur, no AI):
//   out = in*(1-a) + 255*a   ->   in = (out - 255*a) / (1 - a)
//
// 1) learn the alpha mask from many frames of the given clips:
//    node remove_vids_watermark.mjs learn --out mask.json clip1.mp4 clip2.mp4 ...
// 2) clean clips with that mask (audio is copied):
//    node remove_vids_watermark.mjs clean --mask mask.json --in a.mp4 --out a_clean.mp4
//
// Options: --ffmpeg <path> (default: projects/mak-buddy ffmpeg-static or `ffmpeg`),
// --gain 0.9 (clean: scale the mask when a dark ghost is left), --box x,y,w,h search box in pixels for 1280x720 (default 1112,548,96,100).
import { spawn, spawnSync } from 'node:child_process';
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import path from 'node:path';

const args = process.argv.slice(2);
const cmd = args.shift();
const opt = (k, d) => { const i = args.indexOf(k); if (i < 0) return d; const v = args[i + 1]; args.splice(i, 2); return v; };
const repoFf = path.resolve(process.cwd(), 'projects/mak-buddy/node_modules/ffmpeg-static/ffmpeg.exe');
const FF = opt('--ffmpeg', existsSync(repoFf) ? repoFf : 'ffmpeg');
const [BX, BY, BW, BH] = opt('--box', '1112,548,96,100').split(',').map(Number);

function probe(file) {
  const r = spawnSync(FF, ['-hide_banner', '-i', file], { encoding: 'utf8' });
  const m = /, (\d{2,5})x(\d{2,5})[, ]/.exec(r.stderr);
  const f = /, ([\d.]+) fps/.exec(r.stderr);
  return { w: +m[1], h: +m[2], fps: f ? +f[1] : 24, audio: /Audio:/.test(r.stderr) };
}

function readFrames(file, vf, w, h, onFrame) {
  return new Promise((res, rej) => {
    const p = spawn(FF, ['-v', 'error', '-i', file, '-vf', vf, '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-']);
    const size = w * h * 3; let buf = Buffer.alloc(0);
    p.stdout.on('data', (d) => {
      buf = Buffer.concat([buf, d]);
      while (buf.length >= size) { onFrame(buf.subarray(0, size)); buf = buf.subarray(size); }
    });
    p.on('error', rej); p.on('close', (c) => (c ? rej(new Error('ffmpeg ' + c)) : res()));
  });
}

async function learn() {
  const out = opt('--out', 'vids_watermark_mask.json');
  const files = args;
  const n = BW * BH;
  const num = new Float64Array(n), den = new Float64Array(n);
  // background estimate = delogo of the inner box (a smooth guess), weighted by
  // how dark it is: dark backgrounds show the white overlay best.
  const inner = `delogo=x=${BX + 8}:y=${BY + 8}:w=${BW - 16}:h=${BH - 16}`;
  for (const f of files) {
    const orig = [], bg = [];
    await readFrames(f, `fps=3,crop=${BW}:${BH}:${BX}:${BY}`, BW, BH, (b) => orig.push(Buffer.from(b)));
    await readFrames(f, `fps=3,${inner},crop=${BW}:${BH}:${BX}:${BY}`, BW, BH, (b) => bg.push(Buffer.from(b)));
    for (let k = 0; k < Math.min(orig.length, bg.length); k++) {
      const o = orig[k], g = bg[k];
      for (let i = 0; i < n; i++) {
        for (let c = 0; c < 3; c++) {
          const ov = o[i * 3 + c], gv = g[i * 3 + c];
          const room = 255 - gv; if (room < 40) continue;
          const wgt = room * room;
          num[i] += wgt * ((ov - gv) / room); den[i] += wgt;
        }
      }
    }
    console.error('learned from', f, orig.length, 'frames');
  }
  const alpha = new Array(n);
  for (let i = 0; i < n; i++) alpha[i] = den[i] ? Math.max(0, Math.min(0.95, num[i] / den[i])) : 0;
  // keep only the watermark: drop weak noise, keep the strong connected shape
  const peak = Math.max(...alpha);
  // core = clearly part of the star; keep a 2-pixel soft ring around it with the
  // learned values; everything else (background guesses) is noise -> 0
  const core = alpha.map((a) => a >= peak * 0.4);
  const keep = core.slice();
  for (let r = 0; r < 2; r++) {
    const prev = keep.slice();
    for (let y = 0; y < BH; y++) for (let x = 0; x < BW; x++) {
      const i = y * BW + x; if (prev[i]) continue;
      if ((x > 0 && prev[i - 1]) || (x < BW - 1 && prev[i + 1]) || (y > 0 && prev[i - BW]) || (y < BH - 1 && prev[i + BW])) keep[i] = true;
    }
  }
  for (let i = 0; i < n; i++) if (!keep[i]) alpha[i] = 0;
  writeFileSync(out, JSON.stringify({ box: [BX, BY, BW, BH], peak, alpha: alpha.map((a) => +a.toFixed(4)) }));
  console.log(JSON.stringify({ out, peak: +peak.toFixed(3), covered: alpha.filter((a) => a > 0).length }));
}

async function clean() {
  const mask = JSON.parse(readFileSync(opt('--mask'), 'utf8'));
  const inp = opt('--in'), outp = opt('--out');
  const [x0, y0, bw, bh] = mask.box; const gain = Number(opt('--gain', '1')); const A = mask.alpha.map((a) => a * gain);
  const { w, h, fps, audio } = probe(inp);
  const enc = spawn(FF, ['-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', `${w}x${h}`, '-r', String(fps), '-i', '-',
    '-i', inp, '-map', '0:v', ...(audio ? ['-map', '1:a', '-c:a', 'copy'] : []),
    '-c:v', 'libx264', '-crf', '15', '-preset', 'slow', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', outp], { stdio: ['pipe', 'inherit', 'inherit'] });
  // edge band of the star (compression smears it): smoothed after unblending
  // --smooth all: smooth every pixel of the star (hides a faint leftover ghost)
  const smoothAll = opt('--smooth', 'edge') === 'all';
  const peak = Math.max(...A);
  const edge = [];
  for (let yy = 1; yy < bh - 1; yy++) for (let xx = 1; xx < bw - 1; xx++) {
    const i = yy * bw + xx; const nb = [A[i], A[i - 1], A[i + 1], A[i - bw], A[i + bw]];
    if (Math.max(...nb) > 0 && (smoothAll || Math.min(...nb) < peak * 0.7)) edge.push([xx, yy]);
  }
  let frames = 0;
  await readFrames(inp, 'null', w, h, (b) => {
    const f = Buffer.from(b);
    for (let yy = 0; yy < bh; yy++) for (let xx = 0; xx < bw; xx++) {
      const a = A[yy * bw + xx]; if (!a) continue;
      const p = ((y0 + yy) * w + (x0 + xx)) * 3;
      for (let c = 0; c < 3; c++) f[p + c] = Math.max(0, Math.min(255, Math.round((f[p + c] - 255 * a) / (1 - a))));
    }
    const src = Buffer.from(f);
    for (const [xx, yy] of edge) {
      const p = ((y0 + yy) * w + (x0 + xx)) * 3;
      for (let c = 0; c < 3; c++) {
        let s = 0;
        for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) s += src[((y0 + yy + dy) * w + (x0 + xx + dx)) * 3 + c];
        f[p + c] = Math.round(s / 9);
      }
    }
    enc.stdin.write(f); frames++;
  });
  enc.stdin.end();
  await new Promise((r) => enc.on('close', r));
  console.log(JSON.stringify({ out: outp, frames }));
}

if (cmd === 'learn') await learn();
else if (cmd === 'clean') await clean();
else { console.error('usage: learn --out mask.json clips... | clean --mask mask.json --in a.mp4 --out b.mp4'); process.exit(2); }
