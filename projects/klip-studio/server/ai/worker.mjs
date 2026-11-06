// Separate process for local AI models: Whisper (speech-to-text), translation,
// RMBG (background removal) and a small multilingual embedding model (assistant intents).
// Everything runs on CPU via transformers.js (ONNX). Models download once into data/models.
import path from 'node:path';
import fs from 'node:fs';
import { spawn } from 'node:child_process';
import { pipeline, env, AutoModel, AutoProcessor, RawImage } from '@huggingface/transformers';

env.cacheDir = path.resolve(process.env.KLIP_DATA || path.join(import.meta.dirname, '..', '..', 'data'), 'models');
env.allowLocalModels = true;
fs.mkdirSync(env.cacheDir, { recursive: true });

const cache = new Map();
function memo(key, make) {
  if (!cache.has(key)) cache.set(key, make().catch((e) => { cache.delete(key); throw e; }));
  return cache.get(key);
}
const dl = (emit) => (p) => { if (p.status === 'progress' && p.total) emit({ msg: `unduh model ${p.file} ${Math.round(p.progress)}%` }); };
const load = (task, model, emit, opts = {}) => memo(task + model, () => pipeline(task, model, { dtype: opts.dtype || 'q8', device: 'cpu', progress_callback: dl(emit) }));

const WHISPER_LANG = {
  id: 'indonesian', en: 'english', ms: 'malay', jv: 'javanese', su: 'sundanese', ja: 'japanese', ko: 'korean', zh: 'chinese',
  ar: 'arabic', hi: 'hindi', th: 'thai', vi: 'vietnamese', tl: 'tagalog', es: 'spanish', pt: 'portuguese', fr: 'french',
  de: 'german', it: 'italian', ru: 'russian', tr: 'turkish', nl: 'dutch', pl: 'polish', uk: 'ukrainian', fa: 'persian',
  bn: 'bengali', ur: 'urdu', ta: 'tamil', sv: 'swedish',
};

async function transcribe({ pcmFile, lang, task = 'transcribe', model = 'base', words = true }, emit) {
  const buf = fs.readFileSync(pcmFile);
  const audio = new Float32Array(buf.buffer, buf.byteOffset, Math.floor(buf.length / 4));
  const name = `onnx-community/whisper-${model}${words ? '_timestamped' : ''}`;
  let asr;
  try { asr = await load('automatic-speech-recognition', name, emit); }
  catch (e) { if (!words) throw e; return transcribe({ pcmFile, lang, task, model, words: false }, emit); }
  emit({ msg: 'mentranskrip…' });
  const total = audio.length / 16000;
  const CH = 30; const out = { chunks: [], text: '' };
  for (let s = 0; s < total; s += CH - 1) {
    const seg = audio.subarray(Math.floor(s * 16000), Math.floor(Math.min(total, s + CH) * 16000));
    if (seg.length < 1600) break;
    const r = await asr(seg, { language: lang && lang !== 'auto' ? WHISPER_LANG[lang] || lang : null, task, return_timestamps: words ? 'word' : true, chunk_length_s: 30 });
    for (const c of r.chunks || []) {
      const [a, b] = c.timestamp; if (a == null) continue;
      const st = s + a, en = s + (b ?? a + 0.5);
      if (s > 0 && st < s + 1 && out.chunks.length && st < out.chunks[out.chunks.length - 1].e) continue;
      out.chunks.push({ s: st, e: Math.min(en, s + CH), t: c.text });
    }
    emit({ p: Math.min(1, (s + CH) / total), msg: `transkrip ${Math.round(Math.min(total, s + CH))}/${Math.round(total)} dtk` });
  }
  out.words = words;
  return out;
}

async function translate({ texts, src, tgt, nllbSrc, nllbTgt }, emit) {
  let tr, mode = 'opus';
  try { tr = await load('translation', `Xenova/opus-mt-${src}-${tgt}`, emit); }
  catch { mode = 'nllb'; tr = await load('translation', 'Xenova/nllb-200-distilled-600M', emit); }
  const out = [];
  for (let i = 0; i < texts.length; i++) {
    const t = texts[i];
    if (!t.trim()) { out.push(t); continue; }
    const r = mode === 'opus' ? await tr(t) : await tr(t, { src_lang: nllbSrc, tgt_lang: nllbTgt });
    out.push(r[0].translation_text);
    emit({ p: (i + 1) / texts.length, msg: `terjemah ${i + 1}/${texts.length}` });
  }
  return { texts: out, mode };
}

// ---------- background removal (RMBG-1.4) ----------
function rmbg(size, emit) {
  return memo('rmbg' + size, async () => {
    const model = await AutoModel.from_pretrained('briaai/RMBG-1.4', { config: { model_type: 'custom' }, dtype: 'q8', device: 'cpu', progress_callback: dl(emit) });
    const processor = await AutoProcessor.from_pretrained('briaai/RMBG-1.4', { config: { do_normalize: true, do_pad: false, do_rescale: true, do_resize: true, image_mean: [0.5, 0.5, 0.5], feature_extractor_type: 'ImageFeatureExtractor', image_std: [1, 1, 1], resample: 2, rescale_factor: 1 / 255, size: { width: size, height: size } } });
    return { model, processor };
  });
}
async function maskOf(img, size, emit) {
  const { model, processor } = await rmbg(size, emit);
  const { pixel_values } = await processor(img);
  const { output } = await model({ input: pixel_values });
  return (await RawImage.fromTensor(output[0].mul(255).to('uint8'))).resize(img.width, img.height);
}

