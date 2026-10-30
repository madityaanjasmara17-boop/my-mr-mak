# Asset pipeline: one front T-pose image → Hunyuan 3D → Mixamo → Roblox

Simple on purpose. Every character (and every prop) is made from **one** image:
the front view in a T-pose (a neutral pose for props). That one image goes to
Hunyuan 3D as a single-image upload. No component breakdown, no four views, no
multi-step 3D Studio.

| Step | Who | Result |
| --- | --- | --- |
| 1. Prompts: character image + one video per animation | Claude | brief → `/switch antigravity` |
| 2. Image (front, T-pose) and videos (from that image) in Google Flow | Gemini | `visuals/<asset>/…` in the card → `/switch claude` |
| 3. Check image and videos | Claude | good → `/switch antigravity` "3D"; not good → exact fixes |
| 4. Hunyuan 3D, single image | Gemini | `3d/<asset>.glb` in the card → `/switch claude` |
| 5. Check the model, Mixamo rig + animation, fix, save, send to Roblox Studio | Claude | `assets/<game>/<asset>/…`, asset IDs, model in the open Studio |

Roles and `/switch`: [agent-roles.md](agent-roles.md). Gemini never stops or
reports to the user; it hands back with `/switch claude` when its step is done
or blocked. Only Claude reports the final result.

**Batch rule:** when several assets need the same step, do the step for all of
them, wait until every one is finished and checked, then move all of them to
the next step. Google Flow: one tab, one job in flight (two tabs triggered
"unusual activity"). Hunyuan 3D: 2 jobs at once verified, try up to 4.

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
2. **Image prompt** (one per asset):

   ```
   Create 1 image of <identity block>. FRONT view only: the <subject> faces the
   camera directly, camera at chest height, orthographic look. Pose: T-pose —
   standing straight, arms straight out to the sides at shoulder height, palms
   down, fingers together, legs straight and slightly apart, feet flat, looking
   straight ahead, mouth closed. Whole body in frame with a margin, nothing
   cropped. Plain light grey background, even studio light, no floor shadow, no
   props, no text, exactly one <subject>.
   ```

   Neutral pose instead of the T-pose: four-legged animal — standing on all
   four legs, legs straight and visible, head forward, tail straight back;
   vehicle — parked, wheels straight, doors closed; object — upright, nothing in
   front of it. Still front view only.
3. **Clip list** from the GDD, one row per animation: name, length, loop or
   one-shot, the gameplay event frame. Example: `bite · 2 s · one-shot · bite
   closes at 0.9 s`.
4. **Video prompt** per clip, written as in
   [animation-pipeline.md](animation-pipeline.md) step B (front camera that
   follows the character, whole body in frame, only that one action moves).
5. The file names from the folder table, and the checks of step 2.

Send it: `node scripts/switch.mjs antigravity "<project> · images and videos" --from <your chat id> --file <brief.md>`.

## 2. Image and videos in Google Flow (Gemini)

Open Google Flow (https://labs.google/fx/tools/flow) in the signed-in browser.
Sign-in, captcha or credit screen → `BLOCKED:` line and hand back.

**Image first, for every asset:**

1. Send the image prompt from the brief exactly. One job in flight.
2. Pick the best result: front view, T-pose (or the neutral pose), the whole
   body in frame, matches the identity block, no extra limbs or fingers, plain
   background. Regenerate when it fails.
3. Save it as `<card>/visuals/<asset>/<asset>-front-tpose.png`.

**Then the videos, for every clip:**

1. Attach the image you just saved for **that** asset as the reference. Flow
   must animate the generated character, not a new one.
2. **Before you submit, check the reference** and write the result in your
   report: the attached file is `<asset>-front-tpose.png` of the asset this
   clip belongs to (the bite clip of the zombie dog gets the zombie dog image);
   the image matches the identity block in the brief; it is the approved front
   T-pose result, not an older attempt. Wrong file → attach the right one
   first. Never submit a video with an unchecked reference.
3. Send the video prompt from the brief. One job in flight.
4. Reject and regenerate when the character changes design, leaves the frame,
   the camera zooms, cuts or turns, or another person or object appears.
5. Save as `<card>/visuals/<asset>/<asset>-<clip>.mp4`.

Add every file with its prompt to `visuals.html`, then write the report and
hand back: `/switch claude "<project> · images and videos"`.

Report:

```markdown
# <project> · images and videos
| asset | image | clip | video | reference checked | problems |
| --- | --- | --- | --- | --- | --- |
| zombie_dog | visuals/zombie_dog/zombie_dog-front-tpose.png | bite | visuals/zombie_dog/zombie_dog-bite.mp4 | yes: zombie_dog-front-tpose.png, matches identity | – |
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
the prompt to use. Good → `/switch antigravity "<project> · 3D"` with the list
of approved images for step 4.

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

1. Read the daily quota (the number next to the avatar) and write it in the
   report. At 0: `BLOCKED: Hunyuan 3D daily quota used up` and hand back.
2. Upload **one** image per asset and generate. Submit the next asset right
   away (batch rule) up to the parallel limit, then wait. Record the submit
   order: the asset cards show the 3D result, not the input image.
3. When a model is finished, check it in the viewer: one complete body, arms
   and legs separate, colours like the image. A failed or broken model: one
   retry; a second failure → note it and continue with the others.
4. Download as GLB (FBX too when offered) to `<card>/3d/<asset>.glb`.
   Downloading is part of the job.
5. All done → report (asset, file, face count, quota before → after, problems)
   → `/switch claude "<project> · 3D"`.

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

1. Flow: for each asset one image, **front view, T-pose**, save it.
2. Flow: for each clip one video **from that image** — check the attached
   reference is the right character before you submit — save it.
3. Report → `/switch claude`. Wait for the next brief.
4. Hunyuan 3D creation page, single image: upload the approved image, generate,
   download to `<card>/3d/`. Report → `/switch claude`.
5. Blocked → `BLOCKED:` line → `/switch claude`. Never stop, never end the work
   yourself.
