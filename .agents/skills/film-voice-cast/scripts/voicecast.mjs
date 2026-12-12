#!/usr/bin/env node
// Film voice cast: the last stage of a Google Vids film.
// Local, no AI here (ffmpeg + plain math). Cleaning runs on Cleanvoice
// (app.cleanvoice.ai/beta); music/SFX are separated first only when they must
// be kept. The voice change runs in the Seed-VC Colab notebook (tools/colab/).
//
//   prep     --scene <slug> --film <final.mp4> [--konte <konte.json>] [--sample <id>=<file>]...
//   split    --scene <slug> [--keep]           (after cleaning)
//   assemble --scene <slug> --film <final.mp4> [--video <other.mp4>]...   (after Seed-VC)
//   cast     --scene <slug> --card <workspace/<card folder>> [--film <final.mp4>]
//   status   --scene <slug>
//
// Options: --root <mr_mak root> (default mr_mak or MRMAK_DIRECTOR_ROOT), --ffmpeg <path>,
// --gap-cut 3 (seconds between lines of different cuts), --gap-line 1 (same cut).

import { spawn } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, writeFileSync, copyFileSync, readdirSync, statSync, renameSync, rmSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const REPO = path.resolve(here, '../../../..');
const argv = process.argv.slice(2);
const cmd = argv[0];
const opt = (name, def) => { const i = argv.indexOf(name); return i >= 0 && argv[i + 1] !== undefined ? argv[i + 1] : def; };
const opts = (name) => argv.flatMap((a, i) => (a === name && argv[i + 1] ? [argv[i + 1]] : []));
const flag = (name) => argv.includes(name);

const SR = 48000;
const ROOT = path.resolve(REPO, opt('--root', process.env.MRMAK_DIRECTOR_ROOT || 'mr_mak'));
const repoFf = path.join(REPO, 'projects/mak-buddy/node_modules/ffmpeg-static/ffmpeg.exe');
const FF = opt('--ffmpeg', existsSync(repoFf) ? repoFf : 'ffmpeg');
const GAP_CUT = Number(opt('--gap-cut', 3));
const GAP_LINE = Number(opt('--gap-line', 1));

const die = (msg) => { console.error('ERROR: ' + msg); process.exit(1); };
const rel = (p) => path.relative(REPO, p).split(path.sep).join('/');
const readJson = (p) => JSON.parse(readFileSync(p, 'utf8'));
const writeJson = (p, v) => { mkdirSync(path.dirname(p), { recursive: true }); writeFileSync(p, JSON.stringify(v, null, 2) + '\n'); };
const r3 = (x) => Math.round(x * 1000) / 1000;

// ---------- ffmpeg helpers ----------
function run(args, { input, capture } = {}) {
  return new Promise((res, rej) => {
    const p = spawn(FF, ['-hide_banner', '-loglevel', 'error', '-y', ...args], { stdio: ['pipe', 'pipe', 'pipe'] });
    const out = []; let err = '';
    p.stdout.on('data', (d) => capture && out.push(d));
    p.stderr.on('data', (d) => { err += d; });
    p.on('error', rej);
    p.on('close', (c) => (c ? rej(new Error(`ffmpeg ${c}: ${err.slice(-800)}`)) : res(Buffer.concat(out))));
    if (input) { p.stdin.on('error', () => {}); p.stdin.end(input); } else p.stdin.end();
  });
}
async function probeDuration(file) {
  const p = spawn(FF, ['-hide_banner', '-i', file], { stdio: ['ignore', 'ignore', 'pipe'] });
  let err = ''; p.stderr.on('data', (d) => { err += d; });
  await new Promise((r) => p.on('close', r));
  const m = err.match(/Duration: (\d+):(\d+):([\d.]+)/);
  return m ? +m[1] * 3600 + +m[2] * 60 + +m[3] : null;
}
async function decode(file, channels = 1) {
  const buf = await run(['-i', file, '-vn', '-ac', String(channels), '-ar', String(SR), '-f', 'f32le', 'pipe:1'], { capture: true });
  return new Float32Array(buf.buffer, buf.byteOffset, Math.floor(buf.length / 4)).slice();
}
async function encodeWav(file, samples, channels = 1) {
  mkdirSync(path.dirname(file), { recursive: true });
  const b = Buffer.from(samples.buffer, samples.byteOffset, samples.byteLength);
  await run(['-f', 'f32le', '-ac', String(channels), '-ar', String(SR), '-i', 'pipe:0', '-c:a', 'pcm_s16le', file], { input: b });
}
const sec = (n) => Math.round(n * SR);
function fade(a, ms = 15) {
  const n = Math.min(sec(ms / 1000), Math.floor(a.length / 2));
  for (let i = 0; i < n; i++) { const g = i / n; a[i] *= g; a[a.length - 1 - i] *= g; }
  return a;
}
const rms = (a) => { let s = 0; for (const v of a) s += v * v; return Math.sqrt(s / Math.max(1, a.length)); };

