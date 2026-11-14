# Asset pipeline: Flow images → Hyper3D, Blender or Studio → hand-keyed animation → Roblox

Every 3D model starts from reference images made in Google Flow. Then each asset
takes one of three routes, chosen per asset
([hyper3d-blender-studio-router](../.agents/skills/hyper3d-blender-studio-router/SKILL.md)):

## Which route (the user's rule, 2026-11-06, updated 2026-11-12)

| The asset | Route | Examples |
| --- | --- | --- |
| **Detailed**: organic shapes and fine surface detail — a face, hair, clothing folds, fur, scales, muscles, many small sculpted pieces | **AI 3D**: Hyper3D (Rodin), run by Claude, in one of two modes (step 4A): **production** — many Roblox characters/NPCs made fast: hyper3d MCP only, `Gen-2.5-High`, clean light Quad topology, rig and animation in Blender; **detail** — hero characters: four views, Extreme High / High, website or MCP, split and rigged by its agent, but MCP only and rigged in Blender once the user has told Claude to separate the parts | characters, NPCs, monsters, animals, creatures, statues, ornate sculpted props |
| **Prop or nature piece with a little detail** for a Roblox map | **Studio** from Parts, Unions or Terrain whenever that gives the look (no credits, light map); only otherwise **Hyper3D production mode** → Blender check | *gentong* (clay jar), tree, rock, stump, sack |
| **The Roblox world**: the place the player walks in, on or through | **Roblox Studio**, built by Claude in the open place, piece by piece (step 4C) | map, terrain, roads, rivers, house and other buildings, rooms and interiors, walls, floors, stairs, fences, doors and windows that open, obbies |
| **Exact, or hard for AI 3D**: exact straight or round geometry, real measurements, separate moving parts (plain boxes and barrels Parts can make go to Studio) | **Blender**, built by hand one part at a time (step 4B) | bottle, table, chair with curves, weapons, car and other vehicles, curved or carved building pieces Parts cannot shape (dome, carved gate) |

- Decide this **without being told**, for every asset, and write it in the asset
  list of the execution plan: `asset · route (Hyper3D / Blender / Studio) ·
  reason in a few words`.
- Every animation is Blender, keyed by hand
  ([animation-pipeline.md](animation-pipeline.md)); simple world motion that is
  gameplay logic (a door opening, a moving platform) is a Studio script.
- Mixed cases go by what decides the result: a house is Studio even with
  decoration on it, and an ornament Parts cannot shape is its own Blender piece
  placed in Studio; a car is Blender, because AI 3D melts its straight panels,
  wheels, windows and doors together; a character is AI 3D even when it holds a
  simple prop, and the prop, when it must come off the hand, is its own Blender
  asset.
- For a target that is not Roblox (Unity, Unreal, a video scene), maps and
  buildings go to Blender instead (`blender-environment-kits`,
  `blender-detail-parts`).
- An AI 3D model that is still broken after one regenerate (step 5) goes to
  Blender instead, part by part; write the reason in the execution log.
- Hunyuan 3D (step 4A-H, Claude in AdFree Browser) only when the user names it;
  other generators (fal.ai, Higgsfield, Tripo, …) only when the user asks.

| Step | Who | Result |
| --- | --- | --- |
| 1. Asset list with the route of each asset, image prompts as numbered batch messages, clip list | Claude | the prompt list in the card |
| 2. Images in Google Flow, several per message, live in AdFree Browser | Claude | `visuals/<asset>/…` in the card |
| 3. Check the images; AI 3D assets → numbered model list; Blender assets → part list; Studio assets → piece list | Claude | good → steps 4A, 4B and 4C; not good → exact fixes |
| 4A. **AI 3D**: Hyper3D (hyper3d MCP), four views per model, Extreme High, every model of the list started without waiting; then split into parts and rigged down to every bone by its agent, with prompts written for each character | Claude | `3d/<asset>.glb`, `3d/<asset>-parts.glb`, `3d/<asset>-rigged.fbx` in the card |
| 4B. **Blender**: model **one part at a time**, each compared with the reference | Claude, while the Hyper3D jobs run | `<asset>.blend`, one review folder per part |
| 4C. **Roblox Studio**: the map and every building, piece by piece, in the open place | Claude | Models in the place, `save_place` after each stage |
| 5. Check every model beside its reference, fix it in Blender, build the game copy | Claude | game-ready `<asset>.blend` |
| 6. Rig (Hyper3D models: the Hyper3D rig, checked), key every animation by hand, fix, save, send to Roblox Studio | Claude | `assets/<game>/<asset>/…`, asset IDs, model in the open Studio |

