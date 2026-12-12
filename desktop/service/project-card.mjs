import { mkdir, readFile, stat, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { saveJson } from './util.mjs';
import { parseLatestLogEntry, realtimeLogStarter } from './realtime-log.mjs';

// A Workspace card has one of three types:
// - `game`: FLEXIBLE structure arranged by the AI depending on the GDD.
//   Only three core documents are mandatory (and updated in realtime):
//   GDD (including per-place GDDs P1, P2, ...), Execution Plan, and Execution Log.
//   Every other tab (Visuals, Audio & SFX, Map, NPCs, Lore, UI, etc.) is optional
//   and organized dynamically from the GDD / ZIP bundle.
// - `animation`: characters, novel, manga, anime, series bible, log, plan, cast & voices.
// - `other`: notes, sources, log and plan.

// Every document an animation card can carry. An animation card also has a
// scope: the series keeps all eight, an episode carries the episode itself with
// its cast, and a voices card carries only the voices. All three stay animation
// cards, so they look and work like every animation card before them.
const ANIMATION_DOCUMENTS = {
  characters: { short: 'Characters & roles', file: 'characters.html', match: /character|karakter|tokoh|role|peran/i, title: 'Characters and their roles', needsImages: true },
  novel: { short: 'Novel', file: 'novel.html', match: /novel|cerita|story|prosa/i, title: 'Novel: arcs, episodes and the story' },
  manga: { short: 'Manga', file: 'manga.html', match: /manga|mangga|komik|comic/i, title: 'Manga: arcs, chapters and pages' },
  anime: { short: 'Anime', file: 'anime.html', match: /anime|episode|episod/i, title: 'Anime: arcs, episodes and their titles' },
  bible: { short: 'Series bible', file: 'series.md', match: /bible|bibel|canon|kanon/i, title: 'Series bible' },
  log: { short: 'Execution log', file: 'execution-log.md', match: /\blog\b|catatan|journal/i, title: 'Execution log' },
  plan: { short: 'Execution plan', file: 'execution-plan.md', match: /\bplan\b|rencana|roadmap|milestone/i, title: 'Execution plan, start to finish' },
  cast: { short: 'Cast & voices', file: 'cast.html', match: /\bcast\b|voice|suara/i, title: 'Cast and voices' },
};
const animationDocuments = (keys, labels = {}) => keys.map((key, index) => ({ key, ...ANIMATION_DOCUMENTS[key], name: `${index + 1} · ${labels[key] || ANIMATION_DOCUMENTS[key].short}` }));

export const ANIMATION_SCOPES = {
  series: { label: 'Series', note: 'The whole animation: characters, the novel, the pages, the episodes, the bible and the voices.', documents: animationDocuments(['characters', 'novel', 'manga', 'anime', 'bible', 'log', 'plan', 'cast']) },
  episode: { label: 'Episode', note: 'One episode: its cast, its cuts, its voices, its log and its plan.', documents: animationDocuments(['characters', 'anime', 'cast', 'log', 'plan'], { anime: 'Episode' }) },
  voices: { label: 'Voices', note: 'The voices of the series: the cast and its samples, the log and the plan.', documents: animationDocuments(['characters', 'cast', 'log', 'plan']) },
};
export const ANIMATION_SCOPE_KEYS = Object.keys(ANIMATION_SCOPES);

export const CARD_TYPES = {
  game: {
    label: 'Game',
    flexible: true,
    note: 'Flexible tabs arranged from the GDD, with 3 mandatory realtime docs: GDD (incl. Places P1, P2, ...), Execution Plan, and Execution Log.',
    documents: [
      { key: 'gdd', name: 'GDD', file: 'gdd.html', kind: 'gdd', match: /\bgdd\b|game design|design doc|deskripsi/i, title: 'Game design document' },
      { key: 'plan', name: 'Execution plan', file: 'execution-plan.md', kind: 'plan', match: /\bplan\b|rencana|roadmap|milestone/i, title: 'Execution plan, start to finish' },
      { key: 'log', name: 'Execution log', file: 'execution-log.md', kind: 'log', match: /\blog\b|catatan|journal/i, title: 'Execution log (realtime)' },
    ],
  },
  animation: {
    label: 'Animation',
    note: 'A novel, manga or anime: characters, the story, the pages, the episodes and the voices.',
    documents: ANIMATION_SCOPES.series.documents,
  },
  other: {
    label: 'Other',
    note: 'Everything else: a skill, a link, a one-off task.',
    documents: [
      { key: 'notes', name: '1 · Notes', file: 'notes.md', match: /note|catatan/i, title: 'Notes' },
      { key: 'sources', name: '2 · Sources', file: 'sources.md', match: /source|sumber|link|referensi/i, title: 'Sources' },
      { key: 'log', name: '3 · Execution log', file: 'execution-log.md', match: /\blog\b|catatan|journal/i, title: 'Execution log' },
      { key: 'plan', name: '4 · Execution plan', file: 'execution-plan.md', match: /\bplan\b|rencana|roadmap|milestone/i, title: 'Execution plan, start to finish' },
    ],
  },
};
export const CARD_TYPE_KEYS = Object.keys(CARD_TYPES);
export const TODO_MARKER = 'MRMAK-TODO';

const report = (title, project, body) => `<!DOCTYPE html>
<html data-mak-report="document" lang="en"><head><meta charset="utf-8"/><meta content="width=device-width,initial-scale=1" name="viewport"/><title>${project} · ${title}</title><link href="../_shared/report.css" rel="stylesheet"/><link href="../_shared/examples.css" rel="stylesheet"/><script defer="" src="../_shared/report.js"></script></head>
<body><main class="container"><div class="eyebrow">${project}</div><h1>${title}</h1>
<!-- ${TODO_MARKER}: replace this whole block with the real content, then delete this comment. -->
${body}
</main></body></html>
`;

const indexTable = (head, row) => `<table><thead><tr>${head.map(cell => `<th>${cell}</th>`).join('')}</tr></thead><tbody><tr>${row.map(cell => `<td>${cell}</td>`).join('')}</tr></tbody></table>`;

const starters = {
  gdd: project => report('Game design document', project, '<p class="subtitle">Pitch, the one differentiator against the reference game with its clone-distance table (creative-edge skill), target players, core loop, mechanics, tutorial for new players, progression, economy, controls, UI, audio direction, monetization and technical notes. Roblox: the player is playing the moment they join, with no lobby, menu or anything else not asked for, plus the tutorial, admin commands, store and release page (roblox-gdd-ship skill).</p>'),
  visuals: project => report('Visuals: NPCs, models and props', project, '<p class="subtitle">Every NPC, character, model and prop as a generated image (Google Flow in AdFree Browser), with its prompt. Every 3D model (AI 3D or Blender) gets a preview, its route and its file path.</p>\n<div class="grid"></div>'),
  map: project => report('Map blueprint', project, '<p class="subtitle">Top-down map with zones, coordinates or stud sizes, spawn points, paths, landmarks and where each NPC and prop is placed.</p>'),
  characters: project => report('Characters and their roles', project, `<p class="subtitle">Every character of this animation, in order: <strong>main → supporting → recurring</strong>. One row each: its role in the story, what it wants, its personality, its look and its approved reference image. This list is canon for the novel, the manga, the anime and every voice; one-scene extras stay out.</p>
<h2>Main</h2>
${indexTable(['Character', 'Role in the story', 'What they want', 'Personality', 'Look'], ['—', '—', '—', '—', '—'])}
<h2>Supporting</h2>
${indexTable(['Character', 'Role in the story', 'What they want', 'Personality', 'Look'], ['—', '—', '—', '—', '—'])}
<h2>Recurring</h2>
${indexTable(['Character', 'Role in the story', 'What they want', 'Personality', 'Look'], ['—', '—', '—', '—', '—'])}
<h2>Reference images</h2>
<p>One front-view T-pose image per character from Google Flow in AdFree Browser, saved in this card and named by character.</p>
<div class="grid"></div>`),
  novel: project => report('Novel: arcs, episodes and the story', project, `<p class="subtitle">The story in prose, arc by arc. <strong>The index comes first</strong> — every arc, its chapters and the episode titles it becomes — and only then the chapters. The manga and the anime adapt this novel: a character, a place or a spoken line that is not here is never on screen.</p>
<h2>Arc and episode index</h2>
${indexTable(['Arc', 'Arc title', 'Chapters', 'Episodes', 'Episode titles', 'Status'], ['A1', '—', '1-8', '1-6', '—', 'planned'])}
<h2>Arc A1 · title</h2>
<h3>Chapter 1 · title</h3>
<p>Prose. Spoken lines stay whole in the prose; what stays inner is marked <code>(thought)</code>. Place, light, positions and sounds are written in words, because the manga and the anime are read off this prose.</p>
<h3>Canon</h3>
<p>Who knows what, what is broken or moved, who is missing after this arc.</p>`),
  manga: project => report('Manga: arcs, chapters and pages', project, `<p class="subtitle">The manga, panel by panel. <strong>The index comes first</strong> — arcs, chapters and their titles — then the pages: one image per page, its panel notes and every speech balloon written out. The manga adapts the novel, never the other way round.</p>
<h2>Arc and chapter index</h2>
${indexTable(['Arc', 'Chapter', 'Title', 'Adapts novel', 'Pages', 'Status'], ['A1', '1', '—', 'Chapter 1', '—', 'planned'])}
<h2>Pages</h2>
<p>Page 1 · panels 1-4, the balloon text beside each panel number.</p>
<div class="grid"></div>`),
  anime: project => report('Anime: arcs, episodes and their titles', project, `<p class="subtitle">The anime. <strong>The index comes first</strong> — arcs, episodes, their titles and their exact length — then each episode with its cuts, its cast, its song and its status. One arc becomes 1-6 episodes of exactly 21:00 (1260 s); "buat anime" and "lanjutkan anime" always make 6. Every episode adapts chapters that are already written in the novel.</p>
<h2>Arc and episode index</h2>
${indexTable(['Arc', 'Episode', 'Title', 'Length', 'Adapts chapters', 'Status'], ['A1', '1', '—', '21:00', '1-2', 'planned'])}
<h2>Episode 1 · title</h2>
<p>Five acts with a turn at ~5:00, ~10:00 and ~15:00; about 250-420 cuts at 3-5 s. The first minute promises, the last minute pays.</p>
<h2>Cast</h2>
<p>Who speaks in this episode — the same characters and the same voices as <code>characters.html</code> and <code>cast.html</code>.</p>`),
  bible: project => `# ${project} · Series bible

> **${TODO_MARKER}:** fill every section, then delete this line.

Canon for the novel, the manga, the anime and every voice. Nothing on screen exists outside this file and the novel.

## Story
- Premise: one sentence — who wants what, what blocks it, and the one thing that makes this story only this story.
- Genre and tone.
- The rule the world never breaks.

## Characters
One entry per character, in the same order as \`characters.html\`: id, role, height, look, personality, and the one fixed voice description that every prompt reuses.

## Arc and episode ledger
Every arc, its chapters, the episodes it became and their titles. The novel stays 1-4 arcs ahead of the anime.

## Canon ledger
Who knows what, what is broken or moved, who is missing, what changed for good.

## Voices
One fixed voice description per character. The first voice a character had in the first generated video is its sample in \`cast.html\`, and it never changes afterwards.
`,
  cast: project => report('Cast and voices', project, `<p class="subtitle">Every character with a line, in order: <strong>main → supporting → recurring</strong>. The sample beside each name is <strong>the first voice that character had in the first generated video</strong>: it is kept as it is, never re-made and never swapped, so the character sounds the same in every later video. Photo, topic, description, personality and the playable sample; one-scene extras stay out, listed in one line at the bottom.</p>
<div class="grid"></div>`),
  log: project => realtimeLogStarter(project),
  plan: project => `# ${project} · Execution plan

> **${TODO_MARKER}:** tailor this plan to the GDD (and each Place P1, P2, ... if multi-place), then delete this line.

**Mandatory realtime plan.** Update immediately whenever a task finishes, changes scope, or a new change is made (user-requested or AI-initiated). Tick \`- [x]\` only after verification.

## Phase 1 · GDD & Assets
- [ ] Review GDD and organize flexible project tabs based on what the game actually needs
- [ ] Prepare and verify visual and audio assets

## Phase 2 · Build
- [ ] Build core map, systems, NPCs/entities, and UI per GDD
- [ ] Studio-only admin panel (Roblox) and new-player tutorial

## Phase 3 · Verify & Release
- [ ] Playtest every feature, fix bugs, and update Execution Log in realtime
- [ ] Release checks and publish
`,
  'animation:plan': project => `# ${project} · Execution plan\n\n> **${TODO_MARKER}:** write the full plan from start to finish, then delete this line.\n\nTick an item (\`- [x]\`) only after it works and is checked.\n\n## Phase 1 · Story\n- [ ] Characters and their roles, with reference images\n- [ ] Novel arc written, and the next arc started (the novel stays 1-4 arcs ahead)\n- [ ] Arc and episode index written in the Novel, Manga and Anime tabs, titles included\n\n## Phase 2 · Manga\n- [ ] Chapter and page index in the Manga tab\n- [ ] Pages drawn, balloons written out\n\n## Phase 3 · Anime\n- [ ] Cast for every episode, taken from the character list\n- [ ] Every episode 21:00, made through the anime pipeline\n- [ ] Opening, ending and both songs once episode 6 exists\n\n## Phase 4 · Voices\n- [ ] First video generated, and every character's first voice kept as the sample in the Cast & voices tab\n- [ ] Every later video uses the same samples\n\n## Phase 5 · Check\n- [ ] Series check green, execution log up to date\n- [ ] Every tab reads right at desktop and phone width\n`,
  'animation:episode:anime': project => report('Episode', project, `<p class="subtitle">One episode, in order. <strong>The episode index comes first</strong> — the arc and episode it adapts, its title and its exact length (21:00) — then the cuts. Five acts with a turn at ~5:00, ~10:00 and ~15:00, about 250-420 cuts at 3-5 s, each with its shot, its place, its cast and its line. The first minute promises, the last minute pays.</p>
<h2>Episode index</h2>
${indexTable(['Arc', 'Episode', 'Title', 'Length', 'Adapts chapters', 'Status'], ['A1', '1', '—', '21:00', '1-2', 'planned'])}
<h2>Cuts</h2>
<p>Cut 1 · shot, place, cast, line. Every cut adapts a chapter that is already written in the novel.</p>
<h2>Cast in this episode</h2>
<p>The same characters and the same voice samples as the series card. No new voice in a later episode.</p>`),
  'animation:episode:plan': project => `# ${project} · Execution plan

> **${TODO_MARKER}:** write the full plan from start to finish, then delete this line.

Tick an item (\`- [x]\`) only after it works and is checked.

## Phase 1 · Prep
- [ ] The novel chapters this episode adapts are written and in canon
- [ ] Cut list written: five acts, a turn at ~5:00, ~10:00 and ~15:00
- [ ] Cast and voices taken from the series card, nothing new

## Phase 2 · Make
- [ ] Every cut made through the anime pipeline (Blender → Flow → Vids)
- [ ] Original Vids sound kept while generating, joined into one film
- [ ] Voice stage: voices separated, one track per character, every line back at its time, each voice matched to its series sample

## Phase 3 · Check
- [ ] Exactly 21:00, no black gap, every line matches the script
- [ ] Episode tab and execution log updated
`,
  'animation:voices:cast': project => report('Voices of the series', project, `<p class="subtitle">Every character of the series with a line, in order: <strong>main → supporting → recurring</strong>. The sample beside each name is <strong>the first voice that character had in the first generated video</strong>: it is kept as it is, never re-made and never swapped, so the character sounds the same in every later episode. Photo, the fixed voice description from the series bible, personality and the playable sample. One-scene extras stay out, listed in one line at the bottom.</p>
<div class="grid"></div>`),
  'animation:voices:plan': project => `# ${project} · Execution plan

> **${TODO_MARKER}:** write the full plan from start to finish, then delete this line.

Tick an item (\`- [x]\`) only after it works and is checked.

## Phase 1 · Cast
- [ ] Every character with a line, main → supporting → recurring
- [ ] One fixed voice description per character, matching the series bible

## Phase 2 · Samples
- [ ] First generated video: each character's first voice kept as its sample
- [ ] Voices tab filled: photo, description, personality, playable sample

## Phase 3 · Check
- [ ] No sample re-made or swapped in a later video
- [ ] Every episode uses these voices
`,
  'other:plan': project => `# ${project} · Execution plan\n\n> **${TODO_MARKER}:** write the full plan from start to finish, then delete this line.\n\nTick an item (\`- [x]\`) only after it works and is checked.\n\n## Phase 1 · Understand\n- [ ] Read what the user gave (link, file, question) and write it in Notes\n- [ ] Every source written in Sources with what it gave\n\n## Phase 2 · Do the task\n- [ ] The work itself, step by step\n\n## Phase 3 · Check\n- [ ] The result checked against the request\n- [ ] Execution log up to date\n`,
  notes: project => `# ${project} · Notes\n\n> **${TODO_MARKER}:** replace this block with the real notes, then delete this line.\n\nThis card is for work that is neither a game nor a novel/manga/anime: learning a skill, reading a link, a one-off task. Write what was asked in the user's words first, then the findings, then the decisions.\n\n## Request\n\n## What was found\n\n## Decisions\n\n## Open questions\n`,
  sources: project => `# ${project} · Sources\n\n> **${TODO_MARKER}:** list the first source, then delete this line.\n\nEvery link, file or book that was read, and what it gave. One row per source.\n\n| Source | What it is | What it gave | Checked |\n| --- | --- | --- | --- |\n`,
};

// A game plan and an animation or other plan are different work; the log is the same.
// An animation scope may add its own starter, e.g. an episode plan instead of a series plan.
const starterFor = (type, key, project, scope) => (starters[`${type}:${scope}:${key}`] || starters[`${type}:${key}`] || starters[key])(project);

// The type the card has, defaulting to `game` for cards made before types existed,
// and the scope of an animation card: the series when it never chose one.
export const cardTypeOf = entity => (entity?.cardType && CARD_TYPES[entity.cardType] ? entity.cardType : 'game');
export const cardScopeOf = entity => (cardTypeOf(entity) !== 'animation' ? null : (entity?.cardScope && ANIMATION_SCOPES[entity.cardScope] ? entity.cardScope : 'series'));
export const documentsFor = entity => {
  const scope = cardScopeOf(entity);
  return scope ? ANIMATION_SCOPES[scope].documents : CARD_TYPES[cardTypeOf(entity)].documents;
};

const stepKind = (step, documents) => {
  if (step?.kind && documents.some(item => item.key === step.kind)) return step.kind;
  const file = String(step.path || '').split(/[?#]/)[0].split(/[\\/]/).pop();
  const byFile = documents.find(item => item.file === file);
  if (byFile) return byFile.key;
  if (/\.pdf$/i.test(file || '') && /\bgdd\b/i.test(step.name || '')) return 'gdd';
  return documents.find(item => item.match.test(step.name || ''))?.key;
};

// Reads a card the way the Workspace does: which of its mandatory documents it has,
// which are still starters, how many flexible tabs & places it carries, and how far
// its execution plan and realtime log are updated.
export async function checkProjectCard(repo, entity) {
  const root = path.join(repo, 'workspace', entity.folder || '');
  const type = cardTypeOf(entity), scope = cardScopeOf(entity), documents = documentsFor(entity);
  const flexible = !!CARD_TYPES[type]?.flexible;
  const found = {};
  for (const step of entity.steps || []) {
    // Prefer project-wide core steps over place-scoped copies when resolving core slots.
    const kind = stepKind(step, documents);
    if (kind && (!found[kind] || (found[kind].place && !step.place))) found[kind] = step;
  }
  const places = Array.isArray(entity.places) ? entity.places : [];
  const result = {
    id: entity.id,
    folder: `workspace/${entity.folder}`,
    type,
    flexible,
    scope,
    scopeLabel: scope ? ANIMATION_SCOPES[scope].label : null,
    label: CARD_TYPES[type].label,
    total: documents.length,
    totalTabs: (entity.steps || []).length,
    placesCount: places.length,
    done: 0,
    missing: [],
    unfinished: [],
    plan: null,
    log: null,
    lastLog: null,
  };
  for (const item of documents) {
    const step = found[item.key];
    if (!step) {
      // A multi-place game card with valid place GDDs satisfies the GDD core requirement.
      if (item.key === 'gdd' && places.length && places.every(p => p.gddPath)) {
        const checks = await Promise.all(places.map(p => stat(path.join(root, p.gddPath)).then(s => s.isFile() && s.size > 0).catch(() => false)));
        if (checks.every(Boolean)) continue;
      }
      result.missing.push(item.name);
      continue;
    }
    const relPath = String(step.path).split(/[?#]/)[0];
    const file = path.join(root, relPath);
    if (/\.pdf$/i.test(relPath)) {
      const info = await stat(file).catch(() => null);
      if (!info?.isFile() || info.size < 4) result.unfinished.push(item.name);
      continue;
    }
    const text = await readFile(file, 'utf8').catch(() => '');
    if (!text.trim() || text.includes(TODO_MARKER)) result.unfinished.push(item.name);
    else if (item.needsImages && !/<img\b|\.(?:png|webp|jpe?g|glb)\b/i.test(text)) result.unfinished.push(`${item.name} (no images yet)`);
    if (item.key === 'plan') {
      const open = (text.match(/^\s*[-*] \[ \]/gm) || []).length, done = (text.match(/^\s*[-*] \[[xX]\]/gm) || []).length;
      result.plan = { path: `${result.folder}/${step.path}`, done, total: open + done, next: /^\s*[-*] \[ \]\s*(.+)$/m.exec(text)?.[1]?.trim().slice(0, 160) || null };
    }
    if (item.key === 'log') {
      result.log = `${result.folder}/${step.path}`;
      result.lastLog = parseLatestLogEntry(text);
    }
  }
  result.done = documents.length - result.missing.length;
  result.complete = !result.missing.length && !result.unfinished.length && !!result.plan && result.plan.total > 0 && result.plan.done === result.plan.total;
  return result;
}

export const slug = value => String(value || '').toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '').slice(0, 50);
const day = () => { const d = new Date(); return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`; };

// Which type the first message points at, when the user did not say it.
// Nothing that matches is `other`, not a guess.
const TYPE_WORDS = {
  animation: /\b(anime|manga|mangga|komik|comic|novel|cerita|story|episode|episod|arc|series|seri|film)\b/gi,
  game: /\b(game|gim|gdd|roblox|obby|gameplay|tycoon|simulator|horror|map|peta|level|quest|misi|boss|player)\b/gi,
};
export function detectCardType(text) {
  const value = String(text || '');
  const count = pattern => (value.match(pattern) || []).length;
  const animation = count(TYPE_WORDS.animation), game = count(TYPE_WORDS.game);
  if (!animation && !game) return 'other';
  if (animation === game) return value.search(TYPE_WORDS.game) < value.search(TYPE_WORDS.animation) ? 'game' : 'animation';
  return animation > game ? 'animation' : 'game';
}

// Creates a card with every document of its type, or adds the missing ones to an
// existing card. Existing files are never overwritten.
export async function scaffoldProjectCard(repo, { id, title, description = '', category = 'project', chatGroup = null, cardType, scope, request = '' } = {}) {
  const key = slug(id || title);
  if (!key) throw new Error('Give the project an id or title.');
  const wanted = String(cardType || '').toLowerCase().trim();
  if (wanted && !CARD_TYPES[wanted]) throw new Error(`Use one of these card types: ${CARD_TYPE_KEYS.join(', ')}.`);
  const wantedScope = String(scope || '').toLowerCase().trim();
  if (wantedScope && !ANIMATION_SCOPES[wantedScope]) throw new Error(`Use one of these animation scopes: ${ANIMATION_SCOPE_KEYS.join(', ')}.`);
  const registryFile = path.join(repo, 'workspace', 'workspace.json');
  const registry = JSON.parse(await readFile(registryFile, 'utf8').catch(() => '{"entities":[]}'));
  registry.entities ||= [];
  let entity = registry.entities.find(item => item.id === key);
  const created = !entity;
  if (!entity) {
    entity = { id: key, title: String(title || key).slice(0, 120), description: String(description).slice(0, 600), type: 'group', category, created: day(), updated: day(), folder: `${day()}_${key}`, steps: [], status: 'active' };
    registry.entities.unshift(entity);
  }
  if (chatGroup) entity.chatGroup = chatGroup;
  // An explicit type wins; otherwise only a new card reads its first message.
  // An existing card keeps the type it already has (`game` for the cards made
  // before types existed).
  if (wanted) entity.cardType = wanted;
  else if (created || !entity.cardType) entity.cardType = created ? detectCardType(`${title || entity.title} ${description || entity.description || ''} ${request}`) : cardTypeOf(entity);
  if (wantedScope) {
    if (cardTypeOf(entity) !== 'animation') throw new Error('The series, episode and voices scopes belong to animation cards.');
    entity.cardScope = wantedScope;
  }
  const folder = path.join(repo, 'workspace', entity.folder);
  await mkdir(folder, { recursive: true });
  const documents = documentsFor(entity);
  const scopeKey = cardScopeOf(entity);
  const kinds = new Set((entity.steps || []).map(step => stepKind(step, documents)));
  for (const item of documents) {
    if (kinds.has(item.key)) continue;
    const file = path.join(folder, item.file);
    if (!(await stat(file).catch(() => null))) await writeFile(file, starterFor(cardTypeOf(entity), item.key, entity.title, scopeKey), 'utf8');
    entity.steps ||= [];
    entity.steps.push({ name: item.name, path: item.file, ...(item.kind ? { kind: item.kind } : {}) });
  }
  // Flexible game cards preserve custom AI tab ordering; only put GDD first if just created,
  // and keep non-flexible types in their canonical document order.
  const opening = entity.steps[entity.defaultStep];
  if (!CARD_TYPES[cardTypeOf(entity)]?.flexible) {
    entity.steps.sort((a, b) => { const rank = step => { const index = documents.findIndex(item => item.key === stepKind(step, documents)); return index < 0 ? 99 : index; }; return rank(a) - rank(b); });
  }
  if (opening) entity.defaultStep = entity.steps.indexOf(opening);
  entity.updated = day();
  await saveJson(registryFile, registry);
  return { created, entity, check: await checkProjectCard(repo, entity) };
}