// ---------- paths ----------
function scenePaths(scene) {
  if (!scene) die('--scene <slug> is required');
  const prod = path.join(ROOT, 'productions', scene);
  const v = path.join(prod, 'voice');
  return {
    prod, v,
    script: path.join(v, 'script.json'),
    lines: path.join(v, 'lines.json'),
    filmAudio: path.join(v, 'film_audio.wav'),
    stems: path.join(v, 'stems'),
    vocals: path.join(v, 'stems', 'vocals.wav'),
    background: path.join(v, 'stems', 'background.wav'),
    vocalsClean: path.join(v, 'stems', 'vocals_clean.wav'),
    linesDir: path.join(v, 'lines'),
    tracks: path.join(v, 'tracks'),
    samples: path.join(v, 'samples'),
    samplesUser: path.join(v, 'samples_user'),
    samplesFinal: path.join(v, 'samples_final'),
    converted: path.join(v, 'converted'),
    convLines: path.join(v, 'converted_lines'),
    voiced: path.join(v, 'film_audio_voiced.wav'),
    report: path.join(v, 'report.md'),
    finals: path.join(prod, 'final_renders'),
    vault: path.join(ROOT, 'assets_vault', 'voices'),
  };
}

// ---------- konte → expected lines ----------
function parseSeconds(s, fps) {
  if (typeof s === 'number') return s;
  const m = String(s).match(/^(\d+(?:\.\d+)?)(?:\+(\d+))?$/);
  if (!m) return 0;
  return +m[1] + (m[2] ? +m[2] / fps : 0);
}
const ROLE_RANK = { main: 0, mc: 0, protagonist: 0, second: 1, support: 1, supporting: 1, deuteragonist: 1, antagonist: 1, npc: 2, recurring: 2, extra: 3 };
const roleRank = (r) => (r in ROLE_RANK ? ROLE_RANK[r] : 2);
const ids = (v) => (Array.isArray(v) ? v : typeof v === 'string' ? [v] : []).filter((x) => x && x !== 'room');

function scriptFromKonte(konte) {
  const fps = konte.fps || 24;
  const lines = []; const appear = {};
  let t = 0; let n = 0;
  for (const scene of konte.scenes || []) {
    for (const cut of scene.cuts || []) {
      const len = parseSeconds(cut.seconds, fps);
      const present = new Set([...ids(cut.subject), ...ids(cut.ids), ...Object.keys(cut.staging || {}), ...Object.keys(scene.staging || {})]);
      for (const d of cut.dialogue || []) {
        present.add(d.who);
        lines.push({ id: `L${String(++n).padStart(3, '0')}`, who: d.who, text: d.ja || d.text || '', en: d.en || '', delivery: d.delivery || '', off: !!d.off, scene: scene.id, cut: cut.id, window: [r3(t), r3(t + len)] });
      }
      for (const who of present) {
        appear[who] ||= { scenes: new Set(), cuts: 0, first: t };
        appear[who].scenes.add(scene.id); appear[who].cuts++;
      }
      t += len;
    }
  }
  const characters = (konte.characters || []).map((c) => ({
    id: c.id, name: c.label || c.name || c.id, role: c.role || 'npc',
    description: c.description || '', personality: c.personality || '',
    voice: c.voice || {}, sheet: c.sheet || null,
    scenes: appear[c.id] ? [...appear[c.id].scenes] : [], cuts: appear[c.id]?.cuts || 0, first: r3(appear[c.id]?.first ?? 0),
  }));
  for (const who of Object.keys(appear)) if (!characters.find((c) => c.id === who)) {
    characters.push({ id: who, name: who, role: 'npc', description: '', personality: '', voice: {}, sheet: null, scenes: [...appear[who].scenes], cuts: appear[who].cuts, first: r3(appear[who].first) });
  }
  return { film: konte.film, title: konte.title, fps, length: r3(t), language: (konte.characters || [])[0]?.voice?.language || '', characters, lines };
}

// ---------- prep ----------
async function prep() {
  const P = scenePaths(opt('--scene'));
  const film = opt('--film'); if (!film || !existsSync(film)) die('--film <joined final video> not found');
  mkdirSync(P.v, { recursive: true });
  const kPath = opt('--konte', path.join(P.prod, 'konte.json'));
  let script;
  if (existsSync(kPath)) script = scriptFromKonte(readJson(kPath));
  else if (existsSync(P.script)) script = readJson(P.script);
  else die(`no konte (${rel(kPath)}) and no hand-written ${rel(P.script)}; write the script first (see SKILL.md)`);
  script.film_file = rel(path.resolve(film));
  script.film_duration = r3(await probeDuration(film));
  writeJson(P.script, script);
  await run(['-i', film, '-vn', '-ac', '2', '-ar', String(SR), '-c:a', 'pcm_s16le', P.filmAudio]);
  for (const s of opts('--sample')) {
    const [id, file] = [s.slice(0, s.indexOf('=')), s.slice(s.indexOf('=') + 1)];
    if (!id || !existsSync(file)) die(`--sample ${s}: use <character id>=<existing file>`);
    mkdirSync(P.samplesUser, { recursive: true });
    await run(['-i', file, '-vn', '-ac', '1', '-ar', String(SR), '-c:a', 'pcm_s16le', path.join(P.samplesUser, `${id}.wav`)]);
  }
  const warn = [];
  if (script.length && Math.abs(script.length - script.film_duration) > 0.3) warn.push(`konte length ${script.length}s ≠ film ${script.film_duration}s: the line windows may be off; check the join`);
  for (const c of script.characters) {
    const vs = path.join(P.vault, c.id, 'voice_sample.wav');
    if (existsSync(vs)) c.vault_sample = rel(vs);
  }
  writeJson(P.script, script);
  console.log(JSON.stringify({
    script: rel(P.script), film_audio: rel(P.filmAudio), lines: script.lines.length,
    characters: script.characters.map((c) => `${c.id} (${c.role}, ${script.lines.filter((l) => l.who === c.id).length} lines${c.vault_sample ? ', vault sample' : ''})`),
    user_samples: existsSync(P.samplesUser) ? readdirSync(P.samplesUser) : [], warnings: warn,
    next: `Clean ${rel(P.filmAudio)} on https://app.cleanvoice.ai/beta in AdFree Browser: Clean Audio on, Keep Music off, filler/stutter/silence removal off; save the download as vocals_clean.wav. If music/SFX must be kept, separate first on vocalremover.org or mvsep.com and clean only the vocals. Put vocals.wav + background.wav + vocals_clean.wav in ${rel(P.stems)}; then split`,
  }, null, 2));
}