Roles: [agent-roles.md](agent-roles.md). Claude does every step itself and
reports the final result. A step goes to another agent only when the user
tells Claude to switch it; that agent then does the step as written here,
reports, and does not switch back by itself.

**Batch rule:** when several assets need the same Flow step, do the step for all
of them, wait until every one is finished and checked, then move on. Google
Flow: one tab (two tabs triggered "unusual activity"), up to 24 items in one
message. Hyper3D: every model of the numbered list started one after the other
without waiting, then waited for together (step 4A). In Blender the opposite holds inside
one asset: parts never go in a batch.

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
| Front T-pose image | `<card>/visuals/<asset>/<asset>-front-tpose.png` |
| Extra views and close-ups | `<card>/visuals/<asset>/<asset>-<view or part>.png` (`-side`, `-back`, `-eyes`, `-hair-back`, `-shoe`) |
| Four views (AI 3D route) | `<card>/visuals/<asset>/<asset>-front-tpose.png`, `-back.png`, `-left.png`, `-right.png` |
| AI 3D download (AI 3D route) | `<card>/3d/<asset>.glb`, the split `<asset>-parts.glb` and the rigged `<asset>-rigged.fbx`, each kept unchanged |
| Check and fix list (AI 3D route) | `<card>/assets/blender/<asset>-check.md` |
| Part list and per-part log (Blender route) | `<card>/assets/blender/<asset>-parts.md` |
| One re-runnable script per part or fix | `<card>/assets/blender/steps/NN_<part or fix>.py` |
| Working Blender file | `<card>/assets/blender/<asset>.blend` |
| Comparison images per part or check | `<card>/review/<asset>/NN_<part or check>/` |
| Everything finished, per asset | `assets/<game>/<asset>/` in the repository root, see step 6.2 |

Every image also goes into the card's `visuals.html` with its prompt.

---

## 1. Prompts (Claude)

Claude first writes the **asset list** in the execution plan, one line per
asset with its route and the reason (`zombie_dog · AI 3D · fur, face, ribs`;
`gentong · Blender · simple round jar`), as in "Which route" above. Then one
prompt list (`<card>/prompts.md`) with everything copy-ready, which Claude then
sends itself in step 2:

1. **Identity block** per asset, written once and reused in every prompt:
   who/what, age or size, body shape, hair, face, outfit or parts with
   colours, accessories, style. Example: `zombie dog, large, thin, grey-green
   rotting skin, exposed ribs on the left side, torn red collar, glowing yellow
   eyes, stylized 3D game creature, Roblox-friendly proportions`.
2. **Image batch message**: each asset one numbered item, up to 24 items in one
   message; more than 24 go on in the next message, numbers running on (batch
   rule above). `<n>` is the number of items in that message. Copy-ready:

   ```
   Generate <n> images, one per item, in this order.
   Image 1: <identity block of asset 1>. FRONT view only: the <subject> faces
   the camera directly, camera at chest height, orthographic look. Pose: T-pose
   — standing straight, arms straight out to the sides at shoulder height, palms
   down, fingers together, legs straight and slightly apart, feet flat, looking
   straight ahead, mouth closed. Whole body in frame with a margin, nothing
   cropped. Plain light grey background, even studio light, no floor shadow, no
   props, no text, exactly one <subject>.
   Image 2: <identity block of asset 2>. FRONT view only: … (the same view,
   pose and background text as Image 1).
   … and so on up to the last item of this message, at most 24 items.
   ```

   Write the view, pose and background text out in full in every item; Flow
   reads each item on its own. Under the message list which item becomes which
   file (`Image 1 → zombie_dog/zombie_dog-front-tpose.png`).

   **AI 3D assets need four views** (Hyper3D takes all four, step 4A): once the
   front is approved, one more batch message with the other three views of
   every AI 3D asset, the approved front attached and named in each item:
   `Image 1 — reference zombie_dog-front-tpose.png: the same <subject>, same
   pose, scale, framing and background, BACK view only …`, then `LEFT side
   view only …`, `RIGHT side view only …` (files `-back.png`, `-left.png`,
   `-right.png`).

   Neutral pose instead of the T-pose: four-legged animal — standing on all
   four legs, legs straight and visible, head forward, tail straight back;
   vehicle — parked, wheels straight, doors closed; object — upright, nothing in
   front of it.
