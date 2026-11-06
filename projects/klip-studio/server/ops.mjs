// Edit operations. Each op gets (ctx, args) and mutates ctx.p through ctx helpers.
import { isObj, round3, ASPECTS, even, SETTINGS_DEFAULTS, TRACK_DEFAULTS, kfValue } from '../shared/core.mjs';
import { probeMedia } from './media.mjs';

const EPS = 0.0005;
const num = (v, name) => { const n = Number(v); if (!Number.isFinite(n)) throw new Error(`${name} harus angka`); return n; };

function deepMerge(target, patch) {
  for (const [k, v] of Object.entries(patch)) {
    if (v === null) { delete target[k]; continue; }
    if (isObj(v) && isObj(target[k]) && k !== 'keyframes') deepMerge(target[k], v);
    else if (k === 'keyframes' && isObj(v)) { target.keyframes ||= {}; for (const [p, keys] of Object.entries(v)) { if (keys === null) delete target.keyframes[p]; else target.keyframes[p] = keys; } }
    else target[k] = structuredClone(v);
  }
  return target;
}

const tracksOfType = (p, type) => p.tracks.filter((t) => t.type === type);
const clipsOn = (p, tid, except) => Object.values(p.clips).filter((c) => c.trackId === tid && c.id !== except).sort((a, b) => a.start - b.start);
const overlaps = (p, tid, start, dur, except) => clipsOn(p, tid, except).some((c) => start < c.start + c.dur - EPS && start + dur > c.start + EPS);
const trackEnd = (p, tid) => clipsOn(p, tid).reduce((m, c) => Math.max(m, c.start + c.dur), 0);
const kindTrackType = (kind) => (kind === 'audio' ? 'audio' : kind === 'text' ? 'text' : 'video');

function addTrack(ctx, type, name, index, extra = {}) {
  const p = ctx.p; ctx.touch('tracks');
  const n = tracksOfType(p, type).length + 1;
  const t = { id: ctx.newId(type[0]), type, name: name || ({ video: 'Video', audio: 'Audio', text: 'Teks' }[type] + ' ' + n), ...extra };
  if (index == null) {
    // visual tracks above existing visual tracks, audio at the end
    if (type === 'audio') p.tracks.push(t);
    else if (type === 'video') { // overlays go above the other video tracks but stay under text
      const lastVid = p.tracks.map((x) => x.type === 'video').lastIndexOf(true); p.tracks.splice(lastVid + 1, 0, t);
    } else { const lastVis = p.tracks.map((x) => x.type !== 'audio').lastIndexOf(true); p.tracks.splice(lastVis + 1, 0, t); }
  } else p.tracks.splice(index, 0, t);
  return t;
}

// Find a track where [start, start+dur) is free; create one above if needed.
function placeTrack(ctx, type, start, dur, preferred, except) {
  const p = ctx.p;
  if (preferred && preferred !== 'new') {
    const t = p.tracks.find((x) => x.id === preferred);
    if (!t) throw new Error(`track ${preferred} tidak ada`);
    if (!overlaps(p, t.id, start, dur, except)) return t.id;
    ctx.notes.push(`track ${preferred} bertumpuk, klip dipindah ke track baru`);
  }
  if (preferred !== 'new') for (const t of tracksOfType(p, type)) if (!t.locked && !overlaps(p, t.id, start, dur, except)) return t.id;
  return addTrack(ctx, type).id;
}

function mainTrack(p) { return p.tracks.find((t) => t.main) || p.tracks.find((t) => t.type === 'video'); }

function setSettings(ctx, s) {
  ctx.touch('settings');
  const st = ctx.p.settings;
  if (s.aspect && s.aspect !== st.aspect && !s.w) {
    if (s.aspect === 'original') {
      const m = Object.values(ctx.p.media).find((x) => x.w && x.type !== 'audio');
      if (m) { s.w = m.w; s.h = m.h; }
    } else if (ASPECTS[s.aspect]) {
      const a = ASPECTS[s.aspect], short = Math.min(st.w, st.h) || 1080;
      if (a >= 1) { s.h = short; s.w = even(short * a); } else { s.w = short; s.h = even(short / a); }
    } else throw new Error('aspect tidak dikenal: ' + s.aspect);
  }
  for (const [k, v] of Object.entries(s)) if (k in SETTINGS_DEFAULTS || k === 'dur') st[k] = v;
  st.w = even(st.w); st.h = even(st.h);
}

