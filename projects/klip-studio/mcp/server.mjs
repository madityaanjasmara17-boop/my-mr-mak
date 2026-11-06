#!/usr/bin/env node
// MCP server (stdio) for Klip Studio. Talks to the local app server over HTTP as actor "mcp".
// Starts the app server itself if it is not running.
import { spawn } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';

const PORT = Number(process.env.KLIP_PORT || 5177);
const BASE = `http://127.0.0.1:${PORT}`;
const ROOT = path.resolve(import.meta.dirname, '..');

async function up() { try { const r = await fetch(BASE + '/api/config'); return r.ok; } catch { return false; } }
async function ensureServer() {
  if (await up()) return;
  const ps = spawn(process.execPath, [path.join(ROOT, 'server', 'index.mjs')], { cwd: ROOT, detached: true, stdio: 'ignore', windowsHide: true });
  ps.unref();
  for (let i = 0; i < 60; i++) { await new Promise((r) => setTimeout(r, 250)); if (await up()) return; }
  throw new Error('server Klip Studio tidak bisa dijalankan');
}
async function api(method, p, b) {
  await ensureServer();
  const r = await fetch(BASE + p, { method, headers: { 'content-type': 'application/json' }, body: b ? JSON.stringify(b) : undefined });
  const ct = r.headers.get('content-type') || '';
  if (ct.startsWith('image/')) return { image: Buffer.from(await r.arrayBuffer()).toString('base64'), mime: ct };
  const out = ct.includes('json') ? await r.json() : await r.text();
  if (!r.ok) throw new Error(out.error || out);
  return out;
}

const HELP = {
  ops: `OPS untuk klip_edit (array, dijalankan atomik berurutan; "$0","$1" = id hasil op ke-0/1):
import {path|paths, at?, track?, add?}  → media id(s); dengan at/track/add juga menaruh klip
add_clip {media|kind:'color'|'text', track?:id|'new', start?:n|'end', in?, dur?, ...field}
add_text {text, start, dur, ...field}      add_track {type:'video'|'audio'|'text', name?, index?}
set {id|ids, ...field} (id bisa 'settings' / track id / media id; nilai null = reset; objek di-merge)
move {id, start?, track?}   trim {id, side:'start'|'end', to}   split {at, id?|ids?|tracks?}
delete {id|ids, ripple?}   cut_range {from, to, tracks?}   duplicate {id, at?}
freeze {id, at, dur?}   detach_audio {id}   keyframe {id, prop, t(relatif klip)|at(timeline), v, ease?, del?}
add_subtitles {items:[{s,e,t,w?:[[s,e,kata]]}], track?|'new', style?, replace?}
marker {t|ts, label?} | {del:t} | {clear:true}    settings {name,w,h,fps,bg,aspect:'16:9'|'9:16'|'1:1'|'4:5'|'original'…}
delete_track {id}  move_track {id, index}  undo {steps?}  redo {steps?}  (undo/redo hanya edit milik mcp)`,
  fields: `FIELD KLIP (default dihilangkan dari state):
waktu: start dur in(detik sumber) speed reverse loop
posisi: x y (pusat relatif kanvas, -0.5..0.5 = tepi; y+ = bawah) scale(1=pas) rotation(derajat, searah jarum jam) opacity flipH flipV fit:'contain'|'cover'|'fill' crop:{l,t,r,b} (fraksi)
warna: adjust:{brightness,contrast,saturation,temperature(-1..1),hue(derajat),gamma,sharpen,vignette,blur,grain} filter:{name,intensity}
  filter: vivid warm cool bw sepia vintage cinematic fade moody bright film cyber golden noir pastel invert
effects:[{type,intensity 0..1,speed?}] type: blur glitch shake pixelate mirror rgbsplit grain vignette flash pulse bw invert edge posterize
chroma:{color:'#00ff00',similarity,blend}  mask:{shape:'circle'|'rect'|'linear',x,y,w,h,feather,invert,angle}  bgBlur:0..1 (latar blur)
animIn/animOut:{type,dur}: fade zoom-in zoom-out slide-left slide-right slide-up slide-down spin bounce pop
transition (masuk dari klip sebelumnya yang bersambung):{type,dur}: fade dissolve fadeblack fadewhite wipeleft wiperight wipeup wipedown slideleft slideright slideup slidedown smoothleft smoothright circleopen circleclose radial pixelize zoomin hblur distance squeezeh squeezev diagtl hlslice vuslice rectcrop circlecrop
keyframes:{x|y|scale|rotation|opacity|volume:[[t,v,ease?]]} ease: smooth(def) linear in out
audio: volume muted fadeIn fadeOut audioFx:{voice:chipmunk|deep|robot|echo|reverb|telephone|megaphone, pitch(semitone), denoise, normalize}
teks: text font size(fraksi tinggi kanvas) color bold italic underline strokeColor strokeW(fraksi ukuran font) shadow shadowColor bg(warna kotak|null) bgOpacity letterSpacing wrap(lebar max) highlight
  textAnimIn/textAnimOut:{type,dur}: fade pop slide-* typewriter karaoke(kata ter-highlight, pakai words) zoom-out
track: muted hidden locked volume style(default teks untuk semua klip di track, mis. subtitle) main`,
  ai: `klip_ai task:
subtitles {lang:'auto'|'id'|'en'…, translate?:'en'|'id'|…, mode:'replace'|'both', model?:'tiny'|'base'|'small', from?, to?, karaoke?}
remove_bg {id, quality:'fast'|'smooth'|'best'} (foto→PNG transparan, video→WebM transparan; klip diganti otomatis)
translate {track, to, from, mode}   silence {id, noise?:-35, min?:0.5}   scenes {id, threshold?:0.3}   beats {id}
analyze_ref {path, transcribe?} → shots[{s,e,d,y,sat,u,v,lo,hi}], cuts, black(fade), bpm, beats, sheet (lihat dg klip_view)
apply_ref {ref, media?:[ids], useRefAudio?, colour?, replace?}   compare_ref {ref} → score_style, score_pixels_ssim, cuts/color/duration, missingCuts, extraCuts, sheet
Alur tiru referensi: analyze_ref → klip_view sheet → apply_ref (atau susun sendiri lewat klip_edit) → tambah teks/efek yang terlihat → compare_ref → perbaiki sampai skor tinggi.
Bentrok: job AI lokal mengunci track yang ia buat (locks di klip_state); edit mcp ke item terkunci ditolak, item lain tetap bisa. Pakai baseRev agar tidak menimpa edit user.`,
};

