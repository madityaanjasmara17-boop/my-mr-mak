// Right panel: properties of the selected clip(s), or project settings.
import { S, h, $, opsSafe, selClips, fullClip, player, trackOf, runAI, refresh } from './app.js';
import { FILTERS, EFFECTS, ANIMS, TEXT_ANIMS, TRANSITIONS, VOICES, ASPECTS, FPS_LIST, kfValue, fmtTime, RES_LABEL } from '/shared/core.mjs';

export const FONTS = ['Arial', 'Arial Black', 'Segoe UI', 'Segoe UI Black', 'Impact', 'Bahnschrift', 'Calibri', 'Cambria', 'Candara', 'Comic Sans MS', 'Consolas', 'Constantia', 'Corbel', 'Courier New', 'Franklin Gothic Medium', 'Gabriola', 'Georgia', 'Ink Free', 'Lucida Console', 'Palatino Linotype', 'Segoe Print', 'Segoe Script', 'Sitka Text', 'Tahoma', 'Times New Roman', 'Trebuchet MS', 'Verdana'];

const getPath = (o, p) => p.split('.').reduce((a, k) => (a == null ? a : a[k]), o);
function patchFor(path, v) { const ks = path.split('.'); const o = {}; let cur = o; ks.forEach((k, i) => { if (i === ks.length - 1) cur[k] = v; else cur = cur[k] = {}; }); return o; }
function setLocal(ids, path, v) { // optimistic preview while dragging a slider
  for (const id of ids) { const c = S.p.clips[id] || (id === 'settings' ? S.p.settings : null); if (!c) continue; const ks = path.split('.'); let o = c; ks.slice(0, -1).forEach((k) => (o = o[k] ||= {})); o[ks.at(-1)] = v; }
  player.draw();
}

let ids = [];
const first = () => fullClip(S.p.clips[ids[0]]);

function commit(path, v, kfProp) {
  const c = S.p.clips[ids[0]];
  if (kfProp && c?.keyframes?.[kfProp]?.length) return opsSafe(ids.map((id) => ({ op: 'keyframe', id, prop: kfProp, at: S.playhead, v })));
  return opsSafe([{ op: 'set', ids, ...patchFor(path, v) }]);
}

function kfButton(prop, path) {
  const c = first(); const keys = c.keyframes?.[prop] || []; const ct = S.playhead - c.start;
  const at = keys.find((k) => Math.abs(k[0] - ct) < 0.02);
  return h('button', {
    class: 'kf' + (keys.length ? ' has' : '') + (at ? ' at' : ''), title: at ? 'Hapus keyframe di playhead' : 'Tambah keyframe di playhead (◆)',
    onclick: () => {
      if (ct < 0 || ct > c.dur) return;
      const v = keys.length ? kfValue(keys, ct, getPath(c, path)) : getPath(c, path);
      opsSafe(ids.map((id) => ({ op: 'keyframe', id, prop, t: +ct.toFixed(3), v, del: !!at })));
    },
  }, '◆');
}

