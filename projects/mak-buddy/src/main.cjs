'use strict';
// Mak Buddy: a character that lives on the desktop. One small transparent window
// holds her; a second window (the panel) exists only while settings are open.
const { app, BrowserWindow, ipcMain, screen, Menu, Tray, dialog, nativeImage, protocol, net, session } = require('electron');
const { spawn } = require('node:child_process');
const fs = require('node:fs');
const path = require('node:path');
const { pathToFileURL } = require('node:url');
const store = require('./store.cjs');
const brain = require('./brain.cjs');
const voice = require('./voice.cjs');
const api = require('./api.cjs');

const DEBUG = process.env.MAK_BUDDY_DEBUG === '1';
const BUBBLE_H = 150; // room above her head for the speech bubble and the chat box
const UI_DIR = path.join(__dirname, 'renderer');

// A window this small composites fine on the CPU, and no GPU process is started.
if (process.env.MAK_BUDDY_GPU !== '1') app.disableHardwareAcceleration();
protocol.registerSchemesAsPrivileged([{ scheme: 'buddy', privileges: { standard: true, secure: true, supportFetchAPI: true, stream: true } }]);

let settings = store.loadSettings();
let character = null;
let petWin = null, panelWin = null, tray = null, server = null, watcher = null;
let geo = { w: 300, h: 500 };
const pos = { x: 0, y: 0 };
let motion = null, dragTimer = null, hidden = false, quitting = false;

const clamp = (value, low, high) => Math.min(high, Math.max(low, value));
const log = (...parts) => { if (DEBUG) console.log('[buddy]', ...parts); };

// ---------- state ----------

const assetUrl = (id, file, version) => `buddy://app/c/${id}/${file.split('/').map(encodeURIComponent).join('/')}?v=${version || 0}`;

function loadCharacter() {
  character = store.loadCharacter(settings.character);
  if (!character) {
    const [first] = store.listCharacters();
    if (first) { settings = store.saveSettings({ character: first.id }); character = store.loadCharacter(first.id); }
  }
  watchCharacter();
}

function describe(target) {
  if (!target) return null;
  return {
    ...target,
    imageUrl: assetUrl(target.id, target.image, target.imageVersion),
    referenceUrl: assetUrl(target.id, target.reference, target.imageVersion),
    needsCutout: !target.imageVersion,
    animations: target.animations.map(animation => ({ ...animation, url: assetUrl(target.id, animation.file, animation.version) })),
  };
}

function fullState() {
  return {
    settings,
    character: describe(character),
    characters: store.listCharacters().map(item => ({ ...item, imageUrl: assetUrl(item.id, item.image, item.imageVersion) })),
    agents: brain.inventory(settings),
    voice: voice.status(character, settings),
    animationTypes: store.ANIMATION_TYPES,
    inWorkspace: !!brain.REPO,
    autostart: app.getLoginItemSettings().openAtLogin,
    bubbleHeight: BUBBLE_H,
  };
}

const send = (channel, payload) => { if (petWin && !petWin.isDestroyed()) petWin.webContents.send(channel, payload); };
function broadcast() {
  const state = fullState();
  for (const win of [petWin, panelWin]) if (win && !win.isDestroyed()) win.webContents.send('state', state);
}

// She picks up new files by herself: an AI that adds an animation only has to
// write the file and the manifest.
function watchCharacter() {
  if (watcher) { watcher.close(); watcher = null; }
  if (!character) return;
  let timer = null;
  try {
    watcher = fs.watch(store.characterDir(character.id), { recursive: true }, (_event, name) => {
      if (name && /^trash[\\/]/.test(String(name))) return;
      clearTimeout(timer);
      timer = setTimeout(() => { character = store.loadCharacter(character.id) || character; broadcast(); }, 500);
    });
    watcher.on('error', () => { /* The folder was removed; the next reload fixes it. */ });
  } catch { /* Watching is a convenience; "reload" still works. */ }
}

// ---------- pet window ----------

function petGeometry() {
  const size = clamp(Number(settings.size) || 300, 120, 720);
  return { w: Math.max(Math.round(size * 1.3), 300), h: Math.round(size * 1.2) + BUBBLE_H };
}
const centerPoint = () => ({ x: Math.round(pos.x + geo.w / 2), y: Math.round(pos.y + geo.h / 2) });
const workArea = () => screen.getDisplayNearestPoint(centerPoint()).workArea;
const groundY = () => { const area = workArea(); return area.y + area.height - geo.h; };
// She stands in the middle of her window, about as wide as she is tall, so the
// window may hang a little past the screen edge while she stays fully visible.
const rangeX = () => { const area = workArea(); return { min: area.x - geo.w * 0.1, max: area.x + area.width - geo.w * 0.9 }; };

