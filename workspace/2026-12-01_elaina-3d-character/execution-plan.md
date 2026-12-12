# Elaina 3D Character · Execution plan

Tick an item (`- [x]`) only after it works and is checked.

## Asset & Tool Route Table
- `elaina_pdf_refs` · PDF Blueprint Extraction (No Google Flow per user constraint) · modular part crops + turnaround views extracted directly from `3D Character Production Blueprint — Elaina.pdf`
- `elaina_base_3d` · Hyper3D (`hyper3d` MCP ONLY) · `Gen-2.5-High` Quad modular bases archived untouched in `3d/` (`elaina_full.glb`, `elaina_base_body.glb`, `elaina_boots.glb`, `elaina_skirt.glb`, `elaina_blouse_bow.glb`, `elaina_robe.glb`, `elaina_head_hair.glb`, `elaina_witch_hat.glb`)
- `elaina_repair_modular` · Blender (`hyper3d-character-fix` + `blender-detail-parts`) · cleaned, scaled, aligned & verified modular parts (`Base_Body`, `Underwear`, `Head`, `Hair`, `Blouse_Bow`, `Pleated_Skirt`, `Witch_Robe`, `Boots_L/R`, `Witch_Hat`, `Star_Brooch`) one part at a time
- `elaina_eyes_mouth` · Blender (`blender-eyes-mouth` + `blender-facial-shapekeys`) · **mandatory**: almond Boolean eye sockets, extruded rim walls, fitted 3D eyeballs + purple iris domes + catchlights, curved 3D eyelids, lip rip + inner lip cuffs, inward-normal `Mouth_Cavity`, upper/lower `Gums`, 8+8 `Teeth`, `Tongue`, `Jaw` & `Tongue` bones, and 8 expression/viseme shape keys
- `elaina_detail_optimize` · Blender (`blender-sculpting` + `blender-texturing` + `blender-pbr-materials` + `blender-texture-baking` + `blender-game-optimization`) · two-tier scene: `01_Elaina_High` + `04_Face_3D` PBR showcase (`elaina_04_high_complete.blend`) baked to lightweight `02_Elaina_Game` (`14,294` final QA tris, `2` materials, `2048²` Color/Normal/ORM + Iris textures)
- `elaina_rig_anim` · Blender (`blender-character-rigging` + `blender-animation` + `blender-asset-qa` + `blender-export-pipelines`) · 54-bone `Elaina_Rig`, continuous body/blouse/robe weights (`<= 4` influences/vert), `Eye_Target` gaze, `blink`/`blink_L`/`blink_R`, `use_hat`/`show_brooch` toggles, 24 fps `Idle`, `Walk_Cycle`, `Facial_Showcase`, `qa_check(profile="game")` pass, and verified `elaina.glb` / `elaina.fbx` exports

## Phase 1 · Project Setup & Blueprint References
- [x] Read `3D Character Production Blueprint — Elaina.pdf` (all 6 pages, inventory, material palette, pipeline checklist)
- [x] Create Workspace card (`workspace/2026-12-01_elaina-3d-character/`) and extract all 9 embedded reference images + cropped Front/Back A-pose and Head views
- [x] Write specification (`gdd.html`), visual sheet (`visuals.html`), rig/spatial blueprint (`map-blueprint.html`), `prompts.md`, and execution plan
- [x] Verify live Blender MCP connection (`127.0.0.1:9876`) after user opened Blender

## Phase 2 · Reference Preparation (No Google Flow Used)
- [x] Confirm Hyper3D MCP credit approval from user (`"terserah pakai berapapun"`) and follow user constraint (`"jgn pake google flow buat dengan gambar yg udah tersedia"`)
- [x] Use extracted PDF turnaround & modular part images directly (`visuals/elaina/`) without calling Google Flow
- [x] Inspect extracted references alongside builds across `review/elaina/` and document in `visuals.html`

## Phase 3 · Base 3D Generation (Hyper3D MCP Only)
- [x] Upload modular PDF reference crops via `rodin_create_uploads`
- [x] Run `rodin_generate` (`Gen-2.5-High`, `Quad`) via `hyper3d` MCP ONLY for full & modular part bases
- [x] Download & archive untouched raw outputs in `3d/` (`elaina_full.glb`, `elaina_base_body.glb`, `elaina_boots.glb`, `elaina_skirt.glb`, `elaina_blouse_bow.glb`, `elaina_robe.glb`, `elaina_head_hair.glb`, `elaina_witch_hat.glb`)

