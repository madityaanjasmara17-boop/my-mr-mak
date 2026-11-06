// FFmpeg helpers: probe, thumbnails, waveform peaks, preview proxies.
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import { spawn } from 'node:child_process';
import { createRequire } from 'node:module';

const require = createRequire(import.meta.url);
export const FFMPEG = process.env.KLIP_FFMPEG || require('ffmpeg-static');
export const FFPROBE = process.env.KLIP_FFPROBE || require('ffprobe-static').path;
export const CACHE = path.resolve(process.env.KLIP_DATA || path.join(import.meta.dirname, '..', 'data'), 'cache');
fs.mkdirSync(CACHE, { recursive: true });

const IMG_EXT = /\.(png|jpe?g|webp|bmp|tiff?|avif)$/i;

export function run(bin, args, { onLine, signal, input, binary } = {}) {
  return new Promise((resolve, reject) => {
    const ps = spawn(bin, args, { windowsHide: true });
    const out = []; let err = '';
    ps.stdout.on('data', (d) => { out.push(d); if (onLine) for (const l of d.toString().split('\n')) if (l) onLine(l); });
    ps.stderr.on('data', (d) => { err += d; if (err.length > 200000) err = err.slice(-100000); });
    if (signal) signal.addEventListener('abort', () => ps.kill('SIGKILL'), { once: true });
    if (input) { ps.stdin.end(input); }
    ps.on('error', reject);
    ps.on('close', (code) => {
      const buf = Buffer.concat(out);
      if (code === 0) resolve(binary ? buf : buf.toString());
      else reject(new Error(`${path.basename(bin)} gagal (${code}): ${err.split('\n').filter(Boolean).slice(-6).join(' | ')}`));
    });
  });
}

// ffmpeg with progress (seconds done) callback
export function ffmpeg(args, { duration, onProgress, signal } = {}) {
  return run(FFMPEG, ['-hide_banner', '-nostdin', '-y', '-progress', 'pipe:1', '-nostats', ...args], {
    signal,
    onLine: (l) => {
      const m = /^out_time_us=(\d+)/.exec(l);
      if (m && onProgress && duration) onProgress(Math.min(1, Number(m[1]) / 1e6 / duration));
    },
  });
}

export function cacheKey(file) {
  const st = fs.statSync(file);
  return crypto.createHash('sha1').update(file + st.size + st.mtimeMs).digest('hex').slice(0, 16);
}

export async function probeMedia(file) {
  file = path.resolve(file);
  if (!fs.existsSync(file)) throw new Error('file tidak ditemukan: ' + file);
  const j = JSON.parse(await run(FFPROBE, ['-v', 'error', '-print_format', 'json', '-show_format', '-show_streams', file]));
  const v = j.streams.find((s) => s.codec_type === 'video' && !(s.disposition?.attached_pic));
  const a = j.streams.find((s) => s.codec_type === 'audio');
  const name = path.basename(file);
  let type = v ? 'video' : a ? 'audio' : null;
  if (!type) throw new Error('bukan media yang didukung: ' + name);
  const dur = Number(j.format.duration || v?.duration || a?.duration || 0);
  if (v && (IMG_EXT.test(file) || (!dur && /image2|_pipe/.test(j.format.format_name)))) type = 'image';
  const m = { name, path: file, type, dur: type === 'image' ? 0 : Math.round(dur * 1000) / 1000, size: Number(j.format.size || 0), key: cacheKey(file) };
  if (v) {
    let w = v.width, h = v.height;
    const rot = Number(v.tags?.rotate || v.side_data_list?.find((s) => s.rotation != null)?.rotation || 0);
    if (Math.abs(rot) % 180 === 90) [w, h] = [h, w];
    m.w = w; m.h = h;
    const [n, d] = (v.avg_frame_rate || v.r_frame_rate || '0/1').split('/').map(Number);
    if (type === 'video') m.fps = d ? Math.round((n / d) * 100) / 100 : 30;
    m.vcodec = v.codec_name;
    if (/\.gif$/i.test(file)) m.gif = true;
    if (String(v.tags?.alpha_mode ?? v.tags?.ALPHA_MODE ?? '') === '1') m.alpha = true; // VP9/VP8 with transparency
  }
  if (a) { m.audio = true; m.acodec = a.codec_name; }
  return m;
}

