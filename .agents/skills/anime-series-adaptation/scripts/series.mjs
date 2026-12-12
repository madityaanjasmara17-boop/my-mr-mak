#!/usr/bin/env node
// anime-series-adaptation: the series bible and its checks. The novel runs 1-4
// arcs ahead of the anime, one arc becomes 1-6 episodes of 21:00, and once
// episode 6 exists the OP, the ED and both songs must exist too.
//
//   node series.mjs init     --series <slug>
//   node series.mjs check    --series <slug>
//   node series.mjs sheet    --series <slug> [--card workspace/<folder>]
//   node series.mjs scaffold --series <slug> [--episode E01]
//   node series.mjs songs    --series <slug>
//
// --root <dir> (or MRMAK_SERIES_ROOT) changes the series root; default <workspace>/mr_mak,
// the same root as anime-director and blender-flow-vids-director. Episode konte
// files live at <root>/productions/<series>_eNN/konte.json.
import { existsSync } from 'node:fs';
import { mkdir, readFile, writeFile } from 'node:fs/promises';
import { execFileSync } from 'node:child_process';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const workspace = path.resolve(here, '../../../..');
const konteScript = path.resolve(here, '../../anime-director/scripts/konte.mjs');
const args = process.argv.slice(2);
const command = args[0];
const opt = (name, fallback) => {
  const i = args.indexOf(`--${name}`);
  return i > 0 && args[i + 1] && !args[i + 1].startsWith('--') ? args[i + 1] : fallback;
};
const flag = (name) => args.includes(`--${name}`);
const root = path.resolve(opt('root', process.env.MRMAK_SERIES_ROOT || path.join(workspace, 'mr_mak')));
const slug = (s) => String(s ?? '').toLowerCase().replace(/[^a-z0-9]+/g, '_').replace(/^_+|_+$/g, '') || 'x';
const rel = (p) => path.relative(workspace, p).replaceAll('\\', '/');

const EPISODE_SECONDS = 1260; // 21:00
const RUNTIME_TOLERANCE = 2;
const MIN_LEAD = 1;
const MAX_LEAD = 4;
const MAX_ARC_EPISODES = 6;
const BATCH_EPISODES = 6;
const REQUIRED_FROM_EPISODE = 6;
const TODO = 'MRMAK-TODO';
const ARC_STATUSES = ['written', 'planned'];
const EPISODE_STATUSES = ['planned', 'boarded', 'animated', 'voiced', 'done'];

function seriesDir(name) { return path.join(root, 'series', name); }
// A recorded file is written from the repository root (`mr_mak/series/<name>/…`)
// or from the series folder (`op_ed/op.mp3`); every base is tried, so a custom
// --root does not break the check.
function seriesFile(name, value) {
  if (path.isAbsolute(value)) return value;
  const candidates = [
    path.resolve(workspace, value),
    path.resolve(seriesDir(name), value),
    path.resolve(seriesDir(name), value.replace(/^.*?[\\/]series[\\/][^\\/]+[\\/]/, '')),
  ];
  return candidates.find((candidate) => existsSync(candidate)) ?? candidates[0];
}
function productionSlug(name, episode) { return `${name}_${slug(episode.id)}`; }
const novelFile = (arc) => String(arc.file ?? `${arc.id}.md`).replace(/^(?:\.\/)?novel[\\/]/i, '');
const novelPath = (arc) => `novel/${novelFile(arc)}`;
function epNumber(id) { const m = /^E(\d+)$/i.exec(String(id ?? '')); return m ? Number(m[1]) : NaN; }

export function parseSeconds(value, fps = 24) {
  if (typeof value === 'number') return value;
  const m = /^\s*(\d+)\s*\+\s*(\d+)\s*$/.exec(String(value ?? ''));
  if (m) return Number(m[1]) + Number(m[2]) / fps;
  const n = Number(value);
  return Number.isFinite(n) ? n : NaN;
}

export function sumKonte(konte) {
  let seconds = 0;
  let cuts = 0;
  for (const scene of konte.scenes ?? []) {
    for (const cut of scene.cuts ?? []) {
      const s = parseSeconds(cut.seconds, konte.fps ?? 24);
      if (Number.isFinite(s) && s > 0) { seconds += s; cuts++; }
    }
  }
  return { seconds, cuts };
}

