// Build the blocking plan (plan_S<nn>.json) from the konte.
// One camera per cut, always INSIDE the room: the distance the lens asks for is
// clamped to the space that exists, and the lens is solved back from that distance
// so the boarded frame height stays the same. A camera that ends up inside a wall
// is useless to Flow and Vids: it renders a grey slab instead of the scene.
import fs from "node:fs";
import path from "node:path";

const PROD = "mr_mak/productions/tabi_no_majo_e01";
const konte = JSON.parse(fs.readFileSync(path.join(PROD, "konte.json"), "utf8"));

const FRAME_H = { ELS: 8.0, LS: 5.0, MLS: 3.2, MS: 2.2, MCU: 1.3, CU: 0.7, ECU: 0.35 };
const LENS = { ELS: 35, LS: 35, MLS: 40, MS: 50, MCU: 65, CU: 85, ECU: 85 };
const SENSOR_H = 36 * 9 / 16; // 20.25 mm

const ROLE = { hero: "main", livia: "second", fio: "second" };
const MARGIN = 0.9; // keep the camera at least this far from any wall

const vec = (x, y, z = 0) => [x, y, z];
const sub = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
const add = (a, b) => [a[0] + b[0], a[1] + b[1], a[2] + b[2]];
const mul = (a, k) => [a[0] * k, a[1] * k, a[2] * k];
const len2 = (a) => Math.hypot(a[0], a[1]);
const norm2 = (a) => { const l = len2(a) || 1; return [a[0] / l, a[1] / l, 0]; };
const perpLeft = (d) => [-d[1], d[0], 0];

const stagePoint = (scene, id) => {
  const s = scene.staging?.[id];
  return s ? vec(s.location[0], s.location[1], 0) : null;
};
const headZ = (id) => (konte.characters.find((c) => c.id === id)?.height ?? 1.6) * 0.9;

// how far from `from` we can travel along `dir` before leaving the room
function roomLimit(room, from, dir) {
  const [sx, sy, sz] = room.size;
  if (room.shape === "cylinder") {
    const r = sx / 2 - MARGIN;
    const ox = from[0], oy = from[1];
    const a = dir[0] ** 2 + dir[1] ** 2;
    const b = 2 * (ox * dir[0] + oy * dir[1]);
    const c = ox * ox + oy * oy - r * r;
    const disc = b * b - 4 * a * c;
    if (a < 1e-9 || disc <= 0) return 0;
    return Math.max(0, (-b + Math.sqrt(disc)) / (2 * a));
  }
  const limits = [];
  const hx = sx / 2 - MARGIN, hy = sy / 2 - MARGIN;
  if (Math.abs(dir[0]) > 1e-9) limits.push(((dir[0] > 0 ? hx : -hx) - from[0]) / dir[0]);
  if (Math.abs(dir[1]) > 1e-9) limits.push(((dir[1] > 0 ? hy : -hy) - from[1]) / dir[1]);
  const positive = limits.filter((v) => v > 0);
  return positive.length ? Math.min(...positive) : 0;
}

const clampZ = (room, z) => Math.min(Math.max(z, 0.35), room.size[2] - 0.7);

