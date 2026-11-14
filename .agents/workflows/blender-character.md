---
description: Build a character, creature or prop in Blender through the Blender MCP from a sketch, the right way (/blender-character <sketch files> <what to build>)
---

Read `.agents/skills/blender-detail-parts/SKILL.md` and `.agents/skills/blender-mcp-character/SKILL.md` and follow them exactly. Short version:

1. Check Blender is running and the MCP answers (`execute_blender_code` with `result = {"version": bpy.app.version_string}`). If not: `BLOCKED: open Blender with the MCP add-on connected` and stop.
2. Measure the sketch in pixels, write the measurement table in the execution log, note contradictions between views. Write the part list, with the image that shows each part.
3. Load the helpers (`charkit.py`, `detailkit.py`, `rigkit.py`). Put the sketch behind the model with `add_reference` for shape, and beside the model with `add_reference_beside` for details.
4. Build one part at a time without being told, each as its own step script in the card's `assets/blender/steps/`: base body without clothes, hair or eyes -> underwear -> each garment -> shoes -> eyes -> hair -> each accessory. Never two parts in one step.
5. After every part: compare the details beside the reference at the same angle with `detail_compare` (the model's front against the reference photo's front, and so on for each view that shows the part), every detail one by one with its own zoomed crop and its own row in `<asset>-parts.md`. Fix it before the next part starts. Never compare details with the reference behind the model: the model hides them.
6. An unclear image is never guessed: ask Flow for that view or close-up.
7. Materials: colours picked from the sketch, patterns from nodes on the model's UVs, outline. Never project the sketch onto the model.
8. Rig (Mixamo names), weights (auto on the body, transfer to clothes, rigid parts, hair chains), pose test.
9. Animation: keyed by hand, no video and no mocap; block the key poses, then contact, clipping, hands, secondary motion, loop.
10. Bake textures, export FBX/GLB, re-import, write the report with the numbers (review-checklist.md §5).
11. Write the report file and tell the user where it is. Switch back to Claude only when the user tells you to. Never tell the user the whole project is done yourself.

This workflow is for assets whose route is Blender (`processes/asset-pipeline.md`, "Which route": simple ones and those AI 3D cannot make well, such as bottle, weapons, cars; a gentong or tree is Studio first, else Hyper3D production mode). Detailed assets come from Hyper3D instead, and Roblox maps and buildings are built in Roblox Studio.

Forbidden: image-to-3D services for a Blender-route asset, placeholder primitives, one blob mesh, building several parts at once, pasting the sketch as texture, skipping the comparison, showing unchecked work.
