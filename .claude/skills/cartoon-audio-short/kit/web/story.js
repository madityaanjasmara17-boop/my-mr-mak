// Example timeline (replace per short). Pure functions of the frame: shots, camera keys, DOF, flashes.
export const FPS = 30;
export const TOTAL = 120;

export const SHOTS = [
  { id: 1, a: 0, b: 120, light: "day" },
];

export const shotAt = (f) => SHOTS.find((s) => f >= s.a && f < s.b) ?? SHOTS[SHOTS.length - 1];

export const camAt = (_id, f) => ({
  pos: [0.35 + 0.18 * Math.sin(f / 40), 1.65, 5.4 - 0.006 * f],
  look: [0.35, 1.12, 0.2],
  fov: 40,
  roll: 0,
});

export const dofAt = (_f) => ({ cInf: 7, focus: null });
export const flashAt = (_f) => 0;
