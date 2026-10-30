# Asset pipeline: one front T-pose image → Hunyuan 3D → Mixamo → Roblox

Simple on purpose. Every character (and every prop) is made from **one** image:
the front view in a T-pose (a neutral pose for props). That one image goes to
Hunyuan 3D as a single-image upload. No component breakdown, no four views, no
multi-step 3D Studio.

| Step | Who | Result |
| --- | --- | --- |
| 1. Prompts as numbered batch messages: one image per asset, one video per animation | Claude | brief → `/switch antigravity` |
| 2. Images (front, T-pose) and videos (from those images) in Google Flow, several per message | Gemini | `visuals/<asset>/…` in the card → `/switch claude` |
| 3. Check images and videos | Claude | good → `/switch antigravity` "3D"; not good → exact fixes |
| 4. Hunyuan 3D, single image per model, the whole numbered list in one go | Gemini | `3d/<asset>.glb` in the card → `/switch claude` |
| 5. Check the model, Mixamo rig + animation, fix, save, send to Roblox Studio | Claude | `assets/<game>/<asset>/…`, asset IDs, model in the open Studio |

Roles and `/switch`: [agent-roles.md](agent-roles.md). Gemini never stops or
reports to the user; it hands back with `/switch claude` when its step is done
or blocked. Only Claude reports the final result.

**Batch rule:** when several assets need the same step, do the step for all of
them, wait until every one is finished and checked, then move all of them to
the next step. Google Flow: one tab, all items in one message (two tabs triggered
"unusual activity"). Hunyuan 3D: submit every model at once, no limit.

