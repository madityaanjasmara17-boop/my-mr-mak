// Klip Studio server: static UI, REST API, live events (SSE). Listens on 127.0.0.1 only.
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import * as store from './store.mjs';
import { listJobs, getJob, cancelJob, waitJob, jobEvents } from './jobs.mjs';
import { renderFrame, FORMATS } from './render.mjs';
import { derived, CACHE } from './media.mjs';
import { exportJob, prepareMedia } from './exporter.mjs';
import { summary } from './summary.mjs';
import * as ai from './ai/index.mjs';
import { runCommand, HELP, warmup } from './ai/assistant.mjs';
import { demoFile } from './demo.mjs';

const PORT = Number(process.env.KLIP_PORT || 5177);
const ROOT = path.resolve(import.meta.dirname, '..');
const MIME = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.mjs': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.png': 'image/png', '.jpg': 'image/jpeg', '.jpeg': 'image/jpeg', '.svg': 'image/svg+xml', '.mp4': 'video/mp4', '.webm': 'video/webm', '.mov': 'video/quicktime', '.mkv': 'video/x-matroska', '.mp3': 'audio/mpeg', '.wav': 'audio/wav', '.m4a': 'audio/mp4', '.ogg': 'audio/ogg', '.gif': 'image/gif', '.webp': 'image/webp', '.aac': 'audio/aac', '.flac': 'audio/flac', '.bin': 'application/octet-stream', '.ico': 'image/x-icon' };

// ---------- project bootstrap ----------
const last = store.listProjects()[0];
if (last) store.openProject(last.id); else store.createProject('Proyek Pertama');

// ---------- SSE ----------
const clients = new Set();
function broadcast(ev, data) { const s = `event: ${ev}\ndata: ${JSON.stringify(data)}\n\n`; for (const c of clients) c.write(s); }
store.events.on('change', (e) => {
  const p = store.getProject();
  broadcast('state', { ...e, project: p, locks: store.getLocks(), activity: store.getActivity().slice(-30) });
});
jobEvents.on('job', (j) => broadcast('job', j));

// ---------- helpers ----------
const json = (res, code, data) => { res.writeHead(code, { 'content-type': 'application/json' }); res.end(JSON.stringify(data)); };
async function body(req) { const ch = []; for await (const c of req) ch.push(c); const s = Buffer.concat(ch).toString(); return s ? JSON.parse(s) : {}; }

function sendFile(req, res, file, type) {
  let st; try { st = fs.statSync(file); } catch { res.writeHead(404); return res.end(); }
  const mime = type || MIME[path.extname(file).toLowerCase()] || 'application/octet-stream';
  const range = /bytes=(\d*)-(\d*)/.exec(req.headers.range || '');
  if (range) {
    const start = range[1] ? Number(range[1]) : st.size - Number(range[2]);
    const end = range[1] && range[2] ? Math.min(Number(range[2]), st.size - 1) : st.size - 1;
    res.writeHead(206, { 'content-type': mime, 'content-range': `bytes ${start}-${end}/${st.size}`, 'accept-ranges': 'bytes', 'content-length': end - start + 1 });
    fs.createReadStream(file, { start, end }).pipe(res);
  } else {
    res.writeHead(200, { 'content-type': mime, 'content-length': st.size, 'accept-ranges': 'bytes', 'cache-control': 'no-cache' });
    fs.createReadStream(file).pipe(res);
  }
}

// Files the UI may download: anything under data/, plus imported media.
function allowedFile(f) {
  const r = path.resolve(f);
  return r.startsWith(store.DATA) || Object.values(store.getProject().media).some((m) => m.path === r);
}

async function applyOps(ops, actor, opts) {
  const r = await store.applyBatch(ops, actor, opts);
  // new media → thumbnails / waveform / proxy in background
  ops.forEach((o, i) => { if (o.op === 'import') for (const id of r.results[i]?.ids || []) { const m = store.getProject().media[id]; if (m && m.thumbs === undefined) prepareMedia(id); } });
  return r;
}

const AI_TASKS = {
  subtitles: ai.subtitlesJob, translate: ai.translateTrackJob, silence: ai.silenceCutJob, scenes: ai.sceneSplitJob,
  beats: ai.beatJob, remove_bg: ai.removeBgJob, analyze_ref: ai.analyzeRefJob, apply_ref: ai.applyRefJob, compare_ref: ai.compareRefJob,
};

