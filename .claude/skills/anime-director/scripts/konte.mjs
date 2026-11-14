#!/usr/bin/env node
// anime-director: the e-konte (cut list) of an anime film -> directing checks, a
// readable storyboard, and one blender-flow-vids-director plan per cut with the
// camera placed from the shot words (size, angle, view, move) and the 180° side.
//
//   node konte.mjs init   --film <slug>                       productions/<slug>/konte.json from the example
//   node konte.mjs check  --film <slug>                       directing rules (FAIL exits 1, WARN advises)
//   node konte.mjs board  --film <slug>                       productions/<slug>/konte.md (e-konte table)
//   node konte.mjs plans  --film <slug> [--cut C003] [--force]  productions/<slug>_<cut>/plan.json per cut
//
// --root <dir> (or MRMAK_DIRECTOR_ROOT) changes the production root; default <workspace>/mr_mak,
// the same root as blender-flow-vids-director.
import { existsSync } from 'node:fs';
import { mkdir, readFile, writeFile } from 'node:fs/promises';
import { execFileSync } from 'node:child_process';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const workspace = path.resolve(here, '../../../..');
const directorScript = path.resolve(here, '../../blender-flow-vids-director/scripts/director.mjs');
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
const r2 = (v) => Math.round(v * 100) / 100;

// ---------- vocabulary ----------
// f = height of the frame at the subject as a share of the character's height.
export const SIZES = {
  ECU: { f: 0.12, lens: 85, word: 'extreme close-up (eyes only)' },
  CU: { f: 0.24, lens: 85, word: 'close-up (face fills the frame)' },
  MCU: { f: 0.38, lens: 65, word: 'medium close-up (chest up)' },
  MS: { f: 0.55, lens: 50, word: 'medium shot (waist up)' },
  MLS: { f: 0.78, lens: 40, word: 'medium long shot (knees up)' },
  FS: { f: 1.25, lens: 35, word: 'full shot (whole body, head to toe)' },
  LS: { f: 2.6, lens: 28, word: 'long shot (figure small in its surroundings)' },
  ELS: { f: 6, lens: 24, word: 'extreme long shot (the place dominates, people are tiny)' },
};
export const ANGLES = {
  eye: { el: 0, word: 'eye-level' },
  high: { el: 20, word: 'high angle looking down' },
  low: { el: -15, word: 'low angle looking up' },
  bird: { el: 65, word: "bird's-eye view from far above" },
  top: { el: 88, word: 'straight-down overhead shot' },
  worm: { el: -35, word: "worm's-eye view from the ground" },
};
export const VIEWS = ['single', 'ots', 'two', 'profile', 'front', 'back', 'pov', 'free'];
export const MOVES = {
  fix: 'locked-off camera, no movement at all (FIX)',
  handheld: 'locked framing with a very subtle handheld drift',
  shake: 'locked framing with a short sharp camera shake on the impact',
  pan_l: 'slow pan left that ends on the subject (PAN)',
  pan_r: 'slow pan right that ends on the subject (PAN)',
  tilt_up: 'slow tilt up that ends on the subject',
  tilt_down: 'slow tilt down that ends on the subject',
  tu: 'slow push in toward the subject (T.U.)',
  tb: 'slow pull back from the subject (T.B.)',
  dolly_in: 'dolly in toward the subject',
  dolly_out: 'dolly out away from the subject',
  track_l: 'lateral track to the left, background sliding past (BG slide)',
  track_r: 'lateral track to the right, background sliding past (BG slide)',
  follow: 'the camera follows the moving subject, keeping the same framing (follow, BG slide)',
  crane_up: 'crane up, rising into the final framing',
  crane_down: 'crane down, descending into the final framing',
  orbit_l: 'slow orbit to the left around the subject',
  orbit_r: 'slow orbit to the right around the subject',
};
export const TRANSITIONS = ['cut', 'match_cut', 'smash_cut', 'fade_in', 'fade_out', 'black_out', 'white_out', 'cross_dissolve', 'wipe', 'j_cut', 'l_cut'];
export const DEVICES = {
  hold: 'the character holds a still pose (anime hold); only hair, eyes and cloth move slightly',
  ma: 'a quiet pause: nothing happens, only the ambient life of the place moves (ma)',
  pillow_shot: 'an empty shot of the place without people (sky, wires, a light, a plant) that sets the mood',
  insert: 'an insert close-up of a hand, object or detail that tells the feeling without words',
  feet: 'a shot of the feet or legs whose small movements show the feeling',
  impact_frame: 'one or two impact frames at the hit: inverted black-and-white colours and heavy line art',
  speed_lines: 'anime speed lines streaming behind the moving subject',
  smear: 'smear frames on the fastest motion',
  postcard: 'the moment freezes into a painted pastel illustration (postcard-memory still)',
  split_screen: 'the frame splits into panels showing both characters at once',
  triple_take: 'the same key moment repeated three times in quick cuts from different sizes',
  head_tilt: 'the character looks back over the shoulder with the head tilted far back (stylised head tilt)',
  rack_focus: 'focus pulls from the foreground to the background (rack focus), shallow depth of field',
  bokeh: 'shallow depth of field with soft round bokeh lights',
  lens_flare: 'a soft anime lens flare and light leak from the light source',
  light_rays: 'rays of light falling through leaves or a window, dust shimmering in them',
  reflection: 'the subject seen through a reflection (window, puddle, mirror)',
  silhouette: 'the character in silhouette against a bright background',
  petals: 'petals or leaves drifting across the frame',
  rain: 'rain streaks and ripples, wet reflective surfaces',
  wind: 'wind moving hair, clothes and grass',
  eye_shine: 'large glossy eye highlights trembling with emotion',
  tears: 'tears welling up and catching the light',
  blush: 'blush lines appearing across the cheeks',
  chibi: 'a short comedic gag reaction drawn in a simplified chibi style',
  sweat_drop: 'a single large anime sweat drop on the side of the head',
  dutch: 'the horizon tilted (dutch angle)',
  text_card: 'a stark title card with large text on a flat background',
};
const WIDE = new Set(['LS', 'ELS']);
const ESTABLISH = new Set(['FS', 'LS', 'ELS']);

