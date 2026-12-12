#!/usr/bin/env node
// UI slop audit: flags the tells of generic AI-made interfaces in HTML, CSS and
// component files. Usage: node slop-audit.mjs <file-or-folder> [...] [--json]
// Exit code 1 when any FAIL is found. No dependencies.
import { readdir, readFile, stat } from 'node:fs/promises';
import path from 'node:path';

const MARKUP = new Set(['.html', '.htm', '.jsx', '.tsx', '.vue', '.svelte', '.astro']);
const STYLE = new Set(['.css', '.scss', '.sass', '.less']);
const SCRIPT = new Set(['.js', '.mjs', '.ts']);
const SKIP_DIRS = new Set(['node_modules', '.git', 'dist', 'build', '.next', 'out', 'coverage', 'vendor']);

const args = process.argv.slice(2);
const asJson = args.includes('--json');
const targets = args.filter(a => !a.startsWith('--'));
if (!targets.length) {
  console.error('Usage: node slop-audit.mjs <file-or-folder> [...] [--json]');
  process.exit(2);
}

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
  const ext = path.extname(target).toLowerCase();
  if (/\.min\.(js|css)$/i.test(target)) return;
  if (MARKUP.has(ext) || STYLE.has(ext) || SCRIPT.has(ext)) out.push(target);
}

