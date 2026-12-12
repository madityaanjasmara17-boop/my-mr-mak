// Build Google Vids prompts for one or all scenes of Episode 1.
//
// The skill's director.mjs assumes one scene per production folder
// (<prod>/plan.json + <prod>/blocking_timeline.json). This production has ten
// scene plans in one folder, so the same format is produced here from:
//   plan_Sxx.json                    cameras, actions, character sheets
//   konte.json                       Japanese dialogue, room, environment lock
//   scratch/blocking/Sxx_timeline.json   segments and every character's screen
//                                        position at the first and last frame
//
// Output: mr_mak/productions/tabi_no_majo_e01/vids_prompts_<scene>.md
import fs from "node:fs";
import path from "node:path";

const PROD = "mr_mak/productions/tabi_no_majo_e01";
const BLOCK = "scratch/blocking";
const konte = JSON.parse(fs.readFileSync(`${PROD}/konte.json`, "utf8"));

const scenes = process.argv.slice(2).length
  ? process.argv.slice(2)
  : konte.scenes.map((s) => s.id);

const r1 = (v) => Math.round(v * 10) / 10;

// The cut's own size word is the framing authority. Deriving a second word from
// the distance ("full shot" for a 3.4 m MS) put two contradictory framings in
// one prompt and Vids split the difference by widening every shot.
const SIZE_WORDS = {
  ELS: "extreme long shot",
  LS: "long shot",
  MLS: "medium long shot",
  MS: "medium shot",
  MCU: "medium close-up",
  CU: "close-up",
  ECU: "extreme close-up",
};

function screenWords(c, size) {
  if (!c.in_frame) return "out of frame";
  const x = c.screen_x < 0.33 ? "left third" : c.screen_x < 0.67 ? "centre" : "right third";
  const y = c.screen_y > 0.66 ? "upper" : c.screen_y < 0.33 ? "lower" : "middle";
  const framing = size
    ? `${size} (${SIZE_WORDS[size] ?? size})`
    : c.distance_m < 1.5 ? "close-up" : c.distance_m < 3 ? "medium shot" : c.distance_m < 6 ? "full shot" : "wide shot";
  return `${x}, ${y} of frame, ${framing}, ${r1(c.distance_m)} m from camera`;
}

function facingWords(c, cam) {
  if (!c.in_frame) return "";
  const f = (c.facing_deg * Math.PI) / 180;
  const fwd = [Math.sin(f), -Math.cos(f)];
  const toCam = [cam.location[0] - c.location[0], cam.location[1] - c.location[1]];
  const len = Math.hypot(...toCam) || 1;
  const dot = (fwd[0] * toCam[0] + fwd[1] * toCam[1]) / len;
  if (dot > 0.7) return "facing the camera";
  if (dot < -0.7) return "back to the camera";
  const d = [cam.target[0] - cam.location[0], cam.target[1] - cam.location[1]];
  const right = [d[1], -d[0]];
  return `in profile, facing screen ${fwd[0] * right[0] + fwd[1] * right[1] > 0 ? "right" : "left"}`;
}

function cameraWords(cam) {
  const [x, y, z] = cam.location;
  const [tx, ty, tz] = cam.target;
  const deg = (Math.atan2(z - tz, Math.hypot(tx - x, ty - y)) * 180) / Math.PI;
  const angle = deg > 15 ? "high angle looking down" : deg < -15 ? "low angle looking up" : "eye level";
  return `camera ${r1(z)} m high, ${angle}, ${r1(Math.hypot(tx - x, ty - y))} m from what it looks at, ${r1(cam.lens)} mm lens`;
}

const who = (state, chars, size) =>
  Object.entries(state.characters)
    .map(([id, c]) => {
      const ch = chars.get(id);
      const block = ch ? ch.block : "YELLOW";
      const label = ch ? ch.label : id;
      if (!c.in_frame) return `${block} = ${label}: out of frame`;
      return `${block} = ${label}: ${screenWords(c, size)}, ${facingWords(c, state.camera)}`;
    })
    .join("; ");

