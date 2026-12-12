# Gadis Rambut Perak Turnaround · Execution plan

Tick an item (`- [x]`) only after it works and is checked.

Scope (user, 2026-11-14): front, side and back views of the supplied character and the supplied hooded coat; added mid-task: the boots separated, also in three angles. No 3D model, game or map was asked for.

Route: images only → Google Flow (Nano Banana 2.1) in AdFree Browser. No 3D route needed yet.

## Phase 1 · Setup
- [x] Card created, references saved to `visuals/ref/character.jpg` and `visuals/ref/coat.jpg`
- [x] Prompts written as one numbered batch (9 items) → `visuals/prompts-batch1.txt`

## Phase 2 · Images (Google Flow)
- [x] Character: front, side, back
- [x] Coat (empty): front, side, back
- [x] Boots separated: front, side, back
- [x] Every image checked beside the reference (colours, ribbon side, wing ornaments, emblems, pose); failures regenerated

## Phase 3 · Delivery
- [x] Saved in `visuals/character/`, `visuals/coat/`, `visuals/boots/`
- [x] visuals.html shows all nine with prompts
- [x] Execution log updated, result reported

## Phase 4 · Without boots (added 2026-11-14)
- [x] Character front, side, back without boots → visuals/no-boots/ (two refused prompts, third wording accepted)

## Phase 5 · 3D (added 2026-11-14)
- [x] Character (no boots) in Hyper3D Extreme-High → 3d/character-*.glb
- [x] Coat in Hyper3D High → 3d/coat-*.glb
- [x] Boots in Hyper3D High → 3d/boots-*.glb
- [x] Blender: fit coat and boots on the character, check beside the views, fix → 3d/gadis_assembled.blend
- [x] Rig in Blender (user’s choice): body, jaw, eyes, eyelids, face controls → 3d/gadis_fixed.blend
- [x] Smaller coat, clean face texture, movable eyes, mouth inside (teeth, tongue, cavity)
- [ ] Finger bones, hair and skirt chains
- [ ] Export (FBX/GLB) when a target engine is chosen

## Phase 6 · New model `3d/Untitled.blend` (added 2026-11-19)
Scope (user, 2026-11-19): polish this model, especially the parts in the two
screenshots, find the other faults, and add mouth, teeth and eyes so it can be
animated. Reference: `inbox/attachments/2026-11-18/image-155150-af4cf5fa.png`
(bottom view) and `image-155154-a671136d.png` (shoulder), plus the supplied
front reference of the same character.
- [x] Untouched copy `3d/Untitled_00_before_fix.blend`, inventory and review sheets
- [ ] Feet: flat paddle soles, no arch, toe grooves too shallow, blotchy red sole
- [ ] Crotch and underwear: triangle fins under the panty, hard crotch fold
- [ ] Shoulder/armpit: seam and crease where the arm meets the torso
- [ ] Bra: open hole on the armpit side, top edge cuts straight across the breast
- [ ] Face: cheek and jaw texture smudges, hard forehead seam, faceted jaw
- [ ] Neck: two loose spikes at the collar line
- [ ] Broken `Mouth_Cavity` / `Teeth_*` / `Tongue` poking through the lips — remove and rebuild
- [ ] Real eyes: almond cut, fitted eyeballs, lids, rim walls
- [ ] Real mouth: lip rip, inner walls, cavity, teeth, tongue, jaw bone
- [ ] Rig for animation: body, head, jaw, eyes, eyelids, shape keys, props
- [ ] Review sheets, QA pass, execution log