function place(x, y) {
  pos.x = x; pos.y = y;
  if (petWin && !petWin.isDestroyed()) petWin.setBounds({ x: Math.round(x), y: Math.round(y), width: geo.w, height: geo.h });
}
function stopMotion() { if (motion) { clearInterval(motion); motion = null; } }
function savePosition() { settings = store.saveSettings({ pos: { x: Math.round(pos.x), bottom: Math.round(pos.y + geo.h), grounded: Math.abs(pos.y - groundY()) < 3 } }); }

function startWalk({ dir, distance, speed }) {
  stopMotion();
  const range = rangeX();
  const target = clamp(pos.x + dir * distance, range.min, range.max);
  if (Math.abs(target - pos.x) < 8) return { dir, distance: 0 };
  const direction = target > pos.x ? 1 : -1;
  let last = Date.now();
  motion = setInterval(() => {
    const now = Date.now(), dt = Math.min(0.1, (now - last) / 1000); last = now;
    let x = pos.x + direction * speed * dt, done = false;
    if (direction > 0 ? x >= target : x <= target) { x = target; done = true; }
    place(x, pos.y);
    if (done) { stopMotion(); savePosition(); send('motion-end', { kind: 'walk' }); }
  }, 25);
  return { dir: direction, distance: Math.abs(target - pos.x) };
}

function fall() {
  stopMotion();
  let velocity = 0, last = Date.now();
  send('motion-start', { kind: 'fall' });
  motion = setInterval(() => {
    const now = Date.now(), dt = Math.min(0.05, (now - last) / 1000); last = now;
    velocity += 2600 * dt;
    const y = pos.y + velocity * dt, ground = groundY();
    if (y >= ground) { place(pos.x, ground); stopMotion(); savePosition(); send('motion-end', { kind: 'fall' }); }
    else place(pos.x, y);
  }, 16);
}

function settle() {
  const area = workArea(), range = rangeX();
  const x = clamp(pos.x, range.min, range.max);
  const y = clamp(pos.y, area.y - BUBBLE_H, groundY());
  place(x, y);
  if (settings.gravity && y < groundY() - 2) fall(); else { savePosition(); send('motion-end', { kind: 'drop' }); }
}

function applyGeometry() {
  const previous = geo;
  geo = petGeometry();
  place(pos.x + previous.w / 2 - geo.w / 2, pos.y + previous.h - geo.h);
  if (settings.gravity) place(pos.x, groundY());
}

const webPreferences = () => ({ preload: path.join(__dirname, 'preload.cjs'), contextIsolation: true, nodeIntegration: false, sandbox: true, backgroundThrottling: false, spellcheck: false, autoplayPolicy: 'no-user-gesture-required' }); // her recorded lines play without a click first

function createPet() {
  geo = petGeometry();
  const primary = screen.getPrimaryDisplay().workArea;
  const saved = settings.pos;
  pos.x = saved ? saved.x : primary.x + primary.width - geo.w - 140;
  pos.y = saved && !saved.grounded && !settings.gravity ? saved.bottom - geo.h : primary.y + primary.height - geo.h;
  petWin = new BrowserWindow({
    x: Math.round(pos.x), y: Math.round(pos.y), width: geo.w, height: geo.h,
    frame: false, transparent: true, resizable: false, maximizable: false, minimizable: false, fullscreenable: false,
    hasShadow: false, thickFrame: false, skipTaskbar: true, alwaysOnTop: true, focusable: false, show: false,
    backgroundColor: '#00000000', title: 'Mak Buddy', webPreferences: webPreferences(),
  });
  petWin.setAlwaysOnTop(true, 'screen-saver');
  petWin.setIgnoreMouseEvents(true, { forward: true });
  petWin.setMenu(null);
  if (DEBUG) petWin.webContents.on('console-message', event => log('pet:', event.message));
  petWin.loadURL('buddy://app/ui/pet.html');
  petWin.once('ready-to-show', () => {
    const range = rangeX();
    place(clamp(pos.x, range.min, range.max), settings.gravity ? groundY() : clamp(pos.y, workArea().y - BUBBLE_H, groundY()));
    if (!hidden) petWin.showInactive();
  });
  petWin.on('closed', () => { petWin = null; if (!quitting) app.quit(); });
}

