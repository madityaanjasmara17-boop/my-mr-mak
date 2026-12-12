#!/usr/bin/env node
// Creates a Workspace card with every document of its type, or adds the missing
// ones to an existing card. Existing files are never overwritten.
//
// The type is game (the GDD set), animation (characters, novel, manga, anime,
// series bible, log, plan, cast & voices) or other (notes, sources, log, plan).
// --type wins; --request carries the user's first message so the type can be
// read from it when the user did not name one.
//
//   node scripts/new-project-card.mjs --title "War Game" --group "War Game"
//   node scripts/new-project-card.mjs --title "Hujan di Menara" --type animation
//   node scripts/new-project-card.mjs --title "Hujan di Menara" --type animation --scope voices
//   node scripts/new-project-card.mjs --title "Hujan di Menara Episode 3" --scope episode
//   node scripts/new-project-card.mjs --id parasite-extinction-protocol --type game
//   node scripts/new-project-card.mjs --id my-series --type animation   (changes the type)
//   node scripts/new-project-card.mjs --title "Belajar Blender" --request "pelajari skill blender"
//   node scripts/new-project-card.mjs --check parasite-extinction-protocol
import path from 'node:path';
import { readFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { CARD_TYPE_KEYS, checkProjectCard, scaffoldProjectCard, slug } from '../desktop/service/project-card.mjs';

const repo = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const args = Object.fromEntries(process.argv.slice(2).reduce((pairs, value, index, list) => (value.startsWith('--') ? [...pairs, [value.slice(2), list[index + 1]?.startsWith('--') ? true : list[index + 1] ?? true]] : pairs), []));
const text = value => typeof value === 'string' ? value : undefined;

if (args.check) {
  const { entities } = JSON.parse(await readFile(path.join(repo, 'workspace', 'workspace.json'), 'utf8'));
  const entity = entities.find(item => item.id === args.check);
  if (!entity) { console.error(`No Workspace card with id ${args.check}`); process.exit(1); }
  const check = await checkProjectCard(repo, entity);
  console.log(JSON.stringify(check, null, 2));
  process.exit(check.missing.length || check.unfinished.length ? 2 : 0);
}
if (!text(args.id) && !text(args.title)) {
  console.log(`Usage: node scripts/new-project-card.mjs --title "<title>" [--type ${CARD_TYPE_KEYS.join('|')}] [--scope series|episode|voices] [--request "<first message>"] [--id <id>] [--group "<chat group>"] [--description "..."] [--category project]\n       --scope belongs to animation cards and picks their documents; it implies --type animation.\n       node scripts/new-project-card.mjs --check <id>`);
  process.exit(1);
}
const scope = text(args.scope);
// A scope chooses which documents a card carries. Pointing it at a card that
// already has another scope would quietly repurpose that card, so refuse and
// name the command that makes the card the user actually asked for.
if (scope) {
  const { entities } = JSON.parse((await readFile(path.join(repo, 'workspace', 'workspace.json'), 'utf8').catch(() => '{"entities":[]}')).replace(/^\uFEFF/, ''));
  const wantedTitle = text(args.title);
  const existing = (entities || []).find(item => item.id === text(args.id) || (wantedTitle && item.id === slug(wantedTitle)));
  if (existing && (existing.cardScope || 'series') !== scope) {
    const how = scope === 'voices'
      ? `node scripts/anime-cards.mjs --series "${existing.title}" --voices`
      : scope === 'episode'
        ? `node scripts/anime-cards.mjs --series "${existing.title}" --episode <n>`
        : `--scope series with a different --id`;
    console.error(`"${existing.title}" is already a ${existing.cardScope || 'series'} card. Run: ${how}\nTo make another card, give the new one its own --title or --id.`);
    process.exit(1);
  }
}
const result = await scaffoldProjectCard(repo, { id: text(args.id), title: text(args.title), description: text(args.description), category: text(args.category) || 'project', chatGroup: text(args.group) || null, cardType: text(args.type) || (scope ? 'animation' : undefined), scope, request: text(args.request) || '' });
console.log(JSON.stringify({ created: result.created, id: result.entity.id, type: result.entity.cardType, scope: result.check.scope, scopeLabel: result.check.scopeLabel, label: result.check.label, folder: `workspace/${result.entity.folder}`, documents: result.entity.steps.map(step => `${step.name} → ${step.path}`), chatGroup: result.entity.chatGroup || null, todo: [...result.check.missing, ...result.check.unfinished] }, null, 2));