function buildPlan(scene) {
  const room = konte.rooms[scene.room];
  if (!room) throw new Error(`${scene.id}: unknown room ${scene.room}`);

  const axisIds = (scene.axis || []).filter((id) => stagePoint(scene, id));
  const A = axisIds[0] ? stagePoint(scene, axisIds[0]) : vec(0, 0);
  const B = axisIds[1] ? stagePoint(scene, axisIds[1]) : add(A, vec(0, 4));
  const D = norm2(sub(B, A));
  const left = mul(perpLeft(D), scene.side === "right" ? -1 : 1);

  const shots = [];
  const notes = [];
  for (const cut of scene.cuts) {
    const size = cut.size || "MS";
    const wantLens = LENS[size] ?? 50;
    const frameH = FRAME_H[size] ?? 2.2;
    const wantDist = (frameH * wantLens) / SENSOR_H;

    const subjects = String(cut.subject || "").split(",").map((s) => s.trim()).filter((s) => s && s !== "room");
    const isRoom = cut.subject === "room" || subjects.length === 0;

    let target, anchor, backDir, topZ;
    if (isRoom) {
      // A room shot aims at the middle of the room, not at the vault: aiming at
      // 2 m in a 7 m room with an 18 mm lens turns an 8-second shot into ceiling.
      target = vec(0, 0, clampZ(room, 1.35));
      anchor = vec(0, 0, 0);           // measured from the middle of the room
      backDir = norm2(left);           // pull back along the scene's camera side
      topZ = clampZ(room, 2.7);
    } else if (subjects.length === 1) {
      const p = stagePoint(scene, subjects[0]) || vec(0, 0);
      const z = headZ(subjects[0]);
      target = vec(p[0], p[1], z);
      anchor = vec(p[0], p[1], 0);
      backDir = norm2(left);
      topZ = clampZ(room, cut.angle === "high" ? z + 1.9 : z);
    } else {
      const pa = stagePoint(scene, subjects[0]) || vec(0, 0);
      const pb = stagePoint(scene, subjects[1]) || vec(0, 4);
      const mid = vec((pa[0] + pb[0]) / 2, (pa[1] + pb[1]) / 2, 0);
      const z = (headZ(subjects[0]) + headZ(subjects[1])) / 2;
      target = vec(mid[0], mid[1], z);
      anchor = mid;
      backDir = norm2(left);
      topZ = clampZ(room, cut.angle === "high" ? z + 1.7 : z);
    }

    // pull the camera back only as far as the room allows
    const limit = roomLimit(room, anchor, backDir);
    const dist = Math.max(0.6, Math.min(wantDist, limit || wantDist));
    let lens = wantLens;
    if (dist < wantDist - 1e-6) {
      // same frame height at a shorter distance needs a shorter lens
      lens = Math.max(18, Math.round(((dist * SENSOR_H) / frameH) * 2) / 2);
      notes.push(`${cut.id} ${size}: room clamps ${wantDist.toFixed(1)}m -> ${dist.toFixed(1)}m, lens ${wantLens} -> ${lens}`);
    }

    let camPos = add(anchor, mul(backDir, dist));
    camPos[2] = cut.angle === "low" ? clampZ(room, 0.4) : topZ;
    target[2] = clampZ(room, target[2]);

    // the cut's move, as a camera rail (a static cut is one point twice)
    const dirToTarget = norm2(sub(target, camPos));
    const right = mul(perpLeft(dirToTarget), -1);
    let p0 = camPos.slice(), p1 = camPos.slice(), t0 = target.slice(), t1 = target.slice();
    const move = cut.move || "fix";
    if (move === "dolly_in") p1 = add(camPos, mul(dirToTarget, Math.min(0.9, dist * 0.25)));
    else if (move === "crane_down") { p0 = [camPos[0], camPos[1], clampZ(room, camPos[2] + 1.4)]; }
    else if (move === "crane_up") { p1 = [camPos[0], camPos[1], clampZ(room, camPos[2] + 1.4)]; }
    else if (move === "tilt_up") t1 = [target[0], target[1], Math.min(clampZ(room, target[2] + (isRoom ? 0.9 : 1.3)), room.size[2] - 1.8)];
    else if (move === "tilt_down") t1 = [target[0], target[1], Math.max(0.3, target[2] - (isRoom ? 0.7 : 1.0))];
    else if (move === "pan_l") t1 = add(target, mul(right, 1.2));
    else if (move === "pan_r") t1 = add(target, mul(right, -1.2));
    else if (move === "track_l") { p1 = add(camPos, mul(right, 0.8)); t1 = add(target, mul(right, 0.8)); }
    else if (move === "track_r") { p1 = add(camPos, mul(right, -0.8)); t1 = add(target, mul(right, -0.8)); }
    else if (move === "follow") {
      const shift = Math.min(0.9, limit * 0.2);
      p0 = add(camPos, mul(D, -shift)); p1 = add(camPos, mul(D, shift));
      t0 = add(target, mul(D, -shift)); t1 = add(target, mul(D, shift));
    } else if (move === "handheld") p1 = add(camPos, vec(0.07, -0.05, 0.04));

    for (const p of [p0, p1]) {
      const allowed = roomLimit(room, anchor, norm2(sub([p[0], p[1], 0], anchor)));
      const r = len2(sub([p[0], p[1], 0], anchor));
      if (r > allowed + 1e-6) {
        const s = allowed / (r || 1);
        p[0] = anchor[0] + (p[0] - anchor[0]) * s;
        p[1] = anchor[1] + (p[1] - anchor[1]) * s;
      }
      p[2] = clampZ(room, p[2]);
    }

    shots.push({
      id: cut.id,
      seconds: cut.seconds,
      lens,
      camera_move: `${size} ${cut.angle} ${move}`,
      action: cut.action || "",
      must_see: subjects,
      path: [p0, p1],
      target_path: [t0, t1],
    });
  }

  const lastFrame = shots.reduce((a, s) => a + Math.round(s.seconds * 24), 0);
  const characters = (scene.axis || []).filter((id) => stagePoint(scene, id)).map((id) => {
    const ch = konte.characters.find((c) => c.id === id) || { id, label: id, height: 1.6 };
    const p = stagePoint(scene, id);
    const facing = scene.staging[id].facing ?? 0;
    return {
      id,
      label: ch.label,
      role: ROLE[id] || "npc",
      height: ch.height ?? 1.6,
      description: ch.description || "",
      sheet: ch.sheet || null,
      keys: [
        { frame: 1, location: [p[0], p[1]], facing },
        { frame: Math.max(2, lastFrame), location: [p[0], p[1]], facing },
      ],
    };
  });

  return {
    _notes: notes,
    scene: `tabi_e01_${scene.id.toLowerCase()}`,
    fps: 24,
    resolution: [1280, 720],
    room: { name: room.name, label: room.label, shape: room.shape, size: room.size, ceiling: false, props: room.props || [] },
    look: {},
    characters,
    shots,
  };
}

const only = process.argv[2];
const lines = [];
for (const scene of konte.scenes) {
  if (only && scene.id !== only) continue;
  const plan = buildPlan(scene);
  const file = path.join(PROD, `plan_${scene.id}.json`);
  fs.writeFileSync(file, JSON.stringify(plan, null, 2) + "\n", "utf8");
  const total = plan.shots.reduce((a, s) => a + s.seconds, 0);
  lines.push(`${scene.id}: ${plan.shots.length} cuts, ${total.toFixed(1)} s -> ${file}`);
  const clamped = (plan._notes || []).length;
  lines.push(`  room clamp applied to ${clamped}/${plan.shots.length} cuts`);
  lines.push(...(plan._notes || []));
}
console.log(lines.join("\n"));
