---
name: roblox-npc-only
description: >-
  Mandatory for EVERY Roblox NPC, character, enemy, mob, boss, vendor, quest
  giver, companion, crowd, pet, animation, prop, weapon, vehicle, or world
  asset in a Roblox game, even when the user does not mention it. Builds 100%
  INSIDE Roblox Studio ONLY using Studio MCP tools (R6/R15 Humanoid rigs,
  Part/Union/SpecialMesh/Accessory/Decal/Shirt/Pants/SurfaceAppearance,
  HumanoidDescription, generate_procedural_model, generate_avatar,
  auto_setup_avatar, generate_mesh, generate_texture, generate_animation,
  search_asset/insert_asset, execute_luau) and STRICTLY FORBIDS building,
  sculpting, rigging, texturing, or animating Roblox assets outside Roblox
  (NO Blender, NO Hyper3D/Rodin, NO external AI 3D, NO FBX/GLB imports from
  Blender). Every NPC shape MUST closely match the reference image OR use the
  default Roblox R6/R15 character form. Use for "buat NPC Roblox", "buat
  karakter Roblox", "NPC dari gambar", "R6 NPC", "R15 NPC", "Roblox only",
  "jangan pakai Blender", or any Roblox game work.
card-type: game
---

# Roblox NPC & Asset Creation — Roblox Studio Only

Every Roblox NPC, character, rig, animation, prop, weapon, vehicle, building,
and map is created **100% inside Roblox Studio ONLY**. Building or editing
Roblox game assets outside Roblox (Blender, Hyper3D/Rodin, Tripo, Meshy,
Hunyuan 3D, or external FBX/GLB imports) is **strictly forbidden**.

Use this skill together with [roblox-npc-map-design](../roblox-npc-map-design/SKILL.md)
(AI state machine, pathfinding, dialogue, performance, server spawning),
[roblox-game](../roblox-game/SKILL.md) (Roblox-native R6/R15 design), and
[roblox-gdd-ship](../roblox-gdd-ship/SKILL.md) (instant play, tutorial, Studio
admin, release).

---

## 0. Hard Boundary: Roblox Studio Only (No External 3D)

| Allowed (100% inside Roblox Studio MCP) | Forbidden (NEVER use for Roblox) |
|---|---|
| `execute_luau`, `multi_edit` (R6/R15 rigs, `Part`, `WedgePart`, `CornerWedgePart`, `UnionOperation`, `SpecialMesh`, `Motor6D`, `Accessory`, `HumanoidDescription`, `KeyframeSequence`, Terrain) | Blender (`blender` MCP, `.blend`, FBX/GLB exports/imports) |
| Studio image/texture wiring (`upload_image`, `store_image`, `scripts/roblox-upload.mjs` for 2D `Decal`/`Shirt`/`Pants`/`SurfaceAppearance` images, `generate_texture`, `generate_material`) | Hyper3D / Rodin (`hyper3d` MCP, `hyper3d.ai`) |
| Studio built-in generators (`generate_procedural_model`, `generate_avatar`, `auto_setup_avatar`, `generate_mesh`, `segment_mesh`, `generate_animation`, `generate_scene`) | External AI 3D sites or tools (`3d.hunyuan.tencent.com`, Tripo, Meshy, etc.) |
| Creator Inventory / verified Creator Store (`search_asset`, `insert_asset` with cross-owner & IP check) | External 3D modeling, rigging, or animation apps |

**Pre-flight check:** call `list_roblox_studios` and `get_studio_state` first.
- If Studio is not open or connected → reply immediately with one line:
  `BLOCKED: Roblox Studio is not connected — open the game's place in Roblox Studio with the MCP plugin active.`
  and stop. **Never** fall back to Blender or external 3D.

---

## 1. Two Allowed NPC Shapes

Every Roblox NPC MUST use one of these two shapes — never unrequested random
proportions or external third-party game designs:

### Mode A — Default Roblox R6 or R15 Character Form

Use when the GDD or user wants classic Roblox characters, or when standard
R6/R15 avatars fit best (~5 studs tall, 1 rig type per game):

- **R6:** `Model` (`PrimaryPart = HumanoidRootPart`), `Humanoid` + `Animator`,
  `Head`, `Torso`, `Left Arm`, `Right Arm`, `Left Leg`, `Right Leg`, joined by
  the standard `Motor6D` joints (`RootJoint`, `Neck`, `Left Shoulder`,
  `Right Shoulder`, `Left Hip`, `Right Hip`).
