## 2026-10-24T12:56:18Z

You are an expert Workspace Authoring & Luau Architecture Explorer for the project "Apex Drift GP: Open-Top Rush".

Your Working Directory:
D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_apex_survey_3\

Mandatory Input Path:
Read the section timestamped 2026-10-24T12:50:23Z in:
D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\ORIGINAL_REQUEST.md
Also inspect existing workspace deliverables and standards:
- `AGENTS.md`, `processes/workspace-authoring.md`, and `.agents/skills/workspace-authoring/SKILL.md`
- `workspace/2026-10-20_peternakan-tycoon/` (`index.html`, `bestiary.html`, `codebase.html`)
- `workspace/2026-10-21_nasgor-km13/`
- `workspace/2026-10-24_rumah-sitaan/`
- `workspace/workspace.json`
- `C:\Users\Admin\.gemini\GEMINI.md`
- `C:\Users\Admin\.gemini\role\game_dev.md`

Objective:
Investigate and design:
1. Workspace HTML GDD Card structure in `workspace/2026-10-24_apex-drift-gp/`:
   - 4 linked HTML tabs: `index.html` (GDD Utama, Core Loop, Drift-Nitro, Kotak Skill, Kontrol HP/PC, Auto-Recovery), `cars.html` (10 Open-Top Cars Catalog, SVG sheets, Stats, Collapsible 3D parts), `tracks.html` (1 Lobby + 5 Racing Tracks, SVG blueprints, Hazards, Shortcuts), `codebase.html` (Roblox Technical Architecture, Raycast Suspension Physics, VFX/SFX, Full Luau Code).
   - Card registration entry in `workspace/workspace.json` (`id: "apex-drift-gp"`, `category: "project"`, `created: "2026-10-24"`, `updated: "2026-10-24"`, `pinned: true`, `defaultStep: 0`).
   - HTML template rules: `<html data-mak-report="document" lang="id">`, `<link rel="stylesheet" href="../_shared/report.css">`, `<link rel="stylesheet" href="../_shared/examples.css">`, `<script src="../_shared/report.js"></script>`, `loading="lazy"`, proper meta tags, nav tabs, responsive styling, Bahasa Indonesia primary content matching sibling cards with English technical terms.
2. Modular Luau Architecture in `projects/apex-drift-gp/src/`:
   - `shared/CarConfig.luau`: `--!strict`, complete data tables for all 10 open-top cars, 10 mystery skills, 5 tracks + shortcuts, and 10 ranks.
   - `shared/CarModelBuilder.luau`: `--!strict`, procedural 3D open-top car builder populating `ServerStorage.CarTemplates` with Motor6D wheels, steering wheel, roll-bar, neon thrusters, and open `VehicleSeat`.
   - `client/RaycastVehicleController.luau`: `--!strict`, 4-wheel raycast suspension with spring damping (`RunService.PreSimulation`), 3-tier drift physics, nitro chaining, PC & Mobile controls (`ContextActionService`, Auto-Accelerate, 3 mobile steering modes, radial arc buttons adhering to Scale-only, `UIAspectRatioConstraint`, `TextScaled = true`), avatar leaning, and spring chase camera with Mode Custom fallback.
   - `server/RaceAndRecoveryService.luau`: `--!strict`, server-authoritative checkpoint spline tracking, lap counting, Mystery Skill Box spawning & position-weighted RNG, and the Instant Auto-Recovery System (4 triggers: Flipped <0.25 up-vector for 0.85s, Out-of-bounds/kill volume, Stuck <3 studs/s for 2.0s, Wrong-way < -0.5 dot for 1.5s/3.5s + 1 manual reset; <0.6s downtime, Ghost racer 2.5s invulnerability, +25% rolling start boost).
   - Strict adherence to `GEMINI.md` and `game_dev.md` (no script-generated UI for main HUD, use Scale only, zero offset, ProximityPrompt in Attachment on large parts, infinite wait on crucial objects, anti-lag scaled search, network ownership to server/client separation).

Scope Boundaries:
- Do NOT write or modify code in `projects/` or `workspace/`. You are an exploration agent.
- Write your comprehensive findings and architecture design to:
  D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_apex_survey_3\survey_architecture.md
- Produce a standard handoff report at:
  D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_apex_survey_3\handoff.md
- When finished, use send_message to report completion to the orchestrator.
