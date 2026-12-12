// Light presets per time of day. The sun is CAMERA-RELATIVE and frozen per shot (world.ts update()):
// az = degrees from the shot camera's forward axis (0 = sun straight ahead = backlight, +90 = screen right,
// 180 = behind camera), el = elevation. lit/shade/lift are LINEAR RGB multipliers for shade.ts (may exceed 1).
// Field names follow lighting.md 9.1 exactly (the CHAR and POST agents read them); values are tuned on renders.
type C3 = [number, number, number];
export type LightPreset = {
  az: number; el: number;
  lit: C3; shade: C3; lift: C3; lambert: number; sideK: number; term: number;      // world two-tone (shade.ts)
  charTint: C3; charShade: number; charGrad: number; bodyGrad: number; sideTint: C3; // character cards (cast.ts)
  blob: C3; actorShadow: boolean;                                                    // contact blobs / card shadows
  top: string; hor: string; skyCurve: C3; fog: string; fogNear: number; fogFar: number; sunDisc: string; // depth.md 6.5
  sunCol: string; sunI: number; sky: string; ground: string; hemiI: number;         // three lights (unpatched mats only)
  bias: number; normalBias: number;
};
export type LightName = "day" | "golden" | "overcast" | "hall" | "night";
export const LIGHTS: Record<LightName, LightPreset> = {
  day: {
    az: 75, el: 48,
    lit: [1.58, 1.5, 1.33], shade: [0.3, 0.29, 0.36], lift: [0.05, 0.06, 0.11], lambert: 0.35, sideK: 0.84, term: 0.2,
    charTint: [1.0, 0.94, 0.92], charShade: 0.86, charGrad: 0.07, bodyGrad: 0.2, sideTint: [0.92, 0.90, 0.96],
    blob: [0.62, 0.58, 0.58], actorShadow: false,
    top: "#3e7fd2", hor: "#b8d0ec", skyCurve: [0.0, 0.5, 0.6], fog: "#b8d0ec", fogNear: 25, fogFar: 300, sunDisc: "#000000",
    sunCol: "#fff3e0", sunI: 2.8, sky: "#dcecff", ground: "#b49a78", hemiI: 0.55,
    bias: -0.00025, normalBias: 0.015,
  },
  golden: {
    az: 6, el: 7,
    lit: [1.5, 0.68, 0.24], shade: [0.15, 0.15, 0.3], lift: [0.04, 0.06, 0.17], lambert: 0.35, sideK: 0.82, term: 0.07,
    charTint: [1.0, 0.78, 0.56], charShade: 0.88, charGrad: 0.1, bodyGrad: 0.25, sideTint: [0.85, 0.80, 0.95],
    blob: [0.75, 0.74, 0.9], actorShadow: true,
    top: "#6a4f8c", hor: "#ffd08a", skyCurve: [0.05, 0.6, 1.0], fog: "#efb489", fogNear: 50, fogFar: 380, sunDisc: "#ffcf9e",
    sunCol: "#ffab5e", sunI: 5.5, sky: "#d8b0b8", ground: "#8a6a60", hemiI: 0.5,
    bias: -0.0006, normalBias: 0.03,
  },
  overcast: {
    az: 120, el: 55,
    lit: [1.28, 1.33, 1.42], shade: [0.38, 0.42, 0.5], lift: [0.06, 0.07, 0.1], lambert: 0.4, sideK: 0.86, term: 0.3,
    charTint: [0.95, 0.97, 1.02], charShade: 0.9, charGrad: 0.06, bodyGrad: 0.18, sideTint: [0.9, 0.94, 1.0],
    blob: [0.56, 0.58, 0.64], actorShadow: false,
    top: "#7f8ea3", hor: "#c9d2dd", skyCurve: [0.0, 0.5, 0.7], fog: "#c9d2dd", fogNear: 18, fogFar: 240, sunDisc: "#000000",
    sunCol: "#eef2f8", sunI: 1.5, sky: "#dfe6ef", ground: "#8a8577", hemiI: 0.7,
    bias: -0.0004, normalBias: 0.02,
  },
  hall: {
    az: 145, el: 30,
    lit: [1.62, 1.34, 1.04], shade: [0.4, 0.35, 0.36], lift: [0.09, 0.08, 0.1], lambert: 0.3, sideK: 0.82, term: 0.18,
    charTint: [1.03, 0.94, 0.82], charShade: 0.9, charGrad: 0.08, bodyGrad: 0.22, sideTint: [0.9, 0.88, 0.95],
    blob: [0.5, 0.46, 0.5], actorShadow: false,
    top: "#4a3f3a", hor: "#7a6450", skyCurve: [0.0, 0.4, 0.6], fog: "#5c5048", fogNear: 6, fogFar: 46, sunDisc: "#000000",
    sunCol: "#ffdca8", sunI: 2.2, sky: "#e8dcc8", ground: "#5a4a3c", hemiI: 0.6,
    bias: -0.0004, normalBias: 0.02,
  },
  night: {
    az: 100, el: 32,
    lit: [0.72, 0.86, 1.25], shade: [0.1, 0.12, 0.22], lift: [0.03, 0.04, 0.09], lambert: 0.3, sideK: 0.82, term: 0.2,
    charTint: [0.86, 0.9, 1.06], charShade: 0.84, charGrad: 0.05, bodyGrad: 0.16, sideTint: [0.82, 0.86, 1.0],
    blob: [0.4, 0.44, 0.6], actorShadow: false,
    top: "#0d1730", hor: "#243a5e", skyCurve: [0.0, 0.4, 0.6], fog: "#243a5e", fogNear: 12, fogFar: 160, sunDisc: "#000000",
    sunCol: "#aebfe8", sunI: 0.9, sky: "#263a60", ground: "#141420", hemiI: 0.5,
    bias: -0.0004, normalBias: 0.02,
  },
};