// ---------- load ----------
function filmDir(film) { return path.join(root, 'productions', film); }
function requireFilm() {
  const film = opt('film');
  if (!film) throw new Error('--film <slug> is required');
  return slug(film);
}
async function loadKonte(film) {
  const p = path.join(filmDir(film), 'konte.json');
  if (!existsSync(p)) throw new Error(`no konte: ${rel(p)} (run init first)`);
  return JSON.parse(await readFile(p, 'utf8'));
}

export function parseSeconds(v, fps = 24) {
  if (typeof v === 'number') return v;
  const m = /^\s*(\d+)\s*\+\s*(\d+)\s*$/.exec(String(v ?? ''));
  if (m) return Number(m[1]) + Number(m[2]) / fps;
  const n = Number(v);
  return Number.isFinite(n) ? n : NaN;
}
// Anime timesheet notation: seconds + frames (koma), "3+12" = 3 s 12 frames.
export function koma(sec, fps = 24) {
  const frames = Math.round(sec * fps);
  return `${Math.floor(frames / fps)}+${frames % fps}`;
}
// Japanese speech runs about 7-8 morae a second; count every visible character
// except punctuation and spaces, which is close enough for kana and kanji mixes.
export function speakSeconds(text) {
  const n = [...String(text ?? '').replace(/[\s、。！？!?…‥・「」『』（）()ー〜~,.\-]/g, '')].length;
  return n / 7 + 0.4;
}

const subjectsOf = (cut) => (Array.isArray(cut.subject) ? cut.subject : cut.subject ? [cut.subject] : []);
const speakers = (cut) => (cut.dialogue ?? []).map((l) => l.who);

// ---------- staging and the 180° line ----------
const rad = (d) => (d * Math.PI) / 180;
const deg = (r) => (r * 180) / Math.PI;
const front = (f) => [Math.sin(rad(f)), -Math.cos(rad(f))]; // facing 0 = -Y, as in blocking_scene.py
const facingOf = ([x, y]) => (deg(Math.atan2(x, -y)) + 360) % 360;
const unit = ([x, y]) => { const l = Math.hypot(x, y) || 1; return [x / l, y / l]; };
const rot = ([x, y], d) => [x * Math.cos(rad(d)) - y * Math.sin(rad(d)), x * Math.sin(rad(d)) + y * Math.cos(rad(d))];
const sub = (a, b) => [a[0] - b[0], a[1] - b[1]];
const add = (a, b) => [a[0] + b[0], a[1] + b[1]];
const mul = (a, k) => [a[0] * k, a[1] * k];

function stagedAt(entry) {
  if (!entry) return null;
  if (Array.isArray(entry)) return { location: entry.slice(0, 2), facing: 0 };
  return { location: entry.location.slice(0, 2), facing: entry.facing ?? 0 };
}

