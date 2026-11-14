#!/usr/bin/env node
// blender-flow-vids-director: folders, the Stage 2 asset check and Flow brief,
// the Stage 4 Google Vids segment prompts and the Stage 5 cleanup.
//
//   node director.mjs init         --scene <slug>            folders + plan.json template
//   node director.mjs check-assets --scene <slug>            reuse old sheets/rooms → skip Stage 2?
//   node director.mjs flow-brief   --scene <slug>            Flow batch message for what is missing
//   node director.mjs prompts      --scene <slug>            vids_prompts.md (needs blocking_timeline.json)
//   node director.mjs cleanup      [--scene <slug>] [--apply]  vault the keepers, delete the disposables
//
// --root <dir> (or MRMAK_DIRECTOR_ROOT) changes the production root; default <workspace>/mr_mak.
import { createHash } from 'node:crypto';
import { existsSync } from 'node:fs';
import { mkdir, readdir, readFile, rename, rm, rmdir, stat, writeFile, copyFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const workspace = path.resolve(here, '../../../..');
const args = process.argv.slice(2);
const command = args[0];
const opt = (name, fallback) => {
  const i = args.indexOf(`--${name}`);
  return i > 0 && args[i + 1] && !args[i + 1].startsWith('--') ? args[i + 1] : fallback;
};
const flag = (name) => args.includes(`--${name}`);
const root = path.resolve(opt('root', process.env.MRMAK_DIRECTOR_ROOT || path.join(workspace, 'mr_mak')));
const slug = (s) => String(s ?? '').toLowerCase().replace(/[^a-z0-9]+/g, '_').replace(/^_+|_+$/g, '') || 'x';
const rel = (p) => path.relative(workspace, p).replaceAll('\\', '/');
const VAULT = ['characters', 'environments', 'blender_masters', 'final_renders'];
const ROLE = { main: 'BLACK', second: 'WHITE', npc: 'YELLOW' };
const ROLE_WORD = { main: 'main character', second: 'second character', npc: 'NPC / important object' };
const IMAGE = /\.(png|jpe?g|webp)$/i;

function dirs(scene) {
  const prod = path.join(root, 'productions', scene);
  return {
    prod, plan: path.join(prod, 'plan.json'), timeline: path.join(prod, 'blocking_timeline.json'),
    temp: path.join(root, 'temp_disposable', scene), vault: path.join(root, 'assets_vault'),
  };
}

async function loadPlan(scene) {
  const d = dirs(scene);
  if (!existsSync(d.plan)) throw new Error(`no plan: ${rel(d.plan)} (run init first)`);
  return JSON.parse(await readFile(d.plan, 'utf8'));
}
const savePlan = (scene, plan) => writeFile(dirs(scene).plan, `${JSON.stringify(plan, null, 2)}\n`);

function requireScene() {
  const scene = opt('scene');
  if (!scene) throw new Error('--scene <slug> is required');
  return slug(scene);
}

// ---------- init ----------
async function init() {
  const scene = requireScene();
  const d = dirs(scene);
  for (const p of [d.temp, ...VAULT.map((v) => path.join(d.vault, v)), ...VAULT.map((v) => path.join(d.prod, v)),
    path.join(d.prod, 'segments')]) await mkdir(p, { recursive: true });
  if (existsSync(d.plan)) return console.log(`kept existing ${rel(d.plan)}`);
  const template = JSON.parse(await readFile(path.join(here, 'plan.example.json'), 'utf8'));
  template.scene = scene;
  await savePlan(scene, template);
  console.log(`folders ready under ${rel(root)}; edit ${rel(d.plan)}`);
}

// ---------- Stage 2: reuse check ----------
async function list(dir) {
  try { return (await readdir(dir, { withFileTypes: true })).filter((e) => e.isFile()).map((e) => path.join(dir, e.name)); }
  catch { return []; }
}
async function walk(dir, out = [], depth = 0) {
  if (depth > 6) return out;
  let entries = [];
  try { entries = await readdir(dir, { withFileTypes: true }); } catch { return out; }
  for (const e of entries) {
    if (e.name.startsWith('.') || e.name === 'node_modules') continue;
    const p = path.join(dir, e.name);
    if (e.isDirectory()) await walk(p, out, depth + 1); else out.push(p);
  }
  return out;
}
const find = (files, key, suffix) => {
  const names = files.filter((f) => IMAGE.test(f));
  return names.find((f) => slug(path.parse(f).name) === `${key}_${suffix}`)
    || names.find((f) => slug(path.parse(f).name).startsWith(key));
};

async function checkAssets() {
  const scene = requireScene();
  const d = dirs(scene);
  const plan = await loadPlan(scene);
  const loc = slug(plan.room?.name);
  const inRepo = (await walk(path.join(workspace, 'assets'))).filter((f) => IMAGE.test(f));
  const report = { scene, environment: null, characters: [], missing: [], maybe: [] };

  const envFiles = [...await list(path.join(d.vault, 'environments')), ...await list(path.join(d.prod, 'environments'))];
  const given = plan.room?.env_master && path.resolve(workspace, plan.room.env_master);
  const env = (given && existsSync(given) && given) || find(envFiles, loc, 'env_master');
  if (env) { plan.room.env_master = rel(env); report.environment = rel(env); }
  else {
    report.missing.push({ kind: 'environment', id: loc });
    report.maybe.push(...inRepo.filter((f) => slug(f).includes(loc)).map(rel));
  }
  const charFiles = [...await list(path.join(d.vault, 'characters')), ...await list(path.join(d.prod, 'characters'))];
  for (const ch of plan.characters ?? []) {
    const key = slug(ch.id);
    const own = ch.sheet && path.resolve(workspace, ch.sheet);
    const hit = (own && existsSync(own) && own) || find(charFiles, key, 'character_sheet');
    if (hit) { ch.sheet = rel(hit); report.characters.push({ id: ch.id, sheet: rel(hit) }); }
    else {
      report.missing.push({ kind: 'character', id: ch.id });
      report.maybe.push(...inRepo.filter((f) => slug(f).includes(key)).map(rel));
    }
  }
  report.skip_stage2 = report.missing.length === 0;
  await savePlan(scene, plan);
  console.log(JSON.stringify(report, null, 2));
}

// ---------- Stage 2: Flow brief ----------
function lockFrom(plan) {
  if (plan.environment_lock?.trim()) return plan.environment_lock.trim();
  const l = plan.look ?? {};
  const lens = l.lens_mm ?? plan.camera?.lens ?? 35;
  const parts = [
    `MASTER ENVIRONMENT & LIGHTING LOCK - copy verbatim, never change.`,
    `Location: ${plan.room?.label ?? plan.room?.name}${l.architecture ? `, ${l.architecture}` : ''}.`,
    l.wall_material && `Walls: ${l.wall_material}.`,
    l.floor_material && `Floor: ${l.floor_material}.`,
    l.key_props && `Fixed props in fixed places: ${l.key_props}.`,
    l.key_light && `Key light: ${l.key_light}.`,
    l.fill_light && `Fill and ambient light: ${l.fill_light}.`,
    l.time_of_day && `Time of day: ${l.time_of_day}.`,
    l.color_grade && `Colour grading: ${l.color_grade}.`,
    `Lens: ${lens} mm (full-frame equivalent)${l.aspect ? `, ${l.aspect}` : ''}.`,
    l.style && `Style: ${l.style}.`,
    'The room, every prop, the light direction and colour, the grading and the lens stay identical in every shot; nothing is added, removed or moved except the characters.',
  ];
  return parts.filter(Boolean).join(' ');
}

async function flowBrief() {
  const scene = requireScene();
  const d = dirs(scene);
  const plan = await loadPlan(scene);
  if (!plan.environment_lock) { plan.environment_lock = lockFrom(plan); await savePlan(scene, plan); }
  const l = plan.look ?? {};
  const loc = slug(plan.room?.name);
  const layout = path.join(d.temp, `layout_temp_${scene}.png`);
  const items = [];
  if (!plan.room?.env_master || !existsSync(path.resolve(workspace, plan.room.env_master))) {
    if (!existsSync(layout)) throw new Error(`run Stage 1 first: ${rel(layout)} is missing`);
    items.push({
      save: rel(path.join(d.prod, 'environments', `${loc}_env_master.png`)), ref: path.basename(layout),
      text: `reference ${path.basename(layout)} (layout reference): ${l.style ?? 'cinematic, photorealistic'} photo of ${plan.room?.label ?? plan.room?.name}, an EMPTY room with no people. Keep the reference's exact layout: camera position and height, framing, and a ${l.lens_mm ?? plan.camera?.lens ?? 35} mm lens. Every grey block in the reference is a real prop at that exact place and size; the black, white and yellow blocks are placeholders for people, so leave those spots empty. ${lockFrom(plan).replace(/^MASTER[^.]*\.\s*/, '')} No text, no watermark.`,
    });
  }
  for (const ch of plan.characters ?? []) {
    if (ch.sheet && existsSync(path.resolve(workspace, ch.sheet))) continue;
    items.push({
      save: rel(path.join(d.prod, 'characters', `${slug(ch.id)}_character_sheet.png`)),
      text: `character sheet of ${ch.label ?? ch.id}: ${ch.description ?? '(describe the character)'}. ${l.style ?? 'cinematic, photorealistic'}. ONE image with THREE panels side by side, left to right: (1) head-and-shoulders close-up, front view; (2) full body, front view; (3) full body, back view. The same person, outfit, colours and proportions in all three panels, neutral standing pose, arms relaxed at the sides, even soft studio light, plain neutral grey background #808080, a thin gap between panels, no text, no labels, no props.`,
    });
  }
  if (!items.length) return console.log('Nothing missing: skip Stage 2.');
  const messages = [];
  for (let i = 0; i < items.length; i += 24) messages.push(items.slice(i, i + 24)); // Flow's 24-item limit
  let n = 0;
  const body = messages.map((group, m) => {
    const refs = [...new Set(group.map((it) => it.ref).filter(Boolean))];
    const lines = group.map((it) => {
      n += 1;
      return `Image ${n}${it.ref ? ` — ${it.text}` : `: ${it.text}`}`;
    });
    return [`### Flow message ${m + 1}${refs.length ? ` (attach: ${refs.map((r) => rel(path.join(d.temp, r))).join(', ')})` : ''}`,
      '', '```', `Generate ${group.length} images, one per item, in this order.`, ...lines, '```'].join('\n');
  }).join('\n\n');
  n = 0;
  const saves = items.map((it) => `- Image ${++n} → \`${it.save}\``).join('\n');
  const out = path.join(d.prod, 'flow_brief.md');
  await writeFile(out, `# Flow brief — ${scene}\n\nOne Google Flow tab in the user's own AdFree Browser (processes/adfree-live.md). Send each message with its references attached, wait for every result, check each against its item, and save it under the exact name below.\n\n${body}\n\n## Save as\n\n${saves}\n`);
  console.log(`${items.length} Flow item(s) → ${rel(out)}`);
}

// ---------- Stage 4: Google Vids prompts ----------
const r1 = (v) => Math.round(v * 10) / 10;
function screenWords(c) {
  if (!c.in_frame) return 'out of frame';
  const x = c.screen_x < 0.33 ? 'left third' : c.screen_x < 0.67 ? 'centre' : 'right third';
  const y = c.screen_y > 0.66 ? 'upper' : c.screen_y < 0.33 ? 'lower' : 'middle';
  const size = c.distance_m < 1.5 ? 'close-up' : c.distance_m < 3 ? 'medium shot' : c.distance_m < 6 ? 'full shot' : 'wide shot';
  return `${x}, ${y} of frame, ${size} (${r1(c.distance_m)} m from camera)`;
}
function facingWords(c, cam) {
  const f = (c.facing_deg * Math.PI) / 180;
  const fwd = [Math.sin(f), -Math.cos(f)]; // facing 0 = -Y
  const toCam = [cam.location[0] - c.location[0], cam.location[1] - c.location[1]];
  const len = Math.hypot(...toCam) || 1;
  const dot = (fwd[0] * toCam[0] + fwd[1] * toCam[1]) / len;
  if (dot > 0.7) return 'facing the camera';
  if (dot < -0.7) return 'back to the camera';
  const d = [cam.target[0] - cam.location[0], cam.target[1] - cam.location[1]];
  const right = [d[1], -d[0]];
  return `in profile, facing screen ${fwd[0] * right[0] + fwd[1] * right[1] > 0 ? 'right' : 'left'}`;
}
function cameraWords(cam) {
  const [x, y, z] = cam.location, [tx, ty, tz] = cam.target;
  const deg = (Math.atan2(z - tz, Math.hypot(tx - x, ty - y)) * 180) / Math.PI;
  const angle = deg > 15 ? 'high angle looking down' : deg < -15 ? 'low angle looking up' : 'eye level';
  return `camera at (${x}, ${y}, ${z}) m, ${r1(z)} m high, ${angle}, aimed at (${tx}, ${ty}, ${tz}), ${cam.lens} mm lens`;
}

async function prompts() {
  const scene = requireScene();
  const d = dirs(scene);
  const plan = await loadPlan(scene);
  if (!existsSync(d.timeline)) throw new Error(`run Stage 1 first: ${rel(d.timeline)} is missing`);
  const tl = JSON.parse(await readFile(d.timeline, 'utf8'));
  if (!plan.environment_lock) { plan.environment_lock = lockFrom(plan); await savePlan(scene, plan); }
  const lock = plan.environment_lock.trim();
  const chars = new Map((plan.characters ?? []).map((c) => [c.id, c]));
  const env = plan.room?.env_master;
  if (!env) console.warn('warning: no environment photo yet (check-assets / Stage 2)');
  const mapping = (plan.characters ?? []).map((c) =>
    `- ${ROLE[c.role] ?? 'YELLOW'} block = ${c.label ?? c.id} (${ROLE_WORD[c.role] ?? ROLE_WORD.npc}) → looks exactly like \`${c.sheet ?? '(sheet missing)'}\`${c.description ? `: ${c.description}` : ''}. Never show the block itself.`).join('\n');
  const blocks = tl.segments.map((seg, i) => {
    const p = plan.segments?.[i] ?? {};
    const k = String(seg.index).padStart(2, '0');
    const prev = String(seg.index - 1).padStart(2, '0');
    const start = seg.index === 1 || seg.opens_on_cut
      ? `Start frame: \`${env ?? '(environment photo missing)'}\` (environment master photo${seg.opens_on_cut && seg.index > 1 ? '; this segment opens on a new shot, so no chain frame' : ''})`
      : `Start frame: \`${rel(path.join(d.temp, `chain_frame_${scene}_seg${prev}.png`))}\` (last frame of \`${rel(path.join(d.prod, 'segments', `${scene}_seg${prev}.mp4`))}\`)`;
    const who = (state) => [...Object.entries(state.characters)].map(([id, c]) =>
      `${ROLE[chars.get(id)?.role] ?? 'YELLOW'} = ${chars.get(id)?.label ?? id}: ${c.in_frame ? `${screenWords(c)}, ${facingWords(c, state.camera)}` : 'out of frame'}`).join('; ');
    const t0 = r1((seg.start - 1) / tl.fps), t1 = r1((seg.end - 1) / tl.fps);
    // Shot mode: one timed line per shot, times relative to this clip ("Shot 03 — (1.5–3.0 s)").
    const shotList = (seg.shots ?? []).map((n) => tl.shots?.find((s) => s.index === n)).filter(Boolean).map((s) => {
      const a = r1((s.start - seg.start) / tl.fps), b = r1((s.end + 1 - seg.start) / tl.fps);
      return `Shot ${String(s.index).padStart(2, '0')} — (${a}–${b} s) ${s.camera || '(camera move)'}; ${cameraWords(s.samples.first.camera)}. ${s.action || '(action)'}. Start: ${who(s.samples.first) || 'no characters'}. End: ${who(s.samples.last) || 'no characters'}.`;
    });
    const vidsSeconds = Math.min(15, Math.ceil(seg.seconds - 1e-6));
    return `## Segment ${k} — ${seg.seconds} s (Blender frames ${seg.start}–${seg.end}, timeline ${t0}–${t1} s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · Durasi video **${vidsSeconds} s**${vidsSeconds > seg.seconds + 0.01 ? ` (keep the first ${seg.seconds} s in the join)` : ''}${seg.seconds > 15 ? ' — WARNING: longer than the 15 s Omni maximum, split it' : ''} · keep the clip's own sound

**[Input Assets]**
- ${start}
${(plan.characters ?? []).map((c) => `- Character sheet: \`${c.sheet ?? '(missing)'}\``).join('\n')}
- Blocking video: \`${rel(path.join(d.temp, `blocking_chunk_${scene}_seg${k}.mp4`))}\` (motion and camera reference)

**[Master Environment Lock]**
\`\`\`
${lock}
\`\`\`

**[Character Mapping]**
${mapping}

**[Camera & Action Prompt]**
\`\`\`
${shotList.length ? `${seg.seconds}-second clip, ${shotList.length} shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
${shotList.join('\n')}` : `${seg.seconds}-second shot. Camera: ${p.camera ?? '(describe the camera move)'}.`}${shotList.length ? '' : ` It starts with the ${cameraWords(seg.first.camera)} and ends with the ${cameraWords(seg.last.camera)}, moving smoothly with no cuts. Action: ${p.action ?? '(describe the action)'}. At the start: ${who(seg.first) || 'no characters'}. At the end: ${who(seg.last) || 'no characters'}.`}${p.dialogue ? ` Dialogue: ${p.dialogue}` : ''}
\`\`\`

**[End-Frame Hook]**
\`\`\`
Final frame at ${seg.seconds} s: ${cameraWords(seg.last.camera)}. ${who(seg.last) || 'No characters'}. The last second settles and holds this exact composition, so the next segment starts from this frame.
\`\`\``;
  });
  const out = path.join(d.prod, 'vids_prompts.md');
  const notes = (tl.warnings ?? []).map((w) => `> warning: ${w}`).join('\n');
  await writeFile(out, `# Google Vids prompts — ${scene}

${tl.segments.length} segments, ${tl.fps} fps. Generate them in order in Google Vids (the user's own AdFree Browser) with Model video Omni, 1080p, Lanskap, and Durasi video set to each segment's length (up to 15 s).
Every line of dialogue is spoken by the characters in the clip itself: the Vids sound is the final sound (no voice re-made in MiniMax, no voice swap).
After each accepted segment: save it as \`${rel(path.join(d.prod, 'segments'))}/${scene}_segNN.mp4\`, make its chain frame with \`scripts/chain_frame.py\`, then generate the next segment from that frame. A rejected take is saved as \`${rel(d.temp)}/reroll_${scene}_segNN_<n>.mp4\`.
The Master Environment Lock below is identical in every segment: paste it verbatim.
${notes ? `\n${notes}\n` : ''}
${blocks.join('\n\n---\n\n')}
`);
  const copies = blocks.filter((b) => b.includes(lock)).length;
  if (copies !== blocks.length) throw new Error('Master Environment Lock is not identical in every segment');
  console.log(`${blocks.length} segment prompt(s), lock verbatim in all → ${rel(out)}`);
}

