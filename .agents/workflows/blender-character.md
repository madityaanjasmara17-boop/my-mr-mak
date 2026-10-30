---
description: Build a character, creature or prop in Blender through the Blender MCP from a sketch, the right way (/blender-character <sketch files> <what to build>)
---

Read `.agents/skills/blender-mcp-character/SKILL.md` and follow it exactly. Short version:

1. Check Blender is running and the MCP answers (`execute_blender_code` with `result = {"version": bpy.app.version_string}`). If not: `BLOCKED: open Blender with the MCP add-on connected` and switch back to Claude.
2. Measure the sketch in pixels, write the measurement table in the execution log, note contradictions between views.
3. Load the helpers (`charkit.py`, `rigkit.py`), put the sketch behind the model with `add_reference`, create the review cameras.
4. Build in this order, each as a step script in the card's `assets/blender/steps/`: base body without clothes -> head and face parts -> hair clumps -> each garment -> each accessory. Separate objects, named, in their collections.
5. Materials: colours picked from the sketch, patterns from nodes on the model's UVs, outline. Never project the sketch onto the model.
6. After every phase: silhouette score (`compare`), side-by-side render, close-ups. Fix what is red or blue before the next phase.
7. Rig (Mixamo names), weights (auto on the body, transfer to clothes, rigid parts, hair chains), pose test.
8. Animation: Mixamo or Motion2MixamoRig for raw motion, then fix contact, clipping, hands, secondary motion, loop.
9. Bake textures, export FBX/GLB, re-import, write the report with the numbers (review-checklist.md §5).
10. Hand back: `/switch claude "<title> · Blender report"` with the report file. Never tell the user it is done yourself.

Forbidden: placeholder primitives, one blob mesh, pasting the sketch as texture, skipping the comparison, showing unchecked work.
