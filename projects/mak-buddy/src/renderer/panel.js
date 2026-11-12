// Settings panel: characters, animations, voice and moods, the AI CLI, and the rest.
import { cutout } from './cutout.js';

const buddy = window.buddy;
const $ = id => document.getElementById(id);
const el = (tag, props = {}, ...children) => { const node = Object.assign(document.createElement(tag), props); node.append(...children.filter(child => child != null)); return node; };
let app = null;

// ---------- tabs ----------

function showTab(name) {
  for (const button of document.querySelectorAll('.tabs button')) button.setAttribute('aria-selected', String(button.dataset.tab === name));
  for (const page of document.querySelectorAll('.page')) page.classList.toggle('active', page.id === `tab-${name}`);
}
for (const button of document.querySelectorAll('.tabs button')) button.addEventListener('click', () => showTab(button.dataset.tab));
buddy.onTab(showTab);
showTab(decodeURIComponent(location.hash.slice(1)) || 'characters');
$('close').addEventListener('click', () => buddy.closePanel());
document.addEventListener('keydown', event => { if (event.key === 'Escape' && !event.target.closest('input, textarea')) buddy.closePanel(); });

const save = patch => buddy.saveSettings(patch).then(render);
const saveCharacter = patch => app.character && buddy.saveCharacter(app.character.id, patch);
const storedAnimations = () => app.character.animations.map(({ url, version, missing, ...animation }) => animation);

// ---------- characters ----------

function renderCharacters() {
  const grid = $('char-grid');
  grid.replaceChildren(...app.characters.map(item => {
    const card = el('div', { className: `char${item.id === app.settings.character ? ' on' : ''}`, title: item.name },
      el('img', { src: item.imageUrl, alt: '' }), el('span', { textContent: item.name }), el('small', { textContent: `${item.animations} animasi` }));
    const remove = el('button', { className: 'remove', textContent: '✕', title: 'Pindahkan ke sampah' });
    remove.addEventListener('click', async event => {
      event.stopPropagation();
      if (confirm(`Pindahkan "${item.name}" ke folder sampah? Bisa dikembalikan dari data/trash.`)) await buddy.removeCharacter(item.id);
    });
    card.append(remove);
    card.addEventListener('click', () => save({ character: item.id }));
    return card;
  }));
  if (!app.characters.length) grid.append(el('div', { className: 'empty', textContent: 'Belum ada karakter. Tambahkan di bawah.' }));
  $('add-char').open ||= !app.characters.length;
}

let newCut = null, newFile = null;
$('new-image').addEventListener('change', async () => {
  const file = $('new-image').files[0];
  newCut = null; newFile = file || null; $('new-save').disabled = true;
  if (!file) return;
  $('new-hint').textContent = 'Membuang background…'; $('new-hint').classList.remove('error');
  try {
    const result = await cutout(await createImageBitmap(file));
    newCut = result.blob;
    const bitmap = await createImageBitmap(result.blob), canvas = $('new-preview'), context = canvas.getContext('2d');
    const scale = Math.min(canvas.width / bitmap.width, canvas.height / bitmap.height);
    context.clearRect(0, 0, canvas.width, canvas.height);
    context.drawImage(bitmap, (canvas.width - bitmap.width * scale) / 2, (canvas.height - bitmap.height * scale) / 2, bitmap.width * scale, bitmap.height * scale);
    $('new-hint').textContent = 'Siap. Kalau background-nya masih ada, pakai gambar dengan background polos.';
    $('new-save').disabled = !$('new-name').value.trim();
  } catch (error) { $('new-hint').textContent = error.message; $('new-hint').classList.add('error'); }
});
$('new-name').addEventListener('input', () => { $('new-save').disabled = !(newCut && $('new-name').value.trim()); });
$('new-save').addEventListener('click', async () => {
  $('new-save').disabled = true;
  const ext = (/\.([a-z0-9]+)$/i.exec(newFile.name)?.[1] || 'png').toLowerCase();
  await buddy.createCharacter({ name: $('new-name').value.trim(), persona: $('new-persona').value.trim(), cutout: new Uint8Array(await newCut.arrayBuffer()), original: new Uint8Array(await newFile.arrayBuffer()), originalExt: ext });
  $('new-name').value = ''; $('new-persona').value = ''; $('new-image').value = ''; newCut = null;
  $('new-preview').getContext('2d').clearRect(0, 0, 160, 200);
  $('add-char').open = false;
});

