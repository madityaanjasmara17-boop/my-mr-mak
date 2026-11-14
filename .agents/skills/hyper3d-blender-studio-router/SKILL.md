---
name: hyper3d-blender-studio-router
description: Mandatory before any 3D or game-world work, even when the user does not name a tool. Decides per asset or task which tool makes it - Hyper3D (Rodin, AI 3D in two modes - production: many Roblox characters/NPCs and props Studio cannot make, MCP only, High tier, clean light topology, rigged in Blender; detail: hero characters at Extreme High/High, web or MCP, MCP and a Blender rig once parts are separated), Blender (every animation, rig and skinning, simple or precise props, vehicles, curved mesh pieces, and checking and fixing every AI 3D model) or Roblox Studio (maps, terrain, buildings, rooms, roads, obstacle courses, lighting, gameplay objects, scripts, UI) - writes the route table in the plan, then runs each route and hands results between the tools. Also use for "produksi banyak", "NPC banyak", "gentong", "pohon", "pakai apa", "lewat studio atau blender", "hyper3d atau blender", "buat map", "buat bangunan", "buat rumah", "buat animasi", "buat karakter 3d", "pilih tool 3d".
---

# Hyper3D, Blender or Roblox Studio: which tool makes what

Pick the tool **without being told**, for every asset and every task, before
anything is made. Write the choice in the asset list of the execution plan as
one line per item:

`<asset or task> · <Hyper3D / Blender / Studio> · <reason in a few words>`

Example: `rumah warga · Studio · building the player walks into` ·
`pocong · Hyper3D → Blender · organic, cloth folds; parts and rig in Hyper3D, animate in Blender` ·
`gentong · Hyper3D production → Blender · a little detail, hard with Parts` ·
`peti kayu · Studio · plain box, Parts are enough` ·
`jalan kaget · Blender · animation`.

Every Hyper3D line also names its mode, **production** or **detail** (§3,
"Two Hyper3D modes").

## 1. The short rule

| Tool | It makes | Never use it for |
| --- | --- | --- |
| **Roblox Studio** | **The world:** maps, terrain, roads, rivers, buildings, houses, shops, rooms and interiors, walls, floors, stairs, fences, doors and windows that open, obstacle courses, spawns, lighting and atmosphere, gameplay objects with collisions, VFX, sounds placed in the world, scripts, UI, admin panel, release; **every prop Parts, Unions and Terrain can make at the look needed** (crate, table, simple barrel, fence, low-poly tree) — cheapest, no credits, lightest map | Characters, creatures, animation |
| **Blender** | **Motion and precise meshes:** every animation (keyed by hand), rigs and skinning of every Hyper3D production model and of every split character, face shape keys; exact props (bottle, cup, lantern, weapon, furniture with curves); vehicles; curved or carved mesh pieces of a building (dome, carved gate, curved roof tiles); checking and fixing every Hyper3D model; export to Roblox | Whole maps or whole buildings for a Roblox game |
| **Hyper3D (Rodin)** | **Production mode** (many, fast, light, MCP only): Roblox characters and NPCs in quantity, and props or nature pieces that need a little detail or are hard in Studio (*gentong*, tree, rock, stump, sack). **Detail mode**: hero characters that need detail (the female characters we often make), creatures, statues, ornate props (§3) | Anything with straight panels, exact measurements, openings, separate moving parts, modular pieces; animation; rigging of a production model or a split character |

## 2. Deciding one item, in this order

Stop at the first question that says yes.

1. **Does it move over time** (walk, attack, idle, door swing with a character,
   facial expression, cutscene motion)? → **Blender**, keyed by hand
   ([processes/animation-pipeline.md](../../../processes/animation-pipeline.md)),
   on the Hyper3D rig for a Hyper3D model (checked in Blender) or a rig made in
   Blender for a Blender model. Simple world motion that is gameplay logic (a door
   opening, a platform moving, a light flicker) is **Studio** script or
   TweenService, not an animation.
