---
name: youtube-learn
description: Mandatory whenever the user gives one or more YouTube links (youtube.com, youtu.be, shorts) and wants the agent to watch, study or learn from them, or to turn a tutorial into a skill - "pelajari video ini", "tonton yt ini", "belajar dari youtube", "pelajari cara buat animasi dari yt", "analisis video tutorial", "buat skill dari video ini", "rangkum tutorial yt". Watches the video live in the user's AdFree Browser with scripts/yt-learn/watch.mjs (full timed transcript, chapters, 1080p frames from the player, contact sheets; nothing installed, no yt-dlp), studies it step by step with timestamps, separates what was said, shown and inferred, cross-checks against other videos and official docs, adapts it to this repository's rules, then writes or improves a skill in .agents/skills/ and proves it on a small real try before reporting.
card-type: any
---

# Learn from YouTube and turn it into a skill

The user gives YouTube links and a goal ("pelajari cara buat animasi dari yt
ini"). The result is not a summary: it is a **skill an agent can follow and
get the same result as the video**, adapted to this workspace, tried once for
real. A summary alone is only the middle step.

## 1. Intake (one minute, no questions unless truly blocked)

- Write down the goal in one line: what the user wants to be able to do after
  this (for example "key a walk cycle by hand in Blender 5.2 through the MCP").
- List the links. One link is fine; when the goal is broad and the user gave
  only one, still learn from it, and say in the report which part a second
  video or the official docs filled in.
- Look in `.agents/skills/` for a skill that already covers the goal
  (`blender-animation`, `blender-game-animation`, `anime-director`, …). If one
  does, **improve that skill** (a new section or a `references/` file) instead
  of making a near-duplicate, and say so. A new skill only when nothing covers it.
- Create the folder `workspace/<YYYY-MM-DD>_yt-learn-<topic>/` by passing
  `--out <YYYY-MM-DD>_yt-learn-<topic>` to every watch run of this task.

## 2. Watch

```bash
node scripts/yt-learn/watch.mjs "<youtube-url>" --out <YYYY-MM-DD>_yt-learn-<topic>
```

It opens the video in a background tab of the user's AdFree Browser
([adfree-live](../adfree-live/SKILL.md)), reads the player data and writes
`workspace/<folder>/<videoId>/`:

| File | What it holds |
| --- | --- |
| `watch.md` | Reading order, chapters, the list of contact sheets with their time ranges |
| `meta.json` | Title, channel, length, date, full description, chapters, caption tracks |
| `transcript.md` / `.json` | Every caption line with its time, in 30 s paragraphs under chapter headings, each linked to `youtu.be/<id>?t=` |
| `sheets/sheet-NN.jpg` | 16 frames per image (4x4), frame number and time burned in: read these first |
| `frames/NNNN_MMmSSs.jpg` | Full frames (up to 1920 px) for reading exact values, menus, curves |
| `frames.json` | Per frame: time, link, sheet, how much the picture changed, and what was said at that moment |

Options: `--step <s>` sampling interval (default: length/150, between 2 and
10 s), `--from 4:30 --to 6:00` a dense pass of one range (default step 1 s,
written to `frames-<from>-<to>/` beside the overview), `--dedupe` how different
a frame must be to be kept (default 0.012; lower keeps more of a slow screen
recording), `--lang <code>` a caption language, `--no-frames`,
`--no-transcript`, `--keep-tab`. Several videos: one run per link, same `--out`.

The tab comes to the front only while frames are taken (a hidden tab paints
no new video frames) and the user's tab is given back after. Keep the AdFree
Browser window visible, not minimized, during that part.

Run it in the background for long videos and work on the transcript of a
finished one meanwhile. A run that stops with `BLOCKED:` (AdFree Browser
unreachable, sign-in, age check, members-only) is reported in one line and the
work stops, as in [mandatory-workflow](../../../processes/mandatory-workflow.md).
A video with no captions at all: the frames still come; if speech is essential,
transcribe it with Whisper in Google Colab ([colab-ai-setup](../colab-ai-setup/SKILL.md)),
never a local install.

## 3. Study (do not skim)

Read in this order and **write `notes-<videoId>.md` in the task folder while
reading**, using [references/lesson-notes.md](references/lesson-notes.md):

1. `meta.json` description and chapters: the plan of the lesson, links to
   files or rigs the presenter uses, the software version.
2. `transcript.md` from start to end. Auto captions mishear names, numbers and
   shortcuts: mark every such item to check on a frame.
3. Every contact sheet in order, next to the transcript times. Open the full
   frame whenever a number, menu path, shortcut overlay, setting, curve shape,
   pose or key position has to be read exactly.
4. Anything fast, unclear or decisive (a pose, a graph editor move, a modifier
   stack, a click sequence): run a dense pass on that range with
   `--from/--to --step 0.5` (0.25 for very fast motion) and read it frame by
   frame. Never guess what happened between two sheets.

For every step record **when** (timestamp link), **what** is done, the
**exact values** (frames, numbers, settings, shortcuts, bone names), **why**
(the principle the presenter gives or that the result shows), and the
**pitfalls** the presenter mentions or makes and fixes. Tag each fact:
`SAID` (transcript), `SHOWN` (seen on a frame) or `INFERRED` (your reading).
An `INFERRED` fact that the skill relies on must be checked in step 4 or in the
try in step 6.

## 4. Analyse: from one person's video to a reliable method

- **Extract the method, not the narration**: principles → procedure in order →
  numbers and settings → how to check each stage is right → common mistakes and
  their fix. Drop filler, sponsor parts, channel promotion.
- **Cross-check**. With two or more videos: agreement becomes a rule;
  disagreement is written down with both versions and the one chosen, with the
  reason. With one video: check the key facts against official documentation
  (Blender: `search_manual_docs` / `search_api_docs` of the Blender MCP; Roblox:
  the Creator Docs in AdFree Browser) and against the existing skills.
- **Version gap**. Note the software version in the video. Translate old UI
  and API to what this workspace uses (Blender 5.2: slotted actions,
  `channelbag`, no `action.fcurves`, see `blender-core` and `blender-animation`).
- **Workspace rules win over the video.** Adapt anything that conflicts with
  [AGENTS.md](../../../AGENTS.md) and say so in the skill: all Roblox game
  assets, NPCs, animations, and maps are built inside Roblox Studio only
  ([roblox-npc-only](../roblox-npc-only/SKILL.md)); non-Roblox / animation
  3D models are built part by part in Blender and animated by hand through the
  Blender MCP (no mocap, no video-to-motion);
  AI models run in Colab; images come from Google Flow; music and SFX from the
  ElevenLabs API; character voices from MiniMax. A paid add-on or tool the
  video uses gets a free route the workspace already has, or is named as
  optional.
- **Turn feel into numbers** wherever the video shows them: timings in frames
  at a stated fps, heights, angles, ratios, counts. An agent cannot follow
  "make it feel bouncy"; it can follow "body lowest on the down pose, 2-3 cm
  below the contact pose at human scale".

## 5. Write the skill

Use the quality bar in [references/skill-quality.md](references/skill-quality.md).
Layout in `.agents/skills/<skill-name>/` (kebab-case, named after the ability,
not the video):

- `SKILL.md` — frontmatter `name` and a `description` that says when to use it
  with the words the user would type (Indonesian and English), then: goal,
  route and tools, the procedure as numbered steps with the numbers in them, a
  check after each stage, the mistakes table, and what "done" looks like.
  Keep it under about 250 lines; move long detail to `references/`.
- `references/sources.md` — every video used: title, channel, link, date
  watched, which steps came from which timestamps, what was changed for this
  workspace and why.
- `references/<topic>.md` — long tables (poses per frame, settings lists,
  shortcut lists).
- `scripts/` — only when a step is mechanical and repeated (a bpy helper that
  sets up the scene the video starts from, a checker). Every script is run once
  for real before it is kept.

Write in your own words in English (the workspace language). Never paste long
transcript passages into a skill: quote at most a short phrase where the exact
wording matters, and link the timestamp instead. The transcript files stay in
the workspace task folder as private study material.

## 6. Prove it on a small real try

A skill is not done until an agent followed it once and got the result:

- Do the smallest real version of the goal **using only the new skill** (for an
  animation lesson: the loop on a test rig in the open Blender through the MCP,
  checked with viewport screenshots or a playblast at the key frames the skill
  names). Compare the result with the matching frames of the video.
- Every place you had to guess, look back at the video, or improvise is a gap:
  fix the skill, then continue the try. Repeat until the try runs from the
  skill alone.
- If the try needs a tool that is blocked (Blender not connected, a sign-in),
  reply with the `BLOCKED:` line and stop; do not report the skill as done.

## 7. Finish

1. `npm run skills:sync` (copies to `.claude/skills/`), then
   `node scripts/sync-skills.mjs --check`.
2. Add the skill to the table in [docs/skills.md](../../../docs/skills.md).
3. Keep the task folder: notes, the try's screenshots or renders, and a short
   `learned.md` (what the skill teaches, sources, what was adapted, what the
   try showed, known gaps). Add it as a card step with
   [workspace-authoring](../workspace-authoring/SKILL.md) when the user works
   with cards.
4. Report to the user in their language: the skill's name and path, what it
   can now do, the videos learned from, what was changed from the videos and
   why, the result of the try (with a screenshot), and what is still unknown.