function mmss(seconds) {
  const whole = Math.round(seconds * 100) / 100;
  const m = Math.floor(whole / 60);
  const s = whole - m * 60;
  const ss = Number.isInteger(s) ? String(s).padStart(2, '0') : s.toFixed(2).padStart(5, '0');
  return `${m}:${ss}`;
}

function wordCount(text) {
  return String(text).replace(/[#>*_`|~[\]()]|-{2,}/g, ' ').split(/\s+/).filter(Boolean).length;
}

async function loadSeries(name) {
  const file = path.join(seriesDir(name), 'series.json');
  if (!existsSync(file)) throw new Error(`no series bible: ${rel(file)} (run init first)`);
  try {
    return JSON.parse(await readFile(file, 'utf8'));
  } catch (error) {
    throw new Error(`the series bible is not valid JSON: ${rel(file)} (${error.message})`);
  }
}

function requireSeries() {
  const name = opt('series');
  if (!name) throw new Error('--series <slug> is required');
  return slug(name);
}

// ---------- check ----------
async function checkSeries(name, data) {
  const lines = [];
  const fail = (at, msg) => lines.push(`FAIL ${at}: ${msg}`);
  const warn = (at, msg) => lines.push(`WARN ${at}: ${msg}`);
  const info = (msg) => lines.push(`INFO ${msg}`);
  const dir = seriesDir(name);
  const stats = { arcs: 0, written: 0, episodes: 0, seconds: 0, cuts: 0, lead: null };

  for (const key of ['title', 'premise']) {
    const value = data[key];
    if (!value) fail('series', `${key} missing`);
    else if (String(value).includes(TODO)) fail('series', `${key} is still the starter template`);
  }

  const arcs = Array.isArray(data.novel?.arcs) ? data.novel.arcs : [];
  const arcsById = new Map();
  if (arcs.length < 2) fail('novel', 'the novel needs at least two arcs: the anime adapts one arc at a time while the novel stays ahead');
  for (const [i, arc] of arcs.entries()) {
    const at = `novel/${arc.id || `#${i + 1}`}`;
    if (!arc.id) fail(at, 'arc has no id');
    else if (arcsById.has(arc.id)) fail(at, 'duplicate arc id');
    else arcsById.set(arc.id, { ...arc, index: i });
    if (!Number.isInteger(arc.chapters) || arc.chapters < 1) fail(at, 'chapters must be a whole number of at least 1');
    if (!ARC_STATUSES.includes(arc.status)) fail(at, `status must be ${ARC_STATUSES.join(' or ')}`);
    if (!arc.summary || String(arc.summary).includes(TODO)) fail(at, 'summary missing: what happens, its turn, how it ends');
    const file = arc.file ? path.join(dir, 'novel', novelFile(arc)) : null;
    if (!file || !existsSync(file)) {
      if (arc.status === 'written') fail(at, `a written arc has no file (${novelPath(arc)}) — write the prose before the anime adapts it`);
    } else {
      const words = wordCount(await readFile(file, 'utf8'));
      if (arc.status === 'written' && words < 500) fail(at, `${words} words: an arc that drives 1-6 episodes must be real prose, not an outline`);
      else if (words < 2500) warn(at, `${words} words: thin for an arc the anime adapts`);
      else info(`${arc.id}: ${words} words`);
    }
    if (!Array.isArray(arc.canon) || !arc.canon.length) warn(at, 'no canon facts: record who knows what, what is broken or missing, and where the arc leaves the world');
  }
  stats.arcs = arcs.length;
  stats.written = arcs.filter((arc) => arc.status === 'written').length;

  const anime = data.anime ?? {};
  const declared = anime.current_arc;

  const characters = Array.isArray(data.characters) ? data.characters : [];
  const bible = new Map();
  if (!characters.length) fail('characters', 'no characters: every speaker and every face on screen needs a bible entry');
  for (const character of characters) {
    const at = `characters/${character.id ?? '#'}`;
    if (!character.id) fail(at, 'character has no id');
    else if (bible.has(character.id)) fail(at, 'duplicate character id');
    else bible.set(character.id, character);
    if (!character.label) fail(at, 'label missing (the name on screen)');
    if (!character.description || String(character.description).includes(TODO)) fail(at, 'description missing: age, face, hair, clothes, the one thing people recognise');
    if (!character.voice) warn(at, 'no fixed voice description: the Vids takes will drift between episodes');
    if (!['main', 'second', 'supporting', 'npc'].includes(character.role)) warn(at, 'role should be main, second, supporting or npc');
  }

  const episodes = Array.isArray(anime.episodes) ? anime.episodes : [];
  if (!episodes.length) fail('anime', 'no episodes: break the current arc into 1-6 episodes of 21:00');
  const opEd = anime.op_ed ?? {};
  const embedded = opEd.embedded === true;
  const embeddedSeconds = embedded ? Number(opEd.op?.seconds ?? 0) + Number(opEd.ed?.seconds ?? 0) : 0;
  const target = EPISODE_SECONDS - embeddedSeconds;
  if (embedded && !embeddedSeconds) warn('anime/op_ed', 'embedded is true but the OP/ED seconds are empty, so the episode budget is still 21:00');
  const byArc = new Map();
  const episodeIds = new Set();
  const numbers = [];

  for (const [i, episode] of episodes.entries()) {
    const at = `anime/${episode.id || `#${i + 1}`}`;
    if (!episode.id) fail(at, 'episode has no id (E01, E02, …)');
    else if (episodeIds.has(episode.id)) fail(at, 'duplicate episode id');
    else episodeIds.add(episode.id);
    const number = epNumber(episode.id);
    if (Number.isFinite(number)) numbers.push(number);
    else if (episode.id) warn(at, 'episode ids read E01, E02, …');
    if (!episode.title || String(episode.title).includes(TODO)) fail(at, 'title missing');
    if (!EPISODE_STATUSES.includes(episode.status)) fail(at, `status must be ${EPISODE_STATUSES.join(', ')}`);

    const arc = arcsById.get(episode.arc);
    if (!arc) fail(at, `arc "${episode.arc}" is not in the novel`);
    else {
      if (arc.status !== 'written') fail(at, `arc ${episode.arc} is not written yet: a chapter cannot be adapted before it exists`);
      if (!byArc.has(episode.arc)) byArc.set(episode.arc, []);
      byArc.get(episode.arc).push(episode);
    }

    const seconds = Number(episode.seconds ?? EPISODE_SECONDS);
    if (!Number.isFinite(seconds) || Math.abs(seconds - target) > RUNTIME_TOLERANCE) {
      fail(at, `seconds is ${episode.seconds ?? 'missing'}: an episode is ${mmss(target)}${embedded ? ' of story (21:00 minus OP and ED)' : ' (21:00)'}`);
    }
    stats.seconds += seconds;
    if (!Array.isArray(episode.chapters) || !episode.chapters.length) warn(at, 'no chapters listed: the episode cannot be traced to the novel, and the anime starts guessing');

    const production = productionSlug(name, episode);
    const kontePath = episode.konte ? path.resolve(workspace, episode.konte) : path.join(root, 'productions', production, 'konte.json');
    if (!existsSync(kontePath)) {
      if (['boarded', 'animated', 'voiced', 'done'].includes(episode.status)) fail(at, `status is ${episode.status} but there is no konte (${rel(kontePath)})`);
      else info(`${episode.id}: not started (no konte yet)`);
      continue;
    }

    let konte = null;
    try {
      konte = JSON.parse(await readFile(kontePath, 'utf8'));
    } catch (error) {
      fail(at, `the konte is not valid JSON (${rel(kontePath)})`);
    }
    if (!konte) continue;

    const sum = sumKonte(konte);
    stats.cuts += sum.cuts;
    if (!sum.cuts) fail(at, `the konte has no cuts yet (${rel(kontePath)})`);
    else if (Math.abs(sum.seconds - target) > RUNTIME_TOLERANCE) {
      fail(at, `the konte runs ${mmss(sum.seconds)} but the episode is ${mmss(target)}: ${sum.cuts} cuts, ${(sum.seconds / sum.cuts).toFixed(1)} s each`);
    } else info(`${episode.id}: ${sum.cuts} cuts, ${mmss(sum.seconds)}, average ${(sum.seconds / sum.cuts).toFixed(1)} s`);

    for (const character of konte.characters ?? []) {
      if (!bible.has(character.id)) fail(at, `character "${character.id}" is not in the series bible: the anime may not invent a character — write them into the novel and the bible first`);
    }
    for (const scene of konte.scenes ?? []) {
      for (const cut of scene.cuts ?? []) {
        for (const line of cut.dialogue ?? []) {
          if (line.who && !bible.has(line.who)) fail(at, `a line by "${line.who}" is not a bible character (${cut.id ?? 'a cut'})`);
        }
      }
    }

    if (!episode.konte && existsSync(konteScript)) {
      try {
        execFileSync(process.execPath, [konteScript, 'check', '--film', production, '--root', root], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] });
      } catch (error) {
        const report = String(error.stdout ?? '').split('\n').filter((line) => line.startsWith('FAIL'));
        for (const line of report.slice(0, 6)) fail(at, `directing check: ${line.replace(/^FAIL\s+\S+:\s*/, '')}`);
        if (report.length > 6) fail(at, `the directing check reports ${report.length} FAIL lines (node .agents/skills/anime-director/scripts/konte.mjs check --film ${production})`);
      }
    }
  }

  // The latest arc the anime has reached: the novel must be written 1-4 arcs
  // past it, and the next arc goes in the moment a batch is planned ("segera
  // lanjut novel arc agar tidak kebalap sama anime").
  const reached = [...byArc.entries()]
    .map(([id, list]) => ({ arc: arcsById.get(id), list }))
    .filter((item) => item.arc)
    .sort((a, b) => a.arc.index - b.arc.index)
    .pop();
  const batch = Number(anime.batch_episodes ?? BATCH_EPISODES);
  if (batch !== BATCH_EPISODES) warn('anime', `batch_episodes is ${batch}: "buat anime" / "lanjutkan anime" always makes ${BATCH_EPISODES} episodes`);
  if (declared) {
    if (reached && declared !== reached.arc.id) warn('anime', `current_arc says ${declared} but the newest episode adapts ${reached.arc.id}: update the field`);
    if (!arcsById.has(declared)) fail('anime', `current_arc "${declared}" is not a novel arc`);
    else if (!reached) info(`current arc ${declared} has no episodes planned yet`);
  }
  if (reached) {
    const lead = arcs.slice(reached.arc.index + 1).filter((arc) => arc.status === 'written');
    stats.lead = lead.length;
    if (lead.length < MIN_LEAD) {
      fail('novel', `the novel stops at ${reached.arc.id}, the arc now on screen: write the next arc now, before any more episodes — the novel stays 1-4 arcs ahead so the anime never has to guess`);
    } else if (lead.length > MAX_LEAD) {
      warn('novel', `${lead.length} written arcs beyond ${reached.arc.id}: keep it 1-4 ahead so a later episode can still steer the next arc`);
    } else {
      info(`${lead.length} written arc(s) ahead of ${reached.arc.id}: ${lead.map((arc) => arc.id).join(', ')}`);
    }
  }

  for (const arc of arcsById.values()) {
    const produced = byArc.get(arc.id) ?? [];
    if (produced.length > MAX_ARC_EPISODES) fail(`novel/${arc.id}`, `${produced.length} episodes: one arc is 1-6 episodes — split the arc or cut it down`);
    const planned = Number(arc.episodes ?? batch);
    if (arc.short) {
      if (planned > MAX_ARC_EPISODES) fail(`novel/${arc.id}`, `episodes is ${planned}: a short arc is still 1-${MAX_ARC_EPISODES}`);
      else info(`${arc.id} is a short arc: ${planned} episode(s) — ${arc.short}`);
    } else if (planned !== batch) {
      fail(`novel/${arc.id}`, `episodes is ${planned} while the batch is ${batch}: "buat anime" and "lanjutkan anime" make ${batch} episodes of 21:00, or record "short": "<why this arc is shorter>"`);
    }
    if (produced.length < planned) {
      info(`${arc.id}: ${produced.length} of ${planned} episodes planned (${planned - produced.length} still to write)`);
    }
    if (!Number.isInteger(arc.chapters) || arc.chapters < 1) continue;
    const used = new Map();
    for (const episode of produced) {
      for (const chapter of episode.chapters ?? []) {
        if (!Number.isInteger(chapter) || chapter < 1 || chapter > arc.chapters) fail(`anime/${episode.id}`, `chapter ${chapter} is outside ${arc.id} (1-${arc.chapters})`);
        else if (used.has(chapter)) fail(`anime/${episode.id}`, `chapter ${chapter} is already adapted in ${used.get(chapter)}: one chapter, one episode`);
        else used.set(chapter, episode.id);
      }
    }
    if (produced.length) {
      const missing = [];
      for (let chapter = 1; chapter <= arc.chapters; chapter++) if (!used.has(chapter)) missing.push(chapter);
      if (missing.length) warn(`novel/${arc.id}`, `chapters no episode adapts: ${missing.join(', ')} — adapt them or record why they are dropped`);
    }
  }

  stats.episodes = episodes.length;
  const highest = numbers.length ? Math.max(...numbers) : 0;
  const requiredFrom = Number(opEd.required_from_episode ?? REQUIRED_FROM_EPISODE);
  if (requiredFrom !== REQUIRED_FROM_EPISODE) warn('anime/op_ed', `required_from_episode is ${requiredFrom}: the rule is ${REQUIRED_FROM_EPISODE}`);
  // "Once episode 6 exists" means it is finished, not merely planned: the batch
  // warns while it is still in production and fails when it is called done.
  const due = highest >= requiredFrom;
  const batchDone = episodes.some((episode) => epNumber(episode.id) >= requiredFrom && episode.status === 'done');
  const report = (ok, at, msg) => (ok ? fail : warn)(at, msg);
  for (const kind of ['op', 'ed']) {
    const label = kind.toUpperCase();
    const song = opEd[kind] ?? {};
    const at = `anime/op_ed/${kind}`;
    if (!due) {
      if (song.audio || song.video) info(`${label} already made; it is due at episode ${requiredFrom}`);
      continue;
    }
    const blk = (msg) => report(batchDone, at, batchDone ? msg : `${msg} — due now, before the batch is called done`);
    if (!song.title || String(song.title).includes(TODO)) blk('title missing');
    if (!song.seconds) warn(at, 'seconds missing: a TV OP/ED runs about 90 s');
    else if (song.seconds < 60 || song.seconds > 120) warn(at, `${song.seconds} s is unusual: a TV ${label} runs about 90 s (60-120)`);
    if (!song.prompt) blk('song brief missing: genre, tempo, instruments, vocal type, mood, structure, language');
    if (!song.lyrics) warn(at, 'no lyrics yet: write them before generating, with the meaning beside each line');
    if (!song.audio) blk('no song file: make it with the ElevenLabs API (npm run voices -- music …)');
    else if (!existsSync(seriesFile(name, song.audio))) blk(`song file not found: ${song.audio}`);
    if (!song.video) blk('no video: every OP and ED is also a cut list through anime-director');
    else if (!existsSync(seriesFile(name, song.video))) blk(`video file not found: ${song.video}`);
  }
  if (due) info(embedded ? `OP ${opEd.op?.seconds ?? '?'} s + ED ${opEd.ed?.seconds ?? '?'} s are cut into every episode, so the story body is ${mmss(target)}` : 'OP and ED are separate videos, so every episode is 21:00 of story');
  if (episodes.length) info(`${episodes.length} episodes, ${mmss(stats.seconds)} of story planned, ${stats.cuts} cuts written so far`);

  return { ok: !lines.some((line) => line.startsWith('FAIL')), lines, stats };
}

