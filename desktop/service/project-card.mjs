import { mkdir, readFile, stat, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { saveJson } from './util.mjs';

// Every project card carries the same five documents, in this order. Agents
// create all five even when the user only asks for one of them ("make a GDD").
export const WORKFLOW = [
  { key: 'gdd', name: '1 · GDD', file: 'gdd.html', match: /\bgdd\b|game design|design doc|deskripsi/i, title: 'Game design document' },
  { key: 'visuals', name: '2 · Visuals & models', file: 'visuals.html', match: /visual|image|gambar|model|concept|bestiary|character|npc|\bart\b/i, title: 'Visuals: NPCs, models and props' },
  { key: 'log', name: '3 · Execution log', file: 'execution-log.md', match: /\blog\b|catatan|journal/i, title: 'Execution log' },
  { key: 'map', name: '4 · Map blueprint', file: 'map-blueprint.html', match: /\bmap\b|blueprint|peta|layout|level design/i, title: 'Map blueprint' },
  { key: 'plan', name: '5 · Execution plan', file: 'execution-plan.md', match: /\bplan\b|rencana|roadmap|milestone/i, title: 'Execution plan, start to finish' },
];
export const TODO_MARKER = 'MRMAK-TODO';

const report = (title, project, body) => `<!DOCTYPE html>
<html data-mak-report="document" lang="en"><head><meta charset="utf-8"/><meta content="width=device-width,initial-scale=1" name="viewport"/><title>${project} · ${title}</title><link href="../_shared/report.css" rel="stylesheet"/><link href="../_shared/examples.css" rel="stylesheet"/><script defer="" src="../_shared/report.js"></script></head>
<body><main class="container"><div class="eyebrow">${project}</div><h1>${title}</h1>
<!-- ${TODO_MARKER}: replace this whole block with the real content, then delete this comment. -->
${body}
</main></body></html>
`;

const starters = {
  gdd: project => report('Game design document', project, '<p class="subtitle">Pitch, target players, core loop, mechanics, tutorial for new players, progression, economy, controls, UI, audio direction, monetization and technical notes. Roblox: the player is playing the moment they join, with no lobby, menu or anything else not asked for, plus the tutorial, admin commands, store and release page (roblox-gdd-ship skill).</p>'),
  visuals: project => report('Visuals: NPCs, models and props', project, '<p class="subtitle">Every NPC, character, model and prop as a generated image (Google Flow in AdFree Browser), with its prompt. Every 3D model (AI 3D or Blender) gets a preview, its route and its file path.</p>\n<div class="grid"></div>'),
  log: project => `# ${project} · Execution log\n\n> **${TODO_MARKER}:** add the first entry, then delete this line.\n\nNewest entry first. Add an entry after every finished piece of work: time, what was done, files and assets, how it was checked, and the next step.\n\n| Time | Done | Files / assets | Checked | Next |\n| --- | --- | --- | --- | --- |\n`,
  map: project => report('Map blueprint', project, '<p class="subtitle">Top-down map with zones, coordinates or stud sizes, spawn points, paths, landmarks and where each NPC and prop is placed.</p>'),
  plan: project => `# ${project} · Execution plan\n\n> **${TODO_MARKER}:** write the full plan from start to finish, then delete this line.\n\nTick an item (\`- [x]\`) only after it works and is checked. Keep every phase until the project is finished.\n\n## Phase 1 · Design\n- [ ] GDD\n- [ ] Visuals for every NPC, model and prop\n- [ ] Map blueprint\n\n## Phase 2 · Assets\n- [ ] Front T-pose image of every character and prop, numbered messages of at most 24 items each (Google Flow)\n- [ ] Asset list with each model's route: detailed → AI 3D, simple or hard for AI 3D (bottle, gentong, car, house) → Blender\n- [ ] Detailed models in Hunyuan 3D, one front image each, then every detail compared beside the reference and fixed (AI 3D + Blender)\n- [ ] Simple models one part at a time, details compared beside the reference at the same angle (Blender)\n- [ ] Rig and every animation keyed by hand, no video, fixes (Blender)\n- [ ] Save in assets/<game>/, upload (Open Cloud) and insert into the open Roblox Studio\n- [ ] Roblox: Studio-only admin panel with one command per system\n- [ ] Songs, music and sound effects (ElevenLabs API)\n- [ ] Character voices (MiniMax Audio website)\n\n## Phase 3 · Build\n- [ ] Map in the engine\n- [ ] Core systems\n- [ ] UI\n- [ ] Tutorial for new players, inside the real game\n\n## Phase 4 · Verify\n- [ ] Playtest every feature\n- [ ] Tutorial as a new player, and not shown again to a returning player\n- [ ] Fix every bug found\n\n## Phase 5 · Release (Roblox)\n- [ ] Icon, thumbnails, pass and product icons (Google Flow)\n- [ ] Game passes and developer products with regional pricing on, read back from Roblox\n- [ ] Release gate: admin panel removed, 0 left\n- [ ] Publish, page, public\n- [ ] Every check in the release list passes\n`,
};

const stepKind = step => WORKFLOW.find(item => item.match.test(`${step.name || ''} ${step.path || ''}`))?.key;

// Which of the five documents a card has, which are still starters, and how far
// its execution plan is ticked. Read-only; used by handoffs, digests and the UI.
export async function checkProjectCard(repo, entity) {
  const root = path.join(repo, 'workspace', entity.folder || '');
  const found = {};
  for (const step of entity.steps || []) { const kind = stepKind(step); if (kind && !found[kind]) found[kind] = step; }
  const result = { id: entity.id, folder: `workspace/${entity.folder}`, missing: [], unfinished: [], plan: null, log: null };
  for (const item of WORKFLOW) {
    const step = found[item.key];
    if (!step) { result.missing.push(item.name); continue; }
    const file = path.join(root, String(step.path).split(/[?#]/)[0]);
    const text = await readFile(file, 'utf8').catch(() => '');
    if (!text.trim() || text.includes(TODO_MARKER)) result.unfinished.push(item.name);
    else if (item.key === 'visuals' && !/<img\b|\.(?:png|webp|jpe?g|glb)\b/i.test(text)) result.unfinished.push(`${item.name} (no images yet)`);
    if (item.key === 'plan') {
      const open = (text.match(/^\s*[-*] \[ \]/gm) || []).length, done = (text.match(/^\s*[-*] \[[xX]\]/gm) || []).length;
      result.plan = { path: `${result.folder}/${step.path}`, done, total: open + done, next: /^\s*[-*] \[ \]\s*(.+)$/m.exec(text)?.[1]?.trim().slice(0, 160) || null };
    }
    if (item.key === 'log') result.log = `${result.folder}/${step.path}`;
  }
  result.complete = !result.missing.length && !result.unfinished.length && !!result.plan && result.plan.total > 0 && result.plan.done === result.plan.total;
  return result;
}

const slug = value => String(value || '').toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '').slice(0, 50);
const day = () => { const d = new Date(); return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`; };

// Creates a card with all five documents, or adds the missing ones to an existing
// card. Existing files are never overwritten.
export async function scaffoldProjectCard(repo, { id, title, description = '', category = 'project', chatGroup = null } = {}) {
  const key = slug(id || title);
  if (!key) throw new Error('Give the project an id or title.');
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
  const folder = path.join(repo, 'workspace', entity.folder);
  await mkdir(folder, { recursive: true });
  const kinds = new Set(entity.steps.map(stepKind));
  for (const item of WORKFLOW) {
    if (kinds.has(item.key)) continue;
    const file = path.join(folder, item.file);
    if (!(await stat(file).catch(() => null))) await writeFile(file, starters[item.key](entity.title), 'utf8');
    entity.steps.push({ name: item.name, path: item.file });
  }
  // Keep the five in workflow order; other tabs follow. The default tab stays the same tab.
  const opening = entity.steps[entity.defaultStep];
  entity.steps.sort((a, b) => { const rank = step => { const index = WORKFLOW.findIndex(item => item.key === stepKind(step)); return index < 0 ? 99 : index; }; return rank(a) - rank(b); });
  if (opening) entity.defaultStep = entity.steps.indexOf(opening);
  entity.updated = day();
  await saveJson(registryFile, registry);
  return { created, entity, check: await checkProjectCard(repo, entity) };
}