// ---------- split ----------
function speechRegions(a) {
  const hop = sec(0.02); const n = Math.floor(a.length / hop); const e = new Float32Array(n);
  for (let i = 0; i < n; i++) { let s = 0; for (let j = i * hop; j < (i + 1) * hop; j++) s += a[j] * a[j]; e[i] = Math.sqrt(s / hop); }
  const sorted = [...e].sort((x, y) => x - y); const peak = sorted[Math.floor(n * 0.995)] || 1e-9;
  const thr = Math.max(10 ** (-45 / 20), peak * 10 ** (-32 / 20));
  const regs = []; let st = -1;
  for (let i = 0; i <= n; i++) {
    const on = i < n && e[i] > thr;
    if (on && st < 0) st = i;
    if (!on && st >= 0) { regs.push([st * 0.02, i * 0.02]); st = -1; }
  }
  const merged = [];
  for (const r of regs) { const last = merged.at(-1); if (last && r[0] - last[1] < 0.3) last[1] = r[1]; else merged.push([...r]); }
  return merged.filter((r) => r[1] - r[0] >= 0.15).map(([s, t]) => [r3(Math.max(0, s - 0.1)), r3(Math.min(a.length / SR, t + 0.12))]);
}
function groupInto(regs, k) {
  // split ordered regions into k consecutive groups at the k-1 largest gaps
  if (regs.length <= k) return regs.map((r) => [r]);
  const gaps = regs.slice(1).map((r, i) => ({ i: i + 1, g: r[0] - regs[i][1] })).sort((x, y) => y.g - x.g).slice(0, k - 1).map((x) => x.i).sort((x, y) => x - y);
  const out = []; let s = 0; for (const g of [...gaps, regs.length]) { out.push(regs.slice(s, g)); s = g; }
  return out;
}

