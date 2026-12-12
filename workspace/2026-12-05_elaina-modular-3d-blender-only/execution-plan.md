# Elaina Modular 3D (Blender Only) · Execution plan

Built 100% in Blender (live Blender MCP) from `C:\Users\Admin\Downloads\Elaina3DModularCharacterBlueprint.pdf` — **zero Hyper3D / zero external 3D AI**. One modular part at a time (`blender-detail-parts`), checked side-by-side against the extracted PDF references (`ELN-02`..`ELN-10`), with real 3D eyes and interior mouth (`blender-eyes-mouth`), full Mixamo-compatible humanoid + secondary rig (`blender-mcp-character`), shape keys/visemes, hand-keyed test animations, and `blender-asset-qa` verification.

## Asset & Tool Route Table
- `elaina_pdf_refs` · Extracted directly from `Elaina3DModularCharacterBlueprint.pdf` (`ELN-01`..`ELN-10`) into `visuals/elaina/`
- `P01_BaseBody` · Blender MCP (`steps/01_base_body.py`) · Neutral 1.58m A-Pose 45° mannequin (headless flat-neck-seam option + full body), hands with 5 separated fingers, bare feet with toes
- `P02_Underwear` · Blender MCP (`steps/02_underwear.py`) · Fitted white camisole with shoulder straps & hem + white spats shorts (`ELN-03`/`ELN-04`)
- `P03_Blouse` · Blender MCP (`steps/03_blouse.py`) · Collared white blouse, chest ruffle jabot, ruffled long sleeves, and gold-ochre neck bow ribbon (`ELN-06`, +4mm torso clearance)
- `P04_Skirt` · Blender MCP (`steps/04_skirt.py`) · Charcoal-navy pleated mini skirt with purple waist accent piping and scalloped white lace hem (`ELN-07`)
- `P05_Robe` · Blender MCP (`steps/05_robe.py`) · Open-front dark charcoal outer witch robe, scalloped lavender collar, bell sleeves with layered lavender ruffled cuffs, flared split high-low coat tails with double-sided plum-purple lining (`ELN-08`)
- `P06_Boots` · Blender MCP (`steps/06_boots.py`) · Classic brown leather ankle boots (`Boot_L`/`Boot_R`) with folded split collar cuffs, vamp seams, and flat-heeled soles (`ELN-09`)
- `P07_Head_Eyes_Mouth` · Blender MCP (`steps/07_head_eyes_mouth.py`) · Sculpted anime head with ears, Boolean almond eye sockets, rim walls, fitted 3D eyeballs, procedural violet iris domes with catchlights, curved 3D upper/lower eyelids + lashes + brows, ripped lip seam, inner lip walls, inward-normal mouth cavity, gums, 8+8 teeth, and tongue (`ELN-05`, `blender-eyes-mouth`)
- `P08_Hair` · Blender MCP (`steps/08_hair.py`) · Ash-silver scalp cap, multi-layered back hair curtain clumps, layered bangs, face-framing locks, left-side braid, left front tied lock with gold hair tie, and curved ahoge (`ELN-05`/`ELN-02`/`ELN-03`)
- `P09_Accessories` · Blender MCP (`steps/09_accessories.py`) · Wide-brimmed notched witch hat with pink-lavender underside, bent pointed crown, double-wrapped pale-lavender criss-cross crown band, hanging gold chain + oval charm, and ornate gold scroll-crescent witch brooch (`ELN-10`)
- `Materials_UV_Bake` · Blender MCP (`steps/10_materials_uv_bake.py`) · Stylized Cel/Toon PBR materials, clean non-overlapping UVs, packed procedural/iris textures, and modular game-ready LOD0 (~28k–45k tris)
- `Rig_ShapeKeys_Anim` · Blender MCP (`steps/11_rig_shapekeys_anim.py`) · Humanoid A-Pose armature (`mixamorig:*` + `Jaw`, `Tongue`, `Eye_L/R`, `Eyelid_L/R`, `Eye_Target`, 6 hair chains, 2 ribbon tail bones, 8 radial skirt bones, 3 robe tail chains, hat tip & gold charm bones), Data Transfer garment weights, anti-clipping Mask modifiers, ARKit/viseme shape keys & drivers, pose stress test, and hand-keyed `Idle` & `Walk_Cycle` clips
- `QA_Export` · Blender MCP (`steps/12_qa_export.py`) · `blender-asset-qa` (`qa_check.py`), multi-angle + wireframe review renders, modular & full `.glb` / `.fbx` exports with round-trip verification

## Phase 1 · Project Setup & Reference Measurements
- [x] Create Workspace card (`workspace/2026-12-05_elaina-modular-3d-blender-only/`)
- [x] Extract all 10 native embedded PNG references (`ELN-01.png`..`ELN-10.png`) from `Elaina3DModularCharacterBlueprint.pdf`
- [x] Inspect every extracted reference visually and compute pixel-to-metre landmark measurements (1.58m master height)
- [x] Verify live Blender 5.1.2 MCP connection (`execute_blender_code`)

