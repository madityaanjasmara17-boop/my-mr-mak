# Asset pipeline: Flow images → AI 3D or Blender → hand-keyed animation → Roblox

Every 3D model starts from reference images made in Google Flow. Then each asset
takes one of two routes, chosen per asset by how detailed it is:

## Which route (the user's rule, 2026-11-06)

| The asset | Route | Examples |
| --- | --- | --- |
| **Detailed**: organic shapes and fine surface detail — a face, hair, clothing folds, fur, scales, muscles, many small sculpted pieces | **AI 3D**: Hunyuan 3D in the user's AdFree Browser, one front image per model (step 4A) | characters, NPCs, monsters, animals, creatures, statues, ornate sculpted props |
| **Simple, or hard for AI 3D**: plain shapes, exact straight or round geometry, real measurements, an inside or openings, separate moving parts, modular pieces | **Blender**, built by hand one part at a time (step 4B) | bottle, *gentong* (clay jar), barrel, crate, table, chair, car and other vehicles, house and other buildings, doors, fences, walls, map pieces |

- Decide this **without being told**, for every asset, and write it in the asset
  list of the execution plan: `asset · route (AI 3D / Blender) · reason in a few
  words`.
- Mixed cases go by what decides the result: a car or a house is Blender even
  with some decoration on it, because AI 3D melts its straight panels, wheels,
  windows and doors together; a character is AI 3D even when it holds a simple
  prop, and the prop, when it must come off the hand, is its own Blender asset.
- An AI 3D model that is still broken after one regenerate (step 5) goes to
  Blender instead, part by part; write the reason in the execution log.
- Other generators (fal.ai, Higgsfield, Tripo, …) only when the user asks.

| Step | Who | Result |
| --- | --- | --- |
| 1. Asset list with the route of each asset, image prompts as numbered batch messages, clip list | Claude | brief → `/switch antigravity` |
| 2. Images in Google Flow, several per message | Gemini | `visuals/<asset>/…` in the card → `/switch claude` |
| 3. Check the images; AI 3D assets → numbered model list; Blender assets → part list | Claude | good → step 4A and 4B; not good → exact fixes |
| 4A. **AI 3D**: Hunyuan 3D, one front image per model, the whole numbered list in one go | Gemini | `3d/<asset>.glb` in the card → `/switch claude` |
| 4B. **Blender**: model **one part at a time**, each compared with the reference | Claude, while Gemini does 4A | `<asset>.blend`, one review folder per part |
| 5. Check every model beside its reference, fix it in Blender, build the game copy | Claude | game-ready `<asset>.blend` |
| 6. Rig, key every animation by hand, fix, save, send to Roblox Studio | Claude | `assets/<game>/<asset>/…`, asset IDs, model in the open Studio |

Roles and `/switch`: [agent-roles.md](agent-roles.md). Gemini never stops or
reports to the user; it hands back with `/switch claude` when its step is done
or blocked. Only Claude reports the final result.

**Batch rule:** when several assets need the same Flow step, do the step for all
of them, wait until every one is finished and checked, then move on. Google
Flow: one tab (two tabs triggered "unusual activity"), up to 24 items in one
message. Hunyuan 3D: every model of the numbered list submitted one after the
other without waiting, no limit (step 4A). In Blender the opposite holds inside
one asset: parts never go in a batch.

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
| AI 3D download (AI 3D route) | `<card>/3d/<asset>.glb` (and `.fbx` when offered), kept unchanged |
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
brief for Gemini with everything copy-ready:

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

Send it: `node scripts/switch.mjs antigravity "<project> · images" --from <your chat id> --file <brief.md>`.

## 2. Images in Google Flow (Gemini)

