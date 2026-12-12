---
name: blender-eyes-mouth
description: Mandatory whenever a non-Roblox character in Blender needs real 3D eyes or a mouth with its insides instead of painted ones - "buat mata 3D", "bikin mata", "matanya masih nempel di tekstur", "bola mata", "iris", "pupil", "mata bisa gerak", "bikin mulut", "mulut 3D", "gigi", "gusi", "lidah", "rongga mulut", "isi dalam mulut". Builds the almond eye openings by Boolean, measured and fitted eyeballs with iris, pupil, catchlights and lids, eye bones and blink, then the lip rip, mouth cavity, gums, teeth, tongue, throat, jaw and viseme drivers. Every number is measured from the head and every stage is checked in close-up renders. Uses the local `fixkit.py` and `facekit.py` helpers. (For Roblox NPCs, never use Blender — use `roblox-npc-only` inside Roblox Studio.)
card-type: game, animation
---

# 3D eyes and a mouth, with the inside

An eye and a mouth are not details painted on a face: they are two holes that
show what is behind them. A hole without an eyeball shows the inside of the
head, and a mouth without a cavity shows the back faces of the lips. This skill
builds the geometry in both, in this order, and rigs it.

Everything here runs in the Blender the user already has open, through the live
MCP tools (`execute_blender_code`, `get_screenshot_of_window_as_image`), exactly
as `AGENTS.md` requires: never `*_for_cli`, never `blender -b`, never a
terminal. One step per MCP call; look at the viewport after every change.

## 0. Load the helpers and protect the file

```python
exec(open(r"<repo>/.agents/skills/blender-eyes-mouth/scripts/fixkit.py").read())
exec(open(r"<repo>/.agents/skills/blender-eyes-mouth/scripts/facekit.py").read())
F = bpy.app.driver_namespace["fix"]       # cuts, weights, rig, review sheets
K = bpy.app.driver_namespace["facekit"]   # eyeball, iris, cavity, teeth, gums, tongue
```

`fixkit` is the proven set from the Elaina repair: the almond cutter, the eye
fit, the lip rip, the jaw weights and the driver props. `facekit` is the inside
of the eye and the mouth. Both talk in metres, Z up, the character facing -Y,
+X = the character's left (the `blender-mcp-character` contract).

Save an untouched copy before the first cut (`<name>_00_before_face.blend`) and
work in `<name>_face.blend`. A Boolean cannot be undone by hand on a mesh with
duplicate vertices; restore from the copy with `F["restore_mesh"]`, not by
undoing 40 operations.

**Order matters.** `F["cut_eyes"]` clears the head's shape keys, so the eye cut
comes **before** any mouth shape key is made. If the head already carries mouth
keys, save the key values, cut the eyes, then rebuild the keys (§3.10).

## 1. Measure the head before building anything

The numbers below are what the Elaina head (1.6 m character) measured. They are
a record, not defaults: take each one from the reference and the head mesh in
front of you and write it in the part file. Building an eye by eye is the single
most common cause of a floating eyeball.

| Measure | Take it from | Elaina |
| --- | --- | --- |
| Eye line `Z_eye` | front reference, centre of the pupil | — |
| Eye centres `X_L/X_R` | front reference; iris centre to centre = 0.70 × head height | — |
| Almond half-width `A` | inner corner to outer corner / 2 | 29.5 mm |
| Opening top `BT` | lash line above the pupil centre | 15.8 mm |
| Opening bottom `BB` | lower lid below the pupil centre | 13.0 mm |
| Iris diameter | front reference; anime iris ≈ 0.265 × head height | — |
| Mouth half-width `HW` | mouth corner to corner / 2 | — |
| Lip seam `Z0` | rest face, the line the lips meet on | — |
| Jaw hinge | side reference, just under the ear | — |
| Cavity depth | 0.8–1.0 × mouth width, never deeper than the jaw hinge | 25–35 mm |

The almond outline uses `A`, `BT`, `BB` with a softer bottom curve
(`(1-u²)^0.55` on top, `(1-u²)^0.8` below, a slight `(1-0.10u)` tilt), so the
upper lid sits higher than the lower lid drops. That asymmetry is what makes it
read as an eye and not an oval.

