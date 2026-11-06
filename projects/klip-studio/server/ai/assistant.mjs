// Local editing assistant: understands short Indonesian/English commands and runs them
// instantly with no language model (zero wait, zero RAM). Anything it cannot understand
// is for Claude through the MCP tools.
import { getProject, applyBatch } from '../store.mjs';
import { subtitlesJob, translateTrackJob, silenceCutJob, sceneSplitJob, beatJob, analyzeRefJob, applyRefJob, compareRefJob, listRefs } from './index.mjs';
import { exportJob } from '../exporter.mjs';
import { FILTERS, LANGS, ASPECTS, TRANSITIONS } from '../../shared/core.mjs';

const LANG_WORDS = {
  id: /indo(nesia)?/, en: /ingg?ris|english|inggris/, ja: /jepang|japan/, ko: /korea/, zh: /mandarin|china|cina|chinese/, ar: /arab/,
  ms: /melayu|malay/, jv: /jawa/, su: /sunda/, es: /spanyol|spanish/, fr: /perancis|prancis|french/, de: /jerman|german/,
  ru: /rusia|russian/, th: /thai/, vi: /vietnam/, hi: /hindi|india/, pt: /portugis|portuguese/, it: /itali/, tr: /turki|turkish/,
};
function findLang(s, after) {
  const seg = after ? s.split(after).slice(1).join(after) : s;
  for (const [k, re] of Object.entries(LANG_WORDS)) if (re.test(seg)) return k;
  const m = /\b([a-z]{2})\b/.exec(seg); if (m && LANGS[m[1]] && after) return m[1];
  return null;
}
const time = (s) => { const m = /(\d+):(\d+(?:\.\d+)?)/.exec(s); if (m) return +m[1] * 60 + +m[2]; const n = /(\d+(?:[.,]\d+)?)\s*(s|dtk|detik)?\b/.exec(s); return n ? Number(n[1].replace(',', '.')) : null; };

export const HELP = [
  'subtitle otomatis [bahasa X] [terjemahkan ke Y | dua bahasa]',
  'terjemahkan subtitle ke inggris',
  'hapus bagian hening / potong per adegan / deteksi beat (pilih klip dulu)',
  'potong di 5.2 / hapus klip / duplikat / bekukan frame',
  'kecepatan 2x / volume 50% / filter vintage / transisi fade',
  'rasio 9:16 / fps 60 / background #222222',
  'tiru referensi D:\\video\\ref.mp4 / bandingkan referensi',
  'export 1080p 60fps [webm|gif|mp3]',
  'undo / redo',
];

