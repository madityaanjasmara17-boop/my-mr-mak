---
name: blender-mcp-character
description: Build a game character (or creature, prop) in Blender through the Blender MCP from the user's sketch or reference - sketch behind the model, separate base body / clothes / hair / accessories, procedural texturing baked to UVs, a correct rig and Mixamo-based animation - and check it against the reference before showing anyone.
---

# Blender MCP: characters done properly

This is the standard for every agent (Claude, Antigravity/Gemini, Codex) that
models, textures, rigs or animates in Blender through the Blender MCP. It was
written while building `workspace/2026-10-30_varsity-girl-3d` (silver-haired
girl in a varsity jacket); every rule below comes from a real mistake or a
check that caught one. The step scripts of that build are the worked example:
`workspace/2026-10-30_varsity-girl-3d/assets/blender/steps/01_body.py` ...
`08_idle_and_export.py`.

## The rules (non-negotiable)

1. **No lazy work.** No character made of untouched cubes, spheres or
   cylinders. A primitive is only a starting point that you reshape, subdivide
   and detail. If a part could be mistaken for a placeholder, it is not done.
2. **No instant shortcuts.** No one-click "image to 3D" in Blender, no
   projecting the user's picture onto the mesh as its texture, no single blob
   mesh for the whole character, no auto-generated "humanoid" you did not shape
   to the sketch. Build it step by step as described below.
3. **The sketch is the authority.** Put it behind the model at the exact
   scale (references/modeling.md §1) and fit every part to it. Measure, don't
   guess: positions and widths come from pixels converted to metres.
4. **Check before you show.** Never send the user (or Claude) a result that
   was not compared with the reference: silhouette score per view, side-by-side
   renders, close-ups of face, hands, feet, every accessory, and a pose test.
   If it does not match, fix it first. "Looks fine to me" without a render is
   not a check. See references/review-checklist.md.
5. **Separate parts, then assemble.** Base body (no clothes) -> head and face
   parts -> hair -> each garment -> each accessory, each its own named object
   in its own collection. Assemble at the end (rig, join only what shares a
   material and moves together).
6. **Texturing is built, not pasted.** Colours are picked from the sketch;
   patterns (plaid, stripes, iris, blush, logos) are made from nodes or real
   geometry on the model's own UVs; the result is baked to textures for the
   game. Pasting the reference image on the model is the worst way to texture
   and is forbidden (references/texturing.md).
7. **The rig must deform correctly.** Mixamo bone names, joints at anatomical
   pivots, automatic weights only on the one-piece body, clothes inherit body
   weights, rigid parts on one bone, extra chains for hair/tails/skirts. Test
   extreme poses before animating (references/rigging.md).
8. **Animation is finished, not just imported.** Mixamo or Motion2MixamoRig
   gives raw motion; you fix foot sliding, clipping, hands, hair follow-through,
   loop seams and timing (references/animation.md).
9. **Never destroy work.** Inspect the scene first; keep every step as a
   re-runnable script in the card's `assets/blender/steps/`; save the .blend
   after each phase; never delete objects you did not create.
10. **Measure performance.** Report triangle count per object, materials,
    bones, texture sizes; meet the target (Roblox: <= 20k tris per MeshPart,
    textures <= 1024², <= 4 bone influences per vertex).
11. **Known mismatches are unfinished work, not report items.** If you can
    see that something differs from the sketch (hair too thin at the back,
    plain shoes, a skirt that tears in a pose), fix it before reporting. The
    only things a report may still list are contradictions between the
    references (front vs back sketch) and steps blocked by the user (a
    sign-in, a decision). Never claim "matches the sketch" without the
    numbers and renders.
12. **Blockers stop the work** (Blender not running, MCP not connected, a
    missing add-on, Mixamo needs a sign-in): one `BLOCKED:` line, then hand
    back with `/switch claude` as the mandatory workflow says.

## Working through the MCP

- Load the helpers at the start of every `execute_blender_code` call:
  `exec(open(r"<repo>/.agents/skills/blender-mcp-character/scripts/charkit.py").read())`
  (and `rigkit.py` for rigging). They hold the reference setup, loft/skin
  modelling, clothing fitting, toon materials, outlines, baking, review
  cameras, silhouette comparison and rig helpers.
- Write each phase as a script file in the card (`steps/0N_<phase>.py`) and
  `exec` it. Re-running a step must rebuild only its own collection.
- **One heavy job per call.** The MCP times out after roughly 30-60 s while
  Blender keeps running. Rebuild in one call, render in the next, analyse in a
  third. After a timeout, check file timestamps or object counts before
  re-running anything.
- Assign `result = {...}` (a dict) to return data; catch exceptions and return
  the traceback tail.
- Mode-dependent operators (edit mode, parent_set, bake) need the real active
  object: set `view_layer.objects.active` and selection, not only a context
  override.
- Look with your own eyes: render to a PNG with `render_view` / `shot` and
  open the image. The viewport screenshot may be covered by the splash screen.

## Phases and their gates

| # | Phase | Reference | Gate before the next phase |
| --- | --- | --- | --- |
| 0 | Read the sketch: measure landmarks in pixels, list parts, note contradictions | modeling.md §1 | Measurement table written in the execution log |
| 1 | Scene: collections, units, sketch behind the model, review cameras | modeling.md §1 | Front/back reference visible in ortho views at exact scale |
| 2 | Base body (no clothes), hands with fingers, feet | modeling.md §2 | Body silhouette matches visible skin (legs, arms, neck) |
| 3 | Head and face parts (eyes, lashes, brows, mouth, ears) | modeling.md §3 | Face close-up beside the sketch face |
| 4 | Hair as clumps + scalp cap | modeling.md §4 | Front/back/side silhouette, no bald spots, no "horns" |
| 5 | Each garment, then accessories | modeling.md §5-6 | No intersections (close-ups at hems, collars, cuffs, shoes) |
| 6 | Materials: picked colours, procedural patterns, outline | texturing.md | Eevee render beside the sketch: colours and patterns match |
| 7 | Game build: low-poly copy, one UV atlas, bake every material | texturing.md §5-6 | Baked atlas opened and checked; game build silhouette close to the render build; triangle budget met |
| 8 | Rig + weights | rigging.md | Pose test (A-pose, bent elbow/knee, raised leg, turned head) |
| 9 | Animation (Mixamo / Motion2MixamoRig + fixes) | animation.md | Loop seam, foot contact, clipping checked per clip |
| 10 | Export FBX/GLB, re-import, report | review-checklist.md | Silhouette scores, renders, tri counts, honest open issues |

Batch rule: when several characters need the same phase, finish that phase
for all of them before moving on (mandatory workflow).

## References

- [modeling.md](references/modeling.md) - sketch setup, measuring, body, head, hair, clothes, accessories, assembly
- [texturing.md](references/texturing.md) - colours, procedural toon materials, patterns, outline, baking
- [rigging.md](references/rigging.md) - humanoid, animal, bird, vehicle and prop rigs, weights, tests
- [animation.md](references/animation.md) - Mixamo step by step, Motion2MixamoRig, fixing what they get wrong
- [review-checklist.md](references/review-checklist.md) - the checks and the report format

Scripts: [charkit.py](scripts/charkit.py), [rigkit.py](scripts/rigkit.py).