// ---------- animations ----------

function renderAnimations() {
  const list = $('anim-list');
  const types = app.animationTypes;
  $('anim-type').replaceChildren(...Object.entries(types).map(([id, type]) => el('option', { value: id, textContent: type.label })));
  if (!$('anim-type').dataset.set) { $('anim-type').value = 'fidget'; $('anim-type').dataset.set = '1'; }
  if (!app.character) { list.replaceChildren(el('div', { className: 'empty', textContent: 'Pilih karakter dulu.' })); return; }
  const animations = app.character.animations;
  if (!animations.length) { list.replaceChildren(el('div', { className: 'empty', textContent: 'Belum ada animasi GIF. Dia tetap bergerak dengan gerakan bawaan sampai animasinya dibuat.' })); return; }
  list.replaceChildren(...animations.map((animation, index) => {
    const type = el('select', { title: 'Jenis' }, ...Object.entries(types).map(([id, item]) => el('option', { value: id, textContent: id, title: item.label })));
    type.value = animation.type;
    type.addEventListener('change', () => { const next = storedAnimations(); next[index] = { ...next[index], type: type.value, loop: types[type.value].loop }; saveCharacter({ animations: next }); });
    const moods = el('input', { value: (animation.moods || []).join(', '), placeholder: 'mood', title: 'Mood yang memakai animasi ini (pisah koma)', className: 'num' });
    moods.addEventListener('change', () => { const next = storedAnimations(); next[index] = { ...next[index], moods: moods.value.split(',').map(value => value.trim()).filter(Boolean) }; saveCharacter({ animations: next }); });
    const play = el('button', { className: 'small', textContent: '▶', title: 'Putar di karakter' });
    play.addEventListener('click', () => buddy.preview(animation.id));
    const remove = el('button', { className: 'small', textContent: '✕', title: 'Hapus (file pindah ke folder trash karakter)' });
    remove.addEventListener('click', () => { if (confirm(`Hapus animasi "${animation.label}"?`)) buddy.removeAnimation(animation.id); });
    return el('div', { className: 'item' },
      el('img', { src: animation.url, alt: '', loading: 'lazy' }),
      el('div', { className: 'grow' }, el('b', { textContent: animation.label || animation.id }), el('small', { className: animation.missing ? 'missing' : '', textContent: animation.missing ? 'file tidak ditemukan' : `${animation.id} · ${animation.loop ? 'berulang' : 'sekali lalu idle'}` })),
      type, moods, play, remove);
  }));
}

function animationStatus(text, error = false) { $('anim-status').textContent = text; $('anim-status').classList.toggle('error', error); }
$('anim-ai').addEventListener('click', async () => {
  const label = $('anim-name').value.trim();
  if (!label) return animationStatus('Beri nama animasinya dulu.', true);
  $('anim-ai').disabled = true; animationStatus('Mengirim tugas ke AI…');
  try {
    const result = await buddy.requestAnimation({ label, type: $('anim-type').value, description: $('anim-desc').value.trim() });
    animationStatus(result.via === 'mrmak' ? `Tugas dikirim ke chat baru di Mr. Mak. Animasi muncul sendiri di sini setelah jadi.` : `${result.detail} dibuka di terminal. Animasi muncul sendiri setelah jadi.`);
    $('anim-name').value = ''; $('anim-desc').value = '';
  } catch (error) { animationStatus(error.message, true); }
  finally { $('anim-ai').disabled = false; }
});
$('anim-import').addEventListener('click', async () => {
  try {
    const done = await buddy.importAnimation({ label: $('anim-name').value.trim(), type: $('anim-type').value });
    if (done) { animationStatus('Animasi ditambahkan.'); $('anim-name').value = ''; }
  } catch (error) { animationStatus(error.message, true); }
});