export async function runCommand(text, { selection = [], playhead = 0, actor = 'user' } = {}) {
  const s = text.toLowerCase().trim();
  const p = getProject();
  const sel = selection.filter((id) => p.clips[id]);
  const pick = () => sel[0] || Object.values(p.clips).find((c) => c.kind === 'video' && playhead >= c.start && playhead < c.start + c.dur)?.id || Object.values(p.clips).find((c) => c.kind === 'video')?.id;
  const job = (j, msg) => ({ reply: msg, job: j.id });
  const edit = async (ops, msg) => { const r = await applyBatch(ops, actor); return { reply: msg + (r.notes.length ? ` (${r.notes.join('; ')})` : '') }; };

  if (/^(undo|batal)/.test(s)) return edit([{ op: 'undo' }], 'Dibatalkan.');
  if (/^(redo|ulang)/.test(s)) return edit([{ op: 'redo' }], 'Diulang.');
  if (/terjemah|translate/.test(s) && /subtitle|teks|caption/.test(s) && !/otomatis|auto|buat/.test(s)) {
    const tr = p.tracks.find((t) => t.subtitle) || p.tracks.find((t) => t.type === 'text');
    if (!tr) return { reply: 'Belum ada track subtitle.' };
    const to = findLang(s, /\bke\b|\bto\b|\binto\b/) || 'en';
    return job(translateTrackJob({ track: tr.id, to, from: findLang(s, /dari|from/) || 'id', mode: /dua bahasa|both|bilingual/.test(s) ? 'both' : 'replace', actor }), `Menerjemahkan subtitle ke ${LANGS[to][0]}…`);
  }
  if (/subtitle|caption|teks otomatis|transkrip/.test(s)) {
    const lang = findLang(s, /bahasa|language|dari|from/) || 'auto';
    const tr = /terjemah|translate|\bke\b/.test(s) ? findLang(s, /\bke\b|\bto\b|terjemahkan|translate/) : null;
    return job(subtitlesJob({ lang, translate: tr, mode: /dua bahasa|both|bilingual/.test(s) ? 'both' : 'replace', actor }), `Membuat subtitle (${lang === 'auto' ? 'deteksi bahasa' : LANGS[lang][0]}${tr ? ' → ' + LANGS[tr][0] : ''})…`);
  }
  if (/hening|silence|diam/.test(s)) { const id = pick(); if (!id) return { reply: 'Tidak ada klip video.' }; return job(silenceCutJob({ id, actor }), 'Menghapus bagian hening…'); }
  if (/adegan|scene/.test(s)) { const id = pick(); if (!id) return { reply: 'Tidak ada klip video.' }; return job(sceneSplitJob({ id, actor }), 'Memotong per adegan…'); }
  if (/beat|ketukan/.test(s)) { const id = sel[0] || Object.values(p.clips).find((c) => c.kind === 'audio')?.id || pick(); if (!id) return { reply: 'Pilih klip musik.' }; return job(beatJob({ id, actor }), 'Mendeteksi beat…'); }
  if (/referensi|reference|tiru|samakan|mirip/.test(s)) {
    const pm = /([a-z]:\\[^"']+\.\w{2,4}|\/[^"']+\.\w{2,4})/i.exec(text);
    if (/banding|compare|skor|score/.test(s)) { const r = listRefs().pop(); if (!r) return { reply: 'Belum ada referensi yang dianalisis.' }; return job(compareRefJob({ ref: r.id, actor }), 'Membandingkan dengan referensi…'); }
    if (pm) {
      const a = analyzeRefJob({ path: pm[1], actor });
      a.done.then((r) => { if (r.status === 'done') applyRefJob({ ref: r.result.id, useRefAudio: /audio|musik|lagu/.test(s), actor }); });
      return job(a, 'Menganalisis referensi lalu menerapkan gayanya (potongan, durasi, rasio, warna)…');
    }
    const r = listRefs().pop(); if (r) return job(applyRefJob({ ref: r.id, actor }), 'Menerapkan gaya referensi terakhir…');
    return { reply: 'Sebutkan path video referensi, contoh: tiru referensi D:\\video\\ref.mp4 (atau unggah di panel Referensi).' };
  }
  if (/export|ekspor|render/.test(s)) {
    const res = /(4k|2160)/.test(s) ? 2160 : /(2k|1440)/.test(s) ? 1440 : /1080/.test(s) ? 1080 : /720/.test(s) ? 720 : /480/.test(s) ? 480 : /360/.test(s) ? 360 : 'original';
    const fps = Number((/(\d{2})\s*fps/.exec(s) || [])[1]) || undefined;
    const format = /webm/.test(s) ? 'webm' : /gif/.test(s) ? 'gif' : /mp3/.test(s) ? 'mp3' : /hevc|h265/.test(s) ? 'hevc' : /prores|mov/.test(s) ? 'mov' : 'mp4';
    return job(exportJob({ res, fps, format, actor }), `Export ${res} ${format}…`);
  }
  const ar = /(\d+(?:\.\d+)?:\d+)/.exec(s);
  if (/rasio|aspect|ratio/.test(s) && ar && ASPECTS[ar[1]]) return edit([{ op: 'settings', aspect: ar[1] }], `Rasio diubah ke ${ar[1]}.`);
  if (/fps/.test(s) && !/export/.test(s)) { const f = Number((/(\d{2})/.exec(s) || [])[1]); if (f) return edit([{ op: 'settings', fps: f }], `FPS proyek ${f}.`); }
  if (/background|latar/.test(s)) { const c = /#([0-9a-f]{6})/.exec(s); if (c) return edit([{ op: 'settings', bg: '#' + c[1] }], 'Latar diubah.'); }
  if (/potong|split|belah/.test(s)) { const t = time(s) ?? playhead; return edit([{ op: 'split', at: t, ...(sel.length ? { ids: sel } : {}) }], `Dipotong di ${t.toFixed(2)} dtk.`); }
  if (/hapus|delete/.test(s) && sel.length) return edit([{ op: 'delete', ids: sel, ripple: /rapat|ripple/.test(s) }], 'Dihapus.');
  if (/duplikat|duplicate|salin/.test(s) && sel[0]) return edit([{ op: 'duplicate', id: sel[0] }], 'Diduplikat.');
  if (/beku|freeze/.test(s) && pick()) return edit([{ op: 'freeze', id: pick(), at: playhead }], 'Frame dibekukan 2 dtk.');
  if (/kecepatan|speed|percepat|perlambat|\d+(\.\d+)?x\b/.test(s)) {
    const v = Number((/(\d+(?:[.,]\d+)?)\s*x/.exec(s) || [])[1]?.replace(',', '.')) || (/perlambat|slow/.test(s) ? 0.5 : 2);
    const ids = sel.length ? sel : [pick()].filter(Boolean); return edit([{ op: 'set', ids, speed: v }], `Kecepatan ${v}x.`);
  }
  if (/volume|suara/.test(s)) {
    const v = /bisu|mute/.test(s) ? 0 : Number((/(\d+)\s*%/.exec(s) || [])[1]) / 100;
    const ids = sel.length ? sel : [pick()].filter(Boolean); if (Number.isFinite(v)) return edit([{ op: 'set', ids, volume: v }], `Volume ${Math.round(v * 100)}%.`);
  }
  if (/filter/.test(s)) {
    const name = Object.keys(FILTERS).find((k) => s.includes(k) || s.includes(FILTERS[k].label.toLowerCase()));
    const ids = sel.length ? sel : Object.values(p.clips).filter((c) => c.kind === 'video' || c.kind === 'image').map((c) => c.id);
    if (name) return edit([{ op: 'set', ids, filter: { name, intensity: 1 } }], `Filter ${FILTERS[name].label} diterapkan ke ${ids.length} klip.`);
  }
  if (/transisi|transition/.test(s)) {
    const type = TRANSITIONS.find((t) => s.includes(t)) || 'fade';
    const main = p.tracks.find((t) => t.main) || p.tracks[0];
    const list = Object.values(p.clips).filter((c) => c.trackId === main.id).sort((a, b) => a.start - b.start).slice(1);
    return edit(list.map((c) => ({ op: 'set', id: c.id, transition: { type, dur: 0.5 } })), `Transisi ${type} di ${list.length} sambungan.`);
  }
  return { reply: 'Belum paham perintah itu. Contoh:\n• ' + HELP.join('\n• ') + '\nUntuk permintaan bebas/kompleks, minta Claude lewat MCP.' };
}