## Phase 4 · Blender Cleanup & Modular Part Separation (Live Blender MCP)
- [x] Save untouched backup (`assets/blender/elaina_00_before_fix.blend`) and iterate cleanly across numbered checkpoints (`elaina_01`..`elaina_08`, `elaina_fixed.blend`)
- [x] Clean duplicate vertices & floating debris; inspect part-by-part beside extracted PDF references (`review/elaina/02_base_body`..`08_witch_hat`)
- [x] Align, sculpt, and fit modular parts (`Base_Body`, `Head`, `Hair`, `Blouse_Bow`, `Pleated_Skirt`, `Witch_Robe`, `Boot_L/R`, `Witch_Hat` + gold pendant, 5-point `Star_Brooch`)
- [x] Remove hidden inner walls/overlap (`Hair_Game`, `Witch_Robe_Game`, `Witch_Hat_Game`, hidden chest bow verts) and ensure clean skin & silhouette separation

## Phase 5 · Mandatory 3D Eyes, Interior Mouth & Facial Rig (Live Blender MCP)
- [x] Save pre-face backup (`assets/blender/elaina_00_before_face.blend` / `elaina_01_before_eyecut.blend`) and measure face landmarks (`face_landmarks.json`)
- [x] Cut almond eye sockets via Boolean, extrude rim walls, build fitted 3D eyeballs (`Eye_L/R`) + purple iris domes (`Iris_L/R`) + catchlights (`elaina_02_after_eyes.blend`)
- [x] Build curved 3D upper/lower eyelids (`Eyelid_L/R_Upper`, `_Lower`), `Eye_L`, `Eye_R`, `Eye_Target` (`DAMPED_TRACK`), and asymmetric `blink` / `blink_L` / `blink_R` drivers
- [x] Rip lip seam, extrude inner lip cuffs, build inward-normal `Mouth_Cavity`, upper/lower `Gums`, 8+8 `Teeth`, and movable `Tongue` (`elaina_03_after_mouth.blend`)
- [x] Add `Jaw` & `Tongue_01/02` bones with smooth elliptical lower-lip falloff (`0` stretched `Head_Game` edges at `mouth_open=1.0`)
- [x] Build facial & viseme shape keys + drivers (`mouth_open`, `vis_A`, `vis_I`, `vis_U`, `vis_E`, `vis_O`, `smile`, `frown`); inspect `review/elaina/14_rig_anim/facial_expressions_sheet.png`

## Phase 6 · Detail Refinement, Baking & Lightweight Optimization
- [x] Refine modular garments, hat brim notch + pendant, and beveled 5-point `Star_Brooch` (`assets/blender/elaina_04_high_complete.blend`)
- [x] Apply PBR material palette & clean baked high-to-low detail (`review/elaina/11_materials_high/` and `12_game_bake/`)
- [x] Create optimized lightweight `02_Elaina_Game` tier (`assets/blender/elaina_05_after_bake.blend`; `24` meshes, `14,294` final tris `<= 15k`, packed UVs, `2048²` Color/Normal/ORM + `T_Elaina_Iris.png`, `2` materials)

## Phase 7 · Full Body Rig, Secondary Motion, Test Animations & QA Export
- [x] Build 54-bone humanoid A-pose armature (`Elaina_Rig` in `elaina_06_rigged.blend`), transfer continuous torso/arm/robe weights, add secondary hair/ahoge/robe/bow/pendant chains + `use_hat` / `show_brooch` sockets
- [x] Enforce `<= 4` normalized bone influences per vertex (`game_unweighted=0`, `game_over_4_inf=0`) and visually inspect deformed poses in `review/elaina/14_rig_anim/body_pose_sheet.png`
- [x] Hand-key 24 fps clips (`Idle` frames 1..49, `Walk_Cycle` frames 1..25 looping at 1/4/7/10/13/16/19/22/25=1, `Facial_Showcase` frames 1..144) onto `Elaina_Rig` + NLA (`elaina_07_animated.blend`)
- [x] Pass `blender-asset-qa` (`qa_check.py`, `profile="game"`, `pass=True`, `0` errors), inspect `assets/elaina/elaina/preview.png`, export & round-trip verify `assets/elaina/elaina/elaina.glb` & `elaina.fbx` (`elaina_08_final_qa.blend` / `elaina_fixed.blend`), and update `execution-log.md`
