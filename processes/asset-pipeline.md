# Asset pipeline: Flow images → Roblox Studio ONLY (Roblox) · Blender (non-Roblox)

Reference images/2D art start in Google Flow. Then the route depends strictly on
the target:

## Which route

| Target / Asset | Route | Examples |
| --- | --- | --- |
| **ANY Roblox game asset** (NPCs, characters, monsters, bosses, pets, animations, props, weapons, vehicles, buildings, terrain, maps) | **Roblox Studio ONLY** ([roblox-npc-only](../.agents/skills/roblox-npc-only/SKILL.md), [roblox-npc-map-design](../.agents/skills/roblox-npc-map-design/SKILL.md)) — **ZERO Blender, ZERO Hyper3D/Rodin, ZERO external AI 3D.** NPCs MUST match their reference image OR use default Roblox R6/R15, built & animated 100% inside the open Roblox Studio (`R6/R15`, Part/Union/Accessory/Decal/Shirt/Pants, `store_image` + `generate_procedural_model`, `generate_avatar`, `auto_setup_avatar`, `generate_mesh`, `generate_texture`, `generate_animation`, `search_asset`/`insert_asset`, `execute_luau`) | R6/R15 NPCs, image-matched NPCs, enemies, tools, cars, houses, maps, terrain |
| **Non-Roblox & `animation` 3D assets** (Unity, Unreal, Godot, web/AR, video scenes) | **Blender**, built by hand one part at a time in the open app ([blender-detail-parts](../.agents/skills/blender-detail-parts/SKILL.md), [blender-mcp-character](../.agents/skills/blender-mcp-character/SKILL.md)), and non-Roblox animations keyed by hand ([animation-pipeline.md](animation-pipeline.md)) | Non-Roblox characters, vehicles, props, film scenes |

- Write the route in the execution plan's asset list:
  `asset · Studio · <reason>` (for every Roblox asset) or
  `asset · Blender · <reason>` (for non-Roblox / `animation` assets).
- Never use Hyper3D/Rodin or web-based 3D generators (`hyper3d.ai`,
  `3d.hunyuan.tencent.com`, `tripo3d.ai`, `meshy.ai`, etc.). Other non-web
  providers (fal.ai, Higgsfield, …) only when the user asks.

| Step | Who | Result |
| --- | --- | --- |
| 1. Asset list with route (`Studio` for all Roblox, `Blender` for non-Roblox), image prompts as numbered batch messages | Claude | the prompt list in the card |
| 2. Reference / 2D art images in Google Flow, several per message, live in AdFree Browser | Claude | `visuals/<asset>/…` in the card |
| 3. Check the images; Roblox assets → Studio NPC/piece list; non-Roblox assets → Blender part list | Claude | good → step 4A (Roblox Studio ONLY) or step 4B (non-Roblox Blender); not good → exact fixes |
| 4A. **Roblox Studio ONLY (ALL Roblox assets & NPCs)**: build NPCs (matching reference image or default R6/R15), animations, props, weapons, vehicles, buildings, and maps directly in the open Studio (`roblox-npc-only`, `roblox-npc-map-design`) | Claude | NPCs & world in the open place, `screen_capture` side-by-side verified, `save_place` |
| 4B. **Blender (non-Roblox & `animation` only)**: model **one part at a time**, each compared with the reference, rig & animate by hand | Claude | `<asset>.blend`, review folders, non-Roblox export |

Roles: [agent-roles.md](agent-roles.md). Claude does every step itself and
reports the final result. A step goes to another agent only when the user
tells Claude to switch it; that agent then does the step as written here,
reports, and does not switch back by itself.

**Batch rule:** when several assets need the same Flow step, do the step for all
of them, wait until every one is finished and checked, then move on. Google
Flow: one tab (two tabs triggered "unusual activity"), up to 24 items in one
message. In Blender (non-Roblox) parts of one asset never go in a batch.