function newClipFromMedia(ctx, m, args) {
  const kind = args.kind || (m.type === 'image' ? 'image' : m.type === 'audio' ? 'audio' : 'video');
  const inP = args.in != null ? num(args.in, 'in') : 0;
  const speed = args.speed || 1;
  let dur = args.dur != null ? num(args.dur, 'dur') : (m.type === 'image' ? 5 : (m.dur - inP) / speed);
  if (m.type !== 'image' && !args.loop) dur = Math.min(dur, (m.dur - inP) / speed);
  if (dur <= 0) throw new Error('durasi klip <= 0');
  return { kind, mediaId: m.id, dur: round3(dur), in: inP };
}

function resolveStart(ctx, args, type, dur) {
  const p = ctx.p;
  if (args.start === 'end' || args.start == null) {
    const tid = args.track && args.track !== 'new' ? args.track : (type === 'video' ? mainTrack(p)?.id : tracksOfType(p, type)[0]?.id);
    if (args.start === 'end' || (type === 'video' && args.start == null)) return tid ? trackEnd(p, tid) : 0;
    return 0;
  }
  return Math.max(0, num(args.start, 'start'));
}

function insertClip(ctx, c, args) {
  const type = kindTrackType(c.kind);
  if (args.ripple || args.insert) { // push later clips right on the target track
    const tid = args.track || mainTrack(ctx.p).id;
    for (const o of clipsOn(ctx.p, tid)) if (o.start >= c.start - EPS) ctx.clip(o.id).start = round3(o.start + c.dur);
    c.trackId = tid;
  } else c.trackId = placeTrack(ctx, type, c.start, c.dur, args.track);
  const t = ctx.p.tracks.find((x) => x.id === c.trackId);
  if (t.type !== type) throw new Error(`klip ${c.kind} tidak bisa di track ${t.type}`);
  ctx.putClip(c);
  return c;
}

const PASS = ['id', 'op', 'track', 'start', 'media', 'path', 'ripple', 'insert', 'loop', 'at', 'kind', 'in', 'dur'];
function extraFields(args) { const o = {}; for (const [k, v] of Object.entries(args)) if (!PASS.includes(k)) o[k] = v; return o; }

function splitClip(ctx, id, at) {
  const c = ctx.clip(id);
  if (at <= c.start + EPS || at >= c.start + c.dur - EPS) return null;
  const left = round3(at - c.start), right = round3(c.dur - left);
  const b = structuredClone(c);
  b.id = ctx.newId('c'); b.start = round3(at); b.dur = right;
  if (c.kind !== 'text' && c.kind !== 'image' && c.kind !== 'color') b.in = round3((c.in || 0) + (c.reverse ? 0 : left * (c.speed || 1)));
  if (c.reverse) c.in = round3((c.in || 0) + right * (c.speed || 1));
  c.dur = left;
  // keyframes: shift into the right part, keep left
  if (c.keyframes) {
    for (const [prop, keys] of Object.entries(c.keyframes)) {
      const mid = kfValue(keys, left, keys[0][1]);
      b.keyframes[prop] = [[0, mid], ...keys.filter((k) => k[0] > left + EPS).map((k) => [round3(k[0] - left), k[1], k[2]].filter((x) => x !== undefined))];
      c.keyframes[prop] = [...keys.filter((k) => k[0] < left - EPS), [left, mid]];
    }
  }
  if (c.words) { b.words = c.words.filter((w) => w[0] >= left).map((w) => [round3(w[0] - left), round3(w[1] - left), w[2]]); c.words = c.words.filter((w) => w[0] < left); }
  delete b.transition; delete c.animOut; delete b.animIn; c.fadeOut = 0; b.fadeIn = 0;
  ctx.putClip(b);
  return b.id;
}

// Remove a track that has just become empty (like CapCut). The main video track
// and the last audio track stay; a track locked by a running job is left alone.
function pruneIfEmpty(ctx, tid) {
  const p = ctx.p, t = p.tracks.find((x) => x.id === tid);
  if (!t || t.main || clipsOn(p, tid).length) return;
  if (t.type === 'audio' && p.tracks.filter((x) => x.type === 'audio').length === 1) return;
  try { ctx.checkTrack(tid); } catch { return; }
  ctx.touch('tracks'); p.tracks = p.tracks.filter((x) => x.id !== tid);
}
const isMain = (ctx, tid) => !!ctx.p.tracks.find((x) => x.id === tid)?.main;

function rippleClose(ctx, tid, from, amount) {
  for (const o of clipsOn(ctx.p, tid)) if (o.start >= from - EPS) ctx.clip(o.id).start = round3(Math.max(0, o.start - amount));
}

