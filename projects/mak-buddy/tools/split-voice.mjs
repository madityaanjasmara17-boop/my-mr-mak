#!/usr/bin/env node
// Cuts one long recording (all template lines read in a row with a 2 s pause
// between them, for example from MiniMax Audio) into one file per line and
// links each file in character.json.
//
//   node tools/split-voice.mjs <full.mp3> --character vampire --lang id --keys greet-1,greet-2,...
//        [--from 15] [--to 15] the recording holds lines from..to-1 of --keys (0-based)
//        [--gap 1.8]          shortest silence, in seconds, that separates two lines
//
// Without --keys the keys come from characters/<id>/voice/minimax-script.json.
// Files go to voice/lines/ (id), voice/lines-en/ (en) or voice/lines-ja/ (ja) as
// <kind>-<n>.mp3; the line's audio / audio_en / audio_ja field points there.
//
// Any other character (a game NPC, a mascot, a narrator who is a character):
//   node tools/split-voice.mjs <full.mp3> --out assets/<game>/audio/voices/<character>
//        --script assets/<game>/audio/voices/minimax-script.json   (or --keys a,b,c)
// writes <out>/<key>.mp3 and links nothing.
import { spawnSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, renameSync, writeFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const ffmpeg = createRequire(import.meta.url)('ffmpeg-static');
const fail = message => { console.error(`split-voice: ${message}`); process.exit(1); };
const args = process.argv.slice(2), options = {}, positional = [];
for (let i = 0; i < args.length; i++) { if (args[i].startsWith('--')) options[args[i].slice(2)] = args[++i]; else positional.push(args[i]); }
const [source] = positional;
if (!source || !existsSync(source)) fail('usage: node tools/split-voice.mjs <full.mp3> --character <id> --lang id|en|ja [--keys a,b,c] [--from n]\n       or: node tools/split-voice.mjs <full.mp3> --out <dir> --script <minimax-script.json> | --keys a,b,c');
const out = options.out ? path.resolve(options.out) : '';
const id = String(options.character || '');
const charDir = path.join(root, 'characters', id);
const manifestFile = path.join(charDir, 'character.json');
if (!out && !existsSync(manifestFile)) fail(`character "${id}" not found (or pass --out <dir>)`);
const LANGS = { id: { field: '', dir: 'lines' }, en: { field: '_en', dir: 'lines-en' }, ja: { field: '_ja', dir: 'lines-ja' } };
const lang = out ? options.lang : LANGS[options.lang] ? options.lang : fail('--lang must be id, en or ja');
const scriptFile = options.script ? path.resolve(options.script) : path.join(charDir, 'voice', 'minimax-script.json');
if (!options.keys && !existsSync(scriptFile)) fail(`no --keys and no script at ${scriptFile}`);
let keys = options.keys ? options.keys.split(',') : JSON.parse(readFileSync(scriptFile, 'utf8')).lines.map(line => line.key);
keys = keys.slice(Number(options.from || 0), options.to ? Number(options.to) : undefined);
const gap = Number(options.gap || 1.8);

// Silences longer than the gap: each one ends a line.
const probe = spawnSync(ffmpeg, ['-hide_banner', '-i', source, '-af', `silencedetect=noise=-40dB:d=${gap}`, '-f', 'null', '-'], { encoding: 'utf8' });
const log = probe.stderr || '';
const duration = (([, h, m, s]) => +h * 3600 + +m * 60 + +s)(/Duration: (\d+):(\d+):([\d.]+)/.exec(log) || [0, 0, 0, 0]);
const starts = [...log.matchAll(/silence_start: ([\d.]+)/g)].map(match => +match[1]);
const ends = [...log.matchAll(/silence_end: ([\d.]+)/g)].map(match => +match[1]);
const segments = [];
let from = 0;
for (let i = 0; i < starts.length; i++) { segments.push([from, starts[i]]); from = ends[i] ?? duration; }
if (duration - from > 0.3) segments.push([from, duration]);
if (segments.length !== keys.length) fail(`found ${segments.length} lines but expected ${keys.length}: check the pauses or pass --gap`);

const outDir = out || path.join(charDir, 'voice', LANGS[lang].dir);
mkdirSync(outDir, { recursive: true });
const written = {};
segments.forEach(([start, end], index) => {
  const key = keys[index];
  const file = path.join(outDir, `${key}.mp3`);
  const a = Math.max(0, start - 0.05), b = Math.min(duration, end + 0.12);
  const cut = spawnSync(ffmpeg, ['-y', '-hide_banner', '-loglevel', 'error', '-ss', a.toFixed(3), '-to', b.toFixed(3), '-i', source, '-af', 'afade=t=in:d=0.02,areverse,afade=t=in:d=0.04,areverse', '-c:a', 'libmp3lame', '-q:a', '3', file]);
  if (cut.status !== 0) fail(`could not cut ${key}`);
  written[key] = out ? path.relative(process.cwd(), file).split(path.sep).join('/') : `voice/${LANGS[lang].dir}/${key}.mp3`;
  console.log(`${key.padEnd(9)} ${(b - a).toFixed(2)} s -> ${written[key]}`);
});

if (out) {
  console.log(`split-voice: ${Object.keys(written).length} lines written to ${path.relative(process.cwd(), out) || '.'}`);
  process.exit(0);
}
const manifest = JSON.parse(readFileSync(manifestFile, 'utf8').replace(/^﻿/, ''));
for (const [key, file] of Object.entries(written)) {
  const [, kind, n] = /^([a-z]+)-(\d+)$/.exec(key) || [];
  const entry = manifest.lines?.[kind]?.[Number(n) - 1];
  if (entry && typeof entry === 'object') entry[`audio${LANGS[lang].field}`] = file;
}
const temp = `${manifestFile}.tmp`;
writeFileSync(temp, `${JSON.stringify(manifest, null, 2)}\n`);
renameSync(temp, manifestFile);
console.log(`split-voice: ${Object.keys(written).length} ${lang} lines linked in character.json`);
