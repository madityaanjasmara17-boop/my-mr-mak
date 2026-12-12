#!/usr/bin/env node
// Memeriksa GDD bahasa Indonesia secara mekanis: bahasa halaman, judul, placeholder,
// kata pengisi, bagian wajib, dan bagian yang masih kosong. Ini bukan pengganti
// gerbang mutu di SKILL.md; ini hanya menangkap yang bisa diperiksa tanpa membaca.
//
//   node periksa-gdd.mjs workspace/<kartu>/gdd.html
//   node periksa-gdd.mjs --json workspace/<kartu>/gdd.html
import { readFile } from 'node:fs/promises';
import path from 'node:path';

const argv = process.argv.slice(2);
const asJson = argv.includes('--json');
const file = argv.find(value => !value.startsWith('--'));

if (!file) {
  console.error('Pakai: node periksa-gdd.mjs [--json] <gdd.html>');
  process.exit(1);
}

const raw = await readFile(path.resolve(file), 'utf8').catch(error => {
  console.error(`Tidak bisa membaca ${file}: ${error.message}`);
  process.exit(1);
});

const issues = [];
const add = (level, code, message, line) => issues.push({ level, code, message, ...(line ? { line } : {}) });
const blank = block => block.replace(/[^\n]/g, '');

const decode = value => value
  .replace(/&nbsp;/gi, ' ')
  .replace(/&amp;/gi, '&')
  .replace(/&lt;/gi, '<')
  .replace(/&gt;/gi, '>')
  .replace(/&quot;/gi, '"')
  .replace(/&#39;|&apos;/gi, "'")
  .replace(/&mdash;/gi, '—')
  .replace(/&ndash;/gi, '–')
  .replace(/&hellip;/gi, '…')
  .replace(/&#(\d+);/g, (_, code) => String.fromCodePoint(Number(code)))
  .replace(/&#x([0-9a-f]+);/gi, (_, code) => String.fromCodePoint(parseInt(code, 16)));

const visibleLine = line => decode(line.replace(/<[^>]+>/g, ' ')).replace(/\s+/g, ' ').trim();
const noComments = raw.replace(/<!--[\s\S]*?-->/g, blank);
const withoutCode = noComments.replace(/<(script|style|code|pre)\b[^>]*>[\s\S]*?<\/\1>/gi, blank);
const lineTexts = withoutCode.split(/\r?\n/).map(visibleLine);
const visibleText = lineTexts.join('\n');
const words = visibleText.split(/\s+/).filter(token => /[\p{L}\p{N}]/u.test(token));
const lineOfIn = (text, index) => text.slice(0, Math.max(0, index)).split(/\r?\n/).length;
const lineOf = index => lineOfIn(raw, index);
const escapeRe = value => value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
const linesMatching = phrase => {
  const re = new RegExp(`\\b${escapeRe(phrase)}\\b`, 'i');
  return lineTexts.flatMap((line, index) => (re.test(line) ? [index + 1] : []));
};

// Halaman
const lang = /<html\b[^>]*\blang\s*=\s*["']([^"']*)["']/i.exec(raw)?.[1];
if (!lang || !/^id(?:-|$)/i.test(lang)) {
  add('error', 'lang', `<html lang="..."> harus "id", sekarang ${lang ? `"${lang}"` : 'tidak ada'}.`, lineOf(raw.search(/<html\b/i)));
}

// Placeholder yang tidak boleh tersisa
if (/MRMAK-TODO/.test(raw)) {
  add('error', 'placeholder', 'Masih ada penanda MRMAK-TODO. Isi bagiannya lalu hapus penanda itu.', lineOf(raw.search(/MRMAK-TODO/)));
}
for (const placeholder of ['TBD', 'TODO', 'lorem ipsum']) {
  const hits = linesMatching(placeholder);
  if (hits.length) add('error', 'placeholder', `Masih ada "${placeholder}" di teks GDD.`, hits[0]);
}

// Judul
const headings = [...raw.matchAll(/<h([1-3])\b[^>]*>([\s\S]*?)<\/h\1>/gi)].map(match => ({
  level: Number(match[1]),
  text: visibleLine(match[2]),
  line: lineOf(match.index),
}));
const headingTexts = headings.map(heading => heading.text);

for (const heading of headings) {
  if (/[/|]/.test(heading.text) || /\(\s*(?:pemain|player|players)\s*\)/i.test(heading.text)) {
    add('warning', 'judul', `Judul "${heading.text}" terlihat dua bahasa. Pilih satu bahasa.`, heading.line);
  }
  if (/^game design document$/i.test(heading.text)) {
    add('warning', 'judul', 'Judul halaman masih "Game design document"; pakai "Dokumen desain game".', heading.line);
  }
}
const htmlTitle = /<title>([\s\S]*?)<\/title>/i.exec(raw)?.[1] ?? '';
if (/game design document/i.test(htmlTitle)) {
  add('warning', 'judul', 'Judul tab masih "Game design document"; pakai "Dokumen desain game".', lineOf(raw.search(/<title>/i)));
}

// Bagian wajib
const required = [
  ['Identitas game', /identitas/i],
  ['Pitch', /pitch|ringkasan/i],
  ['Pembeda', /pembeda|differentiator/i],
  ['Pemain dan pengalaman', /pemain dan pengalaman|pengalaman pemain/i],
  ['Sepuluh detik pertama', /sepuluh detik|10 detik|detik pertama/i],
  ['Alur permainan', /alur permainan|core loop|^alur$/i],
  ['Mekanik inti', /mekanik/i],
  ['Tutorial pemain baru', /tutorial/i],
  ['Progresi', /progresi|perkembangan/i],
  ['Ekonomi', /ekonomi/i],
  ['Kontrol', /kontrol/i],
  ['UI dan HUD', /\bui\b|\bhud\b/i],
  ['Arah audio', /audio/i],
  ['Monetisasi', /monetisasi/i],
  ['Catatan teknis', /teknis/i],
  ['Tidak ada di game ini', /tidak ada di game/i],
];
for (const [name, pattern] of required) {
  if (!headingTexts.some(text => pattern.test(text))) {
    add('error', 'bagian', `Bagian wajib belum ada: ${name}.`);
  }
}

// Roblox
const isRoblox = /\broblox\b/i.test(visibleText);
if (isRoblox) {
  if (!headingTexts.some(text => /halaman rilis|^rilis$/i.test(text))) {
    add('error', 'roblox', 'GDD Roblox belum punya bagian "Halaman rilis".');
  }
  if (!headingTexts.some(text => /admin/i.test(text))) {
    add('error', 'roblox', 'GDD Roblox belum menyebut perintah admin (satu perintah per sistem, hanya di Studio).');
  }
  const lobbyLines = lineTexts.flatMap((line, index) => {
    if (!/lobi|lobby|menu utama|main menu|layar judul|title screen/i.test(line)) return [];
    const lineNumber = index + 1;
    const heading = headings.filter(item => item.line <= lineNumber).at(-1);
    if (heading && /tidak ada|dilarang|bukan|tanpa/i.test(heading.text)) return [];
    if (/tidak ada|tanpa|bukan|tidak punya|dilarang/i.test(line)) return [];
    return [lineNumber];
  });
  if (lobbyLines.length) {
    add('warning', 'roblox', 'GDD Roblox menyebut lobi, menu utama, atau layar judul. Defaultnya tidak ada; pastikan pengguna memintanya.', lobbyLines[0]);
  }
  if (!/satu pemain|solo\b|sendiri/i.test(visibleText)) {
    add('warning', 'roblox', 'Belum ada bukti "satu pemain cukup". Jelaskan bahwa game berjalan tanpa pemain kedua.');
  }
}

// Kata pengisi dan bentuk terjemahan
const filler = [
  ['hal ini', 'Ganti dengan "ini".'],
  ['yang mana', 'Ganti dengan "yang".'],
  ['dimana', 'Ganti dengan "di mana" atau "saat".'],
  ['merupakan', 'Ganti dengan "adalah" atau tulis langsung "X: Y".'],
  ['terdapat', 'Ganti dengan "ada".'],
  ['dilakukan oleh', 'Pakai kalimat aktif.'],
  ['secara umum', 'Hapus atau ganti dengan "biasanya".'],
  ['sesuai kebutuhan', 'Putuskan sekarang; jangan "sesuai kebutuhan".'],
  ['para pemain', 'Pakai "pemain".'],
  ['diharapkan', 'Putuskan; jangan "diharapkan".'],
  ['nantinya', 'Hapus.'],
  ['dikarenakan', 'Ganti dengan "karena".'],
  ['adanya', 'Hapus atau ganti dengan "ada".'],
];
for (const [phrase, advice] of filler) {
  const hits = linesMatching(phrase);
  if (hits.length) {
    add('warning', 'gaya', `"${phrase}" ${hits.length}× (baris ${hits.slice(0, 5).join(', ')}). ${advice}`, hits[0]);
  }
}

// Klaim tanpa aturan
const claims = ['seru', 'menegangkan', 'unik', 'inovatif', 'epik', 'imersif', 'immersive', 'mendalam', 'tak terlupakan'];
for (const claim of claims) {
  const hits = linesMatching(claim);
  if (hits.length) {
    add('warning', 'klaim', `"${claim}" ${hits.length}× (baris ${hits.slice(0, 5).join(', ')}). Ganti dengan aturan atau angka yang membuktikannya.`, hits[0]);
  }
}

// Waktu sekarang, bukan "akan"
const future = [...visibleText.matchAll(/\bakan\b/gi)];
if (future.length > 5) {
  add('warning', 'waktu', `"akan" muncul ${future.length}×. Untuk aturan yang berlaku sekarang, pakai waktu sekarang.`);
}

// Alamat pemain
const anda = [...visibleText.matchAll(/\banda\b/gi)].length;
const kamu = [...visibleText.matchAll(/\bkamu\b/gi)].length;
if (anda && kamu) add('warning', 'alamat', `"anda" dan "kamu" bercampur (${anda}× dan ${kamu}×). Pilih satu untuk satu pembaca.`);
else if (anda) add('warning', 'alamat', `"anda" muncul ${anda}×. Di badan GDD pakai "pemain"; "anda" hanya untuk kutipan teks layar formal.`);
const player = [...visibleText.matchAll(/\bplayers?\b/gi)].length;
if (player) add('warning', 'alamat', `"player" muncul ${player}×. Di prosa pakai "pemain"; pertahankan hanya di nama sistem atau kutipan.`);

// Bagian kosong atau terlalu pendek
const sections = [...noComments.matchAll(/<section\b[^>]*>([\s\S]*?)<\/section>/gi)];
for (const match of sections) {
  const body = match[1].replace(/<(script|style|code|pre)\b[^>]*>[\s\S]*?<\/\1>/gi, blank);
  const text = [...body.replace(/<[^>]+>/g, ' ').split(/\r?\n/)].map(decode).join(' ');
  const count = text.split(/\s+/).filter(token => /[\p{L}\p{N}]/u.test(token)).length;
  const title = /<h[1-3]\b[^>]*>([\s\S]*?)<\/h[1-3]>/i.exec(match[1])?.[1];
  const name = title ? visibleLine(title) : '(tanpa judul)';
  if (count < 12) {
    add('warning', 'bagian', `Bagian "${name}" baru ${count} kata. Isi atau hapus bagiannya.`, lineOfIn(noComments, match.index));
  }
}

// Tabel tanpa kepala
const tables = [...noComments.matchAll(/<table\b[^>]*>([\s\S]*?)<\/table>/gi)];
for (const match of tables) {
  if (!/<th\b/i.test(match[1])) {
    add('warning', 'tabel', 'Ada tabel tanpa <th>. Beri kepala kolom supaya satuannya jelas.', lineOfIn(noComments, match.index));
  }
}

// Ringkasan
const errors = issues.filter(issue => issue.level === 'error');
const warnings = issues.filter(issue => issue.level === 'warning');
const result = {
  file: path.relative(process.cwd(), path.resolve(file)),
  lang: lang ?? null,
  words: words.length,
  sections: sections.length,
  tables: tables.length,
  errors,
  warnings,
};

if (asJson) {
  console.log(JSON.stringify(result, null, 2));
} else {
  console.log(`GDD · ${result.file}`);
  console.log(`Kata: ${result.words} · Bagian: ${result.sections} · Tabel: ${result.tables}`);
  if (!errors.length && !warnings.length) {
    console.log('Lulus pemeriksaan mekanis. Gerbang mutu di SKILL.md tetap harus dibaca.');
  }
  if (errors.length) {
    console.log(`\nERROR (${errors.length})`);
    for (const issue of errors) console.log(`  × ${issue.line ? `baris ${issue.line} · ` : ''}${issue.message}`);
  }
  if (warnings.length) {
    console.log(`\nPERINGATAN (${warnings.length})`);
    for (const issue of warnings) console.log(`  ! ${issue.line ? `baris ${issue.line} · ` : ''}${issue.message}`);
  }
}

process.exitCode = errors.length ? 1 : 0;
