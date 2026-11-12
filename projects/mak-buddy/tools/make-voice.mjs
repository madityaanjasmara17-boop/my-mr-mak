#!/usr/bin/env node
// A character's recorded voice lines, made with ElevenLabs through the
// workspace's own scripts/elevenlabs/voices.mjs (API only, with its key
// rotation; skills elevenlabs-api and mak-buddy-voice). Nothing here calls
// ElevenLabs itself. Chat replies are never recorded or spoken.
//
//   node tools/make-voice.mjs voice --character vampire --lang ja --id <voice id> [--name "..."]
//   node tools/make-voice.mjs library --character vampire --lang ja --search "anime girl"   find voices (paid plan to use)
//   node tools/make-voice.mjs add --character vampire --lang ja --owner <public owner id> --id <voice id> --name "..."
//   node tools/make-voice.mjs design --character vampire [--description "..."]              paid plan
//   node tools/make-voice.mjs use --character vampire --preview 1 [--lang id]               paid plan
//   node tools/make-voice.mjs render --character vampire [--lang id|en|ja|all] [--force]
//
// Lines live in character.json → lines.<kind>[] as { mood, say, say_en, say_ja }.
// Indonesian goes to voice/lines/<kind>-<n>.mp3 (field "audio"), English to
// voice/lines-en/ ("audio_en"), Japanese to voice/lines-ja/ ("audio_ja").
// Each language has its own voice in voice.eleven.<lang> = { voiceId, name }.
import { spawn } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, renameSync, writeFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const repo = path.resolve(root, '..', '..');
const script = path.join(repo, 'scripts', 'elevenlabs', 'voices.mjs');
const fail = message => { console.error(`make-voice: ${message}`); process.exit(1); };
if (!existsSync(script)) fail('scripts/elevenlabs/voices.mjs was not found: Mak Buddy has to sit in projects/ of Mr. Mak Workspace.');

export const LANGS = { id: { field: '', code: 'id', dir: 'lines' }, en: { field: '_en', code: 'en', dir: 'lines-en' }, ja: { field: '_ja', code: 'ja', dir: 'lines-ja' } };

const [command, ...rest] = process.argv.slice(2);
const options = {};
for (let i = 0; i < rest.length; i++) if (rest[i].startsWith('--')) options[rest[i].slice(2)] = rest[i + 1] && !rest[i + 1].startsWith('--') ? rest[++i] : true;
const id = String(options.character || '');
if (!/^[a-z0-9][a-z0-9-]{0,39}$/.test(id)) fail('--character <id> is required');
const charDir = path.join(root, 'characters', id);
const manifestFile = path.join(charDir, 'character.json');
if (!existsSync(manifestFile)) fail(`character "${id}" not found`);
const readManifest = () => JSON.parse(readFileSync(manifestFile, 'utf8').replace(/^﻿/, ''));
const writeManifest = manifest => { const temp = `${manifestFile}.tmp`; writeFileSync(temp, `${JSON.stringify(manifest, null, 2)}\n`); renameSync(temp, manifestFile); };
const lang = String(options.lang || 'id');
if (!LANGS[lang] && !(command === 'render' && lang === 'all')) fail('--lang must be id, en or ja');

