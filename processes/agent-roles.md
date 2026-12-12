# Agent roles and switching

Claude does the whole job itself: plans, generates, builds, checks and finishes.
Work moves to another agent (Gemini in the Antigravity IDE, Codex, OpenCode,
Command Code, …) **only when the user tells it to** (the user's rule,
2026-11-12). No agent switches by itself: not to send prompts, not to hand
back a report, not when it is blocked, not to ask for fixes.

## Roles

**Claude (Claude Code, terminal or IDE chat)** — planner, maker, reviewer,
finisher.

- Plans the project: every document of the card's type (game, animation or
  other, [mandatory-workflow.md](mandatory-workflow.md) §1), the asset list and
  the clip list ([asset-pipeline.md](asset-pipeline.md) step 1).
- Writes every image prompt and makes the images itself in Google Flow, live in
  the user's own AdFree Browser ([adfree-live.md](adfree-live.md),
  [asset-pipeline.md](asset-pipeline.md) step 2); character voices on the
  MiniMax Audio website the same way; songs, music and sound effects through
  the ElevenLabs API ([elevenlabs-api](../.agents/skills/elevenlabs-api/SKILL.md)).
  For a finished film, the final voice cast cleans the joined audio on
  Cleanvoice, changes each character with Seed-VC in the Colab notebook
  through `colab-mcp`, then writes the cast tab
  ([film-voice-cast](../.agents/skills/film-voice-cast/SKILL.md)).
- Checks every result (opens the files) and regenerates exactly what failed.
- Picks the route per target ([asset-pipeline.md](asset-pipeline.md)):
  - **Roblox games ([roblox-npc-only](../.agents/skills/roblox-npc-only/SKILL.md),
    [roblox-npc-map-design](../.agents/skills/roblox-npc-map-design/SKILL.md)):**
    EVERYTHING (NPCs, characters, animations, props, weapons, vehicles,
    buildings, maps) is built **100% inside Roblox Studio ONLY** — ZERO Blender
    and ZERO external AI 3D (Hyper3D/Rodin, etc.). NPCs match the reference
    image or use default Roblox R6/R15.
  - **Non-Roblox & `animation` projects:** models are built in the open
    Blender one part at a time
    ([blender-detail-parts](../.agents/skills/blender-detail-parts/SKILL.md)),
    with non-Roblox animations keyed by hand
    ([animation-pipeline.md](animation-pipeline.md)).
- Builds Roblox NPCs, maps, scripts, animations, and tests inside the open Roblox
  Studio; builds non-Roblox Blender models, hand-keyed animations, and final
  quality passes for non-Roblox targets.
- Makes more Flow images itself whenever a part's reference is unclear, and
  talks to the user about real design decisions.
- **Only Claude reports the final result to the user and ends the work.**

**Any other agent (Gemini, Codex, OpenCode, Command Code, Kimi, …)** — works
only on a task the user switched to it.

- Does that task as its brief says, with the same rules (Flow, MiniMax Audio in
  AdFree Browser, ElevenLabs through the API, batches, no web 3D generation,
  `BLOCKED:` on a blocker).
- When the task is done, writes its report to the file its brief names, tells
  the user in one line where the report is, and waits. It does not switch back
  to Claude unless the user tells it to, and it never says the whole project is
  done — only Claude does that.

## Switching, only on the user's command

```
/switch <agent> "<title>" <task summary>
```

In a Mr. Mak conversation the user's own `/switch …` is handled by Mr. Mak
itself (it is not sent to the CLI): it opens the target chat with that summary.

When the user tells an agent in words to switch ("switch ke antigravity …",
"kirim ke Gemini", "balikin ke Claude"), the agent switches that one task,
once:

1. Write the whole brief to `inbox/handoffs/<date>-<short-title>-brief.md`:
   the user's summary plus everything the other agent needs and cannot see
   (card folder, copy-ready prompts, file names, the batch rule, the checks).
2. Run (any shell):

   ```bash
   node "<repo>/scripts/switch.mjs" <agent> "<title>" --from <your chat id> --file <brief.md>
   ```

   `--from <id>` is your Mr. Mak chat id (in your brief, or `MRMAK_SESSION_ID`
   in terminal chats); it keeps the group and folder.
3. When the script prints "Switched", stop working on that task and tell the
   user in one line which chat took it.

Agents: `claude`, `antigravity` or `gemini` (Antigravity IDE chat),
`antigravity-cli`, `codex`, `vscode`, `opencode`, `kimi`, `command-code` (or
`cmdc`). Mr. Mak opens the new chat as a tab in the same group and folder; an
Antigravity IDE chat gets the brief pasted by the Mr. Mak IDE helper (also on
the clipboard: click the chat box, Ctrl+V, Enter if the helper reports it did
not take it). Mr. Mak opens at most 8 switched chats per 10 minutes.

### What a good brief contains

1. Goal and the card: project, card folder, which assets / clips.
2. The exact prompts (copy-ready) as numbered batch messages: the identity
   blocks, the image messages (`Image 1: …`, `Image 2: …`), and which item
   becomes which file.
3. Where to save files and how to name them.
4. Which site and the batch rule (at most 24 items in one message, the rest in
   the next message).
5. The checks the result must pass.

## The loop (Claude alone)

```
Claude: plan + prompts ──▶ Claude: Flow images in AdFree Browser ──▶ check ── not good ──▶ regenerate those items
                                                                       └── good ─┬─ Roblox game ──▶ Roblox Studio ONLY (NPCs, animations, props, world) ──▶ verify & ship
                                                                                 └─ Non-Roblox / animation ──▶ Blender, part by part ──▶ hand-keyed anim ──▶ export
```
