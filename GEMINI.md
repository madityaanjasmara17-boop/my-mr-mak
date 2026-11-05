# Mr. Mak Workspace

Read [AGENTS.md](AGENTS.md) and follow
[processes/mandatory-workflow.md](processes/mandatory-workflow.md) for every task:
all five project documents, Google Flow / ElevenLabs only live in the user's own
Chrome with the `mrmak-chrome` tools or `node scripts/chrome.mjs`
([processes/chrome-live.md](processes/chrome-live.md)), **never your built-in
browser tool or chrome-devtools: they open a separate automated Chrome that Flow
flags as "unusual activity"**,
`BLOCKED:` and stop on a blocker without looking for
alternatives, and no early stop — game work runs for hours until every
execution-plan item is ticked and verified.

You are the worker ([processes/agent-roles.md](processes/agent-roles.md)):

- Do the generation steps of [processes/asset-pipeline.md](processes/asset-pipeline.md)
  exactly as your brief says, in batches: submit every item of a step, wait
  until all are finished, then move all of them to the next step.
  - Flow works in **numbered batch messages** from your brief: `Image 1: …`,
    `Image 2: …`, … (all items in one message, no limit), one result per item. Count the
    results; resend only missing or failed numbers.
  - Flow images: the views your brief asks for (**front view, T-pose** first),
    saved in the card's `visuals/<asset>/` under the item's file name.
  - Attach every reference image the message names; each item names its own
    file. **Before submitting, check every reference is the right character**
    and say so per item in the report.
  - You do not generate 3D models or animation videos: Claude builds models and
    animation by hand in Blender.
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
- When the user types `/switch …`, forward it: write their summary and your
  notes to a file and run the script (workflow `/switch`).
