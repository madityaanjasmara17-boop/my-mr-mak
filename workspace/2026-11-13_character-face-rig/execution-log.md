# Execution log — character fix, face rig, purple eyes

## 2026-11-13 — character fixed and face rigged

**Files**
- `character_rigged.blend`: the result (textures packed).
- `character_before_fix.blend`: the scene exactly as it was before any change.
- `textures/T_Face_Diffuse_sharp.png`, `textures/T_Body_Diffuse_sharp.png`, `textures/T_Iris_Purple.png`
- `renders/`: the check renders listed below.

**What was done**
1. **Mesh welding:** all 12 parts were split along their UV seams (glTF import). They were welded with merge by distance, so every part is closed again.
2. **Cut body parts**
   - Hands: the tapered stub at the wrist was removed. A forearm now runs from each hand up into the sleeve, so bending the wrist no longer opens a gap (`forearm.png`).
   - Waist: the flat cut at the top of the legs had a pit and a red seam. It now continues as a hip and lower torso that sits under the skirt, and the pit and seam are gone (`torso2.png`).
3. **Weights stuck to the wrong parts**
   - Hair, front lock and back tuft followed the shoulders, arms, robe and skirt bones. They now follow only Head, Neck and Spine2.
   - The left side of the skirt followed the RightRobe bone.
   - The inner thighs followed the opposite leg.
   - Each boot followed the opposite leg.
   - The coat flaps and shoulders followed bones on the other side.
   - All meshes are limited to 4 influences and normalized.
4. **Right hand bones:** the right wrist was 6 cm too far in and the thumb bones of both hands ran along the index finger. Both hands were moved to fit the mesh, and every finger was weighted again one segment at a time. A fist now closes cleanly (`fist2.png`).
5. **Eyes:** eye openings were cut along the lash line, and eye whites plus purple irises were added on a sphere behind the face.
   - Bones: `LeftEye`/`RightEye` (Damped Track to `EyeTarget`), `Left/RightEyeLidUpper` and `Left/RightEyeLidLower`.
   - Checks: `eyes2.png`, `eye_tests2.png`, `blink3.png`.
6. **Mouth:** the painted mouth line was opened into a slit and the lips got thickness. Added a mouth cavity, upper and lower teeth and a tongue.
   - Bones: `Jaw`, `UpperLip`, `LowerLip`, `Left/RightMouthCorner`, `Tongue`, `Tongue1`.
   - Checks: `mouth2.png`, `mouth3.png`.
7. **Sharpening:** unsharp mask on the face texture (0.85) and on the body atlas (0.45) (`sharp_cmp.png`).

**How it was checked**
- Stress poses: arms up and down, wrist bends, a fist, bending forward, a twist, a kick and a side bend.
- Frames 0, 60, 120 and 180 of the original animation `human_000093` (`final_anim.png`).
- Weight audit: every mesh has at most 4 influences and no unweighted vertices.

**Pose values (local X rotation, degrees)**

| Pose | Bone settings |
| --- | --- |
| Blink | EyeLidUpper −11, EyeLidLower +6 |
| Half-closed | EyeLidUpper −6, EyeLidLower +3 |
| Mouth open | Jaw −6 (small) to −14 (wide) |
| Smile | MouthCorner moved up 5 mm and out 3 mm |
| "O" | Jaw −9 and corners moved 8 mm inward |
| Look around | Move `EyeTarget` |

**Known limits**
- Arms and the upper torso are still hollow inside the coat. They are never visible.
- When a closed eye is seen up close, the inner corners show a small lash tick.
- The edge of the lower lip is slightly uneven when the mouth is wide open.

**Next:** keyframe the face poses and lip-sync if needed. Export to the target engine.