// ---------- colour helpers ----------
function hexToRgb(hex) {
  let h = hex.replace('#', '');
  if (h.length === 3 || h.length === 4) h = h.slice(0, 3).split('').map(c => c + c).join('');
  if (h.length === 8) h = h.slice(0, 6);
  if (h.length !== 6) return null;
  return [0, 2, 4].map(i => parseInt(h.slice(i, i + 2), 16));
}
function rgbToHsl([r, g, b]) {
  r /= 255; g /= 255; b /= 255;
  const max = Math.max(r, g, b), min = Math.min(r, g, b), l = (max + min) / 2;
  if (max === min) return [0, 0, l];
  const d = max - min, s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
  let h = max === r ? (g - b) / d + (g < b ? 6 : 0) : max === g ? (b - r) / d + 2 : (r - g) / d + 4;
  return [h * 60, s, l];
}
// Returns [{hsl:[h,s,l], text}] for every colour literal found in a string.
function colours(text) {
  const found = [];
  for (const m of text.matchAll(/#[0-9a-f]{3,8}\b/gi)) {
    const rgb = hexToRgb(m[0]); if (rgb) found.push({ hsl: rgbToHsl(rgb), text: m[0] });
  }
  for (const m of text.matchAll(/rgba?\(\s*(\d{1,3})[\s,]+(\d{1,3})[\s,]+(\d{1,3})/gi)) {
    found.push({ hsl: rgbToHsl([+m[1], +m[2], +m[3]]), text: m[0] });
  }
  for (const m of text.matchAll(/hsla?\(\s*([\d.]+)(?:deg)?[\s,]+([\d.]+)%[\s,]+([\d.]+)%/gi)) {
    found.push({ hsl: [+m[1] % 360, +m[2] / 100, +m[3] / 100], text: m[0] });
  }
  for (const m of text.matchAll(/oklch\(\s*([\d.]+%?)\s+([\d.]+)\s+([\d.]+)/gi)) {
    const L = m[1].endsWith('%') ? parseFloat(m[1]) / 100 : +m[1], C = +m[2], H = +m[3];
    // OKLCH hues differ from HSL: indigo-to-fuchsia sits near 265-330. Only the
    // purple test uses OKLCH; the hue -1 keeps it out of the HSL-based tests.
    found.push({ hsl: [-1, 0, L], text: m[0], okPurple: C > 0.08 && H >= 265 && H <= 330 });
  }
  return found;
}
const isPurple = c => c.okPurple || (c.hsl[0] >= 236 && c.hsl[0] <= 300 && c.hsl[1] >= 0.35 && c.hsl[2] >= 0.2 && c.hsl[2] <= 0.85);
const isCream = c => c.hsl[0] >= 25 && c.hsl[0] <= 55 && c.hsl[1] >= 0.15 && c.hsl[1] <= 0.75 && c.hsl[2] >= 0.88 && c.hsl[2] < 0.985;
const isTerracotta = c => c.hsl[0] >= 5 && c.hsl[0] <= 28 && c.hsl[1] >= 0.4 && c.hsl[2] >= 0.35 && c.hsl[2] <= 0.62;

// ---------- vocab ----------
const DEFAULT_FONTS = new Set(['inter', 'roboto', 'arial', 'helvetica', 'helvetica neue', 'open sans', 'poppins', 'montserrat', 'lato', 'noto sans', 'segoe ui', 'system-ui', '-apple-system', 'blinkmacsystemfont', 'ui-sans-serif', 'ui-serif', 'ui-monospace', 'sans-serif', 'serif', 'monospace', 'cursive', 'emoji', 'apple color emoji', 'segoe ui emoji', 'segoe ui symbol', 'noto color emoji', 'inherit', 'initial', 'var', 'times new roman', 'times', 'courier new', 'menlo', 'consolas', 'monaco', 'sf mono', 'liberation mono', 'geist', 'geist sans', 'geist mono']);
const GENERIC = new Set(['sans-serif', 'serif', 'monospace', 'system-ui', '-apple-system', 'blinkmacsystemfont', 'ui-sans-serif', 'ui-serif', 'ui-monospace', 'cursive', 'emoji', 'inherit', 'initial', 'var', 'apple color emoji', 'segoe ui emoji', 'segoe ui symbol', 'noto color emoji']);
const DEFAULT_SERIFS = ['instrument serif', 'fraunces', 'playfair display', 'dm serif display', 'dm serif text', 'newsreader', 'cormorant', 'cormorant garamond', 'eb garamond', 'libre baskerville', 'lora', 'crimson pro', 'crimson text'];
const BUZZ = /\b(unlock(s|ing)? (the|your)|elevate (your|the)|seamless(ly)?|supercharge|revolutioni[sz]e|empower(s|ing)? (you|your|teams)|next[- ]gen(eration)?|harness the power|game[- ]chang(er|ing)|cutting[- ]edge|world[- ]class|best[- ]in[- ]class|industry[- ]leading|state[- ]of[- ]the[- ]art|to the next level|unleash|effortless(ly)?|in today's (fast[- ]paced|digital)|transform the way)\b/i;
const EMOJI_EXTRA = new Set([...'✨⚡✅❌⭐❤✔☀☕⏱⌛✏✈⚙☁⚠'].map(c => c.codePointAt(0)));
const hasEmoji = line => [...line].some(ch => { const cp = ch.codePointAt(0); return (cp >= 0x1f300 && cp <= 0x1faff) || EMOJI_EXTRA.has(cp); });

function overshootEasing(line) {
  for (const m of line.matchAll(/cubic-bezier\(\s*([-\d.]+)\s*,\s*([-\d.]+)\s*,\s*([-\d.]+)\s*,\s*([-\d.]+)\s*\)/g)) {
    const y1 = +m[2], y2 = +m[4];
    if (y1 > 1 || y2 > 1 || y1 < 0 || y2 < 0) return true;
  }
  return false;
}

function hasNestedCards(html) {
  const stack = [];
  const re = /<(\/?)div\b[^>]*>/gi;
  let m;
  while ((m = re.exec(html))) {
    const tag = m[0];
    if (m[1]) { stack.pop(); continue; }
    const isCard = /\bclass\s*=\s*["'][^"']*\bcard\b/i.test(tag);
    if (isCard && stack.some(Boolean)) return true;
    stack.push(isCard);
    if (/\/>$/.test(tag)) stack.pop();
  }
  return false;
}

// ---------- audit ----------
const files = [];
for (const t of targets) await collect(path.resolve(t), files);
if (!files.length) { console.error('No HTML, CSS or component files found.'); process.exit(2); }

const findings = [];
const add = (level, rule, where, detail) => findings.push({ level, rule, where, detail });
const all = { text: '', fonts: new Set(), hex: new Set(), sizes: new Set(), radii: new Set(), vars: 0, decls: 0 };
const counts = { emoji: 0, buzz: 0, center: 0, roundedBig: 0, roundedAll: 0, glass: 0, infinite: 0, threeGrid: 0, bigShadow: 0 };

for (const file of files) {
  const rel = path.relative(process.cwd(), file) || file;
  const ext = path.extname(file).toLowerCase();
  const text = await readFile(file, 'utf8');
  const copyFile = MARKUP.has(ext) || SCRIPT.has(ext);
  all.text += '\n' + text;
  const lines = text.split(/\r?\n/);
  const firstHit = {};
  const hit = (rule, i, level, detail) => {
    const line = lines[i] || '';
    // A deliberate choice can be waived in place with `slop-ignore: <rule>` or
    // `data-slop-ignore="<rule>"`; the delivery must still explain it.
    if (/slop-ignore/i.test(line) && new RegExp(`slop-ignore[^\\n]*\\b${rule}\\b`, 'i').test(line)) return;
    if (firstHit[rule] !== undefined && firstHit[rule] >= 3) return; // max 3 lines per rule per file
    firstHit[rule] = (firstHit[rule] || 0) + 1;
    add(level, rule, `${rel}:${i + 1}`, detail);
  };

  lines.forEach((line, i) => {
    const short = line.trim().slice(0, 110);
    if (/lorem ipsum|dolor sit amet/i.test(line)) hit('placeholder-text', i, 'FAIL', short);
    if (/\b(from|via|to)-(indigo|violet|purple|fuchsia)-\d{2,3}\b/.test(line)) hit('purple-gradient', i, 'FAIL', short);
    if (/(linear|radial|conic)-gradient/i.test(line) && colours(line).some(isPurple)) hit('purple-gradient', i, 'FAIL', short);
    if (/background-clip:\s*text|bg-clip-text/i.test(line)) hit('gradient-text', i, 'FAIL', short);
    if (/shadow-2xl|box-shadow:[^;]*\b([4-9]\d|\d{3,})px/i.test(line)) { counts.bigShadow++; hit('big-shadow', i, 'WARN', short); }
    if (copyFile && BUZZ.test(line)) { counts.buzz++; hit('buzzword-copy', i, 'WARN', short); }
    if (copyFile && /\bwelcome to\b/i.test(line)) hit('welcome-headline', i, 'WARN', short);
    if (copyFile && hasEmoji(line)) { counts.emoji++; hit('emoji-icons', i, 'WARN', short); }
    if (/text-align:\s*center|\btext-center\b/.test(line)) counts.center += (line.match(/text-align:\s*center|\btext-center\b/g) || []).length;
    counts.roundedBig += (line.match(/\brounded-(2xl|3xl|\[(2\d|[3-9]\d)px\])/g) || []).length;
    counts.roundedAll += (line.match(/\brounded(-[a-z0-9[\]]+)?\b/g) || []).length;
    counts.glass += (line.match(/backdrop-filter|backdrop-blur/g) || []).length;
    counts.infinite += (line.match(/animation[^;"]*infinite|\banimate-(pulse|bounce|ping)\b/g) || []).length;
    if (/grid-cols-3\b|repeat\(\s*3\s*,/.test(line)) counts.threeGrid++;

    // Hard interaction and motion rules.
    if (/transition\s*:\s*all\b|transition-all\b/i.test(line)) hit('transition-all', i, 'FAIL', short);
    if (/user-scalable\s*=\s*no|maximum-scale\s*=\s*1(?:\D|$)/i.test(line)) hit('mobile-zoom-disabled', i, 'FAIL', short);
    if (/\b100vw\b|overflow-x\s*:\s*hidden/i.test(line)) hit('viewport-overflow', i, 'WARN', short);
    if (/animation[^;]*\b(?:pulse|ping)\b|animate-pulse\b/i.test(line)) hit('pulsing-dot', i, 'WARN', short);
    if (/animation[^;]*\bblink\b|animate-blink|caret-blink/i.test(line)) hit('blinking-cursor', i, 'WARN', short);
    if (/<marquee|animation[^;]*marquee|animate-marquee/i.test(line)) hit('marquee', i, 'WARN', short);
    if (/animate-bounce|animation[^;]*\bbounce\b/i.test(line) || overshootEasing(line)) hit('bounce-easing', i, 'WARN', short);

    // Newer visual tells.
    if (/border-left\s*:\s*[3-9]px|border-l-[3-9]\b/i.test(line)) hit('side-tab', i, 'WARN', short);
    if (/box-shadow\s*:\s*[1-9]\d?px\s+[1-9]\d?px\s+0(?:\s|;|,)/i.test(line) || /shadow-\[[1-9]\d?px_[1-9]\d?px_0/.test(line)) hit('hard-offset-shadow', i, 'WARN', short);
    if (/radial-gradient\(/i.test(line)) hit('radial-halo', i, 'WARN', short);
    if (/repeating-(?:linear|radial)-gradient\(/i.test(line)) hit('repeating-stripes', i, 'WARN', short);
    if (/text-align\s*:\s*justify|text-justify\b/i.test(line)) hit('justified-text', i, 'WARN', short);
    if (/font-size\s*:\s*(?:[0-9](?:\.\d+)?|10(?:\.\d+)?)px|font-size\s*:\s*0\.[0-6]\d*rem|text-\[(?:[0-9]|10)px\]/i.test(line)) hit('tiny-text', i, 'WARN', short);
    if (/text-transform\s*:\s*uppercase/i.test(line) && /letter-spacing\s*:\s*0\.(?:0[5-9]|[1-9])/i.test(line)) hit('tracked-caps', i, 'WARN', short);
    if (/\buppercase\b/.test(line) && /\btracking-(?:wide|wider|widest)\b/.test(line)) hit('tracked-caps', i, 'WARN', short);
  });

  // fonts
  for (const m of text.matchAll(/font-family\s*:\s*([^;}"\n]+)/gi)) m[1].split(',').forEach(f => all.fonts.add(f.trim().replace(/^['"]|['"]$/g, '').toLowerCase()));
  for (const m of text.matchAll(/fonts\.googleapis\.com\/css2?\?([^"'\s)]+)/gi)) for (const fam of m[1].matchAll(/family=([^&:]+)/g)) all.fonts.add(decodeURIComponent(fam[1]).replace(/\+/g, ' ').toLowerCase());
  for (const m of text.matchAll(/font-\['?([^'\]]+)'?\]/g)) all.fonts.add(m[1].replace(/_/g, ' ').toLowerCase());
  for (const m of text.matchAll(/fontFamily\s*:\s*\{([\s\S]*?)\}/g)) for (const f of m[1].matchAll(/['"]([^'"]+)['"]/g)) all.fonts.add(f[1].toLowerCase());
  // token sprawl
  for (const m of text.matchAll(/#[0-9a-f]{3,8}\b/gi)) { const rgb = hexToRgb(m[0]); if (rgb) all.hex.add(rgb.join(',')); }
  for (const m of text.matchAll(/font-size\s*:\s*([\d.]+(px|rem|em))/gi)) all.sizes.add(m[1]);
  for (const m of text.matchAll(/\btext-\[([\d.]+(px|rem))\]/g)) all.sizes.add(m[1]);
  for (const m of text.matchAll(/border-radius\s*:\s*([^;}\n]+)/gi)) all.radii.add(m[1].trim());
  all.vars += (text.match(/--[a-z0-9-]+\s*:/gi) || []).length;
  all.decls += (text.match(/[a-z-]+\s*:\s*[^;{}]+;/gi) || []).length;

  // File-level markup checks.
  if (MARKUP.has(ext)) {
    const images = text.match(/<img\b[^>]*>/gi) || [];
    const missingAlt = images.filter(tag => !/\balt\s*=/.test(tag));
    if (missingAlt.length) add('FAIL', 'img-no-alt', rel, `${missingAlt.length} image(s) without alt text.`);
    if (/<div\b[^>]*(?:onClick|@click|on:click)/i.test(text)) add('WARN', 'div-click', rel, 'A div is used as a clickable control; use a button or a link.');
    if (/class=["'][^"']*\b(?:eyebrow|kicker|overline|pretitle|section-label|hero-label)\b[^"']*["']/i.test(text)) add('WARN', 'eyebrow-label', rel, 'Eyebrow/kicker label class found; remove it or put the words into the heading.');
    if (/<(?:span|div|p)[^>]*class=["'][^"']*(?:badge|pill|chip|tag)[^"']*["'][^>]*>[^<]{1,60}<\/[^>]+>\s*<h1\b/i.test(text)) add('WARN', 'badge-above-headline', rel, 'Badge or pill above the h1; remove it or merge the information into the headline.');
    if (/class=["'][^"']*\b(?:section-number|section-index|numbered|step-index)\b[^"']*["']/i.test(text) || /<span[^>]*>\s*0[1-9]\s*<\/span>\s*<h[1-3]\b/i.test(text)) add('WARN', 'numbered-labels', rel, 'Numbered section labels found; keep numbering only for a real sequence.');
    if ((/\.html?$/i.test(file) || /\.htm$/i.test(file)) && hasNestedCards(text)) add('WARN', 'nested-cards', rel, 'A card is nested inside another card; flatten with space, typography or a divider.');
  }

  if (copyFile) {
    const emDashes = (text.match(/—/g) || []).length;
    if (emDashes > 4) add('WARN', 'em-dash-overuse', rel, `${emDashes} em dashes in copy; use full stops and vary punctuation.`);
    if (/\bnot (?:just |only )?an? [a-z][a-z -]{2,30}[.,]?\s*(?:a|an|the|it'?s|but)\s/i.test(text)) add('WARN', 'forced-contrast', rel, 'Forced-contrast slogan pattern ("Not a X. A Y."); explain the distinction instead.');
    if (/\btheater\b/i.test(text)) add('WARN', 'theater-copy', rel, 'Calling something "theater" replaces an explanation; name what is wrong.');
    if (/\btrusted by\b|\bas seen (?:in|on)\b|\b\d+(?:\.\d+)?x\b|\b\d{1,3}% (?:of|faster|more)\b|\b\d+[kKmM]\+? (?:users|customers|teams)\b/i.test(text)) add('WARN', 'unverified-proof', rel, 'Metric, logo or testimonial claim found; verify it is real material, not invented.');
  }
}

const T = all.text;
const named = [...all.fonts].filter(f => f && !GENERIC.has(f) && !f.startsWith('var('));
const hasStyles = /<style|\.css|className=|class=|style=/.test(T) || files.some(f => STYLE.has(path.extname(f).toLowerCase()));
if (!all.fonts.size && hasStyles) add('FAIL', 'no-font', '(all files)', 'No font-family declared - the browser default is not a design choice.');
else if (named.length && named.every(f => DEFAULT_FONTS.has(f))) add('WARN', 'default-fonts', '(all files)', `Only default fonts: ${named.join(', ')}. Pick a face for the feeling (references/directions.md).`);

const cols = colours(T);
const serif = named.find(f => DEFAULT_SERIFS.includes(f));
if (cols.some(isCream) && serif) add('WARN', 'cream-serif-default', '(all files)', `Cream background + ${serif}${cols.some(isTerracotta) ? ' + terracotta' : ''}: the newer "tasteful AI" default. Keep only if the brief chose it.`);

if (/color\s*:\s*(#000\b|#000000\b|black\b|rgb\(0,\s*0,\s*0\))/i.test(T) && /background(-color)?\s*:\s*(#fff\b|#ffffff\b|white\b)/i.test(T)) add('WARN', 'pure-black-on-white', '(all files)', 'Pure #000 on #fff - use a near-black ink and an off-white or tinted surface.');
if (/\btext-black\b/.test(T) && /\bbg-white\b/.test(T)) add('WARN', 'pure-black-on-white', '(all files)', 'text-black on bg-white - use a near-black ink.');

const interactive = /<button|<a\s|<input|<select|<textarea|onClick|@click|on:click/i.test(T);
const hasFocus = /:focus-visible|focus-visible:|:focus\b|\bfocus:/.test(T);
if (interactive && !hasFocus) add('FAIL', 'no-focus-style', '(all files)', `Interactive elements but no focus style${/outline:\s*(none|0)|outline-none/.test(T) ? ' (and outlines are removed)' : ''}. Add :focus-visible rings.`);
const moves = /transition|animation\s*:|@keyframes|\banimate-/.test(T);
if (moves && !/prefers-reduced-motion|motion-reduce|motion-safe/.test(T)) add('FAIL', 'no-reduced-motion', '(all files)', 'Motion without a prefers-reduced-motion fallback.');

if (all.hex.size > 18 && all.vars < 6) add('WARN', 'colour-sprawl', '(all files)', `${all.hex.size} distinct hex colours and almost no CSS variables - define tokens.`);
if (all.sizes.size > 10) add('WARN', 'type-scale-sprawl', '(all files)', `${all.sizes.size} distinct font sizes - use one modular scale (6-8 steps).`);
if (all.radii.size > 5) add('WARN', 'radius-sprawl', '(all files)', `${all.radii.size} distinct border-radius values - use one radius family.`);
if (all.decls > 60 && all.vars === 0) add('WARN', 'no-tokens', '(all files)', 'A sizeable stylesheet with no CSS custom properties.');
if (counts.roundedBig >= 8 && counts.roundedBig / Math.max(1, counts.roundedAll) > 0.6) add('WARN', 'big-radius-everywhere', '(all files)', `rounded-2xl/3xl on ${counts.roundedBig} elements - choose a radius family by direction.`);
if (counts.glass > 2) add('WARN', 'glass-everywhere', '(all files)', `${counts.glass} backdrop blurs - glass once, only over moving content.`);
if (counts.infinite > 2) add('WARN', 'endless-motion', '(all files)', `${counts.infinite} infinite animations - motion should signal state, not decorate.`);
if (counts.center >= 8) add('WARN', 'centered-everything', '(all files)', `${counts.center} centered text blocks - left-align reading text.`);
if (counts.threeGrid) add('INFO', 'three-card-grid', '(all files)', `${counts.threeGrid} three-column grid(s). Are these really three equal things? Consider a lead item, a list or a table.`);

// Cross-line visual checks that cannot be seen line by line.
for (const m of T.matchAll(/@keyframes\s+[\w-]+\s*\{(?:[^{}]|\{[^{}]*\})*\}/g)) {
  if (/\b(?:width|height|top|left|right|bottom|margin|padding)\s*:/i.test(m[0])) {
    add('WARN', 'animate-layout', '(all files)', 'A @keyframes block animates a layout property; animate transform and opacity instead.');
    break;
  }
}
if (/border(?:-width)?\s*:\s*1px/i.test(T) && /box-shadow\s*:[^;{}]*\b(?:2[4-9]|[3-9]\d|\d{3,})px/i.test(T)) add('WARN', 'hairline-wide-shadow', '(all files)', 'A hairline border and a wide shadow both define a surface; choose one depth language.');
if (/background-size\s*:\s*\d+px\s+\d+px/i.test(T) && /(?:repeating-)?linear-gradient\(/i.test(T)) add('WARN', 'grid-background', '(all files)', 'A gradient grid background adds lines without helping the task; keep grids for canvases and maps.');
if (/max-width\s*:\s*(?:8[1-9]|9\d|\d{3,})ch/i.test(T)) add('WARN', 'line-length', '(all files)', 'A text measure above 80ch; use 55-75ch for reading text.');
if (/(?:^|\})\s*(?:p|body|li)\b[^{}]*\{[^}]*text-transform\s*:\s*uppercase/i.test(T)) add('WARN', 'all-caps-body', '(all files)', 'Body text in all caps is tiring to read; use sentence case.');

const order = { FAIL: 0, WARN: 1, INFO: 2 };
findings.sort((a, b) => order[a.level] - order[b.level]);
const tally = { FAIL: 0, WARN: 0, INFO: 0 };
findings.forEach(f => tally[f.level]++);

if (asJson) console.log(JSON.stringify({ files: files.length, fonts: named, tally, findings }, null, 2));
else {
  console.log(`UI slop audit - ${files.length} file(s); fonts: ${named.join(', ') || 'none'}`);
  for (const f of findings) console.log(`${f.level.padEnd(5)} ${f.rule.padEnd(24)} ${f.where}  ${f.detail}`);
  console.log(`\nResult: ${tally.FAIL} FAIL, ${tally.WARN} WARN, ${tally.INFO} INFO${tally.FAIL ? ' - fix every FAIL' : ''}. A clean audit is necessary, not sufficient: render it and critique the screenshot (references/critique.md).`);
}
process.exitCode = tally.FAIL ? 1 : 0;
