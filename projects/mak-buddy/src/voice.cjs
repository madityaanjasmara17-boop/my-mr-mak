'use strict';
// Her voice is a set of template lines recorded once with ElevenLabs
// (tools/make-voice.mjs, skill mak-buddy-voice) and played from files, in
// Indonesian, English or Japanese: greeting, being patted, lifted, dropped and
// so on. Chat replies are never spoken: they are text and animation only. No
// voice model runs on this computer.
const fs = require('node:fs');
const path = require('node:path');
const { characterDir, inside } = require('./store.cjs');

// The fixed reactions that can have a recorded line, with what each is for.
const KINDS = {
  greet: 'Menyapa saat dibuka',
  pat: 'Dielus',
  lift: 'Diangkat',
  drop: 'Dijatuhkan / mendarat',
  wake: 'Dibangunkan',
  task: 'Diberi tugas',
  done: 'Tugas selesai',
  error: 'Otak AI gagal menjawab',
};
// Line fields per language: say / audio, say_en / audio_en, say_ja / audio_ja.
const LANGS = { id: { field: '', label: 'Indonesia' }, en: { field: '_en', label: 'English' }, ja: { field: '_ja', label: '日本語' } };
const langOf = settings => (LANGS[settings?.voice?.language] ? settings.voice.language : 'id');

// The text and recorded file of a line in a language (falls back to Indonesian text).
function lineIn(character, entry, lang) {
  if (!entry) return null;
  const item = typeof entry === 'string' ? { say: entry, mood: 'normal' } : entry;
  const field = LANGS[lang]?.field ?? '';
  const say = item[`say${field}`] || item.say || '';
  let audio = null;
  const file = item[`audio${field}`];
  if (character && typeof file === 'string') {
    try { if (fs.existsSync(inside(characterDir(character.id), file))) audio = file; } catch { /* Not inside the character folder. */ }
  }
  return { say, mood: item.mood || 'normal', audio };
}

function candidates(character) {
  if (!character) return [];
  try {
    const list = JSON.parse(fs.readFileSync(path.join(characterDir(character.id), 'voice', 'candidates.json'), 'utf8')).candidates || [];
    return list.filter(item => item.preview && fs.existsSync(path.join(characterDir(character.id), item.preview)));
  } catch { return []; }
}

// What the Suara tab shows.
function status(character, settings) {
  const lang = langOf(settings);
  const lines = character?.lines || {};
  return {
    kinds: KINDS,
    langs: Object.fromEntries(Object.entries(LANGS).map(([id, item]) => [id, item.label])),
    lang,
    // MiniMax Audio (made on the website, skill mak-buddy-voice) wins over ElevenLabs.
    source: character?.voice?.minimax ? 'minimax' : 'elevenlabs',
    voices: Object.fromEntries(Object.keys(LANGS).map(id => [id, character?.voice?.minimax ? { voiceId: character.voice.minimax.voice, name: `${character.voice.minimax.voice} (MiniMax ${character.voice.minimax.model || ''})`.replace(' )', ')') } : character?.voice?.eleven?.[id] || { voiceId: '', name: '' }])),
    candidates: candidates(character),
    lines: Object.fromEntries(Object.keys(KINDS).map(kind => [kind, (Array.isArray(lines[kind]) ? lines[kind] : []).map(entry => lineIn(character, entry, lang))])),
  };
}

module.exports = { KINDS, LANGS, langOf, lineIn, status };