// ---------- voice ----------
// Recorded template lines only, in Indonesian, English and Japanese (ElevenLabs
// through tools/make-voice.mjs). Chat is silent.

function voiceStatus(text, error = false) { $('voice-status').textContent = text; $('voice-status').classList.toggle('error', error); }
async function runVoice(command, extra, busyText) {
  const buttons = [...document.querySelectorAll('#tab-voice button')];
  buttons.forEach(button => { button.disabled = true; });
  voiceStatus(busyText);
  const stop = buddy.onProgress(text => { if (/rendered|voice|BLOCKED|message|done|skipped/i.test(text)) voiceStatus(text.replace(/^.*[\\/]/, '').slice(0, 160)); });
  try {
    const result = await buddy.voiceRun(command, extra);
    if (result.ok) voiceStatus('Selesai.');
    else voiceStatus(/paid plan|paid_plan|payment/i.test(result.last || '') ? 'Butuh paket berbayar ElevenLabs untuk suara ini.' : (result.last || 'Gagal.'), true);
  } catch (error) { voiceStatus(error.message, true); }
  finally { stop(); renderVoice(); }
}
const assetUrl = file => `${app.character.imageUrl.split('/c/')[0]}/c/${app.character.id}/${file}`;
let previewAudio = null;
function listen(file) { previewAudio?.pause(); previewAudio = new Audio(assetUrl(file)); previewAudio.volume = Math.min(1, app.settings.voice.volume ?? 0.9); previewAudio.play(); }

