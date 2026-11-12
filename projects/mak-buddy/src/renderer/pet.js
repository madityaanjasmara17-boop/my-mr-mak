// The character on the desktop: plays her clips on a canvas, decides what she
// does when left alone, and handles tap, long-press, lift and the chat box.
import { cutout, measure } from './cutout.js';

const buddy = window.buddy;
const stage = document.getElementById('stage');
const ctx = stage.getContext('2d', { willReadFrequently: true });
const bubble = document.getElementById('bubble');
const bubbleText = document.getElementById('bubble-text');
const chat = document.getElementById('chat');
const chatInput = document.getElementById('chat-input');
const notice = document.getElementById('notice');

const HOLD_MS = 420;
const rand = (low, high) => low + Math.random() * (high - low);
const clamp = (value, low, high) => Math.min(high, Math.max(low, value));
const wait = ms => new Promise(resolve => setTimeout(resolve, ms));

let app = null;                 // state from the main process
let size = 300, dpr = 1, width = 0, height = 0, groundY = 0, centerX = 0;

// ---------- clips ----------

const MIME = { gif: 'image/gif', webp: 'image/webp', png: 'image/png', apng: 'image/png' };
const clips = new Map();

class Clip {
  static async open(url, metrics) {
    let clip = clips.get(url);
    if (!clip) { clip = new Clip(url, metrics); clips.set(url, clip); }
    clip.used = performance.now();
    try { await clip.ready; } catch (error) { clips.delete(url); throw error; }
    return clip;
  }
  constructor(url, metrics) { this.url = url; this.metrics = metrics || null; this.frames = 1; this.still = null; this.ready = this.load(); }
  async load() {
    const extension = (/\.([a-z0-9]+)(?:\?|$)/i.exec(this.url)?.[1] || '').toLowerCase();
    if (extension === 'webm') return this.loadVideo();
    const response = await fetch(this.url);
    if (!response.ok) throw new Error(`Cannot load ${this.url}`);
    this.decoder = new ImageDecoder({ data: await response.arrayBuffer(), type: MIME[extension] || 'image/png' });
    await this.decoder.tracks.ready;
    await this.decoder.completed;
    this.frames = this.decoder.tracks.selectedTrack?.frameCount || 1;
    const first = await this.decoder.decode({ frameIndex: 0 });
    this.width = first.image.displayWidth; this.height = first.image.displayHeight;
    if (!this.metrics) this.metrics = measure(first.image, this.width, this.height);
    if (this.frames <= 1) { this.still = await createImageBitmap(first.image); this.decoder.close(); this.decoder = null; }
    first.image.close();
  }
  async loadVideo() {
    const video = document.createElement('video');
    video.muted = true; video.playsInline = true; video.preload = 'auto'; video.src = this.url;
    await new Promise((resolve, reject) => { video.onloadeddata = resolve; video.onerror = () => reject(new Error(`Cannot load ${this.url}`)); });
    this.video = video; this.width = video.videoWidth; this.height = video.videoHeight; this.frames = 2;
    if (!this.metrics) this.metrics = measure(video, this.width, this.height);
  }
  async frame(index) {
    const { image } = await this.decoder.decode({ frameIndex: index });
    return { image, duration: Math.max(20, (image.duration || 100000) / 1000) };
  }
  close() { try { this.decoder?.close(); } catch { /* Already closed. */ } this.still?.close?.(); if (this.video) { this.video.pause(); this.video.removeAttribute('src'); } }
}

// Only a few clips stay open; the oldest ones are closed.
function trimClips() {
  if (clips.size <= 8) return;
  const keep = new Set([player.clip, baseClipRef]);
  const old = [...clips.entries()].filter(([, clip]) => !keep.has(clip)).sort((a, b) => a[1].used - b[1].used);
  for (const [url, clip] of old.slice(0, clips.size - 8)) { clips.delete(url); clip.ready.then(() => clip.close(), () => {}); }
}

