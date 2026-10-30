# Texturing: build it, don't paste the sketch

## 0. What is forbidden and why

Projecting or "UV-pasting" the user's reference image onto the model is the
worst way to texture:

- the drawing contains its own lighting, outlines and perspective, which end
  up smeared over the 3D shape and are wrong from every other angle;
- the back, sides, under the arms and inside the jacket have no pixels, so
  they get stretched garbage;
- lines and patterns do not follow seams or folds, and the resolution is that
  of a small drawing.

The sketch is used for **two things only**: picking colours and understanding
the design (where stripes, patches, pockets are).

## 1. Order of work

1. Model the detail that is shape (pockets, piping, buttons, patches, laces,
   lash lines) as geometry - not as paint.
2. Give every object real UVs as you build it (`mesh_from_rings` already
   writes u around / v along; check others with Smart UV Project or seams).
3. Pick colours from the sketch (zoom crop, read pixel values). Write them as
   sRGB values in the material script.
4. Build each material from nodes: base colour or a procedural pattern, toon
   lighting, outline.
5. Render in Eevee beside the sketch, adjust colours and pattern scale.
6. Bake the patterns to image textures on the UVs for the game (§5).

## 2. Toon material (`toon_material`)

Diffuse BSDF -> Shader to RGB -> constant colour ramp (1 step, threshold
0.4) -> mix shadow colour (base x shadow tint) and lit colour -> Gamma 2.2 ->
Emission. A Sun light drives the ramp.

- Colours typed from the sketch are **sRGB**; Blender works in linear light.
  Without the conversion everything looked washed out (navy came out grey-blue).
  `toon_material` applies the conversion once at the end.
- Faces get a low threshold (0.12) so they are almost always lit, like anime.
- Shadow tints: warm pink for skin, lilac-grey for white hair and shirt,
  cooler and darker for navy cloth.
- A named Reroute `BaseColor` holds the unlit pattern; baking uses it.

## 3. Procedural patterns (examples from the build)

All with the `Nodes` helper (`N.uv()`, `N.coords()`, `N.ellipse()`,
`N.inside()`, `N.stripes()`, `N.mix()`).

| Pattern | Recipe |
| --- | --- |
| Anime eye | On the eye patch UVs: ellipse mask for the iris (centre 0.5/0.44); vertical gradient dark navy (top) to sky blue (bottom); dark rim near the edge; pupil ellipse; two or three white highlight circles; sclera with a soft lid shadow at the top. |
| Blush | Two soft ellipses in object coordinates at the cheeks, only on the front (y < -0.05), mixed 55 % pink. |
| Tartan | On the skirt UVs (u around, v down): navy bands every 1/18 u and 1/5 v (30 % width), thin cream lines, thin dark lines; crossings darken naturally. |
| Rib knit with stripes | Navy base, cream stripes at measured heights (object Z for the hem, abs(X) for the cuffs, the cross-section coordinate for the collar), fine vertical knit lines from UV u. |
| Sock rib | Stripes of the angle around the leg (`ARCTAN2`). |
| Hair | Silver base, a faint low-frequency streak noise (high frequency made scan-lines), lilac at the tips, a subtle lighter "angel ring" band on the back only (on the bangs it looked like a white stripe across the forehead). |
| Sneaker upper | Object coordinates with `dx = abs(x) - foot_centre_x` so one material serves both shoes: grey seam lines (thin bands at fixed z / y), a dark U-shaped heel overlay (ring band `0.021 < r < 0.030` around a point at the back, plus its two vertical legs), a maroon pull tab (`abs(dx) < 0.007`) - only where y is behind the heel. |
| Sneaker sole | Two grey midsole layer lines (bands at z 0.024 and 0.031), maroon outsole below z 0.014 that wraps up to z 0.032 at the toe and heel. |
| Sneaker tongue / collar | Tongue white with a maroon top tab (z above the collar); padded collar in its own maroon material. |

Logos, numbers and lettering are geometry (modeling.md §6), not texture.

## 4. Outline

Inverted hull (`add_outline`): Solidify with flipped normals, 1.2-1.6 mm, an
outline material with back-face culling. Works in real time and in engines.
Skip it on face decals, tiny parts and lettering.

Order matters: `set_material` clears the material slots, so re-running the
materials step removes the outline slot and the outline turns into the base
colour (it happened once: white hair with no ink line). Always run the
outline step after any materials run.

## 5. Bake to textures for the game

Game engines (Roblox, Unity, Unreal) cannot run Blender nodes. Bake:

```python
bake_base_color(bpy.data.objects["Skirt"], ".../assets/textures/Skirt_BaseColor.png", 1024)
```

It wires the `BaseColor` hook to an Emission, bakes EMIT in Cycles (1
sample), restores the material and saves the PNG. Then:

1. Open the PNG and look at it: pattern present, no black islands, no
   stretched areas, seams have margin.
2. UVs: non-overlapping, islands scaled by importance (face > clothes > soles).
   Combine several small objects into one atlas when they share a material.
3. Sizes: hero character 1024² per material group (2048² only for the face/
   body if needed), props 512². Roblox: up to 1024² per texture.
4. In the engine use the baked texture with the engine's toon or unlit shader;
   the outline can be the inverted-hull mesh or the engine's outline effect.

## 6. Game build: one mesh, one atlas (procedure)

The render build is far over game budgets (the worked example: ~446k
triangles with subdivision, 47 objects, procedural materials). Make a
separate game copy; never degrade the editable source.

1. Collection `GAME`. Duplicate every visible mesh of BODY, HEAD, HAIR,
   CLOTHES, ACCESSORIES into it (data copies).
2. On the copies: remove the Outline modifier; set Subdivision to 0 (1 only
   for body and head if the silhouette needs it); apply everything except
   the Armature.
3. Reduce what is still heavy: Decimate (collapse) the hair to about 6-8k
   triangles, lettering to a few hundred; check the silhouette again with
   `compare` - the game build must still score close to the render build.
4. Join all copies into one mesh (`join`); vertex groups and materials are
   kept.
5. UVs: add a new UV map `GameUV`, Smart UV Project it (island margin 0.01),
   make `GameUV` the **active** map (the bake target) but keep `UVMap` as the
   **active render** map, because the procedural patterns (tartan, iris, rib)
   read their coordinates from `UVMap`.
6. Bake all materials at once into one 2048² atlas with `bake_base_color`
   (it puts the same image node in every material). Open the PNG and check
   every island: face, eyes, tartan, stripes, patches.
7. Replace the materials of the game mesh with one material using the atlas
   (UV `GameUV`). Re-add the Armature modifier, keep at most 4 influences,
   normalise.
8. Count triangles (`stats`): Roblox allows up to 20k per mesh - split into
   several MeshParts (head+hair / body+clothes) if needed.
9. Export FBX, re-import into a clean scene, compare a render of the game
   build with the render build, then upload.
