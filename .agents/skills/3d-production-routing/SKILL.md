---
name: 3d-production-routing
description: Choose a workflow for 3D concepts, meshes, materials, animation, game VFX, UI, levels, audio and native visual review.
card-type: game, animation
---

# Route 3D production

Default routes follow `processes/mandatory-workflow.md` and `processes/asset-pipeline.md`:
- Reference images in Google Flow (live in AdFree Browser via `adfree-live`, numbered batches ≤ 24 items, short captions via `simple-image-prompts`).
- **For Roblox games (`roblox-npc-only`, `roblox-npc-map-design`):** EVERYTHING (NPCs, characters, animations, props, weapons, vehicles, buildings, maps) is built **100% inside Roblox Studio ONLY** via `roblox-studio` MCP (`R6/R15`, Parts/Unions/Decals/Accessories, `generate_procedural_model`, `generate_avatar`, `auto_setup_avatar`, `generate_mesh`, `generate_texture`, `generate_animation`, `search_asset`/`insert_asset`, `execute_luau`). **ZERO Blender and ZERO external AI 3D (no Hyper3D/Rodin, Tripo, Meshy, Hunyuan 3D) for Roblox.**
- **For non-Roblox targets and `animation` cards:** models and hand-keyed animations are built in the open Blender (`blender-detail-parts`, `blender-mcp-character`, `processes/animation-pipeline.md`, `blender-flow-vids-director`); character voices on MiniMax Audio (`minimax-audio`), music/SFX through ElevenLabs API (`elevenlabs-api`), open-source AI models we run ourselves in Google Colab (`colab-ai-setup`).
- Stop immediately with `BLOCKED:` on missing connections, sign-ins, captchas, or exhausted credits; use optional providers (fal.ai, Higgsfield) only when the user asks.

Start with the intended deliverable: image reference, Roblox Studio build, editable Blender geometry,
textured mesh, material maps, rigged character or engine-ready animation.
Inspect the supplied assets and the target engine before selecting a route.

| Need | Skill |
| --- | --- |
| **Roblox NPCs & characters** (100% Roblox Studio ONLY, matching reference image or R6/R15; zero Blender/external AI 3D) | `roblox-npc-only` with `roblox-npc-map-design` |
| **Roblox map, terrain, building, room, props, animations, VFX, UI** (100% in Studio) | `roblox-npc-only`, `roblox-npc-map-design`, `game-level-design`, `roblox-game` |
| **Roblox GDD, Studio-only admin panel, release and regional pricing** | `roblox-gdd-ship` |
| Non-Roblox character/creature/prop modeled in Blender part by part | `blender-detail-parts` with `blender-mcp-character` |
| Non-Roblox real 3D eyes (eyeball, iris, lids, blink) and mouth cavity/teeth/tongue in Blender | `blender-eyes-mouth` |
| Run any open-source AI model ourselves (3D, image, audio, speech, vision, LLM) | `colab-ai-setup` (Google Colab), saved with `colab-save-local` |
| Explore silhouettes or edit an accepted image | `image-reference-workflow` |
| Front sheet, parts and modeling references | `character-sheet-pipeline` |
| Generate images, meshes, material maps or video through fal.ai | `fal-ai-generation` |
| Work through an existing Higgsfield account | `higgsfield-workflow` |
| Editable procedural geometry in Three.js | `img2threejs` |
| Validate and deliver a PBR material (non-Roblox) | `materials-to-game` |
| Analyze motion timing (optional — only when user explicitly asks for video/mocap) | `motion-reference-workflow` or `video-watch` |
| Rig, skin, animate and export in Blender (non-Roblox) | `blender-game-animation` (walk loop: `blender-walk-cycle`) |
| Any other non-Roblox Blender step: mesh cleanup, UVs, baking, materials, QA, LODs | `blender-core` (routes to the `blender-*` skills) |
| Integrate clips and locomotion transitions in an engine | `game-animation-integration` |
| Plan and implement event-driven visual effects | `game-vfx-workflow` |
| Develop a HUD or menu from concept through live game state | `game-ui-workflow` |
| Design and validate a playable level | `game-level-design` |
| Select and integrate game sounds & character voices | `game-audio-workflow`, `minimax-audio`, `elevenlabs-api` |
| Local timeline video editing, subtitles & export | `klip-studio` |
| Verify the result in the actual game | `gameplay-visual-review` |

Read the selected skill before execution. Its presence does not mean its MCP,
CLI, account or editor is connected. Inspect live capabilities and exact model
schemas; keep provider choices and accepted references from the current task.

For a game asset, separate concept acceptance from mesh acceptance. Verify
topology, scale, materials, rig, root motion and engine import as applicable.
A successful API request or attractive render is not an engine handoff.
Record the chosen route and acceptance criteria in the current project card.