const routes = {
  'GET /api/state': () => ({ project: store.getProject(), locks: store.getLocks(), jobs: listJobs(), config: ai.config(), activity: store.getActivity().slice(-30), formats: FORMATS, help: HELP }),
  'GET /api/summary': (q) => summary(store.getProject(), { detail: q.detail === 'all' ? 'all' : q.detail ? q.detail.split(',') : undefined }),
  'POST /api/ops': async (q, b) => applyOps(b.ops, b.actor || 'user', { baseRev: b.baseRev, force: b.force, label: b.label }),
  'GET /api/projects': () => store.listProjects(),
  'POST /api/projects': (q, b) => { const p = store.createProject(b.name || 'Proyek Baru', b.settings); return { id: p.id }; },
  'POST /api/projects/open': (q, b) => { store.saveNow(); store.openProject(b.id); return { id: b.id }; },
  'POST /api/projects/delete': (q, b) => {
    if (store.getProject().id === b.id) throw new Error('tutup proyek ini dulu (buka proyek lain)');
    fs.rmSync(store.projectDir(b.id), { recursive: true, force: true }); return {};
  },
  'GET /api/jobs': (q) => listJobs(q.all === '1'),
  'GET /api/job': async (q) => (q.wait ? waitJob(q.id, Number(q.wait) * 1000) : getJob(q.id)),
  'POST /api/job/cancel': (q, b) => ({ ok: cancelJob(b.id) }),
  'POST /api/export': (q, b) => ({ job: exportJob({ ...b, actor: b.actor || 'user' }).id }),
  'POST /api/ai': (q, b) => { const f = AI_TASKS[b.task]; if (!f) throw new Error('task AI tidak dikenal: ' + b.task); return { job: f({ ...b.args, actor: b.actor || 'user' }).id }; },
  'GET /api/refs': () => ai.listRefs(),
  'GET /api/ref': (q) => ai.loadRef(q.id),
  'POST /api/assistant': (q, b) => runCommand(b.text, { selection: b.selection, playhead: b.playhead, actor: b.actor || 'user' }),
  'GET /api/config': () => ai.config(),
  'POST /api/config': (q, b) => ai.setConfig(b),
};

const server = http.createServer(async (req, res) => {
  const url = new URL(req.url, 'http://x');
  const q = Object.fromEntries(url.searchParams);
  const key = `${req.method} ${url.pathname}`;
  try {
    if (routes[key]) {
      const b = req.method === 'POST' ? await body(req) : {};
      const out = await routes[key](q, b);
      if (typeof out === 'string') { res.writeHead(200, { 'content-type': 'text/plain; charset=utf-8' }); return res.end(out); }
      return json(res, 200, out ?? {});
    }
    if (key === 'GET /api/events') {
      res.writeHead(200, { 'content-type': 'text/event-stream', 'cache-control': 'no-cache', connection: 'keep-alive' });
      res.write(`event: hello\ndata: {}\n\n`);
      clients.add(res); req.on('close', () => clients.delete(res));
      return;
    }
    if (key === 'GET /api/frame') {
      const img = await renderFrame(store.getProject(), Number(q.t || 0), { width: Number(q.w || 640), format: q.f === 'png' ? 'png' : 'jpg' });
      res.writeHead(200, { 'content-type': q.f === 'png' ? 'image/png' : 'image/jpeg', 'cache-control': 'no-store' }); return res.end(img);
    }
    if (key === 'GET /api/demo') { res.setHeader('cache-control', 'max-age=86400'); return sendFile(req, res, await demoFile(q.kind, q.type)); }
    if (key === 'POST /api/upload') { // raw body, ?name=file.mp4
      const dir = path.join(store.projectDir(store.getProject().id), 'media'); fs.mkdirSync(dir, { recursive: true });
      const name = path.basename(q.name || 'file').replace(/[<>:"|?*]/g, '_');
      let f = path.join(dir, name), i = 1;
      while (fs.existsSync(f)) f = path.join(dir, path.parse(name).name + `_${i++}` + path.extname(name));
      await new Promise((ok, bad) => { const w = fs.createWriteStream(f); req.pipe(w); w.on('finish', ok); w.on('error', bad); });
      return json(res, 200, { path: f });
    }
    let m;
    if ((m = /^\/media\/(\w+)\/(file|proxy|thumbs|wave)$/.exec(url.pathname))) {
      const md = store.getProject().media[m[1]]; if (!md) { res.writeHead(404); return res.end(); }
      if (m[2] === 'file') return sendFile(req, res, md.path);
      const f = derived(md, { proxy: 'proxy.mp4', thumbs: 'thumbs.jpg', wave: 'wave.bin' }[m[2]]);
      if (!f) { res.writeHead(404); return res.end(); }
      return sendFile(req, res, f);
    }
    if (key === 'GET /api/file') {
      if (!allowedFile(q.path)) { res.writeHead(403); return res.end(); }
      if (q.download) res.setHeader('content-disposition', `attachment; filename="${encodeURIComponent(path.basename(q.path))}"`);
      return sendFile(req, res, q.path);
    }
    // static
    let p = url.pathname === '/' ? '/web/index.html' : url.pathname;
    if (!/^\/(web|shared)\//.test(p)) p = '/web' + p;
    const f = path.join(ROOT, path.normalize(p));
    if (!f.startsWith(ROOT)) { res.writeHead(403); return res.end(); }
    return sendFile(req, res, f);
  } catch (e) {
    return json(res, 400, { error: e.message });
  }
});

server.listen(PORT, '127.0.0.1', () => {
  console.log(`Klip Studio → http://127.0.0.1:${PORT}`);
  setTimeout(warmup, 1500); // load the assistant's small meaning model in the background
});
setInterval(() => broadcast('ping', { t: Date.now() }), 25000);
process.on('SIGINT', () => { store.saveNow(); process.exit(0); });
