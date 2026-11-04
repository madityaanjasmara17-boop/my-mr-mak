# Review checklist: compare with the sketch before anyone sees it

Nothing is shown to the user, and no `/switch claude` report says "done",
until every check below was run and its result is in the report. Each part
already passed its own gate in `blender-detail-parts`; this is the check of the
finished character.

## 1. Silhouette score (numbers, not opinions)

This scores the shape only. It says nothing about details; those are §2.

```python
bands = {"head": (30, 190), "torso_arms": (190, 440), "skirt": (440, 475), "legs": (475, 690)}
render_view(bpy.data.objects["Review_front"], ".../r_front.png", "BLENDER_WORKBENCH", transparent=True)
compare(".../front.jpg", ".../r_front.png", ".../sil_front.png", bands, floor_cut=655)
```

Open `sil_front.png`: grey = both, **red = in the sketch, missing on the
model**, **blue = model sticks out**. Read the per-band IoU and fix the
biggest red/blue areas first. Repeat for every view you have a sketch of.

Targets: IoU >= 0.85 per band on the main view, >= 0.88 total. The worked
example went 0.839 -> 0.877 -> 0.891 (head 0.852 -> 0.929) through three
fix rounds. Known false alarms: floor shadows and enclosed white areas in the
sketch (`floor_cut`), and a second sketch that contradicts the first (write
it down, follow the main view).

## 2. Look-dev beside the sketch

- Eevee render from the review camera, cropped beside the same crop of the
  sketch (`detail_compare`: same view, same scale, same crop). Compare colours,
  pattern scale, patches, hems, for every view you have a sketch of.
- Close-ups (`shot`): face (eyes, lashes, blush, mouth, bangs), hands, chest
  details, every hem and collar, shoes from 3/4 and side, back of the
  character, each accessory.
- Find intersections: hem vs skirt, collar vs neck/hair, sleeves vs body,
  laces vs leg, hair vs shoulders. Each found one is fixed and re-checked.

Defects this checklist caught in the worked example, all fixed before the
report: washed-out colours (no sRGB conversion), sock showing skin, laces
placed on the legs, scrambled lettering and a missing "1", skirt pleats
through the jacket hem front and back, sleeve start sticking out above the
shoulder, sausage-like sleeves, hair too wide with "horns", tiny star clips,
face too orange, hair too purple, ears poking out.

## 3. Rig and animation

- Pose test renders (rigging.md §1.8).
- Per clip: loop seam, foot contact, clipping, event frames.

## 4. Export

- FBX/GLB re-imported into a clean scene; bones, skin, textures, clip lengths.
- Triangle count per object and total (`stats()`), materials, texture sizes,
  max influences. Against the target budget.

## 5. Report format (execution log + `/switch claude` report)

```markdown
## <time> - <character>: <phase> done
- Files: .blend, steps/*.py, exports, textures, review renders
- Silhouette IoU: front total 0.891 (head 0.929, torso 0.888, skirt 0.898, legs 0.887); back 0.81 (back sketch contradicts the front: ...)
- Close-ups checked: face, hands, hem, collar, shoes, back - fixes made: ...
- Pose test: A-pose, elbow 80°, knee 80°, head 25° - issues: ...
- Budget: 446k tris (render build); game build: ...
- Still different from the sketch: ...
- Next step: ...
```