function setHidden(flag) {
  hidden = flag;
  if (!petWin) return;
  if (flag) { stopMotion(); petWin.hide(); } else { petWin.showInactive(); petWin.setAlwaysOnTop(true, 'screen-saver'); }
  buildTray();
}

// ---------- panel ----------

function openPanel(tab = 'characters') {
  if (panelWin && !panelWin.isDestroyed()) { panelWin.show(); panelWin.focus(); panelWin.webContents.send('tab', tab); return; }
  const width = 440, height = 620, area = workArea();
  let x = pos.x - width - 8;
  if (x < area.x + 8) x = pos.x + geo.w + 8;
  x = clamp(x, area.x + 8, area.x + area.width - width - 8);
  const y = clamp(pos.y + geo.h - height, area.y + 8, area.y + area.height - height - 8);
  panelWin = new BrowserWindow({
    x: Math.round(x), y: Math.round(y), width, height, frame: false, transparent: true, resizable: false, maximizable: false,
    fullscreenable: false, hasShadow: false, thickFrame: false, skipTaskbar: true, alwaysOnTop: true, show: false,
    backgroundColor: '#00000000', title: 'Mak Buddy settings', webPreferences: webPreferences(),
  });
  panelWin.setAlwaysOnTop(true, 'screen-saver');
  panelWin.setMenu(null);
  if (DEBUG) panelWin.webContents.on('console-message', event => log('panel:', event.message));
  panelWin.loadURL(`buddy://app/ui/panel.html#${encodeURIComponent(tab)}`);
  panelWin.once('ready-to-show', () => panelWin.show());
  panelWin.on('closed', () => { panelWin = null; });
}

// ---------- tray ----------

function trayIcon() {
  try {
    if (character && character.imageVersion) {
      const image = nativeImage.createFromPath(store.inside(store.characterDir(character.id), character.image));
      const { width, height } = image.getSize();
      if (width && height) {
        const side = Math.round(Math.min(width, height) * 0.3);
        return image.crop({ x: Math.round((width - side) / 2), y: Math.round(height * 0.03), width: side, height: side }).resize({ width: 32, height: 32, quality: 'best' });
      }
    }
  } catch { /* Fall through to the plain icon. */ }
  return nativeImage.createFromDataURL('data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAMklEQVR4nGNgGAUjHjAS4/8fqo6RkYGB4T8xGpgoNYBiA0bBKBgFo2AUUAUAAK0tAxFp6eYxAAAAAElFTkSuQmCC');
}

function buildTray() {
  if (!tray) { tray = new Tray(trayIcon()); tray.on('click', () => openPanel('characters')); }
  else tray.setImage(trayIcon());
  tray.setToolTip(character ? `Mak Buddy - ${character.name}` : 'Mak Buddy');
  tray.setContextMenu(Menu.buildFromTemplate([
    { label: 'Characters', click: () => openPanel('characters') },
    { label: 'Settings', click: () => openPanel('animations') },
    { label: hidden ? 'Show her' : 'Hide her', click: () => setHidden(!hidden) },
    { type: 'separator' },
    { label: 'Quit Mak Buddy', click: () => { quitting = true; app.quit(); } },
  ]));
}

// ---------- talking ----------

const DEFAULT_LINES = {
  greet: [{ say: 'Hai, aku di sini ya.', mood: 'senang' }],
  pat: [{ say: 'Ehehe.', mood: 'malu' }],
  lift: [{ say: 'Eh, eh! Turunin aku!', mood: 'kaget' }],
  drop: [{ say: 'Pelan-pelan dong.', mood: 'ngambek' }],
  wake: [{ say: 'Hoahm... iya, iya, aku bangun.', mood: 'ngantuk' }],
  done: [{ say: 'Selesai!', mood: 'senang' }],
  error: [{ say: 'Hmm, kepalaku lagi kosong. Coba tanya lagi ya.', mood: 'sedih' }],
  task: [{ say: 'Oke, aku minta dibuatkan ya. Tunggu sebentar.', mood: 'senang' }],
};
function line(kind) {
  const own = character?.lines?.[kind];
  const pool = Array.isArray(own) && own.length ? own : DEFAULT_LINES[kind] || [];
  const picked = pool[Math.floor(Math.random() * pool.length)];
  return picked ? voice.lineIn(character, picked, voice.langOf(settings)) : null;
}

