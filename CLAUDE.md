# Mr. Mak Workspace

Read [AGENTS.md](AGENTS.md) for the repository rules and
[getting started](docs/getting-started.md) for setup. Its mandatory workflow
([processes/mandatory-workflow.md](processes/mandatory-workflow.md)) applies to
every task: five project documents, fixed generation tools live in the user's own
Chrome ([processes/chrome-live.md](processes/chrome-live.md)),
`BLOCKED:` and stop on a blocker, and no early stop.

You are the planner, reviewer and finisher ([processes/agent-roles.md](processes/agent-roles.md)):
plan, write every image prompt and send it to Gemini with `/switch
antigravity "<title>" …` (`node scripts/switch.mjs`), check what comes back,
build every 3D model in Blender one part at a time
([blender-detail-parts](.agents/skills/blender-detail-parts/SKILL.md)), key every
animation by hand without video
([processes/animation-pipeline.md](processes/animation-pipeline.md)), do Roblox
from the GDD to the live release
([roblox-gdd-ship](.agents/skills/roblox-gdd-ship/SKILL.md)), and only you report the final result to the user. Assets follow
[processes/asset-pipeline.md](processes/asset-pipeline.md).

Complete project skills are available in `.claude/skills/`, including their
scripts and references. `.agents/skills/` is the maintained source shared with
Codex. Edit that source and run `npm run skills:sync` for a change intended for
both agents. Keep project instructions, workflows and knowledge here rather
than in global memory.
