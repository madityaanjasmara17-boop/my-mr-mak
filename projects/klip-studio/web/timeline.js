// Multi-track timeline: ruler, track headers, clips with thumbnails/waveforms,
// drag-move (across tracks), trim handles, snapping, transitions, drop from library.
import { S, h, $, refresh, select, seek, opsSafe, menu, isLocked, cmd, trackOf } from './app.js';
import { projectDuration, fmtTime, TRANSITIONS } from '/shared/core.mjs';

const TRACK_H = { video: 58, audio: 44, text: 32 };
const waves = new Map();

async function wave(m) {
  if (waves.has(m.id)) return waves.get(m.id);
  const p = fetch(`/media/${m.id}/wave`).then((r) => (r.ok ? r.arrayBuffer() : null)).then((b) => (b ? new Uint8Array(b) : null));
  waves.set(m.id, p); return p;
}

export class Timeline {
  constructor() {
    this.scroll = $('#lanesScroll'); this.lanes = $('#lanes'); this.list = $('#laneList'); this.heads = $('#headList');
    this.ruler = $('#ruler'); this.ph = $('#playhead');
    this.scroll.addEventListener('scroll', () => { $('#heads').scrollTop = this.scroll.scrollTop; this.drawRuler(); });
    this.scroll.addEventListener('wheel', (e) => {
      if (!e.ctrlKey) return; e.preventDefault();
      const r = this.scroll.getBoundingClientRect(), x = e.clientX - r.left + this.scroll.scrollLeft, t = x / S.zoom;
      this.setZoom(S.zoom * (e.deltaY < 0 ? 1.15 : 1 / 1.15));
      this.scroll.scrollLeft = t * S.zoom - (e.clientX - r.left);
    }, { passive: false });
    const scrub = (e) => { const r = this.lanes.getBoundingClientRect(); seek((e.clientX - r.left) / S.zoom); };
    this.ruler.addEventListener('pointerdown', (e) => { scrub(e); this.ruler.setPointerCapture(e.pointerId); this.ruler.onpointermove = scrub; this.ruler.onpointerup = () => (this.ruler.onpointermove = null); });
    this.ph.querySelector('.knob').addEventListener('pointerdown', (e) => { e.stopPropagation(); const k = e.target; k.setPointerCapture(e.pointerId); k.onpointermove = scrub; k.onpointerup = () => (k.onpointermove = null); });
    this.list.addEventListener('pointerdown', (e) => { if (e.target === this.list || e.target.classList.contains('lane')) { if (!e.shiftKey) select(null); scrub(e); } });
    $('#zoom').oninput = (e) => this.setZoom(Number(e.target.value));
  }
  setZoom(z) { S.zoom = Math.max(5, Math.min(400, z)); $('#zoom').value = S.zoom; this.render(); }
  fit() { const d = Math.max(5, projectDuration(S.p)); this.setZoom((this.scroll.clientWidth - 40) / d); }
  width() { return Math.max(this.scroll.clientWidth, (projectDuration(S.p) + 30) * S.zoom); }

  drawRuler() {
    const z = S.zoom, r = this.ruler; r.innerHTML = '';
    const steps = [0.1, 0.25, 0.5, 1, 2, 5, 10, 15, 30, 60, 120, 300];
    const step = steps.find((s) => s * z >= 70) || 600;
    const x0 = this.scroll.scrollLeft, x1 = x0 + this.scroll.clientWidth;
    for (let t = Math.floor(x0 / z / step) * step; t * z < x1; t += step) {
      r.append(h('div', { class: 'tick', style: { left: t * z + 'px', height: '10px' } }), h('div', { class: 'lbl', style: { left: t * z + 'px' } }, fmtTime(t, step < 1)));
      for (let k = 1; k < 5; k++) r.append(h('div', { class: 'tick', style: { left: (t + (step * k) / 5) * z + 'px', height: '4px' } }));
    }
    for (const m of S.p.markers || []) r.append(h('div', { class: 'mk', title: `${fmtTime(m.t)} ${m.label || ''} (klik kanan: hapus)`, style: { left: m.t * z + 'px' }, oncontextmenu: (e) => { e.preventDefault(); opsSafe([{ op: 'marker', del: m.t }]); }, onpointerdown: (e) => { e.stopPropagation(); seek(m.t); } }));
  }

  updatePlayhead() {
    const x = S.playhead * S.zoom; this.ph.style.left = x + 'px';
    if (S.playing) { const sl = this.scroll.scrollLeft, w = this.scroll.clientWidth; if (x > sl + w - 40 || x < sl) this.scroll.scrollLeft = x - 60; }
  }