// Shows a line. Only recorded template lines have a voice (their ElevenLabs
// file); chat replies are text and animation only.
let performId = 0;
function perform({ say = '', mood = 'normal', anim = '', go = '', event = '', audio = '' }) {
  const id = ++performId;
  const file = settings.voice.enabled && character && audio ? voice.lineIn(character, { say, audio }, 'id').audio : null;
  const audioUrl = file ? assetUrl(character.id, file, 0) : '';
  send('perform', { id, say, mood, anim, go, event, audioUrl, volume: settings.voice.volume ?? 0.9 });
  return { voice: file || 'none' };
}

const histories = new Map();
const historyFile = id => path.join(store.DATA_DIR, 'history', `${id}.json`);
function history(id) {
  if (!histories.has(id)) histories.set(id, store.readJson(historyFile(id), []));
  return histories.get(id);
}
function remember(id, user, say) {
  const turns = history(id);
  turns.push({ user, say, at: Date.now() });
  while (turns.length > 30) turns.shift();
  try { store.writeJson(historyFile(id), turns); } catch { /* Memory still holds it. */ }
}

let asking = false;
async function ask(text, { event } = {}) {
  if (!character) throw new Error('Pick a character first.');
  if (asking) throw new Error('She is still thinking about the last message.');
  asking = true;
  send('thinking', true);
  try {
    const reply = await brain.ask({ settings, character, text, history: history(character.id), event });
    if (!event) remember(character.id, text, reply.say);
    const spoken = perform({ say: reply.say, mood: reply.mood, anim: reply.anim, go: reply.go });
    return { ok: true, ...reply, ...spoken };
  } catch (error) {
    log('ask failed:', error.message);
    send('notice', error.message);
    const fallback = line('error');
    if (fallback && !event) perform(fallback);
    return { ok: false, error: error.message };
  } finally {
    asking = false;
    send('thinking', false);
  }
}

const eventTimes = new Map();
function reactTo(kind) {
  const now = Date.now();
  if (now - (eventTimes.get(kind) || 0) < 9000) return;
  eventTimes.set(kind, now);
  const picked = line(kind);
  if (picked) perform({ ...picked, event: kind });
}

let chatterTimer = null;
function scheduleChatter() {
  clearTimeout(chatterTimer);
  const mode = settings.interactions.chatter;
  if (mode !== 'rare' && mode !== 'often') return;
  const [low, high] = mode === 'often' ? [6, 12] : [20, 40];
  chatterTimer = setTimeout(async () => {
    if (!hidden && !asking && character) await ask('', { event: 'She has been keeping the user company quietly while they work. She says one short spontaneous thing: about the time of day, cheering them on, being a little bored, or something on her mind.' });
    scheduleChatter();
  }, (low + Math.random() * (high - low)) * 60000);
}

// ---------- tasks for the AI ----------

function animationBrief({ label, description, type }) {
  const dir = path.relative(brain.REPO || store.ROOT, store.characterDir(character.id)).replaceAll('\\', '/');
  return [
    `# Add one animation to the Mak Buddy character "${character.name}"`,
    '',
    'Follow the skill `mak-buddy-gif` (.agents/skills/mak-buddy-gif/SKILL.md) from start to finish.',
    'Write the motion with the skill `mak-buddy-cute-motion` so it is as cute, funny and pretty as it can be.',
    '',
    `- Character id: \`${character.id}\``,
    `- Character folder: \`${dir}\``,
    `- Reference image: \`${dir}/${character.reference}\``,
    `- Animation name: ${label}`,
    `- Animation type: \`${type}\``,
    `- What the user asked for: ${description || label}`,
    '',
    'The result is a GIF with no background, registered in the character\'s `character.json`. Mak Buddy picks it up by itself.',
    'When it is in place, play it once and tell the user through her:',
    '',
    '```bash',
    `node projects/mak-buddy/bin/buddy.mjs anim <new animation id>`,
    `node projects/mak-buddy/bin/buddy.mjs say "Animasi barunya sudah jadi, lihat deh!" --mood senang`,
    '```',
    '',
  ].join('\n');
}

