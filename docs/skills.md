# Project skills

Eighty-six skills live in this project. `.agents/skills` is the maintained source
for Codex; `.claude/skills` contains complete, identical copies for Claude Code,
including scripts and references. Both Skills sections open the full instructions.
These are local project files, not global installations.

Claude reads the instructions in its own `SKILL.md` when a skill is used; a
Markdown link is just a request to read another file, not automatic inheritance.
The template includes full folders so a normal Windows clone needs no symlinks.
See [Claude's skill format](https://code.claude.com/docs/en/skills).

## Skills follow the card type

Every `SKILL.md` declares the card type it serves in its front matter:

```yaml
---
name: anime-series-adaptation
card-type: animation
---
```

`card-type` is `game`, `animation`, `other`, or `any` for a skill that serves
every type (Workspace authoring, skill creation, Colab setup, the UI gate, the
image-prompt rule); a skill both card sets need, such as `blender-core`,
lists them as `game, animation`. A card only uses its own type plus
`any` ([processes/mandatory-workflow.md](../processes/mandatory-workflow.md) §1a):
an animation card never opens the Roblox skills, and a game card never opens the
novel-manga-anime skills. The type is set from the first message when the user
does not name one, and can be changed for a card at any time.

```bash
npm run skills:list                 # every skill with its type
npm run skills:list -- --type game   # only the skills a game card may use
npm run skills:check                 # fail on a missing or invalid card-type
```

For shared changes, edit `.agents/skills`, then run `npm run skills:sync`.
If you edited a Claude copy directly, first move that intended change into the
maintained source. `npm run test:template` checks that the two copies agree.

Google Antigravity reads the same `.agents/skills` folder in the workspace and
`~/.gemini/config/skills` for global skills, so a skill folder needs no
conversion. Its CLI turns each skill into a slash command automatically.

| Skill | Card type | Use it for |
| --- | --- | --- |
| [3d-production-routing](../.agents/skills/3d-production-routing/SKILL.md) | game, animation | Choose a workflow for Roblox Studio builds (`roblox-npc-only`), non-Roblox 3D concepts, meshes, materials, animation, game VFX, UI, levels, audio and native visual review. |
| [adfree-live](../.agents/skills/adfree-live/SKILL.md) | any | Mandatory for every AI whenever a task needs a website, including Google Flow, MiniMax Audio (every character voice), Google Colab and Roblox Creator Hub (ElevenLab… |
| [anime-director](../.agents/skills/anime-director/SKILL.md) | animation | Direct an anime film or scene the way Japanese anime directors (kantoku / enshutsu) do, not Western film: theme and emotion per scene, jo-ha-kyu pacing, an e-konte… |
| [anime-series-adaptation](../.agents/skills/anime-series-adaptation/SKILL.md) | animation | Run an anime series from a novel instead of inventing scenes: write the novel in arcs, keep it 1-4 arcs ahead of the anime, adapt one arc per batch of 6 episodes of… |
| [blender-addon-development](../.agents/skills/blender-addon-development/SKILL.md) | game, animation | Write Blender 5.2 add-ons as extensions - blender_manifest.toml, operators/panels/menus/property groups/preferences, bpy.props rules after 5.0, undo/redo, modal and… |
| [blender-animation](../.agents/skills/blender-animation/SKILL.md) | game, animation | Animation in Blender 5.2 - slotted/layered actions and the channelbag API, Python keyframing, F-curves, game loops with pop/hitch checks, NLA clips, pose library, m… |
| [blender-asset-qa](../.agents/skills/blender-asset-qa/SKILL.md) | game, animation | Mandatory review gate for any mesh or asset created or edited in Blender. Detects z-fighting, floating/detached parts, inverted or inconsistent normals, non-manifol… |
| [blender-character-rigging](../.agents/skills/blender-character-rigging/SKILL.md) | game, animation | Character rigging in Blender 5.2 - Rigify metarig fit/generate, bone naming/roll/collections, DEF/MCH/control layers, IK/FK, robust skinning (heat + proxy fallback)… |
| [blender-clothing](../.agents/skills/blender-clothing/SKILL.md) | game, animation | Game clothing in Blender 5.2 - garments from body regions (ease offset, thickness), skin-weight transfer, hiding covered body faces, cloth-sim draping for folds, bo… |
| [blender-core](../.agents/skills/blender-core/SKILL.md) | game, animation | Foundation for any Blender 5.2+ task an agent drives - running bpy via MCP (live) or headless CLI, context overrides, locale-safe node lookup, enum discovery, 5.x A… |
| [blender-detail-parts](../.agents/skills/blender-detail-parts/SKILL.md) | game, animation | Mandatory for every model built in Blender from a reference (simple props, vehicles, curved building pieces, buildings for a target that is not Roblox, and anything… |
| [blender-environment-kits](../.agents/skills/blender-environment-kits/SKILL.md) | game, animation | Game environments in Blender 5.2 - terrain from noise or heightmaps (erosion, terraces, play areas, slope/height materials, 16-bit heightmaps + splat maps for UE/Un… |
| [blender-export-pipelines](../.agents/skills/blender-export-pipelines/SKILL.md) | game, animation | Export from Blender 5.2 with verified presets - Roblox (FBX/glTF, cages, R15, SurfaceAppearance), Unity (FBX, Humanoid), Unreal (FBX skeletal, Nanite, UCX), Godot/w… |
| [blender-eyes-mouth](../.agents/skills/blender-eyes-mouth/SKILL.md) | game, animation | Mandatory whenever a character needs real 3D eyes or a mouth with its insides instead of painted ones - "buat mata 3D", "bikin mata", "matanya masih nempel di tekst… |
| [blender-facial-shapekeys](../.agents/skills/blender-facial-shapekeys/SKILL.md) | game, animation | Facial rigs and shape keys in Blender 5.2 - ARKit 52 blendshapes, visemes for lip-sync, sculpting expressions, splitting symmetric shapes into Left/Right, mirroring… |
| [blender-flow-vids-director](../.agents/skills/blender-flow-vids-director/SKILL.md) | animation | Direct a long video scene from Blender 3D blocking to Google Vids: a bpy blocking scene (flat-matte room, colour-coded character blocks BLACK main / WHITE second /… |
| [blender-game-animation](../.agents/skills/blender-game-animation/SKILL.md) | game, animation | Rig and animate supplied characters in Blender, revise motion from references, and deliver editable sources plus a verified game export. |
| [blender-game-optimization](../.agents/skills/blender-game-optimization/SKILL.md) | game, animation | Optimize Blender assets for real-time engines - triangle/material/texture/bone budgets per platform (mobile, Roblox, web, VR, console, PC), LOD chains, decimation m… |
| [blender-geometry-nodes](../.agents/skills/blender-geometry-nodes/SKILL.md) | game, animation | Geometry Nodes in Blender 5.2 - fields, domains, attributes, instancing, zones (simulation/repeat/for-each), closures/bundles, lists, SDF grids, node tools, baking,… |
| [blender-hair-grooming](../.agents/skills/blender-hair-grooming/SKILL.md) | game, animation | Hair and fur in Blender 5.2 - hair curves on a surface, guides + interpolated children with the bundled hair node assets (clump, curl, noise, droop), density masks,… |
| [blender-hardsurface-modeling](../.agents/skills/blender-hardsurface-modeling/SKILL.md) | game, animation | Hard-surface and prop modeling in Blender 5.2 - blockout-to-detail flow, non-destructive modifier stacks (Mirror, Boolean Exact/Manifold, Bevel, Weighted Normal, Sm… |
| [blender-lighting-lookdev](../.agents/skills/blender-lighting-lookdev/SKILL.md) | game, animation | Lighting, cameras and look-dev in Blender 5.2 - studio 3-point and product lighting, HDRI environments, sun/sky exteriors, interiors, light linking, physically base… |
| [blender-mcp-character](../.agents/skills/blender-mcp-character/SKILL.md) | game, animation | Build a game character (or creature, prop) in Blender through the Blender MCP from the user's sketch or reference - modeling methods for each part, procedural textu… |
| [blender-pbr-materials](../.agents/skills/blender-pbr-materials/SKILL.md) | game, animation | Physically based materials in Blender 5.2 - metal/roughness rules, Principled BSDF inputs, color spaces (sRGB vs Non-Color), measured albedo/F0 values, texture-set… |
| [blender-pipeline-automation](../.agents/skills/blender-pipeline-automation/SKILL.md) | game, animation | Automate Blender 5.2 at scale - headless CLI flags, batch convert/inventory/run-any-skill-script over folders of .blend/.fbx/.glb/.obj/.usd, sharding, bpy pip modul… |
| [blender-rendering](../.agents/skills/blender-rendering/SKILL.md) | game, animation | Render with Blender 5.2 Cycles/EEVEE/Workbench - quality presets, GPU setup, adaptive sampling, denoising, light paths, color management (AgX, Khronos PBR Neutral,… |
| [blender-retopology-uv](../.agents/skills/blender-retopology-uv/SKILL.md) | game, animation | Retopology and UVs in Blender 5.2 - auto retopo (Quadriflow, Decimate, planar), deformation edge flow, seams, unwrap (Angle Based, Minimum Stretch, Smart), pixel-ma… |
| [blender-scene-setup](../.agents/skills/blender-scene-setup/SKILL.md) | game, animation | Set up and audit Blender scenes the way studios do - units and real-world scale, collection layout, naming conventions (SM_/SK_/T_/M_), origins, linking vs appendin… |
| [blender-sculpting](../.agents/skills/blender-sculpting/SKILL.md) | game, animation | Sculpting in Blender 5.2 - base-to-detail workflow, voxel remesh, dyntopo, multires, 5.x brush types, masks/face sets, symmetry, plus headless-safe procedural ops f… |
| [blender-simulation](../.agents/skills/blender-simulation/SKILL.md) | game, animation | Physics in Blender 5.2 - rigid bodies (density mass, shapes, bake to keys), classic cloth presets and pinning, new node-based Cloth/Hair Dynamics (XPBD, Collider, e… |
| [blender-stylized-npr](../.agents/skills/blender-stylized-npr/SKILL.md) | game, animation | Stylized / NPR looks in Blender 5.2 - toon and cel shading (bands, shadow tint, rim, hard specular), anime faces with custom normals, inverted-hull outlines with sm… |
| [blender-texture-baking](../.agents/skills/blender-texture-baking/SKILL.md) | game, animation | Bake texture maps in Blender 5.2 Cycles - high-to-low normal maps with cage/extrusion, AO, curvature, ID, thickness, base color/roughness/metallic from procedurals,… |
| [blender-texturing](../.agents/skills/blender-texturing/SKILL.md) | game, animation | Texture authoring in Blender 5.2 - smart-material layers (edge wear, cavity grime, dust, rust, roughness breakup) from curvature/AO masks, z-fight-safe decal and st… |
| [blender-time-of-day](../.agents/skills/blender-time-of-day/SKILL.md) | game, animation | Time of day and atmosphere in Blender 5.2 - measured sky + sun for dawn, morning, noon, golden hour, sunset, blue hour, overcast, night/moonlight with stars and cit… |
| [blender-video-editing](../.agents/skills/blender-video-editing/SKILL.md) | game, animation | Video in Blender 5.2 - Video Sequencer edits from Python (clips, image sequences, crossfades, titles, music fades, proxies, color management, H.264/AAC output) and… |
| [blender-walk-cycle](../.agents/skills/blender-walk-cycle/SKILL.md) | game, animation | Key a walk cycle by hand in the open Blender through the MCP, the way animators block it - contact, down, passing, up for each foot on frames 1 4 7 10 13 16 19 22 (… |
| [blender-weather-fx](../.agents/skills/blender-weather-fx/SKILL.md) | game, animation | Weather effects in Blender 5.2 - looping Geometry Nodes rain, snow, dust, ash and embers with ground hits and splashes, wet surfaces, puddles with animated ripples,… |
| [blender-workflow-recipes](../.agents/skills/blender-workflow-recipes/SKILL.md) | game, animation | End-to-end Blender 5.2 playbooks chaining the blender-* skills with QA gates - game props (mid-poly, high-to-low), game characters (sculpt/AI mesh to rigged, animat… |
| [cartoon-audio-short](../.agents/skills/cartoon-audio-short/SKILL.md) | animation | Membuat video kartun animasi vertikal 1080x1920 pendek lengkap dengan subtitle sinkron yang rapi. Menawarkan 10 ide, menulis naskah, lalu mengubah voiceover penggun… |
| [character-sheet-pipeline](../.agents/skills/character-sheet-pipeline/SKILL.md) | game, animation | Prepare strict-front character sheets, isolated parts and optional multiview references for 3D modeling from an approved image. |
| [colab-ai-setup](../.agents/skills/colab-ai-setup/SKILL.md) | any | Mandatory whenever the user asks to set up, install, build, make, train or run an AI or AI model ("pasangkan AI", "pasang AI", "buatkan AI", "bikin AI", chatbot, im… |
| [colab-gpu-rotation](../.agents/skills/colab-gpu-rotation/SKILL.md) | any | Mandatory whenever Google Colab reports a GPU usage limit ("Cannot connect to GPU backend", "You cannot currently connect to a GPU due to usage limits", "Tidak dapa… |
| [colab-save-local](../.agents/skills/colab-save-local/SKILL.md) | any | Mandatory whenever a Google Colab notebook is written or changed through the colab-mcp tools (add_code_cell, update_cell, run_code_cell and so on), even when the us… |
| [colored-manga-creator](../.agents/skills/colored-manga-creator/SKILL.md) | animation | Make full-color manga and webtoon pages end to end: synopsis and a per-panel chapter script, reusable character and background assets, a storyboard grid, panel imag… |
| [creative-edge](../.agents/skills/creative-edge/SKILL.md) | any | Mandatory for every creative decision, even when the user does not ask for creativity - game concepts and every GDD, game mechanics, levels and maps, UI screens, bu… |
| [deep-research](../.agents/skills/deep-research/SKILL.md) | any | Use this skill when the user's prompt requires (1) researching a topic across multiple sources, comparing options or alternatives, analyzing trends or history, unde… |
| [docx](../.agents/skills/docx/SKILL.md) | any | Use this skill whenever the user wants to create, read, edit, or manipulate Word documents (.docx) or Word templates (.dotx). Triggers include: any mention of Micro… |
| [elevenlabs-api](../.agents/skills/elevenlabs-api/SKILL.md) | any | Mandatory for every song, music track, sound effect, ambience, foley, UI sound and other non-character audio, even when the user does not mention ElevenLabs or the… |
| [fal-ai-generation](../.agents/skills/fal-ai-generation/SKILL.md) | any | Generate and edit images, create video, audio, 3D assets or material maps through fal.ai MCP or the Python queue client. Use for fal model discovery, reference uplo… |
| [feature-handoff](../.agents/skills/feature-handoff/SKILL.md) | any | Prepare a precise handoff for an agent or developer implementing a feature, continuing a task or reviewing a finished change. |
| [film-voice-cast](../.agents/skills/film-voice-cast/SKILL.md) | animation | Final stage of a film or animation made from generated clips: join every clip first, then clean the joined film's voices on Cleanvoice (https://app.cleanvoice.ai/be… |
| [game-animation-integration](../.agents/skills/game-animation-integration/SKILL.md) | game | Integrate approved character clips into a game's movement and combat systems, including turn compensation, gait phase, event timing and interruptions. Use after ani… |
| [game-audio-workflow](../.agents/skills/game-audio-workflow/SKILL.md) | game | Build and review game sound banks, map chosen takes to real events, and prepare or verify runtime playback with timing, repetition and mix limits. Routes every soun… |
| [game-level-design](../.agents/skills/game-level-design/SKILL.md) | game | Turn a game-level brief or existing scene snapshot into a reviewable spatial plan, then apply approved changes with coordinate, navigation and scene checks. Use for… |
| [game-ui-workflow](../.agents/skills/game-ui-workflow/SKILL.md) | game | Design and implement game HUDs, menus, icons and portrait systems from visual proposals through reusable engine assets and input checks. Use when a game interface n… |
| [game-vfx-workflow](../.agents/skills/game-vfx-workflow/SKILL.md) | game | Develop game effects from visual references and motion studies through an engine handoff, with event timing, lifecycle, readability and native review. Use for comba… |
| [gameplay-visual-review](../.agents/skills/gameplay-visual-review/SKILL.md) | game | Verify a visual game change using controlled native captures, targeted behavioral checks and a reviewable evidence record. Use for animation, VFX, HUD or scene chan… |
| [gdd-bahasa-indonesia](../.agents/skills/gdd-bahasa-indonesia/SKILL.md) | game | Menulis setiap GDD (game design document) di workspace ini dalam bahasa Indonesia yang natural dan bisa dibangun, bukan terjemahan kaku. Wajib dipakai setiap kali p… |
| [google-drive](../.agents/skills/google-drive/SKILL.md) | any | Upload, download, list, search and organize files in the user's Google Drive using Mr. Mak's gdrive MCP tools (gdrive_status, gdrive_upload, gdrive_mkdir, gdrive_li… |
| [higgsfield-workflow](../.agents/skills/higgsfield-workflow/SKILL.md) | any | Use the official Higgsfield CLI or its Blender integration to discover models, generate requested assets and resume recorded jobs. |
| [image-reference-workflow](../.agents/skills/image-reference-workflow/SKILL.md) | any | Explore image concepts and make faithful edits of accepted references for 3D or creative production, with explicit model choices and visual review. |
| [img2threejs](../.agents/skills/img2threejs/SKILL.md) | game, animation | Turn an object or character reference image into a quality-gated, animation-ready procedural Three.js model built in code. Use for image-to-3D reconstruction, detai… |
| [klip-studio](../.agents/skills/klip-studio/SKILL.md) | any | Edit, assemble, subtitle, color-grade, apply effects or transitions, match a reference video style, and export videos in Mr. Mak's local Klip Studio editor (project… |
| [materials-to-game](../.agents/skills/materials-to-game/SKILL.md) | game, animation | Create or apply material maps and bake a textured high-poly mesh onto a game mesh, with channel, UV and export checks. |
| [minimax-audio](../.agents/skills/minimax-audio/SKILL.md) | any | Mandatory for every character voice (dialogue, NPC lines, unit barks, grunts, screams, mascot reactions, narrator-character lines), made live on the MiniMax Audio w… |
| [motion-reference-workflow](../.agents/skills/motion-reference-workflow/SKILL.md) | game, animation | Optional workflow (use only when the user explicitly requests motion reference videos or mocap extraction; Mr. Mak's default animation pipeline keys clips by hand i… |
| [pdf](../.agents/skills/pdf/SKILL.md) | any | Use this skill whenever the user wants to do anything with PDF files. This includes reading or extracting text/tables from PDFs, combining or merging multiple PDFs… |
| [plan](../.agents/skills/plan/SKILL.md) | any | Turn a broad project request into a small actionable plan with concrete deliverables, dependencies and acceptance checks. |
| [pptx](../.agents/skills/pptx/SKILL.md) | any | Use this skill any time a .pptx or .potx file is involved in any way — as input, output, or both. This includes: creating slide decks, pitch decks, or presentations… |
| [remotion-best-practices](../.agents/skills/remotion-best-practices/SKILL.md) | animation | Router for all Remotion programmatic React video skills (bundled in subfolders): project creation, React markup & animations, captions/SRT/subtitles, Studio interac… |
| [reverse-engineer-anything](../.agents/skills/reverse-engineer-anything/SKILL.md) | any | Reverse engineer native, managed, Electron/JavaScript, packaged, firmware, and browser targets with REA. Use shipped-artifact or requested runtime evidence to expla… |
| [roblox-game](../.agents/skills/roblox-game/SKILL.md) | game | Expert Roblox game development companion — Luau, Roblox Studio, MCP integration, simulator, tycoon, obby, RPG, horror, battle royale, game design, security, perform… |
| [roblox-gdd-ship](../.agents/skills/roblox-gdd-ship/SKILL.md) | game | Mandatory for every Roblox game, from the first GDD line to the live release, even when the user does not mention it. The GDD has no lobby, menu or anything else th… |
| [roblox-lobby-private-server](../.agents/skills/roblox-lobby-private-server/SKILL.md) | game | Mandatory whenever a Roblox game has BOTH a lobby/hub and a play area ("ada lobby dan tempat main"): Main Server (Start Place) = public Lobby, Play Area = Sub-Place in a Reserved Private Server only, with anti-swap locks so they never get swapped. |
| [roblox-npc-map-design](../.agents/skills/roblox-npc-map-design/SKILL.md) | game | Build Roblox NPCs that actually work (R6/R15 Humanoid rig, server-authoritative AI, PathfindingService, patrol/chase/attack, dialogue, spawning, performance) and de… |
| [roblox-npc-only](../.agents/skills/roblox-npc-only/SKILL.md) | game | Mandatory for EVERY Roblox NPC, character, animation, prop, weapon, vehicle, or world asset in a Roblox game — 100% INSIDE Roblox Studio ONLY (zero Blender, zero Hyper3D/external AI 3D), matching the reference image or default Roblox R6/R15. |
| [roblox-open-cloud](../.agents/skills/roblox-open-cloud/SKILL.md) | game | Full-access Roblox Open Cloud automation via `.env` API key — Audio/Decal/Model uploads with instant `asset-permissions` Experience grants, creator ownership checks, place publishing, DataStores, MemoryStores, MessagingService, Luau Cloud Execution, monetization, and analytics. |
| [roblox-place-cards](../.agents/skills/roblox-place-cards/SKILL.md) | game | Mandatory when GDD PDFs for a Roblox game split over several places arrive: one game card per place from the file names (any number of places), PDF as the GDD tab; a place GDD is read only when the user names that place, otherwise ask "Place berapa?". |
| [simple-image-prompts](../.agents/skills/simple-image-prompts/SKILL.md) | any | Write every image prompt as a short plain caption — a subject plus a few design words, like "gadis penyihir rambut putih, jubah ungu, 3 sudut depan samping belakang… |
| [skill-creator](../.agents/skills/skill-creator/SKILL.md) | any | Create new skills, modify and improve existing skills, and measure skill performance. Use when users want to create a skill from scratch, edit, or optimize an exist… |
| [ui-taste](../.agents/skills/ui-taste/SKILL.md) | any | Mandatory before building, restyling or reviewing any user interface - web and landing pages, app screens, dashboards, desktop panels (Mr. Mak, Klip Studio, Mak Bud… |
| [video-watch](../.agents/skills/video-watch/SKILL.md) | any | Inspect a local or publicly accessible video through sampled scene frames, timestamps and a visual report, especially for motion and 3D reference analysis. |
| [voice-dictation-setup](../.agents/skills/voice-dictation-setup/SKILL.md) | any | Help configure optional dictation into terminals and other apps, with the Whisper speech model run in Google Colab and only a small recorder and hotkey client on th… |
| [workspace-authoring](../.agents/skills/workspace-authoring/SKILL.md) | any | Create or maintain Workspace cards, report tabs and Markdown deliverables with consistent styling, working media previews and clear project organization. |
| [xlsx](../.agents/skills/xlsx/SKILL.md) | any | Use this skill any time a spreadsheet file is the primary input or output. This means any task where the user wants to: open, read, edit, or fix an existing .xlsx,… |
| [youtube-learn](../.agents/skills/youtube-learn/SKILL.md) | any | Mandatory whenever the user gives one or more YouTube links (youtube.com, youtu.be, shorts) and wants the agent to watch, study or learn from them, or to turn a tut… |

## Game production in 0.4.14

The six new game workflows connect concept work to implementation. They describe
how to inspect an existing project, preserve accepted work, hand over exact
event markers and review the result in the engine. They contain no private game
assets, character names, fixed balance values or personal working preferences.
Examples are illustrative; the receiving project's rules remain authoritative.

Blender animation now covers multiple Action owners, slots, bind-basis checks
and portable clip exports. Motion references keep a stable take ledger and
separate appearance transfer from mocap. Handoffs separate a selected proposal,
implementation, agent verification and user acceptance. The routing skill helps
an agent choose among these workflows.

These are instructions for agents, not bundled editor integrations. Use your
existing Unity or Blender connection, and check its available operations.
Generation is optional. A skill does not install an engine, connect an MCP
server or perform paid work by itself.

## Use the skills in another project

The release includes a separate **Mr-Mak-Skills-0.4.14.zip**. Extract it to a
temporary folder, then ask your agent to read `SKILLS-README.md` and copy only
the chosen modules and their dependencies into your project. Keep full skill
folders, including scripts, references and licences. The ZIP includes complete
Codex and Claude copies; no global installation or symlink is required.

The eight original creative modules and six new game workflows can be copied
with their own local resources. Preserve any referenced sibling skill when you
choose to use it. Keep the full img2threejs folder and its licences.

Workspace authoring, video inspection and dictation setup also reference this
repository's processes, knowledge and scripts. Copy those referenced files when
extracting a module; the ZIP includes these support files and shared report
assets. Merge them with an existing project instead of replacing its instructions,
reports or shared styles. Planning and handoff skills use the receiving project's
conventions. The standalone pack contains no Workspace cards or application.

A skill does not authenticate a provider or install a tool. Follow its setup
references and bring your own account. Credentials and raw paid-job receipts
must stay outside a shared skill pack.

For an existing Mr. Mak installation, see the
[update guide](https://github.com/witnesstodark/mr-mak-workspace/blob/main/docs/updating.md). Installing the
desktop update alone does not put new skills into your repository.