// The key comes from the workspace's .env.local, the way `npm run voices` reads it.
function env() {
  const out = { ...process.env, ELECTRON_RUN_AS_NODE: '1' };
  try {
    for (const line of readFileSync(path.join(repo, '.env.local'), 'utf8').split(/\r?\n/)) {
      const match = /^\s*([A-Z0-9_]+)\s*=\s*(.*?)\s*$/.exec(line);
      if (match && !out[match[1]]) out[match[1]] = match[2].replace(/^["']|["']$/g, '');
    }
  } catch { /* The key pool in ~/.mrmak/elevenlabs may still have keys. */ }
  return out;
}

function voices(args) {
  return new Promise((resolve, reject) => {
    const child = spawn(process.execPath, [script, ...args], { cwd: repo, env: env(), windowsHide: true });
    let out = '';
    const relay = chunk => { out += chunk; process.stdout.write(chunk); };
    child.stdout.on('data', relay); child.stderr.on('data', relay);
    child.on('error', reject);
    child.on('close', code => (code === 0 ? resolve(out) : reject(new Error(out.trim().split(/\r?\n/).filter(line => /BLOCKED|message|error|needs/i.test(line)).pop() || `voices.mjs stopped with code ${code}`))));
  });
}

const setVoice = (manifest, language, voiceId, name) => {
  manifest.voice = manifest.voice || {};
  manifest.voice.eleven = { ...(manifest.voice.eleven || {}), [language]: { voiceId, name } };
};

// Delivery tags for eleven_v4, per mood: a teenage tsundere unless the
// character's voice.tags say otherwise.
const TAGS = { senang: '[excited]', manja: '[sweetly]', ngambek: '[pouting]', marah: '[annoyed]', sedih: '[sadly]', malu: '[flustered]', kaget: '[surprised]', ngantuk: '[sleepy]', normal: '[playfully]' };
const DEFAULT_DESCRIPTION = 'A teenage anime girl voice, tsundere: proud and bratty on the outside, sweet underneath. Bright, youthful, high and expressive, quick emotional changes, playful and teasing, clear close-microphone recording, no background noise.';
const PREVIEW_TEXT = 'Hmph, kamu baru datang? Aku sudah menunggu dari tadi, tahu. B-bukan berarti aku kangen, ya! Ya sudah, hari ini kita mau bikin apa? Aku temani kamu sampai selesai.';

async function main() {
  const manifest = readManifest();
  if (command === 'voice') {
    if (!/^\w{8,40}$/.test(String(options.id || ''))) fail('--id <voice id> is required (npm run voices -- list --all true)');
    setVoice(manifest, lang, options.id, String(options.name || options.id));
    writeManifest(manifest);
    console.log(`make-voice: ${lang} voice set to ${options.name || options.id}. Record: make-voice render --character ${id} --lang ${lang} --force`);
  } else if (command === 'library') {
    await voices(['library', String(options.search || 'anime girl'), '--gender', 'female', '--age', 'young', '--language', lang, '--size', String(options.size || 12), '--out', path.join(charDir, 'voice', 'library', lang)]);
  } else if (command === 'add') {
    if (!options.owner || !options.id) fail('--owner <public owner id> --id <voice id> are required');
    const name = String(options.name || `Mak Buddy ${manifest.name || id} ${lang}`).slice(0, 60);
    const out = await voices(['library-add', String(options.owner), String(options.id), '--name', name]);
    const voiceId = /voice (\S+)/.exec(out)?.[1];
    if (!voiceId) fail('ElevenLabs gave no voice id');
    setVoice(manifest, lang, voiceId, name);
    writeManifest(manifest);
    console.log(`make-voice: ${lang} voice is ${name} (${voiceId}).`);
  } else if (command === 'design') {
    const description = String(options.description || manifest.voice?.description || DEFAULT_DESCRIPTION);
    await voices(['design', description, '--out', path.join(charDir, 'voice', 'previews'), '--text', String(options.text || PREVIEW_TEXT)]);
    manifest.voice = { ...manifest.voice, description };
    writeManifest(manifest);
  } else if (command === 'use') {
    const meta = JSON.parse(readFileSync(path.join(charDir, 'voice', 'previews', 'previews.json'), 'utf8'));
    const preview = meta.previews[Number(options.preview || 1) - 1];
    if (!preview) fail(`there is no preview ${options.preview}`);
    const name = String(options.name || `Mak Buddy ${manifest.name || id}`).slice(0, 60);
    const out = await voices(['design-save', preview.generatedVoiceId, '--name', name, '--description', meta.description]);
    const voiceId = /voice (\S+)/.exec(out)?.[1];
    if (!voiceId) fail('ElevenLabs gave no voice id');
    for (const language of options.lang ? [lang] : Object.keys(LANGS)) setVoice(manifest, language, voiceId, name);
    writeManifest(manifest);
  } else if (command === 'render') {
    const languages = lang === 'all' ? Object.keys(LANGS) : [lang];
    const characters = {};
    for (const language of languages) {
      const spec = LANGS[language];
      const voice = manifest.voice?.eleven?.[language];
      if (!voice?.voiceId) { console.log(`make-voice: no ${language} voice yet, skipped`); continue; }
      const lines = {};
      for (const [kind, entries] of Object.entries(manifest.lines || {})) {
        (Array.isArray(entries) ? entries : []).forEach((entry, index) => {
          const text = entry?.[`say${spec.field}`];
          if (text) lines[`${kind}-${index + 1}`] = `${TAGS[entry.mood] || TAGS.normal} ${text}`;
        });
      }
      if (Object.keys(lines).length) characters[spec.dir] = { voiceId: voice.voiceId, stability: Number(options.stability || 0.25), similarityBoost: 0.8, languageCode: spec.code, lines };
    }
    if (!Object.keys(characters).length) fail('nothing to record');
    const voiceDir = path.join(charDir, 'voice');
    mkdirSync(voiceDir, { recursive: true });
    const castFile = path.join(voiceDir, 'cast.json');
    writeFileSync(castFile, `${JSON.stringify({ model: options.model || 'eleven_v4', outputFormat: 'mp3_44100_128', outDir: voiceDir, characters }, null, 2)}\n`);
    await voices(['render', castFile, ...(options.force ? ['--force'] : [])]);
    // Point every line at its file, per language.
    const fresh = readManifest();
    for (const [kind, entries] of Object.entries(fresh.lines || {})) {
      if (!Array.isArray(entries)) continue;
      fresh.lines[kind] = entries.map((entry, index) => {
        const item = typeof entry === 'string' ? { say: entry, mood: 'normal' } : { ...entry };
        for (const [language, spec] of Object.entries(LANGS)) {
          const file = `voice/${spec.dir}/${kind}-${index + 1}.mp3`;
          if (existsSync(path.join(charDir, file)) && item[`say${spec.field}`]) item[`audio${spec.field}`] = file; else delete item[`audio${spec.field}`];
        }
        return item;
      });
    }
    writeManifest(fresh);
    console.log('make-voice: lines recorded and linked in character.json');
  } else fail('usage: make-voice voice|library|add|design|use|render --character <id> (see the top of this file)');
}

main().catch(error => fail(error.message));