const TOOLS = [
  { name: 'klip_state', description: 'Ringkasan proyek (track, klip, field non-default, locks, jobs). detail: "all" atau [id track/klip] untuk lengkap.', inputSchema: { type: 'object', properties: { detail: {} } } },
  { name: 'klip_edit', description: 'Terapkan op edit (atomik). Lihat klip_help topic ops/fields.', inputSchema: { type: 'object', properties: { ops: { type: 'array', items: { type: 'object' } }, baseRev: { type: 'number' }, force: { type: 'boolean' } }, required: ['ops'] } },
  { name: 'klip_frame', description: 'Render frame akurat (sama dengan export) di waktu t; times untuk beberapa frame.', inputSchema: { type: 'object', properties: { t: { type: 'number' }, times: { type: 'array', items: { type: 'number' } }, w: { type: 'number', description: 'lebar px, default 480' } } } },
  { name: 'klip_export', description: 'Export video. res: original|2160|1440|1080|720|480|360; format: mp4|hevc|webm|mov|gif|mp3|wav|m4a; quality: low|medium|high|max.', inputSchema: { type: 'object', properties: { res: {}, fps: { type: 'number' }, format: { type: 'string' }, quality: { type: 'string' }, bitrate: { type: 'number' }, encoder: { type: 'string' }, out: { type: 'string' }, from: { type: 'number' }, to: { type: 'number' }, wait: { type: 'boolean' } } } },
  { name: 'klip_ai', description: 'Jalankan AI lokal: subtitles, translate, remove_bg, silence, scenes, beats, analyze_ref, apply_ref, compare_ref. Lihat klip_help topic ai.', inputSchema: { type: 'object', properties: { task: { type: 'string' }, args: { type: 'object' }, wait: { type: 'boolean', description: 'default true' } }, required: ['task'] } },
  { name: 'klip_view', description: 'Lihat gambar lokal (contact sheet referensi/perbandingan).', inputSchema: { type: 'object', properties: { path: { type: 'string' } }, required: ['path'] } },
  { name: 'klip_jobs', description: 'Daftar job / tunggu (wait detik) / batalkan job.', inputSchema: { type: 'object', properties: { id: { type: 'string' }, wait: { type: 'number' }, cancel: { type: 'boolean' } } } },
  { name: 'klip_project', description: 'Proyek: list | new {name} | open {id}.', inputSchema: { type: 'object', properties: { action: { type: 'string' }, name: { type: 'string' }, id: { type: 'string' } }, required: ['action'] } },
  { name: 'klip_help', description: 'Referensi singkat: topic ops | fields | ai.', inputSchema: { type: 'object', properties: { topic: { type: 'string' } } } },
];

const text = (t) => ({ content: [{ type: 'text', text: typeof t === 'string' ? t : JSON.stringify(t) }] });
const compactJob = (j) => (j.status === 'done' ? { job: j.id, status: 'done', result: j.result } : { job: j.id, status: j.status, progress: j.progress, msg: j.msg, error: j.error });

