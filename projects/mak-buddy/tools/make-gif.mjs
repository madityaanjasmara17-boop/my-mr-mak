#!/usr/bin/env node
// Turns a video (for example from Google Vids, on a plain green background) into
// an animation with no background, and registers it on a character.
//
//   node tools/make-gif.mjs <video> --character vampire --id wave --label "Lambai" --type greet
//        [--start 0.4] [--end 4.2]     trim, in seconds
//        [--fps 24] [--height 420]     output frame rate and height (before trimming)
//        [--key auto|#00ff00]          background colour, found from the border by default
//        [--tolerance 34]              how far a pixel may be from the background colour
//        [--boomerang]                 play forward then backward: a seamless loop
//        [--loop-find 0.8]             cut the clip where it looks most like its first frame,
//                                      at least this many seconds in: a seamless cycle (walking)
//        [--format gif|webp]           gif (default) or animated WebP with soft edges
//        [--moods senang,manja]        moods that pick this animation
//        [--char-height 600]           her standing height in source pixels, for a clip that does not start standing
//        [--speck 0.05]                drop loose bits smaller than this share of her (a watermark)
//        [--replace]                   overwrite an animation with the same id
//        [--dry]                       write the file but do not register it
//
// It writes characters/<id>/anim/<anim id>.gif and a contact sheet
// characters/<id>/src/<anim id>-sheet.png to look at, prints the measurements,
// and adds the animation to character.json, where the running app picks it up.
import { spawn } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, renameSync, statSync, writeFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const require = createRequire(import.meta.url);
const ffmpeg = require('ffmpeg-static');
// keying.js is shared with the app's renderer, which loads it as a browser module.
const { keyOut, opaqueBox, removeSpecks } = await import(`data:text/javascript;base64,${readFileSync(path.join(root, 'src', 'renderer', 'keying.js')).toString('base64')}`);
const TYPES = ['idle', 'fidget', 'dance', 'walk', 'talk', 'think', 'drag', 'fall', 'land', 'emote', 'greet', 'pat', 'sleep'];
const LOOPING = new Set(['idle', 'walk', 'talk', 'think', 'drag', 'fall', 'sleep']);

const fail = message => { console.error(`make-gif: ${message}`); process.exit(1); };
const args = process.argv.slice(2), options = {}, positional = [];
for (let i = 0; i < args.length; i++) {
  if (args[i].startsWith('--')) { const next = args[i + 1]; options[args[i].slice(2)] = next !== undefined && !next.startsWith('--') ? (i++, next) : true; }
  else positional.push(args[i]);
}
const [video] = positional;
if (!video || !existsSync(video)) fail('usage: node tools/make-gif.mjs <video> --character <id> --id <animation id> --label "<name>" --type <type> (see the top of this file)');
const characterId = options.character || fail('--character is required');
const animationId = String(options.id || options.label || path.basename(video, path.extname(video))).toLowerCase().normalize('NFKD').replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '').slice(0, 40);
const type = TYPES.includes(options.type) ? options.type : 'fidget';
const fps = Math.min(30, Math.max(4, Number(options.fps) || 24));
const outHeight = Math.min(1080, Math.max(120, Number(options.height) || 420));
const format = options.format === 'webp' ? 'webp' : 'gif';
const tolerance = Math.min(120, Math.max(8, Number(options.tolerance) || 34));
const charDir = path.join(root, 'characters', characterId);
const manifestFile = path.join(charDir, 'character.json');
if (!existsSync(manifestFile)) fail(`character "${characterId}" not found in ${path.join(root, 'characters')}`);

function run(argv, { input, collect = false, allowFail = false } = {}) {
  return new Promise((resolve, reject) => {
    const child = spawn(ffmpeg, argv, { windowsHide: true, stdio: ['pipe', 'pipe', 'pipe'] });
    const chunks = []; let err = '';
    child.stdout.on('data', chunk => { if (collect) chunks.push(chunk); });
    child.stderr.on('data', chunk => { err += chunk; if (err.length > 40000) err = err.slice(-20000); });
    child.on('error', reject);
    child.on('close', code => (code === 0 || allowFail ? resolve({ out: Buffer.concat(chunks), err }) : reject(new Error(err.trim().split(/\r?\n/).slice(-3).join(' | ')))));
    if (input) child.stdin.end(input); else child.stdin.end();
  });
}