## Phase 2 · Scene Setup & Reference Calibration
- [x] Clean default starter objects (Camera/Cube/Light), configure Metric units, collections (`REF`, `REVIEW`, `P01`..`P09`, `RIG`), lighting & Eevee/Workbench setup
- [x] Load `ELN-02`, `ELN-03`, `ELN-04` behind the model (`add_reference`) and beside the model (`add_reference_beside`) at exact 1.58m scale, plus exact `REVIEW` cameras
- [x] Save baseline scene `assets/blender/elaina_modular.blend`

## Phase 3 · Base Body & Modular Underwear (Part-by-Part)
- [x] Build `P01_BaseBody` (`steps/01_base_body.py`): 1.58m A-Pose 45° neutral base body with clean flat neck seam boundary, sculpted torso/limbs, 5-finger hands, bare feet with toes; compare silhouette & side-by-side against `ELN-04`
- [x] Build `P02_Underwear` (`steps/02_underwear.py`): modular white camisole (straps + hem) & white spats shorts fitted cleanly over `BaseBody` with +2–3mm offset and zero clipping; compare side-by-side against `ELN-04`

## Phase 4 · Modular Garments & Boots (Part-by-Part)
- [x] Build `P03_Blouse` (`steps/03_blouse.py`): collared white blouse, chest jabot ruffles, ruffled long sleeves, and gold-ochre neck bow ribbon; compare side-by-side against `ELN-06` and `ELN-02`
- [x] Build `P04_Skirt` (`steps/04_skirt.py`): dark charcoal pleated mini skirt, purple waist piping, scalloped white lace hem; compare side-by-side against `ELN-07` and `ELN-02`
- [x] Build `P05_Robe` (`steps/05_robe.py`): open-front charcoal outer witch robe, scalloped lavender collar, bell sleeves + layered lavender ruffle cuffs, flared split coat tails with double-sided plum-purple lining; compare side-by-side against `ELN-08` and `ELN-02`
- [x] Build `P06_Boots` (`steps/06_boots.py`): pair of brown leather ankle boots with folded split cuffs, vamp seams, flat-heeled soles; compare side-by-side against `ELN-09` and `ELN-02`

## Phase 5 · Head, Mandatory 3D Eyes, Interior Mouth & Hair
- [x] Build `P07_Head_Eyes_Mouth` (`steps/07_head_eyes_mouth.py`): anime head matched to `ELN-03`/`ELN-05`, ears, Boolean almond eye sockets, rim walls, fitted 3D eyeballs + violet iris domes + catchlights, curved 3D eyelids + lashes + brows, ripped lip seam + inner lip walls + inward-normal mouth cavity + gums + 8+8 teeth + tongue; inspect face/eye/mouth close-ups side-by-side with `ELN-05`
- [x] Build `P08_Hair` (`steps/08_hair.py`): ash-silver scalp cap, layered long back hair clumps, bangs, face-framing locks, left-side braid, left-front tied strand with gold band, curved ahoge; compare front/side/back & side-by-side against `ELN-05`, `ELN-03`, `ELN-02`

## Phase 6 · Iconic Accessories (Witch Hat & Gold Brooch)
- [x] Build `P09_Accessories` (`steps/09_accessories.py`): wide-brimmed notched witch hat with lavender-pink underside, crooked pointed crown, criss-cross lavender crown ribbon, hanging gold chain & oval charm, plus ornate gold scroll-crescent brooch on left chest; compare side-by-side against `ELN-10` and `ELN-02`

## Phase 7 · Materials, UVs, Rigging, Masking, Shape Keys & Animation
- [x] Build finished Stylized Cel/Toon PBR materials, clean non-overlapping UVs, packed iris & material maps, and verify game-ready triangle budget (~28k–45k tris LOD0)
- [x] Build full humanoid + modular secondary armature (`mixamorig:*` + `Eye_L/R`, `Eyelid_L/R`, `Eye_Target`, `Jaw`, `Tongue`, 6 hair chains, 2 ribbon bones, 8 radial skirt bones, 3 robe tail chains, hat tip/charm, brooch socket), transfer weights cleanly (<= 4 influences), and add anti-clipping Mask modifiers on BaseBody/Underwear
- [x] Add facial/viseme shape keys & drivers (`blink`, `mouth_open`, `vis_A/I/U/E/O`, `smile`, `frown`), run extreme pose & viseme visual checks, and hand-key 24 fps `Idle` and `Walk_Cycle` clips

## Phase 8 · Asset QA, Multi-Angle Renders, Exports & Workspace Docs
- [x] Run `blender-asset-qa` (`qa_check.py`) across modular assemblies and fix all errors
- [x] Render full turnaround, wardrobe-layer showcase (base/underwear/blouse+skirt/full witch), and wireframe review sheets
- [x] Export modular & full `.glb` and `.fbx` files and round-trip verify imports
- [x] Populate all Workspace card docs (`gdd.html`, `visuals.html`, `map-blueprint.html`, `execution-log.md`, `execution-plan.md`, `elaina-parts.md`) and run `new-project-card.mjs --check`