for (const id of scenes) {
  const planPath = `${PROD}/plan_${id}.json`;
  const tlPath = `${BLOCK}/${id}_timeline.json`;
  if (!fs.existsSync(planPath) || !fs.existsSync(tlPath)) {
    console.log(`${id}: skipped (${!fs.existsSync(planPath) ? "no plan" : "no blocking timeline yet"})`);
    continue;
  }

  const plan = JSON.parse(fs.readFileSync(planPath, "utf8"));
  const tl = JSON.parse(fs.readFileSync(tlPath, "utf8"));
  const scene = konte.scenes.find((s) => s.id === id);
  // The blocking timeline writes shot ids lower-case ("c003") while the konte
  // writes them upper-case ("C003"). A case-sensitive lookup silently missed
  // every cut, which dropped every Japanese line out of the prompts.
  const cuts = new Map(scene.cuts.map((c) => [String(c.id).toUpperCase(), c]));
  const shotsById = new Map((plan.shots ?? []).map((s) => [String(s.id).toUpperCase(), s]));

  const chars = new Map();
  for (const m of tl.mapping ?? []) chars.set(m.id, { ...m });
  for (const c of plan.characters ?? []) {
    const cur = chars.get(c.id) ?? {};
    chars.set(c.id, {
      ...cur,
      label: c.label ?? cur.label ?? c.id,
      block: cur.block ?? { main: "BLACK", second: "WHITE", npc: "YELLOW" }[c.role] ?? "YELLOW",
      sheet: c.sheet,
      description: c.description,
    });
  }

  const env = konte.room_env?.[scene.room] ?? null;
  const lock = konte.environment_lock.trim();
  const costume = (konte.costume_lock ?? "").trim();
  // A prop that the action names has to arrive as its own sheet, or Vids
  // invents a shape for it: the hourglass was missing from the pedestal in a
  // take because only the characters were attached.
  const PROP_SHEETS = [
    { re: /hourglass|sand/i, file: "flow04_prop_hourglass.webp", name: "the eight-sided glass hourglass" },
    { re: /\bstaff\b/i, file: "prop_staff.webp", name: "the starwood staff" },
    { re: /notebook|ledger/i, file: "prop_notebook.webp", name: "the notebook" },
    { re: /\blamp\b/i, file: "prop_lamp.webp", name: "the lamp" },
  ];
  const sceneSlug = `tabi_e01_${id.toLowerCase()}`;
  const clipDir = `mr_mak/temp_disposable/${sceneSlug}`;
  const mapping = [...chars.values()]
    .map(
      (c) =>
        `- ${c.block} block = ${c.label} → looks exactly like \`${c.sheet ?? "(sheet missing)"}\`` +
        `${c.description ? `: ${c.description.replace(/\.\s*$/, "")}` : ""}. Never show the block itself.`
    )
    .join("\n");

  const fps = tl.fps;
  const blocks = tl.segments.map((seg) => {
    const k = String(seg.index).padStart(2, "0");
    const prev = String(seg.index - 1).padStart(2, "0");
    const start =
      seg.index === 1 || seg.opens_on_cut
        ? `Start frame: \`${env ?? "(environment master missing)"}\` (environment master${seg.opens_on_cut && seg.index > 1 ? "; this segment opens on a new shot, so no chain frame" : ""})`
        : `Start frame: \`${clipDir}/chain_frame_${sceneSlug}_seg${prev}.png\` (last frame of segment ${prev})`;

    const shotLines = (seg.shots ?? [])
      .map((n) => tl.shots?.find((s) => s.index === n))
      .filter(Boolean)
      .map((s) => {
        const a = r1((s.start - seg.start) / fps);
        const b = r1((s.end + 1 - seg.start) / fps);
        const key = String(s.id ?? "").toUpperCase();
        const cut = cuts.get(key);
        const planShot = shotsById.get(key);
        const action = cut?.action || planShot?.action || s.action || "(action)";
        const lines = (cut?.dialogue ?? [])
          .map((d) => `    ${chars.get(d.who)?.label ?? d.who} (${d.delivery}): 「${d.ja}」`)
          .join("\n");
        const head = cut
          ? [cut.size, cut.angle, cut.view, cut.move].filter((v) => v && v !== "undefined").join(", ")
          : s.camera;
        // An insert (hands, boots, hem) frames a body part, not a person. The
        // root-based frame test says "out of frame", which told Vids no sheet
        // was needed and it invented the hands. Name the part and its owner.
        const insert = (cut?.devices ?? []).some((d) => /insert|feet|hands/i.test(d));
        const part = insert ? (action.match(/^(Her|His)\s+([^;,.]+)/i) || [])[2] : null;
        const owner = [...chars.values()].find((c) => c.block === "BLACK") ?? [...chars.values()][0];
        const framed = insert && part
          ? `Only that body part of ${owner?.label ?? "the main character"} is in frame - no face, no full body`
          : null;
        return (
          `Shot ${String(s.index).padStart(2, "0")} — (${a}–${b} s) ${head}. ` +
          `${action}. ${cameraWords(s.samples.first.camera)}. ` +
          (framed
            ? `${framed}.`
            : `Start: ${who(s.samples.first, chars, cut?.size) || "no characters"}. ` +
              `End: ${who(s.samples.last, chars, cut?.size) || "no characters"}.`) +
          (lines ? `\n${lines}` : "")
        );
      });

    // props named by this segment's cuts, each as its own sheet chip
    const segCuts = (seg.shots ?? [])
      .map((n) => tl.shots?.find((s) => s.index === n))
      .filter(Boolean)
      .map((s) => cuts.get(String(s.id ?? "").toUpperCase()))
      .filter(Boolean);
    const props = PROP_SHEETS.filter((p) => segCuts.some((c) => p.re.test(c.action ?? "")));

    return `## Segment ${k} — ${seg.seconds} s (Blender frames ${seg.start}–${seg.end}, timeline ${r1((seg.start - 1) / fps)}–${r1((seg.end - 1) / fps)} s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole ${seg.seconds} s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- ${start}
${[...chars.values()].map((c) => `- Character sheet: \`${c.sheet ?? "(missing)"}\` (${c.block} = ${c.label})`).join("\n")}
${props.map((p) => `- Prop sheet: \`workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/${p.file}\` (${p.name})`).join("\n")}${props.length ? "\n" : ""}- Blocking video: \`${clipDir}/blocking_chunk_${sceneSlug}_seg${k}.mp4\` (camera and timing reference)

**[Master Environment Lock]**
\`\`\`
${lock}
\`\`\`

**[Character Mapping]**
${mapping}

**[Costume Lock]**
\`\`\`
${costume || "(none)"}
\`\`\`

**[Camera & Action Prompt]**
\`\`\`
${seg.seconds}-second clip, ${shotLines.length} shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
${(konte.costume_prompt ?? "").trim() ? `${konte.costume_prompt.trim()}\n` : ""}${shotLines.join("\n")}
\`\`\`

**[End-Frame Hook]**
\`\`\`
Final frame at ${seg.seconds} s: ${cameraWords(seg.last.camera)}. ${who(seg.last, chars) || "No characters"}. The last second settles and holds this exact composition, so the next segment starts from this frame.
\`\`\``;
  });

  const out = `${PROD}/vids_prompts_${id}.md`;
  const notes = (tl.warnings ?? []).map((w) => `> warning: ${w}`).join("\n");
  const total = tl.segments.reduce((a, s) => a + s.seconds, 0);

  fs.writeFileSync(
    out,
    `# Google Vids prompts — ${id} (${scene.title}, ${scene.room})

${tl.segments.length} segments, ${total.toFixed(1)} s, ${fps} fps. Set Model video **Omni**, Resolusi **1080p**, Rasio aspek **Lanskap**. Vids' Edit tab only edits a 10-second segment of the uploaded clip, so every segment here is 10 s or shorter and the whole clip is marked. Every line of Japanese dialogue is spoken inside the clip: the Vids sound is the final sound (no MiniMax voice, no swap at this stage).

Attach the blocking clip, the environment master and the character sheet in the **Edit** tab, then write the prompt below. Vids inserts the sheet as a chip: call it \`@Gambar1\`. Two takes per segment; keep the better one and check it against the blocking before the next segment.

${notes ? `${notes}\n\n` : ""}${blocks.join("\n\n---\n\n")}
`,
    "utf8"
  );

  const copies = blocks.filter((b) => b.includes(lock)).length;
  console.log(
    `${id}: ${tl.segments.length} segments, ${total.toFixed(1)} s -> ${out}` +
      (copies === blocks.length ? "" : `  LOCK MISSING IN ${blocks.length - copies}`) +
      `${env ? "" : "  (no environment master for room " + scene.room + ")"}`
  );
}