async function split() {
  const P = scenePaths(opt('--scene'));
  if (!existsSync(P.script)) die('run prep first');
  const src = existsSync(P.vocalsClean) ? P.vocalsClean : null;
  if (!src) die(`missing ${rel(P.vocalsClean)} (the denoised vocals from the local cleaner)`);
  const script = readJson(P.script);
  const voc = await decode(src, 1);
  let lines; let unassigned = [];
  if (flag('--keep') && existsSync(P.lines)) {
    ({ lines, unassigned = [] } = readJson(P.lines));
  } else {
    const regs = speechRegions(voc); const used = new Set();
    const byCut = new Map();
    for (const l of script.lines) { if (!byCut.has(l.cut)) byCut.set(l.cut, []); byCut.get(l.cut).push(l); }
    lines = [];
    for (const [, ls] of byCut) {
      const [ws, we] = ls[0].window;
      const inWin = regs.map((r, i) => ({ r, i })).filter(({ r, i }) => !used.has(i) && r[1] > ws - 0.5 && r[0] < we + 0.5 && Math.min(r[1], we + 0.5) - Math.max(r[0], ws - 0.5) > 0.1);
      const groups = groupInto(inWin.map((x) => x.r), ls.length);
      inWin.forEach((x) => used.add(x.i));
      ls.forEach((l, k) => {
        const g = groups[k];
        if (!g || !g.length) { lines.push({ ...l, start: null, end: null, missing: true }); return; }
        lines.push({ ...l, start: g[0][0], end: g.at(-1)[1] });
      });
    }
    unassigned = regs.filter((_, i) => !used.has(i)).map(([s, t]) => ({ start: s, end: t, who: null, note: 'speech-like sound outside every scripted line: label who (or "keep" to leave it as is) and run split --keep' }));
  }
  lines.sort((a, b) => (a.start ?? a.window[0]) - (b.start ?? b.window[0]));
  // extra hand-labelled regions become lines too
  for (const u of unassigned) if (u.who && u.who !== 'keep' && !lines.find((l) => l.start === u.start)) {
    lines.push({ id: `X${String(lines.length + 1).padStart(3, '0')}`, who: u.who, text: u.text || '', start: u.start, end: u.end, cut: u.cut || null, scene: u.scene || null, extra: true });
  }
  lines.sort((a, b) => (a.start ?? 0) - (b.start ?? 0));

  // cut every line, build one track per character
  rmSync(P.linesDir, { recursive: true, force: true }); rmSync(P.tracks, { recursive: true, force: true });
  const chars = {};
  for (const l of lines) {
    if (l.start == null) continue;
    const seg = fade(voc.slice(sec(l.start), sec(l.end)));
    l.file = rel(path.join(P.linesDir, l.who, `${l.id}.wav`));
    await encodeWav(path.join(REPO, l.file), seg);
    l.rms = r3(rms(seg) * 1000) / 1000;
    (chars[l.who] ||= []).push({ l, seg });
  }
  const characters = [];
  for (const [who, items] of Object.entries(chars)) {
    const parts = []; let t = 0; let prevCut;
    for (const { l, seg } of items) {
      if (parts.length) { const g = sec(prevCut && l.cut === prevCut ? GAP_LINE : GAP_CUT); parts.push(new Float32Array(g)); t += g; }
      l.track_start = r3(t / SR); l.track_end = r3((t + seg.length) / SR);
      parts.push(seg); t += seg.length; prevCut = l.cut;
    }
    const track = new Float32Array(t); let o = 0; for (const p of parts) { track.set(p, o); o += p.length; }
    const trackFile = path.join(P.tracks, `${who}_track.wav`);
    await encodeWav(trackFile, track);
    // sample: user > vault > first line(s) of this film, at least 3 s, at most 25 s (Seed-VC uses 25 s)
    const meta = script.characters.find((c) => c.id === who) || { id: who };
    let sampleSrc; let sample;
    const user = path.join(P.samplesUser, `${who}_clean.wav`); const userRaw = path.join(P.samplesUser, `${who}.wav`);
    if (existsSync(user)) { sampleSrc = 'user (cleaned)'; sample = await decode(user); }
    else if (existsSync(userRaw)) { sampleSrc = 'user (not cleaned: run it through Cleanvoice and save as ' + rel(user) + ')'; sample = await decode(userRaw); }
    else if (meta.vault_sample) { sampleSrc = 'vault (earlier film)'; sample = await decode(path.join(REPO, meta.vault_sample)); }
    else {
      const take = []; let len = 0;
      for (const { l, seg } of items) { take.push(l.id); len += seg.length; if (len >= sec(3)) break; }
      sampleSrc = `first line${take.length > 1 ? 's' : ''} of this film (${take.join(', ')})`;
      const segs = items.filter(({ l }) => take.includes(l.id)).map(({ seg }) => seg);
      const gap = sec(0.4); sample = new Float32Array(segs.reduce((s, x) => s + x.length, 0) + gap * (segs.length - 1));
      let p = 0; segs.forEach((s, i) => { sample.set(s, p); p += s.length + (i < segs.length - 1 ? gap : 0); });
    }
    if (sample.length > sec(25)) sample = fade(sample.slice(0, sec(25)));
    const sampleFile = path.join(P.samples, `${who}.wav`);
    await encodeWav(sampleFile, sample);
    characters.push({ id: who, track: rel(trackFile), track_seconds: r3(t / SR), sample: rel(sampleFile), sample_seconds: r3(sample.length / SR), sample_source: sampleSrc, lines: items.length, converted: rel(path.join(P.converted, `${who}_track_vc.wav`)) });
  }
  writeJson(P.lines, { scene: opt('--scene'), source: rel(src), gap_cut: GAP_CUT, gap_line: GAP_LINE, characters, lines, unassigned });
  const missing = lines.filter((l) => l.missing).map((l) => `${l.id} ${l.who} ${l.cut} "${l.text}"`);
  console.log(JSON.stringify({ lines: rel(P.lines), characters, missing_lines: missing, unassigned: unassigned.filter((u) => !u.who).map((u) => `${u.start}-${u.end}s`),
    next: 'Listen to every tracks/<id>_track.wav (right person, whole line, no music). Then open tools/colab/ai-voice-changer/ai-voice-changer.ipynb in Colab (T4), upload every tracks/<id>_track.wav + samples/<id>.wav (or one ZIP), Run all (Seed-VC: Diffusion Steps 50, Length Adjust 1.0, CFG 0.7, F0 off for speech), download converted.zip, put <id>_track_vc.wav in the converted folder; then assemble' }, null, 2));
}