// Size of the source, from ffmpeg's own description of the stream.
const probe = await run(['-hide_banner', '-i', video], { allowFail: true });
const size = / (\d{2,5})x(\d{2,5})[ ,\]]/.exec(probe.err || '');
if (!size) fail('could not read the video size');
const srcW = Number(size[1]), srcH = Number(size[2]);
const height = Math.min(outHeight, srcH - (srcH % 2));
const width = Math.round(srcW * height / srcH / 2) * 2;

const trim = [];
if (options.start) trim.push('-ss', String(Number(options.start)));
if (options.end) trim.push('-to', String(Number(options.end)));
console.log(`make-gif: reading ${path.basename(video)} (${srcW}x${srcH}) at ${fps} fps, ${width}x${height}`);
const { out: raw } = await run([...trim, '-i', video, '-vf', `fps=${fps},scale=${width}:${height}:flags=lanczos`, '-f', 'rawvideo', '-pix_fmt', 'rgba', 'pipe:1'], { collect: true });
const frameBytes = width * height * 4;
let frames = [];
for (let offset = 0; offset + frameBytes <= raw.length; offset += frameBytes) frames.push(new Uint8ClampedArray(raw.buffer, raw.byteOffset + offset, frameBytes).slice());
if (!frames.length) fail('the video gave no frames (check --start and --end)');

