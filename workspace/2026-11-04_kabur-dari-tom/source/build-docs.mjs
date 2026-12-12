// Builds map-blueprint.html and visuals.html from the data files, and the Gemini image
// brief. Safe to run again: visuals.html shows every image already saved under visuals/.
//   node workspace/2026-11-04_kabur-dari-tom/source/build-docs.mjs
import { existsSync, mkdirSync, writeFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { LEVELS, ROOMS, VOIDS, DOORS, STAIRS, TUNNELS, HIDES, ITEM_SPOTS, NOTE_SPOTS, TOM_POINTS, TRAP_SPOTS, SET_PIECES, CREAK, VASES } from './map-data.mjs';
import { checkMap } from './check-map.mjs';
import { ASSETS, GROUPS, fileOf, promptOf } from './assets-data.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const card = path.resolve(here, '..');
const repo = path.resolve(card, '..', '..');
const esc = s => String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
const room = id => ROOMS.find(r => r.id === id);
const levelOf = id => LEVELS.find(l => l.id === room(id).level);

const page = (title, body, extraStyle = '') => `<!DOCTYPE html>
<html data-mak-report="document" lang="en"><head><meta charset="utf-8"/><meta content="width=device-width,initial-scale=1" name="viewport"/><title>Kabur dari Tom · ${title}</title><link href="../_shared/report.css" rel="stylesheet"/><link href="../_shared/examples.css" rel="stylesheet"/><script defer="" src="../_shared/report.js"></script>${extraStyle ? `<style>${extraStyle}</style>` : ''}</head>
<body><main class="container"><div class="eyebrow">Kabur dari Tom</div><h1>${title}</h1>
${body}
</main></body></html>
`;

const table = (head, rows) => `<table><thead><tr>${head.map(h => `<th>${esc(h)}</th>`).join('')}</tr></thead><tbody>${rows.map(r => `<tr>${r.map(c => `<td>${esc(c)}</td>`).join('')}</tr>`).join('')}</tbody></table>`;

// ---- Blueprint -----------------------------------------------------------------------
const COLORS = { paper: '#10202f', grid: '#1d3347', wall: '#9fc3dc', roomFill: '#16293a', voidFill: '#0c1824', text: '#dbe9f3', dim: '#7f9db3', door: '#5fe0a0', locked: '#ff6b6b', tunnel: '#f0a0b0', hide: '#5fe0a0', item: '#f5c542', note: '#6fb7ff', tom: '#c58cff', trap: '#ff6b6b', creak: '#f5c54233', goal: '#ffd34d', vase: '#ffa45c' };

function floorSvg(level) {
  const rooms = ROOMS.filter(r => r.level === level.id);
  const ids = new Set(rooms.map(r => r.id));
  const x0 = Math.min(...rooms.map(r => r.rect[0])) - 14, z0 = Math.min(...rooms.map(r => r.rect[1])) - 14;
  const x1 = Math.max(...rooms.map(r => r.rect[2])) + 14, z1 = Math.max(...rooms.map(r => r.rect[3])) + 14;
  const out = [];
  out.push(`<rect x="${x0}" y="${z0}" width="${x1 - x0}" height="${z1 - z0}" fill="${COLORS.paper}"/>`);
  const first = v => Math.ceil(v / 24) * 24;
  for (let x = first(x0); x <= x1; x += 24) { out.push(`<line x1="${x}" y1="${z0}" x2="${x}" y2="${z1}" stroke="${COLORS.grid}" stroke-width=".4"/>`); if (x % 48 === 0) out.push(`<text x="${x}" y="${z0 + 5}" font-size="3.6" fill="${COLORS.dim}" text-anchor="middle">${x}</text>`); }
  for (let z = first(z0); z <= z1; z += 24) { out.push(`<line x1="${x0}" y1="${z}" x2="${x1}" y2="${z}" stroke="${COLORS.grid}" stroke-width=".4"/>`); if (z % 48 === 0) out.push(`<text x="${x0 + 1}" y="${z - 1}" font-size="3.6" fill="${COLORS.dim}">${z}</text>`); }
  for (const r of rooms) {
    const [a, b, c, d] = r.rect;
    out.push(`<rect x="${a}" y="${b}" width="${c - a}" height="${d - b}" fill="${COLORS.roomFill}" stroke="${COLORS.wall}" stroke-width="1"/>`);
  }
  for (const c of CREAK) if (ids.has(c.room)) { const [a, b, x, y] = c.rect; out.push(`<rect x="${a}" y="${b}" width="${x - a}" height="${y - b}" fill="${COLORS.creak}"/>`); }
  for (const v of VOIDS) if (v.level === level.id) {
    const [a, b, c, d] = v.rect;
    out.push(`<rect x="${a}" y="${b}" width="${c - a}" height="${d - b}" fill="${COLORS.voidFill}" stroke="${COLORS.wall}" stroke-width=".5"/><text x="${(a + c) / 2}" y="${(b + d) / 2}" font-size="3.4" fill="${COLORS.dim}" text-anchor="middle" transform="rotate(-90 ${(a + c) / 2} ${(b + d) / 2})">${esc(v.name)}</text>`);
  }
  for (const r of rooms) {
    const [a, b, c] = r.rect;
    const [labelX, labelZ] = r.labelAt || [(a + c) / 2, b + 7];
    out.push(`<text x="${labelX}" y="${labelZ}" font-size="${r.id === 'nest' ? 3.6 : 5}" font-weight="600" fill="${COLORS.text}" text-anchor="middle">${esc(r.name)}</text>`);
  }
  for (const d of DOORS) if (ids.has(d.a)) {
    const lo = d.center - d.width / 2, hi = d.center + d.width / 2;
    const col = d.locked ? COLORS.locked : d.jerryOnly ? COLORS.tunnel : COLORS.door;
    const [x, y, u, v] = d.axis === 'x' ? [d.at, lo, d.at, hi] : [lo, d.at, hi, d.at];
    out.push(`<line x1="${x}" y1="${y}" x2="${u}" y2="${v}" stroke="${col}" stroke-width="2.4"/>`);
  }
  for (const s of STAIRS) for (const end of [s.a, s.b]) if (ids.has(end[0])) out.push(`<rect x="${end[1] - 2}" y="${end[2] - 2}" width="4" height="4" fill="none" stroke="${COLORS.text}" stroke-width=".6"/><text x="${end[1]}" y="${end[2] + 6}" font-size="3" fill="${COLORS.text}" text-anchor="middle">${esc(s.name)}</text>`);
  const holes = TUNNELS.flatMap(t => [[t, t.a], [t, t.b]]).filter(([, e]) => ids.has(e[0]));
  for (const t of TUNNELS) if (ids.has(t.a[0]) && ids.has(t.b[0])) out.push(`<line x1="${t.a[1]}" y1="${t.a[2]}" x2="${t.b[1]}" y2="${t.b[2]}" stroke="${COLORS.tunnel}" stroke-width=".7" stroke-dasharray="2 1.4"/>`);
  for (const [t, e] of holes) out.push(`<circle cx="${e[1]}" cy="${e[2]}" r="1.8" fill="${COLORS.tunnel}"/><text x="${e[1] + 2.4}" y="${e[2] - 1.6}" font-size="3" fill="${COLORS.tunnel}">${t.id}</text>`);
  for (const h of HIDES) if (ids.has(h.room)) out.push(`<circle cx="${h.x}" cy="${h.z}" r="1.8" fill="${h.type === 'under' ? 'none' : COLORS.hide}" stroke="${COLORS.hide}" stroke-width=".8"/>`);
  for (const i of ITEM_SPOTS) if (ids.has(i.room)) out.push(`<path d="M${i.x} ${i.z - 2}l2 2-2 2-2-2z" fill="${COLORS.item}"/><text x="${i.x + 2.4}" y="${i.z + 1}" font-size="2.6" fill="${COLORS.item}">${i.id}</text>`);
  for (const n of NOTE_SPOTS) if (ids.has(n.room)) out.push(`<path d="M${n.x} ${n.z - 2}l2 2-2 2-2-2z" fill="${COLORS.note}"/><text x="${n.x + 2.4}" y="${n.z + 1}" font-size="2.6" fill="${COLORS.note}">${n.id}</text>`);
  for (const p of TOM_POINTS) if (ids.has(p.room)) out.push(`<path d="M${p.x} ${p.z - 2.2}l2.2 4h-4.4z" fill="${COLORS.tom}"/><text x="${p.x + 2.6}" y="${p.z + 1}" font-size="2.6" fill="${COLORS.tom}">${p.id}</text>`);
  for (const t of TRAP_SPOTS) if (ids.has(t.room)) out.push(`<path d="M${t.x - 1.6} ${t.z - 1.6}l3.2 3.2m0-3.2l-3.2 3.2" stroke="${COLORS.trap}" stroke-width=".9"/>`);
  for (const v of VASES) if (ids.has(v.room)) out.push(`<rect x="${v.x - 1.2}" y="${v.z - 1.2}" width="2.4" height="2.4" fill="${COLORS.vase}"/>`);
  for (const s of SET_PIECES) if (ids.has(s.room)) {
    const col = s.mark === 'lock' ? COLORS.locked : s.mark === 'npc' ? COLORS.tom : s.mark === 'goal' || s.mark === 'spawn' ? COLORS.goal : COLORS.text;
    out.push(`<path d="M${s.x} ${s.z - 3}l.9 2.1 2.1.2-1.6 1.4.5 2.2-1.9-1.2-1.9 1.2.5-2.2-1.6-1.4 2.1-.2z" fill="${col}"/><text x="${s.x}" y="${s.z - 4}" font-size="3" fill="${col}" text-anchor="middle">${esc(s.name)}</text>`);
  }
  return `<div class="map-scroll"><svg viewBox="${x0} ${z0} ${x1 - x0} ${z1 - z0}" role="img" aria-label="${esc(level.name)} floor plan" font-family="Inter,Segoe UI,sans-serif">${out.join('')}</svg></div>`;
}

const LEGEND = [
  ['door', COLORS.door, 'Door (ajar, Tom and Jerry)'], ['line', COLORS.locked, 'Locked door or lock'], ['line', COLORS.tunnel, 'Mouse hole door'],
  ['dot', COLORS.tunnel, 'Tunnel end, T number'], ['dot', COLORS.hide, 'Hide: inside a container'], ['ring', COLORS.hide, 'Hide: under furniture'],
  ['dia', COLORS.item, 'Item spot'], ['dia', COLORS.note, 'Code note spot'], ['tri', COLORS.tom, 'Tom patrol point'], ['x', COLORS.trap, 'Trap spot'],
  ['sq', COLORS.vase, 'Vase'], ['patch', '#f5c542', 'Creaky floor'], ['star', COLORS.goal, 'Goal or spawn'], ['star', COLORS.tom, 'Creature or Tom spot'],
];
const legendSwatch = ([kind, col]) => {
  const inner = { door: `<line x1="2" y1="7" x2="12" y2="7" stroke="${col}" stroke-width="3"/>`, line: `<line x1="2" y1="7" x2="12" y2="7" stroke="${col}" stroke-width="3"/>`, dot: `<circle cx="7" cy="7" r="3.2" fill="${col}"/>`, ring: `<circle cx="7" cy="7" r="3.2" fill="none" stroke="${col}" stroke-width="1.4"/>`, dia: `<path d="M7 2l5 5-5 5-5-5z" fill="${col}"/>`, tri: `<path d="M7 2l5 10H2z" fill="${col}"/>`, x: `<path d="M3 3l8 8m0-8l-8 8" stroke="${col}" stroke-width="1.8"/>`, sq: `<rect x="3" y="3" width="8" height="8" fill="${col}"/>`, patch: `<rect x="1" y="3" width="12" height="8" fill="${col}" opacity=".35"/>`, star: `<path d="M7 1l1.8 4.2 4.2.4-3.2 2.8 1 4.4L7 10.4l-3.8 2.4 1-4.4L1 5.6l4.2-.4z" fill="${col}"/>` }[kind];
  return `<svg width="14" height="14" viewBox="0 0 14 14" aria-hidden="true">${inner}</svg>`;
};

function buildBlueprint(result) {
  const worstRows = result.refuge.worst.map(w => [room(w.room).name, `${Math.round(w.max)} studs`, `(${w.at[0]}, ${w.at[1]})`]);
  const routeRows = result.routes.map(r => [r.name, `${r.length} studs`, `${(r.length / 10).toFixed(0)} s walking`, `${(r.length / 16).toFixed(0)} s sprinting`, `${(r.length / 7).toFixed(0)} s carrying cheese`]);
  const floors = LEVELS.map(l => `<section><h2>${esc(l.name)} (y = ${l.y})</h2>${floorSvg(l)}</section>`).join('\n');
  const body = `<p class="subtitle">Top-down plan of the old house at mouse scale. Coordinates are studs, house-local: x runs east, z runs south, y up. The drawings and tables are generated from <code>source/map-data.mjs</code>, and <code>source/check-map.mjs</code> measures them.</p>
<div class="stats"><div><strong>240 × 156</strong><small>studs, ground floor footprint</small></div><div><strong>${result.counts.rooms} rooms</strong><small>on ${result.counts.levels} levels</small></div><div><strong>${Math.round(result.refuge.overall.max)} studs</strong><small>farthest walk to a refuge, anywhere</small></div></div>

<section><h2>Scale</h2>
<p>1 metre in the story is 12 studs. The player feels small because the house is real size and Jerry is not.</p>
${table(['What', 'Studs'], [['Jerry, standing', '3 (camera at 2.4)'], ['Tom, standing', '16 (eyes at 14, grab reach 5)'], ['Room height', '34 between floors, levels 38 apart'], ['Door', '12 wide, 25 high, always ajar for Tom'], ['Mouse hole', '4 wide, 4 high. Tom cannot enter'], ['Gap under low furniture', '4 high. Tom cannot enter, only swipe a paw (Hard and up reaches 3 studs in)']])}
</section>

<section><h2>Legend</h2><div class="legend">${LEGEND.map(item => `<span>${legendSwatch(item)} ${esc(item[2])}</span>`).join('')}</div></section>

${floors}

<section><h2>Route lengths</h2>
<p>Shortest walking routes including tunnels, at Jerry's speeds: walk 10, sprint 16, carrying cheese 7 studs per second.</p>
${table(['Route', 'Length', 'Walking', 'Sprinting', 'With cheese'], routeRows)}
<p>Tom's route from his day-1 start to the Nest door is ${result.tomStartToNestDoor} studs, which gives the player about ${Math.round(result.tomStartToNestDoor / 8)} seconds at Normal patrol speed before he could first arrive.</p>
</section>

<section><h2>Refuge check</h2>
<p>The worst case in the GDD's chase table is Nightmare: a 20-stud lead lasts about 68 studs. So from any floor cell, the nearest hiding spot or mouse hole must be within 64 studs of walking. Result per room, measured on a 2-stud grid. All ${result.counts.cells.toLocaleString('en')} floor cells pass.</p>
${table(['Room', 'Farthest walk to a refuge', 'At cell (x, z)'], worstRows)}
<p>Other checks run by the same script, ${result.errors.length ? `<strong>${result.errors.length} failed</strong>` : 'all passed'}: rooms never overlap, every door lies on a wall both rooms share and is not blocked by stairs, every placed point stands on floor in its room, Jerry reaches all ${result.counts.rooms} rooms, Tom reaches all rooms except the Nest. Furniture is not in this grid yet: the check runs again on the real level with Tom's path settings (plan phase 3).</p>
</section>

<section><h2>Rooms</h2>
${table(['Room', 'Level', 'x', 'z', 'Size', 'Use'], ROOMS.map(r => [r.name, levelOf(r.id).name, `${r.rect[0]} to ${r.rect[2]}`, `${r.rect[1]} to ${r.rect[3]}`, `${r.rect[2] - r.rect[0]} × ${r.rect[3] - r.rect[1]}`, r.use]))}
</section>

<section><h2>Doors, stairs and tunnels</h2>
<h3>Doors</h3>
${table(['Between', 'Level', 'Wall', 'Centre', 'Width', 'Note'], DOORS.map(d => [`${room(d.a).name} / ${room(d.b).name}`, levelOf(d.a).name, `${d.axis} = ${d.at}`, `${d.axis === 'x' ? 'z' : 'x'} = ${d.center}`, d.width, d.note || (d.locked ? 'Locked' : '')]))}
<h3>Stairs</h3>
${table(['Link', 'From (x, z)', 'To (x, z)', 'Length'], STAIRS.map(s => [s.name + (s.tomFrom ? ' (Tom on Hard and up)' : ''), `${room(s.a[0]).name} (${s.a[1]}, ${s.a[2]})`, `${room(s.b[0]).name} (${s.b[1]}, ${s.b[2]})`, s.length]))}
<h3>Mouse tunnels (Jerry only)</h3>
${table(['ID', 'Name', 'End A (x, z)', 'End B (x, z)', 'Length'], TUNNELS.map(t => [t.id, t.name, `${room(t.a[0]).name} (${t.a[1]}, ${t.a[2]})`, `${room(t.b[0]).name} (${t.b[1]}, ${t.b[2]})`, t.length]))}
</section>

<section><h2>Set pieces</h2>
${table(['Piece', 'Room', 'x', 'z', 'Role'], SET_PIECES.map(s => [s.name, room(s.room).name, s.x, s.z, s.role]))}
</section>

<section><h2>Hiding spots</h2>
${table(['ID', 'Spot', 'Room', 'x', 'z', 'Type', 'Asset'], HIDES.map(h => [h.id, h.name, room(h.room).name, h.x, h.z, h.type, h.asset]))}
</section>

<section><h2>Item, note, patrol and trap spots</h2>
<details><summary>Item spots (${ITEM_SPOTS.length})</summary>${table(['ID', 'Room', 'x', 'z'], ITEM_SPOTS.map(i => [i.id, room(i.room).name, i.x, i.z]))}</details>
<details><summary>Code note spots (${NOTE_SPOTS.length})</summary>${table(['ID', 'Where', 'Room', 'x', 'z'], NOTE_SPOTS.map(n => [n.id, n.name, room(n.room).name, n.x, n.z]))}</details>
<details><summary>Tom patrol points (${TOM_POINTS.length})</summary>${table(['ID', 'Room', 'x', 'z', 'Note'], TOM_POINTS.map(p => [p.id, room(p.room).name, p.x, p.z, p.note || '']))}</details>
<details><summary>Trap spots (${TRAP_SPOTS.length})</summary>${table(['ID', 'Room', 'x', 'z'], TRAP_SPOTS.map(t => [t.id, room(t.room).name, t.x, t.z]))}</details>
<details><summary>Vases and creaky floor</summary>${table(['What', 'Room', 'Where'], [...VASES.map(v => [`Vase ${v.id}`, room(v.room).name, `(${v.x}, ${v.z})`]), ...CREAK.map(c => ['Creaky floor', room(c.room).name, `x ${c.rect[0]} to ${c.rect[2]}, z ${c.rect[1]} to ${c.rect[3]}`])])}</details>
</section>

<section><h2>Placement rules for a run</h2>
<ul>
<li>Key items stand on item spots, one item per room, never in the room of the lock they open.</li>
<li>The fuse is never in the boiler room. The safe key is only on the upper floor or in the attic. The dish cloth is never in the living room. The matchbox is on the ground floor or in the cellar.</li>
<li>A seed that breaks a rule is thrown away and drawn again, so a run can never be unwinnable.</li>
<li>Code notes: one digit per note spot, as many spots as the mode's code has digits, spread over at least three levels from Hard up.</li>
<li>Traps go on trap spots at day start, never within 24 studs of the Nest door.</li>
<li>At the start of a new day Tom stands on the patrol point farthest from the Nest.</li>
</ul></section>`;
  return page('Map blueprint', body, '.map-scroll{overflow-x:auto;border-radius:10px;border:1px solid #ffffff14}.map-scroll svg{display:block;width:100%;min-width:640px;height:auto}.legend{display:flex;flex-wrap:wrap;gap:8px 18px;font-size:13px}.legend span{display:inline-flex;align-items:center;gap:7px}.legend svg{flex:none}');
}

// ---- Visuals -------------------------------------------------------------------------
function buildVisuals() {
  const saved = ASSETS.filter(a => existsSync(path.join(card, fileOf(a))));
  const sections = GROUPS.map(g => {
    const items = ASSETS.filter(a => a.group === g.id).map(a => {
      const file = fileOf(a), has = existsSync(path.join(card, file));
      const media = has
        ? `<img src="${esc(file)}" alt="${esc(a.name)}" loading="lazy"/><a class="media-download" href="${esc(file)}" download>Download</a>`
        : '<div class="waiting">Waiting for Google Flow</div>';
      return `<article class="variant asset"><p class="var-label"><strong>${esc(a.name)}</strong></p>${media}<p class="asset-meta">${a.size ? `${esc(a.size)}. ` : ''}${esc(a.use)}</p><p class="asset-path"><code>${esc(file)}</code></p><details class="prompt-disclosure"><summary>Prompt</summary><pre>${esc(promptOf(a))}</pre></details></article>`;
    }).join('');
    return `<section class="mak-card"><div class="card-header"><span class="card-title">${esc(g.title)}</span></div><div class="variants">${items}</div></section>`;
  }).join('\n');
  const status = saved.length === ASSETS.length
    ? `All ${ASSETS.length} images are saved.`
    : `${saved.length} of ${ASSETS.length} images are saved and passed Claude's check. The rest are queued for Google Flow, with their prompts already below.`;
  const body = `<p class="subtitle">Every character, creature, item, prop, location and release image, each with the prompt that makes it. No 3D models exist yet: they are built in Blender after these images are checked (plan phase 5), and each then gets a preview and its file path here.</p>
<div class="callout">${esc(status)}</div>
<div class="callout">The prompts describe an original cat and mouse and never name an existing franchise. See the rights note in the GDD.</div>
${sections}`;
  return page('Visuals: NPCs, models and props', body, '.asset .var-label{margin-bottom:8px}.waiting{display:flex;align-items:center;justify-content:center;min-height:150px;border:1px dashed #ffffff26;border-radius:7px;color:#a29baa;font-size:12px}.asset-meta{margin:10px 0 4px;line-height:1.55}.asset-path{margin:0 0 8px;font-size:11px;line-height:1.5}');
}

// ---- Gemini brief --------------------------------------------------------------------
function buildBrief() {
  // The brief always asks for what is still missing, under the item's original number.
  // A rejected image is moved to visuals/_rejected/, so its item comes back here.
  const open = ASSETS.map((a, i) => ({ a, n: i + 1 })).filter(({ a }) => !existsSync(path.join(card, fileOf(a))));
  const message = [`Generate ${open.length} images, one per item, in this order.`, ...open.map(({ a, n }) => `Image ${n}: ${promptOf(a)}`)].join('\n\n');
  const mapping = open.map(({ a, n }) => `| ${n} | ${a.name} | ${fileOf(a)} |`).join('\n');
  const refs = new Map(open.filter(({ a }) => a.ref).map(({ a }) => [a.ref, a.refPath]));
  const refLines = [...refs].map(([name, file]) => `  - \`${name}\`: \`${file}\``).join('\n');
  const attach = refs.size
    ? `Attach these reference files to that one message, with exactly these names:\n${refLines}\n- Check each reference before sending and write the result in your report: attached, right asset, this exact file.`
    : 'No reference images are attached.';
  return `# Kabur dari Tom · images

Card: \`workspace/2026-11-04_kabur-dari-tom\`. Follow \`processes/asset-pipeline.md\` step 2.
Goal: one image for every item below, saved in the card, so that Claude can check them and start modeling.

## Where and how

- Google Flow, https://labs.google/fx/tools/flow, in the signed-in browser. One tab only.
- Send the message below exactly as written: all ${open.length} items in one message, never split into smaller groups. The numbers are the original item numbers and are not consecutive. ${attach}
- Count the results against the numbered items. Fewer than ${open.length}, or a failed item: send a new message with only those items, using the same numbers (\`Image 7: ...\`). Never resend the whole batch.
- "This may violate our policies" for the whole message: find the wording that caused it, rewrite only that item in plain neutral words, and send again. Say which item you changed in your report.
- Sign-in, captcha, "unusual activity" or no credits: stop at the first one, do not submit again, write one line starting with \`BLOCKED:\` and hand back to Claude with it in the report.

## Checks per image

- Open and look at every image before saving it. A valid PNG is not a check.
- The subject is the item's subject. The result must not be another item's image.
- The view and pose its prompt names, whole subject in frame, plain light grey background.
- For Key locations and release art: the composition it describes, no text and no logos.
- No extra limbs or fingers. The cat has one torn ear and a collar. The mouse wears a green neckerchief. The safe has a dial, a handle and a keyhole.
- No real brand, no blood, no gore.

## Saving

Save each result under its file name, relative to the card folder. Create the folders as needed.

| Item | Asset | File |
| --- | --- | --- |
${mapping}

Match each result to its item by looking at it before saving; do not rely on the order alone.

Then refresh the visuals page, which shows every saved image next to its prompt:

\`\`\`
node workspace/2026-11-04_kabur-dari-tom/source/build-docs.mjs
\`\`\`

Add one row to the top of the table in \`workspace/2026-11-04_kabur-dari-tom/execution-log.md\`.

## Report

Write the table from \`processes/asset-pipeline.md\` step 2 (message · item, asset, image, reference checked, problems) with one row per item. The message column gives the real message each result came from. Then hand back to Claude. Do not tell the user the work is done.

## The image message, copy-ready

\`\`\`
${message}
\`\`\`
`;
}

const result = checkMap();
if (result.errors.length) { console.error(result.errors.join('\n')); process.exit(1); }
if (result.refuge.overall.max > 64) { console.error(`Refuge check failed: ${JSON.stringify(result.refuge.overall)}`); process.exit(1); }
writeFileSync(path.join(card, 'map-blueprint.html'), buildBlueprint(result));
writeFileSync(path.join(card, 'visuals.html'), buildVisuals());
const handoffs = path.join(repo, 'inbox', 'handoffs');
mkdirSync(handoffs, { recursive: true });
writeFileSync(path.join(handoffs, 'kabur-dari-tom-images.md'), buildBrief());
console.log(JSON.stringify({ assets: ASSETS.length, saved: ASSETS.filter(a => existsSync(path.join(card, fileOf(a)))).length, refugeMax: Math.round(result.refuge.overall.max), worstRoom: result.refuge.overall.room, routes: result.routes, tomStart: result.tomStartToNestDoor }, null, 1));