**Never one by one (the user's rule, 2026-11-14):** Claude and OpenCode kept
sending one prompt, waiting for its picture, then sending the next. That takes
far too long. Before typing in Flow, list every image the step needs (all
assets, views, close-ups and fixes), send up to 24 of them in one message, wait
once for that whole message, then send the next 24. An image that needs another
image not made yet (the other views need the approved front) waits only for
that, still in a batch: every asset's front in one message, then every other
view of every asset in the next. Failed items go again together, not one at a
time.

**Numbered batch messages (the user's experiment, 2026-10-30):** never send
one prompt per item. Put several items in **one** message, numbered
`Image 1: <prompt>`, `Image 2: <prompt>`, … (`gambar 1:`, `gambar 2:` works
too). Flow's agent makes one result per numbered item in the same turn: with
the default 2 × Nano Banana it made exactly 2 images for "gambar 1 / gambar 2",
in that order, not 2 per item. When items need references, attach **all** of
them to that one message and name each by its file name inside its numbered
item (`Image 1 — reference girl_pink-front-tpose.png: …`). Rules:

- **At most 24 items per message (the user's rule, 2026-11-05):** Flow's agent
  refuses more than 24 at a time and asks whether to start with fewer. A step
  with up to 24 items goes in one message. A bigger step fills each message with
  24 items, and the last message takes the rest, with the numbers running on:
  34 images are `Image 1` to `Image 24`, then `Image 25` to `Image 34`. Never
  split into smaller groups than that, and never leave an item out. The step is
  finished when the results of every message are in and checked.
- Each message attaches the references its own items name.
- Every reference file has a unique name that says what it is
  (`<asset>-front-tpose.png`), never `image (3).png`; the prompt names it
  exactly.
- One item = one result. Count the results: fewer than items → send the
  missing numbers again in a new message (`Image 2: …` only), never the whole
  batch.
- The results come back in item order; still match each result to its item by
  looking at it before saving.
- "This may violate our policies" for the whole message → find the wording
  that caused it (for example the slang word "loli"), rewrite only that item
  in plain neutral words and send the batch again.

## Folders

`<card>` is the project's Workspace card, `workspace/<date>_<slug>/`.
`<game>` is the GDD's game name as a slug (for example `bertahan-100-hari`).

| What | Where |
| --- | --- |
| Reference / front image | `<card>/visuals/<asset>/<asset>-front.png` (or `-front-tpose.png`) |
| Extra views and close-ups | `<card>/visuals/<asset>/<asset>-<view or part>.png` (`-side`, `-back`, `-eyes`, `-hair-back`, `-shoe`) |
| Roblox Studio screenshots (`screen_capture`) | `<card>/review/<asset>/NN_<check>.png` |
| Part list and per-part log (non-Roblox Blender route) | `<card>/assets/blender/<asset>-parts.md` |
| One re-runnable script per part or fix (non-Roblox Blender) | `<card>/assets/blender/steps/NN_<part or fix>.py` |
| Working Blender file (non-Roblox only) | `<card>/assets/blender/<asset>.blend` |
| Non-Roblox finished files, or Roblox 2D/audio/ID records | `assets/<game>/<asset>/` in the repository root |

Every image also goes into the card's `visuals.html` with its prompt.

---

## 1. Prompts (Claude)

Claude first writes the **asset list** in the execution plan, one line per
asset with its route and the reason (`guard_npc · Studio · R6 NPC with helmet and armor`;
`village_map · Studio · playable kampung map`; or for non-Roblox:
`hero_girl · Blender · non-Roblox character`). Then one
prompt list (`<card>/prompts.md`) with everything copy-ready, which Claude then
sends itself in step 2. Every prompt is a **short caption, not a specification**
([simple-image-prompts](../.agents/skills/simple-image-prompts/SKILL.md)): the
subject and one to three design words, then only the view, pose or background
words the picture cannot do without. Aim for 8–20 words and never pass 25. Flow
rewrites a caption into its own detailed description, and that picture is
prettier than one forced through a long prompt (the owner's comparison,
2026-11-16).

1. **Short tag** per asset, written once and reused: who or what, plus the one
   to three design words that change the silhouette. Example: `zombie dog,
   besar, kurus, kulit hijau abu-abu, tulang rusuk kiri kelihatan`. No body
   shape, wardrobe, lighting or style inventory; the reference image carries
   identity.
2. **Image batch message**: each asset one numbered item, up to 24 items in one
   message; more than 24 go on in the next message, numbers running on (batch
   rule above). `<n>` is the number of items in that message. Copy-ready:

   ```
   Generate <n> images, one per item, in this order.
   Image 1: <short tag of asset 1>. front view, whole body, plain light grey background.
   Image 2: <short tag of asset 2>. front view, whole body, plain light grey background.
   … and so on up to the last item of this message, at most 24 items.
   ```

   Keep the view, pose and background words in every item, worded exactly the
   same each time (Flow reads each item on its own) — as one short line, never
   as a paragraph. Under the message list which item becomes which file
   (`Image 1 → visuals/zombie_dog/zombie_dog-front.png`).

   When extra views are needed (back, side, close-up), attach the approved front
   and name it in each item:
   `Image 1 — reference zombie_dog-front.png: the same, back view, white background.`,
   then `left side view.` and `right side view.` the same way (files `-back.png`,
   `-left.png`, `-right.png`).

   Neutral pose instead of action poses: four-legged animal — standing on all
   four legs, legs straight and visible, head forward, tail straight back;
   vehicle — parked, wheels straight, doors closed; object — upright, nothing in
   front of it.
3. **Clip list** from the GDD, one row per animation: name, length, loop or
   one-shot, the gameplay event frame. Example: `bite · 2 s · one-shot · bite
   closes at 0.9 s`. For Roblox games, all clips are built/generated inside
   Roblox Studio (`roblox-npc-only`); for non-Roblox targets, keyed in Blender
   ([animation-pipeline.md](animation-pipeline.md)). No video is generated.
4. The file names from the folder table (item → file for every message), and
   the checks of step 2.

Only when the user tells Claude to switch this step to another agent does the
list become that agent's brief ([agent-roles.md](agent-roles.md)).

## 2. Images in Google Flow (Claude)

Open Google Flow (https://labs.google/fx/tools/flow) in the user's own AdFree Browser with
`adfree_open` ([adfree-live.md](adfree-live.md)).
Sign-in, captcha or credit screen → `BLOCKED:` line and stop.

1. Send the image batch messages from the prompt list exactly: at most 24 items in one
   message, and never split further. If the list puts more than 24 in one
   message, fill each message with 24 and send the rest in the next, numbers
   running on. Attach every reference file the message names, with exactly those
   file names.
2. **When an item names a reference, check it before submitting** and write the
   result in the image report: the file is attached, it belongs to that asset, it is
   the approved image, not an older attempt.
3. Count the results against the numbered items, then check each one against
   its item: the view it asks for, the pose, the whole subject in frame, matches
   the short tag and the reference, no extra limbs or fingers, plain background.
   Failed or missing items → one new message with only those items, same numbers.
4. Save each result under its item's file name.

Add every file with its prompt to `visuals.html`, then write the image report
in the execution log and go on to step 3.

Image report:

```markdown
# <project> · images
| message · item | asset | image | reference checked | problems |
| --- | --- | --- | --- | --- |
| img 1 · 1 | zombie_dog | visuals/zombie_dog/zombie_dog-front-tpose.png | – | – |
| img 2 · 1 | zombie_dog | visuals/zombie_dog/zombie_dog-side.png | yes: zombie_dog-front-tpose.png, matches identity | – |
```

## 3. Check, then Studio or Blender part lists (Claude)

Open the files themselves, not only the report.

- **Image:** the requested view, whole body/object, plain background, matches the
  GDD and the identity block, nothing extra.
- **Roblox Studio assets & NPCs (`roblox-npc-only`, `roblox-npc-map-design`):**
  write the NPC spec (R6/R15 default or reference-matched parts/colors/accessories)
  and the map/building piece list in build order (`floor → walls with openings →
  roof → stairs → doors → windows → trim`), with real stud sizes from the GDD.
- **Non-Roblox Blender assets → part list:** write `<asset>-parts.md` with
  every part of the asset in build order
  ([blender-detail-parts](../.agents/skills/blender-detail-parts/SKILL.md)).
  Next to each part, name the image that shows it clearly. A part no image shows
  clearly gets a Flow item now: `side`, `back` and close-ups of what the front
  view cannot show go in one numbered message (at most 24 items per message).

Not good, or views missing → regenerate them yourself in Flow (step 2) with the
exact change and the items as numbered batch messages, at most 24 items each.
Good → run step 4A in Roblox Studio (for Roblox) or step 4B in Blender (for
non-Roblox).

## 4A. Build EVERYTHING for Roblox inside Roblox Studio ONLY (Claude)

In the open Roblox Studio (`list_roblox_studios`, `get_studio_state`; none open →
`BLOCKED: open the game's place in Roblox Studio`):
Follow [roblox-npc-only](../.agents/skills/roblox-npc-only/SKILL.md),
[roblox-npc-map-design](../.agents/skills/roblox-npc-map-design/SKILL.md), and
`game-level-design`:

1. **NPCs & characters (`roblox-npc-only`):** NEVER use Blender or external AI
   3D. Build every NPC inside Roblox Studio so it either matches its approved
   reference image OR uses the default Roblox R6/R15 character form (`execute_luau`,
   `Players:CreateHumanoidModelFromDescription`, Parts/Unions/`SpecialMesh`/
   `Accessory`/`Decal`/`Shirt`/`Pants`, `store_image` + `generate_procedural_model`,
   `generate_avatar`, `auto_setup_avatar`, `generate_mesh` + `generate_texture`,
   `search_asset`/`insert_asset`). Check side-by-side against a 5-stud R6/R15
   dummy and the reference image with `screen_capture` (front, side, back,
   close-up), fix mismatches, wire animations (`generate_animation`, Roblox
   defaults, published Studio clips, or procedural `Motor6D.Transform`), and
   store verified templates in `ServerStorage.NPCs`.
2. **World, buildings, props, weapons, vehicles:**
   - **Blockout first:** the whole map in plain anchored Parts at real stud
     scale from the GDD, walked with `character_navigation` or a playtest before
     any detail.
   - **One piece at a time** (`execute_luau`, `multi_edit`): each building is
     its own named Model (`floor → walls with openings → roof → stairs → doors →
     windows → trim`), terrain via Terrain API, props/weapons/vehicles via Parts,
     Unions, or Studio's `generate_procedural_model` / `generate_mesh` /
     `generate_material` / `generate_texture`.
   - Look at each piece with `screen_capture` and fix it before the next.
3. **2D images/decals/audio:** upload 2D decals/textures via `upload_image` or
   `node scripts/roblox-upload.mjs --file ... --type Decal` and record IDs in
   `assets/<game>/roblox-ids.md`.
4. **Playtest & save:** verify with `start_stop_play` and `get_console_output`;
   call `save_place` after each finished stage.

## 4B. Model in Blender, part by part (Non-Roblox & `animation` ONLY)

Never use this route for Roblox games or Roblox NPCs. Only for non-Roblox
targets and `animation` cards whose route is Blender:

Follow [blender-detail-parts](../.agents/skills/blender-detail-parts/SKILL.md)
with [blender-mcp-character](../.agents/skills/blender-mcp-character/SKILL.md)
for the modeling methods, in the open Blender (Blender MCP live tools):

1. **One part at a time, never everything at once.** Base body (no clothes, no
   hair, no eyes) → underwear → each garment → shoes → eyes → hair → each
   accessory; vehicles/props follow their own part list.
2. **The reference goes behind the model for shape only.** **Details are
   compared beside the model, at the same angle.**
3. **Fix the part before starting the next.** Finished part → log it, save the
   `.blend`, go on.
4. **An unclear image is never guessed.** Missing view/close-up → Flow item
   made yourself in Flow (step 2), then continue.
5. **Rig, key animations by hand (`animation-pipeline.md`), and verify with
   `blender-asset-qa`**, then save in `assets/<project>/<asset>/` and export to
   the non-Roblox engine.

---

## Asset tracker and checks

- **Before a session of asset work:** `npm run doctor` checks every MCP server
  (and that Blender and Roblox Studio answer), AdFree Browser, the Roblox,
  ElevenLabs, Colab and Drive keys and accounts, and the local tools. Anything
  marked ✗ is a blocker (`BLOCKED:` line, mandatory workflow section 4).
- **After every finished stage of an asset** (reference, model, check, rig,
  animation, export, Roblox ID), record it beside the execution log entry:
  `npm run assets -- set <card> <asset> <stage>=done` (statuses `todo`,
  `doing`, `done`, `skip`, `blocked` with `--note "<reason>"`; `--route`,
  `--kind`, `--id <roblox id>`). `npm run assets` scans every card (route lines
  in the plan, `visuals/<asset>/`, `3d/`, `review/`, `assets/<game>/`,
  `roblox-ids.md`), adds what it finds to `workspace/<card>/assets.json`
  without lowering anything set by hand, and rebuilds the Asset Tracker card
  (`workspace/2026-11-13_asset-tracker/index.html`).
- **Cleanup:** `npm run tidy` lists Blender `.blend1` backups, empty files,
  fake images (a saved web page as `.png`), duplicate files and screenshots in
  the root; `--apply` sends them to the Recycle Bin (screenshots move to
  `mr_mak/temp_disposable/root-screenshots/`). Run `--apply` only when the
  user asks for it. Files tracked by git and `.env` files are never touched.

---

## Short version for an agent the user switched a step to

1. Flow: numbered batch messages (`Image 1: …`, `Image 2: …`, … at most 24 items
   per message, the rest in the next message with the numbers running on),
   exactly as the brief words them; attach and check every
   reference a message names; count the results, save each under its item's
   file name.
2. Write the report to the file the brief names and tell the user where it is.
   Do not switch back to Claude unless the user tells you to.
3. **Roblox Studio ONLY:** build all Roblox assets, NPCs, and animations inside the open Roblox Studio (never Blender or external AI 3D). No browser-based 3D generator is allowed anywhere.
4. Blocked → `BLOCKED:` line, in the chat and the report, then stop. Never
   tell the user the whole project is done.