// Walks the scenes in order and yields every cut with its staging (start/end)
// and the camera side, so check, board and plans agree on continuity.
export function* walk(konte) {
  for (const scene of konte.scenes ?? []) {
    const staging = {};
    for (const [id, e] of Object.entries(scene.staging ?? {})) staging[id] = stagedAt(e);
    let side = scene.side === 'right' ? -1 : 1;
    for (const [i, cut] of (scene.cuts ?? []).entries()) {
      for (const [id, e] of Object.entries(cut.staging ?? {})) staging[id] = stagedAt(e);
      if (cut.cross_axis) side = -side;
      const start = structuredClone(staging);
      for (const [id, e] of Object.entries(cut.moves_to ?? {})) {
        const to = stagedAt(e);
        const from = staging[id]?.location ?? to.location;
        const travel = sub(to.location, from);
        staging[id] = { location: to.location, facing: Array.isArray(e) ? (Math.hypot(...travel) > 0.01 ? facingOf(travel) : staging[id]?.facing ?? 0) : to.facing };
      }
      yield { scene, cut, index: i, start, end: structuredClone(staging), side };
    }
  }
}

// ---------- camera placement ----------
export function placeCamera(konte, { scene, cut, start, side }) {
  const res = konte.resolution ?? [1920, 1080];
  const sensorH = (36 * res[1]) / res[0];
  const size = SIZES[cut.size] ?? SIZES.MS;
  const ang = ANGLES[cut.angle ?? 'eye'] ?? ANGLES.eye;
  const chars = new Map((konte.characters ?? []).map((c) => [c.id, c]));
  const subs = subjectsOf(cut);
  const words = [];

  if (!subs.length || subs[0] === 'room') { // establishing or pillow shot of the place itself
    const room = konte.rooms?.[scene.room] ?? {};
    const [sx = 6, sy = 6] = room.size ?? [];
    const lens = cut.lens ?? size.lens;
    const back = [0, sy / 2];
    let cam = [0, -sy / 2 + 0.3];
    if (cut.yaw) cam = rot(cam, cut.yaw);
    const camZ = Math.max(0.15, 1.4 + Math.tan(rad(Math.min(ang.el, 60))) * sy * 0.5);
    return { lens, cam: [...cam, camZ], target: [...back, 1.2], F: Math.max(sx, sy), words };
  }

  const pos = (id) => start[id]?.location ?? [0, 0];
  const H = Math.max(...subs.map((id) => chars.get(id)?.height ?? 1.6));
  const F = size.f * H;
  let cz = WIDE.has(cut.size) ? H * 0.75 : Math.max(H * 1.05 - F / 2, F * 0.44);
  if (cut.size === 'ECU') cz = H * 0.93;
  const mid = mul(subs.map(pos).reduce(add, [0, 0]), 1 / subs.length);
  const sep = Math.max(0, ...subs.flatMap((a) => subs.map((b) => Math.hypot(...sub(pos(a), pos(b))))));
  let lens = cut.lens ?? size.lens;
  let d = Math.max((F / 2) / (sensorH / 2 / lens), sep ? (sep + 0.8) / 2 / (18 / lens) : 0);

  const axis = Array.isArray(scene.axis) && scene.axis.length === 2 && start[scene.axis[0]] && start[scene.axis[1]] ? scene.axis : null;
  const n = axis ? mul(unit(rot(sub(pos(axis[1]), pos(axis[0])), 90)), side) : null; // camera side of the line
  const A = subs[0];
  const view = cut.view ?? (subs.length > 1 ? 'two' : axis?.includes(A) ? 'single' : 'front');
  const other = cut.over ?? (axis?.includes(A) ? axis.find((x) => x !== A) : null);
  const el = rad(ang.el);
  let dir; let look = [0, 0]; let cam;

  if (view === 'pov') {
    const owner = cut.pov ?? other;
    const eye = [...pos(owner), (chars.get(owner)?.height ?? 1.6) * 0.93];
    const dist = Math.hypot(...sub(mid, eye));
    if (!cut.lens) lens = Math.min(200, Math.max(18, (sensorH * dist) / F));
    words.push(`point of view of ${chars.get(owner)?.label ?? owner}`);
    return { lens: Math.round(lens), cam: eye, target: [...mid, cz], F, words };
  }
  if (view === 'two') {
    const line = subs.length > 1 ? sub(pos(subs[1]), pos(subs[0])) : front(start[A]?.facing ?? 0);
    dir = n ?? mul(unit(rot(line, 90)), side);
  } else if (['single', 'ots', 'profile'].includes(view) && other && start[other]) {
    const u = unit(sub(pos(other), pos(A)));
    const sideN = n ?? mul(unit(rot(u, 90)), side);
    let theta = view === 'profile' ? 85 : 30;
    if (view === 'ots') {
      const need = (Math.hypot(...sub(pos(other), pos(A))) + 0.6) / Math.cos(el);
      if (d < need) { d = need; if (!cut.lens) lens = (sensorH * d) / F; }
      theta = deg(Math.asin(Math.min(0.9, 0.45 / (d * Math.cos(el)))));
      words.push(`over the shoulder of ${chars.get(other)?.label ?? other} in the foreground`);
    }
    dir = unit(add(mul(u, Math.cos(rad(theta))), mul(sideN, Math.sin(rad(theta)))));
    look = mul(u, F * 0.12); // leave looking room on the side the character looks to
  } else if (view === 'back') {
    dir = mul(front(start[A]?.facing ?? 0), -1);
  } else {
    dir = rot(front(start[A]?.facing ?? 0), view === 'free' ? 0 : 15 * side);
  }
  if (cut.yaw) dir = rot(dir, cut.yaw);
  const hd = d * Math.cos(el);
  cam = [...add(mid, mul(dir, hd)), Math.max(0.12, cz + d * Math.sin(el))];
  return { lens: Math.round(lens), cam, target: [...add(mid, look), cz], F, words };
}

