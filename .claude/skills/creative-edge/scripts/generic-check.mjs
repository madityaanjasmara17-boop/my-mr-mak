#!/usr/bin/env node
// Generic check: flags the words and gaps of generic, boring creative work in
// GDDs, pitches, copy and plans (English and Indonesian). With --gdd it also
// checks the Differentiator section of creative-edge: reference, pembeda
// sentence, five-F scores, where it appears and the clone-distance table
// (at least 4 of 8 axes different, at least 2 of them core rules).
//
//   node generic-check.mjs <file-or-folder> [...] [--gdd] [--json]
//
// Exit code 1 when any FAIL is found. No dependencies.
// Lines inside code blocks, and sections titled "Banned defaults", "Not chosen",
// "Reference DNA", "Dilarang" or "Tidak dipilih", are skipped for phrase checks (they quote the
// defaults on purpose). A line with "creative-edge: ignore" is skipped too.
import { readdir, readFile, stat } from 'node:fs/promises';
import path from 'node:path';

const TEXT = new Set(['.md', '.markdown', '.txt', '.html', '.htm']);
const SKIP_DIRS = new Set(['node_modules', '.git', 'dist', 'build', 'visuals', '3d', 'assets']);

const args = process.argv.slice(2);
const asJson = args.includes('--json');
const gddMode = args.includes('--gdd');
const targets = args.filter(a => !a.startsWith('--'));
if (!targets.length) {
  console.error('Usage: node generic-check.mjs <file-or-folder> [...] [--gdd] [--json]');
  process.exit(2);
}

// ---------- phrase rules ----------
// [severity, label, regex]
const PHRASES = [
  ['FAIL', 'buzzword copy', /\b(unlock (your|the)|elevate|seamless(ly)?|supercharge|revolutioni[sz]e|empower(ing)?|next[- ]gen(eration)?|take (your|it) .{0,20}to the next level|discover the magic|game[- ]changer|cutting[- ]edge)\b/i],
  ['FAIL', 'generic praise instead of a design', /\b(fun and engaging|engaging gameplay|immersive (world|experience|gameplay)|endless (fun|replayability)|unique gameplay|fun for (all|everyone)|exciting adventure|thrilling experience|addictive gameplay|stunning visuals)\b/i],
  ['FAIL', 'generic praise instead of a design (ID)', /\b(seru dan menantang|menantang dan seru|gameplay (yang )?unik|pengalaman (yang )?(seru|imersif|tak terlupakan)|grafis (yang )?(memukau|menakjubkan)|petualangan seru|sangat seru|bikin ketagihan|cocok untuk semua umur)\b/i],
  ['FAIL', 'placeholder text', /\b(lorem ipsum|feature (one|two|1|2)|todo:|tbd\b|placeholder|nama game di sini|\[game name\])/i],
  ['WARN', 'generic title word', /\b(shadow realm|epic quest|ultimate (adventure|battle|simulator)|mystic (lands?|realm)|legends of|rise of the|chronicles of|infinity (quest|realm)|neon (city|nexus)|nexus)\b/i],
  ['WARN', 'default loop with no twist named', /\b(collect (coins|gems) (to|and) (buy|unlock|upgrade)|kumpulkan (koin|coin|uang) (untuk|lalu) (beli|membeli|upgrade)|rebirth (system|untuk))\b/i],
  ['WARN', 'generic goal', /\b(become the (strongest|best|ultimate)|jadi(lah)? (yang )?(terkuat|terbaik)|defeat the (evil|dark) (lord|king|boss))\b/i],
  ['WARN', 'generic setting with no detail', /\b(a |the )?(mysterious|dark|abandoned|haunted) (world|forest|mansion|house|land)\b|\b(dunia|hutan|rumah) (misterius|gelap|terbengkalai|angker)\b/i],
  ['WARN', 'generic store', /\b(2x coins|double coins|vip pass|starter pack)\b/i],
  ['WARN', 'feature list without tension', /\b(exploration, combat,? (and )?crafting|explore, fight,? (and )?build|eksplorasi, (pertarungan|combat),? (dan )?crafting)\b/i],
];