export const OPS = {
  async import(ctx, a) {
    const paths = a.paths || [a.path];
    const ids = [];
    let at = a.at === 'end' || a.at == null ? null : num(a.at, 'at');
    for (const fp of paths) {
      const info = await probeMedia(fp);
      const existing = Object.values(ctx.p.media).find((m) => m.path === info.path);
      const m = existing || { id: ctx.newId('m'), ...info };
      if (!existing) ctx.putMedia(m);
      ids.push(m.id);
      if (a.track || a.at != null || a.add) {
        const base = newClipFromMedia(ctx, m, {});
        const type = kindTrackType(base.kind);
        const tid = a.track && a.track !== 'auto' ? a.track : (type === 'video' ? mainTrack(ctx.p).id : tracksOfType(ctx.p, type)[0]?.id);
        const start = at != null ? at : (tid ? trackEnd(ctx.p, tid) : 0);
        const c = insertClip(ctx, { id: ctx.newId('c'), ...base, start }, { track: tid });
        ids.push(c.id);
        if (at != null) at += c.dur;
      }
    }
    return { id: ids[0], ids };
  },

  add_track(ctx, a) { return { id: addTrack(ctx, a.type || 'video', a.name, a.index, extraFields(a)).id }; },

  delete_track(ctx, a) {
    const p = ctx.p; ctx.track(a.id);
    for (const c of clipsOn(p, a.id)) ctx.delClip(c.id);
    p.tracks = p.tracks.filter((t) => t.id !== a.id);
    return {};
  },

  move_track(ctx, a) {
    const p = ctx.p; const t = ctx.track(a.id);
    p.tracks = p.tracks.filter((x) => x !== t);
    p.tracks.splice(Math.max(0, Math.min(p.tracks.length, a.index)), 0, t);
    return {};
  },

  add_clip(ctx, a) {
    const p = ctx.p;
    let c;
    if (a.media) {
      const m = p.media[a.media]; if (!m) throw new Error(`media ${a.media} tidak ada`);
      c = { id: ctx.newId('c'), ...newClipFromMedia(ctx, m, a) };
    } else {
      const kind = a.kind || (a.text != null ? 'text' : 'color');
      c = { id: ctx.newId('c'), kind, dur: num(a.dur ?? 3, 'dur') };
      if (kind === 'color') c.color = a.color || '#000000';
    }
    c.start = round3(resolveStart(ctx, a, kindTrackType(c.kind), c.dur));
    Object.assign(c, structuredClone(extraFields(a)));
    if (a.loop) c.loop = true;
    insertClip(ctx, c, a);
    return { id: c.id, track: c.trackId };
  },

  add_text(ctx, a) { return OPS.add_clip(ctx, { ...a, kind: 'text', text: a.text ?? 'Teks', dur: a.dur ?? 3, start: a.start ?? 0 }); },

  set(ctx, a) {
    const ids = a.ids || [a.id];
    const patch = a.set || Object.fromEntries(Object.entries(a).filter(([k]) => !['op', 'id', 'ids', 'ripple'].includes(k)));
    for (const id of ids) {
      if (id === 'settings') { setSettings(ctx, { ...patch }); continue; }
      const t = ctx.p.tracks.find((x) => x.id === id);
      if (t) { ctx.track(id); deepMerge(t, patch); for (const [k, v] of Object.entries(TRACK_DEFAULTS)) if (t[k] === v) delete t[k]; continue; }
      if (ctx.p.media[id]) { ctx.touch('m:' + id); deepMerge(ctx.p.media[id], patch); continue; }
      const c = ctx.clip(id);
      const before = { start: c.start, dur: c.dur, trackId: c.trackId, speed: c.speed || 1 };
      deepMerge(c, patch);
      if (patch.speed != null && patch.dur == null && c.mediaId) { // keep the same source span when speed changes
        c.dur = round3(before.dur * before.speed / patch.speed);
      }
      if (c.dur <= 0) throw new Error('dur harus > 0');
      const m = c.mediaId && ctx.p.media[c.mediaId];
      if (m && m.type !== 'image' && c.kind !== 'freeze' && !c.loop && c.in + c.dur * (c.speed || 1) > m.dur + 0.05)
        c.dur = round3((m.dur - c.in) / (c.speed || 1));
      if ((c.start !== before.start || c.dur !== before.dur) && overlaps(ctx.p, c.trackId, c.start, c.dur, c.id)) {
        if (a.ripple || (isMain(ctx, c.trackId) && c.start === before.start)) rippleClose(ctx, c.trackId, before.start + before.dur, before.dur - c.dur); // main track is magnetic
        else c.trackId = placeTrack(ctx, kindTrackType(c.kind), c.start, c.dur, null, c.id);
      }
      if (c.trackId !== before.trackId) pruneIfEmpty(ctx, before.trackId);
    }
    return { ids };
  },

  move(ctx, a) {
    const c = ctx.clip(a.id);
    const start = a.start != null ? Math.max(0, num(a.start, 'start')) : c.start;
    const target = a.track || c.trackId;
    const t = ctx.p.tracks.find((x) => x.id === target); if (!t) throw new Error('track tidak ada');
    if (t.type !== kindTrackType(c.kind)) throw new Error('tipe track tidak cocok');
    const from = c.trackId;
    c.start = round3(start);
    c.trackId = overlaps(ctx.p, target, c.start, c.dur, c.id) ? placeTrack(ctx, t.type, c.start, c.dur, null, c.id) : target;
    if (c.trackId !== from) pruneIfEmpty(ctx, from);
    return { id: c.id, track: c.trackId };
  },

  trim(ctx, a) { // a.side: 'start'|'end', a.to: timeline time
    const c = ctx.clip(a.id); const to = num(a.to, 'to');
    const sp = c.speed || 1, m = c.mediaId && ctx.p.media[c.mediaId];
    if (a.side === 'start') {
      let d = to - c.start;
      if (m && m.type !== 'image' && c.kind !== 'freeze') d = Math.max(d, -(c.in || 0) / sp);
      d = Math.min(d, c.dur - 0.05);
      c.start = round3(c.start + d); c.dur = round3(c.dur - d);
      if (c.kind !== 'text' && c.kind !== 'image' && c.kind !== 'color') c.in = round3((c.in || 0) + d * sp);
      if (c.keyframes) for (const k of Object.values(c.keyframes)) for (const kk of k) kk[0] = round3(kk[0] - d);
    } else {
      let nd = to - c.start;
      if (m && m.type !== 'image' && c.kind !== 'freeze' && !c.loop) nd = Math.min(nd, (m.dur - (c.in || 0)) / sp);
      const old = c.dur; c.dur = round3(Math.max(0.05, nd));
      if (isMain(ctx, c.trackId) && overlaps(ctx.p, c.trackId, c.start, c.dur, c.id)) rippleClose(ctx, c.trackId, c.start + old, old - c.dur);
    }
    if (overlaps(ctx.p, c.trackId, c.start, c.dur, c.id)) throw new Error('trim menabrak klip lain');
    return { id: c.id };
  },

  split(ctx, a) {
    const at = num(a.at, 'at');
    let ids = a.ids || (a.id ? [a.id] : null);
    if (!ids) ids = Object.values(ctx.p.clips).filter((c) => at > c.start + EPS && at < c.start + c.dur - EPS && (!a.tracks || a.tracks.includes(c.trackId))).map((c) => c.id);
    const created = ids.map((id) => splitClip(ctx, id, at)).filter(Boolean);
    return { id: created[0], ids: created };
  },

  delete(ctx, a) {
    const ids = a.ids || [a.id];
    for (const id of ids) {
      if (ctx.p.media[id]) { // delete media + its clips
        const tids = new Set();
        for (const c of Object.values(ctx.p.clips)) if (c.mediaId === id) { tids.add(c.trackId); ctx.delClip(c.id); }
        ctx.touch('m:' + id); delete ctx.p.media[id];
        for (const t of tids) pruneIfEmpty(ctx, t);
        continue;
      }
      const c = ctx.clip(id); ctx.delClip(id);
      if (a.ripple) rippleClose(ctx, c.trackId, c.start + c.dur, c.dur);
    }
    for (const t of [...ctx.p.tracks]) pruneIfEmpty(ctx, t.id); // also tidies tracks left empty earlier
    return { ids };
  },

  // Remove a time range from the timeline (all tracks or listed tracks), closing the gap.
  cut_range(ctx, a) {
    const from = num(a.from, 'from'), to = num(a.to, 'to'); if (to <= from) throw new Error('to <= from');
    const p = ctx.p, len = to - from;
    for (const c of Object.values(p.clips)) {
      if (a.tracks && !a.tracks.includes(c.trackId)) continue;
      if (c.start < to - EPS && c.start + c.dur > from + EPS) {
        let mid = c.id;
        if (c.start < from - EPS) mid = splitClip(ctx, c.id, from) || c.id;
        const mc = p.clips[mid];
        if (mc.start + mc.dur > to + EPS) splitClip(ctx, mid, to);
        ctx.delClip(mid);
      }
    }
    for (const c of Object.values(p.clips)) if ((!a.tracks || a.tracks.includes(c.trackId)) && c.start >= to - EPS) ctx.clip(c.id).start = round3(c.start - len);
    return {};
  },

  duplicate(ctx, a) {
    const c = ctx.clip(a.id);
    const d = structuredClone(c); d.id = ctx.newId('c');
    d.start = a.at != null ? num(a.at, 'at') : round3(c.start + c.dur);
    delete d.trackId;
    insertClip(ctx, d, { track: a.track || c.trackId });
    return { id: d.id };
  },

  freeze(ctx, a) { // insert a freeze frame of a video clip at timeline time `at`
    const c = ctx.clip(a.id); const at = a.at != null ? num(a.at, 'at') : c.start;
    const dur = a.dur ?? 2;
    const src = (c.in || 0) + (at - c.start) * (c.speed || 1);
    const right = splitClip(ctx, c.id, at);
    for (const o of clipsOn(ctx.p, c.trackId)) if (o.start >= at - EPS) ctx.clip(o.id).start = round3(o.start + dur);
    const f = { ...structuredClone(c), id: ctx.newId('c'), kind: 'freeze', in: round3(src), start: round3(at), dur, trackId: c.trackId, speed: 1 };
    delete f.keyframes; delete f.transition; delete f.animIn; delete f.animOut; f.muted = true;
    ctx.putClip(f);
    return { id: f.id, ids: [f.id, right].filter(Boolean) };
  },

  detach_audio(ctx, a) {
    const c = ctx.clip(a.id);
    if (c.kind !== 'video') throw new Error('hanya klip video');
    const ac = { id: ctx.newId('c'), kind: 'audio', mediaId: c.mediaId, start: c.start, dur: c.dur, in: c.in || 0, speed: c.speed, volume: c.volume, reverse: c.reverse };
    insertClip(ctx, ac, {});
    c.muted = true;
    return { id: ac.id };
  },

  keyframe(ctx, a) { // {id, prop, t (clip-relative) | at (timeline), v, ease, del}
    const c = ctx.clip(a.id);
    const t = round3(a.t != null ? num(a.t, 't') : num(a.at, 'at') - c.start);
    c.keyframes ||= {};
    const keys = (c.keyframes[a.prop] ||= []);
    const i = keys.findIndex((k) => Math.abs(k[0] - t) < 0.01);
    if (a.del) { if (i >= 0) keys.splice(i, 1); }
    else {
      const k = [t, num(a.v, 'v')]; if (a.ease) k.push(a.ease);
      if (i >= 0) keys[i] = k; else keys.push(k);
      keys.sort((x, y) => x[0] - y[0]);
    }
    return { id: c.id };
  },

  // items: [{s, e, t, w?:[[s,e,word],...]}] times in timeline seconds
  add_subtitles(ctx, a) {
    let tid = a.track;
    if (!tid || tid === 'new') tid = addTrack(ctx, 'text', a.name || 'Subtitle', null, { subtitle: true, style: a.style || { size: 0.055, y: 0.36, bg: null, strokeW: 0.1 } }).id;
    else ctx.track(tid);
    if (a.replace) for (const c of clipsOn(ctx.p, tid)) ctx.delClip(c.id);
    const ids = [];
    for (const it of a.items) {
      const s = num(it.s, 's'), e = num(it.e, 'e'); if (e - s < 0.05) continue;
      const c = { id: ctx.newId('c'), kind: 'text', trackId: tid, start: round3(s), dur: round3(e - s), text: it.t };
      if (it.w) c.words = it.w.map((w) => [round3(w[0] - s), round3(w[1] - s), w[2]]);
      if (it.t2) c.text2 = it.t2;
      ctx.putClip(c); ids.push(c.id);
    }
    return { id: tid, track: tid, ids };
  },

  marker(ctx, a) {
    ctx.touch('markers'); const p = ctx.p; p.markers ||= [];
    if (a.clear) p.markers = [];
    else if (a.del != null) p.markers = p.markers.filter((m) => Math.abs(m.t - a.del) > 0.01);
    else for (const t of a.ts || [a.t]) p.markers.push({ t: round3(num(t, 't')), label: a.label || '' });
    p.markers.sort((x, y) => x.t - y.t);
    return {};
  },

  settings(ctx, a) { setSettings(ctx, extraFields(a)); return {}; },
};
