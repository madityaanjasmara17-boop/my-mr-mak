# Elaina Modular 3D (Blender Only) · Part-by-Part Verification Log

Master reference scale (`ELN-02`/`ELN-03`/`ELN-04`, 896×1200): `cx = 452.0 px`, `floor_px = 1184`, `top_px = 142` (hair crown), `height_m = 1.58 m` (`1.5163 mm/px`).

## Pixel-to-Metre Landmark Table (Phase 0)

| Landmark | `py` (px) | `z` (m) | Half-Width `rx` (m) | Notes |
| --- | --- | --- | --- | --- |
| Hat tip top (`ELN-02`) | 27 | 1.7544 | — | Tilted right (`+X` tip) |
| Ahoge top (`ELN-03`) | 115 | 1.6209 | — | Curves toward `-X` |
| Hair crown (`ELN-03`) | 142 | 1.5800 | — | Master height anchor |
| Skull top (est.) | 158 | 1.5557 | — | Inside hair dome |
| Eyebrows | 240 | 1.4314 | — | Thin ash-silver arch |
| Eye centers | 264 | 1.3950 | `±0.045` | Violet iris, almond opening `~29×29mm` |
| Nose tip | 292 | 1.3526 | — | Subtle anime nose |
| Mouth line | 306 | 1.3313 | `±0.015` | Gentle smile rest seam |
| Chin bottom | 329 | 1.2964 | — | Soft pointed anime chin |
| Neck flat cut (`ELN-04`) | 310 | 1.3253 | 0.021–0.032 | Clean headless seam ring |
| Neck base | 352 | 1.2616 | 0.036 | Clavicle transition |
| Shoulder joint | 375 | 1.2267 | `±0.135` | 45° A-pose arm start |
| Bust / armpit | 445 | 1.1206 | 0.107 | Torso width |
| Waist narrowest | 525 | 0.9993 | 0.101 | Natural slim waist |
| Skirt waist top | 580 | 0.9159 | 0.125 | High-waisted dark band |
| Camisole hem | 602 | 0.8825 | 0.136 | Above hip widest |
| Blouse split hem tips | 615 | 0.8628 | 0.139 | Small center V notch |
| Crotch | 668 | 0.7824 | 0.147 | Hip widest `~0.147m` |
| Skirt dark hem | 738 | 0.6763 | 0.215 | Crisp radial pleats |
| Spats hem | 744 | 0.6672 | 0.068/leg | Mid-thigh tight shorts |
| Skirt white lace hem | 750 | 0.6581 | 0.218 | Scalloped white lace |
| Wrist (A-pose 45°) | 575 | 0.923 | `±0.405` | Hand tip `±0.514, z=0.835` |
| Knee | 875 | 0.4685 | 0.039/leg | Leg center `±0.077m` |
| Calf max | 940 | 0.3700 | 0.044/leg | Leg center `±0.085m` |
| Boot folded cuff top | 983 | 0.3048 | 0.056/leg | Split V-notch front cuff |
| Robe outer flared hem | 920 | 0.4003 | `±0.507` | High-low flared coat |
| Robe back tail lowest | 1055 | 0.1956 | `±0.110` | Split back coat tails |
| Ankle | 1085 | 0.1501 | 0.026/leg | Leg center `±0.082m` |
| Sole barefoot (`ELN-03/04`) | 1184 | 0.0000 | 0.039/foot | World floor `Z = 0.000` |

## Part-by-Part Detail Verification Table