function renderVoice() {
  const { settings, voice } = app;
  if (!app.character) return;
  $('voice-on').checked = settings.voice.enabled;
  $('voice-volume').value = settings.voice.volume ?? 0.9;
  $('voice-lang').replaceChildren(...Object.entries(voice.langs).map(([id, label]) => el('option', { value: id, textContent: label })));
  $('voice-lang').value = voice.lang;
  $('voice-render').hidden = voice.source === 'minimax';
  if (voice.source === 'minimax') voiceStatus('Suara dibuat di MiniMax Audio. Untuk merekam ulang, minta AI (skill mak-buddy-voice).');
  $('voice-langs').replaceChildren(...Object.entries(voice.langs).map(([id, label]) => {
    const current = voice.voices[id] || {};
    const redo = el('button', { className: 'small', textContent: 'Rekam' });
    redo.addEventListener('click', () => runVoice('render', { lang: id, force: true }, `Merekam kalimat ${label}…`));
    return el('div', { className: 'item' }, el('div', { className: 'grow' }, el('b', { textContent: label }), el('small', { textContent: current.name || current.voiceId || 'belum ada suara' })), voice.source === 'minimax' ? null : redo);
  }));
  $('voice-candidates').replaceChildren(...voice.candidates.map(item => {
    const play = el('button', { className: 'small', textContent: '▶' });
    play.addEventListener('click', () => listen(item.preview));
    const use = el('button', { className: 'small', textContent: 'Pakai' });
    use.addEventListener('click', () => runVoice('add', { lang: item.lang, owner: item.publicOwnerId, id: item.voiceId, name: `Mak Buddy ${app.character.name} ${item.lang}` }, `Menambahkan ${item.name}…`));
    return el('div', { className: 'item' }, el('div', { className: 'grow' }, el('b', { textContent: `${item.recommended ? '★ ' : ''}${item.name}` }), el('small', { textContent: `${voice.langs[item.lang] || item.lang} · ${item.pitchHz} Hz · ekspresi ${item.rangeSemitones}` })), play, use);
  }));
  const rows = [];
  for (const [kind, label] of Object.entries(voice.kinds)) {
    (voice.lines[kind] || []).forEach((line, index) => {
      const play = el('button', { className: 'small', textContent: '▶', title: line.audio ? 'Dengar' : 'Belum direkam', disabled: !line.audio });
      play.addEventListener('click', () => buddy.playLine(kind, index));
      rows.push(el('div', { className: 'item' }, el('div', { className: 'grow' }, el('b', { textContent: line.say }), el('small', { className: line.audio ? '' : 'missing', textContent: `${label} · ${line.mood}${line.audio ? '' : ' · belum direkam'}` })), play));
    });
  }
  $('line-list').replaceChildren(...(rows.length ? rows : [el('div', { className: 'empty', textContent: 'Belum ada kalimat template.' })]));

  const moods = settings.moods;
  $('mood-list').replaceChildren(...moods.map((mood, index) => {
    const update = patch => { const next = moods.map(item => ({ ...item })); next[index] = { ...next[index], ...patch }; save({ moods: next }); };
    const label = el('input', { value: mood.label, title: 'Nama' }); label.addEventListener('change', () => update({ label: label.value.trim() || mood.label }));
    const hint = el('input', { value: mood.hint || '', title: 'Kapan dipakai (untuk AI)', placeholder: 'kapan dipakai' }); hint.addEventListener('change', () => update({ hint: hint.value.trim() }));
    const remove = el('button', { className: 'small', textContent: '✕', title: 'Hapus mood ini', disabled: mood.id === 'normal' });
    remove.addEventListener('click', () => save({ moods: moods.filter((_, other) => other !== index) }));
    return el('div', { className: 'item' }, el('div', { className: 'grow' }, label, hint), remove);
  }));
}
$('mood-add').addEventListener('click', () => {
  const name = prompt('Nama mood baru (misal: cemburu)');
  if (!name) return;
  const id = name.toLowerCase().normalize('NFKD').replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '').slice(0, 30);
  if (!id || app.settings.moods.some(mood => mood.id === id)) return;
  save({ moods: [...app.settings.moods, { id, label: name.trim(), hint: '' }] });
});
$('voice-on').addEventListener('change', () => save({ voice: { enabled: $('voice-on').checked } }));
$('voice-volume').addEventListener('change', () => save({ voice: { volume: Number($('voice-volume').value) } }));
$('voice-lang').addEventListener('change', () => save({ voice: { language: $('voice-lang').value } }));
$('voice-render').addEventListener('click', () => runVoice('render', { lang: 'all', force: true }, 'Merekam semua kalimat dalam 3 bahasa…'));

// ---------- AI ----------