// One background colour for the whole clip, from the first frame's border.
let key = null;
if (typeof options.key === 'string' && /^#?[0-9a-f]{6}$/i.test(options.key)) { const hex = options.key.replace('#', ''); key = [0, 2, 4].map(i => parseInt(hex.slice(i, i + 2), 16)); }
const boxes = [];
for (const data of frames) {
  key = keyOut(data, width, height, { key, tolerance });
  removeSpecks(data, width, height, { ratio: Math.min(0.3, Math.max(0.001, Number(options.speck) || 0.015)) });
  boxes.push(opaqueBox(data, width, height, 60));
}
console.log(`make-gif: background rgb(${key.join(', ')}), ${frames.length} frames`);

// Drop empty frames at the ends (a fade in or out of the video).
while (frames.length && !boxes[0]) { frames.shift(); boxes.shift(); }
while (frames.length && !boxes[boxes.length - 1]) { frames.pop(); boxes.pop(); }
if (!frames.length) fail('nothing is left after removing the background: is the background a plain colour?');

// Measurements from the first frame, which is her neutral standing pose in every
// clip (each one starts from the same picture): same size, same feet line and
// same centre in every animation, so switching clips never makes her jump.
const filled = boxes.filter(Boolean);
const median = list => [...list].sort((a, b) => a - b)[list.length >> 1];
const margin = 6;
const crop = {
  left: Math.max(0, Math.min(...filled.map(box => box.left)) - margin),
  right: Math.min(width - 1, Math.max(...filled.map(box => box.right)) + margin),
  upper: Math.max(0, Math.min(...filled.map(box => box.upper)) - margin),
  lower: Math.min(height - 1, Math.max(...filled.map(box => box.lower)) + margin),
};
const cw = crop.right - crop.left + 1, ch = crop.lower - crop.upper + 1;
const first = filled[0], standing = Number(options['char-height']) || 0;
const metrics = {
  charH: standing ? standing * height / srcH : first.lower - first.upper + 1,
  footY: first.lower + 1 - crop.upper,
  centerX: (first.left + first.right + 1) / 2 - crop.left,
};
const touches = filled.some(box => box.left <= 1 || box.right >= width - 2 || box.upper <= 1 || box.lower >= height - 2);

// A cycle: end on the frame that looks most like the first one, so the jump from
// the last frame back to the first is as small as it can be.
if (options['loop-find'] && frames.length > 4) {
  const minimum = Math.max(2, Math.round((Number(options['loop-find']) || 0.8) * fps));
  const sample = data => { const out = []; for (let y = 0; y < height; y += 6) for (let x = 0; x < width; x += 6) { const p = (y * width + x) * 4; out.push(data[p + 3] > 60 ? (data[p] + data[p + 1] + data[p + 2]) / 3 : -255); } return out; };
  const first = sample(frames[0]);
  let best = frames.length, bestScore = Infinity;
  for (let end = minimum; end < frames.length; end++) {
    const other = sample(frames[end]);
    let score = 0;
    for (let i = 0; i < first.length; i++) score += Math.abs(first[i] - other[i]);
    if (score < bestScore) { bestScore = score; best = end; }
  }
  frames = frames.slice(0, best); boxes.length = best;
  console.log(`make-gif: loop of ${best} frames (${(best / fps).toFixed(2)} s)`);
}
if (options.boomerang && frames.length > 2) frames = [...frames, ...frames.slice(1, -1).reverse()];
const cropped = Buffer.alloc(cw * ch * 4 * frames.length);
frames.forEach((data, index) => {
  for (let y = 0; y < ch; y++) {
    const from = ((crop.upper + y) * width + crop.left) * 4;
    cropped.set(data.subarray(from, from + cw * 4), (index * ch + y) * cw * 4);
  }
});

const animDir = path.join(charDir, 'anim'), srcDir = path.join(charDir, 'src');
mkdirSync(animDir, { recursive: true }); mkdirSync(srcDir, { recursive: true });
const file = `anim/${animationId}.${format}`;
const target = path.join(charDir, file), temp = `${target}.tmp.${format}`;
const input = ['-f', 'rawvideo', '-pix_fmt', 'rgba', '-s', `${cw}x${ch}`, '-r', String(fps), '-i', 'pipe:0'];
const encode = format === 'gif'
  ? ['-filter_complex', 'split[a][b];[a]palettegen=reserve_transparent=1:stats_mode=full:max_colors=255[p];[b][p]paletteuse=dither=sierra2_4a:alpha_threshold=110', '-loop', '0', '-f', 'gif']
  : ['-c:v', 'libwebp_anim', '-lossless', '0', '-q:v', '82', '-loop', '0', '-f', 'webp'];
await run(['-y', '-hide_banner', '-loglevel', 'error', ...input, ...encode, temp], { input: cropped });
renameSync(temp, target);

// A contact sheet of 8 frames on a checkerboard, to look at the result.
const picks = Array.from({ length: Math.min(8, frames.length) }, (_, i) => Math.round(i * (frames.length - 1) / Math.max(1, Math.min(8, frames.length) - 1)));
const sheetW = cw * picks.length, sheet = Buffer.alloc(sheetW * ch * 3);
picks.forEach((frameIndex, slot) => {
  for (let y = 0; y < ch; y++) for (let x = 0; x < cw; x++) {
    const s = ((frameIndex * ch + y) * cw + x) * 4, d = (y * sheetW + slot * cw + x) * 3;
    const a = cropped[s + 3] / 255, checker = ((x >> 3) + (y >> 3)) % 2 ? 205 : 245;
    for (let c = 0; c < 3; c++) sheet[d + c] = Math.round(cropped[s + c] * a + checker * (1 - a));
  }
});
const sheetFile = path.join(srcDir, `${animationId}-sheet.png`);
await run(['-y', '-hide_banner', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', `${sheetW}x${ch}`, '-i', 'pipe:0', '-frames:v', '1', sheetFile], { input: sheet });

const result = { file: path.relative(root, target).replaceAll('\\', '/'), sheet: path.relative(root, sheetFile).replaceAll('\\', '/'), kb: Math.round(statSync(target).size / 1024), frames: frames.length, seconds: +(frames.length / fps).toFixed(2), size: `${cw}x${ch}`, metrics: Object.fromEntries(Object.entries(metrics).map(([k, v]) => [k, Math.round(v)])) };
if (touches) result.warning = 'The character touches the edge of the video somewhere: part of her may be cut off. Regenerate with the whole body in frame.';

if (!options.dry) {
  const manifest = JSON.parse(readFileSync(manifestFile, 'utf8').replace(/^﻿/, ''));
  const animations = Array.isArray(manifest.animations) ? manifest.animations : [];
  const existing = animations.findIndex(animation => animation.id === animationId);
  if (existing >= 0 && !options.replace) fail(`animation "${animationId}" already exists; pass --replace or another --id (the file was written to ${result.file})`);
  const entry = { id: animationId, label: options.label || animationId, file, type, loop: LOOPING.has(type), metrics: result.metrics };
  if (options.moods) entry.moods = String(options.moods).split(',').map(mood => mood.trim()).filter(Boolean);
  if (type === 'walk') entry.speed = Number(options.speed) || 70;
  if (existing >= 0) animations[existing] = { ...animations[existing], ...entry }; else animations.push(entry);
  manifest.animations = animations;
  const tempManifest = `${manifestFile}.tmp`;
  writeFileSync(tempManifest, `${JSON.stringify(manifest, null, 2)}\n`);
  renameSync(tempManifest, manifestFile);
  result.registered = animationId;
}
console.log(JSON.stringify(result, null, 2));
