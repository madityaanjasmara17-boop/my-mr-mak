# Karakter 3D Uji Charakuru Hyper3D · Execution log

Newest entry first.

## 2026-11-14 — Stopped by the user
- The user replaced the Charakuru workflow with a new rule (photo → base with only shirt and trousers + every worn item as separate Hyper3D generations from front/side/back views → fitted in Blender) and said not to continue this trial. Work stopped here; files are left as they were (`3d/karakter_final.blend`, `.fbx`, `.glb`). The final re-import check was not finished.

## 2026-11-14 01:30 — Hyper3D head + body generated (C3, ✔2)
- Hyper3D web (AdFree Browser), Image to 3D, Gen-2.5 **Extreme-High**, multi-view (head: 4 head views; body: front, left, right, back).
- Presets stayed "Micro / Creative" (the Faithful choice in the Presets dialog did not stick on the web; noted for the skill). Direction left "Unknown": the direction tooltip example is ambiguous and a wrong direction is worse than none.
- Mesh: **Best Quality Tri 1M** per part instead of Clean Topology Quad, because the web's Quad limit is 10K faces — too few for hair strands. Not 2M: head + body would be ~4M tris for the Hyper3D rig upload and Blender edits.
- Texture: High + **8K, Face Restore, De-Light, PBR Temperature 7** (12K Beta was offered but drops Face Restore).
- ✔2: head — face, bangs, long hair, star ornament, earrings present; bust/shoulders came along (trimmed in Blender). Body — T-pose, corset dress, layered skirt, gloves with armour, boots, legs apart. Sheer overskirt became solid (expected for AI 3D).
- Next: download GLBs, assemble in Blender.

## 2026-11-14 01:20 — Images (C1, C2, ✔1)
- Google Flow (Nano Banana 2.1), two numbered batch messages, source.webp + approved fronts attached.
- Saved: `visuals/head/{front,left,right,back}.jpg`, `visuals/body/{front,left,back}.jpg`, `visuals/body/right.png` (mirror of left), `visuals/fullbody/{front,right,back}.jpg`.
- ✔1: head straight, neutral, mouth closed; left view shows the star ornament on her left, right view none — correct. Body T-pose, no head, gap between boots. Flow's body right view drew the arm pointing forward (`body/right-rejected-arm-forward.jpg`), so the right view is the mirrored left view (the outfit is symmetric). Small dark collar under the chin in the head front — cut in Blender.
- Designed (not in the source): skirt, stockings, boots, back of the dress.

## 2026-11-14 01:10 — Start
- Workflow: Charakuru kit (local copy `../Charakuru/kit/…`) without Tripo, written into `hyper3d-blender-studio-router` and the global `hyper3d` skill.
- Card and folders created; source illustration copied to `visuals/ref/source.webp`.
