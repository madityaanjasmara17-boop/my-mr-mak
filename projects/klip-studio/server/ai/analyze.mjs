// Lightweight signal analysis with FFmpeg (no neural nets): scene cuts, colour stats,
// silence, beats, contact sheets, and a reference-vs-render similarity score.
import fs from 'node:fs';
import path from 'node:path';
import { FFMPEG, run, probeMedia, decodePcm, CACHE } from '../media.mjs';

const fx = (n, d = 3) => Math.round(n * 10 ** d) / 10 ** d;

async function ffStderr(args) {
  return new Promise((resolve, reject) => {
    import('node:child_process').then(({ spawn }) => {
      const ps = spawn(FFMPEG, ['-hide_banner', '-nostdin', ...args], { windowsHide: true });
      let err = ''; ps.stderr.on('data', (d) => (err += d)); ps.stdout.on('data', () => {});
      ps.on('error', reject); ps.on('close', () => resolve(err));
    });
  });
}

export async function sceneCuts(file, threshold = 0.3) {
  const err = await ffStderr(['-i', file, '-an', '-vf', `scale=160:-2,select='gt(scene,${threshold})',showinfo`, '-f', 'null', '-']);
  return [...err.matchAll(/pts_time:([\d.]+)/g)].map((m) => fx(Number(m[1]))).filter((t, i, a) => i === 0 || t - a[i - 1] > 0.2);
}

// Colour stats sampled at `rate` fps: [{t, y, sat, hue, u, v, lo, hi}]
export async function colorStats(file, rate = 4) {
  const out = await run(FFMPEG, ['-hide_banner', '-i', file, '-an', '-vf', `fps=${rate},scale=96:-2,format=rgb24,format=yuv444p,signalstats,metadata=mode=print:file=-`, '-f', 'null', '-']);
  const rows = []; let cur = null;
  for (const line of out.split('\n')) {
    const fm = /pts_time:([\d.]+)/.exec(line);
    if (fm) { cur = { t: fx(Number(fm[1]), 2) }; rows.push(cur); continue; }
    const m = /lavfi\.signalstats\.(YAVG|SATAVG|HUEAVG|UAVG|VAVG|YLOW|YHIGH)=([\d.]+)/.exec(line);
    if (m && cur) cur[{ YAVG: 'y', SATAVG: 'sat', HUEAVG: 'hue', UAVG: 'u', VAVG: 'v', YLOW: 'lo', YHIGH: 'hi' }[m[1]]] = fx(Number(m[2]), 1);
  }
  return rows;
}

export async function silences(file, { noise = -35, min = 0.4 } = {}) {
  const err = await ffStderr(['-i', file, '-vn', '-af', `silencedetect=noise=${noise}dB:d=${min}`, '-f', 'null', '-']);
  const out = []; let s = null;
  for (const m of err.matchAll(/silence_(start|end): ([\d.]+)/g)) {
    if (m[1] === 'start') s = Number(m[2]); else if (s != null) { out.push([fx(s), fx(Number(m[2]))]); s = null; }
  }
  return out;
}

// Simple onset/beat detector on the energy envelope (spectral-flux-like on RMS).
export async function beats(file, { from = 0, dur } = {}) {
  const pcm = await decodePcm(file, { from, dur, rate: 11025 });
  const hop = 256, n = Math.floor(pcm.length / hop), env = new Float32Array(n);
  for (let i = 0; i < n; i++) { let s = 0; for (let j = i * hop; j < (i + 1) * hop; j++) s += pcm[j] * pcm[j]; env[i] = Math.sqrt(s / hop); }
  const flux = new Float32Array(n);
  for (let i = 1; i < n; i++) flux[i] = Math.max(0, env[i] - env[i - 1]);
  const W = 40, out = []; const fps = 11025 / hop;
  for (let i = W; i < n - W; i++) {
    let mean = 0; for (let j = i - W; j < i + W; j++) mean += flux[j]; mean /= 2 * W;
    let isMax = true; for (let j = i - 4; j <= i + 4; j++) if (flux[j] > flux[i]) { isMax = false; break; }
    if (isMax && flux[i] > mean * 2.2 && flux[i] > 0.01) { const t = from + i / fps; if (!out.length || t - out[out.length - 1] > 0.18) out.push(fx(t)); }
  }
  // tempo estimate from median inter-onset interval
  const iv = out.slice(1).map((t, i) => t - out[i]).filter((d) => d > 0.25 && d < 1.5).sort((a, b) => a - b);
  const bpm = iv.length ? Math.round(60 / iv[Math.floor(iv.length / 2)]) : null;
  return { beats: out, bpm };
}