let baseClipRef = null;
// Her still picture: the first frame of an idle clip when there is one (her
// relaxed pose), otherwise the cutout.
async function baseClip() {
  if (!app?.character) return null;
  const idle = (app.character.animations || []).find(animation => animation.type === 'idle' && !animation.missing);
  try {
    if (idle) baseClipRef = await Clip.open(idle.url, idle.metrics);
    else if (!app.character.needsCutout) baseClipRef = await Clip.open(app.character.imageUrl);
    else return null;
    return baseClipRef;
  } catch { return null; }
}

// ---------- no code motion ----------
// Every movement she makes is a clip made in Google Vids (skill mak-buddy-gif).
// The player only shows those frames: on time, decoded one frame ahead, with a
// short cross-fade when one clip hands over to another.

// ---------- player ----------

const FADE_MS = 160;
const player = { token: 0, clip: null, image: null, owns: false, index: 0, nextAt: 0, loop: true, repeat: 1, onEnd: null, start: 0, flip: 1, gate: null, decoding: false, dirty: true, ahead: null, pending: null };
const fade = { canvas: null, until: 0 };
let level = 0;

function setImage(image, owns) {
  if (player.owns && player.image && player.image !== image) player.image.close?.();
  player.image = image; player.owns = owns; player.dirty = true;
}

// Keeps what is on screen now so the next clip can fade in over it.
function snapshot() {
  if (!player.image || !stage.width) return;
  fade.canvas ||= document.createElement('canvas');
  fade.canvas.width = stage.width; fade.canvas.height = stage.height;
  const context = fade.canvas.getContext('2d');
  context.clearRect(0, 0, stage.width, stage.height);
  context.drawImage(stage, 0, 0);
  fade.until = performance.now() + FADE_MS;
}

function dropAhead() {
  const ahead = player.ahead;
  player.ahead = null;
  if (ahead) ahead.promise.then(frame => frame?.image.close(), () => {});
}

// Decodes the frame after `index` while the current one is on screen.
function prefetch(clip, index) {
  if (!clip.decoder || clip.frames <= 1) return;
  const next = index + 1 >= clip.frames ? 0 : index + 1;
  player.ahead = { clip, index: next, promise: clip.frame(next).catch(() => null) };
}

// Starts a clip, or her still picture when the clip does not exist yet.
// `atLoopEnd`: when an idle loop is playing, wait until it is back at its first
// frame (her neutral pose) so the next clip starts from the same pose.
async function play(animation, { loop, onEnd = null, gate = null, atLoopEnd = false } = {}) {
  if (atLoopEnd && player.loop && player.clip && player.clip.frames > 1 && player.index !== 0 && mode === 'idle') {
    return new Promise(resolve => { player.pending = { animation, options: { loop, onEnd, gate }, resolve }; });
  }
  player.pending = null;
  const token = ++player.token;
  let clip = null;
  if (animation && !animation.missing) clip = await Clip.open(animation.url, animation.metrics).catch(() => null);
  if (!clip) clip = await baseClip();
  if (token !== player.token) return false;
  if (player.clip?.video && player.clip !== clip) player.clip.video.pause();
  if (player.clip !== clip || player.index !== 0) snapshot();
  dropAhead();
  player.clip = clip;
  player.loop = loop ?? (animation ? animation.loop : true);
  player.repeat = Math.max(1, animation?.repeat || 1);
  player.onEnd = onEnd; player.gate = gate;
  player.start = performance.now(); player.index = 0; player.decoding = false;
  if (!clip) { setImage(null, false); return true; }
  if (clip.video) {
    clip.video.loop = player.loop; clip.video.currentTime = 0; clip.video.play().catch(() => {});
    clip.video.onended = () => { if (player.clip === clip && token === player.token) finish(); };
    setImage(clip.video, false);
  } else if (clip.frames <= 1) setImage(clip.still, false);
  else {
    const first = await clip.frame(0).catch(() => null);
    if (token !== player.token) { first?.image.close(); return false; }
    if (first) { setImage(first.image, true); player.nextAt = performance.now() + first.duration; prefetch(clip, 0); }
  }
  trimClips();
  return true;
}