function movePaths(cut, placed, startStage, endStage) {
  const { cam, target, F } = placed;
  const v = unit(sub(target, cam));
  const right = [v[1], -v[0]];
  const w = F * (16 / 9);
  const c3 = (p, dxy = [0, 0], dz = 0) => [r2(p[0] + dxy[0]), r2(p[1] + dxy[1]), r2(p[2] + dz)];
  const scaleFrom = (k) => [r2(target[0] + (cam[0] - target[0]) * k), r2(target[1] + (cam[1] - target[1]) * k), r2(target[2] + (cam[2] - target[2]) * k)];
  const still = [c3(cam), c3(cam, [0.001, 0])];
  const T = [c3(target)];
  switch (cut.move ?? 'fix') {
    case 'pan_l': return { path: still, target_path: [c3(target, mul(right, w * 0.45)), c3(target)] };
    case 'pan_r': return { path: still, target_path: [c3(target, mul(right, -w * 0.45)), c3(target)] };
    case 'tilt_up': return { path: still, target_path: [c3(target, [0, 0], -F * 0.6), c3(target)] };
    case 'tilt_down': return { path: still, target_path: [c3(target, [0, 0], F * 0.6), c3(target)] };
    case 'tu': case 'dolly_in': return { path: [scaleFrom(1.45), c3(cam)], target_path: T };
    case 'tb': case 'dolly_out': return { path: [c3(cam), scaleFrom(1.45)], target_path: T };
    case 'track_l': return { path: [c3(cam, mul(right, w * 0.2)), c3(cam, mul(right, -w * 0.2))], target_path: [c3(target, mul(right, w * 0.2)), c3(target, mul(right, -w * 0.2))] };
    case 'track_r': return { path: [c3(cam, mul(right, -w * 0.2)), c3(cam, mul(right, w * 0.2))], target_path: [c3(target, mul(right, -w * 0.2)), c3(target, mul(right, w * 0.2))] };
    case 'crane_up': return { path: [c3(cam, [0, 0], -Math.min(1, cam[2] - 0.15)), c3(cam)], target_path: T };
    case 'crane_down': return { path: [c3(cam, [0, 0], 1.2), c3(cam)], target_path: T };
    case 'orbit_l': case 'orbit_r': {
      const s = cut.move === 'orbit_l' ? -1 : 1;
      const arm = sub(cam, target);
      const pts = [-35, -17.5, 0].map((a) => c3([...add(target, rot(arm, a * s)), cam[2]]));
      return { path: pts, target_path: T };
    }
    case 'follow': {
      const ids = subjectsOf(cut).filter((id) => startStage[id] && endStage[id]);
      const delta = ids.length ? mul(ids.map((id) => sub(endStage[id].location, startStage[id].location)).reduce(add, [0, 0]), 1 / ids.length) : [0, 0];
      return { path: [c3(cam), c3(cam, delta)], target_path: [c3(target), c3(target, delta)] };
    }
    default: return { path: still, target_path: T };
  }
}

// ---------- words for the Vids prompt ----------
function cameraLine(konte, item, placed) {
  const { cut } = item;
  const chars = new Map((konte.characters ?? []).map((c) => [c.id, c]));
  const subs = subjectsOf(cut);
  const who = subs[0] === 'room' || !subs.length ? 'the empty place' : subs.map((id) => chars.get(id)?.label ?? id).join(' and ');
  const parts = [
    `${SIZES[cut.size]?.word ?? cut.size} of ${who}`,
    ANGLES[cut.angle ?? 'eye']?.word,
    ...placed.words,
    cut.dutch && `horizon tilted ${cut.dutch}° (dutch angle)`,
    MOVES[cut.move ?? 'fix'],
    `${placed.lens} mm lens`,
  ];
  return parts.filter(Boolean).join(', ');
}
function actionLine(cut) {
  const dev = (cut.devices ?? []).map((d) => DEVICES[d] ?? d);
  return [cut.action, cut.acting && `Acting: ${cut.acting}`, ...dev].filter(Boolean).join('. ').replace(/\.\./g, '.');
}
function dialogueLine(konte, cut) {
  const chars = new Map((konte.characters ?? []).map((c) => [c.id, c]));
  return (cut.dialogue ?? []).map((l) => {
    const name = chars.get(l.who)?.label ?? l.who;
    const voice = typeof chars.get(l.who)?.voice === 'string' ? `voice: ${chars.get(l.who).voice}` : null;
    const how = [l.off ? 'off-screen, not seen speaking' : 'speaks on screen, lips moving', voice, l.delivery].filter(Boolean).join(', ');
    return `${name} (${how}) says in Japanese: "${l.ja}"${l.en ? ` (meaning: ${l.en})` : ''}`;
  }).join(' Then ');
}

