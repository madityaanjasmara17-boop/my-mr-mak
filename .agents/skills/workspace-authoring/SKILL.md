---
name: workspace-authoring
description: Create or maintain Workspace cards, report tabs and Markdown deliverables with consistent styling, working media previews and clear project organization.
card-type: any
---

# Workspace authoring

Read `AGENTS.md` and [the workflow](../../../processes/workspace-authoring.md).
Project cards follow [the mandatory workflow](../../../processes/mandatory-workflow.md):

- **game** cards are **flexible and GDD-driven** — let the AI arrange tabs
  depending on what the GDD and ZIP bundle actually contain (Visuals, Audio &
  SFX, Maps, Lore, UI, per-place `P1`/`P2` tabs, etc.), NEVER locked to a rigid
  `1. GDD, 2. Visuals, 3. Log, 4. Map, 5. Plan` template. **Three core documents
  are ALWAYS mandatory and updated in realtime**:
  1. **GDD** (`gdd.html` / `gdd.pdf`, plus per-place GDDs inside `places[]` with
     shorthand `p1`, `p2`, …),
  2. **Execution plan** (`execution-plan.md`),
  3. **Execution log** (`execution-log.md` — recording timestamp, exact duration,
     `User`/`AI` trigger, what changed, files/assets, check result, and next step
     via `node scripts/realtime-log.mjs`).
  NEVER skip or defer updating GDD, Execution plan, or Execution log — update
  them in realtime on EVERY change, whether user-requested or AI-initiated.
  Import complete game ZIP bundles (GDDs, visuals, sound, maps, manifest) with
  `node scripts/import-game-zip.mjs "<bundle.zip>"`.
- **animation** cards keep characters and roles, novel, manga, anime, series
  bible, execution log, execution plan, cast & voices (trimmed by `--scope` for
  `series`, `episode`, `voices` via `scripts/anime-cards.mjs`).
- **other** cards keep notes, sources, execution log and execution plan.

Create new non-ZIP cards with `node scripts/new-project-card.mjs` and
`--request "<the user's first message>"` so the type is read from the first
message; `--type` sets or changes it. Replace every `MRMAK-TODO` block and log
every step in realtime.

Keep authored content in English unless the user explicitly requests another
language. Put related iterations and Places (`p1`, `p2`, …) in one unified card
rather than fragmenting one game across many cards; an anime is the exception,
with its series, episode and voices cards. Do not reorganize unrelated projects.

Use `workspace/_shared/report.css` and `report.js` in every HTML report, with
`data-mak-report="document"` on the root element. Use the shared tokens and
layout instead of inventing another visual theme. Basic cards and media grids
can use the sample CSS in `workspace/_shared/examples.css`.
Standard reports follow the reader's Dark, Light or System preference. Check
both dark and light when adding custom styles. An intentionally independent
design, such as a game demo, can keep its palette with `data-mak-theme="custom"`
on the root element. Do not invert or recolor media to implement a theme.

Every image must be clickable, preview at full size and offer a download.
Use local output paths, meaningful alt text and lazy loading. Keep motion
studies playable with native video controls and audio banks playable with native
`<audio controls>`. Wide tables must scroll within the report. Never cover the
document close button with the Files rail.

Update `workspace/workspace.json` with a stable ID, category, folder, readable
title, creation date, last updated date, `places` (when multi-place), and
`steps`. `sample: true` is reserved for starter examples; ordinary work uses
normal archiving behavior.

Open every changed tab at wide and narrow sizes. Check media and links, Markdown
rendering, inline PDF rendering, and image close/download controls. Preserve the
selected surface during loading. Report actual verification and any remaining
limitations. Prepare desktop changes without restarting active sessions until
the user permits it.

Mobile reports use the same HTML or Markdown as desktop. Include the viewport
meta tag and shared styles; keep the reading order useful in a single column.
Test at 390 px and 768 px as well as desktop width. Verify readable text without
zooming, wrapping tab labels, reachable close/download buttons, and working
image previews with touch. Confine horizontal scrolling to tables and code.
Use relative assets inside the report folder or `workspace/_shared/`.
Reports opened through Mobile Access run in an isolated, read-only preview:
do not depend on the desktop control API, parent-window DOM, local storage or
absolute localhost URLs. Keep a short result summary before lengthy details.
