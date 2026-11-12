'use strict';
// Settings and characters on disk. Characters live in characters/<id>/ so an AI
// CLI can add animations by writing files; settings and models live in data/.
const fs = require('node:fs');
const path = require('node:path');

const ROOT = path.join(__dirname, '..');
const CHAR_DIR = path.join(ROOT, 'characters');
const DATA_DIR = process.env.MAK_BUDDY_DATA || path.join(ROOT, 'data');
const SETTINGS_FILE = path.join(DATA_DIR, 'settings.json');

// A mood is how she feels in a reply: the AI picks one, and it picks her emote
// animation and the delivery of a recorded template line.
const DEFAULT_MOODS = [
  { id: 'normal', label: 'Normal', hint: 'calm everyday talk' },
  { id: 'senang', label: 'Senang', hint: 'happy, excited, praised' },
  { id: 'manja', label: 'Manja', hint: 'clingy, sweet, asking for attention' },
  { id: 'ngambek', label: 'Ngambek', hint: 'sulking, pouting, ignored or teased' },
  { id: 'marah', label: 'Marah', hint: 'angry, scolding' },
  { id: 'sedih', label: 'Sedih', hint: 'sad, lonely, sorry' },
  { id: 'malu', label: 'Malu', hint: 'shy, embarrassed, flustered' },
  { id: 'kaget', label: 'Kaget', hint: 'surprised, startled' },
  { id: 'ngantuk', label: 'Ngantuk', hint: 'sleepy, late at night' },
];

const DEFAULT_SETTINGS = {
  character: 'vampire',
  showPickerAtStart: true,
  size: 300,
  gravity: true,
  wander: true,
  activity: 'normal', // calm | normal | lively
  bubble: true,
  agent: 'antigravity',
  agentModel: '',
  customCommand: '',
  language: 'Indonesian',
  taskRunner: 'auto', // auto | mrmak | terminal
  voice: { enabled: true, volume: 0.9, language: 'id' }, // recorded template lines only (id, en or ja); chat is silent
  moods: DEFAULT_MOODS,
  interactions: { tap: 'chat', doubleTap: 'pat', greetOnStart: true, chatter: 'off', liftReaction: true },
  pos: null,
};

// Default loop behaviour and scheduling weight of each animation type.
const ANIMATION_TYPES = {
  idle: { loop: true, label: 'Idle (base loop)' },
  fidget: { loop: false, label: 'Idle fidget (plays once, then idle)' },
  dance: { loop: false, label: 'Dance' },
  walk: { loop: true, label: 'Walk' },
  talk: { loop: true, label: 'Talk' },
  think: { loop: true, label: 'Think (while the AI answers)' },
  drag: { loop: true, label: 'Lifted' },
  fall: { loop: true, label: 'Fall' },
  land: { loop: false, label: 'Land' },
  emote: { loop: false, label: 'Emote (mood reaction)' },
  greet: { loop: false, label: 'Greet' },
  pat: { loop: false, label: 'Pat reaction' },
  sleep: { loop: true, label: 'Sleep' },
};

const isObject = value => value && typeof value === 'object' && !Array.isArray(value);
function merge(base, patch) {
  if (!isObject(patch)) return patch === undefined ? base : patch;
  const out = isObject(base) ? { ...base } : {};
  for (const [key, value] of Object.entries(patch)) out[key] = isObject(value) ? merge(out[key], value) : value;
  return out;
}

function readJson(file, fallback) {
  try { return JSON.parse(fs.readFileSync(file, 'utf8').replace(/^﻿/, '')); } catch { return fallback; }
}
// Write next to the target and rename, so a crash never leaves half a file.
function writeJson(file, value) {
  fs.mkdirSync(path.dirname(file), { recursive: true });
  const temp = `${file}.${process.pid}.tmp`;
  fs.writeFileSync(temp, `${JSON.stringify(value, null, 2)}\n`);
  fs.renameSync(temp, file);
}

function loadSettings() {
  const saved = readJson(SETTINGS_FILE, {});
  const settings = merge(DEFAULT_SETTINGS, saved);
  if (!Array.isArray(settings.moods) || !settings.moods.length) settings.moods = DEFAULT_MOODS;
  return settings;
}
function saveSettings(patch) {
  const next = merge(loadSettings(), patch);
  writeJson(SETTINGS_FILE, next);
  return next;
}

const slug = value => String(value || '').toLowerCase().normalize('NFKD').replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '').slice(0, 40);
const validId = value => typeof value === 'string' && /^[a-z0-9][a-z0-9-]{0,39}$/.test(value);

// Resolves a path inside a folder and refuses anything that leaves it.
function inside(folder, relative) {
  const full = path.resolve(folder, relative);
  const rel = path.relative(folder, full);
  if (!rel || rel.startsWith('..') || path.isAbsolute(rel)) throw new Error('Path is outside the character folder.');
  return full;
}
function characterDir(id) {
  if (!validId(id)) throw new Error('Character id is not valid.');
  return path.join(CHAR_DIR, id);
}
const manifestFile = id => path.join(characterDir(id), 'character.json');

function normalizeAnimation(animation) {
  const type = ANIMATION_TYPES[animation.type] ? animation.type : 'fidget';
  return { ...animation, type, loop: typeof animation.loop === 'boolean' ? animation.loop : ANIMATION_TYPES[type].loop, weight: Number.isFinite(animation.weight) ? animation.weight : 1 };
}