// ---------- ipc ----------

function runTool(script, args, onLine) {
  return new Promise(resolve => {
    const child = spawn(process.execPath, [path.join(store.ROOT, 'tools', script), ...args], { cwd: store.ROOT, env: { ...process.env, ELECTRON_RUN_AS_NODE: '1' }, windowsHide: true });
    let tail = '';
    const feed = chunk => { tail += chunk; const lines = tail.split(/\r?\n/); tail = lines.pop(); for (const text of lines) if (text.trim()) onLine(text.trim()); };
    child.stdout.on('data', feed); child.stderr.on('data', feed);
    child.on('error', error => resolve({ ok: false, error: error.message }));
    child.on('close', code => resolve({ ok: code === 0 }));
  });
}

function registerIpc() {
  const handle = (name, fn) => ipcMain.handle(name, async (_event, ...args) => fn(...args));
  handle('state', () => fullState());
  ipcMain.on('ignore', (_event, flag) => { if (petWin && !petWin.isDestroyed()) petWin.setIgnoreMouseEvents(!!flag, { forward: true }); });
  ipcMain.on('focusable', (_event, flag) => {
    if (!petWin || petWin.isDestroyed()) return;
    petWin.setFocusable(!!flag);
    if (flag) petWin.focus();
    petWin.setAlwaysOnTop(true, 'screen-saver');
  });
  ipcMain.on('drag-start', (_event, { ox, oy }) => {
    stopMotion(); clearInterval(dragTimer);
    dragTimer = setInterval(() => { const cursor = screen.getCursorScreenPoint(); place(cursor.x - ox, cursor.y - oy); }, 16);
    if (settings.interactions.liftReaction) reactTo('lift');
  });
  ipcMain.on('drag-end', () => { clearInterval(dragTimer); dragTimer = null; settle(); });
  handle('walk', ({ dir = 1, distance = 200, speed = 60, target } = {}) => {
    if (target) {
      const range = rangeX(), area = workArea();
      const goal = target === 'cursor' ? screen.getCursorScreenPoint().x - geo.w / 2 : target === 'left' ? range.min + 40 : target === 'right' ? range.max - 40 : area.x + (area.width - geo.w) / 2;
      dir = goal >= pos.x ? 1 : -1; distance = Math.abs(goal - pos.x);
    }
    return startWalk({ dir: dir >= 0 ? 1 : -1, distance: clamp(Number(distance) || 0, 0, 6000), speed: clamp(Number(speed) || 60, 10, 600) });
  });
  ipcMain.on('walk-stop', () => { stopMotion(); savePosition(); });
  ipcMain.on('open-panel', (_event, tab) => openPanel(tab));
  ipcMain.on('close-panel', () => { if (panelWin && !panelWin.isDestroyed()) panelWin.close(); });
  ipcMain.on('react', (_event, kind) => { if (['pat', 'greet', 'drop', 'wake'].includes(kind)) reactTo(kind); });
  handle('models', (agentId, refresh) => brain.listModels(String(agentId || settings.agent), { refresh: !!refresh }));
  handle('ask', text => ask(String(text || '').slice(0, 2000)));
  handle('say', payload => perform(payload || {}));
  ipcMain.on('preview', (_event, id) => send('play', { id }));

  handle('settings-save', patch => {
    const before = settings;
    settings = store.saveSettings(patch || {});
    if (before.size !== settings.size || before.gravity !== settings.gravity) applyGeometry();
    if (before.character !== settings.character) { loadCharacter(); buildTray(); }
    if (before.interactions.chatter !== settings.interactions.chatter) scheduleChatter();
    broadcast();
    return fullState();
  });
  handle('autostart', flag => {
    app.setLoginItemSettings({ openAtLogin: !!flag, path: process.execPath, args: app.isPackaged ? [] : [store.ROOT] });
    return app.getLoginItemSettings().openAtLogin;
  });
  handle('char-create', ({ name, persona, cutout, original, originalExt }) => {
    const created = store.createCharacter({ name, persona, cutout: Buffer.from(cutout), original: original ? Buffer.from(original) : null, originalExt });
    settings = store.saveSettings({ character: created.id });
    loadCharacter(); buildTray(); broadcast();
    return created.id;
  });
  handle('char-cutout', (id, bytes) => {
    const dir = store.characterDir(id);
    fs.mkdirSync(path.join(dir, 'ref'), { recursive: true });
    fs.writeFileSync(path.join(dir, 'ref', 'cutout.png'), Buffer.from(bytes));
    store.saveCharacter(id, { image: 'ref/cutout.png' });
    if (character && character.id === id) { character = store.loadCharacter(id); buildTray(); }
    broadcast();
  });
  handle('char-save', (id, patch) => {
    const allowed = {};
    for (const key of ['name', 'persona', 'accent', 'voice', 'lines', 'animations']) if (patch && key in patch) allowed[key] = patch[key];
    store.saveCharacter(id, allowed);
    if (character && character.id === id) character = store.loadCharacter(id);
    broadcast();
  });
  handle('char-remove', id => {
    // Moved aside, never deleted: the folder can be put back by hand.
    const from = store.characterDir(id), trash = path.join(store.DATA_DIR, 'trash');
    fs.mkdirSync(trash, { recursive: true });
    fs.renameSync(from, path.join(trash, `${id}-${Date.now()}`));
    if (settings.character === id) { settings = store.saveSettings({ character: '' }); loadCharacter(); buildTray(); }
    broadcast();
  });
  handle('anim-import', async ({ label, type }) => {
    if (!character) throw new Error('Pick a character first.');
    const picked = await dialog.showOpenDialog(panelWin, { title: 'Pick an animation', properties: ['openFile'], filters: [{ name: 'Animation', extensions: ['gif', 'webp', 'apng', 'png', 'webm'] }] });
    if (picked.canceled || !picked.filePaths[0]) return null;
    store.addAnimationFile(character.id, picked.filePaths[0], { label, type });
    character = store.loadCharacter(character.id); broadcast();
    return true;
  });
  handle('anim-remove', animationId => { if (!character) return; store.removeAnimation(character.id, animationId); character = store.loadCharacter(character.id); broadcast(); });
  handle('anim-request', async ({ label, description, type }) => {
    if (!character) throw new Error('Pick a character first.');
    const result = await brain.startTask({ settings, title: `${character.name} · animasi ${label}`.slice(0, 80), brief: animationBrief({ label: String(label || 'animation').slice(0, 60), description: String(description || '').slice(0, 600), type: store.ANIMATION_TYPES[type] ? type : 'fidget' }) });
    const picked = line('task');
    if (picked) perform(picked);
    return result;
  });
  // ElevenLabs voice work (design, use, voice, render) through tools/make-voice.mjs,
  // which goes through the workspace's scripts/elevenlabs/voices.mjs.
  handle('voice-run', async (command, extra = {}) => {
    if (!character) throw new Error('Pick a character first.');
    if (!['design', 'use', 'voice', 'render', 'add'].includes(command)) throw new Error('Unknown voice command.');
    const args = [command, '--character', character.id];
    for (const [key, value] of Object.entries(extra)) if (['description', 'preview', 'id', 'name', 'force', 'lang', 'owner'].includes(key) && value !== undefined && value !== '') args.push(`--${key}`, String(value));
    const output = [];
    const result = await runTool('make-voice.mjs', args, text => { output.push(text); if (panelWin && !panelWin.isDestroyed()) panelWin.webContents.send('progress', text); });
    character = store.loadCharacter(character.id) || character;
    broadcast();
    return { ...result, last: output.slice(-3).join('\n') };
  });
  handle('play-line', (kind, index) => {
    const entries = character?.lines?.[kind];
    const entry = Array.isArray(entries) ? entries[index] : null;
    if (entry) perform({ ...voice.lineIn(character, entry, voice.langOf(settings)), event: kind });
  });
  ipcMain.on('quit', () => { quitting = true; app.quit(); });
}