async function removeBgImage({ input, output, size = 1024 }, emit) {
  emit({ msg: 'memuat model hapus latar…' });
  const img = await RawImage.read(input);
  emit({ p: 0.3, msg: 'memisahkan objek dari latar…' });
  const mask = await maskOf(img, size, emit);
  const rgba = img.rgba();
  for (let p = 0; p < mask.data.length; p++) rgba.data[p * 4 + 3] = mask.data[p];
  await rgba.save(output);
  return { output, w: img.width, h: img.height };
}

// Video: masks at a reduced frame rate/size, then FFmpeg merges them as alpha into a VP9 WebM.
async function removeBgVideo({ ffmpeg, input, output, from = 0, dur, w, h, fps = 8, size = 512, srcFps = 30 }, emit) {
  await rmbg(size, emit);
  const mw = Math.max(2, Math.round((w * 384) / Math.max(w, h) / 2) * 2), mh = Math.max(2, Math.round((h * 384) / Math.max(w, h) / 2) * 2);
  const maskFile = output + '.mask.mp4';
  const dec = spawn(ffmpeg, ['-hide_banner', '-ss', String(from), '-t', String(dur), '-i', input, '-an', '-vf', `fps=${fps},scale=${mw}:${mh}`, '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-'], { windowsHide: true });
  const enc = spawn(ffmpeg, ['-hide_banner', '-y', '-f', 'rawvideo', '-pix_fmt', 'gray', '-s', `${mw}x${mh}`, '-r', String(fps), '-i', '-', '-c:v', 'libx264', '-crf', '12', '-pix_fmt', 'yuv420p', maskFile], { windowsHide: true });
  enc.stderr.on('data', () => {}); dec.stderr.on('data', () => {});
  const frameBytes = mw * mh * 3, total = Math.max(1, Math.ceil(dur * fps));
  let buf = Buffer.alloc(0), n = 0;
  for await (const chunk of dec.stdout) {
    buf = Buffer.concat([buf, chunk]);
    while (buf.length >= frameBytes) {
      const fr = buf.subarray(0, frameBytes); buf = buf.subarray(frameBytes);
      const mask = await maskOf(new RawImage(new Uint8ClampedArray(fr), mw, mh, 3), size, emit);
      if (!enc.stdin.write(Buffer.from(mask.data))) await new Promise((r) => enc.stdin.once('drain', r));
      n++; emit({ p: Math.min(0.95, n / total), msg: `masker frame ${n}/${total}` });
    }
  }
  enc.stdin.end();
  await new Promise((r) => enc.on('close', r));
  emit({ p: 0.96, msg: 'menyusun video transparan…' });
  await new Promise((resolve, reject) => {
    const ps = spawn(ffmpeg, ['-hide_banner', '-y', '-ss', String(from), '-t', String(dur), '-i', input, '-i', maskFile, '-filter_complex',
      `[1:v]scale=${w}:${h}:flags=bicubic,fps=${srcFps},format=gray[m];[0:v]fps=${srcFps},format=yuva420p[v];[v][m]alphamerge[o]`,
      '-map', '[o]', '-map', '0:a?', '-c:v', 'libvpx-vp9', '-pix_fmt', 'yuva420p', '-crf', '28', '-b:v', '0', '-deadline', 'realtime', '-cpu-used', '8', '-row-mt', '1', '-auto-alt-ref', '0', '-c:a', 'libopus', '-shortest', output], { windowsHide: true });
    let err = ''; ps.stderr.on('data', (d) => { err = (err + d).slice(-2000); });
    ps.on('close', (c) => (c === 0 ? resolve() : reject(new Error('gabung alpha gagal: ' + err.split('\n').slice(-3).join(' ')))));
  });
  fs.rmSync(maskFile, { force: true });
  return { output, frames: n };
}

// ---------- multilingual sentence embeddings (assistant intent matching) ----------
const embedCache = new Map();
async function embed({ texts }, emit) {
  const ex = await load('feature-extraction', 'Xenova/multilingual-e5-small', emit);
  const out = [], todo = [];
  texts.forEach((t, i) => { if (embedCache.has(t)) out[i] = embedCache.get(t); else todo.push(i); });
  for (let i = 0; i < todo.length; i += 32) {
    const part = todo.slice(i, i + 32);
    const r = (await ex(part.map((k) => 'query: ' + texts[k]), { pooling: 'mean', normalize: true })).tolist();
    part.forEach((k, j) => { embedCache.set(texts[k], r[j]); out[k] = r[j]; });
  }
  return { vectors: out };
}

function send(m) { process.send?.(m); }

process.on('message', async (m) => {
  const emit = (x) => send({ type: 'progress', id: m.id, ...x });
  try {
    const fn = { transcribe, translate, removeBgImage, removeBgVideo, embed }[m.task];
    const result = await fn(m.args, emit);
    send({ type: 'done', id: m.id, result });
  } catch (e) { send({ type: 'error', id: m.id, error: e.message }); }
});
send({ type: 'ready' });
