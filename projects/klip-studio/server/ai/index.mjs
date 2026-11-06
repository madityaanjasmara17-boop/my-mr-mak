// Local AI tasks. Each runs as a background job (lane 'ai' = one at a time) and writes
// its result through the same edit queue as everyone else, as actor 'local-ai',
// with the tracks/clips it produces locked until it finishes. No clash with the MCP agent:
// the agent gets a clear "locked" error for those items and can keep editing everything else.
import fs from 'node:fs';
import path from 'node:path';
import { fork } from 'node:child_process';
import { applyBatch, getProject, lock, unlock, projectDir, DATA } from '../store.mjs';
import { startJob } from '../jobs.mjs';
import { renderAudioPcm, renderPreviewFile } from '../render.mjs';
import { probeMedia, CACHE } from '../media.mjs';
import { analyzeVideo, compareVideos, silences, sceneCuts, beats, matchAdjust, colorStats, fingerprints, matchShots, fitToAdjust, detectFit, fitColorMatrix } from './analyze.mjs';
import { LANGS, projectDuration, round3, withDefaults } from '../../shared/core.mjs';

export const CONFIG_FILE = path.join(DATA, 'config.json');
export function config() {
  const d = { whisperModel: 'base', theme: 'dark', maxChars: 32, maxLineDur: 3.2 };
  try { return { ...d, ...JSON.parse(fs.readFileSync(CONFIG_FILE, 'utf8')) }; } catch { return d; }
}
export function setConfig(c) { fs.mkdirSync(DATA, { recursive: true }); fs.writeFileSync(CONFIG_FILE, JSON.stringify({ ...config(), ...c }, null, 1)); return config(); }

// ---------- worker process ----------
let worker = null, idleTimer = null, reqSeq = 0;
const pending = new Map(); // id -> {res, rej, onProgress}
function getWorker() {
  if (worker) return worker;
  worker = fork(path.join(import.meta.dirname, 'worker.mjs'), [], { env: { ...process.env, KLIP_DATA: DATA }, stdio: ['ignore', 'ignore', 'pipe', 'ipc'] });
  worker.stderr.on('data', () => {});
  worker.on('message', (m) => {
    const p = pending.get(m.id);
    if (m.type === 'progress') p?.onProgress?.(m);
    else if (m.type === 'done' || m.type === 'error') { pending.delete(m.id); if (p) m.type === 'done' ? p.res(m.result) : p.rej(new Error(m.error)); }
  });
  worker.on('exit', () => { worker = null; for (const p of pending.values()) p.rej(new Error('proses AI berhenti')); pending.clear(); });
  return worker;
}
export function shutdownWorker() { clearTimeout(idleTimer); worker?.kill(); worker = null; }

// job is optional (the assistant's quick embedding calls have none)
export function callWorker(task, args, job) {
  clearTimeout(idleTimer);
  const w = getWorker(); const id = ++reqSeq;
  const onAbort = () => { w.kill(); };
  job?.signal.addEventListener('abort', onAbort, { once: true });
  return new Promise((res, rej) => {
    pending.set(id, { res, rej, onProgress: job ? (m) => job.setProgress(m.p ?? job.progress, m.msg) : null });
    w.send({ id, task, args });
  }).finally(() => {
    job?.signal.removeEventListener('abort', onAbort);
    clearTimeout(idleTimer);
    idleTimer = setTimeout(() => worker?.kill(), 15 * 60 * 1000); // free RAM after 15 idle minutes
  });
}