// ---------- check ----------
function check(konte) {
  const fps = konte.fps ?? 24;
  const out = [];
  const fail = (where, msg) => out.push(`FAIL ${where}: ${msg}`);
  const warn = (where, msg) => out.push(`WARN ${where}: ${msg}`);
  const chars = new Map((konte.characters ?? []).map((c) => [c.id, c]));
  let total = 0; let cuts = 0;
  const byScene = new Map();
  for (const item of walk(konte)) {
    const { scene, cut, start } = item;
    const at = `${scene.id}/${cut.id ?? `#${item.index + 1}`}`;
    if (!byScene.has(scene)) byScene.set(scene, []);
    byScene.get(scene).push(item);
    const s = parseSeconds(cut.seconds, fps);
    if (!cut.id) fail(at, 'cut has no id');
    if (!Number.isFinite(s) || s <= 0) fail(at, 'seconds missing (number or "s+frames", e.g. "3+12")');
    else { total += s; cuts++; }
    if (Number.isFinite(s) && s >= 15) fail(at, `one camera for ${s.toFixed(1)} s: the camera must change in under 15 s so the film never drags — split it into two cuts (another size or angle)`);
    if (!SIZES[cut.size]) fail(at, `size must be one of ${Object.keys(SIZES).join(' ')}`);
    if (cut.angle && !ANGLES[cut.angle]) fail(at, `angle must be one of ${Object.keys(ANGLES).join(' ')}`);
    if (cut.view && !VIEWS.includes(cut.view)) fail(at, `view must be one of ${VIEWS.join(' ')}`);
    if (cut.move && !MOVES[cut.move]) fail(at, `move must be one of ${Object.keys(MOVES).join(' ')}`);
    if (cut.transition && !TRANSITIONS.includes(cut.transition)) fail(at, `transition must be one of ${TRANSITIONS.join(' ')}`);
    for (const d of cut.devices ?? []) if (!DEVICES[d]) warn(at, `device "${d}" is not in the list; it goes into the prompt as written`);
    if (!cut.purpose) fail(at, 'purpose missing: say what this cut does for the story or the feeling');
    if (!konte.rooms?.[scene.room]) fail(at, `scene room "${scene.room}" is not in rooms`);
    for (const id of subjectsOf(cut)) {
      if (id === 'room') continue;
      if (!chars.has(id)) fail(at, `subject "${id}" is not a character`);
      else if (!start[id]) fail(at, `subject "${id}" has no staging position in this scene`);
    }
    for (const l of cut.dialogue ?? []) {
      if (!chars.has(l.who)) fail(at, `dialogue speaker "${l.who}" is not a character`);
      if (!l.ja) fail(at, 'dialogue line has no "ja" (anime dialogue is in Japanese)');
    }
    const need = (cut.dialogue ?? []).reduce((t, l) => t + speakSeconds(l.ja), 0);
    if (Number.isFinite(s) && need > s + 0.05 && !cut.carry) fail(at, `the lines need about ${need.toFixed(1)} s but the cut is ${s.toFixed(1)} s: lengthen it, split the line over cuts, or set "carry": true for a J/L-cut`);
    if (cut.view === 'ots' && !(cut.over ?? (scene.axis ?? []).find((x) => x !== subjectsOf(cut)[0]))) fail(at, 'an over-the-shoulder cut needs "over" or a scene axis');
    if (cut.view === 'pov' && !(cut.pov ?? (scene.axis ?? []).find((x) => x !== subjectsOf(cut)[0]))) fail(at, 'a POV cut needs "pov" (whose eyes)');
    const roles = Object.keys(start).map((id) => chars.get(id)?.role);
    if (roles.filter((r) => r === 'main').length > 1 || roles.filter((r) => r === 'second').length > 1) fail(at, 'Blender blocking allows one main (BLACK) and one second (WHITE) per cut; make the others npc');
    if (Number.isFinite(s) && s < 0.75 && !(cut.devices ?? []).some((d) => ['impact_frame', 'triple_take', 'smear'].includes(d))) warn(at, `a ${s.toFixed(2)} s cut reads only as a flash; keep it for impacts`);
    if (cut.cross_axis && !(['front', 'back'].includes(cut.view) || ['orbit_l', 'orbit_r', 'track_l', 'track_r', 'follow'].includes(cut.move))) warn(at, 'crosses the 180° line on a plain cut: the audience loses who looks where. Cross on screen (orbit/track) or through a neutral front/back cut');
  }

  for (const [scene, items] of byScene) {
    const at = scene.id;
    const firstSubs = subjectsOf(items[0].cut);
    if (!(ESTABLISH.has(items[0].cut.size) || firstSubs[0] === 'room' || (items[0].cut.devices ?? []).includes('pillow_shot'))) warn(at, 'opens without establishing the place (LS/ELS, a pillow shot, or FS). Open on space unless the confusion is intended');
    for (let i = 2; i < items.length; i++) {
      const [a, b, c] = [items[i - 2].cut, items[i - 1].cut, items[i].cut];
      if (a.size === b.size && b.size === c.size && String(subjectsOf(a)) === String(subjectsOf(c))) warn(`${at}/${c.id}`, `three ${c.size} cuts in a row: vary the size to give the scene a pulse`);
    }
    for (let i = 1; i < items.length; i++) {
      const [a, b] = [items[i - 1].cut, items[i].cut];
      if (a.size === b.size && String(subjectsOf(a)) === String(subjectsOf(b)) && (a.view ?? '') === (b.view ?? '') && (a.angle ?? 'eye') === (b.angle ?? 'eye') && !b.cross_axis) warn(`${at}/${b.id}`, 'same subject, size, view and angle as the previous cut: a jump cut. Change the size or the angle by at least 30°');
    }
    const talking = items.filter((it) => it.cut.dialogue?.length);
    if (talking.length) {
      const reactions = items.filter((it, i) => {
        const subs = subjectsOf(it.cut);
        const prevLines = speakers(items[i - 1]?.cut ?? {});
        const nowLines = speakers(it.cut);
        return subs.length && subs[0] !== 'room' && subs.some((id) => !nowLines.includes(id) && (nowLines.length || prevLines.length))
          || (it.cut.dialogue ?? []).some((l) => l.off);
      });
      if (!reactions.length) warn(at, 'dialogue but no reaction cut: show the listener (or the speaker off-screen) — in anime the feeling lives in the listener');
      if (!items.some((it) => !it.cut.dialogue?.length && parseSeconds(it.cut.seconds, fps) >= 1.5)) warn(at, 'dialogue without a silent cut of 1.5 s or more: give the scene ma (a breath) before or after the key line');
    }
    const counts = {};
    for (const it of items) for (const d of it.cut.devices ?? []) counts[d] = (counts[d] ?? 0) + 1;
    for (const [d, k] of Object.entries(counts)) if (k > 2 && !['hold', 'ma', 'insert', 'wind', 'rain', 'petals'].includes(d)) warn(at, `"${d}" used ${k} times: a signature device loses its punch when it repeats`);
    if (items.length >= 4) {
      const beats = new Set(items.map((it) => it.cut.beat).filter(Boolean));
      if (!['jo', 'ha', 'kyu'].every((b) => beats.has(b))) warn(at, 'beats should cover jo (calm set-up), ha (build and break) and kyu (fast climax, then release)');
      if (!items.some((it) => ESTABLISH.has(it.cut.size) || subjectsOf(it.cut)[0] === 'room')) warn(at, 'every cut is close: one wider cut lets the audience breathe and see the space');
      const lens = items.map((it) => parseSeconds(it.cut.seconds, fps));
      const avg = lens.reduce((a, b) => a + b, 0) / lens.length;
      if (Math.max(...lens) - Math.min(...lens) < avg * 0.35) warn(at, 'every cut has nearly the same length: rhythm comes from mixing short and long cuts');
    }
  }
  const asl = cuts ? total / cuts : 0;
  out.push(`INFO ${cuts} cuts, ${koma(total, fps)} (${total.toFixed(1)} s), average ${asl.toFixed(1)} s per cut (TV anime runs about 3-5 s; quiet drama longer, action shorter)`);
  return out;
}

