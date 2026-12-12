// Timeline: 14 shots, one per phrase of the narrator's voice (work/phrases.json).
// Cuts land 2-4 frames before the first word of the next phrase; no camera move ever pauses.
export const FPS = 30;
export const TOTAL = 1451;

const clamp01 = (x) => Math.max(0, Math.min(1, x));
const smooth = (x) => { const u = clamp01(x); return u * u * (3 - 2 * u); };
const mix = (a, b, u) => a + (b - a) * u;

// Shots: frame ranges are cut points, not phrase bounds. a inclusive, b exclusive.
export const SHOTS = [
  { id: 1,  a: 0,    b: 175,  light: "case", name: "the board" },
  { id: 2,  a: 175,  b: 278,  light: "case", name: "traces" },
  { id: 3,  a: 278,  b: 372,  light: "case", name: "three countries" },
  { id: 4,  a: 372,  b: 436,  light: "case", name: "six murders" },
  { id: 5,  a: 436,  b: 510,  light: "case", name: "the officer" },
  { id: 6,  a: 510,  b: 603,  light: "case", name: "no face" },
  { id: 7,  a: 603,  b: 706,  light: "case", name: "the name" },
  { id: 8,  a: 706,  b: 783,  light: "case", name: "the map" },
  { id: 9,  a: 783,  b: 904,  light: "case", name: "one city, one team" },
  { id: 10, a: 904,  b: 1060, light: "night", name: "the owner" },
  { id: 11, a: 1060, b: 1130, light: "factory", name: "the factory" },
  { id: 12, a: 1130, b: 1242, light: "factory", name: "every swab" },
  { id: 13, a: 1242, b: 1334, light: "case", name: "never there" },
  { id: 14, a: 1334, b: 1451, light: "night", name: "the factory outside" },
];

export const shotAt = (f) => SHOTS.find((s) => f >= s.a && f < s.b) ?? SHOTS[SHOTS.length - 1];

// Per-shot camera keys. Each shot glides the whole time: push, track or crane.
const CAM = {
  1:  { p0: [2.90, 1.55, -1.90], p1: [2.00, 1.62, -3.50], l0: [-0.55, 2.35, -11.74], l1: [-0.45, 2.42, -11.74], fov: 46 },
  2:  { p0: [0.35, 2.80, -7.15], p1: [1.75, 2.72, -6.95], l0: [0.45, 2.65, -11.74], l1: [1.80, 2.60, -11.74], fov: 42 },
  3:  { p0: [-0.95, 2.90, -6.85], p1: [-1.15, 2.82, -7.35], l0: [-1.50, 2.56, -11.74], l1: [-1.55, 2.52, -11.74], fov: 42 },
  4:  { p0: [0.25, 2.65, -6.00], p1: [0.45, 2.55, -6.35], l0: [1.35, 2.55, -11.74], l1: [1.45, 2.50, -11.74], fov: 42 },
  5:  { p0: [-6.45, 1.72, -3.45], p1: [-6.42, 1.64, -3.70], l0: [-6.40, 1.02, -5.60], l1: [-6.38, 1.00, -5.60], fov: 50 },
  6:  { p0: [1.62, 2.50, -9.15], p1: [1.58, 2.42, -9.60], l0: [1.55, 2.42, -11.74], l1: [1.55, 2.40, -11.74], fov: 40 },
  7:  { p0: [2.95, 1.36, -1.32], p1: [2.90, 1.30, -1.48], l0: [2.60, 1.16, -2.58], l1: [2.60, 1.14, -2.58], fov: 40 },
  8:  { p0: [0.00, 2.60, 0.90], p1: [0.00, 2.42, 0.45], l0: [0.00, 0.95, -2.55], l1: [0.00, 0.95, -2.55], fov: 55 },
  9:  { p0: [-0.08, 1.35, -1.55], p1: [-0.13, 1.30, -1.68], l0: [-0.17, 0.98, -2.42], l1: [-0.18, 0.975, -2.43], fov: 44 },
  10: { p0: [14.30, 1.62, -3.35], p1: [14.30, 1.54, -3.85], l0: [14.35, 1.18, -6.40], l1: [14.35, 1.16, -6.40], fov: 46 },
  11: { p0: [29.00, 2.10, 4.40], p1: [29.80, 1.95, 4.00], l0: [32.27, 1.50, 0.90], l1: [32.27, 1.45, 0.85], fov: 44 },
  12: { p0: [37.40, 1.52, 6.20], p1: [37.40, 1.42, 5.90], l0: [37.40, 1.12, 4.60], l1: [37.40, 1.08, 4.60], fov: 38 },
  13: { p0: [1.72, 2.60, -7.90], p1: [1.58, 2.35, -8.66], l0: [1.55, 2.32, -11.74], l1: [1.55, 2.18, -11.74], fov: 38 },
  14: { p0: [64.00, 2.20, -31.00], p1: [64.00, 2.90, -23.00], l0: [64.00, 7.60, -7.00], l1: [64.00, 8.20, -7.00], fov: 46 },
};

export const camAt = (id, f) => {
  const k = CAM[id] ?? CAM[1];
  const s = SHOTS[id - 1];
  const u = smooth((f - s.a) / Math.max(1, s.b - s.a));
  const drift = Math.sin(f / 34) * 0.012;
  return {
    pos: [mix(k.p0[0], k.p1[0], u) + drift, mix(k.p0[1], k.p1[1], u), mix(k.p0[2], k.p1[2], u)],
    look: [mix(k.l0[0], k.l1[0], u), mix(k.l0[1], k.l1[1], u), mix(k.l0[2], k.l1[2], u)],
    fov: k.fov,
    roll: id === 13 ? 1.8 * smooth((f - 1242) / 70) : 0,
  };
};

export const dofAt = (f) => {
  const s = shotAt(f);
  const focus = {
    5: [-6.40, 1.02, -5.60],
    6: [1.55, 2.42, -11.74],
    7: [2.60, 1.16, -2.58],
    9: [-0.17, 0.98, -2.42],
    10: [14.20, 1.15, -6.10],
    11: [32.27, 1.35, 0.90],
    12: [37.40, 1.10, 4.60],
  }[s.id];
  return { cInf: focus ? 10 : 0, focus: focus ? () => focus : null };
};

// White cuts only where time or place jumps hard.
export const flashAt = (f) => {
  for (const cut of [904, 1242, 1334]) {
    if (f >= cut - 1 && f <= cut + 1) return 0.11;
  }
  return 0;
};
