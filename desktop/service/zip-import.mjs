import { mkdir, readFile, stat, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { checkProjectCard, scaffoldProjectCard, slug } from './project-card.mjs';
import { parsePlaceFromPath } from './places.mjs';
import { appendExecutionLog, formatDuration, localDay, localTimestamp } from './realtime-log.mjs';
import { readZipBuffer, stripCommonTopFolder, writeZipEntries } from './zip-extract.mjs';
import { saveJson } from './util.mjs';

const IMAGE_EXT = new Set(['.png', '.jpg', '.jpeg', '.webp', '.gif', '.svg', '.bmp']);
const AUDIO_EXT = new Set(['.mp3', '.wav', '.ogg', '.m4a', '.flac']);
const VIDEO_EXT = new Set(['.mp4', '.webm', '.mov', '.m4v']);
const MODEL_EXT = new Set(['.glb', '.gltf', '.fbx', '.obj', '.rbxm', '.rbxmx', '.rbxl']);
const SCRIPT_EXT = new Set(['.lua', '.luau', '.json', '.csv', '.toml', '.yaml', '.yml']);
const DOC_EXT = new Set(['.pdf', '.md', '.html', '.htm', '.txt', '.docx']);

const escapeHtml = value => String(value ?? '')
  .replace(/&/g, '&amp;')
  .replace(/</g, '&lt;')
  .replace(/>/g, '&gt;')
  .replace(/"/g, '&quot;');

const humanSize = bytes => {
  if (bytes < 1024) return `${bytes} B`;
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} KB`;
  return `${(bytes / (1024 * 1024)).toFixed(2)} MB`;
};

const humanLabel = filePath => {
  const base = path.posix.basename(filePath).replace(/\.[^.]+$/, '');
  return base
    .replace(/^\d+[_-]+/, '')
    .replace(/^(?:bgm|sfx|voice|voices|gdd)_p\d+_/i, '')
    .replace(/[_-]+/g, ' ')
    .replace(/\s+/g, ' ')
    .trim()
    .replace(/\b\w/g, c => c.toUpperCase()) || base;
};

function inferTitleFromZip(zipName, manifestText) {
  if (manifestText) {
    const lines = manifestText.split(/\r?\n/).map(line => line.trim()).filter(line => line && !/^[=\-_*]{4,}$/.test(line));
    if (lines.length) {
      const cleaned = lines[0]
        .replace(/\s*[—–-]\s*(?:asset|gdd|manifest|bundle|roblox).*$/i, '')
        .replace(/\s*\(.*?\)\s*$/g, '')
        .trim();
      if (cleaned.length >= 2 && cleaned.length <= 100) {
        // Convert ALL CAPS titles into clean Title Case while keeping numbers/acronyms readable.
        if (cleaned === cleaned.toUpperCase() && /[A-Z]{4,}/.test(cleaned)) {
          return cleaned.toLowerCase().replace(/(^|[\s:/-])([a-z])/g, (_, sep, ch) => `${sep}${ch.toUpperCase()}`);
        }
        return cleaned;
      }
    }
  }
  const stem = path.basename(zipName || 'Game Project', path.extname(zipName || ''))
    .replace(/\s*\(\d+\)\s*$/, '')
    .replace(/(?:^|[_-\s])(?:gdd|and|assets?|bundle|pack|full|complete|zip)(?=[_-\s]|$)/gi, ' ')
    .replace(/([a-z])([A-Z])/g, '$1 $2')
    .replace(/([a-zA-Z])(\d)/g, '$1 $2')
    .replace(/[_-]+/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
  return stem || 'Imported Game Project';
}

function classifyVisualRole(entryPath) {
  const lower = entryPath.toLowerCase();
  if (/thumbnail|key[_-]?art|cover|poster|icon|logo/.test(lower)) return { key: 'key-art', label: 'Key Art & Thumbnail' };
  if (/peta|topdown|top[_-]?down|blueprint|\bmap\b|layout|denah/.test(lower)) return { key: 'map', label: 'Map & Blueprint' };
  if (/npc|boss|entitas|entity|karakter|character|lineup|player|hero|enemy|mob/.test(lower)) return { key: 'characters', label: 'Characters, NPCs & Entities' };
  if (/item|alat|artefak|artifact|prop|weapon|senjata|tool|gear/.test(lower)) return { key: 'items', label: 'Items, Props & Artifacts' };
  if (/backdrop|subzone|subzona|overview|koridor|corridor|environment|stage|arena/.test(lower)) return { key: 'environment', label: 'Environment & Backdrops' };
  if (/(?:^|[/_-])ui(?:[/_-]|$)|hud|menu|toko|shop|loadout|queue|party|loading|ending|lore|screen|interface/.test(lower)) return { key: 'ui', label: 'UI, HUD & Screens' };
  return { key: 'environment', label: 'Environment & Backdrops' };
}

function classifyAudioRole(entryPath) {
  const lower = entryPath.toLowerCase();
  if (/(?:^|\/)(?:bgm|music|musik|ost|ambience)\b|(?:^|\/)bgm[_-]/.test(lower)) return { key: 'bgm', label: 'Background Music (BGM)' };
  if (/(?:^|\/)(?:voice|voices|vo|dialog|dialogue|suara)\b|(?:^|\/)voice[_-]/.test(lower)) return { key: 'voices', label: 'NPC & Announcer Voices' };
  return { key: 'sfx', label: 'Sound Effects (SFX)' };
}

function inferPlaceRole(name, manifestText, number) {
  const lower = `${name} ${manifestText || ''}`.toLowerCase();
  if (/lobby|lobi|hub|start\s*place|main\s*server|server\s*utama/.test(name.toLowerCase())) return 'Start Place · Lobby / Main Server';
  if (/gameplay|arena|dungeon|match|expedition|private|reserved|sub-?place|sungsang/.test(name.toLowerCase())) return 'Sub-Place · Gameplay / Private Server';
  const line = (manifestText || '').split(/\r?\n/).find(l => new RegExp(`place\\s*${number}\\b`, 'i').test(l) && /\(.*?\)/.test(l));
  if (line) {
    const paren = /\(([^)]+)\)/.exec(line);
    if (paren) return paren[1].trim().slice(0, 90);
  }
  if (number === 1 && /start place/.test(lower)) return 'Start Place';
  return `Place ${number}`;
}

function relFrom(fromFile, toFile) {
  const rel = path.posix.relative(path.posix.dirname(fromFile), toFile);
  return rel.split('/').map(encodeURIComponent).join('/');
}

function reportShell({ title, project, subtitle, stepPath, body, extraCss = '' }) {
  const sharedCss = relFrom(stepPath, '../_shared/report.css');
  const examplesCss = relFrom(stepPath, '../_shared/examples.css');
  const sharedJs = relFrom(stepPath, '../_shared/report.js');
  return `<!DOCTYPE html>
<html data-mak-report="document" lang="en">
<head>
<meta charset="utf-8"/>
<meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>${escapeHtml(project)} · ${escapeHtml(title)}</title>
<link href="${sharedCss}" rel="stylesheet"/>
<link href="${examplesCss}" rel="stylesheet"/>
<script defer src="${sharedJs}"></script>
<style>
.zip-hero{display:grid;grid-template-columns:minmax(0,1fr) 280px;gap:22px;align-items:center;padding:22px;border:1px solid var(--mak-border);border-radius:12px;background:var(--mak-surface);margin-bottom:26px}
.zip-hero.no-art{grid-template-columns:1fr}
.zip-hero-art{border-radius:10px;overflow:hidden;border:1px solid var(--mak-border);background:#0c0d11}
.zip-hero-art img{display:block;width:100%;height:auto;object-fit:cover}
.zip-stats{display:grid;grid-template-columns:repeat(auto-fit,minmax(130px,1fr));gap:10px;margin:18px 0 26px}
.zip-stat{padding:12px 14px;border:1px solid var(--mak-border);border-radius:10px;background:var(--mak-surface)}
.zip-stat strong{display:block;font-size:20px;line-height:1.2;font-variant-numeric:tabular-nums;color:var(--mak-accent)}
.zip-stat span{display:block;margin-top:4px;font-size:12px;color:var(--mak-muted)}
.place-cards{display:grid;grid-template-columns:repeat(auto-fit,minmax(280px,1fr));gap:16px;margin:16px 0 26px}
.place-card{padding:18px;border:1px solid var(--mak-border);border-radius:12px;background:var(--mak-surface);display:flex;flex-direction:column;gap:10px}
.place-card-head{display:flex;align-items:center;gap:10px}
.place-code{font:600 12px/1 ui-monospace,Consolas,monospace;padding:5px 9px;border-radius:6px;border:1px solid color-mix(in srgb,var(--mak-accent) 45%,transparent);background:color-mix(in srgb,var(--mak-accent) 12%,transparent);color:var(--mak-accent);letter-spacing:.04em}
.place-card h3{margin:0;font-size:16px}
.place-role{margin:0;font-size:12px;color:var(--mak-muted)}
.place-meta{display:flex;flex-wrap:wrap;gap:8px;font-size:12px;color:var(--mak-muted)}
.place-links{display:flex;flex-wrap:wrap;gap:8px;margin-top:auto;padding-top:6px}
.place-links a{display:inline-flex;align-items:center;gap:6px;padding:6px 11px;border:1px solid var(--mak-border);border-radius:7px;font-size:12px;text-decoration:none;background:rgba(255,255,255,.03)}
.place-links a.primary{border-color:color-mix(in srgb,var(--mak-accent) 45%,transparent);background:color-mix(in srgb,var(--mak-accent) 12%,transparent)}
.media-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(290px,1fr));gap:18px;margin:14px 0 28px}
.media-card{border:1px solid var(--mak-border);border-radius:12px;overflow:hidden;background:var(--mak-surface);display:flex;flex-direction:column}
.media-card img{display:block;width:100%;aspect-ratio:16/10;object-fit:cover;background:#0c0d11}
.media-card.map-card img{aspect-ratio:4/3;object-fit:contain;background:#0c0d11}
.media-card-body{padding:12px 14px;display:flex;flex-direction:column;gap:6px}
.media-card-title{font-weight:600;font-size:14px;line-height:1.35}
.media-card-meta{display:flex;align-items:center;justify-content:space-between;gap:8px;font-size:11px;color:var(--mak-muted)}
.media-card-meta code{font-size:11px}
.audio-list{display:flex;flex-direction:column;gap:12px;margin:14px 0 28px}
.audio-row{padding:14px 16px;border:1px solid var(--mak-border);border-radius:11px;background:var(--mak-surface);display:grid;grid-template-columns:minmax(220px,1fr) minmax(240px,1.2fr);gap:14px;align-items:center}
.audio-info strong{display:block;font-size:14px;margin-bottom:3px}
.audio-info small{display:block;font-size:11px;color:var(--mak-muted);word-break:break-all}
.audio-player audio{width:100%;height:36px}
.tag-pill{display:inline-block;padding:2px 8px;border-radius:999px;border:1px solid var(--mak-border);font-size:11px;color:var(--mak-muted);margin-right:6px}
.manifest-pre{padding:16px;font-size:12px;line-height:1.6;white-space:pre-wrap}
@media(max-width:720px){.zip-hero{grid-template-columns:1fr}.audio-row{grid-template-columns:1fr}}
${extraCss}
</style>
</head>
<body>
<main class="container">
<h1>${escapeHtml(title)}</h1>
${subtitle ? `<p class="subtitle">${subtitle}</p>` : ''}
${body}
</main>
</body>
</html>
`;
}

function buildVisualsHtml({ project, title, subtitle, stepPath, visuals }) {
  const groups = new Map();
  const order = ['key-art', 'environment', 'characters', 'items', 'ui', 'map'];
  for (const item of visuals) {
    const role = classifyVisualRole(item.path);
    if (!groups.has(role.key)) groups.set(role.key, { label: role.label, items: [] });
    groups.get(role.key).items.push(item);
  }
  const orderedKeys = [...order.filter(k => groups.has(k)), ...[...groups.keys()].filter(k => !order.includes(k))];
  const sections = orderedKeys.map(key => {
    const group = groups.get(key);
    const cards = group.items.map(item => {
      const src = relFrom(stepPath, `bundle/${item.path}`);
      const label = humanLabel(item.path);
      return `<article class="media-card${key === 'map' ? ' map-card' : ''}">
  <img src="${src}" alt="${escapeHtml(label)}" loading="lazy" data-mak-zoom/>
  <div class="media-card-body">
    <div class="media-card-title">${escapeHtml(label)}</div>
    <div class="media-card-meta"><code>${escapeHtml(path.posix.basename(item.path))}</code><span>${humanSize(item.size)}</span></div>
  </div>
</article>`;
    }).join('\n');
    return `<h2>${escapeHtml(group.label)} (${group.items.length})</h2>\n<div class="media-grid">\n${cards}\n</div>`;
  }).join('\n');

  const stats = `<div class="zip-stats">
  <div class="zip-stat"><strong>${visuals.length}</strong><span>Visual assets</span></div>
  <div class="zip-stat"><strong>${orderedKeys.length}</strong><span>Asset categories</span></div>
  <div class="zip-stat"><strong>${humanSize(visuals.reduce((sum, i) => sum + i.size, 0))}</strong><span>Total image size</span></div>
</div>`;

  return reportShell({ title, project, subtitle, stepPath, body: `${stats}\n${sections}` });
}

function buildAudioHtml({ project, title, subtitle, stepPath, audioFiles }) {
  const groups = new Map();
  const order = ['bgm', 'voices', 'sfx'];
  for (const item of audioFiles) {
    const role = classifyAudioRole(item.path);
    if (!groups.has(role.key)) groups.set(role.key, { label: role.label, items: [] });
    groups.get(role.key).items.push(item);
  }
  const orderedKeys = [...order.filter(k => groups.has(k)), ...[...groups.keys()].filter(k => !order.includes(k))];
  const sections = orderedKeys.map(key => {
    const group = groups.get(key);
    const rows = group.items.map(item => {
      const src = relFrom(stepPath, `bundle/${item.path}`);
      const label = humanLabel(item.path);
      const ext = path.posix.extname(item.path).slice(1).toUpperCase();
      return `<article class="audio-row">
  <div class="audio-info">
    <strong>${escapeHtml(label)}</strong>
    <span class="tag-pill">${escapeHtml(ext)}</span><span class="tag-pill">${humanSize(item.size)}</span>
    <small><code>${escapeHtml(item.path)}</code></small>
  </div>
  <div class="audio-player">
    <audio controls preload="metadata" src="${src}"></audio>
  </div>
</article>`;
    }).join('\n');
    return `<h2>${escapeHtml(group.label)} (${group.items.length})</h2>\n<div class="audio-list">\n${rows}\n</div>`;
  }).join('\n');

  const tableRows = audioFiles.map(item => {
    const role = classifyAudioRole(item.path);
    return `<tr><td><code>${escapeHtml(path.posix.basename(item.path))}</code></td><td>${escapeHtml(role.label)}</td><td>${humanSize(item.size)}</td><td><code>Pending Roblox upload</code></td></tr>`;
  }).join('\n');

  const stats = `<div class="zip-stats">
  <div class="zip-stat"><strong>${audioFiles.length}</strong><span>Audio files</span></div>
  <div class="zip-stat"><strong>${(groups.get('bgm')?.items.length || 0)}</strong><span>BGM tracks</span></div>
  <div class="zip-stat"><strong>${(groups.get('voices')?.items.length || 0)}</strong><span>Voice lines</span></div>
  <div class="zip-stat"><strong>${(groups.get('sfx')?.items.length || 0)}</strong><span>SFX cues</span></div>
</div>`;

  const ledger = `<h2>Audio Upload Ledger</h2>
<table><thead><tr><th>File</th><th>Category</th><th>Size</th><th>Roblox SoundId</th></tr></thead><tbody>
${tableRows}
</tbody></table>`;

  return reportShell({ title, project, subtitle, stepPath, body: `${stats}\n${sections}\n${ledger}` });
}

function buildMiscBundleHtml({ project, title, stepPath, items }) {
  const rows = items.map(item => {
    const href = relFrom(stepPath, `bundle/${item.path}`);
    return `<tr><td><a href="${href}" target="_blank" rel="noreferrer"><code>${escapeHtml(item.path)}</code></a></td><td>${escapeHtml(path.posix.extname(item.path).slice(1).toUpperCase() || 'FILE')}</td><td>${humanSize(item.size)}</td></tr>`;
  }).join('\n');
  const body = `<table><thead><tr><th>File</th><th>Type</th><th>Size</th></tr></thead><tbody>\n${rows}\n</tbody></table>`;
  return reportShell({ title, project, subtitle: 'Additional project files extracted from the ZIP bundle.', stepPath, body });
}

function buildOverviewGddHtml({ project, zipName, places, keyArt, visuals, audioFiles, otherFiles, manifestText, stepPath }) {
  const heroArt = keyArt
    ? `<div class="zip-hero">
  <div>
    <p style="margin:0 0 10px">Imported from <code>${escapeHtml(zipName)}</code>. Use the <strong>Places</strong> bar above (or shorthand <code>p1</code>, <code>p2</code>${places.length > 2 ? `, ..., p${places.length}` : ''}) to inspect each Place's full GDD, visuals, map, and sound bank.</p>
    <p style="margin:0;color:var(--mak-muted);font-size:13px">Core documents (<strong>GDD</strong>, <strong>Execution Plan</strong>, <strong>Execution Log</strong>) stay synced in realtime on every user-requested or AI-initiated change.</p>
  </div>
  <div class="zip-hero-art"><img src="${relFrom(stepPath, `bundle/${keyArt.path}`)}" alt="${escapeHtml(project)} key art" data-mak-zoom/></div>
</div>`
    : `<div class="zip-hero no-art">
  <div><p style="margin:0">Imported from <code>${escapeHtml(zipName)}</code>. Core documents (<strong>GDD</strong>, <strong>Execution Plan</strong>, <strong>Execution Log</strong>) stay synced in realtime.</p></div>
</div>`;

  const stats = `<div class="zip-stats">
  <div class="zip-stat"><strong>${places.length || 1}</strong><span>${places.length === 1 ? 'Place' : 'Places'}</span></div>
  <div class="zip-stat"><strong>${visuals.length}</strong><span>Visual assets</span></div>
  <div class="zip-stat"><strong>${audioFiles.length}</strong><span>Audio files</span></div>
  <div class="zip-stat"><strong>${visuals.length + audioFiles.length + places.filter(p => p.gddPath).length + otherFiles.length}</strong><span>Total extracted files</span></div>
</div>`;

  const placesSection = places.length
    ? `<h2>Places (${places.map(p => p.code.toUpperCase()).join(', ')})</h2>
<p>Call any place in Mr. Mak or chat with its shorthand code: ${places.map(p => `<code>${p.code}</code>`).join(', ')}.</p>
<div class="place-cards">
${places.map(p => `<article class="place-card">
  <div class="place-card-head"><span class="place-code">${escapeHtml(p.code.toUpperCase())}</span><h3>${escapeHtml(p.name)}</h3></div>
  ${p.role ? `<p class="place-role">${escapeHtml(p.role)}</p>` : ''}
  <div class="place-meta">
    <span>GDD: <code>${escapeHtml(p.gddSource || 'GDD')}</code></span>
    <span>Visuals: <strong>${p._visualsCount}</strong></span>
    <span>Audio: <strong>${p._audioCount}</strong></span>
  </div>
  <div class="place-links">
    ${p.gddPath ? `<a class="primary" href="${relFrom(stepPath, p.gddPath)}" target="_blank" rel="noreferrer">Open ${escapeHtml(p.code.toUpperCase())} GDD PDF</a>` : ''}
    ${p._visualsTab ? `<a href="${relFrom(stepPath, p._visualsTab)}">Visuals &amp; Map</a>` : ''}
    ${p._audioTab ? `<a href="${relFrom(stepPath, p._audioTab)}">Audio &amp; SFX</a>` : ''}
  </div>
</article>`).join('\n')}
</div>`
    : '';

  const manifestSection = manifestText
    ? `<h2>Bundle Manifest</h2>\n<pre class="manifest-pre">${escapeHtml(manifestText.trim())}</pre>`
    : '';

  return reportShell({
    title: `${project} · GDD Hub`,
    project,
    subtitle: 'Unified project hub generated from the game ZIP bundle. Tabs are organized dynamically from the GDD and assets.',
    stepPath,
    body: `${heroArt}\n${stats}\n${placesSection}\n${manifestSection}`,
  });
}

function buildDynamicExecutionPlan({ project, places, visuals, audioFiles, zipName }) {
  const placeLines = places.length
    ? places.map(p => `- [ ] **${p.code.toUpperCase()} · ${p.name}** (${p.role || `Place ${p.number}`}) — review GDD (\`${p.gddSource || p.gddPath}\`), build map, NPCs, UI, and systems inside Roblox Studio`).join('\n')
    : '- [ ] Review GDD and build core map, NPCs, UI, and systems inside Roblox Studio';

  const assetLines = [];
  if (visuals.length) assetLines.push(`- [ ] Upload and map ${visuals.length} visual assets (UI/HUD, Loading, Key Art, Decals, Maps) to Roblox Asset Manager and record Image/Decal IDs`);
  if (audioFiles.length) assetLines.push(`- [ ] Upload and map ${audioFiles.length} audio assets (BGM, Voices, SFX) to Roblox Asset Manager and wire SoundIds per GDD tables`);
  if (!assetLines.length) assetLines.push('- [ ] Prepare visual and audio assets required by the GDD');

  return `# ${project} · Execution plan

**Mandatory realtime plan.** Update immediately on every completed step, scope adjustment, user request, or AI-initiated improvement. Tick \`- [x]\` only after verification.

- Source bundle: \`${zipName}\`
- Places: ${places.length ? places.map(p => `\`${p.code}\` (${p.name})`).join(', ') : 'Single Place'}
- Extracted assets: ${visuals.length} visuals · ${audioFiles.length} audio tracks

## Phase 1 · ZIP Import & Project Setup
- [x] Extract game ZIP bundle (GDD, visuals, audio, manifest) into Workspace card and \`assets/\`
- [x] Register Places (${places.length ? places.map(p => p.code.toUpperCase()).join(', ') : 'P1'}) and flexible GDD-driven tabs in Mr. Mak
- [ ] Read and verify full GDD requirements per Place

## Phase 2 · Assets & Roblox Upload
${assetLines.join('\n')}
- [ ] Verify every visual and audio asset matches GDD naming and IDs

## Phase 3 · Build in Roblox Studio (100% Studio-Only)
${placeLines}
- [ ] Implement new-player in-game tutorial (required for every game)
- [ ] Implement Studio-only Admin Panel (must never ship in release)
${places.length > 1 ? '- [ ] Configure multi-place Start Place + ReservedServer Sub-Place teleportation and anti-swap locks (`roblox-lobby-private-server`)' : ''}

## Phase 4 · Verify & Playtest
- [ ] Playtest all Places, NPCs, UI, audio playback, and edge cases
- [ ] Fix every bug found and log every change in realtime in \`execution-log.md\`

## Phase 5 · Release
- [ ] Remove Studio-only Admin Panel (0 left) and verify release checklist
- [ ] Configure Game Passes / Developer Products with Regional Pricing, icon, thumbnails, and publish
`;
}