// ---------- board ----------
function board(konte, film) {
  const fps = konte.fps ?? 24;
  const chars = new Map((konte.characters ?? []).map((c) => [c.id, c]));
  const esc = (s) => String(s ?? '').replace(/\|/g, '\\|').replace(/\n/g, '<br>');
  const lines = [`# ${konte.title ?? film} — e-konte`, ''];
  if (konte.logline) lines.push(`**Logline:** ${konte.logline}`, '');
  if (konte.theme) lines.push(`**Theme:** ${konte.theme}`, '');
  if (konte.style_refs?.length) lines.push(`**Direction:** ${konte.style_refs.join('; ')}`, '');
  let current = null;
  let total = 0;
  for (const item of walk(konte)) {
    const { scene, cut } = item;
    if (scene !== current) {
      current = scene;
      lines.push('', `## ${scene.id} — ${scene.title ?? scene.room}`, '');
      if (scene.purpose) lines.push(`Purpose: ${scene.purpose}  `);
      if (scene.emotion) lines.push(`Emotion: ${scene.emotion}  `);
      if (scene.axis) lines.push(`Axis: ${scene.axis.join(' ↔ ')}, camera on the ${scene.side ?? 'left'} side  `);
      lines.push('', '| CUT | PICTURE | ACTION | DIALOGUE | SOUND | TIME |', '| --- | --- | --- | --- | --- | --- |');
    }
    const placed = placeCamera(konte, item);
    const s = parseSeconds(cut.seconds, fps);
    total += s;
    const thumb = path.join(root, 'temp_disposable', `${film}_${slug(cut.id)}`, `layout_temp_${film}_${slug(cut.id)}.png`);
    const pic = [
      existsSync(thumb) ? `![](${path.relative(filmDir(film), thumb).replaceAll('\\', '/')})` : '',
      `**${cut.size}** · ${cut.angle ?? 'eye'} · ${cut.view ?? ''} ${subjectsOf(cut).map((id) => chars.get(id)?.label ?? id).join(' + ')}`,
      `${MOVES[cut.move ?? 'fix'].split(' (')[0]} · ${placed.lens} mm${cut.dutch ? ` · dutch ${cut.dutch}°` : ''}`,
      cut.transition && cut.transition !== 'cut' ? `→ ${cut.transition}` : '',
      cut.cross_axis ? '⚠ crosses the axis' : '',
    ].filter(Boolean).join('<br>');
    const act = [cut.action, cut.acting && `*${cut.acting}*`, (cut.devices ?? []).length && `[${cut.devices.join(', ')}]`, cut.purpose && `→ ${cut.purpose}`, cut.beat && `(${cut.beat})`].filter(Boolean).join('<br>');
    const dia = (cut.dialogue ?? []).map((l) => `**${chars.get(l.who)?.label ?? l.who}${l.off ? ' (OFF)' : ''}:** 「${l.ja}」${l.en ? `<br>*${l.en}*` : ''}`).join('<br>');
    const snd = [cut.sfx && `SE: ${cut.sfx}`, cut.music && `M: ${cut.music}`].filter(Boolean).join('<br>');
    lines.push(`| ${esc(cut.id)} | ${esc(pic)} | ${esc(act)} | ${esc(dia)} | ${esc(snd)} | ${koma(s, fps)} |`);
  }
  lines.push('', `Total: ${koma(total, fps)} (${total.toFixed(1)} s). TIME is seconds+frames at ${fps} fps.`);
  return `${lines.join('\n')}\n`;
}

