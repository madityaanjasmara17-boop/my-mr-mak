#!/usr/bin/env node
// Flags image prompts that are too long or full of style words.
// Usage: node check-prompts.mjs <file.md> [--max-words 25] [--warn]
//        node check-prompts.mjs --text "gadis penyihir, rambut putih"
// Exit code 1 when an item breaks the rule, unless --warn is given.
import { readFile } from 'node:fs/promises';

const STYLE = [
  'masterpiece', 'best quality', 'ultra detailed', 'highly detailed',
  'extremely detailed', 'hyper detailed', 'hyperdetailed', 'intricate details',
  '8k', '4k', 'uhd', 'hdr', 'photorealistic', 'hyperrealistic',
  'photo-realistic', 'cinematic lighting', 'cinematic', 'dramatic lighting',
  'volumetric light', 'volumetric lighting', 'rim light', 'rim lighting',
  'subsurface scattering', 'octane render', 'unreal engine', 'artstation',
  'deviantart', 'pixiv', 'trending on artstation', 'depth of field', 'bokeh',
  '85mm', '50mm', '35mm', 'lens', 'sharp focus', 'award-winning',
  'award winning', 'studio lighting', 'soft lighting', 'colour grading',
  'color grading', 'film grain', 'rule of thirds', 'beautiful', 'gorgeous',
  'stunning', 'epic', 'elegant', 'delicate', 'negative prompt',
  'no bad anatomy', 'no extra fingers', 'no ugly',
];

const args = process.argv.slice(2);
const maxIndex = args.indexOf('--max-words');
const maxWords = maxIndex >= 0 ? Number(args[maxIndex + 1]) : 25;
if (!Number.isFinite(maxWords) || maxWords < 5) {
  console.error('--max-words needs a number of at least 5.');
  process.exit(2);
}
const warnOnly = args.includes('--warn');
const textIndex = args.indexOf('--text');
const fileArg = args.find((arg, i) =>
  !arg.startsWith('--')
  && (maxIndex < 0 || i !== maxIndex + 1)
  && (textIndex < 0 || i !== textIndex + 1));

let source;
let input;
if (textIndex >= 0) {
  if (!args[textIndex + 1]) {
    console.error('--text needs a prompt.');
    process.exit(2);
  }
  source = 'text';
  input = args[textIndex + 1];
} else if (!fileArg || fileArg === '-') {
  source = 'stdin';
  input = await new Promise((resolve, reject) => {
    let data = '';
    process.stdin.setEncoding('utf8');
    process.stdin.on('data', (chunk) => { data += chunk; });
    process.stdin.on('end', () => resolve(data));
    process.stdin.on('error', reject);
  });
} else {
  source = fileArg;
  input = await readFile(fileArg, 'utf8');
}

// A prompt item starts with "Image 3:", "Gambar 2:", "Model 1:" or "Prompt:".
// In a plain text file every non-empty line is treated as its own prompt.
const itemPattern = /^\s*(?:image|gambar|model|prompt|gambar\s+\d+)\s*\d*\s*[:.\-—]/i;
const skipPattern = /^\s*(?:#|```|>|\||[-*]\s|<!--|!\[)/;
const lines = input.split(/\r?\n/);
const items = [];
for (const line of lines) {
  const trimmed = line.trim();
  if (!trimmed) continue;
  if (itemPattern.test(trimmed)) {
    items.push(trimmed.replace(itemPattern, '').trim());
    continue;
  }
  if (skipPattern.test(trimmed)) continue;
  if (/^\*\*(?:model|resolution|aspect|reference|rule|negatives)\b/i.test(trimmed)) continue;
  if (textIndex >= 0) items.push(trimmed);
  else if (source === 'stdin') items.push(trimmed);
}
if (!items.length) {
  console.log('No prompts found. Start each item with "Image 1:", "Gambar 1:" or "Prompt:".');
  process.exit(0);
}

const countWords = (value) => value
  .replace(/[^\p{L}\p{N}\s'’-]/gu, ' ')
  .split(/\s+/)
  .filter(Boolean).length;

let failed = 0;
items.forEach((item, index) => {
  const words = countWords(item);
  const lower = ` ${item.toLowerCase()} `;
  const hits = STYLE.filter((word) => lower.includes(word));
  const problems = [];
  if (words > maxWords) problems.push(`${words} words (max ${maxWords})`);
  if (hits.length) problems.push(`style words: ${hits.join(', ')}`);
  const label = `item ${index + 1}: ${item.length > 72 ? `${item.slice(0, 69)}…` : item}`;
  if (problems.length) {
    failed++;
    console.log(`FAIL  ${label}\n      ${problems.join(', ')}`);
  } else {
    console.log(`ok    item ${index + 1} (${words} words)`);
  }
});

const total = items.length === 1 ? '1 prompt' : `${items.length} prompts`;
const verdict = failed
  ? `${failed} of ${total} need trimming.`
  : `${total} within ${maxWords} words, no style words.`;
if (failed) {
  console.log(verdict);
  if (!warnOnly) process.exitCode = 1;
} else {
  console.log(verdict);
}
