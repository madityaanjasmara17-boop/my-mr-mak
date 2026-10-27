#!/usr/bin/env node
// Creates a Workspace card with the five workflow documents (GDD, visuals,
// execution log, map blueprint, execution plan), or adds the missing ones to an
// existing card. Existing files are never overwritten.
//
//   node scripts/new-project-card.mjs --title "War Game" --group "War Game"
//   node scripts/new-project-card.mjs --id parasite-extinction-protocol
//   node scripts/new-project-card.mjs --check parasite-extinction-protocol
import path from 'node:path';
import { readFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { checkProjectCard, scaffoldProjectCard } from '../desktop/service/project-card.mjs';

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
  console.log('Usage: node scripts/new-project-card.mjs --title "<title>" [--id <id>] [--group "<chat group>"] [--description "..."] [--category project]\n       node scripts/new-project-card.mjs --check <id>');
  process.exit(1);
}
const result = await scaffoldProjectCard(repo, { id: text(args.id), title: text(args.title), description: text(args.description), category: text(args.category) || 'project', chatGroup: text(args.group) || null });
console.log(JSON.stringify({ created: result.created, id: result.entity.id, folder: `workspace/${result.entity.folder}`, steps: result.entity.steps.map(step => `${step.name} → ${step.path}`), chatGroup: result.entity.chatGroup || null, todo: [...result.check.missing, ...result.check.unfinished] }, null, 2));