- **R15:** Standard 15-part R15 `Humanoid` rig (created via
  `Players:CreateHumanoidModelFromDescription` with a `HumanoidDescription` or
  Studio's R15 rig template), `PrimaryPart = HumanoidRootPart`, `Animator`.
- **Customize inside Studio** to match the role or character sheet:
  - `BodyColors` / per-part `Color3` and `Material` (`SmoothPlastic`, `Plastic`, `Fabric`, `Neon` accents).
  - `Shirt`, `Pants`, `ShirtGraphic`, and `Face` `Decal` (either uploaded 2D art from Google Flow via `upload_image` / `roblox-upload.mjs`, or Roblox asset IDs).
  - Studio-built `Part` / `UnionOperation` / `Accessory` hats, hair, helmets, backpacks, capes, armor plates, and held props welded cleanly (`CanCollide = false`, `Massless = true`).

### Mode B — Match the Reference Image ("Harus Sama Dengan Gambar")

When the user supplies a reference image (or Google Flow generates the approved
reference in `visuals/<npc>/...`), the Studio NPC MUST visibly match that
reference image across silhouette, colors, outfit layers, face, hair/headgear,
and accessories — **without leaving Roblox Studio**.

1. **Inspect the reference before building:**
   - Check front, side, and back details. If the image is blurry or missing an
     angle (e.g., back hair or weapon detail), generate the missing angle or
     close-up in Google Flow (`adfree-live`, `simple-image-prompts`) — **never
     guess**.
   - List every visible feature to reproduce: body proportions (R6/R15 or custom
     creature), skin tone, hair shape/bangs/back mass, headwear, eyes/expression,
     torso layers (collar, jacket, belt, emblem), sleeves/gloves, pants/skirt/shoes,
     and back/hand props.
2. **Choose the best Studio-native build method** for that reference:
   - **Route 1 — R6/R15 Base + Studio Part/Union/Decal Kitbash** *(best when
     you want crisp Roblox-style R6/R15 proportions, exact colors, and zero AI
     mesh artifacts)*:
     Build the R6/R15 rig in Luau, upload custom face/clothing/emblem decals or
     `Shirt`/`Pants` textures (`upload_image` / `roblox-upload.mjs`), and sculpt
     every signature detail (hair locks, ears, horns, cloak, skirt panels,
     armor, boots, weapons) directly from `Part`, `WedgePart`, `CornerWedgePart`,
     `Cylinder`, `Sphere`, `SpecialMesh`, and CSG `GeometryService:UnionAsync` /
     `SubtractAsync` attached to the matching body part (`Head`, `Torso`/
     `UpperTorso`, limbs) via `Accessory` or `WeldConstraint`.
   - **Route 2 — Studio `store_image` + `generate_procedural_model`** *(Part-built
     directly from the photo)*:
     Load the local reference PNG/JPG via `store_image` to obtain `IMAGEID_<id>`,
     pass it as `attachedImageUri` to `generate_procedural_model` (explicitly
     naming key body/outfit parts if needed), then inspect the generated Parts,
     fix colors/sizes/pivots via `execute_luau`, and rig it as R6/R15 or via
     `auto_setup_avatar` (`setup_type: "Development"`).
   - **Route 3 — Studio Built-in Generators (`generate_avatar` / `generate_mesh`
     + `generate_texture` + `segment_mesh` + `auto_setup_avatar`)** *(best for
     non-blocky creatures, bosses, or intricate organic forms that still stay
     100% inside Studio)*:
     - For humanoid R15 NPCs: `generate_avatar` (`pipelineName: "npc"`,
       `dynamicHead`, `r15Plus`) or build/import parts and run `auto_setup_avatar`
       (`setup_type: "Development"` for NPCs, `classifications` tagging `Body`,
       `Layered`, `Rigid`).
     - For creatures/monsters/custom silhouettes: `generate_mesh` (`maxTriangles
       <= 20000`, `segmentation: "explicit"` with `partNames` for movable parts)
       → `generate_texture` (optionally passing `hintImage` from `store_image`)
       → `segment_mesh` if sub-parts need separation → wire `Motor6D` joints +
       `HumanoidRootPart` + `Humanoid` (or run `auto_setup_avatar` with
       `setup_type: "Development"`).
   - **Route 4 — Creator Inventory / Creator Store (`search_asset` + `insert_asset`)**:
     Search user/group inventory or free verified Creator Store items when
     standard Roblox accessories/hair/clothing match the reference (always check
     cross-owner consent and clean scripts before keeping any inserted model).

Code patterns for R6/R15 construction, CSG accessories, `HumanoidDescription`,
and Studio generator calls are in [references/studio-npc-recipes.md](references/studio-npc-recipes.md).

---

## 2. Rigging, Anatomy & Animations — 100% in Studio

Every NPC follows the anatomy contract in [roblox-npc-map-design](../roblox-npc-map-design/SKILL.md)
Rule 1:

- `Model.PrimaryPart = HumanoidRootPart`; `HumanoidRootPart.Anchored = false`,
  `CanCollide = false`.
- Decorative attachments, hair/armor parts, and accessories MUST have
  `CanCollide = false`, `CanTouch = false`, `CanQuery = false`, and
  `Massless = true` so they never tip the NPC over or block physics.
- Non-humanoid / custom rigs without a `Neck` joint MUST set
  `Humanoid.RequiresNeck = false` (or use `AnimationController` + `Animator`
  for pure animated props/cutscene creatures).
- Static vendors/statues with no movement use `Anchored = true` on the base
  (no `Humanoid` needed, just `ProximityPrompt`) or `Humanoid.WalkSpeed = 0`.

**Animations (100% in Studio — ZERO Blender):**
1. **Default R6/R15 animations:** attach Roblox's standard R6 or R15 `Animate`
   script / official default animation IDs when standard idle/walk/run/jump
   motion is sufficient.
2. **Studio `generate_animation`:** call `generate_animation` targeting the
   rig's `instance_path` (e.g. `Workspace.BossNPC`) with a concise action prompt,
   or pass `inputAssetId` to upscale an R6 animation to R15.
3. **Luau `KeyframeSequence` / Procedural `Motor6D.Transform`:**
   - For authored keyframes in Studio: build a `KeyframeSequence` with `Keyframe`
     and `Pose` hierarchies matching the rig's `Motor6D` part names via
     `execute_luau`, preview in Studio Playtest (via
     `KeyframeSequenceProvider:RegisterKeyframeSequenceAsync` for **Studio-only
     preview**), and **publish** the animation in Studio's Animation Editor to
     obtain a real `rbxassetid://...` before shipping.
   - *(Critical Studio rule: an unpublished `KeyframeSequence` or
     `RegisterKeyframeSequenceAsync` ID does NOT replicate in live published
     Roblox servers. For live servers, always use published `Animation` asset
     IDs, Roblox default IDs, `generate_animation` outputs, or server/client
     procedural `Motor6D.Transform` / `TweenService` joint motion.)*

---

## 3. Side-by-Side Visual Gate Inside Studio (Mandatory)

Never approve an NPC from code alone. Verify visually inside Studio before
moving to the next NPC or marking the task done:

1. **Place a 5-stud player scale dummy** next to the NPC in `Workspace` (remove
   before playtest/release if temporary) to verify height and proportions.
2. **Capture multi-angle screenshots** with `screen_capture` (front, side, back,
   3/4, plus close-up of face/accessories).
3. **Compare directly against the reference image** (Mode B) or the GDD's
   R6/R15 spec (Mode A):
   - Silhouette & proportions (head/torso/limb ratios, height in studs)
   - Headgear, hair front/side/back, ears/horns
   - Face / eyes / mouth / expression
   - Outfit layers, colors, emblems/decals, sleeves, footwear
   - Back details & held props
   - Feet sit flush on floor (`Y = 0` contact, no floating, no sinking)
4. **Fix any mismatch inside Studio** and re-capture until every visual check
   matches.
5. **Runtime check (`start_stop_play` + `get_console_output`):**
   - Put the finished template in `ServerStorage.NPCs.<Name>`, tag it `NPC`,
     spawn on the server, and verify walking, turning, idle/attack animations,
     joint stability (no exploding parts or falling over), and zero console
     errors.
   - Call `save_place` after each verified NPC batch.

---

## 4. All Other Roblox Assets Stay in Studio Too

This same Studio-only rule covers the rest of the Roblox game:
- **Maps, terrain, buildings, rooms, roads, obbies:** `execute_luau`, `multi_edit`, Terrain API (`game-level-design`).
- **Props, weapons, tools, vehicles, furniture:** Studio `Part` / `UnionOperation` / `SpecialMesh` / `generate_procedural_model` / `generate_mesh` + `generate_texture` / `generate_material`.
- **VFX & UI:** Roblox `ParticleEmitter`, `Beam`, `Trail`, `TweenService`, `Lighting`, `ScreenGui`, `BillboardGui` (`game-vfx-workflow`, `game-ui-workflow`).
- **2D textures/icons/decals:** generated in Google Flow (`adfree-live`, `simple-image-prompts`) and uploaded to Roblox via `upload_image` or `scripts/roblox-upload.mjs` (`--type Decal`).

---

## 5. Gate — Do Not Call Done Until All Pass

- [ ] Built **100% inside Roblox Studio** (zero Blender, zero Hyper3D/external AI 3D, zero external FBX/GLB).
- [ ] Shape matches the approved reference image **OR** uses clean default Roblox R6/R15 character form.
- [ ] `screen_capture` front, side, back, and close-up inspected and verified against reference/spec.
- [ ] Valid `Model` anatomy (`PrimaryPart = HumanoidRootPart`, unanchored root, `Humanoid` + `Animator`, proper `Motor6D` joints, `Massless` / non-colliding accessories).
- [ ] Animations work cleanly in `start_stop_play` (published `Animation` IDs, `generate_animation`, Roblox defaults, or procedural `Motor6D.Transform` — never relying on unpublished `RegisterKeyframeSequenceAsync` for live servers).
- [ ] Zero console errors; template saved in `ServerStorage`; `save_place` completed.
