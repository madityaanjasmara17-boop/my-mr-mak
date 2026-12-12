import fs from "node:fs";

const base = "workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/";
const map = { hero: "flow02_sheet_a.webp", fio: "flow03_sheet_b.webp" };

const sp = "mr_mak/series/tabi_no_majo/series.json";
const j = JSON.parse(fs.readFileSync(sp, "utf8"));
for (const c of j.characters) if (map[c.id]) c.sheet = base + map[c.id];
fs.writeFileSync(sp, JSON.stringify(j, null, 2) + "\n", "utf8");

const kp = "mr_mak/productions/tabi_no_majo_e01/konte.json";
const k = JSON.parse(fs.readFileSync(kp, "utf8"));
for (const c of k.characters) if (map[c.id]) c.sheet = base + map[c.id];
k.environment_lock =
  "Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : " +
  "flow01_env_aethelgard_library.webp (S01 library), flow02_sheet_a.webp (Elia), " +
  "flow03_sheet_b.webp (Fio), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). " +
  "Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.";
fs.writeFileSync(kp, JSON.stringify(k, null, 2) + "\n", "utf8");

console.log("hero.sheet =", j.characters.find((c) => c.id === "hero").sheet);
console.log("fio.sheet  =", j.characters.find((c) => c.id === "fio").sheet);
console.log("lock bytes =", k.environment_lock.length);