2. **Is it part of the place the player walks in, on or through, and the game
   is Roblox?** (map, terrain, building, room, road, bridge, obby, wall, fence)
   → **Studio**. A Roblox world built from Parts, Terrain and Unions keeps real
   stud scale, per-part collisions, is cheap to render, lights correctly and stays
   editable for the next change, with no upload or moderation wait. For a target
   that is not Roblox (Unity, Unreal, a video scene) buildings and maps go to
   **Blender** instead (`blender-environment-kits`, `blender-detail-parts`).
3. **Is it a prop or nature piece for a Roblox map** (gentong, tree, rock,
   bush, stump, sack, barrel)? → **Studio** first, from Parts, Unions or
   Terrain, whenever that reaches the look the game needs: it costs no credits
   and keeps the map light. Only when it needs a little detail Studio cannot
   give or is hard to shape there → **Hyper3D production mode** (§3), then
   Blender to check it.
4. **Is its look decided by organic, sculpted detail** — a face, hair, cloth
   folds, fur, scales, muscles, many small carved pieces? → **Hyper3D**
   (production mode for many Roblox characters or NPCs made fast, detail mode
   for a hero character that needs detail), then **Blender** to check, fix and
   (for characters) rig and animate.
5. **Otherwise** (exact straight or round geometry, real measurements,
   openings, separate moving parts) → **Blender**, one part at a time
   (`blender-detail-parts`).

Mixed cases go by what decides the result:

- A house with carved ornaments: the house is **Studio**; the carved gate or a
  dome Parts cannot shape is a **Blender** mesh piece, placed in Studio.
- A character holding a simple prop: the character is **Hyper3D**; the prop,
  when it must leave the hand, is its own **Blender** asset.
- A car: **Blender** (wheels, doors and windows must stay separate), assembled
  with constraints in **Studio**.
- A statue standing in the map: **Hyper3D** → Blender → placed in **Studio**.
- A Hyper3D model still broken after one regenerate goes to **Blender**, part
  by part; write the reason in the execution log.

## 3. How each route runs

### Roblox Studio (the Studio the user has open, through the Roblox Studio MCP)

1. `list_roblox_studios` / `get_studio_state` first; no Studio connected →
   `BLOCKED: Roblox Studio is not connected` and stop.
2. Lay out the map from the GDD (`game-level-design`): blockout with plain
   Parts at real stud scale (character 5 studs tall, doors at least 4 × 7
   studs, walkways at least 4 studs wide), walk it with `character_navigation`
   or play-test, then dress it.
3. Build buildings **one piece at a time** with `execute_luau` / `multi_edit`:
   floor, walls with openings, roof, stairs, doors, windows, then details. Each
   building is its own Model, anchored, named, with collisions checked.
   Terrain with the Terrain API (fill, paint materials, water).
4. Studio's own generators help with the world: `generate_material` and
   `generate_texture` for surfaces, `generate_procedural_model` for a parametric
   starting point of a building piece or prop, `generate_scene` for filling a
   bounded area with scenery, `generate_mesh` for filler objects. Check each
   result with `screen_capture` and fix it before moving on.
5. Lighting, atmosphere, sounds, scripts and UI follow `roblox-gdd-ship`;
   `save_place` after each finished stage.

### Blender (the Blender the user has open, through the Blender MCP)

- Start from `blender-core`; build part by part with `blender-detail-parts`
  and `blender-mcp-character`; check every mesh with `blender-asset-qa`.
- Animation: rig (`blender-character-rigging`, R15 or Mixamo names as the
  pipeline says), key each clip by hand (`blender-animation`), check, export.
- Export with `blender-export-pipelines` (Roblox preset), upload with
  `scripts/roblox-upload.mjs`, insert into the open Studio.
- Blender not connected → `BLOCKED: Blender is not connected` and stop.

