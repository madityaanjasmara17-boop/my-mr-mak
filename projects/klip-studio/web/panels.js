// Left panels: media library, text, effects, filters, transitions, AI, assistant, reference.
import { S, h, $, api, ops, opsSafe, toast, runAI, selClips, watchJob, modal, refresh } from './app.js';
import { FILTERS, EFFECTS, TRANSITIONS, LANGS, fmtTime, ANIMS, TEXT_ANIMS } from '/shared/core.mjs';

export const TABS = [['media', '🎞', 'Media'], ['audio', '♪', 'Audio'], ['text', 'T', 'Teks'], ['effects', '✨', 'Efek'], ['filters', '🎨', 'Filter'], ['trans', '⋈', 'Transisi'], ['ai', '💬', 'Subtitle AI'], ['assist', '🤖', 'Asisten'], ['ref', '🎯', 'Referensi']];

async function upload(files) {
  const paths = [];
  for (const f of files) {
    toast(`Mengunggah ${f.name}…`);
    const r = await fetch(`/api/upload?name=${encodeURIComponent(f.name)}`, { method: 'POST', body: f });
    const j = await r.json(); if (!r.ok) { toast(j.error, true); continue; } paths.push(j.path);
  }
  if (paths.length) await opsSafe([{ op: 'import', paths }], 'impor media');
}
export function initPanels() {
  $('#filePick').onchange = (e) => { upload([...e.target.files]); e.target.value = ''; };
  // drop files anywhere
  addEventListener('dragover', (e) => { if (e.dataTransfer.types.includes('Files')) e.preventDefault(); });
  addEventListener('drop', (e) => { if (e.dataTransfer.files.length) { e.preventDefault(); upload([...e.dataTransfer.files]); } });
}

function mediaTile(m) {
  const th = h('div', { class: 'th', style: m.thumbs && m.type !== 'audio' ? { backgroundImage: `url(/media/${m.id}/thumbs)`, backgroundSize: m.type === 'video' ? `${(m.thumbN || 1) * 100}% 100%` : 'cover', backgroundPosition: '0 0' } : {} }, m.type === 'audio' ? '♪' : m.thumbs ? '' : '…');
  const used = Object.values(S.p.clips).some((c) => c.mediaId === m.id);
  return h('div', { class: 'tile', draggable: true, title: `${m.name}\n${m.w ? m.w + '×' + m.h + ' · ' : ''}${m.dur ? fmtTime(m.dur) : 'gambar'}${m.proxy ? ' · proxy' : ''}`,
    ondragstart: (e) => e.dataTransfer.setData('klip/media', m.id),
    oncontextmenu: (e) => { e.preventDefault(); if (confirm(`Hapus ${m.name} dari proyek (beserta klipnya)?`)) opsSafe([{ op: 'delete', id: m.id }]); } },
  th, m.dur ? h('span', { class: 'badge' }, fmtTime(m.dur, false)) : null, used ? h('span', { class: 'badge', style: { left: '3px', right: 'auto' } }, '✓') : null,
  h('button', { class: 'add', title: 'Tambahkan di posisi playhead (bertumpuk di track atas bila sudah ada klip)', onclick: (e) => { e.stopPropagation(); opsSafe([{ op: 'add_clip', media: m.id, start: +S.playhead.toFixed(3) }]); /* at the playhead; stacks on an overlay track if the main track is busy */ } }, '+'),
  h('div', { class: 'nm' }, m.name));
}

function importBar(accept) {
  const inp = h('input', { type: 'text', placeholder: 'atau tempel path file, mis. D:\\video\\a.mp4', style: { flex: 1 } });
  return [h('div', { class: 'drop', ondragenter: (e) => e.currentTarget.classList.add('over'), ondragleave: (e) => e.currentTarget.classList.remove('over'), ondrop: (e) => e.currentTarget.classList.remove('over') },
    h('button', { class: 'primary', onclick: () => { $('#filePick').accept = accept; $('#filePick').click(); } }, '＋ Impor'), h('div', { class: 'small', style: { marginTop: '6px' } }, 'atau seret file ke sini')),
  h('div', { class: 'row' }, inp, h('button', { onclick: () => { const v = inp.value.trim().replace(/^"|"$/g, ''); if (v) opsSafe([{ op: 'import', paths: v.split(/\s*;\s*|\n/) }]); } }, 'Impor'))];
}