function renderAi() {
  const { settings, agents, character } = app;
  $('agent').replaceChildren(...agents.map(agent => el('option', { value: agent.id, textContent: `${agent.label}${agent.available ? '' : ' (tidak terpasang)'}` })));
  $('agent').value = settings.agent;
  loadModels();
  $('custom-cmd').value = settings.customCommand || '';
  $('custom-row').hidden = settings.agent !== 'custom';
  $('language').value = settings.language || 'Indonesian';
  $('task-runner').value = settings.taskRunner || 'auto';
  if (document.activeElement !== $('persona')) $('persona').value = character?.persona || '';
}
$('agent').addEventListener('change', () => save({ agent: $('agent').value, agentModel: '' }));
// The model list comes from the chosen CLI itself; the first entry is its fast default.
let modelsFor = '';
async function loadModels(refresh = false) {
  const agent = app.settings.agent, select = $('agent-model');
  if (!refresh && modelsFor === agent) { select.value = app.settings.agentModel || ''; return; }
  modelsFor = agent;
  select.disabled = true;
  select.replaceChildren(el('option', { value: '', textContent: 'Memuat daftar model…' }));
  const { models = [], fallback = '', error } = await buddy.models(agent, refresh).catch(problem => ({ error: problem.message }));
  if (modelsFor !== agent) return;
  const fast = models.find(model => model.id === fallback);
  const options = [el('option', { value: '', textContent: fallback ? `Bawaan cepat (${fast?.label || fallback})` : 'Bawaan CLI' })];
  for (const model of models) options.push(el('option', { value: model.id, textContent: model.label }));
  const saved = app.settings.agentModel || '';
  if (saved && !models.some(model => model.id === saved)) options.push(el('option', { value: saved, textContent: `${saved} (tersimpan)` }));
  select.replaceChildren(...options);
  select.value = saved;
  select.disabled = false;
  select.title = error ? `Daftar model tidak bisa dibaca: ${error}` : `${models.length} model dari CLI`;
}
$('agent-model').addEventListener('change', () => save({ agentModel: $('agent-model').value }));
$('model-refresh').addEventListener('click', () => loadModels(true));
$('custom-cmd').addEventListener('change', () => save({ customCommand: $('custom-cmd').value.trim() }));
$('language').addEventListener('change', () => save({ language: $('language').value.trim() || 'Indonesian' }));
$('task-runner').addEventListener('change', () => save({ taskRunner: $('task-runner').value }));
$('persona').addEventListener('change', () => saveCharacter({ persona: $('persona').value.trim() }));
$('ai-test').addEventListener('click', async () => {
  $('ai-test').disabled = true; $('ai-status').classList.remove('error'); $('ai-status').textContent = 'Menunggu jawaban…';
  const result = await buddy.ask('Halo! Kamu lagi apa?');
  $('ai-test').disabled = false;
  if (result.ok) $('ai-status').textContent = `Dijawab dalam ${(result.ms / 1000).toFixed(1)} s (mood ${result.mood}${result.anim ? `, animasi ${result.anim}` : ''}).`;
  else { $('ai-status').textContent = result.error; $('ai-status').classList.add('error'); }
});

// ---------- more ----------

function renderMore() {
  const { settings } = app;
  $('size').value = settings.size; $('activity').value = settings.activity;
  $('wander').checked = settings.wander; $('gravity').checked = settings.gravity; $('bubble').checked = settings.bubble;
  $('tap').value = settings.interactions.tap; $('double-tap').value = settings.interactions.doubleTap; $('chatter').value = settings.interactions.chatter;
  $('greet').checked = settings.interactions.greetOnStart; $('lift-react').checked = settings.interactions.liftReaction;
  $('picker').checked = settings.showPickerAtStart; $('autostart').checked = app.autostart;
}
$('size').addEventListener('change', () => save({ size: Number($('size').value) }));
$('activity').addEventListener('change', () => save({ activity: $('activity').value }));
for (const key of ['wander', 'gravity', 'bubble']) $(key).addEventListener('change', () => save({ [key]: $(key).checked }));
$('tap').addEventListener('change', () => save({ interactions: { tap: $('tap').value } }));
$('double-tap').addEventListener('change', () => save({ interactions: { doubleTap: $('double-tap').value } }));
$('chatter').addEventListener('change', () => save({ interactions: { chatter: $('chatter').value } }));
$('greet').addEventListener('change', () => save({ interactions: { greetOnStart: $('greet').checked } }));
$('lift-react').addEventListener('change', () => save({ interactions: { liftReaction: $('lift-react').checked } }));
$('picker').addEventListener('change', () => save({ showPickerAtStart: $('picker').checked }));
$('autostart').addEventListener('change', async () => { $('autostart').checked = await buddy.autostart($('autostart').checked); });
$('quit').addEventListener('click', () => buddy.quit());

// ---------- render ----------

function render(state) {
  app = state;
  const character = app.character;
  document.documentElement.style.setProperty('--accent', character?.accent || '#e0214a');
  $('top-face').src = character?.imageUrl || '';
  $('top-name').textContent = character?.name || 'Mak Buddy';
  const agent = app.agents.find(item => item.id === app.settings.agent);
  $('top-sub').textContent = character ? `${character.animations.length} animasi · otak: ${agent?.label || app.settings.agent}` : 'Pilih atau tambah karakter';
  renderCharacters(); renderAnimations(); renderVoice(); renderAi(); renderMore();
  return state;
}
buddy.onState(render);
buddy.state().then(render);
