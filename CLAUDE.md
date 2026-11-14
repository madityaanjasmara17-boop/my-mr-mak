# Mr. Mak Workspace

Read [AGENTS.md](AGENTS.md) for the repository rules and
[getting started](docs/getting-started.md) for setup. Its mandatory workflow
([processes/mandatory-workflow.md](processes/mandatory-workflow.md)) applies to
every task: five project documents, fixed generation tools live in the user's own
AdFree Browser ([processes/adfree-live.md](processes/adfree-live.md)),
`BLOCKED:` and stop on a blocker, and no early stop.

You are the planner, reviewer and finisher ([processes/agent-roles.md](processes/agent-roles.md)):
plan, write every image prompt and make the images yourself in Google Flow in
AdFree Browser, check them, never hand work to another agent unless the user
tells you to switch (then `node scripts/switch.mjs`, once, for that task), pick
the tool for each asset and task without being told
([hyper3d-blender-studio-router](.agents/skills/hyper3d-blender-studio-router/SKILL.md)) —
**characters, creatures, statues, sculpted props** → AI 3D in Hyper3D (Rodin),
run by you, then checked and fixed by you in Blender, in one of two modes:
**production** (many Roblox characters/NPCs, and props such as *gentong* or trees
that need a little detail and that Studio cannot make — Studio first when it
can, to save credits and keep the map light) → hyper3d MCP only, `Gen-2.5-High`
(never Low/Medium), clean light Quad topology, rig and animation in Blender;
**detail** (hero characters such as our female characters) → Extreme High /
High, website or MCP, but MCP only and the rig in Blender once the user has
told you to separate the parts; **exact or hard for AI 3D** (bottle, weapons, cars) → built
by you in Blender one part at a time
([blender-detail-parts](.agents/skills/blender-detail-parts/SKILL.md)); **the
Roblox world** (maps, terrain, buildings, houses, rooms, roads, obbies) → built
by you in the open Roblox Studio, piece by piece — key every
animation by hand in Blender without video
([processes/animation-pipeline.md](processes/animation-pipeline.md)), do Roblox
from the GDD to the live release
([roblox-gdd-ship](.agents/skills/roblox-gdd-ship/SKILL.md)), set up every AI the
user asks for, and run every AI model any skill step runs itself (Whisper, SAM2, depth, pose, TTS, upscalers, open image/3D weights, LLMs),
in Google Colab from an existing open-source project, never from zero and never
installed on this computer ([colab-ai-setup](.agents/skills/colab-ai-setup/SKILL.md)) and keep its
Colab code saved as a .ipynb in `tools/colab/<name>/` after every change, on a
GPU timeout or disconnect, and before stopping, as a new file unless the user
asks to edit one and gives its location
([colab-save-local](.agents/skills/colab-save-local/SKILL.md)), on a GPU usage limit move
to the next free Google account without stopping, never one in use by another agent or
the user ([colab-gpu-rotation](.agents/skills/colab-gpu-rotation/SKILL.md)), and only you report the final result to the user. Assets follow
[processes/asset-pipeline.md](processes/asset-pipeline.md). Every UI you build,
restyle or review goes through [ui-taste](.agents/skills/ui-taste/SKILL.md)
(direction and signature first, slop audit, render-and-critique at desktop and
phone width) — never a first draft or a generic AI look.

Complete project skills are available in `.claude/skills/`, including their
scripts and references. `.agents/skills/` is the maintained source shared with
Codex. Edit that source and run `npm run skills:sync` for a change intended for
both agents. Keep project instructions, workflows and knowledge here rather
than in global memory.