3. **Clip list** from the GDD, one row per animation: name, length, loop or
   one-shot, the gameplay event frame. Example: `bite · 2 s · one-shot · bite
   closes at 0.9 s`. The clip list stays with Claude; no video is generated
   ([animation-pipeline.md](animation-pipeline.md)).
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
   the identity block, no extra limbs or fingers, plain background. Failed or
   missing items → one new message with only those items, same numbers.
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

## 3. Check, then the model list and the part lists (Claude)

Open the files themselves, not only the report.

- **Image:** the requested view, T-pose (arms clear of the body, legs apart,
  fingers together) or the neutral pose, whole body, plain background, matches
  the GDD and the identity block, nothing extra. For an AI 3D asset the front
  image is what the model is made from, so it must show everything: nothing
  hidden behind an arm, hair or a held object.
- **AI 3D assets → one numbered model list** for step 4A, every AI 3D asset in
  it, with its Hyper3D mesh mode and face count (Quad 50k for characters and
  creatures, Quad 20k for a smaller detailed prop, or what the GDD needs; the
  game copy is reduced in step 5):

  ```
  Model 1: visuals/zombie_dog/zombie_dog-{front-tpose,back,left,right}.png → 3d/zombie_dog.glb · Quad 50k
  Model 2: visuals/girl_pink/girl_pink-{front-tpose,back,left,right}.png → 3d/girl_pink.glb · Quad 50k
  ```

  Under each model line write its **part prompt** and **bone prompt** for
  step 4A, worked out from that model's four views (examples in the
  [router](../.agents/skills/hyper3d-blender-studio-router/SKILL.md) §3, never
  copied as a template).
- **Studio assets → piece list:** the map blockout and each building's pieces
  in build order (floor → walls with openings → roof → stairs → doors → windows
  → trim), with real stud sizes from the GDD.

- **Blender assets → part list:** write `<asset>-parts.md` with every part of
  the asset in build order
  ([blender-detail-parts](../.agents/skills/blender-detail-parts/SKILL.md)).
  Next to each part, name the image that shows it clearly. A part no image shows
  clearly gets a Flow item now: `side`, `back` and close-ups of what the front
  view cannot show go in one numbered message (at most 24 items per message).

Not good, or views missing → regenerate them yourself in Flow (step 2) with the
exact change and the items as numbered batch messages, at most 24 items each.
Good → start every model of the list in Hyper3D yourself (step 4A), then work
on the Blender assets (step 4B) and the Studio world (step 4C) while the jobs
run.

## 4A. AI 3D in Hyper3D (Claude)

Details in
[hyper3d-blender-studio-router](../.agents/skills/hyper3d-blender-studio-router/SKILL.md) §3.

**Production mode** (many Roblox characters/NPCs, props Studio cannot make):
hyper3d MCP only, never the website; every model of the list started without
waiting with `tier: "Gen-2.5-High"` (never Low or Medium), `mesh_mode: "Quad"`
at a light face count (clean topology, inside Roblox's 20,000-triangle
MeshPart limit), `texture_delight: true`; no split, no Hyper3D rig or
animation preset — rig (R15) and hand-keyed animation in Blender.

**Detail mode** (hero characters) runs the steps below. Once the user has told
Claude to separate the parts (separate images of hair, head … or a split),
every generation and split runs on the MCP only and step 5 is replaced by a
rig made in Blender:

1. Upload each model's four views with `rodin_create_uploads` (front first,
   then back, left, right).