function loadCharacter(id) {
  const manifest = readJson(manifestFile(id), null);
  if (!manifest) return null;
  const dir = characterDir(id);
  const animations = (Array.isArray(manifest.animations) ? manifest.animations : [])
    .filter(animation => animation && validId(animation.id) && typeof animation.file === 'string')
    .map(normalizeAnimation)
    .map(animation => {
      let version = 0, missing = false;
      try { version = Math.round(fs.statSync(inside(dir, animation.file)).mtimeMs); } catch { missing = true; }
      return { ...animation, version, missing };
    });
  let imageVersion = 0;
  try { imageVersion = Math.round(fs.statSync(inside(dir, manifest.image || 'ref/cutout.png')).mtimeMs); } catch { /* A character without an image shows a placeholder. */ }
  return {
    id,
    name: manifest.name || id,
    accent: manifest.accent || '#e0214a',
    persona: manifest.persona || '',
    image: manifest.image || 'ref/cutout.png',
    imageVersion,
    reference: manifest.reference || manifest.image || 'ref/cutout.png',
    voice: merge({ description: '', eleven: {} }, manifest.voice),
    lines: isObject(manifest.lines) ? manifest.lines : {},
    animations,
  };
}

function listCharacters() {
  let names = [];
  try { names = fs.readdirSync(CHAR_DIR, { withFileTypes: true }).filter(entry => entry.isDirectory() && validId(entry.name)).map(entry => entry.name); } catch { /* No characters yet. */ }
  return names.map(loadCharacter).filter(Boolean).map(({ id, name, accent, image, imageVersion, animations }) => ({ id, name, accent, image, imageVersion, animations: animations.length }));
}

// Only the stored fields are written back: version and missing are computed.
function saveCharacter(id, patch) {
  const current = readJson(manifestFile(id), {});
  const next = merge(current, patch);
  if (Array.isArray(patch.animations)) next.animations = patch.animations.map(({ version, missing, ...animation }) => animation);
  writeJson(manifestFile(id), next);
  return loadCharacter(id);
}

function createCharacter({ name, persona, cutout, original, originalExt }) {
  const base = slug(name) || 'character';
  let id = base;
  for (let n = 2; fs.existsSync(path.join(CHAR_DIR, id)); n++) id = `${base}-${n}`.slice(0, 40);
  const dir = characterDir(id);
  fs.mkdirSync(path.join(dir, 'ref'), { recursive: true });
  fs.mkdirSync(path.join(dir, 'anim'), { recursive: true });
  fs.writeFileSync(path.join(dir, 'ref', 'cutout.png'), cutout);
  const ext = /^(png|jpg|jpeg|webp)$/i.test(originalExt || '') ? originalExt.toLowerCase() : 'png';
  if (original) fs.writeFileSync(path.join(dir, 'ref', `original.${ext}`), original);
  writeJson(manifestFile(id), { name: String(name || id).slice(0, 60), accent: '#e0214a', persona: String(persona || '').slice(0, 2000), image: 'ref/cutout.png', reference: original ? `ref/original.${ext}` : 'ref/cutout.png', voice: {}, animations: [] });
  return loadCharacter(id);
}

const ANIMATION_FILE = /\.(gif|webp|apng|png|webm)$/i;
function addAnimationFile(id, source, { label, type } = {}) {
  if (!ANIMATION_FILE.test(source)) throw new Error('Use a GIF, WebP, APNG or WebM file.');
  const dir = characterDir(id);
  const manifest = readJson(manifestFile(id), null);
  if (!manifest) throw new Error('Character not found.');
  const animations = Array.isArray(manifest.animations) ? manifest.animations : [];
  const base = slug(label || path.basename(source, path.extname(source))) || 'animation';
  let animationId = base;
  for (let n = 2; animations.some(animation => animation.id === animationId); n++) animationId = `${base}-${n}`.slice(0, 40);
  const file = `anim/${animationId}${path.extname(source).toLowerCase()}`;
  fs.mkdirSync(path.join(dir, 'anim'), { recursive: true });
  fs.copyFileSync(source, inside(dir, file));
  animations.push({ id: animationId, label: label || animationId, file, type: ANIMATION_TYPES[type] ? type : 'fidget' });
  writeJson(manifestFile(id), { ...manifest, animations });
  return loadCharacter(id);
}

function removeAnimation(id, animationId) {
  const dir = characterDir(id);
  const manifest = readJson(manifestFile(id), null);
  if (!manifest) throw new Error('Character not found.');
  const animations = Array.isArray(manifest.animations) ? manifest.animations : [];
  const target = animations.find(animation => animation.id === animationId);
  if (!target) return loadCharacter(id);
  writeJson(manifestFile(id), { ...manifest, animations: animations.filter(animation => animation !== target) });
  // The file goes to the character's trash folder instead of being deleted.
  try {
    const from = inside(dir, target.file);
    const trash = path.join(dir, 'trash');
    fs.mkdirSync(trash, { recursive: true });
    fs.renameSync(from, path.join(trash, `${Date.now()}-${path.basename(from)}`));
  } catch { /* The file was already gone. */ }
  return loadCharacter(id);
}

module.exports = {
  ROOT, CHAR_DIR, DATA_DIR, DEFAULT_MOODS, DEFAULT_SETTINGS, ANIMATION_TYPES,
  merge, readJson, writeJson, loadSettings, saveSettings, slug, validId, inside, characterDir,
  loadCharacter, listCharacters, saveCharacter, createCharacter, addAnimationFile, removeAnimation,
};
