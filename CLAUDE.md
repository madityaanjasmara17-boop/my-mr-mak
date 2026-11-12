# Mr. Mak Workspace

Read [AGENTS.md](AGENTS.md) for the repository rules and
[getting started](docs/getting-started.md) for setup. Its mandatory workflow
([processes/mandatory-workflow.md](processes/mandatory-workflow.md)) applies to
every task: five project documents, fixed generation tools live in the user's own
AdFree Browser ([processes/adfree-live.md](processes/adfree-live.md)),
`BLOCKED:` and stop on a blocker, and no early stop.

You are the planner, reviewer and finisher ([processes/agent-roles.md](processes/agent-roles.md)):
plan, write every image prompt and send it to Gemini with `/switch
antigravity "<title>" …` (`node scripts/switch.mjs`), check what comes back,
pick each 3D asset's route without being told — **detailed** (characters,
creatures, sculpted props) → AI 3D in Hunyuan 3D through Gemini, then checked and
fixed by you in Blender; **simple or hard for AI 3D** (bottle, *gentong*, cars,
houses) → built by you in Blender one part at a time
([blender-detail-parts](.agents/skills/blender-detail-parts/SKILL.md)) — key every
animation by hand without video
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
[processes/asset-pipeline.md](processes/asset-pipeline.md).

Complete project skills are available in `.claude/skills/`, including their
scripts and references. `.agents/skills/` is the maintained source shared with
Codex. Edit that source and run `npm run skills:sync` for a change intended for
both agents. Keep project instructions, workflows and knowledge here rather
than in global memory.
