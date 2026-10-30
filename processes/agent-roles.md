# Agent roles and /switch

Two agents share the work. Claude thinks, checks and finishes. Gemini
(Antigravity IDE) does the simple but long browser work that burns tokens.
They hand work to each other with Mr. Mak's `/switch` command.

## Roles

**Claude (Claude Code, terminal or IDE chat)** — planner, reviewer, finisher.

- Plans the project: the five documents, the asset list and the clip list
  ([asset-pipeline.md](asset-pipeline.md) step 1).
- Writes every image and video prompt and sends them to Gemini with `/switch`.
- Checks Gemini's results (opens the files, not only the report) and decides
  whether they are good enough; sends exact fixes back when they are not.
- Does what Gemini cannot or should not: Blender assembly, rigging, animation
  ([animation-pipeline.md](animation-pipeline.md)), scripts, Roblox Studio,
  testing, the final quality pass.
- Checks the images, videos and models Gemini made (asset-pipeline steps 3
  and 5) and talks to the user about real design decisions.
- **Only Claude reports the final result to the user and ends the work.**

**Gemini (Antigravity IDE chat)** — worker.

- Generates in Google Flow, Hunyuan 3D and ElevenLabs in its signed-in browser,
  downloads every result into the card folder, and keeps the tracker updated.
- Follows the prompts and steps it was given exactly, in batches.
- **Never stops, goes idle or tells the user the work is done.** When every
  task is done, it writes a report and switches back to Claude at once.
- The only reason to hand back early is a blocker only the user can fix
  (sign-in, captcha, quota, payment, missing app). Then it writes one line
  starting with `BLOCKED:` that says what the user must do, and still switches
  back to Claude with the blocker in the report.

Codex, OpenCode, Command Code and other agents can be either; the chat that receives a
`/switch` gets its role in its brief.

## /switch

```
/switch <agent> "<title>" <task summary>
```

Mr. Mak opens a **new chat** for `<agent>`, named `<title>`, in the same group
and folder as the chat that switched, and gives it the task summary as its
first brief (with its role and how to hand back). The new chat appears as a
tab. A Claude Code or Codex chat starts working on the brief by itself (in a
folder it has not seen, Claude asks the user once to trust the folder). An
Antigravity IDE chat opens its window and the Mr. Mak IDE helper sends the whole
brief to the agent as its first message, trying again until the agent's
conversation starts (its panel takes messages only about half a minute after
the window opens). The brief is also on the clipboard; if the helper reports
that the agent did not take it, click the chat box, paste (Ctrl+V), Enter. The
brief file stays in `.mrmak/ide/<chat id>.brief.md.used`.

Agents: `claude` (Mr. Mak's own Claude Code chat, with Claude in Chrome),
`antigravity` or `gemini` (Antigravity IDE chat),
`antigravity-cli`, `codex`, `vscode`, `opencode`, `kimi`,
`command-code` (or `cmdc`; Command Code, a terminal chat).

### How an agent runs it

Agents run the script (any shell):

```bash
node "<repo>/scripts/switch.mjs" antigravity "girl pink · image and videos" --from <your chat id> --file <task.md>
```

- Put the **whole** task in a Markdown file and pass `--file` — every prompt,
  file path and check. The receiving agent knows only what is in that brief.
  A short task may follow the title on the command line instead.
- `--from <id>`: your Mr. Mak chat id. A switched chat finds it in its brief;
  terminal chats also have it in `MRMAK_SESSION_ID`. It keeps the group and
  folder, and lets a Claude chat continue from the planning chat's
  conversation.
- The script prints the new chat's name and id. After it succeeds, **stop
  working on that task in your chat**: the other agent has it now.
- Mr. Mak opens at most 8 switched chats per 10 minutes.

Claude Code also has `/switch` as a slash command in this repository
(`.claude/commands/switch.md`), and Antigravity as a workflow
(`.agents/workflows/switch.md`); both run the script.

### When the user types /switch

In a Mr. Mak conversation the user's `/switch …` is handled by Mr. Mak itself
(it is not sent to the CLI): it opens the target chat with that summary. When
the user types it inside an agent's own chat (for example in the Antigravity
window), the agent forwards it unchanged: it writes the user's summary and its
own important notes into a file and runs the script.

### What a good brief contains

1. Goal and the card: project, card folder, which assets / clips.
2. The exact prompts (copy-ready) as numbered batch messages: the identity
   blocks, the image messages (`Image 1: …`, `Image 2: …`), the video
   messages (`Video 1 — reference <file>: …`), the Hunyuan model list
   (`Model 1: <image> → <file>`), and which item becomes which file.
3. Where to save files and how to name them.
4. Which site and the batch rule (all items in one message, every model at
   once, no limit).
5. The checks the result must pass.
6. How to hand back (Mr. Mak adds this line itself).

## The loop

```
Claude: plan + prompts ──/switch antigravity──▶ Gemini: generate all, download
   ▲                                                 │
   └────────────/switch claude (report)──────────────┘
Claude: check ── not good ──▶ /switch antigravity "… · fixes"
            └── good ──▶ Blender / animation / Roblox ──▶ final report to the user
```

Example (Claude → Gemini):

```bash
node scripts/switch.mjs antigravity "girl game · images and videos" --file inbox/handoffs/girl-game-images.md
```

with `girl-game-images.md`:

```markdown
Card: workspace/2026-10-29_girl-game. Follow processes/asset-pipeline.md step 2.
Google Flow, one tab, all items in one numbered message, no limit.
1. Image message — send:
   "Generate 2 images, one per item, in this order.
   Image 1: a cheerful girl, about 18, slim, long pink twin-tail hair … FRONT view
   only … Pose: T-pose …
   Image 2: a tall vampire girl, black and red twin-tails … FRONT view only …
   Pose: T-pose …"
   Image 1 → visuals/girl_pink/girl_pink-front-tpose.png
   Image 2 → visuals/vampire/vampire-front-tpose.png
2. Video message — attach girl_pink-front-tpose.png and vampire-front-tpose.png,
   check each is the right character, then send:
   "Generate 2 videos, one per item, in this order. Each item uses only the
   attached image it names.
   Video 1 — reference girl_pink-front-tpose.png: Create a 5 second video … waves …
   Video 2 — reference vampire-front-tpose.png: Create a 5 second video … bites …"
   Video 1 → visuals/girl_pink/girl_pink-wave.mp4
   Video 2 → visuals/vampire/vampire-bite.mp4
Count the results per message; resend only missing or failed numbers. Add every
file with its prompt to visuals.html, then switch back to Claude.
```