// ---------- plans ----------
// Google Vids Omni makes one clip of up to 15 s, its length set to what the cut needs.
const VIDS_MAX = 15;
function segmentsFor(seconds) {
  const n = Math.max(1, Math.ceil(seconds / VIDS_MAX - 1e-9));
  return Array.from({ length: n }, () => Math.round((seconds / n) * 100) / 100);
}
const vidsDuration = (s) => Math.min(VIDS_MAX, Math.ceil(s - 1e-6));

function planFor(konte, film, item) {
  const { scene, cut, start, end } = item;
  const fps = konte.fps ?? 24;
  const chars = new Map((konte.characters ?? []).map((c) => [c.id, c]));
  const seconds = parseSeconds(cut.seconds, fps);
  const placed = placeCamera(konte, item);
  const paths = movePaths(cut, placed, start, end);
  const endFrame = 1 + Math.round(seconds * fps);
  const segs = segmentsFor(seconds);
  const room = structuredClone(konte.rooms[scene.room]);
  // Cuts that share a background (kenyō, the same layout reused) share one environment photo.
  room.name = `${room.name ?? scene.room}_${slug(cut.bg ?? cut.id)}`;
  room.env_master = null;
  const look = { ...(konte.look ?? {}), lens_mm: placed.lens };
  const lock = (konte.environment_lock ?? '').replace(/Lens: \d+(\.\d+)? mm/, `Lens: ${placed.lens} mm`);
  const characters = Object.keys(start).filter((id) => chars.has(id)).map((id) => {
    const c = chars.get(id);
    const keys = [{ frame: 1, location: start[id].location, facing: Math.round(start[id].facing) }];
    const e = end[id];
    if (e && (Math.hypot(...sub(e.location, start[id].location)) > 0.01 || e.facing !== start[id].facing)) {
      keys.push({ frame: endFrame, location: e.location, facing: Math.round(e.facing) });
    }
    return { id, label: c.label, role: c.role ?? 'npc', height: c.height ?? 1.6, description: c.description, sheet: c.sheet ?? null, keys };
  });
  const dialogue = dialogueLine(konte, cut);
  const camera = cameraLine(konte, item, placed);
  const action = actionLine(cut);
  return {
    scene: `${film}_${slug(cut.id)}`,
    fps,
    resolution: konte.resolution ?? [1920, 1080],
    room,
    look,
    environment_lock: lock,
    characters,
    camera: {
      lens: placed.lens,
      path: paths.path,
      target_path: paths.target_path,
      rail_keys: [[1, 0], [endFrame, 1]],
      target_keys: paths.target_path.length > 1 ? [[1, 0], [endFrame, 1]] : null,
    },
    segments: segs.map((sec, i) => ({
      seconds: sec,
      camera: i === 0 ? camera : `the same shot continues: ${camera}`,
      action: i === 0 ? action : `${action} (continued)`,
      ...(dialogue && i === 0 ? { dialogue } : {}),
    })),
    konte: {
      film, scene: scene.id, cut: cut.id, seconds: r2(seconds), time: koma(seconds, fps),
      vids: { model: 'Omni', resolution: '1080p', aspect: 'Lanskap', duration_s: segs.map(vidsDuration) },
      trim: segs.some((sec) => vidsDuration(sec) > sec + 0.01) ? `Vids makes whole seconds: keep ${koma(seconds, fps)} of the accepted take in the join` : 'use the whole take',
      sound: 'the Vids clip sound as generated (voices, ambience); no MiniMax voice, no voice swap',
      transition: cut.transition ?? 'cut', sfx: cut.sfx ?? null, music: cut.music ?? null,
      lines: (cut.dialogue ?? []).map((l) => ({ who: l.who, ja: l.ja, en: l.en ?? null, off: !!l.off, delivery: l.delivery ?? null, voice: chars.get(l.who)?.voice ?? null })),
      // voice = the character's fixed voice description, written into every Vids prompt (no MiniMax)
    },
  };
}

