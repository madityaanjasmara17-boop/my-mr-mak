#!/usr/bin/env node
// Realtime Execution Log & Execution Plan updater for any Workspace card.
// Always record what was just done, how long it took, whether it came from
// the user or AI initiative, files changed, verification, and next step.
//
// Examples:
//   node scripts/realtime-log.mjs --card lantai-10-permainan-lift --duration "2m 15s" --trigger user --done "Imported game ZIP bundle" --files "places/p1/gdd.pdf, places/p2/gdd.pdf" --checked "All 36 files verified" --next "Review P1 lobby GDD"
//   node scripts/realtime-log.mjs --card lantai-10-permainan-lift --place p2 --duration "40s" --trigger ai --done "Fixed audio preload on P2 sound bank" --files "places/p2/audio.html" --checked "Audio controls verified" --next "Start Studio build"
//   node scripts/realtime-log.mjs --card lantai-10-permainan-lift --plan-tick "Extract ZIP bundle"
//   node scripts/realtime-log.mjs --card lantai-10-permainan-lift --plan-add "Verify teleport loading screen" --phase "Phase 3"
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { appendExecutionLog, updateExecutionPlan } from '../desktop/service/realtime-log.mjs';

const repo = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const args = {};
for (let i = 2; i < process.argv.length; i++) {
  const token = process.argv[i];
  if (!token.startsWith('--')) continue;
  const next = process.argv[i + 1];
  if (next !== undefined && !next.startsWith('--')) { args[token.slice(2)] = next; i++; }
  else args[token.slice(2)] = true;
}

const text = v => (typeof v === 'string' ? v.trim() : '');
const card = text(args.card || args.id);
if (!card) {
  console.error('Usage: node scripts/realtime-log.mjs --card <card-id> --done "<what was done>" --duration "<e.g. 45s>" [--trigger user|ai] [--place p1] [--files "..."] [--checked "..."] [--next "..."] [--plan-tick "<match>"] [--plan-add "<item>" --phase "<heading>"]');
  process.exit(1);
}

const out = {};
if (text(args['plan-tick']) || text(args['plan-untick']) || text(args['plan-add'])) {
  out.plan = await updateExecutionPlan(repo, card, {
    tick: text(args['plan-tick']) || undefined,
    untick: text(args['plan-untick']) || undefined,
    add: text(args['plan-add']) || undefined,
    phase: text(args.phase) || undefined,
  });
}
if (text(args.done)) {
  out.log = await appendExecutionLog(repo, card, {
    duration: text(args.duration) || '—',
    trigger: text(args.trigger) || 'AI',
    place: text(args.place) || undefined,
    done: text(args.done),
    files: text(args.files) || '—',
    checked: text(args.checked) || '—',
    next: text(args.next) || '—',
  });
}
if (!out.log && !out.plan) {
  console.error('Provide --done "<what was done>" and/or --plan-tick / --plan-add.');
  process.exit(1);
}
console.log(JSON.stringify(out, null, 2));