// ---------- AI background removal ----------
// Photo → PNG with alpha. Video → VP9 WebM with alpha (masks at reduced fps/size for speed).
// quality: 'fast' (512px masks, 8 fps) | 'smooth' (768px, 15 fps) | 'best' (1024px, full fps)
export function removeBgJob({ id, quality = 'fast', actor = 'user' }) {
  const p = getProject();
  return startJob({ kind: 'remove_bg', label: 'Hapus latar (AI)', actor, lane: 'ai' }, async (job) => {
    const c = p.clips[id]; if (!c) throw new Error('pilih klip foto/video dulu');
    const m = p.media[c.mediaId]; if (!m || m.type === 'audio') throw new Error('hapus latar hanya untuk foto atau video');
    const dir = path.join(projectDir(p.id), 'media'); fs.mkdirSync(dir, { recursive: true });
    const base = path.join(dir, path.parse(m.name).name + '_tanpa-latar_' + Date.now().toString(36));
    lock(['c:' + id], job.id, 'local-ai', 'menghapus latar');
    try {
      let out, patch;
      if (m.type === 'image' || c.kind === 'freeze') {
        let input = m.path;
        if (c.kind === 'freeze') { input = base + '_frame.png'; const { run, FFMPEG } = await import('../media.mjs'); await run(FFMPEG, ['-hide_banner', '-y', '-ss', String(c.in || 0), '-i', m.path, '-frames:v', '1', input]); }
        out = (await callWorker('removeBgImage', { input, output: base + '.png', size: 1024 }, job)).output;
        patch = { kind: 'image' };
      } else {
        const q = { fast: [8, 512], smooth: [15, 768], best: [Math.round(m.fps || 30), 1024] }[quality] || [8, 512];
        const sp = c.speed || 1, from = c.in || 0, dur = Math.min(m.dur - from, c.dur * sp + 0.05);
        out = (await callWorker('removeBgVideo', { ffmpeg: (await import('../media.mjs')).FFMPEG, input: m.path, output: base + '.webm', from, dur, w: m.w, h: m.h, fps: q[0], size: q[1], srcFps: Math.round(m.fps || 30) }, job)).output;
        patch = { in: 0 };
      }
      const r = await applyBatch([{ op: 'import', path: out }, { op: 'set', id, mediaId: '$0', ...patch }], actor, { lockOwner: job.id, label: 'hapus latar' });
      (await import('../exporter.mjs')).prepareMedia(r.results[0].id);
      return { media: r.results[0].id, file: out };
    } finally { unlock(job.id); }
  });
}

// ---------- caption line building ----------
function buildLines(chunks, wordLevel, { maxChars = 32, maxDur = 3.2 } = {}) {
  const lines = [];
  if (wordLevel) {
    // 1. sentences (break at punctuation or long pauses)
    const sents = []; let cur = [];
    for (const w of chunks) {
      const t = w.t.trim(); if (!t) continue;
      if (cur.length && w.s - cur[cur.length - 1].e > 0.7) { sents.push(cur); cur = []; }
      cur.push({ s: w.s, e: w.e, t });
      if (/[.!?。？！]$/.test(t)) { sents.push(cur); cur = []; }
    }
    if (cur.length) sents.push(cur);
    // 2. a sentence stays one line when short enough, else balanced pieces
    for (const s of sents) {
      const len = s.map((w) => w.t).join(' ').length, dur = s[s.length - 1].e - s[0].s;
      const n = len <= maxChars * 1.6 && dur <= maxDur * 2 ? 1 : Math.max(Math.ceil(len / maxChars), Math.ceil(dur / (maxDur * 1.5)));
      const target = len / n; let piece = [], plen = 0;
      const flush = () => { if (!piece.length) return; lines.push({ s: piece[0].s, e: piece[piece.length - 1].e, t: piece.map((w) => w.t).join(' '), w: piece.map((w) => [w.s, w.e, w.t]) }); piece = []; plen = 0; };
      for (const w of s) {
        if (piece.length && plen + w.t.length / 2 > target && lines.length < 1e6) flush();
        piece.push(w); plen += w.t.length + 1;
      }
      flush();
    }
  } else {
    for (const c of chunks) {
      const words = c.t.trim().split(/\s+/).filter(Boolean); if (!words.length) continue;
      const total = words.join(' ').length; let acc = [], start = c.s, used = 0;
      const flush = () => { const len = acc.join(' ').length; const d = ((len + 1) / (total + 1)) * (c.e - c.s); lines.push({ s: start, e: Math.min(c.e, start + d), t: acc.join(' ') }); start += d; acc = []; };
      for (const w of words) { if ((acc.join(' ') + ' ' + w).length > maxChars && acc.length) flush(); acc.push(w); used++; }
      if (acc.length) flush();
    }
  }
  for (let i = 0; i < lines.length; i++) { // tiny gaps closed, overlaps removed
    const n = lines[i + 1];
    if (n && n.s - lines[i].e < 0.25) lines[i].e = n.s;
    lines[i].s = round3(lines[i].s); lines[i].e = round3(Math.max(lines[i].e, lines[i].s + 0.3));
  }
  return lines;
}