const playOnce = (animation, options = {}) => new Promise(resolve => {
  play(animation, { ...options, loop: false, onEnd: resolve }).then(started => { if (!started) resolve(); });
});

function finish() {
  const callback = player.onEnd;
  player.onEnd = null;
  if (callback) callback(); else if (!player.loop) toIdle();
}

async function advance(time) {
  const token = player.token, clip = player.clip;
  let next = player.index + 1;
  if (player.gate && !player.gate()) {
    // Mouth closed between words: rest on the first frame.
    if (player.index === 0) { player.nextAt = time + 50; return; }
    next = 0;
  } else if (next >= clip.frames) {
    if (player.pending) {
      // An idle loop just came back to its first frame: hand over now.
      const { animation, options, resolve } = player.pending;
      player.pending = null;
      play(animation, options).then(resolve);
      return;
    }
    if (player.loop || --player.repeat > 0) next = 0; else { player.nextAt = Infinity; finish(); return; }
  }
  player.decoding = true;
  let frame = null;
  const ahead = player.ahead;
  player.ahead = null;
  if (ahead && ahead.clip === clip && ahead.index === next) frame = await ahead.promise;
  else { if (ahead) ahead.promise.then(old => old?.image.close(), () => {}); frame = await clip.frame(next).catch(() => null); }
  if (token !== player.token) { frame?.image.close(); return; }
  player.decoding = false;
  if (!frame) { player.nextAt = time + 40; return; }
  player.index = next;
  setImage(frame.image, true);
  // Keep the clip's own timing; after a long stall start again from now.
  player.nextAt = (time - player.nextAt > 200 ? time : player.nextAt) + frame.duration;
  prefetch(clip, next);
}

function draw(now) {
  ctx.setTransform(1, 0, 0, 1, 0, 0);
  ctx.clearRect(0, 0, stage.width, stage.height);
  const { clip, image } = player;
  const fading = fade.canvas && now < fade.until ? (fade.until - now) / FADE_MS : 0;
  if (clip && image) {
    const metrics = clip.metrics, scale = size / metrics.charH * dpr;
    ctx.imageSmoothingQuality = 'high';
    ctx.globalAlpha = 1 - fading * 0.6;
    ctx.translate(centerX * dpr, groundY * dpr);
    ctx.scale(player.flip, 1);
    ctx.drawImage(image, -metrics.centerX * scale, -metrics.footY * scale, clip.width * scale, clip.height * scale);
    ctx.setTransform(1, 0, 0, 1, 0, 0);
  }
  if (fading) { ctx.globalAlpha = fading; ctx.drawImage(fade.canvas, 0, 0); }
  ctx.globalAlpha = 1;
  return fading > 0;
}

let fadingNow = false;
function tick(time) {
  requestAnimationFrame(tick);
  updateLevel();
  const clip = player.clip;
  if (!clip) return;
  if (clip.video) player.dirty = true;
  else if (clip.frames > 1) { if (!player.decoding && time >= player.nextAt) advance(time); }
  else if (!player.loop) { finish(); return; } // a one-shot with no clip yet ends at once
  if (player.dirty || fadingNow) { fadingNow = draw(time); player.dirty = false; }
}

// ---------- choosing clips ----------

const lastPicked = {};
function pick(type, mood) {
  const all = (app?.character?.animations || []).filter(animation => animation.type === type && !animation.missing);
  if (!all.length) return null;
  const matching = mood ? all.filter(animation => animation.moods?.includes(mood)) : [];
  const neutral = all.filter(animation => !animation.moods?.length);
  let pool = matching.length ? matching : type === 'emote' ? [] : neutral.length ? neutral : all;
  if (!pool.length) return null;
  if (pool.length > 1) pool = pool.filter(animation => animation.id !== lastPicked[type]);
  let roll = Math.random() * pool.reduce((sum, animation) => sum + (animation.weight || 1), 0);
  const chosen = pool.find(animation => (roll -= animation.weight || 1) <= 0) || pool[0];
  lastPicked[type] = chosen.id;
  return chosen;
}
const byId = id => (app?.character?.animations || []).find(animation => animation.id === id && !animation.missing) || null;