// ---------- assemble ----------
async function assemble() {
  const P = scenePaths(opt('--scene'));
  const film = opt('--film'); if (!film || !existsSync(film)) die('--film <joined final video> not found');
  const L = readJson(P.lines);
  for (const p of [P.background, P.vocalsClean]) if (!existsSync(p)) die(`missing ${rel(p)}`);
  const bg = await decode(P.background, 2);
  const voc = await decode(P.vocalsClean, 1);
  const total = Math.max(bg.length / 2, voc.length);
  const newVoc = new Float32Array(total); newVoc.set(voc);
  const checks = [];
  rmSync(P.convLines, { recursive: true, force: true });
  for (const c of L.characters) {
    const convFile = path.join(REPO, c.converted);
    if (!existsSync(convFile)) die(`missing ${c.converted} (Seed-VC Full Output for ${c.id})`);
    const conv = await decode(convFile, 1);
    const ratio = conv.length / sec(c.track_seconds);
    checks.push({ id: c.id, track_s: c.track_seconds, converted_s: r3(conv.length / SR), ratio: r3(ratio) });
    if (Math.abs(ratio - 1) > 0.03) console.warn(`WARN ${c.id}: converted length differs ${((ratio - 1) * 100).toFixed(1)}% from the track (Length Adjust must be 1.0); offsets are scaled`);
    const taken = [];
    for (const l of L.lines.filter((x) => x.who === c.id && x.start != null)) {
      const a = Math.round(l.track_start * ratio * SR); const len = sec(l.end - l.start);
      const piece = conv.slice(a, a + len);
      const orig = voc.slice(sec(l.start), sec(l.start) + len);
      const g = rms(piece) > 1e-6 ? Math.min(4, rms(orig) / rms(piece)) : 1; // loudness of the original line
      for (let i = 0; i < piece.length; i++) piece[i] *= g;
      fade(piece, 15);
      await encodeWav(path.join(P.convLines, c.id, `${l.id}.wav`), piece);
      taken.push({ l, piece: piece.slice() });
      const s0 = sec(l.start); const xf = sec(0.015);
      for (let i = 0; i < len && s0 + i < total; i++) {
        const w = i < xf ? i / xf : i > len - xf ? (len - i) / xf : 1; // original fades out where the new line fades in
        newVoc[s0 + i] = newVoc[s0 + i] * (1 - w) + (piece[i] || 0);
      }
      l.converted_file = rel(path.join(P.convLines, c.id, `${l.id}.wav`));
    }
    // The workspace card plays this: the converted voice as it is heard in the film, not the reference.
    if (taken.length) {
      const ids = new Set(); let len = 0;
      for (const { l, piece } of taken) { ids.add(l.id); len += piece.length; if (len >= sec(12)) break; }
      const segs = taken.filter(({ l }) => ids.has(l.id)).map(({ piece }) => piece);
      const gap = sec(0.4); const smp = new Float32Array(segs.reduce((s, x) => s + x.length, 0) + gap * (segs.length - 1));
      let p = 0; segs.forEach((s, i) => { smp.set(s, p); p += s.length + (i < segs.length - 1 ? gap : 0); });
      c.sample_final = rel(path.join(P.samplesFinal, `${c.id}.wav`));
      c.sample_final_seconds = r3(smp.length / SR);
      c.sample_final_lines = [...ids];
      await encodeWav(path.join(REPO, c.sample_final), fade(smp.slice(0, sec(15))));
    }
  }
  const mix = new Float32Array(total * 2); let peak = 0;
  for (let i = 0; i < total; i++) for (let ch = 0; ch < 2; ch++) { const v = (bg[i * 2 + ch] || 0) + newVoc[i]; mix[i * 2 + ch] = v; peak = Math.max(peak, Math.abs(v)); }
  if (peak > 0.98) { const g = 0.98 / peak; for (let i = 0; i < mix.length; i++) mix[i] *= g; }
  await encodeWav(P.voiced, mix, 2);
  writeJson(P.lines, L);
  mkdirSync(P.finals, { recursive: true });
  const outs = [];
  for (const v of [film, ...opts('--video')]) {
    const out = path.join(P.finals, path.basename(v).replace(/\.[^.]+$/, '') + '_voiced.mp4');
    await run(['-i', v, '-i', P.voiced, '-map', '0:v:0', '-map', '1:a:0', '-c:v', 'copy', '-c:a', 'aac', '-b:a', '192k', '-shortest', out]);
    outs.push({ file: rel(out), seconds: r3(await probeDuration(out)) });
  }
  const filmS = r3(await probeDuration(film));
  writeFileSync(P.report, [`# Voice cast — ${opt('--scene')}`, '', `Film ${filmS}s, voiced audio ${r3(total / SR)}s.`, '', '| character | track s | converted s | ratio |', '|---|---|---|---|',
    ...checks.map((c) => `| ${c.id} | ${c.track_s} | ${c.converted_s} | ${c.ratio} |`), '', ...outs.map((o) => `- ${o.file} (${o.seconds}s)`), ''].join('\n'));
  console.log(JSON.stringify({ voiced_audio: rel(P.voiced), videos: outs, film_seconds: filmS, checks, report: rel(P.report), next: 'watch and listen to each *_voiced.mp4, then cast --card' }, null, 2));
}

// ---------- cast ----------
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const ROLE_LABEL = ['Main character', 'Supporting', 'Recurring NPC', 'Extra'];
function findSheet(P, c, card) {
  const names = [c.sheet, `${c.id}_character_sheet`].filter(Boolean);
  const dirs = [path.join(P.prod, 'characters'), path.join(ROOT, 'assets_vault', 'characters'), card && path.join(card, 'visuals')].filter(Boolean);
  for (const d of dirs) {
    if (!existsSync(d)) continue;
    for (const f of readdirSync(d)) for (const n of names) if (f === n || f.replace(/\.[^.]+$/, '') === path.basename(n).replace(/\.[^.]+$/, '')) return path.join(d, f);
  }
  return null;
}

