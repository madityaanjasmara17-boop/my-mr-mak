'use strict';
// Checks the parts that run without Electron: reply parsing, the prompt, the
// character store and the background keying.
const test = require('node:test');
const assert = require('node:assert');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');

process.env.MAK_BUDDY_DATA = fs.mkdtempSync(path.join(os.tmpdir(), 'mak-buddy-test-'));
const brain = require('../src/brain.cjs');
const store = require('../src/store.cjs');

test('a JSON reply is read, with unknown mood and animation dropped', () => {
  const reply = brain.parseReply('thinking...\n{"say":"Hmph, **telat**!","mood":"ngambek","anim":"nope","go":"cursor"}', { moods: ['normal', 'ngambek'], animations: ['wave'] });
  assert.deepStrictEqual(reply, { say: 'Hmph, telat!', mood: 'ngambek', anim: '', go: 'cursor' });
});

test('plain text without JSON still becomes speech', () => {
  const reply = brain.parseReply('Halo juga!', { moods: ['normal'] });
  assert.strictEqual(reply.say, 'Halo juga!');
  assert.strictEqual(reply.mood, 'normal');
});

test('the prompt carries the contract, persona, moods, animations and history', () => {
  const settings = { ...store.DEFAULT_SETTINGS };
  const character = { name: 'Vampire', persona: 'Tsundere vampire.', animations: [{ id: 'wave', label: 'Lambai', type: 'greet' }, { id: 'idle-a', label: 'Idle', type: 'idle' }] };
  const prompt = brain.buildPrompt({ settings, character, text: 'Halo', history: [{ user: 'Hai', say: 'Hmph.' }] });
  for (const part of ['never like an AI', 'Tsundere vampire.', '- ngambek:', '- wave: Lambai', 'User: Hai', 'User: Halo']) assert.ok(prompt.includes(part), part);
  assert.ok(!prompt.includes('- idle-a'), 'idle clips are not offered to the AI');
});

test('characters are created, animations added and removed to the trash', () => {
  const original = store.CHAR_DIR;
  const created = store.createCharacter({ name: 'Test Bot ' + Date.now(), persona: '', cutout: Buffer.from('png') });
  try {
    assert.match(created.id, /^test-bot-/);
    const gif = path.join(process.env.MAK_BUDDY_DATA, 'wave.gif');
    fs.writeFileSync(gif, 'GIF89a');
    const withClip = store.addAnimationFile(created.id, gif, { label: 'Lambai', type: 'greet' });
    assert.strictEqual(withClip.animations[0].loop, false);
    const removed = store.removeAnimation(created.id, withClip.animations[0].id);
    assert.strictEqual(removed.animations.length, 0);
    assert.ok(fs.readdirSync(path.join(store.characterDir(created.id), 'trash')).length === 1);
    assert.throws(() => store.inside(store.characterDir(created.id), '../../x'));
  } finally {
    fs.rmSync(store.characterDir(created.id), { recursive: true, force: true });
    assert.strictEqual(store.CHAR_DIR, original);
  }
});

test('green screen is removed everywhere, white lace on white stays', async () => {
  const { keyOut } = await import(`data:text/javascript;base64,${fs.readFileSync(path.join(__dirname, '..', 'src', 'renderer', 'keying.js')).toString('base64')}`);
  const size = 40, pixels = (fill) => { const data = new Uint8ClampedArray(size * size * 4); for (let i = 0; i < size * size; i++) data.set([...fill(i % size, Math.floor(i / size)), 255], i * 4); return data; };
  // A black ring on green with green inside it: the inside must go too.
  const ring = (x, y) => { const d = Math.hypot(x - 20, y - 20); return d > 8 && d < 12 ? [10, 10, 10] : [0, 255, 0]; };
  const green = pixels(ring);
  keyOut(green, size, size);
  assert.strictEqual(green[(20 * size + 20) * 4 + 3], 0, 'green inside the ring is cleared');
  assert.strictEqual(green[(20 * size + 30) * 4 + 3], 255, 'the ring stays');
  // White inside a dark outline on a white background stays.
  const lace = (x, y) => { const d = Math.max(Math.abs(x - 20), Math.abs(y - 20)); return d === 10 || d === 11 ? [20, 20, 20] : [255, 255, 255]; };
  const white = pixels(lace);
  keyOut(white, size, size);
  assert.strictEqual(white[(20 * size + 20) * 4 + 3], 255, 'white inside the outline is kept');
  assert.strictEqual(white[3], 0, 'the white background is cleared');
});