// ---------- control api ----------

function startApi() {
  const routes = {
    'GET state': () => ({
      character: character && { id: character.id, name: character.name, reference: character.reference, folder: store.characterDir(character.id) },
      animations: (character?.animations || []).map(({ id, label, type, file, loop, missing }) => ({ id, label, type, file, loop, missing })),
      moods: settings.moods.map(({ id, label }) => ({ id, label })),
      agent: settings.agent, hidden, busy: asking, voiceLanguage: voice.langOf(settings), voices: character?.voice?.eleven || {}, lines: Object.keys(voice.KINDS),
    }),
    'POST say': body => perform({ say: String(body.text || body.say || '').slice(0, 400), mood: String(body.mood || 'normal'), anim: String(body.anim || ''), go: String(body.go || '') }),
    'POST line': body => { const picked = line(String(body.kind || '')); if (!picked) throw new Error('No such line.'); return perform({ ...picked, event: String(body.kind) }); },
    'POST anim': body => { send('play', { id: String(body.id || '') }); return { ok: true }; },
    'POST ask': body => ask(String(body.text || '').slice(0, 2000)),
    'POST reload': () => { settings = store.loadSettings(); loadCharacter(); buildTray(); broadcast(); return { ok: true }; },
    'POST show': () => { setHidden(false); return { ok: true }; },
    'POST hide': () => { setHidden(true); return { ok: true }; },
    'POST character': body => { if (!store.loadCharacter(String(body.id || ''))) throw new Error('Character not found.'); settings = store.saveSettings({ character: body.id }); loadCharacter(); buildTray(); broadcast(); return { ok: true }; },
    'POST panel': body => { openPanel(String(body.tab || 'characters')); return { ok: true }; },
    'POST quit': () => { setTimeout(() => { quitting = true; app.quit(); }, 100); return { ok: true }; },
  };
  if (DEBUG) {
    Object.assign(routes, {
      'POST shot': async body => {
        const win = body.win === 'panel' ? panelWin : petWin;
        if (!win) throw new Error('That window is not open.');
        const file = path.join(store.DATA_DIR, 'tmp', `shot-${body.win === 'panel' ? 'panel' : 'pet'}-${Date.now()}.png`);
        fs.mkdirSync(path.dirname(file), { recursive: true });
        fs.writeFileSync(file, (await win.webContents.capturePage()).toPNG());
        return { file, bounds: win.getBounds() };
      },
      'POST input': async body => {
        const win = body.win === 'panel' ? panelWin : petWin;
        for (const event of body.events || []) {
          if (event.wait) { await new Promise(resolve => setTimeout(resolve, event.wait)); continue; }
          win.webContents.sendInputEvent(event);
        }
        return { ok: true, bounds: win.getBounds() };
      },
      'POST eval': async body => ({ result: await (body.win === 'panel' ? panelWin : petWin).webContents.executeJavaScript(String(body.code || ''), true) }),
      'POST drop': body => { stopMotion(); place(pos.x, workArea().y + (Number(body.y) || 0)); send('motion-start', { kind: 'drag-test' }); settle(); return { ok: true }; },
      'GET metrics': () => ({ processes: app.getAppMetrics().map(item => ({ type: item.type, name: item.name || '', memoryMB: Math.round(item.memory.workingSetSize / 1024), cpu: +item.cpu.percentCPUUsage.toFixed(1) })), bounds: petWin?.getBounds() }),
    });
  }
  server = api.start({ dataDir: store.DATA_DIR, routes });
}