async function cast() {
  const scene = opt('--scene'); const P = scenePaths(scene);
  const cardArg = opt('--card'); if (!cardArg) die('--card <workspace card folder> is required');
  const card = path.resolve(REPO, cardArg); if (!existsSync(card)) die(`card folder ${cardArg} not found`);
  const script = readJson(P.script); const L = existsSync(P.lines) ? readJson(P.lines) : { characters: [], lines: [] };
  const film = opt('--film', script.film_file && path.join(REPO, script.film_file));
  const castDir = path.join(card, 'cast'); mkdirSync(castDir, { recursive: true });
  const old = Object.fromEntries(readdirSync(castDir).filter((d) => /^\d\d_/.test(d)).map((d) => [d.slice(3), d]));

  const allLines = L.lines.length ? L.lines : (script.lines || []);
  const linesOf = (id) => allLines.filter((l) => l.who === id);
  const firstExisting = (...files) => files.find((f) => f && existsSync(f)) || null;
  const characters = script.characters || [];
  const people = characters.map((c) => ({ ...c, scenes: c.scenes || [], cuts: c.cuts || 0, first: c.first || 0, rank: roleRank(c.role), nLines: linesOf(c.id).length }))
    .filter((c) => c.rank < 2 || c.scenes.length >= 2) // a one-off NPC (one scene only) is not kept
    .sort((a, b) => a.rank - b.rank || b.scenes.length - a.scenes.length || b.nLines - a.nLines || a.first - b.first);
  const skipped = characters.filter((c) => !people.find((p) => p.id === c.id)).map((c) => `${c.id} (${c.role}, ${(c.scenes || []).length} scene)`);

  const entries = [];
  for (const [i, c] of people.entries()) {
    const dirName = `${String(i + 1).padStart(2, '0')}_${c.id}`; const dir = path.join(castDir, dirName);
    if (old[c.id] && old[c.id] !== dirName) renameSync(path.join(castDir, old[c.id]), dir);
    mkdirSync(dir, { recursive: true });
    const profFile = path.join(dir, 'profile.json'); const prev = existsSync(profFile) ? readJson(profFile) : {};
    // photo: keep a photo already there; else the close-up panel of the character sheet; else a film frame at the first line
    let photo = readdirSync(dir).find((f) => /^photo\.(png|jpe?g|webp)$/i.test(f));
    if (!photo) {
      const sheet = findSheet(P, c, card);
      try {
        if (sheet) { await run(['-i', sheet, '-vf', 'crop=iw/3:ih:0:0,scale=640:-2', '-frames:v', '1', path.join(dir, 'photo.png')]); photo = 'photo.png'; }
        else if (film && existsSync(film)) {
          const l = linesOf(c.id).find((x) => x.start != null);
          const t = l ? (l.start + l.end) / 2 : (c.first || 0) + 1;
          await run(['-ss', String(t), '-i', film, '-frames:v', '1', '-vf', 'scale=640:-2', path.join(dir, 'photo.png')]); photo = 'photo.png';
        }
      } catch (e) { console.warn(`WARN photo for ${c.id}: ${e.message.split('\n')[0]}`); }
    }
    // voice: the converted sample is what the character sounds like in the film;
    // the reference (user / vault / first line) stays beside it as the voice anchor.
    const lc = L.characters.find((x) => x.id === c.id);
    const finalFile = lc?.sample_final && existsSync(path.join(REPO, lc.sample_final)) ? path.join(REPO, lc.sample_final) : null;
    const refFile = firstExisting(
      lc?.sample && path.join(REPO, lc.sample),
      path.join(P.samplesUser, `${c.id}_clean.wav`),
      path.join(P.samplesUser, `${c.id}.wav`),
      path.join(P.vault, c.id, 'voice_sample.wav'),
    );
    const sampleOut = path.join(dir, 'voice_sample.wav'); const refOut = path.join(dir, 'voice_reference.wav');
    let sample = null; let reference = null;
    if (finalFile) {
      copyFileSync(finalFile, sampleOut); sample = 'voice_sample.wav';
      if (refFile && path.resolve(refFile) !== path.resolve(finalFile)) { copyFileSync(refFile, refOut); reference = 'voice_reference.wav'; }
    } else if (refFile) {
      copyFileSync(refFile, sampleOut); sample = 'voice_sample.wav';
    } else if (existsSync(sampleOut)) {
      sample = 'voice_sample.wav';
      if (existsSync(refOut)) reference = 'voice_reference.wav';
    }
    const sampleSource = finalFile ? 'Seed-VC output (the voice in this film)'
      : lc?.sample_source || (refFile ? 'reference sample' : prev.voice?.sample_source || null);
    const referenceSource = reference ? (lc?.sample_source || prev.voice?.reference_source || 'voice anchor used by Seed-VC') : null;
    const prof = {
      id: c.id, name: prev.name || c.name, role: c.role, importance: ROLE_LABEL[c.rank] || 'NPC',
      description: prev.description || c.description, personality: prev.personality || c.personality || '',
      voice: {
        ...(c.voice || {}), ...(prev.voice || {}),
        sample: sample ? `cast/${dirName}/${sample}` : null, sample_source: sampleSource,
        reference: reference ? `cast/${dirName}/${reference}` : null, reference_source: referenceSource,
      },
      scenes: c.scenes, cuts: c.cuts, lines: linesOf(c.id).map((l) => ({ id: l.id, cut: l.cut, text: l.text, en: l.en })),
      productions: [...new Set([...(prev.productions || []), scene])],
    };
    writeJson(profFile, prof);
    // the reference goes to the vault so the next film keeps this voice
    if (sample) {
      const vd = path.join(P.vault, c.id); mkdirSync(vd, { recursive: true });
      const vs = path.join(vd, 'voice_sample.wav'); const mine = refFile || path.join(dir, sample);
      const userSample = (sampleSource || '').startsWith('user') || (referenceSource || '').startsWith('user');
      if (existsSync(vs) && !readFileSync(vs).equals(readFileSync(mine)) && userSample) renameSync(vs, path.join(vd, `voice_sample_before_${new Date().toISOString().slice(0, 10)}.wav`));
      if (!existsSync(vs)) copyFileSync(mine, vs);
      writeJson(path.join(vd, 'profile.json'), { ...prof, voice: { ...prof.voice, sample: 'voice_sample.wav' } });
    }
    entries.push({ dirName, prof, photo, sample, reference });
  }
  for (const [id, d] of Object.entries(old)) if (!people.find((p) => p.id === id) && existsSync(path.join(castDir, d))) console.warn(`NOTE cast/${d} is no longer in the cast (left in place)`);

  writeFileSync(path.join(card, 'cast.html'), castHtml(script, entries, skipped));
  // registry: add the tab
  const regFile = path.join(REPO, 'workspace', 'workspace.json'); const reg = readJson(regFile);
  const ent = (reg.entities || []).find((e) => e.folder === path.basename(card));
  if (ent) {
    ent.steps ||= [];
    if (!ent.steps.find((s) => s.path === 'cast.html')) ent.steps.push({ name: `${ent.steps.length + 1} · Cast & voices`, path: 'cast.html' });
    ent.updated = new Date().toISOString().slice(0, 10);
    writeFileSync(regFile, JSON.stringify(reg, null, 2) + '\n');
  }
  console.log(JSON.stringify({ cast: rel(path.join(card, 'cast.html')), order: entries.map((e) => `${e.dirName} — ${e.prof.importance}`), skipped_one_off: skipped, registry: ent ? 'tab added/kept' : 'card not in workspace.json' }, null, 2));
}