// ---------- helpers ----------
async function collect(target, out) {
  const info = await stat(target).catch(() => null);
  if (!info) { console.error(`Not found: ${target}`); return; }
  if (info.isDirectory()) {
    for (const entry of await readdir(target, { withFileTypes: true })) {
      if (entry.name.startsWith('.') || SKIP_DIRS.has(entry.name)) continue;
      await collect(path.join(target, entry.name), out);
    }
    return;
  }
  if (TEXT.has(path.extname(target).toLowerCase())) out.push(target);
}

const decode = s => s.replace(/&nbsp;/g, ' ').replace(/&amp;/g, '&').replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&quot;/g, '"').replace(/&#39;/g, "'").replace(/&middot;/g, '·');
const stripTags = s => decode(s.replace(/<[^>]*>/g, ' ')).replace(/\s+/g, ' ').trim();
const isHeading = (raw, html) => html ? /<h[1-6][\s>]/i.test(raw) : /^\s{0,3}#{1,6}\s/.test(raw);
const SKIP_SECTION = /banned|not chosen|dilarang|tidak dipilih|default list|reference dna|dna referensi/i;

function phraseFindings(raw, html) {
  const findings = [];
  const lines = raw.split(/\r?\n/);
  let inCode = false, skipSection = false, headingLevel = 0;
  lines.forEach((line, i) => {
    if (!html && /^\s*```/.test(line)) { inCode = !inCode; return; }
    if (html && /<(pre|code)[\s>]/i.test(line)) inCode = true;
    if (html && /<\/(pre|code)>/i.test(line)) { inCode = false; return; }
    if (inCode) return;
    if (isHeading(line, html)) {
      const level = html ? Number((line.match(/<h([1-6])/i) || [])[1] || 6) : (line.match(/^\s*(#+)/) || ['', '######'])[1].length;
      const text = html ? stripTags(line) : line.replace(/^\s*#+\s*/, '');
      if (SKIP_SECTION.test(text)) { skipSection = true; headingLevel = level; return; }
      if (skipSection && level <= headingLevel) skipSection = false;
    }
    if (skipSection || /creative-edge:\s*ignore/i.test(line)) return;
    const text = html ? stripTags(line) : line;
    if (!text) return;
    for (const [severity, label, re] of PHRASES) {
      for (const m of text.matchAll(new RegExp(re.source, re.flags + 'g'))) findings.push({ severity, line: i + 1, rule: label, match: m[0] });
    }
  });
  return findings;
}

// Table rows from Markdown pipes or HTML <tr>, as arrays of plain cells.
function tableRows(raw, html) {
  if (html) {
    return [...raw.matchAll(/<tr[\s\S]*?<\/tr>/gi)].map(([row]) => [...row.matchAll(/<t[dh][^>]*>([\s\S]*?)<\/t[dh]>/gi)].map(c => stripTags(c[1])));
  }
  return raw.split(/\r?\n/).filter(l => /^\s*\|/.test(l) && !/^\s*\|[\s:|-]+\|\s*$/.test(l))
    .map(l => l.trim().replace(/^\||\|$/g, '').split('|').map(c => c.trim()));
}

const AXES = [
  ['setting', /^setting|^latar/i, false],
  ['core verb', /^core verb|^kata kerja|^aksi utama/i, true],
  ['goal', /^goal|^tujuan/i, true],
  ['fail state', /^fail|^kalah|^kondisi kalah/i, true],
  ['progression', /^progres/i, true],
  ['signature mechanic', /^signature|^mekanik (khas|utama)/i, true],
  ['art direction', /^art|^gaya (visual|seni)/i, false],
  ['monetization', /^moneti[sz]|^toko|^store/i, false],
];
const YES = /^(yes|ya|beda|different|berbeda|✓|✔)/i;

function gddFindings(raw, html) {
  const findings = [];
  const text = html ? stripTags(raw) : raw;
  const need = (ok, rule, hint) => { if (!ok) findings.push({ severity: 'FAIL', line: 0, rule, match: hint }); };
  need(/differentiator|pembeda/i.test(text), 'missing Differentiator section', 'add the creative-edge Differentiator section after the pitch');
  need(/reference\s*:|referensi\s*:/i.test(text), 'missing reference', 'name the reference game(s), or "top games of <genre>"');
  const sentence = text.match(/pembeda\s*:\s*([^\n|]{12,})/i);
  need(sentence, 'missing pembeda sentence', 'write "Pembeda: <one sentence a player says to a friend>"');
  need(/fresh[\s\S]{0,40}felt[\s\S]{0,40}fit[\s\S]{0,40}feasible[\s\S]{0,40}fun/i.test(text), 'missing five-F scores', 'Five Fs: Fresh x/5 · Felt x/5 · Fit x/5 · Feasible x/5 · Fun x/5');
  need(/appears in|muncul di/i.test(text), 'missing "Appears in"', 'list where the pembeda appears (at least three places)');

  const fives = [...text.matchAll(/(fresh|felt|fit|feasible|fun)\s*(\d)\s*\/\s*5/gi)];
  for (const [, f, n] of fives) if (Number(n) < 3) findings.push({ severity: 'FAIL', line: 0, rule: 'pembeda scores under 3', match: `${f} ${n}/5` });

  const rows = tableRows(raw, html);
  const found = new Map();
  for (const cells of rows) {
    if (cells.length < 3) continue;
    const axis = AXES.find(([, re]) => re.test(cells[0]));
    if (axis && !found.has(axis[0])) found.set(axis[0], { core: axis[2], yes: YES.test(cells[cells.length - 1]) });
  }
  if (found.size < 6) {
    findings.push({ severity: 'FAIL', line: 0, rule: 'clone-distance table incomplete', match: `${found.size}/8 axes found (setting, core verb, goal, fail state, progression, signature mechanic, art direction, monetization)` });
  } else {
    const diff = [...found.values()].filter(a => a.yes).length;
    const core = [...found.values()].filter(a => a.yes && a.core).length;
    if (diff < 4 || core < 2) findings.push({ severity: 'FAIL', line: 0, rule: 'too close to the reference', match: `${diff}/${found.size} axes differ, ${core} core (needs >= 4 and >= 2 core)` });
    else findings.push({ severity: 'OK', line: 0, rule: 'clone distance', match: `${diff}/${found.size} axes differ, ${core} core rules` });
  }
  return findings;
}

// ---------- run ----------
const files = [];
for (const t of targets) await collect(t, files);
const report = [];
for (const file of files) {
  const raw = await readFile(file, 'utf8');
  const html = /\.html?$/i.test(file);
  const findings = phraseFindings(raw, html);
  if (gddMode) findings.push(...gddFindings(raw, html));
  report.push({ file, findings });
}

const fails = report.reduce((n, r) => n + r.findings.filter(f => f.severity === 'FAIL').length, 0);
const warns = report.reduce((n, r) => n + r.findings.filter(f => f.severity === 'WARN').length, 0);
if (asJson) console.log(JSON.stringify({ fails, warns, report }, null, 2));
else {
  for (const { file, findings } of report) {
    const shown = findings.filter(f => f.severity !== 'OK' || gddMode);
    console.log(`\n${file}${shown.length ? '' : '  - clean'}`);
    for (const f of shown) console.log(`  ${f.severity.padEnd(4)} ${f.line ? `L${f.line}`.padEnd(6) : '      '}${f.rule}: ${f.match}`);
  }
  console.log(`\n${files.length} file(s): ${fails} FAIL, ${warns} WARN. ${fails ? 'Fix every FAIL.' : 'No FAIL - now run the human tests in boredom-audit.md.'}`);
}
process.exitCode = fails ? 1 : 0;
