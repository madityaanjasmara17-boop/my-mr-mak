// Separate process for local AI models (Whisper speech-to-text, translation).
// Runs on CPU via transformers.js (ONNX). Models download once into data/models.
import path from 'node:path';
import fs from 'node:fs';
import { pipeline, env } from '@huggingface/transformers';

env.cacheDir = path.resolve(process.env.KLIP_DATA || path.join(import.meta.dirname, '..', '..', 'data'), 'models');
env.allowLocalModels = true;
fs.mkdirSync(env.cacheDir, { recursive: true });

const cache = new Map();
async function load(task, model, opts = {}) {
  const key = task + model + JSON.stringify(opts);
  if (!cache.has(key)) {
    cache.set(key, pipeline(task, model, {
      dtype: opts.dtype || 'q8', device: 'cpu',
      progress_callback: (p) => { if (p.status === 'progress' && p.total) send({ type: 'progress', msg: `unduh model ${p.file} ${Math.round(p.progress)}%` }); },
    }).catch((e) => { cache.delete(key); throw e; }));
  }
  return cache.get(key);
}

const WHISPER_LANG = {
  id: 'indonesian', en: 'english', ms: 'malay', jv: 'javanese', su: 'sundanese', ja: 'japanese', ko: 'korean', zh: 'chinese',
  ar: 'arabic', hi: 'hindi', th: 'thai', vi: 'vietnamese', tl: 'tagalog', es: 'spanish', pt: 'portuguese', fr: 'french',
  de: 'german', it: 'italian', ru: 'russian', tr: 'turkish', nl: 'dutch', pl: 'polish', uk: 'ukrainian', fa: 'persian',
  bn: 'bengali', ur: 'urdu', ta: 'tamil', sv: 'swedish',
};

async function transcribe({ pcmFile, lang, task = 'transcribe', model = 'base', words = true }) {
  const buf = fs.readFileSync(pcmFile);
  const audio = new Float32Array(buf.buffer, buf.byteOffset, Math.floor(buf.length / 4));
  const name = `onnx-community/whisper-${model}${words ? '_timestamped' : ''}`;
  let asr;
  try { asr = await load('automatic-speech-recognition', name); }
  catch (e) { if (!words) throw e; return transcribe({ pcmFile, lang, task, model, words: false }); }
  send({ type: 'progress', msg: 'mentranskrip…' });
  const total = audio.length / 16000;
  const CH = 30; const out = { chunks: [], text: '' };
  // process in 30 s windows ourselves so we can report progress
  for (let s = 0; s < total; s += CH - 1) {
    const seg = audio.subarray(Math.floor(s * 16000), Math.floor(Math.min(total, s + CH) * 16000));
    if (seg.length < 1600) break;
    const r = await asr(seg, {
      language: lang && lang !== 'auto' ? WHISPER_LANG[lang] || lang : null, task,
      return_timestamps: words ? 'word' : true, chunk_length_s: 30,
    });
    for (const c of r.chunks || []) {
      const [a, b] = c.timestamp; if (a == null) continue;
      const st = s + a, en = s + (b ?? a + 0.5);
      if (s > 0 && st < s + 1 && out.chunks.length && st < out.chunks[out.chunks.length - 1].e) continue; // overlap second
      out.chunks.push({ s: st, e: Math.min(en, s + CH), t: c.text });
    }
    send({ type: 'progress', p: Math.min(1, (s + CH) / total), msg: `transkrip ${Math.round(Math.min(total, s + CH))}/${Math.round(total)} dtk` });
  }
  out.words = words;
  return out;
}

async function translate({ texts, src, tgt, nllbSrc, nllbTgt }) {
  let tr, mode = 'opus';
  try { tr = await load('translation', `Xenova/opus-mt-${src}-${tgt}`); }
  catch { mode = 'nllb'; tr = await load('translation', 'Xenova/nllb-200-distilled-600M'); }
  const out = [];
  for (let i = 0; i < texts.length; i++) {
    const t = texts[i];
    if (!t.trim()) { out.push(t); continue; }
    const r = mode === 'opus' ? await tr(t) : await tr(t, { src_lang: nllbSrc, tgt_lang: nllbTgt });
    out.push(r[0].translation_text);
    send({ type: 'progress', p: (i + 1) / texts.length, msg: `terjemah ${i + 1}/${texts.length}` });
  }
  return { texts: out, mode };
}

function send(m) { process.send?.(m); }

process.on('message', async (m) => {
  try {
    const fn = { transcribe, translate }[m.task];
    const result = await fn(m.args);
    send({ type: 'done', id: m.id, result });
  } catch (e) { send({ type: 'error', id: m.id, error: e.message }); }
});
send({ type: 'ready' });