/** world-only look per light (sky stops by elevation in degrees, river colours, cloud palette). All colours are
 *  ON-SCREEN targets under the current PBR-Neutral tone map; world.ts pre-inverts the tone map (shade.ts untone). */
export type WorldLook = {
  sky: { c: string[]; e: number[] };                         // 5 stops: c[i] at elevation e[i] (deg), smoothstep between
  water: { near: string; mid: string; far: string; crest: string; trough: string; glint: string; shade: C3 };
  bounce: C3;                                                 // shade.ts uBounce: albedo x bounce on shaded faces turned to the lens
  sat: number;                                                // shade.ts uSat: world albedo saturation (1 = as painted)
  cloud: { lit: string; mid: string; shade: string };
};
export const LOOK: Record<LightName, WorldLook> = {
  day: {
    // depth.md 2.2: horizon #9fb6e6 just above the skyline, upper sky #5e93d9 at ~20 deg (grade: frame top #5997e2)
    sky: { c: ["#b8d0ec", "#9cbfea", "#6a9fe0", "#4f8cdb", "#3373cc"], e: [0, 3, 8, 16, 40] },
    water: { near: "#22a7b6", mid: "#167fb2", far: "#1a5596", crest: "#7ddfe8", trough: "#0e4a80", glint: "#ffffff", shade: [0.5, 0.56, 0.72] },
    cloud: { lit: "#fbf8f1", mid: "#e1e5f3", shade: "#c3cbe9" },
    bounce: [0, 0, 0],
    sat: 1.08,
  },
  golden: {
    // sunset, not dusk: #ffd08a horizon, peach/orange through ~10 deg, warm rose at 20, muted warm mauve only near the top
    // (the golden grade adds ~+11/255 blue to shadows/mids, so these lean warm)
    sky: { c: ["#ffc47c", "#f7ae78", "#e8967c", "#c4848e", "#8a6f8a"], e: [0, 4, 10, 20, 40] },
    water: { near: "#1e3a6e", mid: "#355f96", far: "#d4a48e", crest: "#d9a088", trough: "#16294f", glint: "#ffe2b0", shade: [0.42, 0.46, 0.72] },
    cloud: { lit: "#ffd2a8", mid: "#f2a08f", shade: "#a98fc4" },
    bounce: [0.04, 0.02, 0.0],
    sat: 1.1,
  },
  overcast: {
    sky: { c: ["#c9d2dd", "#c2ccd8", "#b6c2d0", "#a9b6c6", "#98a7ba"], e: [0, 3, 8, 16, 40] },
    water: { near: "#5b6f80", mid: "#4a5d70", far: "#3c4c5c", crest: "#9fb2c2", trough: "#2c3a48", glint: "#e8eef4", shade: [0.5, 0.54, 0.62] },
    cloud: { lit: "#e6ebf2", mid: "#cfd7e2", shade: "#b4bfcd" },
    bounce: [0, 0, 0],
    sat: 0.98,
  },
  hall: {
    sky: { c: ["#7a6450", "#6a5644", "#5a4a3c", "#4a3f3a", "#3a3230"], e: [0, 3, 8, 16, 40] },
    water: { near: "#4a3c30", mid: "#3a3028", far: "#2c2622", crest: "#7a6450", trough: "#241e1c", glint: "#c8a878", shade: [0.4, 0.36, 0.42] },
    cloud: { lit: "#6a5a48", mid: "#57493c", shade: "#453a30" },
    bounce: [0.02, 0.01, 0.0],
    sat: 1.0,
  },
  night: {
    sky: { c: ["#243a5e", "#1e3050", "#16263f", "#101c30", "#0a1322"], e: [0, 3, 8, 16, 40] },
    water: { near: "#16263f", mid: "#1c3048", far: "#16263f", crest: "#5a7aa8", trough: "#0c1624", glint: "#cfe0ff", shade: [0.3, 0.34, 0.5] },
    cloud: { lit: "#3a4a68", mid: "#2c3a54", shade: "#202a3e" },
    bounce: [0, 0, 0],
    sat: 0.95,
  },
};