export async function contactSheet(file, times, out, { width = 240, cols = 6, label = true } = {}) {
  const tmp = fs.mkdtempSync(path.join(CACHE, 'cs-'));
  try {
    let i = 0;
    for (const t of times) {
      const f = path.join(tmp, `${String(i++).padStart(3, '0')}.jpg`);
      const dt = label ? `,drawtext=text='${i} ${t.toFixed(2)}s':x=4:y=4:fontsize=16:fontcolor=yellow:box=1:boxcolor=black@0.6` : '';
      await run(FFMPEG, ['-hide_banner', '-y', '-ss', String(Math.max(0, t)), '-i', file, '-frames:v', '1', '-vf', `scale=${width}:-2${dt}`, '-q:v', '4', f]).catch(() => {});
    }
    const files = fs.readdirSync(tmp).filter((f) => f.endsWith('.jpg'));
    if (!files.length) return null;
    const rows = Math.ceil(files.length / cols);
    await run(FFMPEG, ['-hide_banner', '-y', '-framerate', '1', '-i', path.join(tmp, '%03d.jpg'), '-vf', `tile=${Math.min(cols, files.length)}x${rows}:padding=4:color=gray`, '-frames:v', '1', '-q:v', '4', out]);
    return out;
  } finally { fs.rmSync(tmp, { recursive: true, force: true }); }
}

function shotStats(stats, a, b) {
  const rows = stats.filter((r) => r.t >= a && r.t < b);
  const use = rows.length ? rows : stats.filter((r) => Math.abs(r.t - a) < 0.5);
  const avg = (k) => (use.length ? fx(use.reduce((s, r) => s + (r[k] || 0), 0) / use.length, 1) : null);
  return { y: avg('y'), sat: avg('sat'), u: avg('u'), v: avg('v'), lo: avg('lo'), hi: avg('hi') };
}

/** Full analysis of a video (reference or user media). */
export async function analyzeVideo(file, { outDir, transcript } = {}) {
  const info = await probeMedia(file);
  const res = { file: info.path, dur: info.dur, w: info.w, h: info.h, fps: info.fps, audio: !!info.audio };
  if (info.type === 'video') {
    const cuts = await sceneCuts(file);
    const stats = await colorStats(file, info.dur > 120 ? 1 : 4);
    const bounds = [0, ...cuts, info.dur];
    res.shots = [];
    for (let i = 0; i < bounds.length - 1; i++) {
      const a = bounds[i], b = bounds[i + 1]; if (b - a < 0.05) continue;
      res.shots.push({ i: res.shots.length + 1, s: fx(a), e: fx(b), d: fx(b - a), ...shotStats(stats, a, b) });
    }
    res.cuts = cuts;
    // fades to/from black
    const err = await ffStderr(['-i', file, '-an', '-vf', 'scale=96:-2,blackdetect=d=0.05:pix_th=0.12', '-f', 'null', '-']);
    res.black = [...err.matchAll(/black_start:([\d.]+) black_end:([\d.]+)/g)].map((m) => [fx(Number(m[1])), fx(Number(m[2]))]);
    res.avg = shotStats(stats, 0, info.dur + 1);
    if (outDir) {
      fs.mkdirSync(outDir, { recursive: true });
      res.sheet = await contactSheet(file, res.shots.map((s) => s.s + Math.min(s.d / 2, 0.5)), path.join(outDir, 'shots.jpg'));
    }
  }
  if (info.audio) {
    res.silence = await silences(file);
    const b = await beats(file, { dur: Math.min(info.dur, 600) });
    res.bpm = b.bpm; res.beats = b.beats;
  }
  if (transcript) res.transcript = transcript;
  return res;
}

