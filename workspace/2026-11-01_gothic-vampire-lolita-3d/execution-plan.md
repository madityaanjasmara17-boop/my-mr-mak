# Gothic Vampire Lolita 3D · Execution plan

Tick an item (`- [x]`) only after it works and is checked. Keep every phase until the project is finished.

## Phase 0 · Reference Analysis & Project Setup
- [x] Create project card and all 5 mandatory documents (`gdd.html`, `visuals.html`, `execution-log.md`, `map-blueprint.html`, `execution-plan.md`)
- [x] Composite transparent PNG references onto clean white background so `reference_mask` and `compare` work accurately
- [x] Measure all anatomical, garment, and accessory landmarks in pixels and convert to metres (`height_m = 1.550 m`, `1.6029 mm/px`)
- [x] Document front vs. back/side reference differences in the execution log

## Phase 1 · Scene Setup & Reference Planes (`steps/01_scene_and_refs.py`)
- [x] Clean default cube, set metric units, create modular collections (`REF`, `BODY`, `HEAD`, `HAIR`, `CLOTHES`, `ACCESSORIES`, `RIG`, `REVIEW`)
- [x] Place `REF_front`, `REF_side`, and `REF_back` image empties at exact scale and create orthographic review cameras (`Review_front`, `Review_side`, `Review_back`)

## Phase 2 · Base Body Model (`steps/02_body.py`)
- [x] Build connected quad `Body_Base` mesh via skeleton joints and `fit_to_skeleton` matching visible skin (neck, bare off-shoulder collarbones, arms, 5-finger hands with thumbs, pelvis, thighs, knees, calves, ankles, feet)
- [x] Verify body silhouette against front and side references (exposed leg skin IoU: `0.926`)
- [x] v2 rebuild after user feedback: SDF body with natural neck/trapezius, deltoids, clavicles, blended bust, glutes, hips, hands and feet (`02_body.py`; v1 kept as `02_body_v1_loft.py`)
- [x] Refit clothes and accessories to the v2 body without intersections (`02c_refit_to_new_body.py`), re-run Phase 8 assembly and export
- [x] v2 head (round SDF head, eyes set into carved openings, carved mouth with lips), slimmer neck, anatomical feet; hair and clothes refitted
- [ ] User approval of the v2 body, head and feet

## Phase 3 · Head & Facial Features (`steps/03_head_and_face.py`)
- [x] Build `Head_Base` lofted superellipse dome matching chin, jaw, cheeks, and forehead contour, plus `Ear_L` and `Ear_R`
- [x] Build separate 3D facial parts: `Eye_Sclera_L/R`, `Eye_Iris_L/R`, `Eye_RedLiner_L/R`, `Lash_Upper_L/R`, `Lash_Lower_L/R`, `Brow_L/R`, `Nose_Dot`, and `Mouth_Line`
- [x] Verify face close-up against reference (`03_face_closeup.png`)

## Phase 4 · Hair Clumps & Twintails (`steps/04_hair.py`)
- [x] Build `Hair_Scalp` cap, center-parted front bangs (`Hair_Bang_*`), cheek-framing side locks (`Hair_SideLock_Outer_L/R`, `Hair_SideLock_Red_L/R`), and back nape wisps (`Hair_Nape_Red_L/R`)
- [x] Build high twintails (`Hair_Twintail_L/R_1..14` + `Hair_Twintail_Curl_L/R_1..4`) with cascading black outer strands, crimson-red inner streaks, and flared wavy crimson curls at the tips matching the front/side/back silhouette (Head IoU: `0.926`)

## Phase 5 · Clothing Parts 1-by-1 (`steps/05_clothes.py`)
- [x] Build `Collar_Stand_White` (high ruffled neck collar) and `Chest_Bib_White` + `Chest_Bib_Ruffle` (pleated lace trim front and back)
- [x] Build `Blouse_Bodice` (black gothic top with bare off-shoulder cut) and `Sleeve_Puff_L/R` (wide billowing bell sleeves) + `Cuff_Ruffle_L/R` (white lace wrist cuffs)
- [x] Build `Skirt_Pleated_Black` with crimson side pleat inserts (`Skirt_Accent_Red_L/R`) and double-layered white ruffled petticoat hem (`Skirt_Hem_Ruffle_Upper`, `Skirt_Hem_Ruffle_Lower`)
- [x] Build `Sock_Striped_L/R` (slouchy striped knit legwarmers below knee to ankle)
- [x] Build `Boot_Upper_L/R`, `Boot_Tongue_L/R`, and `Boot_Sole_Platform_L/R` (chunky gothic platform boots with high block heel and front lug platform)