const TEXT_PRESETS = [
  ['Teks biasa', { text: 'Teks', size: 0.065 }],
  ['Judul besar', { text: 'JUDUL', size: 0.12, font: 'Impact', bold: false, strokeW: 0.06, animIn: null, textAnimIn: { type: 'pop', dur: 0.5 } }],
  ['Subjudul', { text: 'Subjudul', size: 0.05, y: 0.32, bg: '#000000', bgOpacity: 0.6, strokeW: 0 }],
  ['Kuning tebal', { text: 'WOW!', size: 0.1, color: '#ffd400', strokeW: 0.12, font: 'Arial Black', textAnimIn: { type: 'zoom-out', dur: 0.4 } }],
  ['Neon', { text: 'Neon', size: 0.09, color: '#00fff0', strokeColor: '#ff00e6', strokeW: 0.05, shadow: 0.06, shadowColor: '#ff00e6' }],
  ['Mesin ketik', { text: 'Ketik huruf demi huruf…', size: 0.05, font: 'Consolas', textAnimIn: { type: 'typewriter', dur: 1.5 } }],
  ['Karaoke', { text: 'Kata menyala satu per satu', size: 0.06, textAnimIn: { type: 'karaoke' }, highlight: '#ffd400' }],
  ['Label putih', { text: 'Label', size: 0.05, color: '#111111', bg: '#ffffff', bgOpacity: 1, strokeW: 0, bold: true }],
];

// Tile with a looping demo clip rendered by the real export engine (loads when visible).
const demoObs = new IntersectionObserver((es) => { for (const e of es) if (e.isIntersecting) { const v = e.target; if (!v.src) { v.src = v.dataset.src; v.play().catch(() => {}); } demoObs.unobserve(v); } }, { rootMargin: '200px' });
function demoTile(kind, type, label, onclick, extra = {}) {
  const v = h('video', { muted: true, loop: true, playsInline: true, autoplay: true, preload: 'none', style: { width: '100%', height: '58px', objectFit: 'cover', display: 'block', background: '#000' } });
  v.dataset.src = `/api/demo?kind=${kind}&type=${encodeURIComponent(type)}`;
  v.muted = true; demoObs.observe(v);
  v.addEventListener('canplay', () => v.play().catch(() => {}), { once: true });
  return h('div', { class: 'tile', title: extra.title || `${label} — contoh asli hasil render. Klik untuk menerapkan.`, onclick, oncontextmenu: extra.oncontextmenu }, v, h('div', { class: 'nm' }, label));
}

function applyToSel(build, label) {
  const sel = selClips().filter((c) => c.kind !== 'audio' && c.kind !== 'text');
  if (!sel.length) return toast('Pilih klip video/gambar dulu (atau Shift+klik untuk banyak).', true);
  opsSafe(sel.map((c) => ({ op: 'set', id: c.id, ...build(c) })), label);
}

const jobsList = (kinds) => {
  const js = Object.values(S.jobs).filter((j) => kinds.includes(j.kind)).sort((a, b) => (b.started || 0) - (a.started || 0)).slice(0, 5);
  return js.map((j) => { const d = h('div'); watchJobInline(j, d); return d; });
};
function watchJobInline(j, el) {
  el.append(h('div', { class: 'job' }, h('div', { class: 't' }, h('span', {}, j.label), h('span', { class: 'muted' }, j.status === 'running' ? Math.round(j.progress * 100) + '%' : { done: '✓', error: '✗', queued: 'antre', cancelled: 'batal' }[j.status])),
    j.status === 'running' ? h('div', { class: 'bar' }, h('div', { style: { width: j.progress * 100 + '%' } })) : null,
    j.msg && j.status === 'running' ? h('div', { class: 'muted small' }, j.msg) : null, j.error ? h('div', { class: 'small', style: { color: 'var(--err)' } }, j.error) : null,
    j.status === 'running' || j.status === 'queued' ? h('button', { onclick: () => api('POST', '/api/job/cancel', { id: j.id }) }, 'Batalkan') : null));
}