2. Go down the list without waiting: `rodin_generate` per model with all four
   as `reference_upload_ids`, the mesh mode and face count of its list line
   (`mesh_mode`, `quality_override`), the identity block as `prompt`. Record
   list number → generation id. `tier` is **Extreme High** (the tool's highest
   when it has none, logged) and `quality_override` the maximum for the mesh
   mode, unless the user asks for lower.
   **Texture settings, always:** PBR Temperature 7, 8K, Face Restore on,
   De-Light on, T/A pose button on. The MCP has only De-Light
   (`texture_delight: true`), so while it lacks the others this generate runs
   on https://hyper3d.ai in AdFree Browser with every option set and checked
   before Generate ([router](../.agents/skills/hyper3d-blender-studio-router/SKILL.md) §3).
3. `rodin_wait` for each, then `rodin_get_result` and save the GLB to the file
   its list line names, `<card>/3d/<asset>.glb`.
4. **Parts:** `rodin_generate_bang` on each generation id, `resolution:
   "High"`, `instruction` = that model's part prompt (hair, head, hands, body,
   legs, skirt, shoes … — kept short: only the big pieces this character
   really has, one or two words each, no small details, paired pieces never
   split into left and right, because a long prompt loses parts). Check that
   no part went missing. Save
   `<card>/3d/<asset>-parts.glb`.
5. **Bones:** `rodin_generate_rigging` on each split model, `bone_template:
   "custom"`, `skeleton_description` = that model's bone prompt (whole body,
   jaw and mouth, eyes and eyelids, brows, hair chains, skirt, tail, cape …),
   `geometry_file_format: "fbx"`, no animation presets. Save
   `<card>/3d/<asset>-rigged.fbx`.
   Steps 4 and 5 run down the list without waiting, like step 2; the exact
   parameters are in the
   [router](../.agents/skills/hyper3d-blender-studio-router/SKILL.md) §3.
6. A timed-out call is not retried automatically: ask the user to look in
   Hyper3D Mine. No credits → `BLOCKED: Hyper3D credits used up (<n> of <m>
   done)` and stop.

## 4A-H. AI 3D in Hunyuan 3D (Claude, only when the user names it)