function castHtml(script, entries, skipped) {
  const cards = entries.map(({ dirName, prof, photo, sample, reference }, i) => {
    const sampleLabel = /Seed-VC output/i.test(prof.voice.sample_source || '') ? 'In the film' : 'Voice sample';
    return `
    <article class="cast-card${i === 0 ? ' lead' : ''}">
      <figure class="cast-photo">${photo ? `<img src="cast/${dirName}/${photo}" alt="${esc(prof.name)}" loading="lazy">` : '<div class="cast-nophoto">no photo yet</div>'}</figure>
      <div class="cast-body">
        <p class="cast-rank"><span>${String(i + 1).padStart(2, '0')}</span>${esc(prof.importance)}</p>
        <h2>${esc(prof.name)}</h2>
        ${prof.description ? `<p class="cast-desc">${esc(prof.description)}</p>` : ''}
        <dl class="cast-facts">
          <dt>Personality</dt><dd>${prof.personality ? esc(prof.personality) : '<span class="cast-todo">not written yet</span>'}</dd>
          <dt>Voice</dt><dd>${esc([prof.voice.language, prof.voice.description].filter(Boolean).join(' · ') || '—')}</dd>
          <dt>On screen</dt><dd>${prof.scenes.length} scene${prof.scenes.length === 1 ? '' : 's'}, ${prof.cuts} cut${prof.cuts === 1 ? '' : 's'}, ${prof.lines.length} line${prof.lines.length === 1 ? '' : 's'}</dd>
        </dl>
        ${sample ? `<div class="cast-voice"><span class="cast-voice-label">${sampleLabel}</span><audio controls preload="none" src="cast/${dirName}/${sample}"></audio><a href="cast/${dirName}/${sample}" download>Download sample</a><small>${esc(prof.voice.sample_source || '')}</small></div>${reference ? `<div class="cast-voice cast-ref"><span class="cast-voice-label">Voice anchor</span><audio controls preload="none" src="${esc(prof.voice.reference)}"></audio><small>${esc(prof.voice.reference_source || '')}</small></div>` : ''}` : '<p class="cast-todo">No voice sample yet</p>'}
        ${prof.lines.length ? `<details><summary>Lines</summary><ol>${prof.lines.map((l) => `<li><b>${esc(l.cut || '')}</b> ${esc(l.text)}${l.en ? ` <i>— ${esc(l.en)}</i>` : ''}</li>`).join('')}</ol></details>` : ''}
      </div>
    </article>`;
  }).join('');
  return `<!doctype html>
<html lang="en" data-mak-report="document">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>${esc(script.title || script.film || 'Film')} — cast &amp; voices</title>
  <link rel="stylesheet" href="../_shared/report.css">
  <script defer src="../_shared/report.js"></script>
  <style>
    .cast-intro{color:var(--text-dim);max-width:62ch;margin:0 0 28px}
    .cast-list{display:grid;gap:18px}
    .cast-card{display:grid;grid-template-columns:minmax(150px,220px) 1fr;gap:22px;padding:18px;border:1px solid var(--border);border-radius:14px;background:var(--card)}
    .cast-card.lead{border-color:color-mix(in srgb,var(--accent) 45%,var(--border))}
    .cast-photo{margin:0}.cast-photo img{width:100%;aspect-ratio:3/4;object-fit:cover;object-position:top;border-radius:10px;display:block;cursor:zoom-in}
    .cast-nophoto{aspect-ratio:3/4;border:1px dashed var(--border);border-radius:10px;display:grid;place-items:center;color:var(--text-muted);font-size:13px}
    .cast-rank{margin:0 0 4px;font-size:12px;letter-spacing:.08em;text-transform:uppercase;color:var(--accent)}
    .cast-rank span{font-variant-numeric:tabular-nums;margin-right:10px;color:var(--text-muted)}
    .cast-body h2{margin:0 0 10px;font-size:1.6rem;line-height:1.15}
    .cast-desc{margin:0 0 14px;color:var(--text-dim)}
    .cast-facts{display:grid;grid-template-columns:max-content 1fr;gap:6px 16px;margin:0 0 16px;font-size:14px}
    .cast-facts dt{color:var(--text-muted)}.cast-facts dd{margin:0}
    .cast-voice{display:flex;flex-wrap:wrap;align-items:center;gap:8px 14px;margin-bottom:10px}
    .cast-voice audio{width:min(100%,340px)}.cast-voice a{font-size:13px}.cast-voice small{flex-basis:100%;color:var(--text-muted)}
    .cast-voice-label{font-size:11px;letter-spacing:.08em;text-transform:uppercase;color:var(--accent);flex-basis:100%}
    .cast-ref{margin-top:2px;padding-top:10px;border-top:1px dashed var(--border)}
    .cast-ref audio{width:min(100%,280px);height:34px}.cast-ref .cast-voice-label{color:var(--text-muted)}
    .cast-todo{color:var(--text-muted);font-style:italic}
    .cast-body details{font-size:14px}.cast-body ol{margin:8px 0 0;padding-left:20px}.cast-body li{margin:4px 0}
    .cast-skip{margin-top:28px;font-size:13px;color:var(--text-muted)}
    @media (max-width:640px){.cast-card{grid-template-columns:1fr;padding:14px}.cast-photo img,.cast-nophoto{aspect-ratio:4/3;object-position:center 15%}}
  </style>
</head>
<body><main class="container">
  <h1>Cast &amp; voices</h1>
  <p class="cast-intro">Ordered by importance in the story. The first player is the character's saved voice sample; once the final stage has run it is the converted voice heard in the film. The anchor beside it is the sample every line was converted to with Seed-VC, so the voice stays the same in every cut.</p>
  <section class="cast-list">${cards}
  </section>
  ${skipped.length ? `<p class="cast-skip">Not kept (seen in one scene only): ${esc(skipped.join(', '))}</p>` : ''}
  <p class="cast-skip">Voice anchor: the user's sample when there is one, else the voice kept from an earlier film, else the character's first line in this film.</p>
</main></body>
</html>
`;
}

