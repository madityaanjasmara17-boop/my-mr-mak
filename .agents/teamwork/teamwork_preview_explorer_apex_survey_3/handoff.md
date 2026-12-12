# Handoff Report: Apex Drift GP Survey & Architecture Specification

## 1. Observation
- Inspected `C:\Users\Admin\.gemini\GEMINI.md` lines 1–98: confirmed Core Protocols 1–5 including User Supreme, Anti-Amnesia, Mandatory Verification, Roblox Standards (MCP tools, anti-monolithic structure, Attachment-parented ProximityPrompts, infinite wait `math.huge`).
- Inspected `C:\Users\Admin\.gemini\role\game_dev.md` lines 1–84:
  - Rule 8–13: Anti-lag performance laws (no spamming `GetDescendants()` in fast loops, use scaled search `CollectionService`, network ownership separation).
  - Rule 22–26: Mandatory UI laws (pure `Scale`, zero `Offset`, `TextScaled = true`, `UIAspectRatioConstraint`, no script-generated UI for main HUD).
  - Rule 38–40: ProximityPrompt inside `Attachment` for large parts to prevent camera culling.
  - Rule 43–47: Human-Centric UX (no exit traps, explicit close buttons, sensory feedback, camera recovery to `Custom` and unanchoring).
  - Rule 49–56: Deep script logic (server-authoritative remote validation, modular ModuleScripts, timestamp-based cooldowns via `time()`, `WaitForChild` with timeout).
- Inspected `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\ORIGINAL_REQUEST.md` (lines 62–196):
  - Section timestamp `2026-10-24T12:50:23Z` specifies the complete requirements for "Apex Drift GP: Open-Top Rush", 10 open-top cars, 1 Grand Lobby + 5 Racing Maps with shortcuts, 3-tier drift-to-nitro, 10 mystery skills, mobile/PC ergonomic controls, raycast suspension, and instant Holo-Drone auto-recovery (<0.6s downtime, 2.5s ghost invulnerability, +25% rolling boost).
- Inspected `workspace/workspace.json` lines 1–217: confirmed registration schema (`id`, `title`, `description`, `type: "group"`, `category: "project"`, `created`, `updated`, `folder`, `steps`, `status: "active"`, `pinned: true`, `defaultStep: 0`).
- Inspected `workspace/2026-10-20_peternakan-tycoon/` (`index.html`, `bestiary.html`, `codebase.html`) and `projects/peternakan-tycoon/tools/render-ranch-assets.mjs`: confirmed shared report standards (`data-mak-report="document"`, `report.css`, `examples.css`, `report.js`, responsive nav tabs, cabinet oblique 3D SVG projection math).

## 2. Logic Chain
1. From the requirements in `ORIGINAL_REQUEST.md:62-196` and `workspace/workspace.json:1-217`, the new project card requires a dedicated dated folder `workspace/2026-10-24_apex-drift-gp/` registered with 4 distinct HTML tabs (`index.html`, `cars.html`, `tracks.html`, `codebase.html`).
2. Sibling inspection of `workspace/2026-10-20_peternakan-tycoon/` confirmed that user readability is maximized when high-level game design, visual asset catalogs with collapsible 3D part tables, map blueprints with shortcut callouts, and technical Luau source code are partitioned cleanly across 4 interconnected tabs with a persistent top navigation bar.
3. According to `game_dev.md` Rules 22–26 and 43–47, the mobile racing controls must be built mobile-first with radial arc layout (Drift anchor button, Nitro above-left, Skill above-right, Reset top-right), utilizing 100% `Scale` sizing and `UIAspectRatioConstraint` to prevent oval distortion across mobile screen aspect ratios.
4. Raycast suspension hooked into `RunService.PreSimulation` solves the common Roblox physics instability and stuttering caused by default constraint cylinders and network ownership conflicts, fulfilling `game_dev.md` Rule 12.
5. The 4 automatic recovery triggers (Flipped <0.25 up-vector for 0.85s, BoundaryKillVolume touch/spline exit, Stuck <3 studs/s for 2.0s with throttle, Wrong-way < -0.5 dot for 3.5s) plus 1 manual reset provide an airtight safety net with <0.6s downtime, 2.5s ghost invulnerability, and +25% rolling start impulse, satisfying `ORIGINAL_REQUEST.md:156-166` and `game_dev.md` Rule 45.
6. The resulting architecture has been synthesized and documented into `survey_architecture.md`.

## 3. Caveats
- Exploration scope boundary strictly honored: no files in `projects/` or `workspace/` were created or modified during this investigation.
- The 10 open-top 3D models and 6 map blueprints are designed for deterministic rendering via Node.js SVG generator script (`render-racing-assets.mjs`); actual SVG rendering and HTML authoring will be performed by subsequent builder agents.
- Sound asset IDs for engine RPM pitch, drift sparks, and skill activation should reference Roblox built-in/licensed audio or workspace placeholder audio instances inserted physically into Workspace/ServerStorage per `game_dev.md` Rule 3–7.

## 4. Conclusion
The comprehensive survey and architecture design for **"Apex Drift GP: Open-Top Rush"** is complete and fully documented in `survey_architecture.md`. The design fulfills 100% of the specifications from `ORIGINAL_REQUEST.md`, adheres to all rules in `GEMINI.md` and `game_dev.md`, and provides an actionable blueprint for the upcoming implementation phases.

## 5. Verification Method
1. Inspect the architecture specification file:
   `view_file` at `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_apex_survey_3\survey_architecture.md`
2. Validate that all 10 open-top cars, 10 mystery skills, 5 tracks + shortcuts, 4 recovery triggers, and 4 Luau modules are completely defined without placeholders.
3. Invalidation condition: If any UI element uses pixel `Offset`, if cars feature closed roofs hiding avatars, or if recovery triggers cause permanent player stalls, the specification must be revised.