function slider(label, path, min, max, step, o = {}) {
  const c = first();
  const kp = o.kf; const ct = S.playhead - c.start;
  let v = kp && c.keyframes?.[kp]?.length ? kfValue(c.keyframes[kp], ct, getPath(c, path)) : getPath(c, path);
  v = v ?? o.def ?? 0;
  const fmt = o.fmt || ((x) => (Math.abs(x) < 10 ? (+x).toFixed(2) : Math.round(x)));
  const val = h('input', { type: 'number', class: 'val', value: +(+v).toFixed(3), step, onchange: (e) => commit(path, Number(e.target.value), kp) });
  const r = h('input', { type: 'range', min, max, step, value: v,
    oninput: (e) => { const x = Number(e.target.value); val.value = fmt(x); if (!kp || !c.keyframes?.[kp]?.length) setLocal(ids, path, x); },
    onchange: (e) => commit(path, Number(e.target.value), kp),
    ondblclick: () => commit(path, o.def ?? 0, kp) });
  return h('div', { class: 'row', title: 'Klik ganda = reset' }, h('label', {}, label), r, val, kp ? kfButton(kp, path) : null);
}
function select(label, path, options, o = {}) {
  const c = first(); const v = getPath(c, path);
  const s = h('select', { onchange: (e) => commit(path, o.map ? o.map(e.target.value) : e.target.value) }, options.map(([k, l]) => h('option', { value: k, selected: String(v ?? '') === String(k) }, l)));
  return h('div', { class: 'row' }, h('label', {}, label), s);
}
function check(label, path) { const c = first(); return h('label', { class: 'chk', style: { marginRight: '10px' } }, h('input', { type: 'checkbox', checked: !!getPath(c, path), onchange: (e) => commit(path, e.target.checked) }), label); }
function color(label, path, nullable) {
  const c = first(); const v = getPath(c, path);
  return h('div', { class: 'row' }, h('label', {}, label), h('input', { type: 'color', value: v || '#000000', onchange: (e) => commit(path, e.target.value) }),
    nullable ? h('label', { class: 'chk' }, h('input', { type: 'checkbox', checked: !!v, onchange: (e) => commit(path, e.target.checked ? (v || '#000000') : null) }), 'aktif') : null);
}
function animRow(label, key, list) {
  const c = first(); const a = c[key];
  return h('div', {}, h('h4', {}, label), h('div', { class: 'chips' }, h('span', { class: 'chip' + (!a ? ' on' : ''), onclick: () => commit(key, null) }, 'Tidak ada'),
    list.map((t) => h('span', { class: 'chip' + (a?.type === t ? ' on' : ''), onclick: () => commit(key, { type: t, dur: a?.dur || (t === 'typewriter' ? 1.2 : 0.5) }) }, t))),
  a ? slider('Durasi', key + '.dur', 0.1, Math.max(0.2, Math.min(5, c.dur)), 0.05) : null);
}

const TABS = {
  video: ['Dasar', 'Warna', 'Efek', 'Animasi', 'Kecepatan', 'Audio', 'Lanjut'],
  image: ['Dasar', 'Warna', 'Efek', 'Animasi', 'Lanjut'], freeze: ['Dasar', 'Warna', 'Efek', 'Animasi', 'Lanjut'], color: ['Dasar', 'Animasi'],
  audio: ['Audio', 'Kecepatan'], text: ['Teks', 'Gaya', 'Animasi', 'Dasar'],
};

