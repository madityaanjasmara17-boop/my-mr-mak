# Karakter 3D Uji Charakuru Hyper3D · Execution plan

Trial of the Charakuru workflow (without Tripo) on Hyper3D Extreme High for the
user's anime girl illustration (`visuals/ref/source.webp`). Route table:

- girl character · Hyper3D → Blender · organic, hair and dress folds; head and body generated apart (Charakuru), rigged in Hyper3D, fixed, mouth/teeth/jaw and eyes added in Blender
- teeth, tongue, mouth cavity, eyeballs · Blender · small exact parts AI 3D cannot make inside a closed face

## Phase 1 · Design
- [x] GDD (character asset brief)
- [x] Visuals for every model (`visuals.html`)
- [x] Map blueprint (not a map: turntable/review stage only)

## Phase 2 · Images (Charakuru C1–C2, Google Flow)
- [x] Head with hair, front, neutral, mouth closed
- [x] Body T-pose without head, front, gap between the boots
- [x] Head left / right / back; body left / back (body right mirrored from left: Flow drew the arm forward)
- [x] Full-body front / right / back for proportions
- [x] ✔1 image check

## Phase 3 · Hyper3D (C3, Extreme High)
- [ ] Head generation, 4 views, Extreme High
- [ ] Body generation, 4 views, Extreme High
- [ ] ✔2 candidate check, confirm, textures (PBR temp 7, highest res, Face Restore, De-Light)
- [ ] Downloads saved `3d/head.glb`, `3d/body.glb`

## Phase 4 · Assemble and rig (C4–C5)
- [ ] Assemble head on body in Blender, proportions vs full-body views (✔3)
- [ ] Rig whole body and clothing in Hyper3D (Skeleton), export FBX
- [ ] Import FBX into Blender

## Phase 5 · Repair and face (C6–C8)
- [ ] Find and fix broken texture and mesh
- [ ] Weights and clothing checked in stress poses; skirt/hair chains
- [ ] Mouth slit, cavity, upper and lower teeth, tongue, jaw bone
- [ ] Eyeballs on eye bones with a look target, blink

## Phase 6 · Verify (✔4–✔5)
- [ ] Test action: jaw, eyes, blink, arms, steps — rendered front and side
- [ ] Export FBX + GLB, re-import check