// ---------- app ----------

if (!app.requestSingleInstanceLock()) app.quit();
else {
  app.on('second-instance', () => { setHidden(false); openPanel('characters'); });
  app.whenReady().then(() => {
    protocol.handle('buddy', request => {
      const url = new URL(request.url);
      const parts = decodeURIComponent(url.pathname).split('/').filter(Boolean);
      const [area, ...rest] = parts;
      try {
        let file;
        if (area === 'ui') file = store.inside(UI_DIR, rest.join('/'));
        else if (area === 'c') file = store.inside(store.characterDir(rest[0]), rest.slice(1).join('/'));
        else return new Response('Not found', { status: 404 });
        return net.fetch(pathToFileURL(file).toString(), { headers: { 'cache-control': 'no-cache' } });
      } catch { return new Response('Not found', { status: 404 }); }
    });
    // No page needs the camera, microphone or anything else.
    session.defaultSession.setPermissionRequestHandler((_contents, _permission, callback) => callback(false));
    registerIpc();
    loadCharacter();
    createPet();
    buildTray();
    startApi();
    scheduleChatter();
    screen.on('display-metrics-changed', () => { if (settings.gravity && !motion && !dragTimer) place(pos.x, groundY()); });
    if (settings.showPickerAtStart || !character) openPanel('characters');
  });
  app.on('window-all-closed', () => { /* The tray keeps the app alive while she is hidden. */ });
  app.on('before-quit', () => { quitting = true; clearTimeout(chatterTimer); if (watcher) watcher.close(); if (server) server.close(); });
}
