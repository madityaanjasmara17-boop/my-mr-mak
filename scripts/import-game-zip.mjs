#!/usr/bin/env node
// Imports a full game ZIP bundle (GDD PDFs/docs, visuals, audio/SFX/voices/BGM,
// maps, manifest, scripts, models) into a unified flexible Mr. Mak game project
// card with automatic Places (P1, P2, ...) support and realtime Execution Log.
//
// Usage:
//   node scripts/import-game-zip.mjs "C:\path\to\Game_Bundle.zip"
//   node scripts/import-game-zip.mjs "C:\path\to\Game_Bundle.zip" --title "Lantai 10: Permainan Lift" --group "Lantai 10"
import path from 'node:path';
import { stat } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { importGameZip } from '../desktop/service/zip-import.mjs';

const repo = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const args = { files: [] };
for (let i = 2; i < process.argv.length; i++) {
  const token = process.argv[i];
  if (!token.startsWith('--')) { args.files.push(token); continue; }
  const next = process.argv[i + 1];
  if (next !== undefined && !next.startsWith('--')) { args[token.slice(2)] = next; i++; }
  else args[token.slice(2)] = true;
}

const zipArg = args.zip || args.file || args.files[0];
if (!zipArg) {
  console.error('Usage: node scripts/import-game-zip.mjs "<path-to-bundle.zip>" [--title "<Game Title>"] [--id "<card-id>"] [--group "<Chat Group>"] [--description "..."]');
  process.exit(1);
}

const zipPath = path.resolve(zipArg);
if (!(await stat(zipPath).catch(() => null))?.isFile()) {
  console.error(`ZIP file not found: ${zipPath}`);
  process.exit(1);
}

const result = await importGameZip(repo, {
  zipPath,
  title: typeof args.title === 'string' ? args.title : undefined,
  id: typeof args.id === 'string' ? args.id : undefined,
  group: typeof args.group === 'string' ? args.group : undefined,
  description: typeof args.description === 'string' ? args.description : undefined,
  trigger: typeof args.trigger === 'string' ? args.trigger : 'User',
});

console.log(JSON.stringify({
  created: result.created,
  id: result.entity.id,
  title: result.entity.title,
  folder: result.folder,
  assetsFolder: result.assetsFolder,
  duration: result.duration,
  counts: result.counts,
  places: result.places,
  tabs: result.entity.steps.map(s => ({ name: s.name, path: s.path, ...(s.place ? { place: `p${s.place}` } : {}), ...(s.kind ? { kind: s.kind } : {}) })),
}, null, 2));
