---
name: 3d-production-routing
description: Choose a workflow for 3D concepts, meshes, materials, animation, game VFX, UI, levels, audio and native visual review.
---

# Route 3D production

Default routes (from `processes/mandatory-workflow.md`), always in the user's
signed-in AdFree Browser, never through a terminal or headless browser, as in
`processes/asset-pipeline.md`: reference images in Google Flow, front-view T-pose
first, sent as numbered batch messages (`Image 1: …`, `Image 2: …`, … at most 24
items in one message, the rest in the next, all references attached and named by file), songs, music and
sound effects through the ElevenLabs API, character voices on the MiniMax Audio website. Each asset takes one of three routes, picked per asset
without being told (`processes/asset-pipeline.md`, "Which route", and
`hyper3d-blender-studio-router`): **detailed** (characters, creatures, animals,
statues, sculpted props) → **AI 3D** in Hyper3D (Rodin): **production mode**
for many Roblox characters/NPCs and props Studio cannot make (*gentong*, trees)
— hyper3d MCP only, `Gen-2.5-High`, clean light Quad topology, rigged in
Blender — or **detail mode** for hero characters (four views at Extreme High /
High, split and rigged by its agent; MCP only and rigged in Blender once the
user has told us to separate the parts), then checked beside the reference and
fixed in Blender; **the
Roblox world** (maps, terrain, buildings, houses, rooms, roads, obbies) → built
in the open Roblox Studio, piece by piece; **exact or hard for AI 3D** (bottle,
furniture with curves, weapons, cars, curved building pieces; plain props Parts
can make stay in Studio) →
built by hand in Blender, one part at a time (`blender-detail-parts`). Then the rig (Hyper3D models keep their Hyper3D rig, checked in Blender) and hand-keyed animation in Blender,
no video (`processes/animation-pipeline.md`), upload with
`scripts/roblox-upload.mjs` and insert into the Roblox Studio place that is open.
Use the generation providers in the table below only when the user asks for
them. A blocker (no credits, a sign-in, a captcha) means one `BLOCKED:` line to
the user and a stop, not another provider. Any step that runs an AI model
ourselves (open 3D weights such as TRELLIS or Hunyuan3D, SAM2, depth, pose,
upscaling, background removal, Whisper, open TTS) runs in Google Colab with
`colab-ai-setup`, never installed on this computer.

Start with the intended deliverable: image reference, editable geometry,
textured mesh, material maps, rigged character or engine-ready animation.
Inspect the supplied assets and the target engine before selecting a route.

| Need | Skill |
| --- | --- |
| Which tool makes each asset or task: Hyper3D, Blender or Roblox Studio (maps and buildings in Studio, animation in Blender, organic models in Hyper3D) | `hyper3d-blender-studio-router` |
| Detailed model (character, creature, sculpted prop): AI 3D in Hyper3D, then check and fix | `processes/asset-pipeline.md` steps 4A and 5, with `blender-detail-parts` §1 for the comparison |
| Roblox map, terrain, building or room, in Studio piece by piece | `processes/asset-pipeline.md` step 4C, with `game-level-design` |
| Exact or hard-for-AI-3D model (bottle, weapon, car), in Blender part by part | `blender-detail-parts` with `blender-mcp-character` |
| Run any open-source AI model ourselves (3D, image, audio, speech, vision, LLM) | `colab-ai-setup` (Google Colab), saved with `colab-save-local` |
| Explore silhouettes or edit an accepted image | `image-reference-workflow` |
| Front sheet, parts and modeling references | `character-sheet-pipeline` |
| Generate images, meshes, material maps or video through fal.ai | `fal-ai-generation` |
| Work through an existing Higgsfield account | `higgsfield-workflow` |
| Editable procedural geometry in Three.js | `img2threejs` |
| Validate and deliver a PBR material | `materials-to-game` |
| Analyze motion timing | `motion-reference-workflow` or `video-watch` |
| Rig, skin, animate and export in Blender | `blender-game-animation` |
| Any other Blender step: mesh cleanup, UVs, baking, materials, QA, LODs, Roblox export presets | `blender-core` (routes to the `blender-*` skills) |
| Integrate clips and locomotion transitions in an engine | `game-animation-integration` |
| Plan and implement event-driven visual effects | `game-vfx-workflow` |
| Develop a HUD or menu from concept through live game state | `game-ui-workflow` |
| Design and validate a playable level | `game-level-design` |
| Select and integrate game sounds | `game-audio-workflow` |
| Roblox GDD, Studio-only admin panel, release and regional pricing | `roblox-gdd-ship` |
| Verify the result in the actual game | `gameplay-visual-review` |

Read the selected skill before execution. Its presence does not mean its MCP,
CLI, account or editor is connected. Inspect live capabilities and exact model
schemas; keep provider choices and accepted references from the current task.

For a game asset, separate concept acceptance from mesh acceptance. Verify
topology, scale, materials, rig, root motion and engine import as applicable.
A successful API request or attractive render is not an engine handoff.
Record the chosen route and acceptance criteria in the current project card.
