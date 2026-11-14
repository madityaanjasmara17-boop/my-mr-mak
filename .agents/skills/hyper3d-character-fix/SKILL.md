---
name: hyper3d-character-fix
description: Mandatory whenever an AI-generated character (Hyper3D/Rodin, Hunyuan, any image-to-3D) is opened in Blender to be repaired, even when the user only says "perbaiki modelnya", "pinggangnya bolong", "tangannya aneh", "tekstur rusak/ketimpa", "bawah rok jelek", "tambah dalaman", "buat mulut dan gigi", "mata bisa gerak", "deket matanya aneh". Gives the fix order and the tested recipes from the Elaina repair (2026-11-13/14) - select parts by texture colour because AI meshes are thousands of loose pieces, remove garments hidden inside others, fill an empty torso with a lofted body and a real top, underwear from the hip surface, per-pixel texture painting by world position, one skin tone, mouth rip + cavity + teeth + jaw + visemes, eyes cut with an almond boolean (never by deleting faces) with fitted eyeballs, eyelids, eye bones and blink - plus the mistakes that cost rounds. Helpers in scripts/fixkit.py.
---

# Repair an AI-made character in Blender

Hyper3D gives a good silhouette and a broken inside: no body under the coat,
shirt sleeves poking out of the cuffs, a face with painted eyes and a painted
mouth, texture smears under the skirt. This skill is the order and the methods
that worked on the Elaina model, and the ones that failed so you skip them.
It runs inside the route of
[hyper3d-blender-studio-router](../hyper3d-blender-studio-router/SKILL.md)
(stages C6-C8 and ✔4) and ends with
[blender-asset-qa](../blender-asset-qa/SKILL.md).

Load the helpers once per Blender session (they stay in
`bpy.app.driver_namespace["fix"]` for later calls):

```python
exec(open(r"<repo>/.agents/skills/hyper3d-character-fix/scripts/fixkit.py").read())
F = bpy.app.driver_namespace["fix"]      # in every later call
```

## 0. Before touching anything

1. **Save an untouched copy** (`<name>_00_before_fix.blend`) and work in a
   second file (`<name>_fixed.blend`). A broken mesh is restored from the copy
   with `bpy.data.libraries.load(..., link=False)` (`F["restore_mesh"]`), not
   by undoing by hand. This saved the mouth once.
2. **Check free disk space.** Blender writes renders to its temp folder; with
   drive C: full, set `Preferences > File Paths > Temporary Files` to a folder on
   the project drive (`assets/blender/tmp`). Say so to the user; never delete
   their files to make room.
3. **Save often and before heavy operations** (boolean, voxel remesh, big
   bmesh loops). The Blender MCP connection can drop (`WinError 10054`) and
   everything since the last save is gone. Pack edited images
   (`F["save_all"]()`) before each save, or texture paint is lost.
4. **Render a review sheet after every step** with `F["sheet"]` (orthographic,
   several directions side by side, `show=`/`hide=` parts) and look at it before
   the next step. Hide hair to see the torso, show only one part to see what it
   really contains. Every finding below came from such a sheet.
5. Try destructive edits **on a copy of the object first** (`obj.copy()` +
   `data.copy()`, render, then apply to the real one).

## 1. Read the model: it is not split the way it looks

* Each Hyper3D part (`root.0` ... `root.11`) is a soup: the coat mesh had
  **28,901 loose pieces** and the head ~40 % duplicate vertices. Splitting by
  connectivity (`Separate > Loose`) is useless.
* **Select by texture colour + position instead.** `F["face_data"](obj)`
  samples the diffuse texture at each face's UV centre and returns the colour
  and the face centre. Masks like `white = (max>0.55) & (sat<0.2)` plus a
  position test (distance to a bone line, height band) pick a shirt, a ribbon,
  a lining. Split a mask into its own object with `F["split_faces"]`.
* Read the armature first (`F["bone_heads"]`): bone heads/tails give the arm
  line, neck height and hips that every later test uses.
* **Rename parts** right away (`Hand_L`, `Cloak`, `Hair`, `Head`, `Legs`,
  `Skirt`, `Boot_L`, rig `<Name>_Rig`) and their materials `M_<part>`.
  Side = the character's side (+X is her left when she faces -Y).

## 2. Fix order

Do them in this order: later steps depend on earlier ones, and the eye boolean
deletes shape keys (§7), so the mouth keys come after it.