// ---------- frame fingerprints: 16x9 grey thumbnails at 10 fps, cached ----------
const FPW = 16, FPH = 9, FPS_FP = 10, FPN = FPW * FPH;
export async function fingerprints(file, key) {
  const cf = path.join(CACHE, `${key || path.basename(file)}.fp${FPS_FP}.bin`);
  if (key && fs.existsSync(cf)) { const b = fs.readFileSync(cf); return { fps: FPS_FP, n: b.length / FPN, data: new Uint8Array(b.buffer, b.byteOffset, b.length) }; }
  const buf = await run(FFMPEG, ['-hide_banner', '-i', file, '-an', '-vf', `fps=${FPS_FP},scale=${FPW}:${FPH}:flags=area,format=gray`, '-f', 'rawvideo', '-'], { binary: true });
  if (key) fs.writeFileSync(cf, buf);
  return { fps: FPS_FP, n: Math.floor(buf.length / FPN), data: new Uint8Array(buf.buffer, buf.byteOffset, buf.length) };
}
function normFrame(fp, i) { // zero-mean, unit-variance (robust to colour grading)
  const o = new Float32Array(FPN); let m = 0, v = 0;
  for (let k = 0; k < FPN; k++) m += fp.data[i * FPN + k]; m /= FPN;
  for (let k = 0; k < FPN; k++) { const d = fp.data[i * FPN + k] - m; o[k] = d; v += d * d; }
  const s = Math.sqrt(v / FPN) || 1; for (let k = 0; k < FPN; k++) o[k] /= s;
  return o;
}
function normAll(fp) { if (!fp.norm) { fp.norm = []; for (let i = 0; i < fp.n; i++) fp.norm.push(normFrame(fp, i)); } return fp.norm; }
const dist = (a, b) => { let s = 0; for (let k = 0; k < FPN; k++) { const d = a[k] - b[k]; s += d * d; } return s / FPN; };

/**
 * For each reference shot find the media segment that looks the same (any grade).
 * Returns [{shot, mediaId, in, speed, cost}] — cost ~0 identical, >0.8 unrelated.
 */
export function matchShots(shots, refFp, media) {
  const R = normAll(refFp);
  const out = [];
  for (const s of shots) {
    const a = Math.round(s.s * FPS_FP), b = Math.max(a, Math.round(s.e * FPS_FP) - 1);
    const K = Math.min(6, b - a + 1), idx = Array.from({ length: K }, (_, k) => Math.min(R.length - 1, a + Math.round(((b - a) * k) / Math.max(1, K - 1))));
    let best = { cost: 9 };
    for (const m of media) {
      const M = normAll(m.fp);
      for (const speed of [1, 0.5, 2]) {
        for (let st = 0; st < M.length; st++) {
          let c = 0, ok = true;
          for (const i of idx) { const j = st + Math.round((i - a) * speed); if (j >= M.length) { ok = false; break; } c += dist(R[i], M[j]); }
          if (!ok) break;
          c /= idx.length;
          if (c < best.cost - (speed === 1 ? 0 : 0.03)) best = { cost: c, mediaId: m.id, start: st, speed };
        }
      }
    }
    // linear luma fit ref = g*src + o on aligned frames → brightness/contrast
    let fit = null;
    if (best.mediaId) {
      const m = media.find((x) => x.id === best.mediaId); let sx = 0, sy = 0, sxx = 0, sxy = 0, n = 0;
      for (const i of idx) { const j = best.start + Math.round((i - a) * best.speed); for (let k = 0; k < FPN; k++) { const x = m.fp.data[j * FPN + k] / 255, y = refFp.data[i * FPN + k] / 255; sx += x; sy += y; sxx += x * x; sxy += x * y; n++; } }
      const g = (n * sxy - sx * sy) / Math.max(1e-6, n * sxx - sx * sx), o = (sy - g * sx) / n;
      fit = { g: fx(g), o: fx(o) };
    }
    out.push({ shot: s.i, mediaId: best.mediaId, in: best.mediaId ? fx(best.start / FPS_FP) : 0, speed: best.speed, cost: fx(best.cost), fit });
  }
  return out;
}

// Which canvas fit reproduces the reference frame: contain (bars), cover (crop) or fill (stretch)?
async function grayFrame(file, t, vf) {
  const b = await run(FFMPEG, ['-hide_banner', '-ss', String(Math.max(0, t)), '-i', file, '-frames:v', '1', '-an', '-vf', `${vf ? vf + ',' : ''}scale=64:36:flags=area,format=gray`, '-f', 'rawvideo', '-'], { binary: true });
  return b.length >= 64 * 36 ? b : null;
}
export async function detectFit(refFile, refT, srcFile, srcT, W, H) {
  const r = await grayFrame(refFile, refT); if (!r) return 'cover';
  const ar = `${W}/${H}`;
  const variants = {
    fill: '', cover: `crop='min(iw,ih*${ar})':'min(ih,iw/(${ar}))'`,
    contain: `pad='max(iw,ih*${ar})':'max(ih,iw/(${ar}))':(ow-iw)/2:(oh-ih)/2:black`,
  };
  let best = 'cover', bd = Infinity;
  for (const [k, vf] of Object.entries(variants)) {
    const s = await grayFrame(srcFile, srcT, vf); if (!s) continue;
    let d = 0, mr = 0, ms = 0; for (let i = 0; i < 64 * 36; i++) { mr += r[i]; ms += s[i]; }
    mr /= 2304; ms /= 2304;
    for (let i = 0; i < 64 * 36; i++) { const x = (r[i] - mr) - (s[i] - ms); d += x * x; }
    if (d < bd) { bd = d; best = k; }
  }
  return best;
}