  render() {
    const p = S.p; if (!p) return;
    this.lanes.style.width = this.width() + 'px';
    this.heads.innerHTML = ''; this.list.innerHTML = '';
    // visual tracks are composited bottom→top, so show them top→bottom reversed (CapCut style)
    const order = [...p.tracks.filter((t) => t.type !== 'audio').reverse(), ...p.tracks.filter((t) => t.type === 'audio')];
    for (const t of order) {
      const H = TRACK_H[t.type], locked = !!S.locks['t:' + t.id];
      const ic = (k, on, off, title) => h('button', { class: t[k] ? 'on' : '', title, onclick: () => opsSafe([{ op: 'set', id: t.id, [k]: !t[k] }]) }, t[k] ? on : off);
      this.heads.append(h('div', { class: 'thead' + (locked ? ' locked' : ''), style: { height: H + 'px' }, title: locked ? `Dikunci: ${S.locks['t:' + t.id].reason} (${S.locks['t:' + t.id].actor})` : '' ,
        oncontextmenu: (e) => { e.preventDefault(); menu(e, [['Ganti nama', () => { const n = prompt('Nama track', t.name); if (n) opsSafe([{ op: 'set', id: t.id, name: n }]); }], ['Hapus track', () => opsSafe([{ op: 'delete_track', id: t.id }])], ['Pindah ke atas', () => opsSafe([{ op: 'move_track', id: t.id, index: p.tracks.indexOf(t) + 1 }])], ['Pindah ke bawah', () => opsSafe([{ op: 'move_track', id: t.id, index: Math.max(0, p.tracks.indexOf(t) - 1) }])]]); } },
        h('span', { class: 'tn', title: t.name }, { video: t.main ? '🎞' : '▣', audio: '♪', text: t.subtitle ? '💬' : 'T' }[t.type] + ' ' + t.name),
        locked ? h('span', { title: 'Sedang dipakai AI lokal' }, '🔒') : null,
        t.type !== 'text' ? ic('muted', '🔇', '🔊', 'Bisukan') : null,
        t.type !== 'audio' ? ic('hidden', '🚫', '👁', 'Sembunyikan') : null,
        ic('locked', '🔒', '🔓', 'Kunci track')));
      const lane = h('div', { class: 'lane' + (locked || t.locked ? ' locked' : ''), style: { height: H + 'px' } });
      lane.dataset.track = t.id; lane.dataset.type = t.type;
      this.laneDrop(lane, t);
      const clips = Object.values(p.clips).filter((c) => c.trackId === t.id).sort((a, b) => a.start - b.start);
      clips.forEach((c, i) => {
        lane.append(this.clipEl(c, t, H));
        const prev = clips[i - 1];
        if (prev && t.type === 'video' && Math.abs(prev.start + prev.dur - c.start) < 0.01) lane.append(this.transEl(c));
      });
      this.list.append(lane);
    }
    this.drawRuler(); this.updatePlayhead();
  }

  transEl(c) {
    return h('div', { class: 'trans' + (c.transition ? ' has' : ''), style: { left: c.start * S.zoom + 'px' }, title: c.transition ? `Transisi ${c.transition.type} ${c.transition.dur}s` : 'Tambah transisi',
      onpointerdown: (e) => e.stopPropagation(),
      onclick: (e) => menu(e, [['Tanpa transisi', () => opsSafe([{ op: 'set', id: c.id, transition: null }])], ...TRANSITIONS.slice(0, 16).map((tp) => [tp, () => opsSafe([{ op: 'set', id: c.id, transition: { type: tp, dur: c.transition?.dur || 0.5 } }])]), ['Lainnya… (panel Transisi)', () => { S.tab = 'trans'; select(c.id); }]]) }, '⋈');
  }