### Two Hyper3D modes: production or detail (the user's rule, 2026-11-14)

Pick the mode per asset, without being told, and write it in the route line.
It decides the tier, the topology, web or MCP, and who rigs.

| | **Production mode** — many assets, fast | **Detail mode** — a hero model that needs detail |
| --- | --- | --- |
| For | Roblox characters and NPCs made in quantity; props and nature pieces that need a little detail or are hard in Studio (*gentong*, tree, rock, stump, sack) — **only after checking that Studio cannot make it** (§2 question 3) | Hero characters that need detail, such as the female characters we often make; creatures, statues, ornate props |
| Where | **hyper3d MCP only**, never the website: `rodin_create_uploads` → `rodin_generate` → `rodin_wait` → `rodin_get_result` | Website (https://hyper3d.ai in AdFree Browser) **or** MCP — **but MCP only once the user has told me to separate everything** (see below) |
| Tier (Thinking Effort) | **`Gen-2.5-High`**. Never `Extreme-Low`, `Low` or `Medium` | **Extreme High** (or **High**: Extreme High for the base character, High for each worn item) |
| Topology | **Clean topology, light, not detailed**: on the MCP `mesh_mode: "Quad"` with a light face count, never the maximum — the lightest that keeps the silhouette, and inside Roblox's 20,000-triangle MeshPart limit (a quad is two triangles); where the tool offers a topology choice named *clean* (against *detailed* or high-poly), take clean | Maximum faces for the mesh mode (Quad 50,000, Raw 1,000,000) |
| Texture | What the MCP has: `texture_delight: true`; the website-only options are skipped | Website: PBR Temperature 7, 8K, Face Restore, De-Light, T/A pose (table below). MCP: `texture_delight: true` only |
| Split into parts | No | Agent split (step 3 below); once the user has told me to separate everything, on the MCP only |
| Rig and animation | **Blender**, never Hyper3D: no `rodin_generate_rigging`, no animation preset. Rig in Blender (`blender-character-rigging`, R15 for Roblox), key every clip by hand (`blender-animation`, [processes/animation-pipeline.md](../../../processes/animation-pipeline.md)). A prop gets no rig unless it moves | Not split: Hyper3D's agent rig (step 4 below), checked in Blender. **Split: Blender** |

**Production mode, step by step.** Views as in step 1 below (four views for a
character; the same for a prop, made in Flow). Go down the numbered model list
and start every `rodin_generate` one after the other without waiting, each with
`tier: "Gen-2.5-High"`, `mesh_mode: "Quad"`, the light face count,
`texture_delight: true`, `geometry_file_format: "glb"`. Save
`<card>/3d/<asset>.glb` with its generation id. Then in Blender: check beside
the views (`blender-detail-parts` §1, `blender-asset-qa`), fix, rig the
characters to R15 and key their clips by hand, export with the Roblox preset
(`blender-export-pipelines`), upload and place in Studio. hyper3d MCP not
connected → `BLOCKED: hyper3d MCP not connected` and stop (never fall back to
the website in this mode).

**"Separate everything" means MCP and a Blender rig.** When the user has told
me to separate the model — separate images of hair, head, body and so on (the
per-part generation below), or a part split (`rodin_generate_bang`) — every
generation and split runs through the **hyper3d MCP, never the website**, and
the rig is made in **Blender**, not by Hyper3D's agent: the base body rigged
(`blender-character-rigging`), each separated part fitted on it and skinned to
the same armature (`blender-clothing` weight transfer for garments, hair and
skirt chains added as bones), then animated by hand. The website-only texture
options are skipped here; the tier stays Extreme High / High.

### Hyper3D character: one generation per part (photo → 3 views → parts → Blender)

The user's rule (2026-11-14, replaces the Charakuru workflow): when the user
sends a photo of a character, the character and every piece it wears are made
as **separate Hyper3D generations** and put together in Blender.

1. **Read the photo and list the parts.** The base is always *the character
   wearing only the shirt and the trousers* (or whatever the innermost top and
   bottom are). Every other worn piece the photo shows is its own part: jacket,
   shoes, gloves, hat, bag, belt, scarf, necklace, glasses, weapon on the back
   and so on — only the pieces this character really has. Write the part list
   in the plan.
2. **Three views per part in Google Flow** (`adfree-live`, numbered batch
   messages, the user's photo attached): **front, side, back** of the same
   item, same scale and framing, plain light grey background, one subject per
   image.
   - Base: the whole character in T-pose wearing **only the shirt and the
     trousers** — no jacket, shoes, gloves or accessories (bare feet and hands),
     face, hair and body exactly as in the photo.
   - Each other part: **that item alone**, as if laid on an invisible mannequin
     (jacket open shape on a T-pose torso, shoes as a pair side by side, gloves
     as a pair with spread fingers), no body, no other item.
   - Sides the photo does not show are designed to match and noted in the log.
   Save as `visuals/<part>/{front,side,back}.png`.
3. **Generate every part in Hyper3D right away, through the hyper3d MCP —
   never the website** (this is "separate everything", see the two modes
   above), one generation per part, all started one after the other without
   waiting: `rodin_generate` with its three views. Tier: **Extreme High only for
   the base character**; jacket, shoes, gloves and every other item at **High**
   (the user's rule, 2026-11-14). Maximum faces, `texture_delight: true`. Save
   each download as `3d/<part>.glb` and keep its asset id.
4. **Put them together in Blender** (Blender MCP): import the base, then each
   part; scale and place each part on the base by matching it to the front and
   side views (jacket on the shoulders and chest, shoes on the feet, gloves on
   the hands), push out anything that pokes through the base, keep every part
   as its own object, name them, and render front, side and back beside the
   photo. Fix what is off before calling it done (`blender-detail-parts`,
   `hyper3d-character-fix`, `blender-asset-qa`), save `3d/<asset>.blend`.
5. **Rig in Blender, not in Hyper3D**: rig the base body
   (`blender-character-rigging`), skin every part to the same armature
   (`blender-clothing` weight transfer; bone chains for hair, skirt, coat
   tails), check with stress poses, then key every clip by hand.

### Hyper3D detail mode (Rodin, website or hyper3d MCP)

The user's rule (2026-11-13): **four views → Extreme High → split into parts
with the agent → rig down to every bone with the agent**, then Blender. Each
step below, in this order, for every **detail-mode** model (production mode
runs only step 1 and its own short steps above). Once the user has told me to
separate the model, steps 2–3 run on the MCP only and step 4 is replaced by
the Blender rig ("Separate everything" above).

1. **Four views of the same model, one image per view** — front, back, left
   side, right side — the same T-pose (or neutral pose), the same scale and
   framing, plain light grey background. Made by Claude in Google Flow
   (`processes/asset-pipeline.md` steps 1–3): the front first, then the three
   other views with the approved front attached as reference. Several models:
   every model's front in one numbered message, then every other view of every
   model in the next (up to 24 items each), never one image and wait
   (`adfree-live` step 7). Images the user
   supplied count when they show those four views. A view sheet or collage is
   cropped into four separate files first (one subject per image).
2. **Generate at the highest quality, without being told.**
   `rodin_create_uploads` with the four images (front first), then
   `rodin_generate` with all four as `reference_upload_ids`, `mesh_mode:
   "Quad"` for a game mesh, the asset's identity block as `prompt`, and the
   texture settings below.
   - `tier`: **Extreme High** (`Gen-2.5-Extreme-High` or however the tool names
     it). If the tool's tier list has no Extreme High, take its highest tier
     (today the list is `Gen-2.5-Extreme-Low` < `Gen-2.5-Medium` <
     `Gen-2.5-High`, so `Gen-2.5-High`; `Extreme-Low` is the cheapest, never
     the best) and write in the execution log that Extreme High was not
     offered.
   - `quality_override`: the maximum for the mesh mode, 50,000 for `Quad`,
     1,000,000 for `Raw`.
   - Never a lower tier or face count to save credits. Lower only when the user
     says so ("pakai medium", "turunin", "yang murah"), for that request only.
     The game budget is reached later in Blender.
   - **Texture (colouring) settings, always** (the user's screenshot of
     Hyper3D's *Options* panel, 2026-11-13):

     | Option | Setting |
     | --- | --- |
     | PBR Temperature | **7** |
     | Texture resolution | **8K** |
     | Face Restore | **on** |
     | De-Light | **on** (`texture_delight: true` for every model, not only shiny ones) |
     | T/A pose button | **on**, our four views are T-pose |

     The hyper3d MCP's `rodin_generate` has only `texture_delight`; PBR
     Temperature, 8K, Face Restore and the T/A pose button exist only on the
     website. So while the MCP lacks them, step 2 runs on **https://hyper3d.ai**
     in the user's own AdFree Browser (`adfree-live`): Image-to-3D, the four
     views uploaded (front first), Extreme High if the page offers it, Quad at
     the maximum faces, every option of the table set and checked on a
     snapshot before Generate. Sign-in, captcha or no credits → `BLOCKED:` and
     stop. When the MCP gains these options, set them there instead and drop
     the website step.
   - Save the download unchanged as `<card>/3d/<asset>.glb` and keep its
     generation id (MCP: `rodin_wait`, `rodin_get_result`; website: the task id
     in its page address or in Mine).
3. **Split into parts with the agent** (`rodin_generate_bang`, the Hyper3D
   split agent) on that generation id, with `resolution: "High"` and a part
   prompt in `instruction` (a website generation whose id the tool refuses is
   split on the website with the same prompt, the result saved the same way). The prompt is **written for this character** and
   **kept short** (the user's rule, 2026-11-13: a long prompt is prone to the
   bug where a part goes missing):
   - only the big pieces the character really has, one or two plain words
     each, comma-separated, nothing else — no descriptions, colours or
     sentences;
   - small details (ribbon, buttons, earrings, buckles, a collar) are not
     named; they stay with the piece they sit on and are separated in Blender
     if needed;
   - paired pieces stay one part, never left and right: `hands`, `legs`,
     `shoes`, never `left hand, right hand`.
   `strength` = the number of parts named. Save it as
   `<card>/3d/<asset>-parts.glb`, then check that every named part is there and
   nothing of the model is missing; a missing part → run the split again with
   an even shorter prompt.
   The user's own example (2026-11-13) was *"pisahkan bagian rambut, kepala,
   tangan, badan, kaki, rok dan sepatu, dll"*. It is an **example, never a
   template** — copy its idea, not its words. For instance:
   - a schoolgirl with twin tails and a pleated skirt → `hair, head, hands,
     body, legs, skirt, shoes`
   - a *pocong* → `head, shroud`
   - a zombie dog → `head, body, legs, tail`
   - a knight with a cape → `helmet, body, legs, cape, sword`
4. **Rig down to every bone with the agent** (`rodin_generate_rigging`,
   `bone_template: "custom"`) on the split model: `asset_id` = the split's
   generation id; if the tool refuses it, upload `<asset>-parts.glb` with
   `rodin_create_uploads` `kind: "model"` and pass `model_upload_id`.
   `geometry_file_format: "fbx"`, no `animation_preset` (clips are keyed by
   hand in Blender). `skeleton_description` is the bone prompt, **written for
   this character** from its four views and part list: the whole body, the
   face (jaw for the mouth, lips, eyes, eyelids, brows), the hair, and every
   part that should move on its own (skirt, cape, tail, ears, scarf, sleeves,
   accessories). It is an **example, never a template**. For instance, for the
   schoolgirl above:

   > Humanoid girl. Root, hips, spine 3 bones, chest, neck, head. Face: jaw
   > bone that opens the mouth, upper lip, lower lip, left and right mouth
   > corner, tongue; left and right eye bone that turns each eyeball, upper and
   > lower eyelid per eye, left and right eyebrow, cheeks. Hair: bangs 3 chains
   > of 3 bones, each twin tail a chain of 5 bones from the hair tie to the
   > tip, back hair 3 chains of 4 bones. Arms: clavicle, upper arm, forearm,
   > hand, five fingers with 3 bones each, on both sides. Legs: thigh, shin,
   > foot, toes on both sides. Skirt: 8 chains of 3 bones around the waist.
   > Ribbon on the chest: 2 bones.

   A zombie dog instead gets a quadruped spine, jaw and tongue, ear chains, a
   tail chain and eyelids; a *pocong* gets a body chain inside the shroud, head
   and jaw, the two knot tails as chains and no fingers or legs. Bones the
   character does not have are left out, bones it has are never left out.
   Save as `<card>/3d/<asset>-rigged.fbx`.
5. A timed-out call is **not** retried automatically: ask the user to look in
   Hyper3D Mine. No credits → `BLOCKED: Hyper3D credits used up` and stop.
6. Then always **Blender**: compare beside the four views at the same angle
   (`blender-detail-parts` §1), fix; check the rig and weights
   (`blender-character-rigging` validation and stress poses: every bone in the
   bone prompt exists, mouth opens, eyes and lids turn, hair and skirt chains
   bend, no part drags another), fix weights or add a missing bone there; then
   reduce to the Roblox mesh budget keeping the rig (`blender-game-optimization`),
   UVs and materials, and key every animation by hand on that rig
   ([processes/animation-pipeline.md](../../../processes/animation-pipeline.md)).
   Rodin's animation presets are not used unless the user asks.
7. `rodin_generate_agentic` makes new models for geometric subjects; those go to
   Blender or Studio by §2, so do not generate them through Hyper3D.

Hunyuan 3D in the AdFree Browser (`processes/asset-pipeline.md` step 4A-H,
made by Claude) is used only when the user names it.

## 4. Where everything ends

For a Roblox game every route ends in the open Roblox Studio place: Hyper3D and
Blender assets are uploaded and inserted, animations are uploaded and wired to
the character, and the world was built there to begin with. Then
`gameplay-visual-review` checks the result in play mode before anything is
called done, and only Claude reports the final result.

## 5. Quick examples

| Request | Route |
| --- | --- |
| "buat map desa" | Studio: terrain, roads, houses, props placed |
| "buat bangunan / rumah / sekolah / toko" | Studio, piece by piece; ornate curved pieces from Blender |
| "buat interior kamar" | Studio; a curved lamp or vase from Blender |
| "buat animasi lari / serang / idle" | Blender, keyed by hand, uploaded to Studio |
| "buat banyak NPC / karakter Roblox cepat" | Hyper3D **production** (MCP, High, clean Quad, light) → Blender check, R15 rig, hand-keyed clips → Studio |
| "buat karakter cewek detail / hero" | Hyper3D **detail** (Extreme High / High, web or MCP) → Blender check, animations → Studio |
| "pisahkan rambut, kepala, badan …" | Hyper3D detail, **MCP only**, each part its own generation or a split → **rig in Blender** → Studio |
| "buat patung / gargoyle" | Hyper3D detail → Blender check → Studio |
| "buat gentong / pohon / batu" | Studio from Parts or Terrain if it looks right; else Hyper3D **production** → Blender check → Studio |
| "buat peti / meja / tong polos" | Studio, Parts |
| "buat botol / senjata" | Blender, part by part → Studio |
| "buat mobil / motor" | Blender (separate wheels, doors) → Studio constraints |
| "pintu bisa dibuka, lampu kedip, platform gerak" | Studio script / TweenService |
| "buat obby / parkour" | Studio |