| Part | Detail | View | Reference | Compare image | Reference shows | Model shows | Result |
| --- | --- | --- | --- | --- | --- | --- | --- |
| P01_BaseBody | Full body silhouette & flat neck seam | front | ELN-04.png | `01_base_body/silhouette_overlay_v4.png` | 1.58m A-pose 45°, flat neck cut at z=1.325m, slim anime legs | IoU total 0.889 (hips 0.931, calves 0.909, upper 0.861), flat neck z=1.3253m | match |
| P01_BaseBody | Hands (5 fingers + thumb) | 3/4 close-up | ELN-04.png | `01_base_body/details_sheet_v4.png` | 5 distinct slender fingers, natural thumb angle | 5 sculpted separated fingers + natural thumb, smooth wrist seam | match |
| P01_BaseBody | Bare feet (5 toes + arch) | front/3/4 close-up | ELN-04.png | `01_base_body/details_sheet_v4.png` | Arched bare feet, 5 rounded toes resting flat | 5 separated sculpted toes, flat sole Z=0.000, smooth ankle seam | match |
| P02_Underwear | White camisole + U-scoop + straps | front/3/4/back | ELN-04.png | `02_underwear/front_underwear_sbs_v3.png` | Gentle flat-U scoop, thin vertical shoulder straps, hip hem | Smooth lofted U-scoop, 21-pt ray-hugged straps, zero clipping | match |
| P02_Underwear | White spats shorts | front/3/4/back | ELN-04.png | `02_underwear/front_underwear_sbs_v3.png` | Fitted mid-thigh white compression shorts (z=0.667..0.896m) | Clean horizontal leg hems, +3.2mm clearance, `qa_check` 0 errors/warnings | match |
| P03_Blouse | Collared white blouse + jabot + sleeves | front/3/4/back | ELN-06.png, ELN-02.png | `03_blouse/front_blouse_eln02_sbs_v2.png` | Pointed collar, twin chest jabot frills, 3 buttons, inverted-V hem, ruffled cuffs | Full yoke, 3 pearl buttons, 5-wave jabots, ruffled wrist cuffs, zero clipping | match |
| P03_Blouse | Gold-ochre neck bow ribbon | front/close-up | ELN-06.png, ELN-02.png | `03_blouse/angles_sheet_v2.png` | Wide puffy gold bow loops + center knot + 2 long chevron tails | Sculpted wide-lobed bow + 2 hanging chevron tails in Witch Gold `#C4A052` | match |
| P04_Skirt | Charcoal pleated mini skirt + purple piping + white lace | front/3/4/back | ELN-07.png, ELN-02.png | `04_skirt/front_skirt_eln02_sbs.png` | 16 crisp charcoal pleats, thin purple side waist piping, scalloped white lace hem | 16 knife pleats, lavender side piping, 32-arch white lace hem, `qa_check` pass | match |
| P05_Robe | Open-front witch robe + lining + collar + ruffle cuffs | front/3/4/back | ELN-08.png, ELN-02.png | `05_robe/front_robe_eln02_sbs_v2.png` | Dark charcoal flared high-low split tails, plum lining, scalloped collar, pleated lavender cuffs | Seamless upper back, double-sided plum lining, 7-petal collar, 11-pleat cuffs, split tails | match |
| P06_Boots | Brown leather ankle boots (`Boot_L`/`Boot_R`) | front/3/4/side | ELN-09.png, ELN-02.png | `06_boots/front_boots_eln02_sbs_v2.png` | Ankle-height brown leather boots, V-split folded cuffs, vamp seam, dark flat-heeled sole | Exact ankle height z=0.216m, V-split flared leather cuffs, arched vamp seam, `qa_check` pass | match |
| P07_Head_Eyes_Mouth | Anime head, chin, ears, blush & brows | front/3/4/side | ELN-03.png, ELN-05.png | `07_head_eyes_mouth/face_eln03_sbs_v2.png` | Soft-V anime chin, gentle cheek blush, petite nose, slender ash-silver brows | Matched face contour, procedural blush, delicate nose, clean neck mate Z=1.3253m | match |
| P07_Head_Eyes_Mouth | 3D eyeballs, violet irises, 3D eyelids & winged lashes | front/3/4/interior | ELN-05.png | `07_head_eyes_mouth/interior_eyes_mouth_v2.png` | Large luminous violet-indigo anime eyes with catchlights & winged lashes | Boolean almond sockets, fitted spheres (`R=39/37.5mm`), packed `T_Elaina_Iris`, open 3D lids | match |
| P07_Head_Eyes_Mouth | 3D interior mouth (cavity, gums, 8+8 teeth, tongue) | front/interior | ELN-05.png | `07_head_eyes_mouth/interior_eyes_mouth_v2.png` | Continuous gentle smile seam at rest, full interior mouth for visemes | 49 ripped lip verts + inner cuffs, inward-normal cavity, gums, 8+8 teeth, tongue, zero poke-through | match |
| P08_Hair | Ash-silver bangs, side curtains, braid, gold tie, back hair, ahoge | front/3/4/side/back | ELN-03.png, ELN-05.png, ELN-02.png | `08_hair/hair_eln03_sbs_v2.png`, `hair_angles_v2.png` | Broad ash-silver dome, central V-bang, woven left braid, gold tie, curling back hair, ahoge | 8,920-tri layered clumps, ears covered, tight 24-link braid, gold tie, inward-curling back tips, toggleable ahoge | match |
| P09_Accessories | Wide-brimmed notched witch hat, double ribbon & gold charm | front/3/4/back | ELN-10.png, ELN-02.png | `09_accessories/hat_upper_eln02_sbs_v4.png`, `full_angles_v4.png` | Wide notched brim with pink-lavender underside, crooked bent tip, double pink crown ribbon, hanging gold charm | `-15°` backward pitch revealing pink-lavender underside & crisp V-notch, ray-projected zero-bleed ribbons, flush crown, vertical gold charm | match |
| P09_Accessories | Ornate gold scroll-crescent witch brooch | front/close-up | ELN-10.png, ELN-02.png | `09_accessories/brooch_closeup_v3.png`, `hat_upper_eln02_sbs_v4.png` | Metallic gold C-crescent scroll with inner volute & finials pinned on left robe chest | Sculpted 760-tri metallic gold crescent + inner volute + finials pinned cleanly at `x=+0.078, z=1.156` clear of bow & hair tail | match |
| Materials_UV_Bake | Baked export-ready PBR textures & LOD0 tri budget | front/close-up | ELN-02.png, ELN-05.png | `10_materials_uv_bake/pbr_full_front_v2.png`, `pbr_face_closeup_v5.png` | Official Elaina hex palette, soft cheek blush, luminous violet iris, 28k–45k game LOD0 | 27 packed `T_Elaina_*.png` -> `Principled BSDF`, 2048² baked face blush, ~42.4k active tris, `qa_check` 0 errors | match |
| Rig_ShapeKeys_Anim | 108-bone humanoid + secondary rig, blink/gaze/visemes, walk & extreme pose | multi-frame sheets | ELN-02.png, ELN-05.png | `11_rig_shapekeys_anim/facial_viseme_sheet_v3.png`, `walk_cycle_sheet_v2.png`, `pose_stress_sheet_v2.png` | Full humanoid + physics chains, clean eye tracking/blink/visemes, clip-free walk & action poses | 108 bones (`0` weight issues), parallel eye tracking, full 3D blink, A/I/U/E/O visemes, 24 fps loop (`0.000` seam), clip-free extreme spell pose | match |
| QA_Export | Dual-assembly QA, 360° turnaround, 4-stage modular wardrobe, wireframe & GLB/FBX round-trip | 360° + modular + wireframe | ELN-02..10 | `12_final_showcase/turnaround_360.png`, `modular_wardrobe_layers.png`, `wireframe_topology.png`, `full_eln02_final_sbs.png` | Game-ready modular character matching all blueprint layers, clean topology, verified GLB/FBX | Both QA assemblies PASS (0 errors), GLB 2.88 MB (35 meshes/104 joints/13 morphs/3 anims), FBX 9.33 MB (1.0× scale, 108 bones), 9 modular GLBs verified | match |