## 2. Eyes

**Pick the eye style from the reference before building.** There are two, and the
helpers for each are different:

| Reference shows | Style | Build with |
| --- | --- | --- |
| A round eyeball inside an almond socket | realistic / anime sphere | §2A |
| A WIDE, FLAT, faceted eye on the face (a plate, not a ball), iris as a cut gem | stylized flat | §2B |

### 2A. Sphere eyes (realistic and anime)

1. **Cut the opening, never delete faces.** `F["cut_eyes"](head, {"L": (XL, ZL), "R": (XR, ZR)}, y_front=face_y - 0.02, y_back=face_y + 0.04)`. It builds one closed prism per almond outline that must span the face from in front of it to inside the head, then applies a **Boolean Difference, Exact solver**. Deleting faces in an ellipse around the painted eye gives a ragged, spiky rim with the socket walls showing; that was tried and rejected.
2. **Measure the rim, then fit the eyeball.** Ray-cast the new rim every 30° with `F["rim_depths"]` (densify to ≥36 points), then `F["fit_eye_sphere"](rim, clearance=0.0015)`: search centre and radius so every rim point is at least 1.5 mm outside the sphere with the smallest mean gap. On Elaina this gave **R 38–42 mm** and an axis tilted about 11° outward and down. The rim is not flat (its depth varied 25 mm around one eye), so a sphere placed by sight sits behind part of the rim and pokes through another part.
3. **Close the rim with walls.** `F["rim_walls"](head, eyes, frames, lash_mat, rim_mat, top_mat)` extrudes the boundary twice: 0.9 mm toward the eye centre (a lip, lash material on the upper half), then onto the sphere at `R + 2.2 mm` (darker skin on top, rim skin below). Painting these walls grey is what produced the grey band the user called weird; give them skin and lash materials.
4. **Eyeball and iris.** `K["eye_ball"]("Eye_L", centre, axis, R)` builds the sclera sphere, its pole along the fitted axis. `K["iris_texture"]` draws the iris with numpy (dark rim, radial streaks, darker top, lighter lower glow, pupil, two catchlights), `K["iris_material"]` puts it on a material, `K["iris_dome"]` puts it on a shallow cap sitting 0.4 mm proud of the sclera with planar UVs. Size the dome from the **fitted sphere**, not from the opening, so the iris never shows a dark band where the lid crosses it; an anime iris is large enough to touch the upper lid. Pupil ≈ 0.34 of the iris. The texture packs itself into the .blend (set the colour space before the pixels; doing it after clears the buffer and renders a black iris).
5. **Lids.** A shell of the same sphere at `R + 1.2 mm`, its lower edge **2.5° above the top of the rim**, wider than the almond by 12° of azimuth, the first two rows in lash material and a 1.6 mm inner lip; skin slightly darker than the face (0.84, 0.60, 0.52). Lashes from the reference in clusters along that edge, never one solid block.
6. **Bones and blink.** `F["eye_bones"](arm, frames, parent="Head", target_dist=0.55)` makes `Eye_L/R`, `Eyelid_L/R`, `Eye_Target` and a Damped Track (Track Y) from each eye to its target. Weight each eyeball and lid 100% to its bone. The blink angle is measured from the rim, not from boundary vertices: **lid edge elevation − lower rim elevation − 4.5°**. On the 2026-11-13 rig the values were upper lid −11°, lower lid +6°; check the sign, because the bone's local X can point along world −X.
7. **Realistic heads only:** `K["cornea_cap"]` adds a clear shell over the iris. For an anime/stylised head skip it; the glossy sclera plus the catchlights already read as an eye and the cap only adds glass artifacts.

### 2B. Flat faceted eyes (plate, not a ball)

For a stylized head whose reference eye is a wide flat shape with a gem iris. This
is the style where a sphere is simply wrong, and where every layer must follow
the face's curvature.

1. **Measure the painted eye on the face**, not on the old render: a ray cast
   along the eye row gives the local depth, and the blue iris texels give the
   centre and the opening size (this head: centres ±330 mm, z 788 mm, opening
   112 × 92 mm, iris radius 76 mm).