// ---------- sheet ----------
function sheet(name, data, report) {
  const esc = (value) => String(value ?? '').replace(/\|/g, '\\|').replace(/\n/g, ' ');
  const arcs = data.novel?.arcs ?? [];
  const arcsById = new Map(arcs.map((arc) => [arc.id, arc]));
  const episodes = data.anime?.episodes ?? [];
  const lines = [`# ${data.title ?? name} — series bible`, ''];
  if (data.premise) lines.push(`**Premise:** ${data.premise}`, '');
  lines.push(`**Format:** anime series · one arc = 1-6 episodes · 21:00 per episode · the novel stays 1-4 arcs ahead`, '');
  lines.push('## Novel', '', '| ARC | TITLE | STATUS | CHAPTERS | FILE | SUMMARY |', '| --- | --- | --- | --- | --- | --- |');
  for (const arc of arcs) lines.push(`| ${esc(arc.id)} | ${esc(arc.title)} | ${esc(arc.status)} | ${esc(arc.chapters)} | ${esc(arc.file)} | ${esc(arc.summary)} |`);
  const currentIndex = arcs.findIndex((arc) => arc.id === data.anime?.current_arc);
  const ahead = currentIndex >= 0 ? arcs.slice(currentIndex + 1).filter((arc) => arc.status === 'written') : [];
  lines.push('', `Current anime arc: **${data.anime?.current_arc ?? '—'}** · written ahead: **${ahead.length}**${ahead.length ? ` (${ahead.map((arc) => arc.id).join(', ')})` : ''} — the rule is 1-4.`, '');
  lines.push('## Episodes', '', '| EP | TITLE | ARC | CHAPTERS | TIME | STATUS |', '| --- | --- | --- | --- | --- | --- |');
  for (const episode of episodes) {
    lines.push(`| ${esc(episode.id)} | ${esc(episode.title)} | ${esc(episode.arc)} | ${esc((episode.chapters ?? []).join(', '))} | ${mmss(Number(episode.seconds ?? EPISODE_SECONDS))} | ${esc(episode.status)} |`);
  }
  const opEd = data.anime?.op_ed ?? {};
  const highest = Math.max(0, ...episodes.map((episode) => epNumber(episode.id)).filter(Number.isFinite));
  lines.push('', '## Opening and ending', '', `Due once episode ${opEd.required_from_episode ?? REQUIRED_FROM_EPISODE} exists; the series is at episode ${highest}.`, '');
  lines.push('| | TITLE | LENGTH | SONG | VIDEO |', '| --- | --- | --- | --- | --- |');
  for (const kind of ['op', 'ed']) {
    const song = opEd[kind] ?? {};
    lines.push(`| ${kind.toUpperCase()} | ${esc(song.title ?? '—')} | ${esc(song.seconds ?? '—')} s | ${esc(song.audio ?? '—')} | ${esc(song.video ?? '—')} |`);
  }
  lines.push('', '## Characters', '', '| ID | NAME | ROLE | DESCRIPTION | VOICE |', '| --- | --- | --- | --- | --- |');
  for (const character of data.characters ?? []) lines.push(`| ${esc(character.id)} | ${esc(character.label)} | ${esc(character.role)} | ${esc(character.description)} | ${esc(character.voice)} |`);
  const canon = arcs.flatMap((arc) => (arc.canon ?? []).map((fact) => `${arc.id}: ${fact}`));
  lines.push('', '## Canon ledger', '');
  lines.push(...(canon.length ? canon.map((fact) => `- ${fact}`) : ['_No canon facts recorded yet._']));
  lines.push('', '## Checks', '', '```', ...report.lines, '```', '');
  return `${lines.join('\n')}\n`;
}