## Phase 6 · Accessories 1-by-1 (`steps/06_accessories.py`)
- [x] Build head & neck accessories: `HairClip_Bat_L` + `HairClip_Bat_RedTrim_L` (black/red bat clip on left bang), `Choker_Band_Black`, `Choker_Studs`, `Choker_Bat_Charm`, `Bat_Emblem_Chest`, `Bow_Chest_Red`
- [x] Build hair & sleeve bows: `Bow_Twintail_L/R` with long hanging crimson ribbons (`Ribbon_Twintail_Long_L/R`), `Bow_Shoulder_L/R` on upper sleeves, `Bow_Wrist_L/R` with twin long hanging red ribbons and gold metal end-caps (`Ribbon_Wrist_Tail_L/R_1..2`, `Ribbon_Wrist_GoldTip_L/R_1..2`)
- [x] Build waist belts & hanging straps: `Belt_Waist_Black`, `Belt_Waist_Buckle_Silver`, diagonal red belt straps with gold buckles (`Strap_Skirt_Red_*`, `Buckle_Gold_*`), long hanging red ribbons with gold tips (`Ribbon_Hang_Red_L/R`, `Ribbon_Hang_GoldTip_L/R`), black eyelet leather strap with silver buckle (`Strap_Skirt_Black_Front_L`, `Buckle_Silver_Front_L`), and hanging black garter loops with silver triangular/heart D-rings (`Strap_Loop_Black_L/R`, `Strap_Garter_Curve_L/R`, `Ring_Heart_Silver_*`)
- [x] Build boot hardware: upper and lower ankle straps (`Boot_Strap_Upper_L/R`, `Boot_Strap_Lower_L/R`) and silver rectangular buckles (`Boot_Buckle_Upper_L/R`, `Boot_Buckle_Lower_L/R`)

## Phase 7 · Procedural Toon Materials & Outlines (`steps/07_materials.py`)
- [x] Build sRGB-calibrated Eevee toon materials (`Mat_Skin`, `Mat_Face_Skin`, `Mat_Eye_Sclera`, `Mat_Eye_Iris_Crimson`, `Mat_Hair_Main`, `Mat_Hair_RedStreak`, `Mat_Cloth_GothicBlack`, `Mat_Cloth_WhiteLace`, `Mat_Cloth_Crimson`, `Mat_Sock_Striped`, `Mat_Boot_Leather`, `Mat_Strap_Eyelet`, `Mat_Acc_Gold`, `Mat_Acc_Silver`) and inverted-hull `Outline` on 125 meshes

## Phase 8 · Final Assembly, Rigging & Verification (`steps/08_assemble_and_verify.py`)
- [x] Assemble full character hierarchy with Mixamo-compatible armature (`GothicLolita_Rig`) parenting all 148 separated 1-by-1 parts AND a joined 1-mesh combined copy (`GothicLolita_Assembled` in `ASSEMBLED` collection)
- [x] Run orthographic silhouette comparison (`compare` IoU on Front, Side, Back), side-by-side Eevee renders (`final_sbs_front.png`, `final_sbs_side.png`, `final_sbs_back.png`), and 3/4 perspective beauty shot (`final_3quarter.png`)
- [x] Save `.blend` file, export `.glb` and `.fbx`, and update `visuals.html` and `execution-log.md`
- [x] Deliver in the user's live Blender with `SHOES` split out of `CLOTHES`/`ACCESSORIES`: base body, head/face, hair, clothes, shoes and accessories are separate collections (2026-11-12)

## Phase 9 · Fresh rebuild from zero (2026-11-12)
- [x] Empty the live scene (old `.blend` on disk untouched) and rebuild references + review cameras (`steps/fresh_2026-11-12/00_scene.py`)
- [x] Base body from lofted rings: torso/neck, arms, five-finger hands facing front, legs, feet (`01_body.py`)
- [x] Head and face: lofted skull, ears, crimson eyes, lashes, brows, nose, mouth (`02_head_face.py`)
- [x] Clothes: bodice, bell sleeves, lace cuffs, stand collar, chest bib + ruffle, pleated skirt with red inserts, hem ruffle, striped socks (`03_clothes.py`)
- [x] Platform boots: sole, upper, shaft, tongue, ankle straps and silver buckles (`04_shoes.py`)
- [x] Hair: scalp, 13 bangs, side locks, back mass, twintails with red streaks (`05_hair.py`)
- [x] Accessories: choker, bows, ribbons with gold tips, belts, skirt straps, garter rings, bat emblem and hair clip (`06_accessories.py`)
- [x] Checked in Eevee front/back/3-quarter/face renders; 112 meshes, ~139k tris, collections separated
- [ ] Rig and weights (Mixamo-compatible) — not requested yet
- [ ] Low-poly game build and texture bake before Roblox
- [ ] Save `.blend` / export GLB-FBX — only when the user asks