2. **Cut the opening** wider than the eye, `K["eye_outline"]` + one Boolean
   Difference. The plate must overlap the rim or a seam shows.
3. **Build both eyes and their lids in one call:**
   `K["face_eyes"](head, {"L": (x, z), "R": (-x, z)}, (half_w, half_h), iris_r=…)`.
   It projects the opening, the iris and the lid onto the head point by point and
   stacks them by `offset`: **lid 6 mm in front, iris 3 mm, plate 1.5 mm**. Lids
   come back collapsed at the top edge (open). Iris texture:
   `K["iris_texture_plate"]` (cool top, warm lower glow, cyan diamond, dark
   surround) through `K["iris_material"]`.
4. **Rig the lids.** `K["face_eye_rig"](arm, rig)` makes `Eye_L/R` and
   `Eyelid_L/R`; the lid bone's head is the eye's TOP edge, and scaling it in
   local **Y** (verified by measuring the lid's evaluated bounding box) collapses
   the lid onto that edge (open) or brings it down over the eye (closed). Rest
   pose is open, scale 0.02. `K["blink_keys"]` keys open → closed → open.
5. **Verify numerically, not by looking.** A ray from the front at the eye centre
   must hit `EyePlate_<side>` when open and `Lid_<side>` when closed. If it hits
   `model` at both, a layer is behind another or a gap is open; fix it before
   rendering.

## 3. Mouth and everything inside it

**Pick the mouth style from the reference too.**

| Reference shows | Style | Build with |
| --- | --- | --- |
| Lips, a seam, teeth and a tongue inside a real cavity | realistic | §3A |
| A big flat opening on the face: dark red rim, a pale strip around it, a pink tongue filling the middle (three concentric layers), no separate teeth | stylized flat | §3B |

### 3A. Realistic mouth (cavity, gums, teeth, tongue)

1. **Clean the head first.** `remove_doubles` at 0.05 mm (the Elaina head carried 11,336 duplicates; the rip tears along them otherwise).
2. **Open the lip seam with a rip, not a split.** `F["rip_lip"](head, XC, Z0, HW)` does the whole opening in one call: merge doubles, subdivide the mouth area twice, triangulate, bisect at `Z0`, snap the cut vertices, then duplicate only the cut vertices that have faces below and rebuild those faces on the duplicates, keeping their UVs. The corners stay joined. `bmesh.ops.split_edges` on the same edges splits both sides and gives a torn, toothed opening; do not use it.
3. **Give the lips thickness.** Extrude the upper and lower boundary 8–12 mm into the head, shorter at the corners (`1 − 0.7u²`), and give the walls the inner-mouth material. This is the wall that hides the head's back faces.
4. **Cavity.** `K["mouth_cavity"]` is the back half of an ellipsoid opening forward, **inward normals**, dark red and rough (0.18, 0.05, 0.06 / roughness 0.75). Its rim sits on the lip plane; its depth ends before the jaw hinge. Weight it to `Head`, blending to `Jaw` below the lip. No gloss: a shiny cavity reads as plastic.
5. **Gums.** `K["gum_row"]` puts a slightly wider, flatter band behind each tooth root, gum pink and darker at the back. Without them the teeth look like they float in the cavity.
6. **Teeth.** `K["teeth_row"]` on the same arc: separate boxes, 8 upper and 8 lower for an anime head (14–16 per arch for realism), **±34° arc, 1.8 mm thick**. `y_front` is the lip plane, so pass about `LIP_Y + 4 mm` and the arch sits behind the lips where a crown cannot cross them. The upper row is fixed to `Head` and sits just behind the upper lip; the lower row follows `Jaw`. With the mouth closed the crowns overlap the lower lip by at most 1 mm; if they cut it, move the whole upper arc back 1 mm rather than shortening the teeth one by one.
7. **Tongue.** `K["tongue"]` from the tip back into the cavity, flattened, its `centre` being the **tip**: put that behind the front of the lower teeth arc (about `y_front + radius`) or it pokes through the closed lips. Parent it to `Jaw`, or give it a `Tongue` bone when the head needs one.
8. **Throat and uvula.** The cavity's back already reads as the throat in a closed mouth. Add a uvula and a deeper throat tube only when the reference shows them; on a stylised head they are invisible and cost polygons.
9. **Jaw.** Bone from under the ear to the chin, parent `Head`. Weights with `F["jaw_weight"]`: an elliptical lower-lip falloff so the corners do not tear, a 9 mm rise below the lip, a soft 3.5 mm + 0.5·lateral fade outside the mouth width. Open it 14° and run `F["stretched_edges"]`: 283 edges were stretched 3× on the first Elaina attempt before the weights were fixed; the target is **0**.
10. **Visemes and expressions.** Shape keys on the head with Gaussian falloffs at the corners: `Mouth_Smile`, `Mouth_Frown`, `Mouth_Wide`, `Mouth_Pucker`, `Mouth_UpperLipUp`. Rig props 0–1 (`mouth_open`, `vis_A/I/U/E/O`, `smile`, `frown`) and drivers:
    - jaw = `0.3142*min(1, max(mouth_open, 0.9*A, 0.25*I, 0.2*U, 0.45*E, 0.7*O))`
    - Wide = `0.2*A + 0.8*I + 0.6*E`
    - Pucker = `U + 0.6*O`
    - UpperLipUp = `0.5*A + 0.6*I + 0.5*E`

    The 2026-11-13 rig opened the jaw −6° for a small and −14° for a wide mouth, and moved the mouth corners up 5 mm / out 3 mm for a smile.

### 3B. Flat faceted mouth (three concentric layers)

`K["face_mouth"](head, (x, z), (half_w, half_h), teeth=0.18, tongue=0.60)` does
the whole mouth: it cuts the opening and builds the three nested layers, each
projected on the face and each **in front of the one below** (0.0012 → 0.0026 →
0.0040 m):

| Layer | Object | Colour | Meaning |
| --- | --- | --- | --- |
| Outer | `Mouth_Plate` | dark red (0.42, 0.08, 0.11) | the lip / the opening |
| Middle | `Mouth_TeethStrip` | pale (0.93, 0.92, 0.90) | the teeth strip, `teeth` of the width |
| Inner | `Mouth_Tongue` | pink (0.88, 0.53, 0.56) | the tongue, `tongue` of the size |

Weight all three 100% to `Jaw` and give them one Armature modifier, so the jaw
bone opens the whole mouth. No gums, no separate tooth boxes: in this style the
pale strip is what reads as teeth.

## 4. The gate: renders beside the reference

A wide picture hides every mistake this skill exists to prevent. Render close
ups with `F["sheet"]` and compare each one beside the reference at the same
angle and scale, exactly as `blender-detail-parts` §3 requires.

| Render | What has to be true |
| --- | --- |
| Eyes open, front | iris touches the upper lid, no grey rim, catchlight reads as one light source |
| Eyes half, closed | the lid slides **on** the eyeball surface, no lid/eye z-fighting, no lash tick |
| Look left and up | the eyeball turns inside the lids; the iris never clips the rim |
| Mouth rest | a continuous lip seam, no teeth visible through the closed lips |
| Mouth A / I / U / E / O | the jaw opens 14°, no stretched edge, corners do not tear |
| Mouth smile | corners rise, no crease shooting into the cheek |
| Both 3/4 views | no poke-through where the lid meets the rim, the tongue stays behind the teeth, the cavity shows no background |

Look at every image after it renders; a saved PNG nobody opened is not a check.
Keep each render in `review/<asset>/eyes/` and `review/<asset>/mouth/` and write
the result per detail in `<asset>-parts.md`.

## 5. Mistakes and their causes

| Symptom | Cause | Fix |
| --- | --- | --- |
| Ragged, spiky eye rim | faces deleted inside an ellipse | almond Boolean (`F["cut_eyes"]`) |
| Grey band around the eye | socket walls painted grey | `F["rim_walls"]` with skin and lash materials |
| Eyeball sinks behind the rim or pokes through it | placed by sight | `F["rim_depths"]` + `F["fit_eye_sphere"]` |
| Dark band across the iris | iris sized from the opening, not the sphere | size the dome from the fitted `R` |
| Mouth tears into a toothed slit | `bmesh.ops.split_edges` | `F["rip_lip"]` |
| Lips have no thickness | boundary never extruded | 8–12 mm inward, `1 − 0.7u²` at the corners |
| Corners tear when the jaw opens | weights a flat band | `F["jaw_weight"]` elliptical falloff |
| Shape keys gone after the eye cut | Boolean applied over keys | cut eyes first, rebuild mouth keys after |
| Teeth cut the lip with the mouth closed | upper arc too far forward | move the whole arc back 1 mm |
| Black or glowing mouth | cavity normals outward, glossy material | flip inward, roughness 0.75 |
| Tongue pokes through the teeth | tongue follows the jaw but was built past the arch | pull the tip behind the lower teeth |
| **Every** flat layer sinks 40–50 mm into the skull | `scene.ray_cast` projection: an earlier layer intercepts the ray, the hit belongs to another object, so the point falls back to the default depth | `facekit._project` casts against the head's own BVH; never project with the scene |
| A closed eye still shows the iris | the lid is one filled n-gon, so its middle interpolates behind the iris | `_curved_disc`: build every flat layer ring by ring |
| The same, with a lid that is clearly scaling | the lid sits BEHIND the plate/iris | offset order lid 6 mm > iris 3 mm > plate 1.5 mm, verified with a ray cast |
| Iris invisible behind a white plate | plate built as a filled disc | plate and iris are both `_curved_disc` layers |
| Blink does nothing when the lid bone rotates | the lid is flat; rotating a flat panel moves it edge-on | scale the lid bone along its local **Y**, measured from the evaluated bounding box |
| A pale patch on the forehead after a blink | the lid rests above the eye instead of collapsing there | rest scale 0.02 on the top edge, grow to 1.0 to close |
| Blink closes the wrong way | bone local X points along world −X | check the sign, use the measured rim angle |

## 6. Done means

- Both eyes are separate objects with their own fitted spheres, iris and pupil visible, lids sliding on the surface, blink and look driven by bones.
- The mouth opens with a real cavity, gums, both teeth arches and a tongue, closed by a lip seam that shows no gap at rest.
- Viseme sheet rendered and looked at; no stretched edge above 3× at a 14° jaw open.
- Eyes and mouth compared beside the reference at the same angle, every detail row says `match`.
- The target's budget is respected (a Roblox dynamic head is ≤ 4,000 tris, `blender-facial-shapekeys`); an engine export carries the bones, weights and keys.
- The file is saved with textures packed, the untouched copy still exists, and the execution log and part file are updated.

## 7. Helpers

`fixkit` (load from `blender-eyes-mouth/scripts/fixkit.py`): `cut_eyes`,
`almond_outline`, `rim_depths`, `fit_eye_sphere`, `eye_frame`, `rim_walls`,
`eye_bones`, `rip_lip`, `jaw_weight`, `stretched_edges`, `add_prop`,
`prop_driver`, `sheet`, `save_all`, `restore_mesh`.

`facekit` (this skill, `scripts/facekit.py`):

| Group | Functions |
| --- | --- |
| Sphere eyes | `eye_ball`, `iris_dome`, `iris_texture`, `iris_material`, `cornea_cap`, `eyelid`, `eye_lid_rig`, `blink_prop` |
| Flat faceted face | `eye_outline`, `eye_plate`, `face_eyes`, `face_eye_rig`, `blink_keys`, `mouth_plate`, `face_mouth`, `iris_texture_plate` |
| Inside a realistic mouth | `mouth_cavity`, `gum_row`, `teeth_row`, `tongue` |
| Rig | `rig_head`, `jaw_rig` |

The shared primitive is `_curved_disc(head, cx, cz, w, h, offset)`: every layer
that sits on the face is built with it, ring by ring, because a single n-gon
disappears into a curved face. `_project` casts against the head's own BVH.

Every function takes explicit objects and returns plain data, so each can be one
MCP call. The script compiles; on its first use, load it, build one eye, and fix
anything that breaks here.