  clipEl(c, t, H) {
    const z = S.zoom, m = S.p.media[c.mediaId];
    const cls = ['clip', c.kind === 'audio' ? 'audio' : c.kind === 'text' ? (t.subtitle ? 'sub' : 'text') : '', S.sel.has(c.id) ? 'sel' : '', isLocked(c) ? 'ai-locked' : ''].join(' ');
    const el = h('div', { class: cls, style: { left: c.start * z + 'px', width: Math.max(4, c.dur * z) + 'px' } });
    el.dataset.id = c.id;
    let label = c.kind === 'text' ? (c.text || '').replace(/\n/g, ' ⏎ ') : c.kind === 'color' ? 'Warna' : m ? m.name : '?';
    if (c.speed && c.speed !== 1) label = `${c.speed}x · ${label}`;
    if (c.reverse) label = '⇆ ' + label;
    if (c.kind === 'freeze') label = '❄ ' + label;
    el.append(h('div', { class: 'lab' }, label));
    const fx = [c.filter && '🎨', c.effects?.length && '✨', c.keyframes && '◆', (c.animIn || c.animOut || c.textAnimIn) && '➚', c.chroma && '🟩', c.mask && '◐', c.muted && '🔇'].filter(Boolean).join('');
    if (fx) el.append(h('div', { class: 'fx' }, fx));
    if (m && m.thumbs && (c.kind === 'video' || c.kind === 'image' || c.kind === 'freeze')) {
      el.style.backgroundImage = `url(/media/${m.id}/thumbs)`;
      if (m.type === 'video' && c.kind === 'video' && m.thumbN) {
        const sp = c.speed || 1, full = (m.dur / sp) * z;
        el.style.backgroundSize = `${full}px 100%`; el.style.backgroundPosition = `${-(c.in / sp) * z}px 0`;
        el.style.backgroundRepeat = 'no-repeat';
      } else { el.style.backgroundSize = 'auto 100%'; }
    }
    if (m && m.wave && (c.kind === 'audio' || (c.kind === 'video' && t.type === 'video' && H > 40))) {
      const cv = h('canvas', { class: 'wave' }); el.append(cv);
      wave(m).then((pk) => {
        if (!pk) return; const w = Math.min(4000, Math.max(4, c.dur * z)); cv.width = w; cv.height = 30;
        const g = cv.getContext('2d'); g.fillStyle = c.kind === 'audio' ? 'rgba(255,255,255,.75)' : 'rgba(120,255,200,.45)';
        const sp = c.speed || 1;
        for (let x = 0; x < w; x++) { const st = c.in + (x / w) * c.dur * sp; const v = pk[Math.floor(st * 100)] || 0; const hh = (v / 255) * 30 * Math.min(1.5, c.volume ?? 1); g.fillRect(x, 30 - hh, 1, hh); }
      });
    }
    el.append(h('div', { class: 'h l' }), h('div', { class: 'h r' }));
    el.addEventListener('pointerdown', (e) => this.drag(e, c, el));
    el.addEventListener('contextmenu', (e) => {
      e.preventDefault(); if (!S.sel.has(c.id)) select(c.id);
      menu(e, [['Potong di playhead', cmd.split], ['Duplikat', cmd.duplicate], ['Hapus', () => cmd.delete()], ['Hapus & rapatkan', cmd.ripple],
        ...(c.kind === 'video' ? [['Pisahkan audio', cmd.detach], ['Bekukan frame', cmd.freeze], ['Putar terbalik', cmd.reverse]] : []),
        ['Salin gaya ke semua klip track ini', () => { const { id, trackId, start, dur, in: _i, mediaId, text, words, ...style } = c; opsSafe(Object.values(S.p.clips).filter((x) => x.trackId === c.trackId && x.id !== c.id).map((x) => ({ op: 'set', id: x.id, ...style }))); }]]);
    });
    return el;
  }

  snapPoints(exclude) {
    const pts = [0, S.playhead, ...(S.p.markers || []).map((m) => m.t)];
    for (const c of Object.values(S.p.clips)) if (!exclude.has(c.id)) pts.push(c.start, c.start + c.dur);
    return pts;
  }
  snap(t, pts) {
    if (!S.snap) return { t };
    const th = 8 / S.zoom; let best = null;
    for (const p of pts) if (Math.abs(p - t) < th && (best == null || Math.abs(p - t) < Math.abs(best - t))) best = p;
    return best == null ? { t } : { t: best, line: best };
  }
  showSnap(t) { this.lanes.querySelector('.snapline')?.remove(); if (t != null) this.lanes.append(h('div', { class: 'snapline', style: { left: t * S.zoom + 'px' } })); }