Open https://3d.hunyuan.tencent.com/creation (the simple creation page, **not**
the Studio) in the user's own AdFree Browser with `adfree_open`
([adfree-live.md](adfree-live.md)). Sign-in, captcha or credit screen →
`BLOCKED:` line and stop. The page as of 2026-10-30; the browser may show it
in Chinese or translated (the user's browser shows Indonesian):

| Chinese | Indonesian (translated) | Meaning | Setting |
| --- | --- | --- | --- |
| 图生3D | Gambar dibuat dalam 3D | Image to 3D | this tab |
| 单图 | Gambar tunggal | Single image | this sub-tab (not 多图 / Beberapa gambar) |
| 上传图片 | Unggah gambar | Upload image | the model's front image from the list (png/jpg/webp, max 10 MB, min 128×128) |
| 选择模型 | Pilih model | Model | the newest (`Generasi 3D - V3.1` on 2026-10-30) |
| 模型面数 | Jumlah pesawat model | Face count (1.5m / 1m / 500k / 50k) | as the model list says |
| 立即生成 | Hasilkan segera | Generate now | submit |
| 资产 | Aset | Assets | finished models; the newest is top-left |

1. Read the daily quota (the number next to the avatar) and write it in the
   report. Fewer left than models in the list → do as many as the quota allows
   in list order, then `BLOCKED: Hunyuan 3D daily quota used up` and stop.
   At 0: the `BLOCKED:` line at once.
2. Work down the list without waiting between models: Model 1 — upload its
   image (单图, one image per model), set its face count, generate; Model 2
   right away; and so on until **every** model in the list is submitted, with no
   parallel limit. Only when the page itself refuses another job (a queue-full
   message), submit the next number as soon as one finishes, and write the
   page's message in the report.
3. Record list number → submit order: the asset cards show the 3D result, not
   the input image.
4. When a model is finished, check it in the viewer: one complete body, arms
   and legs separate, colours like the image. A failed or broken model: one
   retry; a second failure → note it and continue with the others.
5. Download as GLB (FBX too when offered) to the file its list line names,
   `<card>/3d/<asset>.glb`. Downloading is part of the job.
6. All done → report (list number, asset, file, face count, quota before →
   after, problems) in the execution log, then step 5.

## 4B. Model in Blender, part by part (Claude)

Only the assets whose route is Blender.

Follow [blender-detail-parts](../.agents/skills/blender-detail-parts/SKILL.md)
with [blender-mcp-character](../.agents/skills/blender-mcp-character/SKILL.md)
for the modeling methods. Claude does this **without being told**, for every
Blender asset, in the open Blender (Blender MCP live tools):

1. **One part at a time, never everything at once.** Base body (no clothes, no
   hair, no eyes) → underwear → each garment → shoes → eyes → hair → each
   accessory (a character that went to Blender after AI 3D failed). Props and
   vehicles get their own list the same way: a car is body → wheels → windows →
   lights → interior → details; a *gentong* is body → rim → handles → pattern;
   a house for a target that is not Roblox is floor → walls → roof → doors →
   windows → trim.
2. **The reference goes behind the model for shape only.** It is hidden wherever
   the model covers it, so it can never show a detail. **Details are compared
   beside the model, at the same angle**: the reference on one side, the model
   on the other, same view, same scale, same crop. The model's front against the
   reference photo's front, every detail one by one with its own zoomed crop and
   its own result, then the same for each other view that shows the part.
3. **Fix the part before starting the next.** Finished part → log it, save the
   `.blend`, go on. No asking the user between parts; only a blocker stops the
   work.
4. **An unclear image is never guessed.** Too blurry, hidden, or missing a view
   → Flow item for that exact view or close-up, with the approved image attached
   as reference, made yourself in Flow (step 2), then continue that part with
   the result.

## 4C. The Roblox world in Studio, piece by piece (Claude)

Only the assets whose route is Studio, in the Roblox Studio place that is open
(`list_roblox_studios`, `get_studio_state`; none open → `BLOCKED: open the
game's place in Roblox Studio`). Follow
[hyper3d-blender-studio-router](../.agents/skills/hyper3d-blender-studio-router/SKILL.md) §3
and `game-level-design`:

1. **Blockout first:** the whole map in plain anchored Parts at real stud scale
   from the GDD, walked with `character_navigation` or a playtest before any
   detail.
2. **One piece at a time** from the piece list (`execute_luau`, `multi_edit`):
   each building is its own named Model, floor → walls with openings → roof →
   stairs → doors → windows → trim; terrain with the Terrain API. Look at each
   piece with `screen_capture` and fix it before the next.
3. Studio's generators (`generate_material`, `generate_texture`,
   `generate_procedural_model`, `generate_scene`, `generate_mesh`) may give a
   starting point or scenery filler; each result is checked and fixed like a
   hand-built piece.
4. A piece Parts cannot shape (a dome, a carved gate) is a Blender asset
   (step 4B), uploaded and placed here.
5. `save_place` after each finished stage; doors, lifts and moving platforms
   are scripts, not animations.

## 5. Check every model, fix, game copy (Claude)

**AI 3D models** (from step 4A): import `<card>/3d/<asset>-rigged.fbx` into
the open Blender, the downloads themselves kept unchanged. Check it like a Blender part
([blender-detail-parts](../.agents/skills/blender-detail-parts/SKILL.md) §1):
the shape with the reference behind the model, **every detail beside the model
at the same angle** (`add_reference_beside` + `detail_compare`), front against
front and side against side, one row per detail in `<asset>-check.md`: face,
eyes, hair, each garment, hands and fingers, shoes, each accessory, colours.

- **Fix in Blender, one problem at a time**, each checked before the next: fused
  or missing fingers, arms or legs stuck to the body, holes and floating bits,
  melted small details, wrong colours in the texture. A small detail AI 3D lost
  (an earring, a buckle, a horn) is rebuilt in Blender as its own part.
- **Regenerate instead** when the problem is too big to fix (a wrong body shape,
  a missing limb, a face that does not match): run that one model in Hyper3D
  again (step 4A), with a corrected Flow image first when the image caused it. Still
  broken after that → build the asset in Blender (step 4B) and log why.