// Fit an affine RGB colour transform ref = M·[r,g,b,1] from aligned frames (exact for
// brightness/contrast/saturation/tint grades, close for curves). Returns 12 numbers.
export const FIT_VF = {
  fill: '', cover: (ar) => `crop='min(iw,ih*${ar})':'min(ih,iw/(${ar}))'`,
  contain: (ar) => `pad='max(iw,ih*${ar})':'max(ih,iw/(${ar}))':(ow-iw)/2:(oh-ih)/2:black`,
};
async function rgbFrame(file, t, vf) {
  const b = await run(FFMPEG, ['-hide_banner', '-ss', String(Math.max(0, t)), '-i', file, '-frames:v', '1', '-an', '-vf', `${vf ? vf + ',' : ''}scale=48:27:flags=area,format=rgb24`, '-f', 'rawvideo', '-'], { binary: true });
  return b.length >= 48 * 27 * 3 ? b : null;
}
function solve4(A, b) { // Gaussian elimination, 4x4
  const M = A.map((r, i) => [...r, b[i]]);
  for (let c = 0; c < 4; c++) {
    let p = c; for (let r = c + 1; r < 4; r++) if (Math.abs(M[r][c]) > Math.abs(M[p][c])) p = r;
    [M[c], M[p]] = [M[p], M[c]]; if (Math.abs(M[c][c]) < 1e-9) return null;
    for (let r = 0; r < 4; r++) if (r !== c) { const f = M[r][c] / M[c][c]; for (let k = c; k < 5; k++) M[r][k] -= f * M[c][k]; }
  }
  return M.map((r, i) => r[4] / r[i]);
}
export async function fitColorMatrix(refFile, refTimes, srcFile, srcTimes, fit, W, H) {
  const ar = `${W}/${H}`, vf = fit === 'fill' ? '' : FIT_VF[fit](ar);
  const X = [], Y = [];
  for (let i = 0; i < refTimes.length; i++) {
    const r = await rgbFrame(refFile, refTimes[i]), s = await rgbFrame(srcFile, srcTimes[i], vf);
    if (!r || !s) continue;
    for (let p = 0; p < 48 * 27; p++) {
      const ro = [r[p * 3], r[p * 3 + 1], r[p * 3 + 2]];
      if (ro.some((v) => v <= 2 || v >= 253)) continue; // clipped pixels carry no information
      X.push([s[p * 3] / 255, s[p * 3 + 1] / 255, s[p * 3 + 2] / 255, 1]); Y.push(ro.map((v) => v / 255));
    }
  }
  const out = [];
  if (X.length < 200) return null;
  const A = [0, 1, 2, 3].map((i) => [0, 1, 2, 3].map((j) => X.reduce((s, x) => s + x[i] * x[j], 0) + (i === j && i < 3 ? 1e-3 : 0)));
  for (let c = 0; c < 3; c++) {
    const b = [0, 1, 2, 3].map((i) => X.reduce((s, x, k) => s + x[i] * Y[k][c], 0));
    const w = solve4(A, b); if (!w) return null; out.push(...w.map((v) => fx(v, 4)));
  }
  // only trust the fit when it explains the pixels well (rms error < 4%)
  let err = 0; for (let k = 0; k < X.length; k++) for (let c = 0; c < 3; c++) { const w = out.slice(c * 4, c * 4 + 4); const d = w[0] * X[k][0] + w[1] * X[k][1] + w[2] * X[k][2] + w[3] - Y[k][c]; err += d * d; }
  if (Math.sqrt(err / (X.length * 3)) > 0.04) return null;
  const ident = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0];
  return out.every((v, i) => Math.abs(v - ident[i]) < 0.01) ? null : out;
}

// gain/offset (0..1 luma) → our brightness (RGB multiply) then eq contrast around mid-grey
export function fitToAdjust(fit) {
  if (!fit) return {};
  const c = Math.max(0.2, Math.min(3, 1 - 2 * fit.o)), k = fit.g / c;
  const adj = {};
  if (Math.abs(k - 1) > 0.02) adj.brightness = fx(Math.max(-1, Math.min(1, k - 1)));
  if (Math.abs(c - 1) > 0.02) adj.contrast = fx(Math.max(-1, Math.min(2, c - 1)));
  return adj;
}