Open Google Flow (https://labs.google/fx/tools/flow) in the user's own AdFree Browser with
`adfree_open` ([adfree-live.md](adfree-live.md)).
Sign-in, captcha or credit screen → `BLOCKED:` line and hand back.

1. Send the image batch messages from the brief exactly: at most 24 items in one
   message, and never split further. If the brief puts more than 24 in one
   message, fill each message with 24 and send the rest in the next, numbers
   running on. Attach every reference file the message names, with exactly those
   file names.
2. **When an item names a reference, check it before submitting** and write the
   result in your report: the file is attached, it belongs to that asset, it is
   the approved image, not an older attempt.
3. Count the results against the numbered items, then check each one against
   its item: the view it asks for, the pose, the whole subject in frame, matches
   the identity block, no extra limbs or fingers, plain background. Failed or
   missing items → one new message with only those items, same numbers.
4. Save each result under its item's file name.

Add every file with its prompt to `visuals.html`, then write the report and
hand back: `/switch claude "<project> · images"`.

Report:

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
  it, with its face count (500k for characters and creatures, 50k for a smaller
  detailed prop, or what the GDD needs):

  ```
  Model 1: visuals/zombie_dog/zombie_dog-front-tpose.png → 3d/zombie_dog.glb · 500k
  Model 2: visuals/girl_pink/girl_pink-front-tpose.png → 3d/girl_pink.glb · 500k
  ```

- **Blender assets → part list:** write `<asset>-parts.md` with every part of
  the asset in build order
  ([blender-detail-parts](../.agents/skills/blender-detail-parts/SKILL.md)).
  Next to each part, name the image that shows it clearly. A part no image shows
  clearly gets a Flow item now: `side`, `back` and close-ups of what the front
  view cannot show go in one numbered message (at most 24 items per message).

Not good, or views missing → `/switch antigravity "<project> · images"` with the
exact change and the items as numbered batch messages, at most 24 items each.
Good → `/switch antigravity "<project> · AI 3D"` with the model list (step 4A),
and start the Blender assets yourself at once (step 4B).

## 4A. AI 3D in Hunyuan 3D (Gemini)

Open https://3d.hunyuan.tencent.com/creation (the simple creation page, **not**
the Studio) in the user's own AdFree Browser with `adfree_open`
([adfree-live.md](adfree-live.md)). Sign-in, captcha or credit screen →
`BLOCKED:` line and hand back. The page as of 2026-10-30; the browser may show it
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
   in list order, then `BLOCKED: Hunyuan 3D daily quota used up` and hand back.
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
   after, problems) → `/switch claude "<project> · AI 3D"`.

## 4B. Model in Blender, part by part (Claude)

Only the assets whose route is Blender.

Follow [blender-detail-parts](../.agents/skills/blender-detail-parts/SKILL.md)
with [blender-mcp-character](../.agents/skills/blender-mcp-character/SKILL.md)
for the modeling methods. Claude does this **without being told**, for every
Blender asset, in the open Blender (Blender MCP live tools):

1. **One part at a time, never everything at once.** Base body (no clothes, no
   hair, no eyes) → underwear → each garment → shoes → eyes → hair → each
   accessory (a character that went to Blender after AI 3D failed). Props,
   vehicles and buildings get their own list the same way: a car is body →
   wheels → windows → lights → interior → details; a house is floor → walls →
   roof → doors → windows → trim; a *gentong* is body → rim → handles →
   pattern.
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
   as reference (`/switch antigravity`), then continue that part with the result.

## 5. Check every model, fix, game copy (Claude)

**AI 3D models** (from step 4A): import `<card>/3d/<asset>.glb` into the open
Blender, the download itself kept unchanged. Check it like a Blender part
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
  a missing limb, a face that does not match): `/switch antigravity` with that
  one model, and a corrected Flow image first when the image caused it. Still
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

1. **Rig** in Blender with Mixamo bone names, the T-pose as the rest pose, and
   test it with extreme poses.
2. **Key every clip by hand** from the clip list. No video, no mocap.
3. **Look at the result** from the front and the side at game speed and **fix
   what is not right**: foot sliding and floor contact, hands through the body,
   drift in place, loop seams, a weak or late key pose on the event frame.

### 6.2 Save everything

All finished files of the asset go to `assets/<game>/<asset>/`:

```
assets/<game>/<asset>/
  <asset>-front-tpose.png     the approved image (and the other approved views)
  <asset>-hunyuan.glb         AI 3D route: the Hunyuan download, unchanged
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

## Short version for Gemini

1. Flow: numbered batch messages (`Image 1: …`, `Image 2: …`, … at most 24 items
   per message, the rest in the next message with the numbers running on),
   exactly as the brief words them; attach and check every
   reference a message names; count the results, save each under its item's
   file name.
2. Report → `/switch claude`. Claude may send more image items later, when a
   part needs a clearer view.
3. AI 3D: Hunyuan 3D creation page, single image, in the user's AdFree Browser: go down
   the numbered model list without waiting (one image per model, every model
   submitted), download each to `<card>/3d/`. Report → `/switch claude`.
4. Blocked → `BLOCKED:` line → `/switch claude`. Never stop, never end the work
   yourself.