| # | Problem seen | Cause found | Fix (section) |
| --- | --- | --- | --- |
| 1 | Shirt sleeve tube sticks out of the coat cuff, hand floats in it | an inner garment layer modeled inside the outer one | delete the hidden layer by colour + distance to the arm line (§3) |
| 2 | Waist looks empty / see-through | no body at all inside the coat; the shirt was only a thin front panel | lofted `Body` + real `Top`, old panel removed (§4) |
| 3 | No underwear, crotch shows legs' cut top | not generated | `Underwear` traced from the hip surface (§5) |
| 4 | Under the skirt: white smears, blotch, ragged hem | AI texture baked garbage on inner faces | paint per pixel by world position, flatten normal map (§6) |
| 5 | Face yellow-white, body pink, hands orange; hair flat white | each part got its own palette | one skin tone, hair tint, bow clean (§6) |
| 6 | Painted eyes, user wants moving eyes | eyes are texture on the face | almond boolean cut, fitted eyeballs, eyelids, bones (§7) |
| 7 | Painted mouth, no teeth | mouth is a texture line | rip, inner walls, cavity, teeth, tongue, jaw, visemes (§8) |
| 8 | Face bends when the head turns | head verts half weighted to `Neck` | Head/Jaw weights rebuilt, Neck only at the neck base (§8.4) |
| 9 | Hair bits stuck on coat back/shoulders, white spikes at the collar | AI leftovers | delete by colour above a height; paint lining that shows through new holes the outside colour (§6.4) |

## 3. Remove a garment hidden inside another

Arm line from the shoulder to the wrist (`a`, `b`). For each face: `t` = position
along the line, `perp` = distance from it (`F["tube_coords"]`).

* First try `perp < 0.062` alone **cut the top of the coat sleeve away** - the
  outer sleeve lies that close above the arm.
* What worked: `inr & (perp<0.068) & whiteish` **or** `inr & (perp<0.03)`, with
  `inr = (t > 0.12) & (t < L+0.1)` (skip the shoulder). Colour decides; the
  small radius only takes what is deep inside.
* A hole in the lining left by this is fine when a new arm fills it.

## 4. Fill an empty torso

1. **Measure the neighbours** before building (`F["slice_extent"]`): the top
   of the legs, the skirt waistband at several heights, the chin profile (front
   `y` per `z` on the centre line), the hand wrist (the Hyper3D hands taper to a
   point at the wrist), the old shirt front.
2. **Body**: loft super-ellipse rings along a Catmull-Rom spine
   (`F["build_loft"]`, sections `(z, halfwidth, y_front, y_back, exponent,
   tilt)`). Exponent 2.2-2.6 gives a soft box chest. Arms are rings around the
   arm line, ending **1.5 cm inside the hand** so the join is hidden, capped.
3. **Top** (turtleneck here): same loft from the skirt waistband to under the
   chin. The collar ring is **tilted** (low at the front under the chin, higher
   at the back: `tilt` 0.03-0.04) so it does not cut the jaw. Its UVs go
   around (u) and along (v); a wave texture on u gives knit ribs. Solidify
   3 mm inward. Make the Body section 9 mm smaller than the Top section
   everywhere they overlap (`inset`) so skin never pokes through.
4. Remove the old flat shirt front by colour **only inside the chest panel**
   (`|x|<0.135`, below the collar): a wider mask also grabbed hair-like
   fragments. Keep accessories (the ribbon) as their own object.
5. **Weights** with `F["auto_weights"]` (inverse distance to bone segments,
   power 6, top 3 bones, left bones blocked on the right side and back).
   Armature modifier first in the stack. Then a **pose test**: arms down 55°,
   elbows 40°, spine 10°, head turn 20°, one leg up 30° (`F["rot_world"]`),
   render, reset the pose.

## 5. Underwear from the hip surface

Taking strips of the leg and body faces and pushing them out gave torn,
fringed edges. What worked:

1. Voxel-remesh the legs (4 mm), join them with a closed loft of the hips,
   voxel-remesh the union (3 mm) - one clean surface.
2. Bisect to the band you want (here z 0.952-1.105), delete the flat cut caps,
   push every vertex out 3 mm along its normal.
3. Smooth the inside 12×, then a Shrinkwrap *Outside* (offset 2.5 mm) to the
   remeshed legs, applied - nothing sinks into the thigh.