const sections = {
  Dasar() {
    const c = first();
    return [h('h4', {}, 'Transformasi'),
      slider('Skala', 'scale', 0.05, 4, 0.01, { kf: 'scale', def: 1 }),
      slider('Posisi X', 'x', -1, 1, 0.005, { kf: 'x' }), slider('Posisi Y', 'y', -1, 1, 0.005, { kf: 'y' }),
      slider('Rotasi', 'rotation', -180, 180, 1, { kf: 'rotation' }), slider('Opasitas', 'opacity', 0, 1, 0.01, { kf: 'opacity', def: 1 }),
      c.kind !== 'text' ? [select('Isi kanvas', 'fit', [['contain', 'Pas (contain)'], ['cover', 'Penuh (cover)'], ['fill', 'Regang (fill)']]),
        h('div', { class: 'row' }, check('Balik horizontal', 'flipH'), check('Balik vertikal', 'flipV')),
        h('h4', {}, 'Crop'), slider('Kiri', 'crop.l', 0, 0.9, 0.005), slider('Kanan', 'crop.r', 0, 0.9, 0.005), slider('Atas', 'crop.t', 0, 0.9, 0.005), slider('Bawah', 'crop.b', 0, 0.9, 0.005),
        c.kind !== 'color' ? [h('h4', {}, 'Hapus latar (AI)'), (() => {
          const q = h('select', {}, [['fast', 'Cepat'], ['smooth', 'Halus'], ['best', 'Terbaik (lambat)']].map(([k, l]) => h('option', { value: k }, l)));
          const isVid = S.p.media[c.mediaId]?.type === 'video' && c.kind === 'video';
          return h('div', {}, h('div', { class: 'row' }, h('button', { class: 'primary', onclick: () => runAI('remove_bg', { id: c.id, quality: q.value }) }, '✂ Hapus latar'), isVid ? q : null),
            h('p', { class: 'muted small' }, isVid ? 'Video: masker dibuat per frame lalu disimpan sebagai WebM transparan (mode Cepat ±1–2 dtk per frame masker, 8 masker/dtk).' : 'Foto: objek dipisahkan dari latar (±5 dtk), hasilnya PNG transparan. Klip diganti otomatis; undo untuk kembali.'));
        })()] : null,
        h('h4', {}, 'Latar kanvas'), slider('Latar blur', 'bgBlur', 0, 1, 0.01),
        c.kind === 'color' ? color('Warna', 'color') : null] : null,
      h('h4', {}, 'Waktu'), slider('Mulai', 'start', 0, 3600, 0.01), slider('Durasi', 'dur', 0.05, Math.max(30, c.dur * 2), 0.01),
      c.kind !== 'text' && c.kind !== 'color' ? [slider('Fade in', 'fadeIn', 0, Math.min(5, c.dur), 0.05), slider('Fade out', 'fadeOut', 0, Math.min(5, c.dur), 0.05)] : null,
      h('p', { class: 'muted small' }, '◆ = keyframe di posisi playhead. Setelah ada keyframe, menggeser slider mengubah nilai keyframe di playhead.')];
  },
  Warna() {
    const c = first();
    return [h('h4', {}, 'Filter'), h('div', { class: 'chips' }, h('span', { class: 'chip' + (!c.filter ? ' on' : ''), onclick: () => commit('filter', null) }, 'Asli'),
      Object.entries(FILTERS).map(([k, f]) => h('span', { class: 'chip' + ((c.filter?.name || c.filter) === k ? ' on' : ''), onclick: () => commit('filter', { name: k, intensity: c.filter?.intensity ?? 1 }) }, f.label))),
    c.filter ? slider('Intensitas', 'filter.intensity', 0, 1, 0.01, { def: 1 }) : null,
    h('h4', {}, 'Penyesuaian'),
    slider('Kecerahan', 'adjust.brightness', -1, 1, 0.01), slider('Kontras', 'adjust.contrast', -1, 1, 0.01), slider('Saturasi', 'adjust.saturation', -1, 1, 0.01),
    slider('Suhu', 'adjust.temperature', -1, 1, 0.01), slider('Hue', 'adjust.hue', -180, 180, 1), slider('Gamma', 'adjust.gamma', -0.8, 1.5, 0.01),
    slider('Tajam', 'adjust.sharpen', 0, 2, 0.01), slider('Vignette', 'adjust.vignette', 0, 1, 0.01), slider('Blur', 'adjust.blur', 0, 2, 0.01), slider('Grain', 'adjust.grain', 0, 1, 0.01),
    h('button', { onclick: () => commit('adjust', null) }, 'Reset penyesuaian'),
    c.matrix ? h('div', { class: 'card small' }, '🎯 Warna dicocokkan dengan referensi (matriks RGB).', h('button', { style: { marginLeft: '6px' }, onclick: () => commit('matrix', null) }, 'Hapus')) : null];
  },
  Efek() {
    const c = first(); const list = c.effects || [];
    return [h('h4', {}, 'Efek video'), h('div', { class: 'chips' }, Object.entries(EFFECTS).map(([k, l]) => {
      const on = list.some((e) => e.type === k);
      return h('span', { class: 'chip' + (on ? ' on' : ''), onclick: () => commit('effects', on ? list.filter((e) => e.type !== k) : [...list, { type: k, intensity: 0.5 }]) }, l);
    })),
    list.map((e, i) => h('div', { class: 'row' }, h('label', {}, EFFECTS[e.type]), h('input', { type: 'range', min: 0, max: 1, step: 0.01, value: e.intensity ?? 0.5, onchange: (ev) => commit('effects', list.map((x, j) => (j === i ? { ...x, intensity: Number(ev.target.value) } : x))) }))),
    h('h4', {}, 'Chroma key (layar hijau)'),
    h('div', { class: 'row' }, h('label', {}, 'Aktif'), h('input', { type: 'checkbox', checked: !!c.chroma, onchange: (e) => commit('chroma', e.target.checked ? { color: '#00ff00', similarity: 0.3, blend: 0.1 } : null) })),
    c.chroma ? [color('Warna kunci', 'chroma.color'), slider('Kemiripan', 'chroma.similarity', 0.01, 1, 0.01), slider('Halus', 'chroma.blend', 0, 1, 0.01)] : null,
    h('h4', {}, 'Mask'),
    h('div', { class: 'chips' }, [['', 'Tidak ada'], ['circle', 'Lingkaran'], ['rect', 'Persegi'], ['linear', 'Linear']].map(([k, l]) => h('span', { class: 'chip' + ((c.mask?.shape || '') === k ? ' on' : ''), onclick: () => commit('mask', k ? { shape: k, x: 0.5, y: 0.5, w: 0.6, h: 0.6, feather: 0.05 } : null) }, l))),
    c.mask ? [slider('Pusat X', 'mask.x', 0, 1, 0.01), slider('Pusat Y', 'mask.y', 0, 1, 0.01), c.mask.shape !== 'linear' ? [slider('Lebar', 'mask.w', 0.02, 2, 0.01), slider('Tinggi', 'mask.h', 0.02, 2, 0.01)] : slider('Sudut', 'mask.angle', -180, 180, 1), slider('Feather', 'mask.feather', 0.001, 0.5, 0.005), h('div', { class: 'row' }, check('Balik', 'mask.invert'))] : null];
  },
  Animasi() {
    const c = first();
    const list = c.kind === 'text' ? TEXT_ANIMS : ANIMS;
    const out = [animRow('Animasi masuk', c.kind === 'text' ? 'textAnimIn' : 'animIn', list), animRow('Animasi keluar', c.kind === 'text' ? 'textAnimOut' : 'animOut', list.filter((x) => !['typewriter', 'karaoke'].includes(x)))];
    const prev = Object.values(S.p.clips).find((x) => x.trackId === c.trackId && Math.abs(x.start + x.dur - c.start) < 0.01);
    if (c.kind !== 'text' && prev) out.push(h('h4', {}, 'Transisi dari klip sebelumnya'), h('div', { class: 'chips' }, h('span', { class: 'chip' + (!c.transition ? ' on' : ''), onclick: () => commit('transition', null) }, 'Tidak ada'), TRANSITIONS.map((t) => h('span', { class: 'chip' + (c.transition?.type === t ? ' on' : ''), onclick: () => commit('transition', { type: t, dur: c.transition?.dur || 0.5 }) }, t))), c.transition ? slider('Durasi', 'transition.dur', 0.1, 3, 0.05) : null);
    return out;
  },
  Kecepatan() {
    const c = first();
    return [h('h4', {}, 'Kecepatan'), h('div', { class: 'chips' }, [0.25, 0.5, 0.75, 1, 1.5, 2, 3, 5, 10].map((v) => h('span', { class: 'chip' + ((c.speed || 1) === v ? ' on' : ''), onclick: () => commit('speed', v) }, v + 'x'))),
      slider('Kustom', 'speed', 0.1, 16, 0.05, { def: 1 }),
      h('div', { class: 'row' }, check('Putar terbalik', 'reverse'), check('Ulang (loop)', 'loop')),
      h('p', { class: 'muted small' }, 'Pitch suara tetap (atempo). Durasi klip menyesuaikan kecepatan.')];
  },
  Audio() {
    const c = first();
    return [h('h4', {}, 'Volume'), slider('Volume', 'volume', 0, 3, 0.01, { kf: 'volume', def: 1 }), h('div', { class: 'row' }, check('Bisukan', 'muted')),
      slider('Fade in', 'fadeIn', 0, Math.min(10, c.dur), 0.05), slider('Fade out', 'fadeOut', 0, Math.min(10, c.dur), 0.05),
      h('h4', {}, 'Pengubah suara'), h('div', { class: 'chips' }, h('span', { class: 'chip' + (!c.audioFx.voice ? ' on' : ''), onclick: () => commit('audioFx.voice', null) }, 'Asli'), VOICES.map((v) => h('span', { class: 'chip' + (c.audioFx.voice === v ? ' on' : ''), onclick: () => commit('audioFx.voice', v) }, v))),
      slider('Pitch (semitone)', 'audioFx.pitch', -12, 12, 1),
      h('div', { class: 'row' }, check('Kurangi noise', 'audioFx.denoise'), check('Normalisasi', 'audioFx.normalize')),
      c.kind === 'video' ? h('button', { onclick: () => opsSafe([{ op: 'detach_audio', id: c.id }]) }, '♪↓ Pisahkan audio') : null,
      h('div', { class: 'row' }, h('button', { onclick: () => runAI('beats', { id: c.id }) }, '🥁 Deteksi beat'), h('button', { onclick: () => runAI('silence', { id: c.id }) }, '✂ Hapus hening'))];
  },
  Lanjut() {
    const c = first();
    return [h('h4', {}, 'Otomatis'), h('div', { class: 'row' }, h('button', { onclick: () => runAI('scenes', { id: c.id }) }, '🎬 Potong per adegan'), c.kind === 'video' ? h('button', { onclick: () => runAI('silence', { id: c.id }) }, '✂ Hapus hening') : null),
      h('h4', {}, 'Info'), h('div', { class: 'muted small mono' }, `id ${c.id} · track ${c.trackId}\n`, c.mediaId ? `${S.p.media[c.mediaId]?.name} · in ${c.in}s` : '')];
  },
  Teks() {
    const c = first(); const tr = trackOf(c.trackId);
    const ta = h('textarea', { rows: 3, value: c.text, onchange: (e) => commit('text', e.target.value) });
    return [ta, c.text2 ? h('div', { class: 'muted small' }, c.text2) : null,
      h('div', { class: 'row' }, h('label', {}, 'Font'), h('select', { onchange: (e) => commit('font', e.target.value) }, FONTS.map((f) => h('option', { value: f, selected: c.font === f, style: { fontFamily: f } }, f)))),
      slider('Ukuran', 'size', 0.015, 0.3, 0.001, { def: 0.065 }), color('Warna', 'color'),
      h('div', { class: 'row' }, check('Tebal', 'bold'), check('Miring', 'italic'), check('Garis bawah', 'underline')),
      slider('Jarak huruf', 'letterSpacing', -0.1, 0.5, 0.005), slider('Lebar maks', 'wrap', 0.2, 1, 0.01, { def: 0.9 }),
      tr.subtitle ? h('div', { class: 'card small' }, '💬 Track subtitle: gaya di tab "Gaya" bisa diterapkan ke semua baris.', h('br'),
        h('button', { onclick: () => { const { text, words, text2, id, trackId, start, dur, ...st } = S.p.clips[c.id]; opsSafe([{ op: 'set', id: tr.id, style: st }, ...Object.values(S.p.clips).filter((x) => x.trackId === tr.id).map((x) => ({ op: 'set', id: x.id, ...Object.fromEntries(Object.keys(st).map((k) => [k, null])) }))]); } }, 'Terapkan gaya ini ke semua subtitle')) : null];
  },
  Gaya() {
    const c = first();
    const presets = [['Klasik', { color: '#ffffff', strokeColor: '#000000', strokeW: 0.08, bg: null, shadow: 0 }], ['Kotak', { color: '#ffffff', bg: '#000000', bgOpacity: 0.65, strokeW: 0 }], ['Kuning', { color: '#ffd400', strokeColor: '#000000', strokeW: 0.1, bg: null }],
      ['Neon', { color: '#00fff0', strokeColor: '#ff00e6', strokeW: 0.05, shadow: 0.06, shadowColor: '#ff00e6', bg: null }], ['Putih bersih', { color: '#ffffff', strokeW: 0, shadow: 0.04, bg: null }], ['Label', { color: '#111111', bg: '#ffffff', bgOpacity: 1, strokeW: 0 }]];
    return [h('h4', {}, 'Preset'), h('div', { class: 'chips' }, presets.map(([n, st]) => h('span', { class: 'chip', onclick: () => opsSafe([{ op: 'set', ids, ...st }]) }, n))),
      h('h4', {}, 'Garis tepi & bayangan'), color('Tepi', 'strokeColor'), slider('Tebal tepi', 'strokeW', 0, 0.4, 0.005), color('Bayangan', 'shadowColor'), slider('Jarak bayangan', 'shadow', 0, 0.3, 0.005),
      h('h4', {}, 'Latar teks'), color('Kotak', 'bg', true), slider('Opasitas kotak', 'bgOpacity', 0, 1, 0.01, { def: 0.6 }),
      h('h4', {}, 'Karaoke'), color('Highlight', 'highlight')];
  },
};

