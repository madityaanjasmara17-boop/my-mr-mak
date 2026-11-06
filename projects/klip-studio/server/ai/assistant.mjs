// Local editing assistant with a visible reasoning trace.
// 1. split the request into steps ("…, lalu …"),
// 2. understand each step: keyword rules + a small multilingual sentence-embedding model
//    (multilingual-e5-small, ~15 ms per sentence on CPU) that compares the meaning with example phrases,
// 3. pull out the details (text, time, colour, language, amount…),
// 4. run it through the normal edit queue, or ask back with suggestions when unsure.
// No generative LLM: answers in well under a second and never invents edits.
import { getProject, applyBatch } from '../store.mjs';
import { subtitlesJob, translateTrackJob, silenceCutJob, sceneSplitJob, beatJob, analyzeRefJob, applyRefJob, compareRefJob, listRefs, removeBgJob, callWorker } from './index.mjs';
import { exportJob } from '../exporter.mjs';
import { FILTERS, EFFECTS, LANGS, ASPECTS, ANIMS, projectDuration, round3 } from '../../shared/core.mjs';

// ---------- detail extractors ----------
const LANG_WORDS = {
  id: /indo(nesia)?\b/, en: /ingg?ris|english/, ja: /jepang|japan/, ko: /korea/, zh: /mandarin|china|cina|chinese/, ar: /arab/,
  ms: /melayu|malay/, jv: /jawa\b/, su: /sunda/, es: /spanyol|spanish/, fr: /perancis|prancis|french/, de: /jerman|german/,
  ru: /rusia|russian/, th: /thai/, vi: /vietnam/, hi: /hindi|india/, pt: /portugis|portuguese/, it: /itali/, tr: /turki|turkish/,
};
function findLang(s, after) {
  const seg = after ? (s.split(after).slice(1).join(' ') || '') : s;
  for (const [k, re] of Object.entries(LANG_WORDS)) if (re.test(seg)) return k;
  return null;
}
const COLORS = { merah: '#ff3b30', red: '#ff3b30', kuning: '#ffd400', yellow: '#ffd400', putih: '#ffffff', white: '#ffffff', hitam: '#000000', black: '#000000', biru: '#2f80ff', blue: '#2f80ff', hijau: '#2ecc71', green: '#2ecc71', oranye: '#ff8c00', orange: '#ff8c00', jingga: '#ff8c00', ungu: '#9b59ff', purple: '#9b59ff', pink: '#ff5fa2', 'merah muda': '#ff5fa2', abu: '#9aa0a6', gray: '#9aa0a6', emas: '#d4af37', gold: '#d4af37', cyan: '#00e5ff', tosca: '#00c2b8' };
function findColor(s) { const hx = /#([0-9a-f]{6})\b/i.exec(s); if (hx) return '#' + hx[1]; for (const [k, v] of Object.entries(COLORS)) if (new RegExp(`\\b${k}\\b`).test(s)) return v; return null; }
const num = (s) => { const m = /(-?\d+(?:[.,]\d+)?)/.exec(s); return m ? Number(m[1].replace(',', '.')) : null; };
function timeAt(s, ctx) {
  if (/\b(di|pada|dari)\s+awal\b|\bat the start\b/.test(s)) return 0;
  if (/\b(di|pada)\s+akhir\b|\bat the end\b/.test(s)) return projectDuration(getProject());
  const mm = /(\d+):(\d+(?:\.\d+)?)/.exec(s); if (mm) return +mm[1] * 60 + +mm[2];
  const m = /(?:di|pada|at|detik ke|ke)\s*(?:detik|dtk|second)?\s*(\d+(?:[.,]\d+)?)\s*(?:s|dtk|detik|second)?\b/.exec(s);
  if (m && !/selama|durasi|for\s/.test(s.slice(Math.max(0, m.index - 8), m.index))) return Number(m[1].replace(',', '.'));
  return ctx.playhead;
}
const durOf = (s) => { const m = /(?:selama|durasi|for)\s*(\d+(?:[.,]\d+)?)\s*(?:s|dtk|detik|seconds?)?/.exec(s); return m ? Number(m[1].replace(',', '.')) : null; };
function quoted(raw) { const m = /["“”'‘’]([^"“”'‘’]+)["“”'‘’]/.exec(raw); return m ? m[1] : null; }
function textContent(raw) {
  const q = quoted(raw); if (q) return q;
  const m = /(?:teks|tulisan|text|judul|caption|kalimat|kata(?:-kata)?|tulis(?:kan)?|title)\s+(?:yang\s+)?(?:bertuliskan|berisi|berbunyi|isinya|dengan isi|says?|saying|:)?\s*(.+)$/i.exec(raw);
  if (!m) return null;
  let t = m[1].replace(/\s+(?:di|pada|selama|warna|berwarna|ukuran|dengan|pakai|yang|at|for|in|color)\b.*$/i, '').replace(/[.!?]+$/, '').trim();
  t = t.replace(/^(?:nya|ini)\s+/i, '').replace(/^(?:kata(?:-kata)?|kalimat|teks|tulisan|text|judul)\s+/i, '');
  return t || null;
}
function position(s) {
  const o = {};
  if (/\b(atas|top)\b/.test(s)) o.y = -0.35; else if (/\b(bawah|bottom)\b/.test(s)) o.y = 0.35; else if (/\b(tengah|center|centre)\b/.test(s)) o.y = 0;
  if (/\b(kiri|left)\b/.test(s)) o.x = -0.3; else if (/\b(kanan|right)\b/.test(s)) o.x = 0.3;
  return o;
}

// numbers written as words ("satu menit", "setengah menit", "dua puluh detik", glued "satumenit")
const NUMW = { nol: 0, satu: 1, se: 1, dua: 2, tiga: 3, empat: 4, lima: 5, enam: 6, tujuh: 7, delapan: 8, sembilan: 9, sepuluh: 10, sebelas: 11, seratus: 100, setengah: 0.5, seperempat: 0.25, one: 1, two: 2, three: 3, four: 4, five: 5, six: 6, seven: 7, eight: 8, nine: 9, ten: 10, half: 0.5 };
function wordsToNum(w) {
  w = w.trim();
  if (/^\d/.test(w)) return Number(w.replace(',', '.'));
  let m = /^(\w+?)\s*puluh(?:\s*(\w+))?$/.exec(w); if (m && NUMW[m[1]] != null) return NUMW[m[1]] * 10 + (NUMW[m[2]] || 0);
  m = /^(\w+?)\s*belas$/.exec(w); if (m && NUMW[m[1]] != null) return 10 + NUMW[m[1]];
  return NUMW[w] ?? null;
}
const NUMRE = '(\\d+(?:[.,]\\d+)?|(?:[a-z]+\\s*puluh(?:\\s*[a-z]+)?)|(?:[a-z]+\\s*belas)|setengah|seperempat|sepuluh|sebelas|satu|dua|tiga|empat|lima|enam|tujuh|delapan|sembilan|half|one|two|three|four|five|six|seven|eight|nine|ten|se)';
/** "1 menit", "satu menit", "satumenit", "30 detik", "1:30", "1 menit 20 detik", "90s" → seconds */
function parseSeconds(s) {
  const mm = /\b(\d+):(\d{2})\b/.exec(s); if (mm) return +mm[1] * 60 + +mm[2];
  let total = 0, found = false;
  for (const [unit, k] of [['jam|hour', 3600], ['menit|min(?:ute)?s?|mnt', 60], ['detik|dtk|second|sec|s\\b', 1]]) {
    const m = new RegExp(NUMRE + '\\s*(?:' + unit + ')').exec(s);
    if (m) { const n = wordsToNum(m[1]); if (n != null) { total += n * k; found = true; } }
  }
  return found ? round3(total) : null;
}

// ---------- targets ----------
// Words in the request narrow the target: "foto" → image, "video", "teks", "audio/musik", "utama" → main track.
function nounKinds(s) {
  if (/\b(foto|gambar|image|picture|stiker|png|jpg)\b/.test(s)) return ['image', 'freeze'];
  if (/\b(teks|tulisan|text|subtitle|caption|judul)\b/.test(s)) return ['text'];
  if (/\b(musik|lagu|music|audio)\b/.test(s)) return ['audio'];
  if (/\b(video|klip video|footage)\b/.test(s)) return ['video'];
  return null;
}
const KIND_LABEL = { video: 'video', image: 'foto', freeze: 'frame beku', audio: 'audio', text: 'teks', color: 'warna' };
export function describeClip(c) {
  const p = getProject(); const m = p.media[c.mediaId]; const t = p.tracks.find((x) => x.id === c.trackId);
  const name = c.kind === 'text' ? `“${String(c.text || '').slice(0, 30)}”` : m ? `“${m.name}”` : 'klip warna';
  return `${name} (${KIND_LABEL[c.kind] || c.kind}, track ${t?.name || '?'}, ${round3(c.start)}–${round3(c.start + c.dur)} dtk)`;
}
function targets(ctx, kinds, { all = false } = {}) {
  const p = getProject(); const s = ctx.s || '';
  const nk = nounKinds(s);
  if (nk) { const both = kinds ? kinds.filter((k) => nk.includes(k)) : nk; if (both.length) kinds = both; }
  const mainOnly = /\butama\b|\bmain\b/.test(s);
  const ok = (c) => (!kinds || kinds.includes(c.kind)) && (!mainOnly || p.tracks.find((t) => t.id === c.trackId)?.main);
  const said = nk ? ` (kata “${/foto|gambar|image|picture|stiker|png|jpg|teks|tulisan|text|subtitle|caption|judul|musik|lagu|music|audio|video|footage/.exec(s)[0]}”${mainOnly ? ' + “utama”' : ''})` : mainOnly ? ' (kata “utama”)' : '';
  const fmt = (l, how) => ({ clips: l, how: l.length ? `${how}${said}: ${l.slice(0, 2).map(describeClip).join('; ')}${l.length > 2 ? ` +${l.length - 2} lagi` : ''}` : `${how}${said}: tidak ada` });
  const sel = ctx.selection.map((id) => p.clips[id]).filter((c) => c && ok(c));
  if (sel.length) return fmt(sel, 'klip yang kamu klik');
  if (all) return fmt(Object.values(p.clips).filter(ok), 'semua klip yang cocok');
  const at = Object.values(p.clips).filter((c) => ok(c) && ctx.playhead >= c.start && ctx.playhead < c.start + c.dur)
    .sort((a, b) => p.tracks.findIndex((t) => t.id === b.trackId) - p.tracks.findIndex((t) => t.id === a.trackId));
  if (at.length) return fmt([at[0]], `klip di bawah playhead ${round3(ctx.playhead)} dtk`);
  const any = Object.values(p.clips).filter(ok);
  if (any.length === 1) return fmt(any, 'satu-satunya klip yang cocok');
  if (any.length && (nk || mainOnly)) return fmt([any[0]], 'klip pertama yang cocok');
  return { clips: [], how: `tidak ada klip yang cocok${said}` };
}
const VIS = ['video', 'image', 'freeze', 'color'];
const mainTrack = () => { const p = getProject(); return p.tracks.find((t) => t.main) || p.tracks.find((t) => t.type === 'video'); };

const FILTER_SYN = { bw: /hitam.?putih|grayscale|monokrom|black.?and.?white|b&w/, warm: /hangat|warm/, cool: /dingin|cool|sejuk/, vintage: /vintage|retro|jadul/, cinematic: /sinematik|cinematic|film look/, sepia: /sepia|coklat tua/, vivid: /vivid|cerah warna|jenuh|saturasi tinggi/, moody: /moody|gelap|suram/, bright: /\bcerah\b|terang|bright/, film: /\bfilm\b|analog/, cyber: /cyber|neon/, golden: /golden|senja|sunset/, noir: /noir/, pastel: /pastel|lembut/, fade: /pudar|faded/, invert: /negatif|invert/ };
const EFFECT_SYN = { blur: /blur|buram|kabur/, glitch: /glitch|rusak/, shake: /goyang|shake|getar/, pixelate: /pixel|piksel|sensor/, mirror: /cermin|mirror/, rgbsplit: /rgb/, grain: /grain|bintik/, vignette: /vignette|vinyet/, flash: /flash|kilat|kedip/, pulse: /denyut|pulse/, bw: /hitam.?putih/, invert: /negatif|invert/, edge: /sketsa|sketch|garis tepi/, posterize: /poster/ };
const TRANS_SYN = [[/hitam|black/, 'fadeblack'], [/putih|white|flash/, 'fadewhite'], [/geser.*kiri|slide.*left/, 'slideleft'], [/geser.*kanan|slide.*right/, 'slideright'], [/geser.*atas|slide.*up/, 'slideup'], [/geser.*bawah|slide.*down/, 'slidedown'], [/geser|slide/, 'slideleft'], [/sapu.*kanan|wipe.*right/, 'wiperight'], [/sapu|wipe/, 'wipeleft'], [/zoom|perbesar/, 'zoomin'], [/lingkaran|circle|bulat/, 'circleopen'], [/pixel|piksel/, 'pixelize'], [/blur/, 'hblur'], [/radial|jam/, 'radial'], [/dissolve|larut/, 'dissolve'], [/fade|pudar|memudar|halus/, 'fade']];
const ANIM_SYN = [[/zoom.?in|membesar|perbesar/, 'zoom-in'], [/zoom.?out|mengecil/, 'zoom-out'], [/geser.*kiri|slide.*left|dari kanan/, 'slide-left'], [/geser.*kanan|slide.*right|dari kiri/, 'slide-right'], [/dari bawah|slide.*up|naik/, 'slide-up'], [/dari atas|slide.*down|turun/, 'slide-down'], [/putar|spin|berputar/, 'spin'], [/mantul|bounce|lompat/, 'bounce'], [/pop|muncul|loncat/, 'pop'], [/fade|pudar|memudar/, 'fade']];
const ASPECT_SYN = [[/tiktok|reels|shorts|story|portrait|potret|vertikal|9\s*:\s*16/, '9:16'], [/youtube|landscape|lanskap|horizontal|16\s*:\s*9/, '16:9'], [/kotak|square|1\s*:\s*1/, '1:1'], [/4\s*:\s*5|feed instagram|instagram feed/, '4:5'], [/4\s*:\s*3/, '4:3'], [/3\s*:\s*4/, '3:4'], [/21\s*:\s*9|ultrawide/, '21:9'], [/2\.35|sinema|cinemascope/, '2.35:1']];

// ---------- intent catalogue ----------
// ex: example phrases for meaning match; kw: strong keyword rule; neg: words that rule it out.
const INTENTS = [
  { id: 'remove_bg', label: 'Hapus latar (AI)', ex: ['hapus background foto', 'hapus latar belakang', 'hilangkan background', 'buang latar gambar', 'remove background', 'potong objek dari latar', 'jadikan transparan', 'hapus bg video ini', 'cutout orangnya'],
    kw: /(hapus|hilang|buang|remove|delete|bersih|cut.?out|potong).{0,25}(background|latar|bg\b)|background removal|transparan(kan)?\b/, sample: 'hapus latar foto ini',
    async run(s, ctx, T) {
      const { clips, how } = targets(ctx, ['image', 'video', 'freeze']); T(`Target: ${how}.`);
      if (!clips.length) return { reply: 'Klik dulu foto/video yang mau dihapus latarnya, lalu ulangi.' };
      const quality = /halus|bagus|smooth/.test(s) ? 'smooth' : /terbaik|best|maksimal|detail/.test(s) ? 'best' : 'fast';
      const c = clips[0], kind = getProject().media[c.mediaId]?.type;
      T(kind === 'video' ? `Video: masker dibuat per frame (mode ${quality}); hasilnya WebM transparan.` : 'Foto: model RMBG memisahkan objek, hasilnya PNG transparan.');
      const j = removeBgJob({ id: c.id, quality, actor: ctx.actor });
      return { reply: `Menghapus latar ${kind === 'video' ? 'video' : 'foto'}… (lihat progres di atas). Klip akan otomatis diganti versi transparan.`, job: j.id };
    } },
  { id: 'add_text', label: 'Tambah teks', ex: ['tambahkan teks', 'buatkan teks halo', 'tulis judul di layar', 'kasih tulisan', 'add text hello', 'buat caption', 'masukkan kalimat selamat datang', 'buat judul besar', 'tampilkan tulisan'],
    kw: /\b(tambah\w*|buat\w*|bikin\w*|kasih|tulis\w*|add|masukkan|tampilkan|beri)\b.{0,20}\b(teks|tulisan|text|judul|caption|kalimat|title)\b|^(teks|tulisan|text)\b/, neg: /subtitle|terjemah|translate|ubah teks|ganti teks/, sample: 'tambah teks "Halo"',
    async run(s, ctx, T, raw) {
      const text = textContent(raw);
      if (!text) { T('Isi teks tidak ditemukan di kalimat.'); return { reply: 'Teksnya mau berisi apa? Contoh: tambah teks "Halo semua"', suggest: [{ label: 'Teks "Halo"', text: 'tambah teks "Halo"' }] }; }
      const o = { op: 'add_text', text, start: round3(timeAt(s, ctx)), dur: durOf(s) || 3, ...position(s) };
      const col = findColor(s); if (col) o.color = col;
      if (/besar|big|large|judul|title/.test(s)) o.size = 0.11; else if (/kecil|small/.test(s)) o.size = 0.045;
      if (/tebal|bold/.test(s)) o.bold = true;
      if (/ketik|typewriter/.test(s)) o.textAnimIn = { type: 'typewriter', dur: 1.2 }; else if (/karaoke/.test(s)) o.textAnimIn = { type: 'karaoke' }; else if (/pop|muncul|loncat/.test(s)) o.textAnimIn = { type: 'pop', dur: 0.4 }; else if (/fade|pudar/.test(s)) o.textAnimIn = { type: 'fade', dur: 0.5 };
      if (/kotak|box|latar teks/.test(s)) o.bg = '#000000';
      T(`Isi teks: “${text}”. Mulai ${o.start} dtk, durasi ${o.dur} dtk${col ? `, warna ${col}` : ''}${o.y != null ? ', posisi ' + (o.y < 0 ? 'atas' : o.y > 0 ? 'bawah' : 'tengah') : ''}${o.textAnimIn ? ', animasi ' + o.textAnimIn.type : ''}${o.size ? ', ukuran ' + (o.size > 0.065 ? 'besar' : 'kecil') : ''}.`);
      await applyBatch([o], ctx.actor, { label: 'asisten: teks' });
      return { reply: `Teks “${text}” ditambahkan di ${o.start} dtk. Ubah font/warna/animasinya di panel kanan atau minta lagi, mis. "warna kuning, besar".` };
    } },
  { id: 'edit_text', label: 'Ubah teks', ex: ['ubah teks jadi', 'ganti tulisan', 'warna teks merah', 'perbesar tulisan', 'ganti font teks', 'teksnya jadi kuning'],
    kw: /\b(ubah|ganti|edit|change)\b.{0,15}\b(teks|tulisan|text|font)\b|\b(teks|tulisan)(nya)?\b.{0,10}\b(jadi|warna|lebih)\b/, sample: 'ubah warna teks jadi kuning',
    async run(s, ctx, T, raw) {
      const { clips, how } = targets(ctx, ['text']); T(`Target: ${how}.`);
      if (!clips.length) return { reply: 'Pilih klip teks yang mau diubah dulu.' };
      const patch = {}; const col = findColor(s); if (col) patch.color = col;
      if (/perbesar|besar|bigger/.test(s)) patch.size = round3((clips[0].size || 0.065) * 1.3); if (/perkecil|kecil|smaller/.test(s)) patch.size = round3((clips[0].size || 0.065) * 0.75);
      const q = quoted(raw) || (/\b(?:jadi|menjadi|to)\s+["“]?(.+?)["”]?$/.exec(raw)?.[1]); if (q && !findColor(q) && !/besar|kecil/.test(q)) patch.text = q;
      if (/tebal|bold/.test(s)) patch.bold = true; Object.assign(patch, position(s));
      if (!Object.keys(patch).length) return { reply: 'Apa yang mau diubah? Isi teks, warna, ukuran, atau posisinya?' };
      T(`Perubahan: ${JSON.stringify(patch)}.`);
      await applyBatch([{ op: 'set', ids: clips.map((c) => c.id), ...patch }], ctx.actor, { label: 'asisten: ubah teks' });
      return { reply: 'Teks diubah.' };
    } },
  { id: 'subtitles', label: 'Subtitle otomatis', ex: ['buat subtitle otomatis', 'tambahkan caption dari suara', 'transkrip video', 'generate subtitles', 'bikin teks dari ucapan', 'subtitle bahasa indonesia terjemahkan ke inggris'],
    kw: /subtitle|subtitel|caption otomatis|transkrip|teks otomatis|auto.?caption/, neg: /^(terjemah|translate)/, sample: 'buat subtitle otomatis',
    async run(s, ctx, T) {
      const lang = findLang(s, /bahasa|language|dari|from/) || 'auto';
      const tr = /terjemah|translate|\bke\b|\binto\b/.test(s) ? findLang(s, /\bke\b|\bto\b|\binto\b|terjemahkan|translate/) : null;
      const mode = /dua bahasa|both|bilingual/.test(s) ? 'both' : 'replace';
      T(`Bahasa ucapan: ${lang === 'auto' ? 'dideteksi otomatis' : LANGS[lang][0]}; terjemahan: ${tr ? LANGS[tr][0] : 'tidak'}${tr ? `, tampilan ${mode === 'both' ? 'dua bahasa' : 'hanya terjemahan'}` : ''}.`);
      T('Whisper membaca audio campuran timeline, waktu per kata disimpan untuk karaoke.');
      const j = subtitlesJob({ lang, translate: tr, mode, actor: ctx.actor });
      return { reply: 'Membuat subtitle… track subtitle dikunci sampai selesai.', job: j.id };
    } },
  { id: 'translate_subs', label: 'Terjemahkan subtitle', ex: ['terjemahkan subtitle ke inggris', 'translate subtitle', 'ubah subtitle jadi bahasa jepang', 'terjemahkan teks'],
    kw: /(terjemah|translate)\w*.{0,30}(subtitle|teks|caption|tulisan)/, sample: 'terjemahkan subtitle ke inggris',
    async run(s, ctx, T) {
      const p = getProject(); const tr = p.tracks.find((t) => t.subtitle) || p.tracks.find((t) => t.type === 'text');
      if (!tr) return { reply: 'Belum ada track subtitle/teks.' };
      const to = findLang(s, /\bke\b|\bto\b|\binto\b|jadi/) || 'en', from = findLang(s, /dari|from/) || 'id';
      T(`Track: ${tr.name}; ${LANGS[from][0]} → ${LANGS[to][0]}.`);
      const j = translateTrackJob({ track: tr.id, to, from, mode: /dua bahasa|both|bilingual/.test(s) ? 'both' : 'replace', actor: ctx.actor });
      return { reply: `Menerjemahkan ke ${LANGS[to][0]}…`, job: j.id };
    } },
  { id: 'delete_clip', label: 'Hapus klip', ex: ['hapus klip ini', 'delete clip', 'buang video ini', 'hapus foto yang dipilih', 'hilangkan klip'],
    kw: /^(hapus|delete|buang)\s+(klip|clip|video|foto|gambar|teks|audio|ini|yang dipilih|semua klip)\b/, neg: /background|latar|\bbg\b|hening|silence|diam|filter|efek|effect|transisi|subtitle|suara|warna/, sample: 'hapus klip ini',
    async run(s, ctx, T) {
      const { clips, how } = targets(ctx, null); T(`Target: ${how}.`);
      if (!clips.length) return { reply: 'Klik klip yang mau dihapus dulu.' };
      const ripple = /rapat|ripple|tutup celah/.test(s);
      await applyBatch([{ op: 'delete', ids: clips.map((c) => c.id), ripple }], ctx.actor, { label: 'asisten: hapus klip' });
      return { reply: `${clips.length} klip dihapus${ripple ? ' dan celahnya dirapatkan' : ''}. Bisa di-undo.` };
    } },
  { id: 'duration', label: 'Ubah durasi', ex: ['panjangkan foto ini jadi 1 menit', 'perpanjang klip ke 10 detik', 'pendekkan video jadi 5 detik', 'durasi foto 30 detik', 'buat tampil selama satu menit', 'lamakan gambarnya', 'make it longer'],
    kw: /panjang|pendek|durasi|duration|lama(kan|nya)?\b|longer|shorter|tampil(kan)? selama|\b(jadi|ke|menjadi)\s*\S*\s*(menit|detik|dtk|jam)/, neg: /fade|transisi|animasi|beku|freeze/, sample: 'panjangkan foto ini jadi 1 menit',
    async run(s, ctx, T) {
      const { clips, how } = targets(ctx, null); T(`Target: ${how}.`);
      if (!clips.length) return { reply: 'Klik dulu klip yang mau diubah durasinya.' };
      const c = clips[0]; let d = parseSeconds(s);
      if (d == null) { const k = num(s); d = /panjang|lama|longer/.test(s) ? round3(c.dur * (k && k < 10 ? k : 2)) : /pendek|shorter/.test(s) ? round3(c.dur / (k && k < 10 ? k : 2)) : null; }
      if (!d || d <= 0) return { reply: `Mau berapa lama? mis. "jadi 1 menit" atau "30 detik". Sekarang ${round3(c.dur)} dtk.` };
      const srcTxt = /\b\d+:\d{2}\b/.exec(s)?.[0] || new RegExp(NUMRE + '\\s*(?:jam|menit|detik|dtk|min\\w*|second\\w*|s\\b)').exec(s)?.[0];
      T(`Durasi baru: ${d} dtk (sebelumnya ${round3(c.dur)} dtk)${srcTxt ? ` — dibaca dari “${srcTxt}”` : ''}.`);
      const m = getProject().media[c.mediaId];
      const patch = { dur: d };
      if (m && m.type === 'video' && c.kind === 'video' && (c.in || 0) + d * (c.speed || 1) > m.dur) { patch.loop = true; T(`Video sumber hanya ${round3(m.dur)} dtk, jadi diputar berulang (loop) agar bisa ${d} dtk.`); }
      const main = getProject().tracks.find((t) => t.id === c.trackId)?.main;
      if (main) T('Track utama bersifat magnet: klip sesudahnya ikut bergeser.');
      await applyBatch([{ op: 'set', id: c.id, ...patch, ripple: !!main }], ctx.actor, { label: 'asisten: durasi' });
      return { reply: `Durasi ${KIND_LABEL[c.kind]} jadi ${d >= 60 ? `${Math.floor(d / 60)} menit${d % 60 ? ' ' + round3(d % 60) + ' dtk' : ''}` : d + ' dtk'}.` };
    } },
  { id: 'move_clip', label: 'Pindah klip', ex: ['pindahkan klip ke detik 5', 'taruh foto di awal', 'mulai teks di detik 2', 'geser klip ke 00:10', 'move clip to 3 seconds'],
    kw: /(pindah\w*|taruh|letakkan|move|mulai\w*)\b.{0,25}(detik|dtk|\d+:\d{2}|awal|akhir|second)/, sample: 'pindahkan klip ke detik 5',
    async run(s, ctx, T) {
      const { clips, how } = targets(ctx, null); T(`Target: ${how}.`);
      if (!clips.length) return { reply: 'Klik dulu klip yang mau dipindah.' };
      const at = /\bakhir|end\b/.test(s) ? projectDuration(getProject()) : (parseSeconds(s.replace(/^.*?(?:ke|di|to|at)\s+/, '')) ?? timeAt(s, ctx));
      T(`Posisi baru: mulai ${round3(at)} dtk.`);
      await applyBatch(clips.map((c, i) => ({ op: 'move', id: c.id, start: round3(at + i * 0) })), ctx.actor, { label: 'asisten: pindah' });
      return { reply: `Dipindah ke ${round3(at)} dtk.` };
    } },
  { id: 'split', label: 'Potong klip', ex: ['potong di detik 5', 'split clip here', 'belah video di sini', 'potong jadi dua'], kw: /\b(potong|split|belah|cut)\b/, neg: /hening|silence|adegan|scene|crop|latar|background/, sample: 'potong di playhead',
    async run(s, ctx, T) { const at = round3(timeAt(s, ctx)); T(`Waktu potong: ${at} dtk${ctx.selection.length ? ', hanya klip terpilih' : ', semua klip di titik itu'}.`); const r = await applyBatch([{ op: 'split', at, ...(ctx.selection.length ? { ids: ctx.selection } : {}) }], ctx.actor, { label: 'asisten: potong' }); return { reply: r.results[0].ids?.length ? `Dipotong di ${at} dtk.` : `Tidak ada klip yang melewati ${at} dtk.` }; } },
  { id: 'duplicate', label: 'Duplikat', ex: ['duplikat klip', 'salin klip ini', 'copy clip', 'gandakan'], kw: /duplikat|duplicate|gandakan|copy|salin/, sample: 'duplikat klip ini',
    async run(s, ctx, T) { const { clips, how } = targets(ctx, null); T(`Target: ${how}.`); if (!clips.length) return { reply: 'Pilih klipnya dulu.' }; await applyBatch(clips.map((c) => ({ op: 'duplicate', id: c.id })), ctx.actor); return { reply: 'Diduplikat.' }; } },
  { id: 'freeze', label: 'Bekukan frame', ex: ['bekukan frame', 'freeze frame', 'diamkan gambar 2 detik', 'stop motion di sini'], kw: /beku|freeze/, sample: 'bekukan frame',
    async run(s, ctx, T) { const { clips, how } = targets(ctx, ['video']); T(`Target: ${how}.`); if (!clips.length) return { reply: 'Butuh klip video di bawah playhead.' }; const dur = durOf(s) || 2; await applyBatch([{ op: 'freeze', id: clips[0].id, at: Math.min(Math.max(ctx.playhead, clips[0].start), clips[0].start + clips[0].dur - 0.01), dur }], ctx.actor); return { reply: `Frame dibekukan ${dur} dtk.` }; } },
  { id: 'reverse', label: 'Putar terbalik', ex: ['putar terbalik', 'reverse video', 'mundurkan video', 'jalan mundur'], kw: /terbalik|reverse|mundur/, sample: 'putar terbalik',
    async run(s, ctx, T) { const { clips, how } = targets(ctx, ['video', 'audio']); T(`Target: ${how}.`); if (!clips.length) return { reply: 'Pilih klip video/audio.' }; await applyBatch([{ op: 'set', ids: clips.map((c) => c.id), reverse: !clips[0].reverse }], ctx.actor); return { reply: clips[0].reverse ? 'Arah normal lagi.' : 'Diputar terbalik.' }; } },
  { id: 'detach', label: 'Pisahkan audio', ex: ['pisahkan audio', 'ambil suara dari video', 'extract audio', 'pisah suara'], kw: /pisah\w*.{0,10}(audio|suara)|extract audio|detach/, sample: 'pisahkan audio',
    async run(s, ctx, T) { const { clips, how } = targets(ctx, ['video']); T(`Target: ${how}.`); if (!clips.length) return { reply: 'Pilih klip video.' }; await applyBatch([{ op: 'detach_audio', id: clips[0].id }], ctx.actor); return { reply: 'Audio dipisah ke track audio.' }; } },
  { id: 'speed', label: 'Kecepatan', ex: ['percepat video 2x', 'slow motion', 'perlambat', 'ubah kecepatan', 'speed up', 'jadikan cepat'], kw: /kecepatan|speed|percepat|perlambat|slow.?mo|lambat|\d+(\.\d+)?\s*x\b|timelapse/, sample: 'kecepatan 2x',
    async run(s, ctx, T) {
      let v = Number((/(\d+(?:[.,]\d+)?)\s*x\b/.exec(s) || [])[1]?.replace(',', '.'));
      if (!v) v = /slow|lambat|perlambat/.test(s) ? 0.5 : /normal/.test(s) ? 1 : /timelapse/.test(s) ? 4 : 2;
      const { clips, how } = targets(ctx, ['video', 'audio']); T(`Target: ${how}; kecepatan ${v}x (pitch suara tetap).`);
      if (!clips.length) return { reply: 'Pilih klip video/audio.' };
      await applyBatch([{ op: 'set', ids: clips.map((c) => c.id), speed: v }], ctx.actor); return { reply: `Kecepatan ${v}x.` };
    } },
  { id: 'volume', label: 'Volume', ex: ['kecilkan suara', 'besarkan volume', 'mute video', 'volume 50 persen', 'bisukan', 'matikan suara'], kw: /volume|suara|bisu|mute|senyap|keraskan|pelankan/, neg: /hening|silence|pengubah|ubah suara jadi|robot|chipmunk|pisah/, sample: 'volume 50%',
    async run(s, ctx, T) {
      let v = /bisu|mute|matikan|senyap/.test(s) ? 0 : /(\d+)\s*(%|persen)/.test(s) ? Number(/(\d+)\s*(%|persen)/.exec(s)[1]) / 100 : /keras|besar|naik/.test(s) ? 1.5 : /pelan|kecil|turun/.test(s) ? 0.5 : num(s);
      if (v == null || !Number.isFinite(v)) return { reply: 'Berapa volumenya? mis. "volume 50%" atau "bisukan".' };
      const { clips, how } = targets(ctx, ['video', 'audio']); T(`Target: ${how}; volume ${Math.round(v * 100)}%.`);
      if (!clips.length) return { reply: 'Pilih klip video/audio.' };
      await applyBatch([{ op: 'set', ids: clips.map((c) => c.id), volume: v, muted: v === 0 ? true : null }], ctx.actor); return { reply: `Volume ${Math.round(v * 100)}%.` };
    } },
  { id: 'voice', label: 'Pengubah suara', ex: ['ubah suara jadi robot', 'suara chipmunk', 'efek suara echo', 'suara berat', 'kurangi noise'], kw: /robot|chipmunk|echo|gema|reverb|telepon|megafon|megaphone|suara (berat|tinggi|cempreng)|noise|bising/, sample: 'ubah suara jadi robot',
    async run(s, ctx, T) {
      const v = /robot/.test(s) ? 'robot' : /chipmunk|cempreng|tinggi/.test(s) ? 'chipmunk' : /berat|deep|bass/.test(s) ? 'deep' : /echo|gema/.test(s) ? 'echo' : /reverb|ruang/.test(s) ? 'reverb' : /telepon|phone/.test(s) ? 'telephone' : /mega/.test(s) ? 'megaphone' : null;
      const { clips, how } = targets(ctx, ['video', 'audio']); T(`Target: ${how}.`); if (!clips.length) return { reply: 'Pilih klip video/audio.' };
      const fx = /noise|bising/.test(s) ? { denoise: true } : { voice: v };
      T(`Efek suara: ${JSON.stringify(fx)}.`);
      await applyBatch([{ op: 'set', ids: clips.map((c) => c.id), audioFx: fx }], ctx.actor); return { reply: 'Efek suara diterapkan.' };
    } },
  { id: 'filter', label: 'Filter warna', ex: ['kasih filter vintage', 'buat jadi hitam putih', 'filter sinematik', 'warna hangat', 'efek retro', 'hapus filter'], kw: /filter|hitam.?putih|vintage|retro|sinematik|cinematic|sepia|grayscale/, sample: 'filter vintage',
    async run(s, ctx, T) {
      const name = /hapus|tanpa|remove/.test(s) ? null : Object.keys(FILTER_SYN).find((k) => FILTER_SYN[k].test(s)) || Object.keys(FILTERS).find((k) => s.includes(k));
      if (name === undefined) return { reply: 'Filter apa? ' + Object.values(FILTERS).map((f) => f.label).join(', ') };
      const { clips, how } = targets(ctx, VIS, { all: /semua|all/.test(s) || !ctx.selection.length }); T(`Target: ${how}; filter ${name ? FILTERS[name].label : '(dihapus)'}.`);
      if (!clips.length) return { reply: 'Belum ada klip video/foto.' };
      await applyBatch([{ op: 'set', ids: clips.map((c) => c.id), filter: name ? { name, intensity: 1 } : null }], ctx.actor);
      return { reply: name ? `Filter ${FILTERS[name].label} diterapkan ke ${clips.length} klip.` : 'Filter dihapus.' };
    } },
  { id: 'effect', label: 'Efek video', ex: ['kasih efek glitch', 'tambahkan efek blur', 'efek goyang', 'sensor pixel', 'efek cermin', 'tambah vignette'], kw: /\befek\b|effect|glitch|goyang|shake|pixel|vignette|grain/, neg: /suara|audio|transisi/, sample: 'efek glitch',
    async run(s, ctx, T) {
      const type = Object.keys(EFFECT_SYN).find((k) => EFFECT_SYN[k].test(s));
      if (!type) return { reply: 'Efek apa? ' + Object.values(EFFECTS).join(', ') };
      const { clips, how } = targets(ctx, VIS); T(`Target: ${how}; efek ${EFFECTS[type]}.`);
      if (!clips.length) return { reply: 'Pilih klip video/foto.' };
      const k = /kuat|banyak|strong/.test(s) ? 0.85 : /sedikit|halus|tipis/.test(s) ? 0.25 : 0.5;
      await applyBatch(clips.map((c) => ({ op: 'set', id: c.id, effects: /hapus|remove/.test(s) ? (c.effects || []).filter((e) => e.type !== type) : [...(c.effects || []).filter((e) => e.type !== type), { type, intensity: k }] })), ctx.actor);
      return { reply: `Efek ${EFFECTS[type]} ${/hapus|remove/.test(s) ? 'dihapus' : 'diterapkan'}.` };
    } },
  { id: 'transition', label: 'Transisi', ex: ['kasih transisi fade', 'tambahkan transisi antar klip', 'transisi geser', 'transition wipe', 'sambungan halus'], kw: /transisi|transition|sambungan/, sample: 'transisi fade di semua sambungan',
    async run(s, ctx, T) {
      const p = getProject(); const type = /hapus|tanpa|remove/.test(s) ? null : (TRANS_SYN.find(([re]) => re.test(s)) || [0, 'fade'])[1];
      const dur = durOf(s) || 0.5;
      let list;
      if (ctx.selection.length && !/semua|all/.test(s)) { list = ctx.selection.map((id) => p.clips[id]).filter(Boolean); T(`Target: sambungan masuk ke klip terpilih (${list.length}).`); }
      else { const mt = mainTrack(); const l = Object.values(p.clips).filter((c) => c.trackId === mt.id).sort((a, b) => a.start - b.start); list = l.slice(1).filter((c, i) => Math.abs(l[i].start + l[i].dur - c.start) < 0.01); T(`Target: semua sambungan di track utama (${list.length}).`); }
      if (!list.length) return { reply: 'Belum ada dua klip yang bersambung di track utama.' };
      T(`Jenis: ${type || 'tanpa transisi'}, durasi ${dur} dtk.`);
      await applyBatch(list.map((c) => ({ op: 'set', id: c.id, transition: type ? { type, dur } : null })), ctx.actor);
      return { reply: type ? `Transisi ${type} dipasang di ${list.length} sambungan. Lihat contoh gerakannya di panel Transisi.` : 'Transisi dihapus.' };
    } },
  { id: 'animate', label: 'Animasi klip', ex: ['kasih animasi masuk zoom', 'animasi keluar fade', 'buat muncul dengan pop', 'animasi slide dari kiri', 'animasi masuk'], kw: /animasi|animation|animate/, sample: 'animasi masuk zoom-in',
    async run(s, ctx, T) {
      const type = (ANIM_SYN.find(([re]) => re.test(s)) || [0, 'fade'])[1]; const out = /keluar|out|hilang/.test(s);
      const { clips, how } = targets(ctx, null); T(`Target: ${how}; animasi ${out ? 'keluar' : 'masuk'} ${type}.`);
      if (!clips.length) return { reply: 'Pilih klipnya dulu.' };
      const dur = durOf(s) || 0.5;
      await applyBatch(clips.map((c) => ({ op: 'set', id: c.id, [c.kind === 'text' ? (out ? 'textAnimOut' : 'textAnimIn') : (out ? 'animOut' : 'animIn')]: { type: ANIMS.includes(type) ? type : 'fade', dur } })), ctx.actor);
      return { reply: `Animasi ${out ? 'keluar' : 'masuk'} ${type} dipasang.` };
    } },
  { id: 'fade', label: 'Fade in/out', ex: ['fade in di awal', 'fade out di akhir', 'kasih fade in out', 'perlahan muncul'], kw: /fade.?(in|out)|muncul perlahan|hilang perlahan/, sample: 'fade in out 1 detik',
    async run(s, ctx, T) {
      const d = durOf(s) || num(s) || 1; const fin = /fade.?in|muncul|in.?out/.test(s), fout = /fade.?out|hilang|in.?out/.test(s);
      const { clips, how } = targets(ctx, null); T(`Target: ${how}; ${fin ? 'fade in ' : ''}${fout ? 'fade out ' : ''}${d} dtk.`);
      if (!clips.length) return { reply: 'Pilih klipnya dulu.' };
      await applyBatch([{ op: 'set', ids: clips.map((c) => c.id), ...(fin ? { fadeIn: d } : {}), ...(fout ? { fadeOut: d } : {}) }], ctx.actor); return { reply: 'Fade dipasang.' };
    } },
  { id: 'transform', label: 'Ukuran/posisi/putar', ex: ['perbesar video', 'kecilkan gambar', 'geser ke kiri', 'putar 90 derajat', 'balik horizontal', 'penuhi layar', 'buat transparan 50%'],
    kw: /perbesar|perkecil|kecilkan|zoom|geser|putar\s*\d|rotasi|rotate|derajat|flip|balik (horizontal|vertikal)|penuhi layar|full ?screen|transparan\s*\d/, neg: /teks|tulisan|latar|background/, sample: 'perbesar 150%',
    async run(s, ctx, T) {
      const { clips, how } = targets(ctx, VIS); T(`Target: ${how}.`); if (!clips.length) return { reply: 'Pilih klip video/foto.' };
      const c = clips[0], patch = {};
      if (/penuhi|full ?screen|cover/.test(s)) patch.fit = 'cover';
      const pct = /(\d+)\s*(%|persen)/.exec(s);
      if (/perbesar|zoom ?in|besarkan/.test(s)) patch.scale = round3(pct ? Number(pct[1]) / 100 : (c.scale || 1) * 1.25);
      if (/perkecil|kecilkan|zoom ?out/.test(s)) patch.scale = round3(pct ? Number(pct[1]) / 100 : (c.scale || 1) * 0.8);
      if (/geser|pindah/.test(s)) { if (/kiri|left/.test(s)) patch.x = round3((c.x || 0) - 0.1); if (/kanan|right/.test(s)) patch.x = round3((c.x || 0) + 0.1); if (/atas|up/.test(s)) patch.y = round3((c.y || 0) - 0.1); if (/bawah|down/.test(s)) patch.y = round3((c.y || 0) + 0.1); }
      const deg = /(-?\d+)\s*(derajat|°|deg)/.exec(s); if (deg) patch.rotation = round3((c.rotation || 0) + Number(deg[1]) * (/kiri|berlawanan/.test(s) ? -1 : 1));
      if (/balik|flip|mirror/.test(s)) { if (/vertikal|vertical|atas.?bawah/.test(s)) patch.flipV = !c.flipV; else patch.flipH = !c.flipH; }
      const op = /transparan\s*(\d+)/.exec(s); if (op) patch.opacity = 1 - Number(op[1]) / 100;
      if (!Object.keys(patch).length) return { reply: 'Mau diubah bagaimana? mis. "perbesar 150%", "geser ke kiri", "putar 90 derajat".' };
      T(`Perubahan: ${JSON.stringify(patch)}.`);
      await applyBatch([{ op: 'set', ids: clips.map((x) => x.id), ...patch }], ctx.actor); return { reply: 'Diubah.' };
    } },
  { id: 'chroma', label: 'Chroma key', ex: ['hapus layar hijau', 'green screen', 'chroma key', 'hilangkan warna hijau'], kw: /green.?screen|layar hijau|chroma|warna hijau/, sample: 'chroma key hijau',
    async run(s, ctx, T) { const { clips, how } = targets(ctx, VIS); T(`Target: ${how}.`); if (!clips.length) return { reply: 'Pilih klip green screen.' }; const col = /biru|blue/.test(s) ? '#0000ff' : '#00ff00'; await applyBatch([{ op: 'set', ids: clips.map((c) => c.id), chroma: { color: col, similarity: 0.3, blend: 0.1 } }], ctx.actor); return { reply: 'Chroma key aktif. Atur kemiripan di panel kanan → Efek.' }; } },
  { id: 'bgblur', label: 'Latar kanvas blur', ex: ['latar blur', 'background blur di sisi kosong', 'isi sisi kosong dengan blur'], kw: /(latar|background|sisi).{0,15}blur|blur.{0,10}(latar|background)/, neg: /hapus|hilang|buang|remove/, sample: 'latar blur',
    async run(s, ctx, T) { const { clips, how } = targets(ctx, VIS, { all: true }); T(`Target: ${how}.`); await applyBatch([{ op: 'set', ids: clips.map((c) => c.id), bgBlur: /hapus|tanpa|off/.test(s) ? 0 : 0.5 }], ctx.actor); return { reply: 'Sisi kosong kanvas diisi versi blur dari klipnya.' }; } },
  { id: 'aspect', label: 'Rasio kanvas', ex: ['ubah rasio ke 9:16', 'buat untuk tiktok', 'format youtube', 'jadikan kotak', 'rasio instagram'], kw: /rasio|aspect|ratio|tiktok|reels|shorts|youtube|portrait|landscape|kotak|square|\d+\s*:\s*\d+/, neg: /export|ekspor/, sample: 'rasio 9:16',
    async run(s, ctx, T) { const a = (ASPECT_SYN.find(([re]) => re.test(s)) || [])[1]; if (!a) return { reply: 'Rasio apa? ' + Object.keys(ASPECTS).join(', ') }; T(`Rasio dipilih: ${a}.`); await applyBatch([{ op: 'settings', aspect: a }], ctx.actor); return { reply: `Kanvas sekarang ${a}.` }; } },
  { id: 'fps', label: 'FPS proyek', ex: ['ubah fps ke 60', 'frame rate 24'], kw: /\bfps\b|frame.?rate/, neg: /export|ekspor/, sample: 'fps 60',
    async run(s, ctx, T) { const f = num(s); if (!f) return { reply: 'Berapa fps-nya?' }; await applyBatch([{ op: 'settings', fps: f }], ctx.actor); T(`FPS ${f}.`); return { reply: `FPS proyek ${f}.` }; } },
  { id: 'bgcolor', label: 'Warna latar kanvas', ex: ['warna latar putih', 'background kanvas hitam'], kw: /(warna )?(latar|background|kanvas).{0,15}(warna|#|putih|hitam|merah|biru|kuning|hijau)/, neg: /hapus|hilang|buang|remove|blur|foto|gambar|video/, sample: 'latar kanvas putih',
    async run(s, ctx, T) { const c = findColor(s); if (!c) return { reply: 'Warna apa?' }; await applyBatch([{ op: 'settings', bg: c }], ctx.actor); T(`Warna kanvas ${c}.`); return { reply: 'Warna latar kanvas diubah.' }; } },
  { id: 'silence', label: 'Hapus bagian hening', ex: ['hapus bagian hening', 'buang jeda diam', 'remove silence', 'potong bagian tanpa suara'], kw: /hening|silence|diam|jeda|tanpa suara/, sample: 'hapus bagian hening',
    async run(s, ctx, T) { const { clips, how } = targets(ctx, ['video', 'audio']); T(`Target: ${how}.`); if (!clips.length) return { reply: 'Pilih klip yang ada suaranya.' }; return { reply: 'Mencari & menghapus bagian hening…', job: silenceCutJob({ id: clips[0].id, actor: ctx.actor }).id }; } },
  { id: 'scenes', label: 'Potong per adegan', ex: ['potong per adegan', 'split scenes', 'pisahkan tiap scene'], kw: /adegan|scene/, sample: 'potong per adegan',
    async run(s, ctx, T) { const { clips, how } = targets(ctx, ['video']); T(`Target: ${how}.`); if (!clips.length) return { reply: 'Pilih klip video.' }; return { reply: 'Mendeteksi pergantian adegan…', job: sceneSplitJob({ id: clips[0].id, actor: ctx.actor }).id }; } },
  { id: 'beats', label: 'Deteksi beat', ex: ['deteksi beat musik', 'tandai ketukan lagu', 'beat sync'], kw: /beat|ketukan|tempo/, sample: 'deteksi beat',
    async run(s, ctx, T) { const { clips, how } = targets(ctx, ['audio', 'video']); T(`Target: ${how}.`); if (!clips.length) return { reply: 'Pilih klip musik.' }; return { reply: 'Mendeteksi beat → marker…', job: beatJob({ id: clips[0].id, actor: ctx.actor }).id }; } },
  { id: 'reference', label: 'Tiru referensi', ex: ['tiru video referensi', 'samakan dengan referensi', 'edit seperti video ini', 'bandingkan dengan referensi'], kw: /referensi|reference|tiru|samakan|mirip|contoh video/, sample: 'tiru referensi D:\\video\\ref.mp4',
    async run(s, ctx, T, raw) {
      const pm = /([a-z]:\\[^"']+\.\w{2,4}|\/[^"']+\.\w{2,4})/i.exec(raw);
      if (/banding|compare|skor|score|seberapa mirip/.test(s)) { const r = listRefs().pop(); if (!r) return { reply: 'Belum ada referensi yang dianalisis.' }; T(`Referensi terakhir: ${r.file}.`); return { reply: 'Membandingkan…', job: compareRefJob({ ref: r.id, actor: ctx.actor }).id }; }
      if (pm) {
        T(`File referensi: ${pm[1]}. Langkah: analisis → cocokkan tiap shot dengan footage-mu → samakan warna & potongan.`);
        const a = analyzeRefJob({ path: pm[1], actor: ctx.actor });
        a.done.then((r) => { if (r.status === 'done') applyRefJob({ ref: r.result.id, useRefAudio: /audio|musik|lagu/.test(s), actor: ctx.actor }); });
        return { reply: 'Menganalisis referensi, lalu menerapkan gayanya…', job: a.id };
      }
      const r = listRefs().pop(); if (r) { T(`Memakai referensi terakhir: ${r.file}.`); return { reply: 'Menerapkan gaya referensi…', job: applyRefJob({ ref: r.id, actor: ctx.actor }).id }; }
      return { reply: 'Sebutkan path video referensi (mis. tiru referensi D:\\video\\ref.mp4) atau unggah di panel Referensi.' };
    } },
  { id: 'export', label: 'Ekspor', ex: ['export 1080p', 'render video', 'simpan jadi mp4', 'export 4k 60fps', 'jadikan gif'], kw: /export|ekspor|render|simpan (jadi|sebagai|video)|download/, sample: 'export 1080p',
    async run(s, ctx, T) {
      const res = /(4k|2160)/.test(s) ? 2160 : /(2k|1440)/.test(s) ? 1440 : /1080/.test(s) ? 1080 : /720/.test(s) ? 720 : /480/.test(s) ? 480 : /360/.test(s) ? 360 : 'original';
      const fps = Number((/(\d{2})\s*fps/.exec(s) || [])[1]) || undefined;
      const format = /webm/.test(s) ? 'webm' : /gif/.test(s) ? 'gif' : /mp3|audio saja/.test(s) ? 'mp3' : /hevc|h265/.test(s) ? 'hevc' : /prores|mov/.test(s) ? 'mov' : 'mp4';
      T(`Resolusi ${res}, format ${format}${fps ? `, ${fps} fps` : ''}.`);
      return { reply: `Ekspor ${res} ${format} dimulai.`, job: exportJob({ res, fps, format, actor: ctx.actor }).id };
    } },
  { id: 'undo', label: 'Undo', ex: ['undo', 'batalkan', 'kembalikan seperti tadi'], kw: /^(undo|batal\w*|kembalikan)\b/, sample: 'undo',
    async run(s, ctx) { const r = await applyBatch([{ op: 'undo', steps: num(s) || 1 }], ctx.actor); return { reply: r.results.length ? 'Dibatalkan.' : 'Tidak ada yang bisa dibatalkan.' }; } },
  { id: 'redo', label: 'Redo', ex: ['redo', 'ulangi lagi'], kw: /^(redo|ulangi)\b/, sample: 'redo',
    async run(s, ctx) { await applyBatch([{ op: 'redo' }], ctx.actor); return { reply: 'Diulang.' }; } },
  { id: 'marker', label: 'Marker', ex: ['tandai di sini', 'tambah marker'], kw: /marker|tandai/, sample: 'tambah marker',
    async run(s, ctx) { await applyBatch([{ op: 'marker', t: timeAt(s, ctx) }], ctx.actor); return { reply: 'Marker ditambahkan.' }; } },
  { id: 'help', label: 'Bantuan', ex: ['kamu bisa apa', 'bantuan', 'help', 'apa saja fiturnya'], kw: /^(help|bantuan|tolong bantu)$|bisa apa|fitur(nya)? apa/, sample: 'bantuan',
    async run() { return { reply: 'Aku bisa:\n• ' + INTENTS.filter((i) => i.id !== 'help').map((i) => `${i.label} — "${i.sample}"`).join('\n• ') + '\nBisa beberapa langkah sekaligus: "tambah teks Halo lalu kasih filter vintage".' }; } },
];

export const HELP = INTENTS.filter((i) => i.id !== 'help').map((i) => i.sample);

// ---------- meaning match (embedding model in the AI worker) ----------
let exVecs = null;
async function exampleVectors() {
  if (exVecs) return exVecs;
  const all = INTENTS.flatMap((it) => it.ex.map((e) => [it.id, e]));
  const { vectors } = await callWorker('embed', { texts: all.map((x) => x[1]) });
  exVecs = all.map(([id], i) => [id, vectors[i]]);
  return exVecs;
}
export function warmup() { exampleVectors().catch(() => { exVecs = null; }); }

async function rank(s) {
  const kwHits = new Set(INTENTS.filter((i) => i.kw.test(s) && !(i.neg && i.neg.test(s))).map((i) => i.id));
  let sims = {};
  try {
    const ev = await exampleVectors();
    const { vectors: [v] } = await callWorker('embed', { texts: [s] });
    for (const [id, w] of ev) { let d = 0; for (let k = 0; k < v.length; k++) d += v[k] * w[k]; if (!(id in sims) || d > sims[id]) sims[id] = d; }
  } catch { sims = {}; }
  const scored = INTENTS.map((i) => {
    let sc = sims[i.id] ?? 0.8;
    if (kwHits.has(i.id)) sc += 0.06;
    if (i.neg && i.neg.test(s)) sc -= 0.08;
    return { it: i, sc, kw: kwHits.has(i.id), sim: sims[i.id] };
  }).sort((a, b) => b.sc - a.sc);
  return { scored, embedded: Object.keys(sims).length > 0 };
}

const STEP_SPLIT = /\s*(?:,\s*)?\b(?:lalu|terus|kemudian|setelah itu|habis itu|and then|then|abis itu)\b\s*/i;

/** Returns { reply, thinking: [lines], jobs: [ids], suggest: [{label,text}] } */
export async function runCommand(text, { selection = [], playhead = 0, actor = 'user' } = {}) {
  const thinking = []; const T = (x) => thinking.push(x);
  const raw = String(text || '').trim();
  const steps = raw.split(STEP_SPLIT).map((x) => x.trim()).filter(Boolean);
  T(`Membaca permintaan: “${raw}”${steps.length > 1 ? ` → ${steps.length} langkah` : ''}.`);
  const ctx = { selection: selection.filter((id) => getProject().clips[id]), playhead, actor };
  if (ctx.selection.length) T(`Konteks: kamu mengklik ${describeClip(getProject().clips[ctx.selection[0]])}${ctx.selection.length > 1 ? ` dan ${ctx.selection.length - 1} klip lain` : ''}; playhead ${round3(playhead)} dtk.`);
  else T(`Konteks: tidak ada klip terpilih, playhead ${round3(playhead)} dtk.`);
  const replies = [], jobs = []; let suggest = null;
  for (const [i, stepRaw] of steps.entries()) {
    const s = stepRaw.toLowerCase(); ctx.s = s;
    const { scored, embedded } = await rank(s);
    const [a, b] = scored;
    const conf = a.kw ? 'kata kunci + makna' : 'kemiripan makna';
    if (steps.length > 1) T(`Langkah ${i + 1}: “${stepRaw}”.`);
    T(`Kandidat maksud: ${scored.slice(0, 3).map((x) => `${x.it.label} ${(x.sc * 100).toFixed(0)}${x.kw ? '★' : ''}`).join(' · ')}${embedded ? '' : ' (model makna belum siap, hanya kata kunci)'}.`);
    const sure = a.kw ? !(b.kw && a.sc - b.sc < 0.02) : embedded && a.sc >= 0.875 && a.sc - b.sc >= 0.012;
    if (!sure) {
      T('Belum yakin maksudnya; bertanya balik daripada menebak.');
      suggest = scored.slice(0, 3).map((x) => ({ label: x.it.label, text: x.it.sample }));
      replies.push(`Maksudmu yang mana untuk “${stepRaw}”? Pilih di bawah, atau tulis lebih spesifik.`);
      break;
    }
    T(`Dipilih: ${a.it.label} (${conf}).`);
    try {
      const r = await a.it.run(s, ctx, T, stepRaw);
      replies.push(r.reply); if (r.job) jobs.push(r.job); if (r.suggest) suggest = r.suggest;
    } catch (e) {
      T(`Gagal: ${e.message}`);
      const lk = /terkunci oleh ([\w-]+) \(([^)]+)\)/.exec(e.message);
      replies.push(lk ? `Klip itu sedang dikerjakan ${lk[1] === 'local-ai' ? 'AI lokal' : lk[1]} (${lk[2]}). Tunggu sampai selesai lalu ulangi; bagian lain tetap bisa diedit.` : `Tidak bisa: ${e.message}`);
      break;
    }
  }
  return { reply: replies.join('\n'), thinking, jobs, job: jobs[0], suggest };
}