// ---------- what she does ----------

let mode = 'idle';   // idle | act | walk | talk | think | drag | fall | sleep
let scene = 0, nextTimer = 0, lastInteraction = performance.now(), lastActivity = '';
// A new scene cancels a clip that was waiting for the idle loop to end.
function nextScene() {
  const waiting = player.pending;
  player.pending = null;
  if (waiting) waiting.resolve(false);
  return ++scene;
}
const PACE = { calm: [14, 30], normal: [7, 16], lively: [4, 9] };
const animating = () => mode !== 'drag' && mode !== 'fall';

function toIdle() {
  nextScene(); mode = 'idle'; player.flip = 1;
  play(pick('idle'), { loop: true });
  scheduleNext();
  pump();
}

function scheduleNext() {
  clearTimeout(nextTimer);
  const [low, high] = PACE[app?.settings.activity] || PACE.normal;
  nextTimer = setTimeout(doSomething, rand(low, high) * 1000);
}

async function doSomething() {
  if (mode !== 'idle' || !chat.hidden || speaking || !app?.character) return scheduleNext();
  if (performance.now() - lastInteraction > 20 * 60000 && app.settings.activity !== 'lively' && Math.random() < 0.5 && app.character.animations.some(animation => animation.type === 'sleep')) { nextScene(); mode = 'sleep'; play(pick('sleep'), { loop: true }); return; }
  const has = type => app.character.animations.some(animation => animation.type === type && !animation.missing);
  const options = [['stay', 1]];
  if (has('fidget')) options.push(['fidget', 4]);
  if (has('dance')) options.push(['dance', 1.5]);
  if (app.settings.wander && has('walk')) options.push(['walk', 3]);
  const pool = options.filter(([name]) => name !== lastActivity);
  let roll = Math.random() * pool.reduce((sum, [, weight]) => sum + weight, 0);
  const [choice] = pool.find(([, weight]) => (roll -= weight) <= 0) || pool[0];
  lastActivity = choice;
  if (choice === 'stay') return scheduleNext();
  if (choice === 'walk') return walk();
  const mine = nextScene();
  const done = playOnce(pick(choice), { atLoopEnd: true }); // waits for the idle loop to reach her neutral pose
  mode = 'act';
  await done;
  if (mine === scene) toIdle();
}

async function walk(target) {
  const mine = nextScene();
  const animation = pick('walk');
  if (!animation) { if (mine === scene) toIdle(); return; } // no walk clip yet: she stays
  mode = 'walk'; clearTimeout(nextTimer); // nothing else may start while the window gets moving
  const speed = (animation?.speed || 70) * size / 300;
  const result = await buddy.walk(target ? { target, speed } : { dir: Math.random() < 0.5 ? -1 : 1, distance: rand(140, 520), speed });
  if (mine !== scene) { if (animating()) buddy.walkStop(); return; }
  if (!result.distance) return toIdle();
  mode = 'walk'; setIgnore(true);
  player.flip = result.dir * (animation?.facing === 'left' ? -1 : 1);
  play(animation, { loop: true });
}

buddy.onMotionStart(({ kind }) => { if (kind === 'fall') { nextScene(); mode = 'fall'; play(pick('fall'), { loop: true }); } });
buddy.onMotionEnd(async ({ kind }) => {
  if (kind === 'walk' && mode === 'walk') return toIdle();
  if (kind === 'drop' && mode === 'drag') return toIdle();
  if (kind === 'fall') {
    const mine = nextScene(); mode = 'act';
    await playOnce(pick('land'));
    buddy.react('drop');
    if (mine === scene) toIdle();
  }
});

buddy.onPlay(async ({ id }) => {
  const animation = byId(id);
  if (!animation || !animating()) return;
  const mine = nextScene(); mode = 'act'; clearTimeout(nextTimer); buddy.walkStop();
  if (animation.loop) { play(animation, { loop: true }); await wait(3500); }
  else await playOnce(animation);
  if (mine === scene) toIdle();
});