/**
 * Extracts a complete game ZIP bundle (GDD PDFs/docs, visuals, audio, manifest, etc.)
 * into a unified, flexible Mr. Mak Workspace game card with full Places (P1, P2, ...) support.
 */
export async function importGameZip(repo, { zipPath, zipBuffer, zipName, title, id, group, description, trigger = 'User' } = {}) {
  const startedAt = performance.now();
  const rawBuffer = zipBuffer || await readFile(zipPath);
  const sourceName = zipName || (zipPath ? path.basename(zipPath) : 'project-bundle.zip');
  const entries = stripCommonTopFolder(readZipBuffer(rawBuffer));
  if (!entries.length) {
    throw Object.assign(new Error('The ZIP archive has no files to import.'), { status: 400 });
  }

  // Locate manifest text first to enrich title, descriptions, and place roles.
  const manifestEntry = entries.find(e => /(?:^|\/)(?:asset_manifest|manifest|readme)\.(?:txt|md)$/i.test(e.path));
  const manifestText = manifestEntry ? manifestEntry.data.toString('utf8') : '';

  const projectTitle = String(title || '').trim() || inferTitleFromZip(sourceName, manifestText);
  const projectKey = slug(id || projectTitle);
  if (!projectKey) throw Object.assign(new Error('Could not determine a project name from the ZIP archive.'), { status: 400 });
  const chatGroup = String(group || projectTitle).trim();

  // Classify every entry.
  const gdds = [];
  const visuals = [];
  const audioFiles = [];
  const otherFiles = [];

  for (const entry of entries) {
    const ext = path.posix.extname(entry.path).toLowerCase();
    const lower = entry.path.toLowerCase();
    if (ext === '.pdf' || (DOC_EXT.has(ext) && /\bgdd\b|game[_-]?design/.test(lower))) {
      gdds.push(entry);
    } else if (IMAGE_EXT.has(ext)) {
      visuals.push(entry);
    } else if (AUDIO_EXT.has(ext)) {
      audioFiles.push(entry);
    } else if (entry !== manifestEntry) {
      otherFiles.push(entry);
    }
  }

  // Discover places from GDDs, visuals, and audio paths.
  const placeMap = new Map();
  const ensurePlace = (num, candidateName = '') => {
    if (!placeMap.has(num)) {
      placeMap.set(num, { number: num, code: `p${num}`, name: candidateName || `Place ${num}`, role: '', gddEntry: null, visuals: [], audio: [], others: [] });
    } else if (candidateName && placeMap.get(num).name === `Place ${num}`) {
      placeMap.get(num).name = candidateName;
    }
    return placeMap.get(num);
  };

  for (const gdd of gdds) {
    const parsed = parsePlaceFromPath(gdd.path);
    if (parsed.number) {
      const p = ensurePlace(parsed.number, parsed.name);
      // GDD filename is the authoritative source for the place name.
      if (parsed.name) p.name = parsed.name;
      if (!p.gddEntry) p.gddEntry = gdd;
    }
  }
  const sharedVisuals = [];
  for (const img of visuals) {
    const parsed = parsePlaceFromPath(img.path);
    if (parsed.number) ensurePlace(parsed.number, parsed.name).visuals.push(img);
    else sharedVisuals.push(img);
  }
  const sharedAudio = [];
  for (const aud of audioFiles) {
    const parsed = parsePlaceFromPath(aud.path);
    if (parsed.number) ensurePlace(parsed.number, parsed.name).audio.push(aud);
    else sharedAudio.push(aud);
  }

  const sortedPlaces = [...placeMap.values()].sort((a, b) => a.number - b.number);
  for (const p of sortedPlaces) {
    p.role = inferPlaceRole(p.name, manifestText, p.number);
  }

  // Pick key art / icon image.
  const keyArt = visuals.find(v => /thumbnail|key[_-]?art|cover|icon|logo/i.test(v.path)) || visuals[0] || null;

  // Create or reuse the Workspace card (flexible game card).
  const autoDesc = description || `${projectTitle}: imported from ${sourceName} (${sortedPlaces.length ? `${sortedPlaces.length} places: ${sortedPlaces.map(p => `${p.code.toUpperCase()} ${p.name}`).join(', ')}` : 'single place'}, ${visuals.length} visuals, ${audioFiles.length} audio tracks).`;
  const scaffolded = await scaffoldProjectCard(repo, {
    id: projectKey,
    title: projectTitle,
    description: autoDesc,
    cardType: 'game',
    chatGroup,
    request: `game ${projectTitle}`,
  });

  const cardFolder = path.join(repo, 'workspace', scaffolded.entity.folder);
  const bundleDir = path.join(cardFolder, 'bundle');
  await writeZipEntries(entries, bundleDir);

  // Mirror game assets (images, audio, models, scripts, manifest) into `assets/<slug>/` for engine workflows.
  const assetsDir = path.join(repo, 'assets', projectKey);
  const mirrorEntries = entries.filter(e => !e.path.toLowerCase().endsWith('.pdf'));
  if (mirrorEntries.length) await writeZipEntries(mirrorEntries, assetsDir);

  // Write per-place GDDs and flexible per-place tabs.
  const steps = [];
  const placesMeta = [];
  const singleGddFallback = !sortedPlaces.length && gdds[0] ? gdds[0] : null;

  if (sortedPlaces.length) {
    // Overview GDD Hub first (project-wide).
    steps.push({ name: 'GDD Hub', path: 'gdd.html', kind: 'gdd' });
    for (const p of sortedPlaces) {
      const placeDirRel = `places/${p.code}`;
      await mkdir(path.join(cardFolder, placeDirRel), { recursive: true });
      let gddRel = '';
      if (p.gddEntry) {
        const ext = path.posix.extname(p.gddEntry.path).toLowerCase() || '.pdf';
        gddRel = `${placeDirRel}/gdd${ext}`;
        await writeFile(path.join(cardFolder, ...gddRel.split('/')), p.gddEntry.data);
        steps.push({ name: `${p.code.toUpperCase()} · GDD`, path: gddRel, place: p.number, kind: 'gdd' });
      }
      let visualsTab = '';
      if (p.visuals.length) {
        visualsTab = `${placeDirRel}/visuals.html`;
        const html = buildVisualsHtml({
          project: projectTitle,
          title: `${p.code.toUpperCase()} · ${p.name} · Visuals & Map`,
          subtitle: `${p.role || `Place ${p.number}`} — ${p.visuals.length} visual reference & map assets from ${escapeHtml(sourceName)}.`,
          stepPath: visualsTab,
          visuals: p.visuals,
        });
        await writeFile(path.join(cardFolder, ...visualsTab.split('/')), html, 'utf8');
        steps.push({ name: `${p.code.toUpperCase()} · Visuals`, path: visualsTab, place: p.number, kind: 'visuals' });
      }
      let audioTab = '';
      if (p.audio.length) {
        audioTab = `${placeDirRel}/audio.html`;
        const html = buildAudioHtml({
          project: projectTitle,
          title: `${p.code.toUpperCase()} · ${p.name} · Audio & SFX`,
          subtitle: `${p.role || `Place ${p.number}`} — ${p.audio.length} playable audio assets (BGM, Voices, SFX).`,
          stepPath: audioTab,
          audioFiles: p.audio,
        });
        await writeFile(path.join(cardFolder, ...audioTab.split('/')), html, 'utf8');
        steps.push({ name: `${p.code.toUpperCase()} · Audio`, path: audioTab, place: p.number, kind: 'audio' });
      }
      placesMeta.push({
        number: p.number,
        code: p.code,
        name: p.name,
        role: p.role,
        gddPath: gddRel,
        gddSource: p.gddEntry ? path.posix.basename(p.gddEntry.path) : '',
        _visualsCount: p.visuals.length,
        _audioCount: p.audio.length,
        _visualsTab: visualsTab,
        _audioTab: audioTab,
      });
    }

    // Generate the unified GDD Hub HTML now that place tabs exist.
    const overviewHtml = buildOverviewGddHtml({
      project: projectTitle,
      zipName: sourceName,
      places: placesMeta,
      keyArt,
      visuals,
      audioFiles,
      otherFiles,
      manifestText,
      stepPath: 'gdd.html',
    });
    await writeFile(path.join(cardFolder, 'gdd.html'), overviewHtml, 'utf8');
  } else {
    // Single-place ZIP bundle.
    if (singleGddFallback && /\.pdf$/i.test(singleGddFallback.path)) {
      await writeFile(path.join(cardFolder, 'gdd.pdf'), singleGddFallback.data);
      steps.push({ name: 'GDD', path: 'gdd.pdf', kind: 'gdd' });
    } else if (singleGddFallback) {
      const ext = path.posix.extname(singleGddFallback.path).toLowerCase() || '.md';
      const target = `gdd${ext}`;
      await writeFile(path.join(cardFolder, target), singleGddFallback.data);
      steps.push({ name: 'GDD', path: target, kind: 'gdd' });
    } else {
      const overviewHtml = buildOverviewGddHtml({
        project: projectTitle,
        zipName: sourceName,
        places: [],
        keyArt,
        visuals,
        audioFiles,
        otherFiles,
        manifestText,
        stepPath: 'gdd.html',
      });
      await writeFile(path.join(cardFolder, 'gdd.html'), overviewHtml, 'utf8');
      steps.push({ name: 'GDD', path: 'gdd.html', kind: 'gdd' });
    }
  }

  // Shared or single-place visuals & audio tabs (only created when present!).
  const projectVisuals = sortedPlaces.length ? sharedVisuals : visuals;
  if (projectVisuals.length) {
    const html = buildVisualsHtml({
      project: projectTitle,
      title: `${projectTitle} · Visuals`,
      subtitle: `${projectVisuals.length} visual assets extracted from ${escapeHtml(sourceName)}.`,
      stepPath: 'visuals.html',
      visuals: projectVisuals,
    });
    await writeFile(path.join(cardFolder, 'visuals.html'), html, 'utf8');
    steps.push({ name: 'Visuals', path: 'visuals.html', kind: 'visuals' });
  }
  const projectAudio = sortedPlaces.length ? sharedAudio : audioFiles;
  if (projectAudio.length) {
    const html = buildAudioHtml({
      project: projectTitle,
      title: `${projectTitle} · Audio & SFX`,
      subtitle: `${projectAudio.length} playable audio tracks extracted from ${escapeHtml(sourceName)}.`,
      stepPath: 'audio.html',
      audioFiles: projectAudio,
    });
    await writeFile(path.join(cardFolder, 'audio.html'), html, 'utf8');
    steps.push({ name: 'Audio & SFX', path: 'audio.html', kind: 'audio' });
  }
  if (otherFiles.length) {
    const html = buildMiscBundleHtml({
      project: projectTitle,
      title: `${projectTitle} · Bundle Assets`,
      stepPath: 'bundle-assets.html',
      items: otherFiles,
    });
    await writeFile(path.join(cardFolder, 'bundle-assets.html'), html, 'utf8');
    steps.push({ name: 'Bundle Assets', path: 'bundle-assets.html', kind: 'custom' });
  }

  // Mandatory Core: Execution Plan & Execution Log (preserve existing checked plan / log history on re-import).
  const planFile = path.join(cardFolder, 'execution-plan.md');
  const existingPlan = await readFile(planFile, 'utf8').catch(() => '');
  if (!existingPlan.trim() || existingPlan.includes('MRMAK-TODO')) {
    await writeFile(planFile, buildDynamicExecutionPlan({
      project: projectTitle,
      places: placesMeta,
      visuals,
      audioFiles,
      zipName: sourceName,
    }), 'utf8');
  }
  steps.push({ name: 'Execution plan', path: 'execution-plan.md', kind: 'plan' });
  steps.push({ name: 'Execution log', path: 'execution-log.md', kind: 'log' });

  // Strip internal _ helper keys before saving to workspace.json.
  const cleanPlaces = placesMeta.map(({ number, code, name, role, gddPath, gddSource }) => ({
    number,
    code,
    name,
    ...(role ? { role } : {}),
    ...(gddPath ? { gddPath } : {}),
    ...(gddSource ? { gddSource } : {}),
  }));

  // Preserve any extra custom tabs the AI previously added that aren't in our generated set.
  const registryFile = path.join(repo, 'workspace', 'workspace.json');
  const registry = JSON.parse((await readFile(registryFile, 'utf8')).replace(/^\uFEFF/, ''));
  const entity = registry.entities.find(item => item.id === scaffolded.entity.id);
  const generatedPaths = new Set(steps.map(s => s.path));
  const preservedCustom = (entity.steps || []).filter(s => !generatedPaths.has(s.path) && s.path !== 'gdd.html' && !/MRMAK-TODO/.test(''));
  entity.steps = [...steps, ...preservedCustom];
  entity.defaultStep = 0;
  entity.title = projectTitle;
  entity.description = autoDesc;
  entity.cardType = 'game';
  entity.chatGroup = chatGroup;
  entity.bundleSource = sourceName;
  if (keyArt) entity.icon = `bundle/${keyArt.path}`;
  if (cleanPlaces.length) entity.places = cleanPlaces;
  entity.updated = localDay();
  await saveJson(registryFile, registry);

  // Immediately write the realtime Execution Log entry with exact elapsed duration!
  const elapsedMs = Math.max(1, Math.round(performance.now() - startedAt));
  const placeSummary = cleanPlaces.length
    ? cleanPlaces.map(p => `${p.code.toUpperCase()} (${p.name})`).join(', ')
    : 'Single Place';
  await appendExecutionLog(repo, entity.id, {
    time: localTimestamp(),
    duration: formatDuration(elapsedMs),
    trigger,
    done: `Imported full game ZIP bundle "${sourceName}" (${entries.length} files: ${gdds.length} GDD, ${visuals.length} visuals, ${audioFiles.length} audio, ${otherFiles.length} other) with Places: ${placeSummary}`,
    files: `workspace/${entity.folder}/, assets/${projectKey}/`,
    checked: `All ${entries.length} ZIP entries extracted cleanly; ${cleanPlaces.length || 1} place(s) and ${entity.steps.length} flexible tabs registered`,
    next: cleanPlaces.length ? `Open ${cleanPlaces[0].code.toUpperCase()} GDD or call any place (${cleanPlaces.map(p => p.code).join('/')}) to begin build` : 'Review GDD and begin build',
  });

  const freshRegistry = JSON.parse((await readFile(registryFile, 'utf8')).replace(/^\uFEFF/, ''));
  const finalEntity = freshRegistry.entities.find(item => item.id === entity.id);
  const check = await checkProjectCard(repo, finalEntity);

  return {
    created: scaffolded.created,
    entity: finalEntity,
    folder: `workspace/${finalEntity.folder}`,
    assetsFolder: `assets/${projectKey}`,
    durationMs: elapsedMs,
    duration: formatDuration(elapsedMs),
    counts: {
      totalFiles: entries.length,
      gdds: gdds.length,
      visuals: visuals.length,
      audio: audioFiles.length,
      other: otherFiles.length,
      places: cleanPlaces.length,
      tabs: finalEntity.steps.length,
    },
    places: cleanPlaces,
    check,
  };
}
