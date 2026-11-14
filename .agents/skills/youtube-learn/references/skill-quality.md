# What makes a learned skill good

Check the new or improved skill against every line before the try and again
after it. Fix the skill, not the checklist.

## Triggers

- The `description` names the ability and the moments to use it, with the
  words the user types (Indonesian and English), so the agent loads it without
  being told the skill's name.
- It does not steal triggers from an existing skill; overlapping skills point
  to each other.

## Followable

- Steps are numbered, in the order they are done, each one an action an agent
  can take with the tools this workspace has (Blender MCP, Roblox Studio MCP,
  AdFree Browser, Colab, scripts in the repo).
- Every vague word from the video is replaced by a number, a setting, a menu
  path or a picture to compare against: frames at a stated fps, distances,
  angles, counts, names.
- The starting state is stated (what scene, rig, file, settings), and how to
  get there if it does not exist yet.
- Each stage ends with a check: what to look at and what right looks like.
- A mistakes table: symptom → cause → fix.
- "Done" is defined.

## True

- Every fact traces to a timestamp in `references/sources.md`, the official
  docs, or the try. Nothing important rests on an unchecked `INFERRED` note.
- Version gaps are translated (old UI or API → what this workspace uses).
- Disagreements between sources are written down with the choice and reason.

## Fits this workspace

- No step breaks [AGENTS.md](../../../../AGENTS.md): hand-keyed animation in the
  open Blender, the tool routes, AI in Colab, fixed web tools in AdFree
  Browser, `BLOCKED:` on blockers.
- Reuses existing skills and scripts instead of repeating them; links to them.
- English, own words, no long transcript passages, no invented limits the
  user did not ask for.

## Proven

- An agent did the smallest real version of the goal from the skill alone and
  the result matched the video's result at the moments the skill names.
- Gaps found in the try were fixed in the skill.
- `npm run skills:sync` was run and `docs/skills.md` lists the skill.