4. Weights: nearest point on the legs mesh (BVH), keep only
   `Hips/LeftUpLeg/RightUpLeg`, blend to `Hips` above z 1.0 (skirt bones in the
   legs' weights would drag the shorts). Solidify 1.5 mm. Black, roughness 0.8,
   unless the user wants another colour.

## 6. Texture repair

**Back up every image before painting it** (`F["backup_image"]` keeps an
`<name>_orig` packed copy). Atlases are shared by all parts, so a mask must be
limited by the part's own UV island (`F["uv_mask"]`) or by its faces.

1. **Paint per pixel, by world position, not per face.** Filling whole faces
   with one colour gave a jagged trim edge. `F["raster_fn"]` gives each texel
   its 3D position, so a function like "trim colour below hem+15.9 mm, lining
   colour above, 2 mm blend" draws a straight band. Inner faces = normal points
   toward the skirt axis.
2. **A blotch that keeps showing** after recolouring is in the normal map:
   paint the normal map flat there (`(0.5, 0.5, 1.0)`) and match the colour to
   the median of the cloth beside it. Find its real height with a ray cast or
   a close render; the first guess was 8 cm off.
3. **One skin tone** for face, hands, body, legs: peach `(0.96, 0.78, 0.68)`.
   Recolour the face texels that are bright, low-saturation and yellowish
   (`F["recolor_skin"]`), keep shading with `sqrt(luminance / reference)`.
   The first pass at `(0.90, 0.66, 0.55)` with linear luminance was too dark and
   orange - judge it next to the legs in a full-body render. Put the legs on the
   same skin material; that also removed a dark seam line and red smears.
4. **Holes from deleting leftovers** show the red lining behind: paint those
   lining texels the outside colour in that area (`raster_fn` with a "red →
   black" function). Hair hides most of it, but check without hair.
5. **Hair tint**: low-saturation bright texels inside the hair UVs →
   `(0.80, 0.80, 0.845) * (lum/0.93)^1.3`. `(0.70, 0.70, 0.77)` read lavender and
   dark. Bow: split by redness into a clean red and near-black.
6. **The face looked "ketimpa" (overlaid, dirty)** to the user: the AI face
   texture carries painted shading, an old mouth and a noisy normal map. Repaint
   all warm face texels to the flat skin (keep dark texels `mean<0.30` = brows
   and lashes, keep the mouth line), add a faint cheek blush, and **flatten the
   normal map over the face**. Do this before cutting eyes or mouth.

## 7. Eyes that move

### What failed (do not repeat)

* Deleting the faces inside an ellipse around each painted eye: the face mesh
  is coarse and full of duplicates, so the rim came out **ragged and
  spiky**, the socket walls behind it showed, and painting those walls grey
  gave a **grey band around the eyes** - the user called it weird. Smoothing
  the rim, median-filtering its depth and hole-filling + re-cutting did not
  save it.
* An eyeball placed by eye (sphere 32 mm, front at the face) sat far behind
  parts of the rim: the rim is not flat - its depth varied 25 mm around the eye.
* Eyelid close angle from all boundary verts near the eye: fringe-hair edges
  were counted, giving 102-132° instead of ~80°.

### What works

1. `obj.shape_key_clear()` first - a Boolean cannot be applied to a mesh with
   shape keys. (Re-add mouth keys afterwards, or do §7 before §8.)
2. **Almond cutter** per eye (`F["almond_cutter"]`): an extruded outline,
   width `A` 29.5 mm half, top `BT` 15.8 mm with `(1-u²)^0.55`, bottom
   `BB` 13 mm with `(1-u²)^0.8`, slight tilt `(1-0.10u)`. Boolean
   **Difference, Exact solver**, applied (`F["cut_eyes"]`). This gives a clean
   continuous rim in one step.
3. **Measure the rim depth** every 30° around the almond (ray cast from the
   front) and fit the eyeball to it (`F["fit_eye_sphere"]`): search centre and
   radius so every rim point is ≥1.5 mm outside the sphere with the smallest
   mean gap. Result here R 38-42 mm, axis tilted ~11° outward and down.
4. **Rim walls**: extrude the boundary twice - 0.9 mm toward the eye centre (a
   lip, dark lash material on the upper half) then onto the sphere at R+2.2 mm
   (darker skin `M_EyeRimTop` on top, `M_EyeRim` below). No grey.
5. **Eyeball** UV sphere along the fitted axis, UVs projected front-on; iris
   texture `T_Eye` drawn with numpy (red, darker top, radial streaks, lower
   glow, pupil, two highlights). Make the iris large enough to touch the
   upper lid, as anime eyes do.
6. **Eyelids**: a shell of the eyeball sphere at R+1.2 mm, its lower edge 2.5°
   above the top of the rim, wider than the almond (azimuth range of the rim
   + 12°), first two rows lash material, a 1.6 mm inner lip. Skin-coloured
   material slightly darker than the face (`(0.84,0.60,0.52)`).
7. **Bones** (`F["eye_bones"]`): `Eye_L/R` and `Eyelid_L/R` at the sphere
   centre along the eye axis, roll aligned to world up; `Eye_Target` 0.55 m in
   front with children `Eye_Target_L/R`; Damped Track (Track Y) from each eye
   to its target. Eyes and lids weighted 100 % to their bone.
8. **Blink**: rig props `blink`, `blink_L`, `blink_R` (0-1). Driver on the lid
   bone X rotation `-angle*max(blink, blink_L)`, where angle = (lid edge
   elevation - lower rim elevation) - 4.5°, measured from the almond rim, not
   from boundary verts. Check the sign: the bone's local X pointed along world
   -X here, so closing was negative.
9. Check: open, half, closed, look left/up, from front and both 3/4 sides.

## 8. Mouth, teeth and jaw

1. `remove_doubles` (0.05 mm) on the head first - 11,336 duplicates here.
2. Subdivide the faces around the mouth twice, triangulate, **bisect at the lip
   height** `Z0`, snap the cut verts to `Z0`.
3. **Rip by hand** (`F["rip_lip"]`): for each cut vertex inside the mouth width,
   create a duplicate and rebuild the faces below it with the duplicate (keep
   their UVs). `bmesh.ops.split_edges` on the cut edges split both sides and
   gave a torn, toothed opening - do not use it. The corners stay joined.
4. Extrude the upper and lower boundary 8-12 mm into the head (less at the
   corners: `1-0.7u²`) with an inner-mouth material = lip walls.
5. **Jaw**: bone from under the ear to the chin, parent `Head`. Lower-lip
   weight follows an ellipse `wl = sqrt(1-(dx/HW)²)` so the corners do not tear;
   below the lip it rises to 1 over 9 mm, outside the mouth width it fades over
   `3.5 mm + 0.5·lateral`, limited to the jaw area. The upper lip and its wall
   are 0. **Check stretched edges** after a 14° jaw open (`F["stretched_edges"]`
   - edges longer than 3× their rest length): 283 here before the fix.
6. **Rebuild the head's Head/Neck split**: `Neck` only below the chin line
   (z < ~1.50), Head + Jaw above. The AI rig had the whole face half on `Neck`.
7. `Mouth_Cavity` (back half of an ellipsoid, inward normals, weight blends to
   Jaw below the lip), `Teeth_Upper` (Head), `Teeth_Lower` and `Tongue` (Jaw),
   all parented to the rig with an Armature modifier. Teeth: an arc strip
   ±34°, 1.8 mm thick, upper just behind the upper lip.
8. Shape keys on the head with Gaussian falloffs at the corners:
   `Mouth_Smile`, `Mouth_Frown`, `Mouth_Wide`, `Mouth_Pucker`,
   `Mouth_UpperLipUp`. Rig props `mouth_open`, `vis_A/I/U/E/O`, `smile`,
   `frown` (0-1) with drivers: jaw =
   `0.3142*min(1, max(mouth_open, 0.9A, 0.25I, 0.2U, 0.45E, 0.7O))`, Wide =
   `0.2A+0.8I+0.6E`, Pucker = `U+0.6O`, UpperLipUp = `0.5A+0.6I+0.5E`.
9. Render the viseme sheet (rest, A, I, U / E, O, smile, frown) close up.

## 9. Done means

* Turnaround (front, side, back) beside the reference, a posed render with an
  expression, the viseme sheet, blink and look renders - all looked at.
* Rig props listed for the user, file saved with images packed, the untouched
  backup still there, the execution log and plan updated.
* Say plainly what is still wrong (here: skirt tears on a high leg lift from
  the original skirt weights; no export yet).

## Helpers in `scripts/fixkit.py`

Review and safety: `sheet`, `save_all`, `backup_image`, `restore_mesh`.
Sampling and painting: `diffuse_image`, `face_data`, `colour_masks`,
`tri_data`, `load_px`/`save_px`, `raster`, `raster_fn`, `uv_mask`,
`recolor_skin`. Mesh: `split_faces`, `delete_faces`, `tube_coords`,
`slice_extent`, `bone_heads`, `catmull`, `ring_t`, `build_loft`, `tube_arm`.
Rig: `auto_weights`, `rot_world`, `reset_pose`, `stretched_edges`,
`add_prop`, `prop_driver`. Mouth: `rip_lip`, `jaw_weight`. Eyes:
`almond_outline`, `almond_cutter`, `cut_eyes`, `rim_depths`,
`fit_eye_sphere`, `eye_frame`, `rim_walls`, `eye_bones`. Each has a docstring
with its units (metres, character facing -Y, +X = her left).

The helpers were assembled from the code run during the Elaina repair; the
script as a whole has not been run in one go yet. On its first use, load it,
run `sheet` once, and fix anything that breaks here in the skill.