// ---------- speaking ----------

let audioContext = null, analyser = null, samples = null, fakeUntil = 0;
function updateLevel() {
  let target = 0;
  if (analyser) {
    analyser.getFloatTimeDomainData(samples);
    let sum = 0;
    for (let i = 0; i < samples.length; i++) sum += samples[i] * samples[i];
    target = Math.min(1, Math.sqrt(sum / samples.length) * 6);
  }
  if (performance.now() < fakeUntil) target = Math.max(target, 0.25 + 0.5 * Math.abs(Math.sin(performance.now() / 90)));
  level = level * 0.55 + target * 0.45;
}

// Plays a recorded template line (an ElevenLabs file in the character folder).
const lineBuffers = new Map();
async function decodeLine(url) {
  if (!lineBuffers.has(url)) {
    const response = await fetch(url);
    if (!response.ok) throw new Error('missing line');
    lineBuffers.set(url, await audioContext.decodeAudioData(await response.arrayBuffer()));
    if (lineBuffers.size > 24) lineBuffers.delete(lineBuffers.keys().next().value);
  }
  return lineBuffers.get(url);
}

function playAudio(url, { volume }) {
  return new Promise(async resolve => {
    try {
      audioContext ||= new AudioContext();
      if (audioContext.state === 'suspended') await Promise.race([audioContext.resume(), wait(800)]);
      if (!analyser) { analyser = audioContext.createAnalyser(); analyser.fftSize = 512; samples = new Float32Array(analyser.fftSize); analyser.connect(audioContext.destination); }
      const buffer = await decodeLine(url);
      const source = audioContext.createBufferSource();
      const gain = audioContext.createGain();
      source.buffer = buffer; gain.gain.value = clamp(volume ?? 0.9, 0, 1.5);
      source.connect(gain).connect(analyser);
      source.onended = resolve;
      source.start();
    } catch { resolve(); }
  });
}

let bubbleTimer = 0;
function showBubble(text, { dots = false } = {}) {
  clearTimeout(bubbleTimer);
  if (!app?.settings.bubble && !dots) return;
  bubble.classList.toggle('dots', dots);
  bubble.classList.toggle('long', !dots && text.length > 90);
  if (dots) bubbleText.replaceChildren(document.createElement('i'), document.createElement('i'), document.createElement('i'));
  else bubbleText.textContent = text;
  bubble.hidden = false;
}
function hideBubble(delay = 0) { clearTimeout(bubbleTimer); bubbleTimer = setTimeout(() => { bubble.hidden = true; }, delay); }
bubble.addEventListener('click', () => hideBubble());

let noticeTimer = 0;
function showNotice(text) { notice.textContent = text; notice.hidden = false; clearTimeout(noticeTimer); noticeTimer = setTimeout(() => { notice.hidden = true; }, 9000); }
buddy.onNotice(showNotice);

const queue = [];
let speaking = false;
buddy.onPerform(line => { queue.push(line); while (queue.length > 3) queue.shift(); pump(); });

async function pump() {
  if (speaking || !queue.length) return;
  speaking = true;
  try { while (queue.length) await speak(queue.shift()); }
  finally { speaking = false; }
  if (animating() && (mode === 'talk' || mode === 'think')) toIdle();
}