**Blender models** (from step 4B) were checked part by part already; look at the
whole model once more beside the reference.

Then prepare every model for rigging and Roblox: apply transforms, set the
origin at the feet, scale to the GDD height (1 stud = 0.28 m), build the game
copy within the triangle budget (at most 20 000 per MeshPart; aim for ≤ 10 000
for a hero character, ≤ 3 000 for a prop; an AI 3D mesh is cleaned and reduced
with `blender-workflow-recipes` recipe 5, `blender-retopology-uv` and
`blender-game-optimization`) with baked textures
(≤ 1024², 2048² only for a hero). Run `blender-asset-qa` on that copy.

## 6. Rig, animate, save, Roblox (Claude)

### 6.1 Rig and animation

Follow [animation-pipeline.md](animation-pipeline.md):

1. **Rig.** Hyper3D models keep the Hyper3D rig from step 4A: check in
   Blender that every bone of the bone prompt exists, test it with extreme
   poses (mouth open, eyes and lids, hair and skirt chains), fix weights, add a
   missing bone there. Blender models are rigged in Blender with Mixamo bone
   names, the T-pose as the rest pose, and the same test.
2. **Key every clip by hand** from the clip list. No video, no mocap.
3. **Look at the result** from the front and the side at game speed and **fix
   what is not right**: foot sliding and floor contact, hands through the body,
   drift in place, loop seams, a weak or late key pose on the event frame.

### 6.2 Save everything

All finished files of the asset go to `assets/<game>/<asset>/`:

```
assets/<game>/<asset>/
  <asset>-front-tpose.png     the approved image (and the other approved views)
  <asset>-hyper3d.glb         AI 3D route: the Hyper3D download, unchanged (-hunyuan.glb from Hunyuan)
  <asset>-hyper3d-parts.glb   AI 3D route: the split into parts, unchanged
  <asset>-hyper3d-rigged.fbx  AI 3D route: the rig with every bone, unchanged
  <asset>-check.md            AI 3D route: the check and every fix
  <asset>-parts.md            Blender route: the part list with each part's check
  <asset>.blend               Blender source: the model, rig, every clip
  steps/NN_<part or fix>.py   the script of each part or fix
  <asset>.fbx                 the export for Roblox (rig + clips)
  preview.png                 front render of the finished model
assets/<game>/roblox-ids.md   every Roblox asset and animation ID
```

### 6.3 Send it to the open Roblox Studio

1. **Upload with the API** (Open Cloud key, API keys button in Mr. Mak):
   `node scripts/roblox-upload.mjs --file assets/<game>/<asset>/<asset>.fbx --type Model --name "<Asset>"`.
   Write the asset ID into `roblox-ids.md` and the execution log.
2. **Find the open Studio** with the Roblox Studio MCP
   (`list_roblox_studios`, `get_studio_state`). Use the place that is open
   now; when several are open, the one for this game (ask the user when that
   is not clear). None open → `BLOCKED: open the game's place in Roblox Studio`.
3. **Insert into that place's Workspace** (`insert_asset` with the ID, or
   `execute_luau` with `InsertService:LoadAsset`), at the spawn or the position
   from the map blueprint, anchored as the GDD needs. Never into another place.
4. **Animations:** in the same Studio import each clip on the inserted rig
   (Animation Editor), publish, write the animation IDs into `roblox-ids.md`,
   and play them from the character's Animator.
5. **Verify** in that Studio: the model is in `Workspace`
   (`search_game_tree`), it looks right (`screen_capture`), the clips play in
   a playtest (`start_stop_play`). Log it in the execution log.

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
3. AI 3D is made by Claude in Hyper3D. Only when your brief gives a Hunyuan
   model list (the user named Hunyuan): Hunyuan 3D creation page, single image,
   in the user's AdFree Browser: go down the numbered model list without waiting
   (one image per model, every model submitted), download each to
   `<card>/3d/`, then report the same way.
4. Blocked → `BLOCKED:` line, in the chat and the report, then stop. Never
   tell the user the whole project is done.