const langSel = (v, withAuto, withNone) => h('select', {}, [withAuto ? h('option', { value: 'auto' }, 'Deteksi otomatis') : null, withNone ? h('option', { value: '' }, 'Tanpa terjemahan') : null, ...Object.entries(LANGS).map(([k, [n]]) => h('option', { value: k, selected: v === k }, n))]);

const panels = {
  media() {
    const ms = Object.values(S.p.media).filter((m) => m.type !== 'audio');
    return [h('h3', {}, 'Media'), importBar('video/*,image/*'), h('div', { class: 'grid' }, ms.map(mediaTile)),
      !ms.length ? h('p', { class: 'muted small' }, 'Video, foto, GIF dan PNG transparan (stiker). Seret ke timeline atau klik +.') : null,
      h('h4', {}, 'Lainnya'), h('div', { class: 'row' }, h('button', { onclick: () => opsSafe([{ op: 'add_clip', kind: 'color', color: '#000000', start: S.playhead, dur: 3 }]) }, '■ Klip warna'))];
  },
  audio() {
    const ms = Object.values(S.p.media).filter((m) => m.type === 'audio' || m.audio);
    return [h('h3', {}, 'Audio'), importBar('audio/*'), h('div', { class: 'grid' }, ms.filter((m) => m.type === 'audio').map(mediaTile)),
      h('p', { class: 'muted small' }, 'Musik & efek suara dari file sendiri. Pilih klip audio untuk volume, fade, pengubah suara, kurangi noise, deteksi beat.'),
      h('h4', {}, 'Ambil audio dari video'), ms.filter((m) => m.type === 'video').map((m) => h('div', { class: 'row' }, h('span', { class: 'grow small' }, m.name), h('button', { onclick: () => opsSafe([{ op: 'add_clip', media: m.id, kind: 'audio', start: S.playhead }]) }, '＋ audio saja')))];
  },
  text() {
    return [h('h3', {}, 'Teks'), h('div', { class: 'grid' }, TEXT_PRESETS.map(([n, o]) => h('div', { class: 'tile', draggable: true, ondragstart: (e) => e.dataTransfer.setData('klip/text', JSON.stringify(o)), onclick: () => opsSafe([{ op: 'add_text', ...o, start: S.playhead, dur: 3 }]) },
      h('div', { class: 'th', style: { background: '#222', color: o.color || '#fff', fontFamily: o.font || 'Arial', fontWeight: 700, fontSize: '14px' } }, n.split(' ')[0]), h('div', { class: 'nm' }, n)))),
    h('p', { class: 'muted small' }, 'Klik untuk menambah di playhead atau seret ke track. Edit isi, font, warna dan animasi di panel kanan.'),
    h('h4', {}, 'Animasi teks (klik = terapkan ke teks terpilih)'),
    h('div', { class: 'grid' }, TEXT_ANIMS.map((a) => demoTile('textanim', a, a, () => { const l = selClips().filter((c) => c.kind === 'text'); if (!l.length) return toast('Pilih klip teks dulu', true); opsSafe(l.map((c) => ({ op: 'set', id: c.id, textAnimIn: { type: a, dur: a === 'typewriter' ? 1.2 : 0.5 } }))); }))),
    h('h4', {}, 'Impor subtitle (.srt)'), h('input', { type: 'file', accept: '.srt,.vtt', onchange: async (e) => { const f = e.target.files[0]; if (!f) return; const items = parseSrt(await f.text()); if (items.length) opsSafe([{ op: 'add_subtitles', items, track: 'new', name: f.name }]); } }),
    h('h4', {}, 'Ekspor subtitle'), h('button', { onclick: exportSrt }, '⬇ .srt dari track subtitle')];
  },
  effects() {
    return [h('h3', {}, 'Efek'), h('p', { class: 'muted small' }, 'Setiap kotak memutar contoh hasil aslinya. Pilih klip lalu klik efek; atur intensitas di panel kanan → Efek.'),
      h('div', { class: 'grid' }, Object.entries(EFFECTS).map(([k, l]) => demoTile('effect', k, l, () => applyToSel((c) => ({ effects: [...(c.effects || []).filter((e) => e.type !== k), { type: k, intensity: 0.5 }] }), 'efek ' + k)))),
      h('h4', {}, 'Animasi masuk'), h('div', { class: 'grid' }, ANIMS.map((a) => demoTile('anim', a, a, () => applyToSel(() => ({ animIn: { type: a, dur: 0.5 } }), 'animasi masuk')))),
      h('h4', {}, 'Animasi keluar'), h('div', { class: 'grid' }, ANIMS.map((a) => demoTile('animout', a, a, () => applyToSel(() => ({ animOut: { type: a, dur: 0.5 } }), 'animasi keluar'))))];
  },
  filters() {
    return [h('h3', {}, 'Filter'), h('p', { class: 'muted small' }, 'Diterapkan ke klip terpilih. Tanpa pilihan: klik kanan tile = semua klip.'),
      h('div', { class: 'grid' }, Object.entries(FILTERS).map(([k, f]) => demoTile('filter', k, f.label, () => applyToSel(() => ({ filter: { name: k, intensity: 1 } }), 'filter'),
        { oncontextmenu: (e) => { e.preventDefault(); opsSafe(Object.values(S.p.clips).filter((c) => ['video', 'image', 'freeze'].includes(c.kind)).map((c) => ({ op: 'set', id: c.id, filter: { name: k, intensity: 1 } }))); } }))),
      h('button', { onclick: () => applyToSel(() => ({ filter: null }), 'hapus filter') }, 'Hapus filter')];
  },
  trans() {
    const sel = selClips()[0];
    return [h('h3', {}, 'Transisi'), h('p', { class: 'muted small' }, 'Setiap kotak memutar contoh asli: gambar A berganti ke gambar B. Transisi berlaku di sambungan dua klip yang bersentuhan di track yang sama. Pilih klip kanan dari sambungan lalu klik, atau klik kanan = semua sambungan.'),
      h('div', { class: 'grid' }, TRANSITIONS.map((t) => demoTile('transition', t, t, () => { if (sel) opsSafe([{ op: 'set', id: sel.id, transition: { type: t, dur: 0.5 } }]); else toast('Pilih klip (sisi kanan sambungan), atau klik kanan untuk semua sambungan', true); },
        { oncontextmenu: (e) => { e.preventDefault(); allTrans(t); } }))),
      h('div', { class: 'row' }, h('button', { onclick: () => allTrans('fade') }, 'Fade di semua sambungan'), h('button', { onclick: () => allTrans(null) }, 'Hapus semua')),
      h('p', { class: 'muted small' }, 'Klik kanan tile = terapkan ke semua sambungan track utama.')];
  },
  ai() {
    const lang = langSel('auto', true), tr = langSel('', false, true), model = h('select', {}, [['tiny', 'Tiny (paling cepat)'], ['base', 'Base (seimbang)'], ['small', 'Small (paling akurat, lebih lambat)']].map(([k, l]) => h('option', { value: k, selected: S.config.whisperModel === k }, l)));
    const mode = h('select', {}, h('option', { value: 'replace' }, 'Hanya terjemahan'), h('option', { value: 'both' }, 'Dua bahasa (asli + terjemahan)'));
    const kar = h('input', { type: 'checkbox', checked: true });
    const subTracks = S.p.tracks.filter((t) => t.type === 'text');
    const ttr = h('select', {}, subTracks.map((t) => h('option', { value: t.id }, t.name))), tto = langSel('en'), tfrom = langSel('id');
    return [h('h3', {}, 'Subtitle otomatis'), h('p', { class: 'muted small' }, 'Whisper berjalan lokal di CPU (tanpa internet setelah model terunduh sekali). Membaca audio campuran timeline, jadi hasilnya ikut potongan & kecepatan.'),
      h('div', { class: 'row' }, h('label', {}, 'Bahasa ucapan'), lang), h('div', { class: 'row' }, h('label', {}, 'Terjemahkan ke'), tr), h('div', { class: 'row' }, h('label', {}, 'Tampilan'), mode),
      h('div', { class: 'row' }, h('label', {}, 'Model'), model, ), h('label', { class: 'chk' }, kar, 'Simpan waktu per kata (untuk karaoke)'),
      h('div', { class: 'row' }, h('button', { class: 'primary', onclick: () => { api('POST', '/api/config', { whisperModel: model.value }); runAI('subtitles', { lang: lang.value, translate: tr.value || null, mode: mode.value, model: model.value, karaoke: kar.checked }); } }, '💬 Buat subtitle')),
      subTracks.length ? [h('h4', {}, 'Terjemahkan track yang ada'), h('div', { class: 'row' }, h('label', {}, 'Track'), ttr), h('div', { class: 'row' }, h('label', {}, 'Dari'), tfrom), h('div', { class: 'row' }, h('label', {}, 'Ke'), tto),
        h('div', { class: 'row' }, h('button', { onclick: () => runAI('translate', { track: ttr.value, from: tfrom.value, to: tto.value, mode: 'replace' }) }, 'Terjemahkan'), h('button', { onclick: () => runAI('translate', { track: ttr.value, from: tfrom.value, to: tto.value, mode: 'both' }) }, 'Tambah baris terjemahan'))] : null,
      h('h4', {}, 'Alat otomatis lain'), h('div', { class: 'chips' }, [['silence', '✂ Hapus hening'], ['scenes', '🎬 Potong adegan'], ['beats', '🥁 Beat']].map(([k, l]) => h('span', { class: 'chip', onclick: () => { const c = selClips()[0]; if (!c) return toast('Pilih klip dulu', true); runAI(k, { id: c.id }); } }, l))),
      h('h4', {}, 'Proses'), jobsList(['subtitles', 'translate', 'silence', 'scenes', 'beats']),
      h('p', { class: 'muted small' }, 'Selama AI lokal bekerja, track subtitle yang dibuatnya dikunci (🔒). Claude lewat MCP dan kamu tetap bisa mengedit bagian lain tanpa bentrok.')];
  },
  assist() {
    const inp = h('textarea', { rows: 2, placeholder: 'mis. "buat subtitle bahasa indonesia terjemahkan ke inggris", "hapus bagian hening", "rasio 9:16", "export 1080p 60fps"' });
    const send = async (preset) => {
      const text = (typeof preset === 'string' ? preset : inp.value).trim(); if (!text) return; inp.value = '';
      S.chat.push({ me: true, text }); const pend = { thinking: ['Membaca permintaan…'], pending: true }; S.chat.push(pend); renderPanel(true);
      try { const r = await api('POST', '/api/assistant', { text, selection: [...S.sel], playhead: S.playhead }); Object.assign(pend, { text: r.reply, thinking: r.thinking, jobs: r.jobs, suggest: r.suggest, pending: false, fresh: true }); }
      catch (e) { Object.assign(pend, { text: 'Gagal: ' + e.message, pending: false }); }
      renderPanel(true); pend.fresh = false;
      setTimeout(() => $('#panel .chat')?.lastElementChild?.scrollIntoView({ block: 'end' }), 50);
    };
    inp.onkeydown = (e) => { if (e.key === 'Enter' && !e.shiftKey) { e.preventDefault(); send(); } };
    const msg = (m) => {
      if (m.me) return h('div', { class: 'm me' }, m.text);
      const box = h('div', { class: 'm ai' });
      if (m.thinking?.length) box.append(h('details', { class: 'think', open: m.pending || m.fresh || undefined },
        h('summary', {}, m.pending ? '🧠 Berpikir…' : `🧠 Proses berpikir (${m.thinking.length} langkah)`),
        h('ol', {}, m.thinking.map((t, i) => h('li', { style: m.fresh ? { animationDelay: i * 0.12 + 's' } : {} }, t)))));
      if (m.text) box.append(h('div', { class: 'ans', style: m.fresh ? { animationDelay: (m.thinking?.length || 0) * 0.12 + 's' } : {} }, m.text));
      for (const id of m.jobs || []) { const j = S.jobs[id]; if (j) watchJobInline(j, box); }
      if (m.suggest?.length) box.append(h('div', { class: 'chips', style: { marginTop: '6px' } }, m.suggest.map((x) => h('span', { class: 'chip', title: x.text, onclick: () => send(x.text) }, x.label))));
      return box;
    };
    const intro = { text: 'Halo! Tulis permintaan dengan bahasa biasa, satu atau beberapa langkah sekaligus (pakai "lalu"). Aku tunjukkan cara aku memahaminya, dan kalau ragu aku tanya balik.\nContoh:\n• ' + S.help.slice(0, 10).join('\n• ') };
    return [h('h3', {}, 'Asisten edit (lokal)'), h('p', { class: 'muted small' }, 'Memahami kalimat bebas dengan model makna multibahasa kecil di CPU (± 50 ms), menampilkan proses berpikirnya, lalu menjalankan edit lewat antrean yang sama. Untuk permintaan yang sangat bebas/kreatif, minta Claude lewat MCP.'),
      h('div', { class: 'chat' }, (S.chat.length ? S.chat : [intro]).slice(-30).map(msg)),
      inp, h('div', { class: 'row' }, h('button', { class: 'ghost small', onclick: () => { S.chat = []; renderPanel(true); } }, 'Bersihkan'), h('div', { class: 'grow' }), h('button', { class: 'primary', onclick: send }, 'Kirim'))];
  },
  ref() {
    const path = h('input', { type: 'text', placeholder: 'path video referensi, mis. D:\\ref\\contoh.mp4', style: { flex: 1 } });
    const file = h('input', { type: 'file', accept: 'video/*', onchange: async (e) => { const f = e.target.files[0]; if (!f) return; toast('Mengunggah referensi…'); const r = await fetch(`/api/upload?name=${encodeURIComponent('ref_' + f.name)}`, { method: 'POST', body: f }); path.value = (await r.json()).path; } });
    const tx = h('input', { type: 'checkbox' });
    const box = h('div');
    api('GET', '/api/refs').then((refs) => {
      S.refs = refs;
      for (const r of refs.slice().reverse()) box.append(refCard(r));
    });
    return [h('h3', {}, 'Tiru video referensi'), h('p', { class: 'muted small' }, 'Analisis lokal (FFmpeg): potongan adegan, durasi tiap shot, rasio, fps, warna/kecerahan, fade, tempo/beat musik. Lalu terapkan ke video milikmu dan ukur kemiripannya.'),
      file, h('div', { class: 'row' }, path), h('label', { class: 'chk' }, tx, 'Transkrip ucapan referensi juga'),
      h('div', { class: 'row' }, h('button', { class: 'primary', onclick: () => { if (path.value) runAI('analyze_ref', { path: path.value.replace(/^"|"$/g, ''), transcribe: tx.checked }).then(() => setTimeout(renderPanel, 300)); } }, '🔍 Analisis')),
      jobsList(['analyze_ref', 'apply_ref', 'compare_ref']), box,
      h('p', { class: 'muted small' }, 'Catatan jujur: skor "gaya" mengukur potongan, durasi dan warna. Skor piksel (SSIM) hanya bisa ~99% bila footage-nya sama dengan referensi. Teks/stiker di referensi ditambahkan Claude via MCP setelah melihat contact sheet.')];
  },
};

