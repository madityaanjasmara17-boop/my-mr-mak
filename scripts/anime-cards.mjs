#!/usr/bin/env node
// Cards for an anime. Three cards, all of them animation cards so their tabs
// match every animation card made before them:
//   series  the novel, manga, anime and series bible
//   episode one per episode, opened when the episode is opened
//   voices  the cast and its samples, opened once with the series
//
//   node scripts/anime-cards.mjs --series "Hoshi Yomi" --start
//   node scripts/anime-cards.mjs --series "Hoshi Yomi" --episode 3
//   node scripts/anime-cards.mjs --series "Hoshi Yomi" --voices
//
// Existing cards are reused and only their missing documents are added.
import { readFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { cardScopeOf, scaffoldProjectCard, slug } from '../desktop/service/project-card.mjs';

const repo = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const args = {};
for (let index = 2; index < process.argv.length; index++) {
  const item = process.argv[index];
  if (!item.startsWith('--')) continue;
  const next = process.argv[index + 1];
  if (next !== undefined && !next.startsWith('--')) { args[item.slice(2)] = next; index++; }
  else args[item.slice(2)] = true;
}

const text = value => (typeof value === 'string' ? value.trim() : '');
const seriesName = text(args.series);
if (!seriesName) {
  console.log('Usage: node scripts/anime-cards.mjs --series "<anime>" [--start] [--episode <n>] [--voices] [--group "<chat group>"]\n       --start   the series card and the voices card\n       --episode the card for one episode ("buka episode 3")\n       --voices  only the voices card');
  process.exit(1);
}
const start = args.start === true;
const voices = start || args.voices === true;
const episode = args.episode === undefined ? null : Number(args.episode);
if (!voices && episode === null) {
  console.error('Ask for --start (series and voices), --voices, or --episode <n>.');
  process.exit(1);
}
if (episode !== null && (!Number.isInteger(episode) || episode < 1 || episode > 999)) {
  console.error(`--episode takes a whole number from 1 to 999, got "${args.episode}".`);
  process.exit(1);
}

// A card already made for this anime is reused, even when it was made before
// scopes existed: an animation card without a scope is a series card.
const registry = JSON.parse((await readFile(path.join(repo, 'workspace', 'workspace.json'), 'utf8').catch(() => '{"entities":[]}')).replace(/^\uFEFF/, ''));
const cards = (registry.entities || []).filter(item => item.cardType === 'animation');
const known = cards.find(item => item.id === slug(seriesName) && cardScopeOf(item) === 'series')
  || cards.find(item => String(item.title || '').toLowerCase() === seriesName.toLowerCase() && cardScopeOf(item) === 'series');
const seriesId = known?.id || slug(seriesName);
const title = known?.title || seriesName;
const group = text(args.group) || null;
const brief = result => ({ id: result.entity.id, created: result.created, folder: `workspace/${result.entity.folder}`, scope: result.check.scope, documents: result.entity.steps.map(step => `${step.name} → ${step.path}`) });

const summary = { series: null, voices: null, episodes: [] };
const seriesCard = await scaffoldProjectCard(repo, { id: seriesId, title, cardType: 'animation', scope: 'series', chatGroup: group, request: text(args.request) });
summary.series = brief(seriesCard);

// A card already made by hand for this anime is reused: the same episode must
// never end up with two cards, whatever id its title produced.
const sameSeries = item => String(item.title || '').toLowerCase().includes(title.toLowerCase());
const existingFor = (scope, test) => cards.find(item => sameSeries(item) && cardScopeOf(item) === scope && test(item));

if (voices) {
  const knownVoices = cards.find(item => item.id === `${seriesId}-voices`) || existingFor('voices', item => /\b(voices?|suara)\b/i.test(item.title));
  summary.voices = brief(await scaffoldProjectCard(repo, {
    id: knownVoices?.id || `${seriesId}-voices`,
    title: knownVoices?.title || `${title} · Voices`,
    cardType: 'animation',
    scope: 'voices',
    chatGroup: group,
  }));
}
if (episode !== null) {
  const number = String(episode).padStart(2, '0');
  const knownEpisode = cards.find(item => item.id === `${seriesId}-e${number}`) || existingFor('episode', item => new RegExp(`\\b(?:episode|episod)\\s*0?${episode}\\b`, 'i').test(item.title));
  summary.episodes.push({
    number: episode,
    ...brief(await scaffoldProjectCard(repo, {
      id: knownEpisode?.id || `${seriesId}-e${number}`,
      title: knownEpisode?.title || `${title} · Episode ${number}`,
      cardType: 'animation',
      scope: 'episode',
      chatGroup: group,
    })),
  });
}

console.log(JSON.stringify(summary, null, 2));