// ---------- commands ----------
async function main() {
  if (command === 'init') {
    const film = requireFilm();
    const p = path.join(filmDir(film), 'konte.json');
    await mkdir(filmDir(film), { recursive: true });
    if (existsSync(p)) return console.log(`kept existing ${rel(p)}`);
    const t = JSON.parse(await readFile(path.join(here, 'konte.example.json'), 'utf8'));
    t.film = film;
    await writeFile(p, `${JSON.stringify(t, null, 2)}\n`);
    return console.log(`edit ${rel(p)} (template copied)`);
  }
  if (command === 'check') {
    const film = requireFilm();
    const report = check(await loadKonte(film));
    console.log(report.join('\n'));
    if (report.some((l) => l.startsWith('FAIL'))) process.exitCode = 1;
    return;
  }
  if (command === 'board') {
    const film = requireFilm();
    const p = path.join(filmDir(film), 'konte.md');
    await writeFile(p, board(await loadKonte(film), film));
    return console.log(`wrote ${rel(p)}`);
  }
  if (command === 'plans') {
    const film = requireFilm();
    const konte = await loadKonte(film);
    const report = check(konte);
    if (report.some((l) => l.startsWith('FAIL'))) {
      console.log(report.filter((l) => l.startsWith('FAIL')).join('\n'));
      throw new Error('fix the FAIL lines first (node konte.mjs check)');
    }
    const only = opt('cut');
    for (const item of walk(konte)) {
      if (only && slug(item.cut.id) !== slug(only)) continue;
      const plan = planFor(konte, film, item);
      const prod = path.join(root, 'productions', plan.scene);
      const p = path.join(prod, 'plan.json');
      if (existsSync(p) && !flag('force')) { console.log(`kept ${rel(p)} (--force rewrites it)`); continue; }
      if (!existsSync(p) && existsSync(directorScript)) {
        execFileSync(process.execPath, [directorScript, 'init', '--scene', plan.scene, '--root', root], { stdio: 'ignore' });
      }
      await mkdir(prod, { recursive: true });
      await writeFile(p, `${JSON.stringify(plan, null, 2)}\n`);
      console.log(`wrote ${rel(p)}  (${plan.konte.time}, ${plan.segments.length} segment${plan.segments.length > 1 ? 's' : ''}, ${plan.camera.lens} mm)`);
    }
    return;
  }
  console.log('usage: node konte.mjs init|check|board|plans --film <slug> [--cut <id>] [--force] [--root <dir>]');
  process.exitCode = command ? 1 : 0;
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  main().catch((e) => { console.error(e.message); process.exitCode = 1; });
}