function projectSettings() {
  const st = S.p.settings;
  const set = (k, v) => opsSafe([{ op: 'settings', [k]: v }]);
  const num = (label, k, min, max) => h('div', { class: 'row' }, h('label', {}, label), h('input', { type: 'number', min, max, value: st[k], onchange: (e) => set(k, Number(e.target.value)) }));
  return [h('h3', {}, 'Pengaturan proyek'),
    h('div', { class: 'row' }, h('label', {}, 'Rasio'), h('select', { onchange: (e) => set('aspect', e.target.value) }, [['original', 'Asli (ikuti video)'], ...Object.keys(ASPECTS).map((k) => [k, k])].map(([k, l]) => h('option', { value: k, selected: st.aspect === k }, l)))),
    num('Lebar', 'w', 16, 7680), num('Tinggi', 'h', 16, 4320),
    h('div', { class: 'row' }, h('label', {}, 'Preset ukuran'), h('select', { onchange: (e) => { const s = Number(e.target.value); if (!s) return; const land = st.w >= st.h; opsSafe([{ op: 'settings', w: land ? Math.round(s * st.w / st.h / 2) * 2 : s, h: land ? s : Math.round(s * st.h / st.w / 2) * 2 }]); } }, [h('option', { value: '' }, '—'), ...[2160, 1440, 1080, 720, 480, 360].map((r) => h('option', { value: r }, RES_LABEL[r]))])),
    h('div', { class: 'row' }, h('label', {}, 'FPS'), h('select', { onchange: (e) => set('fps', Number(e.target.value)) }, FPS_LIST.map((f) => h('option', { value: f, selected: st.fps === f }, f)))),
    h('div', { class: 'row' }, h('label', {}, 'Latar'), h('input', { type: 'color', value: st.bg, onchange: (e) => set('bg', e.target.value) })),
    h('p', { class: 'muted small' }, 'Resolusi akhir (Asli, 4K … 360p) dipilih saat Ekspor. Semua posisi/ukuran relatif terhadap kanvas, jadi hasilnya sama di semua resolusi.'),
    h('h4', {}, 'Pintasan'), h('div', { class: 'muted small' }, 'Spasi putar · S / Ctrl+B potong · Del hapus · Shift+Del hapus & rapatkan · Ctrl+D duplikat · Ctrl+Z/Y undo/redo · ←/→ frame (Shift = 1 dtk) · M marker · +/- zoom · Ctrl+scroll zoom · Shift+klik pilih banyak · Esc batal pilih')];
}

