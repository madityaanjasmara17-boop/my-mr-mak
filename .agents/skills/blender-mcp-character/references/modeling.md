# Modeling: sketch behind for shape, beside for details, one part at a time

Build order, gates and the detail comparison: `blender-detail-parts` comes first.
The sections below are the methods per part, not the order.

Coordinate contract: metres, Z up, the character faces **-Y** (Blender's Front
view looks at the face), the character's **left is +X**.

## 1. Read the sketch and put it behind the model

### 1.1 Measure first (phase 0)

Open the reference in Blender and measure in pixels. Zoom with crops that have
a grid every 10 px (`crop_image`), or read the pixels with numpy. Write a table
into the execution log:

| landmark | px y | metres z | px x (half width) | metres |
| --- | --- | --- | --- | --- |
| sole / floor | 758 | 0.000 | | |
| ankle | 685 | 0.163 | 12 | 0.027 |
| knee | 557 | 0.448 | 16 | 0.037 |
| ... | | | | |
| hair top (no ahoge) | 63 | 1.550 | | |

- Scale: `m_per_px = height_m / (floor_px - top_px)` (here 1.55 m / 695 px =
  2.23 mm per px). `Ref(...)` in charkit does the conversion: `REF.z(py)`,
  `REF.x(px)`, `REF.m(length_px)`.
- Measure: head height (how many heads tall), eye line, chin, shoulder line,
  arm line, wrist, finger tips, waist, hips, crotch, knee, sock top, ankle,
  every hem (jacket, skirt, sleeve, cuff), every accessory position and size.
- No side view? Ask for one in Flow first. Do not guess depths from anatomy
  when an image can settle them.
- Compare front and back sketches. If they disagree (here: socks knee-high
  in front, thigh-high at the back; arms higher at the back), follow the front,
  write the contradiction in the log and in the report.

### 1.2 Reference images behind the model

```python
REF = Ref(1376, 768, center_px=688, floor_px=758, top_px=63, height_m=1.55)
refc = collection("REF")
add_reference(".../front.jpg", "REF_front", REF, "FRONT", coll=refc)
add_reference(".../back.jpg",  "REF_back",  REF, "BACK",  coll=refc)
cams = review_cameras(REF)       # ortho cameras framing exactly like the images
```

`add_reference` makes an Image Empty sized to the real scale, drawn behind all
geometry (`empty_image_depth = BACK`), visible only in its own orthographic
view (`empty_image_side = FRONT`, hidden in perspective), not selectable, not
rendered. Front sketch: Front view (numpad 1). Back sketch: ctrl+numpad 1.
Side sketches: numpad 3 / ctrl+numpad 3 (`"RIGHT"` / `"LEFT"`).

The review cameras use the same mapping, so a render overlays the sketch pixel
for pixel; that is what makes the silhouette check (review-checklist.md) exact.

**This reference gives only the shape:** proportions, outline, landmark heights.
The model hides it wherever they overlap, so it cannot show hair strands, eyes or
any accessory. For those, put the reference beside the model with
`add_reference_beside` (`blender-detail-parts`).

### 1.3 Collections

`REF`, `BODY`, `HEAD`, `HAIR`, `CLOTHES`, `ACCESSORIES`, `RIG`, `REVIEW`. Name
every object by what it is (`Jacket_Sleeve_L`, `Shoe_Sole_R`, `HairClip_Star_1`),
`_L` = the character's left (+X).

## 2. Base body (no clothes) - one connected mesh

Do not stack spheres and cylinders. Build a skeleton of joints and give it a
skin, then fit the shape to your measurements:

1. **Joint list** `[(name, (x,y,z), (rA, rB), parent)]`: pelvis, waist, chest,
   upper chest, neck base, neck top; per side clavicle, shoulder, upper arm,
   elbow, forearm, wrist, palm; **four fingers with 3 joints each and a thumb**
   (fingers together like the sketch, palms down, thumb toward -Y); hip,
   thigh, above knee, knee, calf, lower calf, ankle, heel, ball, toe.
   rA/rB are half sizes of the cross-section: vertical parts rA = width (X),
   rB = depth (Y); arms rA = depth, rB = thickness; feet rA = width, rB = height.
2. `skin_body(...)` builds one quad mesh with the Skin modifier (branches at
   hips and shoulders, no seams).
3. `fit_to_skeleton(body, J, subdivide=1, smooth=3, power=..., bumps=...)`
   applies the skin and moves every vertex onto the ellipse given by the
   measured radii along its nearest bone. The Skin modifier alone shrinks the
   volume and orients radii unpredictably (first try: paddle hands, a body
   too thin from the side) - the fit fixes both. `power` makes sections boxier
   (>2) or rounder; `bumps` add bust, glutes, knee caps, calf muscle, shoulder
   blades.
4. Add Subdivision (viewport 1, render 2). Render front + side, compare legs,
   arms and neck with the sketch, adjust the radii, rebuild. Repeat until the
   silhouette score of the visible skin is good (legs >= 0.88 here).
5. Check hands from close: fingers separate, thumb in the palm plane, nails not
   needed for anime style.

Animals: the same method with a horizontal spine, four leg chains (shoulder,
elbow, wrist/metacarpus, paw; hip, knee, hock, paw), neck, head joint, tail
chain, ear/horn stubs. Then model the head separately like §3.

## 3. Head and face

Anime/stylised heads are a **separate mesh** (like VRoid), with the neck of
the body reaching inside it.