// ---------- Stage 5: cleanup ----------
const DISPOSABLE = [/^layout_temp_.*\.png$/i, /^blocking_chunk_.*\.mp4$/i, /^blocking_full_.*\.mp4$/i, /^shot_still_.*\.png$/i, /^chain_frame_.*\.png$/i, /^reroll_.*\.mp4$/i, /\.blend\d+$/i];
const hash = async (p) => createHash('sha256').update(await readFile(p)).digest('hex');
async function freeName(dir, name) {
  const { name: base, ext } = path.parse(name);
  let candidate = path.join(dir, name), i = 2;
  while (existsSync(candidate)) candidate = path.join(dir, `${base}-${i++}${ext}`);
  return candidate;
}
async function move(from, to) {
  try { await rename(from, to); } catch { await copyFile(from, to); await rm(from); } // across drives
}
async function pruneEmpty(dir, keepSelf) {
  let entries = [];
  try { entries = await readdir(dir, { withFileTypes: true }); } catch { return; }
  for (const e of entries) if (e.isDirectory()) await pruneEmpty(path.join(dir, e.name), false);
  if (!keepSelf && (await readdir(dir)).length === 0) await rmdir(dir);
}

async function cleanup() {
  const apply = flag('apply');
  const scene = opt('scene') ? slug(opt('scene')) : null;
  const ws = path.resolve(workspace);
  if (root === ws || root === path.parse(root).root || !path.basename(root)) throw new Error(`refusing to clean ${root}`);
  if (!existsSync(root)) throw new Error(`no production root at ${root}`);
  const vault = path.join(root, 'assets_vault');
  const prodRoot = path.join(root, 'productions');
  const productions = scene ? [path.join(prodRoot, scene)] : (await readdir(prodRoot, { withFileTypes: true }).catch(() => []))
    .filter((e) => e.isDirectory()).map((e) => path.join(prodRoot, e.name));
  const keep = [], drop = [], left = [];
  for (const prod of productions) {
    for (const category of VAULT) {
      for (const f of await list(path.join(prod, category))) {
        if (DISPOSABLE.some((re) => re.test(path.basename(f)))) continue;
        keep.push({ from: f, category });
      }
    }
  }
  const scope = scene ? [path.join(root, 'temp_disposable', scene), ...productions] : [root];
  const kept = new Set(keep.map((k) => k.from));
  for (const dir of scope) {
    for (const f of await walk(dir)) {
      if (DISPOSABLE.some((re) => re.test(path.basename(f)))) drop.push(f);
      else if (!kept.has(f) && !f.startsWith(vault + path.sep)) left.push(f);
    }
  }
  const lines = [`${apply ? 'Cleaning' : 'Dry run (add --apply to do it)'}: ${rel(root)}${scene ? ` / ${scene}` : ''}`];
  for (const k of keep) {
    const dir = path.join(vault, k.category);
    const same = (await list(dir)).find((v) => path.basename(v) === path.basename(k.from));
    let dupe = false;
    if (same) dupe = (await stat(same)).size === (await stat(k.from)).size && (await hash(same)) === (await hash(k.from));
    const target = dupe ? same : await freeName(dir, path.basename(k.from));
    lines.push(`KEEP  ${rel(k.from)} → ${rel(target)}${dupe ? ' (identical copy already in vault; source removed)' : ''}`);
    if (apply) {
      await mkdir(dir, { recursive: true });
      if (dupe) await rm(k.from); else await move(k.from, target);
    }
  }
  for (const f of drop) {
    lines.push(`DELETE ${rel(f)}`);
    if (apply) await rm(f, { force: true });
  }
  for (const f of left) lines.push(`LEFT  ${rel(f)} (not in either list)`);
  if (apply) {
    await pruneEmpty(path.join(root, 'temp_disposable'), true);
    for (const prod of productions) if (existsSync(prod)) await pruneEmpty(prod, true);
  }
  lines.push(`${keep.length} kept, ${drop.length} deleted, ${left.length} left in place.`);
  console.log(lines.join('\n'));
}

const commands = { init, 'check-assets': checkAssets, 'flow-brief': flowBrief, prompts, cleanup };
if (!commands[command]) {
  console.log('usage: node director.mjs <init|check-assets|flow-brief|prompts|cleanup> --scene <slug> [--root <dir>] [--apply]');
  process.exitCode = command ? 1 : 0;
} else {
  commands[command]().catch((e) => { console.error(`error: ${e.message}`); process.exitCode = 1; });
}
