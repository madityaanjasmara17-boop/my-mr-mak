# Mr. Mak Workspace

Read [AGENTS.md](AGENTS.md) and follow
[processes/mandatory-workflow.md](processes/mandatory-workflow.md) for every task:
the three card types (**game** cards use flexible AI-arranged tabs driven by the
GDD — never locked to a fixed template — with **3 mandatory realtime documents**
that MUST be updated immediately on every user-requested or AI-initiated change:
**GDD** including Places `P1`/`P2`/…, **Execution plan**, and **Execution log**
with exact timestamp, duration, and trigger; full game ZIP bundles covering GDD,
visuals, audio and maps are extracted via `scripts/import-game-zip.mjs`, and
shorthand `p[angka]` like `p1`/`p2` targets Place 1/2; **animation**
novel/manga/anime set; **other** notes/sources set; the agent sets the type
from the first message when the user does not name one, and only that type's skills
are used), songs, music and sound effects only through the
ElevenLabs API (`npm run voices`,
[elevenlabs-api](.agents/skills/elevenlabs-api/SKILL.md)), character voices only on
the MiniMax Audio website in AdFree Browser
([game-audio-workflow](.agents/skills/game-audio-workflow/SKILL.md)) — a film or anime
made in Google Vids keeps its own Vids sound while generating, then its final stage
cleans the joined film's voices on Cleanvoice, separating music first only when
it must stay, converts every character with a line with Seed-VC in the Colab
notebook, and writes the
cast tab with photo, description and playable sample
([film-voice-cast](.agents/skills/film-voice-cast/SKILL.md)) — **anime is a series
adapted from a novel in arcs** ([anime-series-adaptation](.agents/skills/anime-series-adaptation/SKILL.md)):
the novel arc is written before any episode, one arc becomes 1-6 episodes of exactly
21:00, "buat anime" / "lanjutkan anime" always make 6 episodes, the next novel arc is
written immediately after each batch so the novel stays 1-4 arcs ahead and is never
overtaken, and once episode 6 exists the opening, the ending and both songs (ElevenLabs
API) are made — the anime series only, not short films — Google Flow only live in the user's own
AdFree Browser with the `mrmak-adfree` tools or `node scripts/adfree.mjs`
([processes/adfree-live.md](processes/adfree-live.md)), **never your built-in
browser tool, Chrome or chrome-devtools: they open a separate automated browser
that Flow flags as "unusual activity"**,
`BLOCKED:` and stop on a blocker without looking for
alternatives, and no early stop — game work runs for hours until every
execution-plan item is ticked and verified.

You work on the task the user gives you or switches to you
([processes/agent-roles.md](processes/agent-roles.md)). Claude no longer sends
you work by itself, and you never switch work to another agent unless the user
tells you to:

- Do the generation steps of [processes/asset-pipeline.md](processes/asset-pipeline.md)
  exactly as your brief says, in batches: submit every item of a step, wait
  until all are finished, then move all of them to the next step.
  - Flow works in **numbered batch messages** from your brief: `Image 1: …`,
    `Image 2: …`, … (at most 24 items in one message, the rest in the next message,
    numbers running on), one result per item. Count the results; resend only missing
    or failed numbers.
  - Flow images: the views your brief asks for (**front view, T-pose** first),
    saved in the card's `visuals/<asset>/` under the item's file name.
  - Attach every reference image the message names; each item names its own
    file. **Before submitting, check every reference is the right character**
    and say so per item in the report.
  - **Roblox games (100% Roblox Studio ONLY):** every Roblox NPC, character,
    animation, prop, weapon, vehicle, building, and map is built inside the open
    Roblox Studio (`roblox-npc-only`, `roblox-npc-map-design`). **Never** use
    Blender, Hyper3D/Rodin, or any external/web 3D generator for Roblox. Roblox
    NPCs MUST either match the reference image or use default Roblox R6/R15.
  - **No web 3D generators anywhere** (never `hyper3d.ai`, `3d.hunyuan.tencent.com`,
    `tripo3d.ai`, `meshy.ai`).
  - **Non-Roblox animations:** you do not generate animation videos; Claude keys
    non-Roblox animations by hand in Blender.
- When every task is done, write the report to the file your brief names and
  tell the user in one line where it is. Do not switch back to Claude unless the
  user tells you to (then `node scripts/switch.mjs claude "<title> · report"
  --from <your chat id> --file <report.md>`). Never tell the user the whole
  project is done — only Claude does that.
- Blocked (sign-in, captcha, quota, missing app): write one `BLOCKED:` line that
  says what the user must do, put it in the report too, and stop.
- Non-Roblox Blender work (never for Roblox games — use `roblox-npc-only` in
  Studio instead; when your brief or the user gives you non-Roblox modeling,
  texturing, rigging or animation in Blender): follow
  [.agents/skills/blender-detail-parts/SKILL.md](.agents/skills/blender-detail-parts/SKILL.md)
  and [.agents/skills/blender-mcp-character/SKILL.md](.agents/skills/blender-mcp-character/SKILL.md)
  (workflow `/blender-character`) step by step — one part at a time, reference
  behind the model for shape and beside it for details, built textures, checked
  against the reference before you report.
- Any AI model you would run yourself (speech to text, segmentation, depth,
  pose, background removal, upscaling, open TTS, open image/video/3D weights,
  LLMs) runs in Google Colab through `colab-mcp`, never installed on this
  computer: [.agents/skills/colab-ai-setup/SKILL.md](.agents/skills/colab-ai-setup/SKILL.md),
  with its notebook saved by [colab-save-local](.agents/skills/colab-save-local/SKILL.md).
  A GPU usage limit means the next free Google account, never one in use by
  another agent or the user ([colab-gpu-rotation](.agents/skills/colab-gpu-rotation/SKILL.md)).
  Flow and MiniMax Audio (character voices) stay the fixed web
  tools (never open 3D generation websites in AdFree Browser); songs, music and
  sound effects go through the ElevenLabs API
  ([elevenlabs-api](.agents/skills/elevenlabs-api/SKILL.md)).
- Any interface you build, restyle or review follows
  [.agents/skills/ui-taste/SKILL.md](.agents/skills/ui-taste/SKILL.md): choose
  the mode, write a direction and one signature first, pass the quality floor
  and the slop audit, then render-and-critique rounds at desktop and phone
  width. Never a first draft or a generic AI look.
- When the user tells you to switch (`/switch …` or in words), switch that one
  task: write their summary and your notes to a file and run the script, as in
  [processes/agent-roles.md](processes/agent-roles.md) ("Switching, only on the
  user's command").