  drag(e, c, el) {
    if (e.button !== 0) return;
    e.stopPropagation();
    if (!S.sel.has(c.id) || e.shiftKey) select(c.id, e.shiftKey);
    if (isLocked(c) || trackOf(c.trackId)?.locked) return;
    const mode = e.target.classList.contains('l') ? 'l' : e.target.classList.contains('r') ? 'r' : 'move';
    const x0 = e.clientX, y0 = e.clientY, z = S.zoom;
    const group = mode === 'move' ? [...S.sel].map((id) => S.p.clips[id]).filter(Boolean) : [c];
    const els = group.map((g) => this.list.querySelector(`.clip[data-id="${g.id}"]`));
    const pts = this.snapPoints(new Set(group.map((g) => g.id)));
    const m = S.p.media[c.mediaId];
    let dt = 0, targetLane = null, moved = false;
    const onMove = (ev) => {
      const dx = (ev.clientX - x0) / z; if (!moved && Math.abs(ev.clientX - x0) < 3 && Math.abs(ev.clientY - y0) < 3) return; moved = true;
      if (mode === 'move') {
        let ns = Math.max(0, c.start + dx);
        let s1 = this.snap(ns, pts), s2 = this.snap(ns + c.dur, pts);
        if (s1.line != null) ns = s1.t; else if (s2.line != null) ns = s2.t - c.dur;
        this.showSnap(s1.line ?? s2.line);
        dt = ns - c.start;
        els.forEach((x, i) => x && (x.style.left = Math.max(0, group[i].start + dt) * z + 'px'));
        const lane = document.elementFromPoint(ev.clientX, ev.clientY)?.closest('.lane');
        this.list.querySelectorAll('.lane').forEach((l) => l.classList.remove('drop-ok'));
        const kindType = c.kind === 'audio' ? 'audio' : c.kind === 'text' ? 'text' : 'video';
        if (lane && lane.dataset.type === kindType && group.length === 1) { targetLane = lane.dataset.track; lane.classList.add('drop-ok'); if (lane !== el.parentElement) lane.append(el); }
      } else if (mode === 'l') {
        let ns = this.snap(c.start + dx, pts); this.showSnap(ns.line);
        let nsT = Math.min(ns.t, c.start + c.dur - 0.05);
        if (m && m.type !== 'image' && c.kind !== 'freeze' && c.kind !== 'text') nsT = Math.max(nsT, c.start - (c.in || 0) / (c.speed || 1));
        dt = Math.max(0, nsT) - c.start;
        el.style.left = (c.start + dt) * z + 'px'; el.style.width = (c.dur - dt) * z + 'px';
      } else {
        let ne = this.snap(c.start + c.dur + dx, pts); this.showSnap(ne.line);
        let ndur = Math.max(0.05, ne.t - c.start);
        if (m && m.type !== 'image' && c.kind !== 'freeze' && !c.loop) ndur = Math.min(ndur, (m.dur - (c.in || 0)) / (c.speed || 1));
        dt = ndur - c.dur; el.style.width = ndur * z + 'px';
      }
    };
    const onUp = () => {
      removeEventListener('pointermove', onMove); removeEventListener('pointerup', onUp); this.showSnap(null);
      this.list.querySelectorAll('.lane').forEach((l) => l.classList.remove('drop-ok'));
      if (!moved) { return; }
      if (mode === 'move') {
        const opsL = group.map((g) => ({ op: 'move', id: g.id, start: Math.max(0, +(g.start + dt).toFixed(3)), ...(targetLane && group.length === 1 ? { track: targetLane } : {}) }));
        opsSafe(opsL).then((r) => { if (!r) this.render(); });
      } else if (mode === 'l') opsSafe([{ op: 'trim', id: c.id, side: 'start', to: +(c.start + dt).toFixed(3) }]).then((r) => { if (!r) this.render(); });
      else opsSafe([{ op: 'trim', id: c.id, side: 'end', to: +(c.start + c.dur + dt).toFixed(3) }]).then((r) => { if (!r) this.render(); });
    };
    addEventListener('pointermove', onMove); addEventListener('pointerup', onUp);
  }

  laneDrop(lane, t) {
    lane.addEventListener('dragover', (e) => { if (e.dataTransfer.types.includes('klip/media') || e.dataTransfer.types.includes('klip/text')) { e.preventDefault(); lane.classList.add('drop-ok'); } });
    lane.addEventListener('dragleave', () => lane.classList.remove('drop-ok'));
    lane.addEventListener('drop', (e) => {
      e.preventDefault(); lane.classList.remove('drop-ok');
      const r = this.lanes.getBoundingClientRect(); const at = Math.max(0, +((e.clientX - r.left) / S.zoom).toFixed(3));
      const mid = e.dataTransfer.getData('klip/media');
      if (mid) {
        const m = S.p.media[mid]; const type = m.type === 'audio' ? 'audio' : 'video';
        opsSafe([{ op: 'add_clip', media: mid, start: at, track: type === t.type ? t.id : undefined }]);
      }
      const tx = e.dataTransfer.getData('klip/text');
      if (tx) opsSafe([{ op: 'add_text', ...JSON.parse(tx), start: at, track: t.type === 'text' ? t.id : undefined }]);
    });
  }
}