// ---------- commands ----------
async function registerCardTab(card, report) {
  const registryFile = path.join(workspace, 'workspace', 'workspace.json');
  const registry = JSON.parse(await readFile(registryFile, 'utf8'));
  const entity = (registry.entities ?? []).find((item) => `workspace/${item.folder}` === card.replace(/[\\/]+$/, '') || item.id === card);
  if (!entity) throw new Error(`no Workspace card for "${card}": register the card first (node scripts/new-project-card.mjs)`);
  entity.steps ??= [];
  const step = entity.steps.find((item) => item.path === 'series.md');
  if (step) step.name = '6 · Series bible';
  else entity.steps.push({ name: '6 · Series bible', path: 'series.md' });
  entity.updated = new Date().toISOString().slice(0, 10);
  await writeFile(registryFile, `${JSON.stringify(registry, null, 2)}\n`);
  return `workspace/${entity.folder}/series.md`;
}

async function main() {
  if (command === 'init') {
    const name = requireSeries();
    const dir = seriesDir(name);
    const file = path.join(dir, 'series.json');
    await mkdir(dir, { recursive: true });
    if (existsSync(file)) return console.log(`kept existing ${rel(file)}`);
    const template = JSON.parse(await readFile(path.join(here, 'series.example.json'), 'utf8'));
    template.series = name;
    await writeFile(file, `${JSON.stringify(template, null, 2)}\n`);
    return console.log(`edit ${rel(file)} and replace every ${TODO}\nnext: node .agents/skills/anime-series-adaptation/scripts/series.mjs check --series ${name}`);
  }
  if (command === 'check') {
    const name = requireSeries();
    const report = await checkSeries(name, await loadSeries(name));
    console.log(report.lines.join('\n'));
    if (!report.ok) process.exitCode = 1;
    return;
  }
  if (command === 'sheet') {
    const name = requireSeries();
    const data = await loadSeries(name);
    const report = await checkSeries(name, data);
    const card = opt('card');
    const out = card ? path.join(path.resolve(workspace, card), 'series.md') : path.join(seriesDir(name), 'series.md');
    await mkdir(path.dirname(out), { recursive: true });
    await writeFile(out, sheet(name, data, report));
    console.log(`wrote ${rel(out)}`);
    if (card) console.log(`tab ${await registerCardTab(card, report)}`);
    return;
  }
  if (command === 'scaffold') {
    const name = requireSeries();
    const data = await loadSeries(name);
    const only = opt('episode');
    const bible = new Map((data.characters ?? []).map((character) => [character.id, character]));
    let written = 0;
    for (const episode of data.anime?.episodes ?? []) {
      if (only && slug(episode.id) !== slug(only)) continue;
      const production = productionSlug(name, episode);
      const file = path.join(root, 'productions', production, 'konte.json');
      if (existsSync(file)) { console.log(`kept ${rel(file)}`); continue; }
      const characters = [...bible.values()].map((character) => ({
        id: character.id,
        label: character.label,
        role: character.role === 'supporting' ? 'npc' : character.role,
        height: character.height ?? 1.6,
        description: character.description,
        sheet: character.sheet ?? null,
        voice: character.voice ?? null,
      }));
      const konte = {
        film: production,
        title: `${data.title} — ${episode.id} ${episode.title ?? ''}`.trim(),
        fps: 24,
        resolution: [1920, 1080],
        logline: data.premise ?? '',
        theme: data.anime?.theme ?? '',
        style_refs: data.anime?.style_refs ?? [],
        look: {},
        environment_lock: '',
        characters,
        rooms: {},
        scenes: [],
      };
      await mkdir(path.dirname(file), { recursive: true });
      await writeFile(file, `${JSON.stringify(konte, null, 2)}\n`);
      written++;
      console.log(`wrote ${rel(file)}  (${characters.length} bible characters, ${mmss(Number(episode.seconds ?? EPISODE_SECONDS))})`);
    }
    return console.log(`${written} konte file(s) scaffolded; fill scenes and cuts, then run konte.mjs check`);
  }
  if (command === 'next') {
    const name = requireSeries();
    const data = await loadSeries(name);
    const arcs = data.novel?.arcs ?? [];
    const episodes = data.anime?.episodes ?? [];
    const batch = Number(data.anime?.batch_episodes ?? BATCH_EPISODES);
    const planned = new Set(episodes.map((episode) => epNumber(episode.id)));
    const arcCount = new Map();
    for (const episode of episodes) arcCount.set(episode.arc, (arcCount.get(episode.arc) ?? 0) + 1);
    const target = arcs.find((arc) => arc.status === 'written' && (arcCount.get(arc.id) ?? 0) < (arc.episodes ?? batch)) ?? null;
    const highest = Math.max(0, ...[...planned].filter(Number.isFinite));
    // The newest arc the anime has reached is what the novel lead is measured from.
    const reached = arcs.filter((arc) => (arcCount.get(arc.id) ?? 0) > 0).pop() ?? null;
    const lines = [`# Next batch — ${data.title ?? name}`, ''];
    if (target) {
      const have = arcCount.get(target.id) ?? 0;
      const need = (target.episodes ?? batch) - have;
      lines.push(`Arc **${target.id} — ${target.title ?? ''}** · ${have} of ${target.episodes ?? batch} planned · write ${need} more episodes of ${mmss(EPISODE_SECONDS)}.`, '');
      lines.push(`Trace every episode to \`${novelPath(target)}\`, then check the cuts with \`konte.mjs check\`.`, '');
      for (let i = 1; i <= need; i++) {
        const number = highest + i;
        lines.push(`- [ ] E${String(number).padStart(2, '0')} · ${mmss(EPISODE_SECONDS)} · arc ${target.id} · chapters: `);
      }
      lines.push('', '```bash', `node .agents/skills/anime-series-adaptation/scripts/series.mjs scaffold --series ${name}`, '```');
    } else {
      lines.push('Every written arc is fully planned. No new episodes until the next arc is prose.', '');
    }
    lines.push('', '## The novel, immediately after this batch', '');
    const ahead = reached ? arcs.slice(arcs.indexOf(reached) + 1).filter((arc) => arc.status === 'written').length : 0;
    lines.push(`Measured from **${reached?.id ?? 'nothing on screen yet'}**, the novel is **${ahead}** written arc(s) ahead. The rule is 1-4.`, '');
    const write = arcs.slice(reached ? arcs.indexOf(reached) + 1 : 0).filter((arc) => arc.status !== 'written').slice(0, Math.max(1, MIN_LEAD - ahead));
    if (ahead >= MIN_LEAD) lines.push(`Lead is fine. Do not write more than four arcs ahead; the next one due is ${arcs.slice(arcs.indexOf(reached) + 1 + ahead)[0]?.id ?? 'not planned yet'}.`);
    else lines.push(...write.map((arc) => `- [ ] Write \`${novelPath(arc)}\` (${arc.id}: ${arc.title ?? 'untitled'}), set status \`written\`, record its canon — before any more episodes.`));
    lines.push('', `Then: \`node .agents/skills/anime-series-adaptation/scripts/series.mjs check --series ${name}\``, '');
    const file = path.join(seriesDir(name), 'next-batch.md');
    await mkdir(path.dirname(file), { recursive: true });
    await writeFile(file, `${lines.join('\n')}\n`);
    console.log(lines.join('\n'));
    return;
  }
  if (command === 'songs') {
    const name = requireSeries();
    const data = await loadSeries(name);
    const opEd = data.anime?.op_ed ?? {};
    const seriesRoot = rel(seriesDir(name));
    const highest = Math.max(0, ...(data.anime?.episodes ?? []).map((episode) => epNumber(episode.id)).filter(Number.isFinite));
    const chair = (kind) => {
      const label = kind.toUpperCase();
      const song = opEd[kind] ?? {};
      const out = `${seriesRoot}/op_ed/${kind}.mp3`;
      const prompt = song.prompt || '<genre, BPM, instruments, vocal type, mood, structure, language>';
      return [
        `## ${label === 'OP' ? 'Opening (OP)' : 'Ending (ED)'}`,
        '',
        `- Title: ${song.title || TODO}`,
        `- Length: ${song.seconds ?? 90} s (TV size)`,
        `- Song brief: ${song.prompt || TODO}`,
        `- Lyrics: ${song.lyrics || `${TODO}: Japanese lines, one repeated hook, with the meaning beside each line`}`,
        `- ${label === 'OP' ? 'Promises the arc without spoiling past it; 3 signature images; the chorus lands on the title card' : 'One place, the cost of the arc, the last frame holds'}`,
        '',
        '```bash',
        `npm run voices -- music "${prompt}" --out ${out} --seconds ${song.seconds ?? 90}`,
        '```',
        '',
        'Two takes at least, keep the better one, then write the accepted file and manifest into `anime.op_ed.' + kind + '`.',
        '',
      ];
    };
    const lines = [
      `# ${data.title ?? name} — OP and ED brief`,
      '',
      `The series is at episode ${highest}.${highest < REQUIRED_FROM_EPISODE ? ` The rule says the OP and ED are made once episode ${REQUIRED_FROM_EPISODE} exists; this brief early is fine.` : ''}`,
      '',
      'The OP and the ED are two songs and two videos. Songs: ElevenLabs API only (`npm run voices`), never the website. Videos: their own e-konte through [anime-director](../anime-director/SKILL.md), 90 s, 18-30 cuts, no dialogue — so no film-voice-cast on them.',
      '',
      ...chair('op'),
      ...chair('ed'),
      '## After both exist',
      '',
      '```bash',
      `node .agents/skills/anime-series-adaptation/scripts/series.mjs check --series ${name}`,
      `node .agents/skills/anime-series-adaptation/scripts/series.mjs sheet --series ${name} --card workspace/<card folder>`,
      '```',
      '',
    ];
    const file = path.join(seriesDir(name), 'op_ed', 'song-brief.md');
    await mkdir(path.dirname(file), { recursive: true });
    await writeFile(file, `${lines.join('\n')}\n`);
    return console.log(`wrote ${rel(file)}`);
  }
  console.log('usage: node series.mjs init|check|sheet|scaffold|songs --series <slug> [--episode E01] [--card workspace/<folder>] [--root <dir>]');
  process.exitCode = command ? 1 : 0;
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  main().catch((error) => { console.error(error.message); process.exitCode = 1; });
}