function refCard(r) {
  const card = h('div', { class: 'card' }, h('b', {}, r.file.split(/[\\/]/).pop()), h('div', { class: 'muted small' }, `${fmtTime(r.dur)} · ${r.shots} shot · id ${r.id}`));
  const audio = h('input', { type: 'checkbox' });
  card.append(h('label', { class: 'chk' }, audio, 'Pakai audio/musik referensi'),
    h('div', { class: 'row' }, h('button', { onclick: () => runAI('apply_ref', { ref: r.id, useRefAudio: audio.checked }) }, '✨ Terapkan ke videoku'), h('button', { onclick: () => runAI('compare_ref', { ref: r.id }) }, '📊 Ukur kemiripan')),
    h('button', { class: 'ghost small', onclick: async () => { const a = await api('GET', '/api/ref?id=' + r.id); modal(() => [h('h2', {}, 'Analisis referensi'), a.sheet ? h('img', { class: 'sheet', src: '/api/file?path=' + encodeURIComponent(a.sheet) }) : null, h('div', { class: 'list mono small' }, (a.shots || []).map((s) => h('div', {}, `#${s.i} ${fmtTime(s.s)}–${fmtTime(s.e)} (${s.d.toFixed(2)}s) Y${s.y} sat${s.sat}`))), h('p', { class: 'small' }, `${a.w}×${a.h} @${a.fps} · BPM ${a.bpm ?? '-'} · fade hitam ${a.black?.length || 0}`)]); } }, 'Lihat detail'));
  const cmp = Object.values(S.jobs).filter((j) => j.kind === 'compare_ref' && j.status === 'done').pop();
  if (cmp?.result) {
    const x = cmp.result;
    card.append(h('div', {}, h('span', { class: 'score' }, x.score_style + '%'), h('span', { class: 'muted small' }, ' kemiripan gaya'), h('div', { class: 'small' }, `potongan ${x.cuts}% · warna ${x.color}% · durasi ${x.duration}% · piksel(SSIM) ${x.score_pixels_ssim ?? '-'}%`),
      x.missingCuts?.length ? h('div', { class: 'small muted' }, `potongan kurang di: ${x.missingCuts.map((t) => t.toFixed(2)).join(', ')}`) : null,
      x.sheet ? h('img', { class: 'sheet', src: '/api/file?path=' + encodeURIComponent(x.sheet) + '&v=' + cmp.ended }) : null));
  }
  return card;
}