function status() {
  const P = scenePaths(opt('--scene'));
  const has = (p) => existsSync(p) ? '✓' : '·';
  const L = existsSync(P.lines) ? readJson(P.lines) : null;
  console.log([
    `${has(P.script)} prep: ${rel(P.script)}`, `${has(P.filmAudio)}       ${rel(P.filmAudio)}`,
    `${has(P.vocals)} separate: ${rel(P.vocals)}`, `${has(P.background)}        ${rel(P.background)}`,
    `${has(P.vocalsClean)} denoise: ${rel(P.vocalsClean)}`, `${has(P.lines)} split: ${rel(P.lines)}`,
    ...(L ? L.characters.map((c) => `${has(path.join(REPO, c.converted))} Seed-VC ${c.id}: ${c.converted}`) : []),
    `${has(P.voiced)} assemble: ${rel(P.voiced)}`,
    '',
    'Cleaner: Cleanvoice — https://app.cleanvoice.ai/beta',
    'Changer: tools/colab/ai-voice-changer/ai-voice-changer.ipynb (Colab, Seed-VC)',
  ].join('\n'));
}

const cmds = { prep, split, assemble, cast, status };
if (!cmds[cmd]) { console.log(readFileSync(fileURLToPath(import.meta.url), 'utf8').split('\n').slice(1, 15).join('\n').replace(/^\/\/ ?/gm, '')); process.exit(cmd ? 1 : 0); }
Promise.resolve(cmds[cmd]()).catch((e) => die(e.stack || e.message));
