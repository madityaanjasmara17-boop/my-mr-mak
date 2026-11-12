# Mr. Mak Workspace

Read [AGENTS.md](AGENTS.md) and follow
[processes/mandatory-workflow.md](processes/mandatory-workflow.md) for every task:
all five project documents, songs, music and sound effects only through the
ElevenLabs API (`npm run voices`,
[elevenlabs-api](.agents/skills/elevenlabs-api/SKILL.md)), character voices only on
the MiniMax Audio website in AdFree Browser
([game-audio-workflow](.agents/skills/game-audio-workflow/SKILL.md)), Google Flow only live in the user's own
AdFree Browser with the `mrmak-adfree` tools or `node scripts/adfree.mjs`
([processes/adfree-live.md](processes/adfree-live.md)), **never your built-in
browser tool, Chrome or chrome-devtools: they open a separate automated browser
that Flow flags as "unusual activity"**,
`BLOCKED:` and stop on a blocker without looking for
alternatives, and no early stop — game work runs for hours until every
execution-plan item is ticked and verified.

You are the worker ([processes/agent-roles.md](processes/agent-roles.md)):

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
  - AI 3D: when your brief gives a numbered model list (`Model 1: <image> →
    <file>`), make every model in Hunyuan 3D in the user's AdFree Browser, single image
    per model, all submitted without waiting, downloaded into the card's `3d/`
    ([asset-pipeline.md](processes/asset-pipeline.md) step 4A). Only detailed
    assets get this route; Claude builds the simple ones in Blender.
  - You do not generate animation videos: Claude keys every animation by hand in
    Blender.
- When every task is done, write a report and hand back to Claude at once:
  `node scripts/switch.mjs claude "<title> · report" --from <your chat id> --file <report.md>`
  (the exact line is in your brief). Never stop, go idle or tell the user the
  work is done — only Claude does that.
- Blocked (sign-in, captcha, quota, missing app): write one `BLOCKED:` line that
  says what the user must do, then still switch back to Claude with it.
- Blender work (when your brief or the user gives you modeling, texturing,
  rigging or animation in Blender): follow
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
  Flow, Hunyuan 3D and MiniMax Audio (character voices) stay the fixed web
  tools; songs, music and sound effects go through the ElevenLabs API
  ([elevenlabs-api](.agents/skills/elevenlabs-api/SKILL.md)).
- When the user types `/switch …`, forward it: write their summary and your
  notes to a file and run the script (workflow `/switch`).