**Numbered batch messages (the user's experiment, 2026-10-30):** never send
one prompt per item. Put several items in **one** message, numbered
`Image 1: <prompt>`, `Image 2: <prompt>`, … (`gambar 1:`, `gambar 2:` works
too). Flow's agent makes one result per numbered item in the same turn: with
the default 2 × Nano Banana it made exactly 2 images for "gambar 1 / gambar 2",
in that order, not 2 per item. When items need references, attach **all** of
them to that one message and name each by its file name inside its numbered
item (`Image 1 — reference girl_pink-front-tpose.png: …`). Rules:

- **No limit on items per message:** every item of the step goes into one
  message (`Image 1`, `Image 2`, … `Image n`), never split into smaller
  groups.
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

Hunyuan 3D gets the same treatment: one numbered list of all models
(`Model 1: <file> → <name>`), uploaded and submitted one after the other
without waiting (step 4).

## Folders

`<card>` is the project's Workspace card, `workspace/<date>_<slug>/`.
`<game>` is the GDD's game name as a slug (for example `bertahan-100-hari`).

| What | Where |
| --- | --- |
| Front T-pose image | `<card>/visuals/<asset>/<asset>-front-tpose.png` |
| Animation reference videos | `<card>/visuals/<asset>/<asset>-<clip>.mp4` |
| Hunyuan 3D download | `<card>/3d/<asset>.glb` (and `.fbx` when offered) |
| Everything finished, per asset | `assets/<game>/<asset>/` in the repository root, see step 5 |

Every image and video also goes into the card's `visuals.html` with its prompt.

---

## 1. Prompts (Claude)

Claude writes one brief for Gemini with everything copy-ready:

1. **Identity block** per asset, written once and reused in every prompt:
   who/what, age or size, body shape, hair, face, outfit or parts with
   colours, accessories, style. Example: `zombie dog, large, thin, grey-green
   rotting skin, exposed ribs on the left side, torn red collar, glowing yellow
   eyes, stylized 3D game creature, Roblox-friendly proportions`.
2. **Image batch message**: every asset in one message, each asset one
   numbered item (batch rule above), no limit on the number. Copy-ready:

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
   … and so on up to Image <n>.
   ```

   Write the view, pose and background text out in full in every item; Flow
   reads each item on its own. Under the message list which item becomes which
   file (`Image 1 → zombie_dog/zombie_dog-front-tpose.png`).

   Neutral pose instead of the T-pose: four-legged animal — standing on all
   four legs, legs straight and visible, head forward, tail straight back;
   vehicle — parked, wheels straight, doors closed; object — upright, nothing in
   front of it. Still front view only.
3. **Clip list** from the GDD, one row per animation: name, length, loop or
   one-shot, the gameplay event frame. Example: `bite · 2 s · one-shot · bite
   closes at 0.9 s`.
4. **Video batch message**: every clip in one message, no limit on the
   number, each clip one numbered item that names its reference file, written
   as in
   [animation-pipeline.md](animation-pipeline.md) step B (front camera that
   follows the character, whole body in frame, only that one action moves).
   Clips of different assets may share a message; each item names its own
   asset's image.
5. The file names from the folder table (item → file for every message), and
   the checks of step 2.

Send it: `node scripts/switch.mjs antigravity "<project> · images and videos" --from <your chat id> --file <brief.md>`.

## 2. Image and videos in Google Flow (Gemini)

Open Google Flow (https://labs.google/fx/tools/flow) in the signed-in browser.
Sign-in, captcha or credit screen → `BLOCKED:` line and hand back.

**Images first, every asset, in the brief's batch message:**

1. Send the image batch message from the brief exactly: all items in one
   message, never split.
2. Count the results against the numbered items, then check each one: front
   view, T-pose (or the neutral pose), the whole body in frame, matches its
   item's identity block, no extra limbs or fingers, plain background. Failed
   or missing items → one new message with only those items, same numbers.
3. Save each result under its item's file name,
   `<card>/visuals/<asset>/<asset>-front-tpose.png`.

**Then the videos, every clip, in the brief's batch message:**

1. Attach **all** the reference images the message names (each asset's saved
   `<asset>-front-tpose.png`, with exactly that file name). Flow must animate
   the generated characters, not new ones.
2. **Before you submit, check the references** and write the result in your
   report, per item: the file named in the item is attached; it is
   `<asset>-front-tpose.png` of the asset that clip belongs to (the bite clip
   of the zombie dog names the zombie dog image); it matches the identity block
   in the brief; it is the approved front T-pose result, not an older attempt.
   Wrong or missing file → fix the attachments first. Never submit with an
   unchecked reference.
3. Send the video batch message from the brief: all clips in one message.
4. Count the videos against the items. Reject and resend (only that item) when
   the character changes design or is a different item's character, leaves the
   frame, the camera zooms, cuts or turns, or another person or object appears.
5. Save as `<card>/visuals/<asset>/<asset>-<clip>.mp4`.

Videos in a numbered batch are not verified yet (images are). Write in the
report how many videos came back for how many items; missing numbers go
again together in one new message.

Add every file with its prompt to `visuals.html`, then write the report and
hand back: `/switch claude "<project> · images and videos"`.

Report:

```markdown
# <project> · images and videos
| message · item | asset | image | clip | video | reference checked | problems |
| --- | --- | --- | --- | --- | --- | --- |
| img 1 · 1 | zombie_dog | visuals/zombie_dog/zombie_dog-front-tpose.png | – | – | – | – |
| vid 1 · 1 | zombie_dog | – | bite | visuals/zombie_dog/zombie_dog-bite.mp4 | yes: zombie_dog-front-tpose.png, matches identity | – |
```

## 3. Check (Claude)

Open the files themselves, not only the report.

- **Image:** front view, T-pose (arms clear of the body, legs apart, fingers
  together) or the neutral pose, whole body, plain background, matches the GDD
  and the identity block, nothing extra.
- **Videos:** the same character as the image (design and colours), front
  camera that follows it, whole body in every frame, only the one action, the
  action readable. Use the `video-watch` skill for frames when needed.

Not good → `/switch antigravity "<project> · fixes"` with the exact change and
the fix items as one numbered batch message. Good → `/switch antigravity
"<project> · 3D"` with the numbered model list for step 4.

## 4. Hunyuan 3D, one image (Gemini)

Open https://3d.hunyuan.tencent.com/creation (the simple creation page, **not**
the Studio). The page as of 2026-10-30; the browser may show it in Chinese or
translated (the user's browser shows Indonesian):

| Chinese | Indonesian (translated) | Meaning | Setting |
| --- | --- | --- | --- |
| 图生3D | Gambar dibuat dalam 3D | Image to 3D | this tab |
| 单图 | Gambar tunggal | Single image | this sub-tab (not 多图 / Beberapa gambar) |
| 上传图片 | Unggah gambar | Upload image | the approved `<asset>-front-tpose.png` (png/jpg/webp, max 10 MB, min 128×128) |
| 选择模型 | Pilih model | Model | the newest (`Generasi 3D - V3.1` on 2026-10-30) |
| 模型面数 | Jumlah pesawat model | Face count (1.5m / 1m / 500k / 50k) | as the brief says; default 500k for characters, 50k for simple props |
| 立即生成 | Hasilkan segera | Generate now | submit |
| 资产 | Aset | Assets | finished models; the newest is top-left |

Claude's 3D brief gives all models as **one numbered list**, like the Flow
batch messages:

```
Model 1: visuals/zombie_dog/zombie_dog-front-tpose.png → 3d/zombie_dog.glb · 500k
Model 2: visuals/girl_pink/girl_pink-front-tpose.png → 3d/girl_pink.glb · 500k
Model 3: visuals/crate/crate-front-tpose.png → 3d/crate.glb · 50k
```

1. Read the daily quota (the number next to the avatar) and write it in the
   report. Fewer left than models in the list → do as many as the quota allows
   in list order, then `BLOCKED: Hunyuan 3D daily quota used up` and hand
   back. At 0: the `BLOCKED:` line at once.
2. Work down the list without waiting between models: Model 1 — upload its
   image (still 单图, one image per model), set its face count, generate;
   Model 2 right away; and so on until **every** model in the list is
   submitted — no parallel limit. Only when the page itself refuses another
   job (a queue-full message), submit the next number as soon as one
   finishes, and write the page's message in the report. When the upload box takes
   several files at once and makes one model per file, use that instead and
   note it in the report.
3. Record list number → submit order: the asset cards show the 3D result, not
   the input image.
4. When a model is finished, check it in the viewer: one complete body, arms
   and legs separate, colours like the image. A failed or broken model: one
   retry; a second failure → note it and continue with the others.
5. Download as GLB (FBX too when offered) to the file its list line names,
   `<card>/3d/<asset>.glb`. Downloading is part of the job.
6. All done → report (list number, asset, file, face count, quota before →
   after, problems) → `/switch claude "<project> · 3D"`.

## 5. Check, Mixamo, fix, save, Roblox (Claude)

### 5.1 Check the model

Import `<card>/3d/<asset>.glb` in Blender (Blender MCP). Render it from the
front next to `<asset>-front-tpose.png` and from the side. Check: shape and
colours match the image, nothing missing or fused (fingers, ears, tail), arms
free of the body, scale sane. Not good → `/switch antigravity` with a
regenerate request (a corrected image first when the image caused it).

Prepare it for rigging and Roblox: apply transforms, set the origin at the
feet, scale to the GDD height (1 stud = 0.28 m), reduce to the triangle budget
(at most 20 000 per MeshPart; aim for ≤ 10 000 for a hero character, ≤ 3 000
for a prop), keep the texture (≤ 1024², 2048² only for a hero).

### 5.2 Mixamo rig and animation

Follow [animation-pipeline.md](animation-pipeline.md) steps C–E:

1. **Rig** with Mixamo: upload the prepared FBX to mixamo.com (the user's
   account, in their Chrome) and auto-rig it, or rig in Blender with Mixamo
   bone names. Keep the T-pose as the rest pose.
2. **Animate** each clip from Gemini's video with Motion2MixamoRig onto that
   rig.
3. **Look at the result** (`compare.mp4`, Blender front and side at game
   speed) and **fix what is not right**: foot sliding and floor contact,
   jitter and one-frame spikes, hands through the body, drift in place, loop
   seams, a weak or late key pose on the event frame. Fix in a copy of the
   action, keep the raw clip.

### 5.3 Save everything

All finished files of the asset go to `assets/<game>/<asset>/`:

```
assets/<game>/<asset>/
  <asset>-front-tpose.png     the approved image
  <asset>-<clip>.mp4          the reference video(s)
  <asset>-hunyuan.glb         the Hunyuan download, unchanged
  <asset>.blend               Blender source: model, rig, raw and fixed clips
  <asset>-<clip>-compare.mp4  Motion2MixamoRig preview per clip
  <asset>.fbx                 the export for Roblox (rig + fixed clips)
  preview.png                 front render of the finished model
assets/<game>/roblox-ids.md   every Roblox asset and animation ID
```

### 5.4 Send it to the open Roblox Studio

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
4. **Animations:** in the same Studio import each fixed clip on the inserted
   rig (Animation Editor), publish, write the animation IDs into
   `roblox-ids.md`, and play them from the character's Animator.
5. **Verify** in that Studio: the model is in `Workspace`
   (`search_game_tree`), it looks right (`screen_capture`), the clips play in
   a playtest (`start_stop_play`). Log it in the execution log.

---

## Short version for Gemini

1. Flow: all images in one numbered batch message (`Image 1: …`, `Image 2: …`,
   … no limit) — one image per asset, **front view, T-pose**; count the
   results, save each under its item's file name.
2. Flow: all videos in one numbered batch message, all reference images attached and
   named by file in each item — check every reference is the right character
   before you submit — save each video.
3. Report → `/switch claude`. Wait for the next brief.
4. Hunyuan 3D creation page, single image: go down the numbered model list
   without waiting (one image per model, every model submitted), download
   each to `<card>/3d/`. Report → `/switch claude`.
5. Blocked → `BLOCKED:` line → `/switch claude`. Never stop, never end the work
   yourself.