export function renderInspector() {
  const box = $('#inspector'); if (!box || !S.p) return;
  // keep focus while typing
  if (box.contains(document.activeElement) && document.activeElement.tagName === 'TEXTAREA') return;
  const scroll = box.parentElement.scrollTop;
  box.innerHTML = '';
  const sel = selClips();
  ids = sel.map((c) => c.id);
  if (!sel.length) { box.append(...projectSettings().flat(9).filter(Boolean)); return; }
  const kind = sel[0].kind;
  const tabs = TABS[kind] || TABS.video;
  if (!tabs.includes(S.inTab)) S.inTab = tabs[0];
  const c = first();
  const lockedBy = S.locks['t:' + c.trackId];
  box.append(h('h3', {}, `${{ video: 'Video', image: 'Gambar', freeze: 'Frame beku', audio: 'Audio', text: 'Teks', color: 'Warna' }[kind]}${sel.length > 1 ? ` (${sel.length} klip)` : ''}`, h('span', { class: 'muted small' }, ` ${fmtTime(c.start)} – ${fmtTime(c.start + c.dur)}`)));
  if (lockedBy) box.append(h('div', { class: 'card small', style: { borderColor: 'var(--warn)' } }, `🔒 Sedang dikerjakan ${lockedBy.actor} (${lockedBy.reason}). Tunggu sampai selesai.`));
  box.append(h('div', { class: 'itabs' }, tabs.map((t) => h('button', { class: S.inTab === t ? 'on' : '', onclick: () => { S.inTab = t; renderInspector(); } }, t))));
  box.append(...[sections[S.inTab]()].flat(9).filter(Boolean));
  box.parentElement.scrollTop = scroll;
}