async function speak(line) {
  lastInteraction = performance.now();
  let mine = scene;
  const voiced = !!line.audioUrl;
  const chosen = line.anim ? byId(line.anim) : pick('emote', line.mood);
  if (animating()) {
    mine = nextScene(); clearTimeout(nextTimer); buddy.walkStop(); player.flip = 1;
    const eventClip = line.event ? pick(line.event) : null;
    if (voiced) {
      // A recorded reaction: her reaction clip, then the talk clip while the voice plays.
      mode = 'talk';
      const talkClip = pick('talk', line.mood);
      if (eventClip) play(eventClip, { loop: false, onEnd: () => { if (mine === scene) play(talkClip, { loop: true, gate: () => level > 0.08 }); } });
      else play(talkClip, { loop: true, gate: () => level > 0.08 });
    } else {
      // A chat reply: no voice. Her text shows at once with the animation that fits it.
      const clip = eventClip || chosen;
      if (clip) { mode = 'act'; play(clip, { loop: false, onEnd: () => { if (mine === scene) toIdle(); } }); }
      else { mode = 'idle'; scheduleNext(); }
    }
  }
  if (line.say) showBubble(line.say);
  const started = performance.now();
  const readTime = Math.max(2600, (line.say || '').length * 65);
  if (voiced) await playAudio(line.audioUrl, line);
  else await wait(Math.min(readTime, 7000));
  hideBubble(Math.max(1200, readTime - (performance.now() - started)));
  if (mine !== scene || !animating()) return;
  if (voiced && chosen && !line.event) { mode = 'act'; await playOnce(chosen); }
  if (mine !== scene) return;
  if (line.go && !queue.length) { await walk(line.go); return; }
  if (!queue.length && mode === 'talk') toIdle();
}

buddy.onThinking(flag => {
  if (flag) {
    showBubble('', { dots: true });
    if (animating() && mode !== 'talk') { nextScene(); mode = 'think'; clearTimeout(nextTimer); buddy.walkStop(); player.flip = 1; play(pick('think'), { loop: true }); }
  } else {
    if (bubble.classList.contains('dots')) hideBubble();
    if (mode === 'think' && !speaking && !queue.length) toIdle();
  }
});

// ---------- touch: tap, long-press, lift ----------

let press = null, tapTimer = 0, ignoring = true;
function setIgnore(flag) { if (flag !== ignoring) { ignoring = flag; buddy.ignore(flag); } }

function overUi(x, y) {
  for (const element of [bubble, chat, notice]) {
    if (element.hidden) continue;
    const box = element.getBoundingClientRect();
    if (x >= box.left - 3 && x <= box.right + 3 && y >= box.top - 3 && y <= box.bottom + 3) return true;
  }
  return false;
}
function overSprite(x, y) {
  const data = ctx.getImageData(Math.round(x * dpr) - 3, Math.round(y * dpr) - 3, 7, 7).data;
  for (let i = 3; i < data.length; i += 4) if (data[i] > 40) return true;
  return false;
}
// The window lets clicks through everywhere except on her and on her bubble.
window.addEventListener('mousemove', event => { if (!press) setIgnore(!(overUi(event.clientX, event.clientY) || overSprite(event.clientX, event.clientY))); });
document.addEventListener('mouseleave', () => { if (!press) setIgnore(true); });

stage.addEventListener('pointerdown', event => {
  if (event.button !== 0 || !overSprite(event.clientX, event.clientY)) return;
  lastInteraction = performance.now();
  if (mode === 'sleep') { toIdle(); buddy.react('wake'); }
  press = { x: event.clientX, y: event.clientY, cx: event.clientX, cy: event.clientY, sx: event.screenX, held: false, far: false, dragging: false, pointer: event.pointerId };
  stage.setPointerCapture(event.pointerId);
  press.timer = setTimeout(() => { if (!press) return; press.held = true; if (press.far) startDrag(); }, HOLD_MS);
});
stage.addEventListener('pointermove', event => {
  if (!press) return;
  if (press.dragging) return;
  press.cx = event.clientX; press.cy = event.clientY; press.sx = event.screenX;
  if (Math.hypot(event.clientX - press.x, event.clientY - press.y) > 6) press.far = true;
  if (press.held && press.far) startDrag();
});
function release() {
  if (!press) return;
  const done = press; press = null;
  clearTimeout(done.timer);
  try { stage.releasePointerCapture(done.pointer); } catch { /* Capture was already gone. */ }
  if (done.dragging) { buddy.dragEnd(); return; }       // the main process answers with fall or drop
  if (done.held) { buddy.openPanel('characters'); return; } // long-press without moving: settings
  if (!done.far) tap();
}
stage.addEventListener('pointerup', release);
stage.addEventListener('pointercancel', release);
stage.addEventListener('lostpointercapture', release);