// Cheap language guess from the transcript (script ranges + common words).
export function guessLang(text) {
  const t = text.toLowerCase();
  const scripts = [[/[぀-ヿ]/, 'ja'], [/[가-힯]/, 'ko'], [/[一-鿿]/, 'zh'], [/[؀-ۿ]/, 'ar'], [/[฀-๿]/, 'th'], [/[Ѐ-ӿ]/, 'ru'], [/[ऀ-ॿ]/, 'hi']];
  for (const [re, l] of scripts) if (re.test(t)) return l;
  const W = {
    id: 'yang dan di ini itu tidak dengan untuk ada saya kita akan dari ke juga sudah aku kamu apa bisa karena', en: 'the and is to of you that it in we this for are with have be not what was',
    ms: 'boleh kami sahaja tak awak', es: 'el la que de y en los por una es no las', fr: 'le la les et est des une que pas pour vous', de: 'der die und ist nicht das ich sie ein zu mit', pt: 'o a que de e não um uma para com você', it: 'il la che di e non è un una per sono', nl: 'de het een en is niet dat van ik je',
  };
  const words = t.split(/[^\p{L}']+/u); let best = 'en', bs = 0;
  for (const [l, list] of Object.entries(W)) { const set = new Set(list.split(' ')); const sc = words.filter((w) => set.has(w)).length; if (sc > bs) { bs = sc; best = l; } }
  return best;
}

function translateJobArgs(texts, src, tgt) {
  if (!LANGS[tgt]) throw new Error('bahasa tujuan tidak didukung: ' + tgt);
  return { texts, src, tgt, nllbSrc: LANGS[src]?.[1] || 'eng_Latn', nllbTgt: LANGS[tgt][1] };
}

/**
 * Auto subtitles from the timeline audio.
 * opts: { from, to, lang ('auto'|code), translate (code|null), mode: 'replace'|'both', model, style, track, actor, karaoke }
 */
export function subtitlesJob(opts = {}) {
  const p = getProject(); const actor = opts.actor || 'user';
  return startJob({ kind: 'subtitles', label: `Subtitle otomatis${opts.translate ? ' → ' + opts.translate : ''}`, actor, lane: 'ai' }, async (job) => {
    const cfg = config();
    const from = opts.from || 0, to = opts.to ?? projectDuration(p);
    if (to - from < 0.3) throw new Error('timeline kosong');
    // 1. reserve + lock the subtitle track first so nobody writes into it meanwhile
    const tr = await applyBatch([{ op: 'add_track', type: 'text', name: opts.name || 'Subtitle', subtitle: true, style: opts.style || { size: 0.055, y: 0.36, strokeW: 0.1 } }], actor, { label: 'track subtitle' });
    const tid = opts.track || tr.results[0].id;
    lock(['t:' + tid], job.id, 'local-ai', 'membuat subtitle');
    try {
      job.setProgress(0.02, 'mengambil audio timeline…');
      const pcm = path.join(CACHE, `pcm-${job.id}.f32`);
      await renderAudioPcm(p, { from, to, out: pcm });
      const direct = opts.translate === 'en' && opts.mode !== 'both' && opts.lang !== 'en';
      const r = await callWorker('transcribe', { pcmFile: pcm, lang: opts.lang || 'auto', task: direct ? 'translate' : 'transcribe', model: opts.model || cfg.whisperModel, words: !direct }, job);
      fs.rmSync(pcm, { force: true });
      let lines = buildLines(r.chunks.map((c) => ({ ...c, s: c.s + from, e: c.e + from })), r.words, { maxChars: opts.maxChars || cfg.maxChars, maxDur: cfg.maxLineDur });
      if (opts.translate && !direct) {
        job.setProgress(0.7, 'menerjemahkan…');
        const src = opts.lang && opts.lang !== 'auto' ? opts.lang : guessLang(lines.map((l) => l.t).join(' '));
        if (src !== opts.translate) {
          const t = await callWorker('translate', translateJobArgs(lines.map((l) => l.t), src, opts.translate), job);
          lines = lines.map((l, i) => (opts.mode === 'both' ? { ...l, t: l.t + '\n' + t.texts[i], w: null } : { ...l, t: t.texts[i], w: null }));
        }
      }
      const items = lines.map((l) => ({ s: l.s, e: l.e, t: l.t, ...(l.w && opts.karaoke !== false ? { w: l.w } : {}) }));
      const res = await applyBatch([{ op: 'add_subtitles', track: tid, items, replace: !!opts.track }], actor, { lockOwner: job.id, label: `subtitle (${items.length} baris)` });
      return { track: tid, lines: items.length, clips: res.results[0].ids.length, words: r.words };
    } finally { unlock(job.id); }
  });
}

export function translateTrackJob({ track, to, from: src = 'id', mode = 'replace', actor = 'user' }) {
  const p = getProject();
  return startJob({ kind: 'translate', label: `Terjemah subtitle → ${to}`, actor, lane: 'ai' }, async (job) => {
    const clips = Object.values(p.clips).filter((c) => c.trackId === track && c.kind === 'text').sort((a, b) => a.start - b.start);
    if (!clips.length) throw new Error('track tidak berisi teks');
    lock(['t:' + track], job.id, 'local-ai', 'menerjemahkan');
    try {
      const t = await callWorker('translate', translateJobArgs(clips.map((c) => c.text || ''), src, to), job);
      const ops = clips.map((c, i) => ({ op: 'set', id: c.id, text: mode === 'both' ? `${c.text}\n${t.texts[i]}` : t.texts[i], words: null }));
      await applyBatch(ops, actor, { lockOwner: job.id, label: `terjemah ${clips.length} baris` });
      return { lines: clips.length, engine: t.mode };
    } finally { unlock(job.id); }
  });
}

// Remove silent parts of a clip (jump-cut). Works on one clip id.
export function silenceCutJob({ id, noise = -35, min = 0.5, pad = 0.12, actor = 'user' }) {
  const p = getProject();
  return startJob({ kind: 'silence', label: 'Hapus bagian hening', actor, lane: 'ai' }, async (job) => {
    const c = p.clips[id]; if (!c) throw new Error('klip tidak ada'); const m = p.media[c.mediaId];
    const sil = await silences(m.path, { noise, min });
    const sp = c.speed || 1, ranges = [];
    for (const [a, b] of sil) { // source → timeline
      const s = c.start + (a + pad - (c.in || 0)) / sp, e = c.start + (b - pad - (c.in || 0)) / sp;
      const S = Math.max(s, c.start), E = Math.min(e, c.start + c.dur);
      if (E - S > 0.15) ranges.push([S, E]);
    }
    ranges.sort((x, y) => y[0] - x[0]); // cut from the end so earlier times stay valid
    if (!ranges.length) return { removed: 0 };
    const ops = ranges.map(([a, b]) => ({ op: 'cut_range', from: round3(a), to: round3(b), tracks: [c.trackId] }));
    await applyBatch(ops, actor, { label: `hapus ${ranges.length} bagian hening` });
    return { removed: ranges.length, seconds: round3(ranges.reduce((s, [a, b]) => s + b - a, 0)) };
  });
}

export function sceneSplitJob({ id, threshold = 0.3, actor = 'user' }) {
  const p = getProject();
  return startJob({ kind: 'scenes', label: 'Potong per adegan', actor, lane: 'ai' }, async () => {
    const c = p.clips[id]; if (!c) throw new Error('klip tidak ada'); const m = p.media[c.mediaId];
    const cuts = (await sceneCuts(m.path, threshold)).map((t) => c.start + (t - (c.in || 0)) / (c.speed || 1)).filter((t) => t > c.start + 0.1 && t < c.start + c.dur - 0.1);
    const ops = []; let cur = id;
    for (let i = 0; i < cuts.length; i++) ops.push({ op: 'split', id: i === 0 ? cur : `$${i - 1}`, at: round3(cuts[i]) });
    if (ops.length) await applyBatch(ops, actor, { label: `split ${cuts.length} adegan` });
    return { cuts: cuts.length };
  });
}

export function beatJob({ id, actor = 'user' }) {
  const p = getProject();
  return startJob({ kind: 'beats', label: 'Deteksi beat', actor, lane: 'ai' }, async () => {
    const c = p.clips[id]; if (!c) throw new Error('klip tidak ada'); const m = p.media[c.mediaId];
    const b = await beats(m.path, { from: c.in || 0, dur: c.dur * (c.speed || 1) });
    const ts = b.beats.map((t) => round3(c.start + (t - (c.in || 0)) / (c.speed || 1)));
    await applyBatch([{ op: 'marker', ts, label: 'beat' }], actor, { label: `${ts.length} marker beat` });
    return { beats: ts.length, bpm: b.bpm };
  });
}

// ---------- reference workflow ----------
const refDir = (id) => path.join(projectDir(getProject().id), 'reference', id);

export function analyzeRefJob({ path: file, transcribe = false, actor = 'user' }) {
  return startJob({ kind: 'analyze_ref', label: 'Analisis video referensi', actor, lane: 'ai' }, async (job) => {
    const id = 'r' + Date.now().toString(36);
    const dir = refDir(id); fs.mkdirSync(dir, { recursive: true });
    job.setProgress(0.1, 'potongan adegan & warna…');
    const a = await analyzeVideo(file, { outDir: dir });
    if (transcribe && a.audio) {
      job.setProgress(0.6, 'transkrip audio referensi…');
      const pcm = path.join(dir, 'a.f32');
      const { decodePcm } = await import('../media.mjs');
      fs.writeFileSync(pcm, Buffer.from((await decodePcm(file)).buffer));
      const r = await callWorker('transcribe', { pcmFile: pcm, lang: 'auto', model: config().whisperModel, words: false }, job);
      fs.rmSync(pcm, { force: true });
      a.transcript = r.chunks.map((c) => ({ s: round3(c.s), e: round3(c.e), t: c.t.trim() }));
    }
    a.id = id;
    fs.writeFileSync(path.join(dir, 'analysis.json'), JSON.stringify(a));
    return a;
  });
}

export function loadRef(id) { return JSON.parse(fs.readFileSync(path.join(refDir(id), 'analysis.json'), 'utf8')); }
export function listRefs() {
  const d = path.join(projectDir(getProject().id), 'reference');
  if (!fs.existsSync(d)) return [];
  return fs.readdirSync(d).filter((x) => fs.existsSync(path.join(d, x, 'analysis.json'))).map((x) => { const a = loadRef(x); return { id: x, file: a.file, dur: a.dur, shots: a.shots?.length }; });
}

/**
 * Rebuild the main track from the user's media following the reference's shot timing,
 * aspect, fps and colour; optionally use the reference audio and fades.
 * opts: { ref, media: [ids] (default: all video media in import order), useRefAudio, colour=true, replace=true }
 */
export function applyRefJob(opts) {
  const p = getProject(); const actor = opts.actor || 'user';
  return startJob({ kind: 'apply_ref', label: 'Terapkan gaya referensi', actor, lane: 'ai' }, async (job) => {
    const ref = loadRef(opts.ref);
    const ids = opts.media?.length ? opts.media : Object.values(p.media).filter((m) => m.type !== 'audio' && m.path !== ref.file).map((m) => m.id);
    if (!ids.length) throw new Error('impor dulu video/foto milikmu');
    const stats = {}, fps = {};
    for (const [i, id] of ids.entries()) {
      const m = p.media[id]; job.setProgress(0.05 + 0.6 * i / ids.length, `analisis ${m.name}`);
      if (m.type === 'video') { stats[id] = await colorStats(m.path, m.dur > 120 ? 1 : 4); fps[id] = await fingerprints(m.path, m.key); }
    }
    // 1. find, for every reference shot, the same moment in the user's footage (if it exists)
    job.setProgress(0.7, 'mencocokkan shot…');
    const refFp = await fingerprints(ref.file, 'ref-' + opts.ref);
    const vids = ids.filter((id) => fps[id]).map((id) => ({ id, fp: fps[id] }));
    const matches = vids.length ? matchShots(ref.shots, refFp, vids) : [];
    const main = p.tracks.find((t) => t.main) || p.tracks.find((t) => t.type === 'video');
    const ops = [];
    ops.push({ op: 'settings', w: ref.w, h: ref.h, fps: Math.round(ref.fps || 30) });
    if (opts.replace !== false) for (const c of Object.values(p.clips)) if (c.trackId === main.id) ops.push({ op: 'delete', id: c.id });
    // 2. unmatched shots: rotate through the media so every reference cut stays a visible cut
    const pos = {}; let rr = 0, matched = 0;
    const segStats = (id, a, b) => { const rows = (stats[id] || []).filter((r) => r.t >= a && r.t <= b); const avg = (k) => rows.reduce((s, r) => s + (r[k] || 0), 0) / (rows.length || 1); return rows.length ? { y: avg('y'), sat: avg('sat'), u: avg('u'), v: avg('v'), lo: avg('lo'), hi: avg('hi') } : null; };
    for (const [si, s] of ref.shots.entries()) {
      const mt = matches[si];
      let m, inP, speed = 1, adj = {};
      if (mt && mt.mediaId && mt.cost < 0.45) {
        m = p.media[mt.mediaId]; inP = mt.in; speed = mt.speed; matched++;
        adj = fitToAdjust(mt.fit);
        const st = segStats(m.id, inP, inP + s.d * speed);
        if (st && s.sat != null) { const k = (s.sat + 1) / (st.sat * (1 + (adj.brightness || 0)) + 1) - 1; if (Math.abs(k) > 0.04) adj.saturation = round3(Math.max(-1, Math.min(2, k))); }
        if (st) { const w = ((s.v - st.v) - (s.u - st.u)) / 40; if (Math.abs(w) > 0.06) adj.temperature = round3(Math.max(-1, Math.min(1, w))); }
      } else {
        m = p.media[ids[rr++ % ids.length]];
        if (m.type === 'video') {
          let at = pos[m.id] || 0; if (at + s.d > m.dur) at = 0;
          inP = round3(Math.min(at, Math.max(0, m.dur - s.d))); pos[m.id] = at + s.d + 0.5;
          adj = opts.colour !== false ? matchAdjust(s, segStats(m.id, inP, inP + s.d)) || {} : {};
        }
      }
      if (opts.colour === false) adj = {};
      let fit = 'cover';
      if (mt && mt.mediaId === m.id && m.w && Math.abs(m.w / m.h - ref.w / ref.h) > 0.02) {
        const mid = Math.min(s.d / 2, 0.4);
        fit = await detectFit(ref.file, s.s + mid, m.path, inP + mid * speed, ref.w, ref.h);
      }
      const clip = { op: 'add_clip', media: m.id, track: main.id, start: s.s, dur: s.d, fit };
      if (mt && mt.mediaId === m.id && opts.colour !== false) { // precise colour: affine RGB fit on aligned frames
        const ks = [0.2, 0.5, 0.8].map((k) => k * s.d);
        const M = await fitColorMatrix(ref.file, ks.map((k) => s.s + k), m.path, ks.map((k) => inP + k * speed), fit, ref.w, ref.h).catch(() => null);
        if (M) { clip.matrix = M; adj = {}; }
      }
      if (m.type === 'video') { clip.in = inP; if (speed !== 1) clip.speed = speed; clip.loop = s.d * speed > m.dur; }
      if (Object.keys(adj).length) clip.adjust = adj;
      const fadeFromBlack = (ref.black || []).some(([a, b]) => Math.abs(b - s.s) < 0.3 && b - a < 2);
      if (fadeFromBlack && s.s > 0) clip.transition = { type: 'fadeblack', dur: 0.6 };
      if (m.type === 'image') clip.animIn = { type: 'zoom-in', dur: Math.min(1, s.d) };
      ops.push(clip);
    }
    if (opts.useRefAudio && ref.audio) {
      const imp = await probeMedia(ref.file);
      ops.push({ op: 'import', path: imp.path }, { op: 'add_clip', media: '$' + ops.length, start: 0, kind: 'audio' });
      const vi = ops.filter((o) => o.op === 'add_clip' && o.media && o.track === main.id);
      for (const o of vi) o.muted = true;
    }
    if (ref.beats?.length) ops.push({ op: 'marker', ts: ref.beats.slice(0, 400), label: 'beat ref' });
    await applyBatch(ops, actor, { label: 'gaya referensi diterapkan' });
    return { shots: ref.shots.length, matched, media: ids.length, size: `${ref.w}x${ref.h}`, note: 'Teks/overlay di referensi tidak terdeteksi otomatis; tambahkan lewat Claude (MCP) setelah melihat contact sheet.' };
  });
}

export function compareRefJob({ ref, actor = 'user' }) {
  const p = getProject();
  return startJob({ kind: 'compare_ref', label: 'Bandingkan dengan referensi', actor, lane: 'render' }, async (job) => {
    const r = loadRef(ref); const dir = refDir(ref);
    job.setProgress(0.1, 'render pratinjau…');
    const out = path.join(dir, 'render.mp4');
    await renderPreviewFile(p, { width: 320, fps: 10, out });
    job.setProgress(0.5, 'membandingkan…');
    const res = await compareVideos(r.file, out, { sheetOut: path.join(dir, 'compare.jpg') });
    fs.writeFileSync(path.join(dir, 'compare.json'), JSON.stringify(res));
    return res;
  });
}