- Build the head as a loft of horizontal rings from chin to crown
  (`mesh_from_rings`), each ring a superellipse with its own half width (from
  the sketch's face outline), front depth and back depth (front flatter:
  power 2.4-2.7; chin pointed: power 1.7). Then small gaussian edits: nose tip,
  cheeks. Subdivision 2.
- Face parts are thin meshes laid ON the face (`face_patch`: outline -> filled
  patch -> projected along Y with a small offset), each with planar UVs:
  eye white + iris (procedural, texturing.md §3), upper lash line (thick at the
  outer corner, small wing), lower lash, eyebrows (high, partly under the
  bangs), mouth. Start the patch on the face plane: a patch that misses the
  head during projection flies off (first try: a lower lash stretched across
  the face).
- Measure the eye box on the sketch: here 4.5 cm wide, 5 cm tall, centre
  1.372 m. First attempt was too small - always compare a face close-up.
- Ears exist on the base model even if hair covers them; keep them small and
  behind the hair line.

## 4. Hair: clumps, never one blob

- A **scalp cap** (head copy scaled ~1.015 above the hairline) so no skin shows.
- **Clumps** = tapered, flattened tubes along a path (`loft_path` with a
  per-point `up` vector so the flat side lies on the head): narrow root,
  widest at 30-45 %, pointed tip, lens cross-section (power 1.6).
- Groups, each from its own path rules: back/side curtain in two layers
  (crown -> over a hair-volume ellipsoid -> down an envelope that widens toward
  the tips, tips in a soft V), bangs (10-15, different widths and lengths,
  close to the forehead, longer between the eyes if the sketch has that),
  face-framing locks, long locks over the chest, ahoge / special strands.
- Fit the silhouette: our first hair was 1.3 cm too big all round and had two
  "horns" on top (lock roots placed outside the dome). The silhouette overlay
  showed both; the head IoU went from 0.85 to 0.93 after the fix.
- Ray-cast (`surface_point` / `ray_on`) to place hair clips on the hair.
- Join all clumps into one `Hair` mesh before rigging (one material, one skin).

## 5. Clothing: fitted to the body, separate objects

Methods, from most to least body-hugging (`from_body`, `arc_ring`, `shoe`,
`text_patch` and `sleeve_patch` are in the worked example
`workspace/2026-10-30_varsity-girl-3d/assets/blender/steps/04_clothes.py`;
copy and adapt them):

| Garment | Method |
| --- | --- |
| Tight (socks, leggings, T-shirt, gloves) | `from_body`: copy the body region, push out along normals (2-6 mm), smooth inner vertices only, Solidify. A fitted ellipse ring cut into the squarish leg and skin showed through - use the body copy. Volume-preserving smoothing on an open piece shifted it sideways - smooth inner vertices with plain smoothing. |
| Loose (jacket, coat, skirt, dress) | Loft of rings (`arc_ring` for an open front, closed rings for skirts) with sizes from the sketch: hem width, drape, front opening gap per height. Solidify with a lining material on the inside. |
| Sleeves, trouser legs | Rings along the limb, **resampled densely** (19 rings) with two-frequency folds that grow toward the cuff and a hanging drape underneath. 7 smooth rings looked like a sausage. |
| Rib bands, collars, cuffs, belts | Loft along a path (`loft_path`) or rings; stripes in the material. |
| Pleats | Rings with a sawtooth offset per pleat, amplitude growing toward the hem. |
| Shoes | Upper (loft along the foot, flattened bottom), two-tone sole with toe spring, padded collar ring, tongue standing out, laces as crossing strips placed with `ray_on` on the tongue/upper. |

Layer order and intersections - check every overlap with a close-up:
skin < shirt < skirt waist < jacket hem band. The first build had skirt pleats
poking through the jacket hem front and back: keep the inner garment's radius
+ pleat amplitude smaller than the outer garment's inner radius at every
height where they overlap.

### Compare every garment from all views, not only the front

Zoom the sketch on each garment (`crop_image(..., scale=4)`) for front AND
back and list every visible detail before modelling it. The first sneakers
were checked only from the front and came out as plain white blobs; the zoomed
sketch showed a maroon padded collar, a maroon tongue tab, layered midsole
lines, a maroon outsole wrapping up at toe and heel, and on the back a dark
U-shaped heel overlay with a maroon pull tab. Same for the back hair: the
back sketch shows one closed mass, so the curtain needed a third clump layer.

## 6. Accessories and details

- Snaps/buttons: model one (domed rings), place copies with `ray_on(jacket, ...)`
  oriented to the surface normal.
- Letters/numbers/patches: text objects -> mesh; lay each vertex on the
  surface by moving it along the view axis (`text_patch` in step 04).
  Shrinkwrap projection scrambled thin script letters and hid the "1" of "10"
  behind the curved front.
- Badges/emblems: outline polygon -> two rings -> solid badge, Shrinkwrap
  (nearest surface, outside) onto the sleeve, then apply before rigging.
- Size accessories from the sketch: the star clips were first half the size
  of the sketch's (5.5 cm) and almost invisible.

## 7. Assemble

- Apply projection modifiers (Shrinkwrap, Bevel) before rigging; keep Armature
  first, then Subdivision/Solidify/Outline.
- Join only what shares a material and moves the same way (all hair clumps;
  lace strips). Keep garments separate so they can be swapped and checked.
- Triangle budget: report `stats()`. For a game export build a lower-poly copy
  (subdivision 0-1, decimate hair/text) and bake (texturing.md §5).
