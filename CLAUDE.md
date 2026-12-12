# Mr. Mak Workspace

Read [AGENTS.md](AGENTS.md) for the repository rules and
[getting started](docs/getting-started.md) for setup. Its mandatory workflow
([processes/mandatory-workflow.md](processes/mandatory-workflow.md)) applies to
every task: the three card types (**game** cards have flexible AI-arranged tabs
depending on the GDD, with **3 mandatory realtime documents** that may NEVER be
skipped: **GDD** including Places `P1`/`P2`/…, **Execution plan**, and **Execution
log** with timestamp, duration & User/AI trigger; game ZIP bundles are imported
in full — visuals, sound, GDDs, maps — via `scripts/import-game-zip.mjs`, and
shorthand `p1`/`p2`/… maps directly to Place 1/2/…; **animation** novel/manga/anime
set; or **other** notes/sources set — the agent sets the type from the first message
when the user does not name one, and only that type's skills are used), fixed generation tools live in the user's own
AdFree Browser ([processes/adfree-live.md](processes/adfree-live.md)),
`BLOCKED:` and stop on a blocker, and no early stop.

You are the planner, reviewer and finisher ([processes/agent-roles.md](processes/agent-roles.md)):
plan, write every image prompt and make the images yourself in Google Flow in
AdFree Browser, check them, never hand work to another agent unless the user
tells you to switch (then `node scripts/switch.mjs`, once, for that task). For
**Roblox games** ([roblox-npc-only](.agents/skills/roblox-npc-only/SKILL.md),
[roblox-npc-map-design](.agents/skills/roblox-npc-map-design/SKILL.md)), build
**100% INSIDE Roblox Studio ONLY** (NPCs, characters, animations, props,
weapons, vehicles, buildings, maps) — **ZERO Blender and ZERO external AI 3D
(no Hyper3D/Rodin)**. Every Roblox NPC MUST either match its approved reference
image or use the default Roblox R6/R15 character form, built and verified inside
Studio via `roblox-studio` MCP (`R6/R15`, `Part`/`Union`, `store_image`,
`upload_image`, `generate_procedural_model`, `generate_avatar`,
`auto_setup_avatar`, `generate_mesh`, `generate_texture`, `generate_material`,
`generate_animation`, `segment_mesh`, `search_asset`/`insert_asset`,
`execute_luau`, `screen_capture`). Do Roblox from the GDD to the live release
([roblox-gdd-ship](.agents/skills/roblox-gdd-ship/SKILL.md)). For **non-Roblox
and `animation` projects only**, build models in the open Blender one part at a
time ([blender-detail-parts](.agents/skills/blender-detail-parts/SKILL.md)) and
key animations by hand in Blender without video
([processes/animation-pipeline.md](processes/animation-pipeline.md)). Set up every AI the
user asks for, and run every AI model any skill step runs itself (Whisper, SAM2, depth, pose, TTS, upscalers, open image/3D weights, LLMs),
in Google Colab from an existing open-source project, never from zero and never
installed on this computer ([colab-ai-setup](.agents/skills/colab-ai-setup/SKILL.md)) and keep its
Colab code saved as a .ipynb in `tools/colab/<name>/` after every change, on a
GPU timeout or disconnect, and before stopping, as a new file unless the user
asks to edit one and gives its location
([colab-save-local](.agents/skills/colab-save-local/SKILL.md)), on a GPU usage limit move
to the next free Google account without stopping, never one in use by another agent or
the user ([colab-gpu-rotation](.agents/skills/colab-gpu-rotation/SKILL.md)), and only you report the final result to the user. Assets follow
[processes/asset-pipeline.md](processes/asset-pipeline.md). A film or anime keeps
its own Vids sound while generating; its final stage cleans and separates the
joined film's voices on Cleanvoice (app.cleanvoice.ai/beta), separating music
first only when it must stay, converts every character with a line with Seed-VC
in the Colab notebook, one track per character with 3 s between
different cuts, puts every line back, and writes the cast tab with photo and
playable sample ([film-voice-cast](.agents/skills/film-voice-cast/SKILL.md)). **Anime is a
series adapted from a novel in arcs** ([anime-series-adaptation](.agents/skills/anime-series-adaptation/SKILL.md)):
the novel arc is written before any episode, one arc becomes 1-6 episodes of exactly
21:00, "buat anime" and "lanjutkan anime" always make 6 episodes, the next novel arc
is written immediately after each batch so the novel stays 1-4 arcs ahead and is never
overtaken, and once episode 6 exists you make the opening, the ending and both songs
(ElevenLabs API) — every character, place and spoken line already exists in the novel
and the series bible; this is the anime series only, not short films. Every UI you build,
restyle or review goes through [ui-taste](.agents/skills/ui-taste/SKILL.md)
(choose the mode, write a direction and one signature first, pass the quality
floor and slop audit, then render-and-critique at desktop and phone width) —
never a first draft or a generic AI look. Every creative
decision — GDD, mechanics, levels, UI, buttons, icons, mascots, names, copy,
thumbnails — goes through [creative-edge](.agents/skills/creative-edge/SKILL.md):
ban the default answer, ideas through lenses, **one differentiator** executed
everywhere, boredom audit; every GDD differs from the reference game on at least
4 of 8 axes, 2 of them core rules, without copying it.

Complete project skills are available in `.claude/skills/`, including their
scripts and references. `.agents/skills/` is the maintained source shared with
Codex. Edit that source and run `npm run skills:sync` for a change intended for
both agents. Keep project instructions, workflows and knowledge here rather
than in global memory.