async function call(name, a = {}) {
  switch (name) {
    case 'klip_state': {
      const d = a.detail === 'all' ? 'all' : Array.isArray(a.detail) ? a.detail.join(',') : a.detail || '';
      return text(await api('GET', '/api/summary' + (d ? '?detail=' + encodeURIComponent(d) : '')));
    }
    case 'klip_edit': {
      const r = await api('POST', '/api/ops', { ops: a.ops, actor: 'mcp', baseRev: a.baseRev, force: a.force });
      const res = r.results.map((x) => x.ids && x.ids.length > 1 ? x.ids : x.id).map((x) => x ?? '-');
      return text(`ok rev ${r.rev} hasil ${JSON.stringify(res)}${r.notes?.length ? ' catatan: ' + r.notes.join('; ') : ''}`);
    }
    case 'klip_frame': {
      const times = a.times || [a.t ?? 0];
      const content = [];
      for (const t of times.slice(0, 8)) {
        const r = await api('GET', `/api/frame?t=${t}&w=${a.w || 480}`);
        content.push({ type: 'text', text: `t=${t}` }, { type: 'image', data: r.image, mimeType: r.mime });
      }
      return { content };
    }
    case 'klip_export': {
      const { wait = true, ...opts } = a;
      const { job } = await api('POST', '/api/export', { ...opts, actor: 'mcp' });
      if (!wait) return text({ job });
      return text(compactJob(await api('GET', `/api/job?id=${job}&wait=3600`)));
    }
    case 'klip_ai': {
      const { job } = await api('POST', '/api/ai', { task: a.task, args: a.args || {}, actor: 'mcp' });
      if (a.wait === false) return text({ job });
      return text(compactJob(await api('GET', `/api/job?id=${job}&wait=3600`)));
    }
    case 'klip_view': {
      const f = path.resolve(a.path);
      const mime = /\.png$/i.test(f) ? 'image/png' : 'image/jpeg';
      return { content: [{ type: 'image', data: fs.readFileSync(f).toString('base64'), mimeType: mime }] };
    }
    case 'klip_jobs': {
      if (a.id && a.cancel) return text(await api('POST', '/api/job/cancel', { id: a.id }));
      if (a.id) return text(compactJob(await api('GET', `/api/job?id=${a.id}${a.wait ? '&wait=' + a.wait : ''}`)));
      return text((await api('GET', '/api/jobs')).map(compactJob));
    }
    case 'klip_project': {
      if (a.action === 'list') return text(await api('GET', '/api/projects'));
      if (a.action === 'new') return text(await api('POST', '/api/projects', { name: a.name }));
      if (a.action === 'open') return text(await api('POST', '/api/projects/open', { id: a.id }));
      throw new Error('action: list|new|open');
    }
    case 'klip_help': return text(HELP[a.topic] || Object.values(HELP).join('\n\n'));
  }
  throw new Error('tool tidak dikenal: ' + name);
}

// ---------- JSON-RPC over stdio (newline-delimited) ----------
let buf = '';
process.stdin.setEncoding('utf8');
process.stdin.on('data', (d) => {
  buf += d; let i;
  while ((i = buf.indexOf('\n')) >= 0) { const line = buf.slice(0, i).trim(); buf = buf.slice(i + 1); if (line) handle(line); }
});
const send = (m) => process.stdout.write(JSON.stringify(m) + '\n');
async function handle(line) {
  let msg; try { msg = JSON.parse(line); } catch { return; }
  const { id, method, params } = msg;
  if (id === undefined) return; // notification
  try {
    if (method === 'initialize') return send({ jsonrpc: '2.0', id, result: { protocolVersion: params?.protocolVersion || '2025-06-18', capabilities: { tools: {} }, serverInfo: { name: 'klip-studio', version: '0.1.0' }, instructions: 'Editor video lokal Klip Studio. Mulai dengan klip_state; edit dengan klip_edit; cek hasil dengan klip_frame. klip_help untuk referensi op/field.' } });
    if (method === 'ping') return send({ jsonrpc: '2.0', id, result: {} });
    if (method === 'tools/list') return send({ jsonrpc: '2.0', id, result: { tools: TOOLS } });
    if (method === 'tools/call') {
      try { return send({ jsonrpc: '2.0', id, result: await call(params.name, params.arguments) }); }
      catch (e) { return send({ jsonrpc: '2.0', id, result: { content: [{ type: 'text', text: 'ERROR: ' + e.message }], isError: true } }); }
    }
    send({ jsonrpc: '2.0', id, error: { code: -32601, message: 'method not found' } });
  } catch (e) { send({ jsonrpc: '2.0', id, error: { code: -32603, message: e.message } }); }
}