function allTrans(type) {
  const main = S.p.tracks.find((t) => t.main) || S.p.tracks[0];
  const l = Object.values(S.p.clips).filter((c) => c.trackId === main.id).sort((a, b) => a.start - b.start);
  const o = l.slice(1).filter((c, i) => Math.abs(l[i].start + l[i].dur - c.start) < 0.01).map((c) => ({ op: 'set', id: c.id, transition: type ? { type, dur: 0.5 } : null }));
  if (o.length) opsSafe(o); else toast('Tidak ada sambungan klip di track utama', true);
}

function cssOf(f) {
  const a = f.adjust || {}; const p = [];
  if (a.brightness) p.push(`brightness(${1 + a.brightness})`); if (a.contrast) p.push(`contrast(${1 + a.contrast})`); if (a.saturation) p.push(`saturate(${1 + a.saturation})`);
  if (a.hue) p.push(`hue-rotate(${a.hue}deg)`); if (f.sepia) p.push('sepia(1)'); if (f.invert) p.push('invert(1)'); if (a.temperature) p.push(`sepia(${Math.max(0, a.temperature) * 0.4}) hue-rotate(${a.temperature < 0 ? 180 * -a.temperature * 0.2 : 0}deg)`);
  return p.join(' ') || 'none';
}

function parseSrt(s) {
  const out = []; const t = (x) => { const m = /(\d+):(\d+):(\d+)[,.](\d+)/.exec(x); return m ? +m[1] * 3600 + +m[2] * 60 + +m[3] + +m[4] / 1000 : 0; };
  for (const b of s.replace(/\r/g, '').split(/\n\n+/)) { const l = b.split('\n'); const i = l.findIndex((x) => x.includes('-->')); if (i < 0) continue; const [a, c] = l[i].split('-->'); out.push({ s: t(a), e: t(c), t: l.slice(i + 1).join('\n').replace(/<[^>]+>/g, '') }); }
  return out;
}
function exportSrt() {
  const tr = S.p.tracks.find((t) => t.subtitle) || S.p.tracks.find((t) => t.type === 'text'); if (!tr) return toast('Tidak ada track teks', true);
  const f = (x) => { const ms = Math.round(x * 1000); return `${String(Math.floor(ms / 3600000)).padStart(2, '0')}:${String(Math.floor(ms / 60000) % 60).padStart(2, '0')}:${String(Math.floor(ms / 1000) % 60).padStart(2, '0')},${String(ms % 1000).padStart(3, '0')}`; };
  const cl = Object.values(S.p.clips).filter((c) => c.trackId === tr.id).sort((a, b) => a.start - b.start);
  const txt = cl.map((c, i) => `${i + 1}\n${f(c.start)} --> ${f(c.start + c.dur)}\n${c.text}\n`).join('\n');
  const a = h('a', { href: URL.createObjectURL(new Blob([txt], { type: 'text/plain' })), download: (S.p.settings.name || 'subtitle') + '.srt' }); a.click();
}

export function renderPanel(force) {
  const box = $('#panel'); if (!S.p) return;
  if (!force && box.contains(document.activeElement) && ['INPUT', 'TEXTAREA', 'SELECT'].includes(document.activeElement.tagName)) return;
  const sc = box.scrollTop; box.innerHTML = '';
  box.append(...[panels[S.tab]()].flat(9).filter(Boolean));
  box.scrollTop = sc;
  if (S.tab === 'assist') { const c = box.querySelector('textarea'); c?.focus(); }
}