const BROWSER_OK = new Set(['h264', 'vp8', 'vp9', 'av1']);
export function needsProxy(m) {
  return m.type === 'video' && !m.gif && !m.alpha && (m.w * m.h > 1280 * 720 * 1.1 || !BROWSER_OK.has(m.vcodec));
}

export async function makeThumbs(m) {
  const out = path.join(CACHE, m.key + '.thumbs.jpg');
  if (fs.existsSync(out)) return out;
  if (m.type === 'audio') return null;
  if (m.type === 'image') {
    await run(FFMPEG, ['-hide_banner', '-y', '-i', m.path, '-vf', 'scale=-2:90', '-frames:v', '1', out]);
    return out;
  }
  const n = Math.max(1, Math.min(40, Math.ceil(m.dur / 1.5)));
  // one fast seek per thumbnail (cheap even for long 4K files), then tile them
  const tmp = fs.mkdtempSync(path.join(CACHE, 'th-'));
  try {
    const step = m.dur / n;
    for (let i = 0; i < n; i++) {
      const f = path.join(tmp, `${String(i).padStart(3, '0')}.jpg`);
      await run(FFMPEG, ['-hide_banner', '-y', '-ss', String(Math.min(m.dur - 0.05, i * step + step / 2)), '-i', m.path, '-frames:v', '1', '-an', '-vf', 'scale=-2:90', '-q:v', '5', f]).catch(() => {});
      if (!fs.existsSync(f) && i > 0) fs.copyFileSync(path.join(tmp, `${String(i - 1).padStart(3, '0')}.jpg`), f);
    }
    await run(FFMPEG, ['-hide_banner', '-y', '-framerate', '1', '-i', path.join(tmp, '%03d.jpg'), '-vf', `tile=${n}x1`, '-frames:v', '1', '-q:v', '5', out]);
  } finally { fs.rmSync(tmp, { recursive: true, force: true }); }
  if (!fs.existsSync(out)) throw new Error('thumbnail gagal');
  m.thumbN = n;
  return out;
}

// Peaks at 100 values/second (0-255), stored as raw bytes.
export async function makeWave(m) {
  const out = path.join(CACHE, m.key + '.wave.bin');
  if (fs.existsSync(out) || !m.audio) return m.audio ? out : null;
  const pcm = await run(FFMPEG, ['-hide_banner', '-i', m.path, '-vn', '-ac', '1', '-ar', '8000', '-f', 's16le', '-'], { binary: true });
  const s = new Int16Array(pcm.buffer, pcm.byteOffset, Math.floor(pcm.length / 2));
  const per = 80, n = Math.ceil(s.length / per), peaks = new Uint8Array(n);
  for (let i = 0; i < n; i++) {
    let mx = 0; for (let j = i * per, e = Math.min(s.length, j + per); j < e; j++) { const v = Math.abs(s[j]); if (v > mx) mx = v; }
    peaks[i] = Math.min(255, Math.round(Math.sqrt(mx / 32768) * 255));
  }
  fs.writeFileSync(out, peaks);
  return out;
}

export async function makeProxy(m, { onProgress, signal } = {}) {
  const out = path.join(CACHE, m.key + '.proxy.mp4');
  if (fs.existsSync(out)) return out;
  const tmp = out + '.part.mp4';
  await ffmpeg(['-i', m.path, '-vf', 'scale=-2:540:flags=bilinear', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '27',
    '-g', '12', '-pix_fmt', 'yuv420p', ...(m.audio ? ['-c:a', 'aac', '-b:a', '128k'] : ['-an']), '-movflags', '+faststart', tmp],
  { duration: m.dur, onProgress, signal });
  fs.renameSync(tmp, out);
  return out;
}

export function derived(m, kind) {
  const f = path.join(CACHE, `${m.key}.${kind}`);
  return fs.existsSync(f) ? f : null;
}

// Decode audio to 16 kHz mono float32 (for Whisper / analysis).
export async function decodePcm(file, { from = 0, dur, rate = 16000 } = {}) {
  const args = ['-hide_banner'];
  if (from) args.push('-ss', String(from));
  if (dur) args.push('-t', String(dur));
  args.push('-i', file, '-vn', '-ac', '1', '-ar', String(rate), '-f', 'f32le', '-');
  const buf = await run(FFMPEG, args, { binary: true });
  return new Float32Array(buf.buffer.slice(buf.byteOffset, buf.byteOffset + buf.length - (buf.length % 4)));
}
