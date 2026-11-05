# Asset pipeline: Flow images → Blender, part by part → hand-keyed animation → Roblox

Every 3D model is built **by hand in Blender**, one part at a time, from
reference images made in Google Flow. No image-to-3D service (Hunyuan 3D is out
of the route; other generators only when the user asks).

| Step | Who | Result |
| --- | --- | --- |
| 1. Image prompts as numbered batch messages, clip list | Claude | brief → `/switch antigravity` |
| 2. Images in Google Flow, several per message | Gemini | `visuals/<asset>/…` in the card → `/switch claude` |
| 3. Check the images, write each asset's part list | Claude | good → step 4; not good → exact fixes |
| 4. Model in Blender, **one part at a time**, each compared with the reference | Claude | `<asset>.blend`, one review folder per part |
| 5. Rig, key every animation by hand, fix, save, send to Roblox Studio | Claude | `assets/<game>/<asset>/…`, asset IDs, model in the open Studio |

Roles and `/switch`: [agent-roles.md](agent-roles.md). Gemini never stops or
reports to the user; it hands back with `/switch claude` when its step is done
or blocked. Only Claude reports the final result.

**Batch rule:** when several assets need the same Flow step, do the step for all
of them, wait until every one is finished and checked, then move on. Google
Flow: one tab, all items in one message (two tabs triggered "unusual activity").
In Blender the opposite holds inside one asset: parts never go in a batch.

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

## Folders

`<card>` is the project's Workspace card, `workspace/<date>_<slug>/`.
`<game>` is the GDD's game name as a slug (for example `bertahan-100-hari`).

| What | Where |
| --- | --- |
| Front T-pose image | `<card>/visuals/<asset>/<asset>-front-tpose.png` |
| Extra views and close-ups | `<card>/visuals/<asset>/<asset>-<view or part>.png` (`-side`, `-back`, `-eyes`, `-hair-back`, `-shoe`) |
| Part list and per-part log | `<card>/assets/blender/<asset>-parts.md` |
| One re-runnable script per part | `<card>/assets/blender/steps/NN_<part>.py` |
| Working Blender file | `<card>/assets/blender/<asset>.blend` |
| Comparison images per part | `<card>/review/<asset>/NN_<part>/` |
| Everything finished, per asset | `assets/<game>/<asset>/` in the repository root, see step 5 |

Every image also goes into the card's `visuals.html` with its prompt.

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
   front of it.
3. **Clip list** from the GDD, one row per animation: name, length, loop or
   one-shot, the gameplay event frame. Example: `bite · 2 s · one-shot · bite
   closes at 0.9 s`. The clip list stays with Claude; no video is generated
   ([animation-pipeline.md](animation-pipeline.md)).
4. The file names from the folder table (item → file for every message), and
   the checks of step 2.

Send it: `node scripts/switch.mjs antigravity "<project> · images" --from <your chat id> --file <brief.md>`.

## 2. Images in Google Flow (Gemini)

Open Google Flow (https://labs.google/fx/tools/flow) in the user's own Chrome with
`chrome_open` ([chrome-live.md](chrome-live.md)).
Sign-in, captcha or credit screen → `BLOCKED:` line and hand back.

1. Send the image batch message from the brief exactly: all items in one
   message, never split. Attach every reference file the message names, with
   exactly those file names.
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

## 3. Check and plan the parts (Claude)

Open the files themselves, not only the report.

- **Image:** the requested view, T-pose (arms clear of the body, legs apart,
  fingers together) or the neutral pose, whole body, plain background, matches
  the GDD and the identity block, nothing extra.
- **Part list:** write `<asset>-parts.md` with every part of the asset in build
  order ([blender-detail-parts](../.agents/skills/blender-detail-parts/SKILL.md)).
  Next to each part, name the image that shows it clearly. A part no image shows
  clearly gets a Flow item now: `side`, `back` and close-ups of what the front
  view cannot show go in one numbered message.

Not good, or views missing → `/switch antigravity "<project> · images"` with the
exact change and the items as one numbered batch message. Good → step 4.

## 4. Model in Blender, part by part (Claude)

Follow [blender-detail-parts](../.agents/skills/blender-detail-parts/SKILL.md)
with [blender-mcp-character](../.agents/skills/blender-mcp-character/SKILL.md)
for the modeling methods. Claude does this **without being told**, for every
character, in the open Blender (Blender MCP live tools):

1. **One part at a time, never everything at once.** Base body (no clothes, no
   hair, no eyes) → underwear → each garment → shoes → eyes → hair → each
   accessory. Props, creatures and vehicles get their own list the same way.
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

When the model is finished, prepare it for rigging and Roblox: apply transforms,
set the origin at the feet, scale to the GDD height (1 stud = 0.28 m), build the
game copy within the triangle budget (at most 20 000 per MeshPart; aim for
≤ 10 000 for a hero character, ≤ 3 000 for a prop) with baked textures (≤ 1024²,
2048² only for a hero). Run `blender-asset-qa` on that copy.

## 5. Rig, animate, save, Roblox (Claude)

### 5.1 Rig and animation

Follow [animation-pipeline.md](animation-pipeline.md):

1. **Rig** in Blender with Mixamo bone names, the T-pose as the rest pose, and
   test it with extreme poses.
2. **Key every clip by hand** from the clip list. No video, no mocap.
3. **Look at the result** from the front and the side at game speed and **fix
   what is not right**: foot sliding and floor contact, hands through the body,
   drift in place, loop seams, a weak or late key pose on the event frame.

### 5.2 Save everything

All finished files of the asset go to `assets/<game>/<asset>/`:

```
assets/<game>/<asset>/
  <asset>-front-tpose.png     the approved image (and the other approved views)
  <asset>-parts.md            the part list with each part's check
  <asset>.blend               Blender source: every part, rig, every clip
  steps/NN_<part>.py          the script of each part
  <asset>.fbx                 the export for Roblox (rig + clips)
  preview.png                 front render of the finished model
assets/<game>/roblox-ids.md   every Roblox asset and animation ID
```

### 5.3 Send it to the open Roblox Studio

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

1. Flow: all images in one numbered batch message (`Image 1: …`, `Image 2: …`,
   … no limit), exactly as the brief words them; attach and check every
   reference a message names; count the results, save each under its item's
   file name.
2. Report → `/switch claude`. Claude may send more image items later, when a
   part needs a clearer view.
3. Blocked → `BLOCKED:` line → `/switch claude`. Never stop, never end the work
   yourself.