// Map colour stat differences to clip adjust values (brightness/contrast/saturation/temperature).
export function matchAdjust(ref, mine) {
  if (!ref || !mine || !ref.y || !mine.y) return null;
  const clamp = (v) => fx(Math.max(-1, Math.min(1, v)), 3);
  const adj = {};
  const b = ref.y / Math.max(1, mine.y) - 1; if (Math.abs(b) > 0.03) adj.brightness = clamp(b);
  const rc = (ref.hi - ref.lo) || 1, mc = (mine.hi - mine.lo) || 1;
  const c = rc / mc - 1; if (Math.abs(c) > 0.05) adj.contrast = clamp(c);
  const s = (ref.sat + 1) / (mine.sat + 1) - 1; if (Math.abs(s) > 0.05) adj.saturation = clamp(s);
  // warm = more red (V high) and less blue (U low)
  const warm = ((ref.v - mine.v) - (ref.u - mine.u)) / 40; if (Math.abs(warm) > 0.05) adj.temperature = clamp(warm);
  return adj;
}

function seriesAt(stats, t) { let best = null, bd = 1e9; for (const r of stats) { const d = Math.abs(r.t - t); if (d < bd) { bd = d; best = r; } } return best; }

/** Compare a rendered project file with the reference. Returns scores 0..100. */
export async function compareVideos(refFile, outFile, { sheetOut } = {}) {
  const [ra, oa] = await Promise.all([analyzeVideo(refFile), analyzeVideo(outFile)]);
  const durScore = 100 * (1 - Math.min(1, Math.abs(ra.dur - oa.dur) / Math.max(ra.dur, 0.1)));
  // cut timing F1 within 0.12 s
  const tol = 0.12; let hit = 0; const used = new Set();
  for (const c of ra.cuts || []) { const j = (oa.cuts || []).findIndex((o, k) => !used.has(k) && Math.abs(o - c) <= tol); if (j >= 0) { hit++; used.add(j); } }
  const P = (oa.cuts || []).length ? hit / oa.cuts.length : (ra.cuts || []).length ? 0 : 1;
  const R = (ra.cuts || []).length ? hit / ra.cuts.length : (oa.cuts || []).length ? 0 : 1;
  const cutScore = 100 * (P + R ? (2 * P * R) / (P + R) : 0);
  // colour over time
  const [rs, os] = await Promise.all([colorStats(refFile, 2), colorStats(outFile, 2)]);
  let cd = 0, n = 0;
  for (const r of rs) { const o = seriesAt(os, r.t); if (!o) continue; cd += Math.abs(r.y - o.y) / 255 + Math.abs(r.sat - o.sat) / 128 + (Math.abs(r.u - o.u) + Math.abs(r.v - o.v)) / 128; n++; }
  const colorScore = 100 * Math.max(0, 1 - (n ? cd / n : 1) * 1.5);
  // structural similarity of pixels (only meaningful when the footage is the same)
  const err = await ffStderr(['-i', outFile, '-i', refFile, '-lavfi', `[0:v]scale=320:180,setsar=1,fps=10[a];[1:v]scale=320:180,setsar=1,fps=10[b];[a][b]ssim`, '-f', 'null', '-']);
  const m = /All:([\d.]+)/.exec(err);
  const ssim = m ? fx(Number(m[1]) * 100, 1) : null;
  const style = fx(0.2 * durScore + 0.45 * cutScore + 0.35 * colorScore, 1);
  const res = { score_style: style, score_pixels_ssim: ssim, duration: fx(durScore, 1), cuts: fx(cutScore, 1), color: fx(colorScore, 1),
    ref: { dur: ra.dur, cuts: ra.cuts, w: ra.w, h: ra.h }, out: { dur: oa.dur, cuts: oa.cuts, w: oa.w, h: oa.h },
    missingCuts: (ra.cuts || []).filter((c) => !(oa.cuts || []).some((o) => Math.abs(o - c) <= tol)),
    extraCuts: (oa.cuts || []).filter((o) => !(ra.cuts || []).some((c) => Math.abs(o - c) <= tol)) };
  if (sheetOut) {
    const times = (ra.shots || []).map((s) => s.s + Math.min(s.d / 2, 0.5)).slice(0, 12);
    const a = await contactSheet(refFile, times, sheetOut + '.ref.jpg', { cols: times.length, width: 200 });
    const b = await contactSheet(outFile, times, sheetOut + '.out.jpg', { cols: times.length, width: 200 });
    if (a && b) { await run(FFMPEG, ['-hide_banner', '-y', '-i', a, '-i', b, '-filter_complex', '[0][1]scale2ref=iw:ih[x][y];[x][y]vstack', '-q:v', '4', sheetOut]); res.sheet = sheetOut; }
  }
  return res;
}