function startDrag() {
  if (!press || press.dragging) return;
  press.dragging = true;
  nextScene(); mode = 'drag'; clearTimeout(nextTimer); closeChat();
  buddy.dragStart({ ox: press.cx, oy: press.cy });
  play(pick('drag'), { loop: true });
}

function tap() {
  if (tapTimer) { clearTimeout(tapTimer); tapTimer = 0; return interact(app.settings.interactions.doubleTap); }
  tapTimer = setTimeout(() => { tapTimer = 0; interact(app.settings.interactions.tap); }, 260);
}
function interact(kind) {
  if (kind === 'chat') { if (chat.hidden) openChat(); else closeChat(); }
  else if (kind === 'pat') pat();
}
async function pat() {
  buddy.react('pat');
  if (mode !== 'idle' && mode !== 'act') return;
  const mine = nextScene(); mode = 'act'; clearTimeout(nextTimer);
  await playOnce(pick('pat'));
  if (mine === scene) toIdle();
}

function openChat() {
  chat.hidden = false; hideBubble();
  buddy.focusable(true);
  setTimeout(() => chatInput.focus(), 80);
}
function closeChat() {
  if (chat.hidden) return;
  chat.hidden = true; chatInput.value = '';
  buddy.focusable(false);
}
chat.addEventListener('submit', event => {
  event.preventDefault();
  const text = chatInput.value.trim();
  closeChat();
  if (text) buddy.ask(text);
});
chatInput.addEventListener('keydown', event => { if (event.key === 'Escape') closeChat(); });
chatInput.addEventListener('blur', () => setTimeout(() => { if (!chatInput.value.trim() && document.activeElement !== chatInput) closeChat(); }, 200));

// ---------- state ----------

function resize() {
  dpr = window.devicePixelRatio || 1;
  width = window.innerWidth; height = window.innerHeight;
  stage.width = Math.round(width * dpr); stage.height = Math.round(height * dpr);
  size = app?.settings.size || 300;
  centerX = width / 2; groundY = height - 4;
  document.documentElement.style.setProperty('--head', `${Math.round(size + 16)}px`);
  player.dirty = true;
}
window.addEventListener('resize', resize);

let cutting = false;
async function ensureCutout(character) {
  if (!character?.needsCutout || cutting) return;
  cutting = true;
  try {
    const response = await fetch(character.referenceUrl);
    if (!response.ok) throw new Error('The character has no picture yet.');
    const bitmap = await createImageBitmap(await response.blob());
    const { blob } = await cutout(bitmap);
    await buddy.saveCutout(character.id, new Uint8Array(await blob.arrayBuffer()));
  } catch (error) { showNotice(error.message); }
  finally { cutting = false; }
}

let signature = '';
function applyState(next) {
  const first = !app;
  app = next;
  resize();
  const character = app.character;
  document.documentElement.style.setProperty('--accent', character?.accent || '#e0214a');
  ensureCutout(character);
  const now = character ? `${character.id}|${character.imageVersion}|${character.animations.map(animation => `${animation.id}:${animation.type}:${animation.version}`).join(',')}` : '';
  if (now !== signature) {
    signature = now;
    for (const [url, clip] of clips) { if (clip !== player.clip) { clips.delete(url); clip.ready.then(() => clip.close(), () => {}); } }
    if (animating() && mode !== 'talk') toIdle();
  }
  if (first && character && app.settings.interactions.greetOnStart) setTimeout(() => buddy.react('greet'), 1500);
}

window.addEventListener('error', event => console.error('error', event.message, event.filename, event.lineno));
window.addEventListener('unhandledrejection', event => console.error('rejection', String(event.reason?.stack || event.reason)));
window.__buddy = { get level() { return level; }, player, walk: target => walk(target), get mode() { return mode; }, get app() { return app; }, get size() { return [width, height, size, groundY, centerX]; } };

buddy.onState(applyState);
buddy.state().then(state => { applyState(state); requestAnimationFrame(tick); });
