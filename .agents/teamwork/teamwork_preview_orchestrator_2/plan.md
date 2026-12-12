# Plan: Apex Drift GP: Open-Top Rush

## Objective
Deliver a complete, high-quality, production-ready Roblox Open-Top Arcade Racing Game Design Document, SVG model sheets, SVG track blueprints, and modular Luau codebase matching all requirements in ORIGINAL_REQUEST.md (§ 2026-10-24T12:50:23Z).

## Phases & Strategy

### Phase 0: Survey & Scoping (3 Explorers in parallel)
- **Explorer Survey 1 (Requirements & Game Design)**: Extract full game specs (10 cars stats, 1 lobby + 5 tracks with 2 shortcuts each, 10 mystery skills, 3-tier drift-to-nitro, mobile/PC UX, instant auto-recovery, game modes, economy).
- **Explorer Survey 2 (Visual Asset Pipeline & SVGs)**: Inspect existing SVG generator scripts (`projects/peternakan-tycoon/tools/render-ranch-assets.mjs`), HTML templates, and card standards in `workspace/` to design `render-racing-assets.mjs` and `data/car-parts.json`.
- **Explorer Survey 3 (Luau Architecture & Roblox Standards)**: Inspect existing Roblox Luau project patterns, `RaycastVehicleController`, `RaceAndRecoveryService`, and ensure strict compliance with `GEMINI.md` and `game_dev.md`.
- **Deliverable**: `PROJECT.md` & `TEST_INFRA.md`.

### Milestone 1: Asset Generator & SVG Visuals
- `projects/apex-drift-gp/data/car-parts.json` (canonical 10-car 3D part specs: 15-22 parts per car).
- `projects/apex-drift-gp/tools/render-racing-assets.mjs` generating all 18 SVGs (> 3 KB each) into `workspace/2026-10-24_apex-drift-gp/assets/`.
- Verification of SVG render output and visual asset integrity.

### Milestone 2: Workspace HTML GDD Card & Registration
- Multi-tab HTML card in `workspace/2026-10-24_apex-drift-gp/` (`index.html`, `cars.html`, `tracks.html`, `codebase.html`).
- Register in `workspace/workspace.json`.
- Ensure styling, responsive layout, `<html data-mak-report="document" lang="id">`, and zero broken asset paths.

### Milestone 3: Modular Luau Racing Engine
- `projects/apex-drift-gp/src/shared/CarConfig.luau`
- `projects/apex-drift-gp/src/shared/CarModelBuilder.luau`
- `projects/apex-drift-gp/src/client/RaycastVehicleController.luau`
- `projects/apex-drift-gp/src/server/RaceAndRecoveryService.luau`
- Strict typing `--!strict`, anti-monolithic, auto-recovery logic (<0.6s downtime, Ghost racer).

### Milestone 4: Verification, Adversarial Hardening & Forensic Audit
- Full verification harness, node test scripts, Challenger stress tests, and Forensic Auditor check.
- Synthesis and completion message to Sentinel.
