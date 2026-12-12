# E2E Test Infra: Apex Drift GP: Open-Top Rush

## Test Philosophy
- Opaque-box, requirement-driven, deterministic verification.
- Zero-tolerance for integrity violations, hardcoded test strings, or missing assets.
- Methodology: Category-Partition + Boundary Value Analysis + Combinatorial Verification + Real-World Workload Testing.

## Feature Inventory Coverage Matrix
| # | Feature | Requirement Source | Tier 1 | Tier 2 | Tier 3 | Tier 4 |
|---|---------|--------------------|:------:|:------:|:------:|:------:|
| F01 | 10 Open-Top Cars Stats & Perks | ORIGINAL_REQUEST § R2 | 10 | 10 | 5 | 2 |
| F02 | 15-22 3D Part Specs & Rigging | ORIGINAL_REQUEST § R2 | 10 | 5 | 5 | 2 |
| F03 | Canonical Part Data Module | ORIGINAL_REQUEST § R5 | 5 | 5 | 3 | 2 |
| F04 | SVG Rendering Script Execution | ORIGINAL_REQUEST § R5 | 5 | 5 | 5 | 3 |
| F05 | 10 Car Model Sheet SVGs (>3KB) | ORIGINAL_REQUEST § R2 | 10 | 10 | 5 | 2 |
| F06 | 2 Scale Lineup SVGs (>3KB) | ORIGINAL_REQUEST § R2 | 2 | 2 | 2 | 1 |
| F07 | Grand Lobby Blueprint SVG (>3KB) | ORIGINAL_REQUEST § R3 | 1 | 2 | 1 | 1 |
| F08 | 5 Track Blueprint SVGs (>3KB) | ORIGINAL_REQUEST § R3 | 5 | 5 | 5 | 2 |
| F09 | 10 Shortcuts Specifications | ORIGINAL_REQUEST § R3 | 10 | 5 | 5 | 2 |
| F10 | HTML Tab 1: index.html | ORIGINAL_REQUEST § R1, R4 | 5 | 5 | 3 | 2 |
| F11 | HTML Tab 2: cars.html | ORIGINAL_REQUEST § R1, R2 | 5 | 5 | 3 | 2 |
| F12 | HTML Tab 3: tracks.html | ORIGINAL_REQUEST § R1, R3 | 5 | 5 | 3 | 2 |
| F13 | HTML Tab 4: codebase.html | ORIGINAL_REQUEST § R1, R5 | 5 | 5 | 3 | 2 |
| F14 | Workspace JSON Registry Entry | ORIGINAL_REQUEST § R1 | 5 | 3 | 2 | 1 |
| F15 | Shared CSS/JS Report Compliance | AGENTS.md, workspace-authoring | 4 | 4 | 2 | 1 |
| F16 | 3-Tier Drift-to-Nitro System | ORIGINAL_REQUEST § R4 | 6 | 6 | 4 | 2 |
| F17 | 10 Mystery Skill Boxes & RNG | ORIGINAL_REQUEST § R4 | 10 | 10 | 6 | 3 |
| F18 | Mobile HP UX First Controls | ORIGINAL_REQUEST § R4 | 5 | 5 | 4 | 2 |
| F19 | PC & Gamepad Control Mapping | ORIGINAL_REQUEST § R4 | 4 | 4 | 3 | 1 |
| F20 | Instant Auto-Recovery (4 Triggers) | ORIGINAL_REQUEST § R4 | 5 | 5 | 4 | 2 |
| F21 | Ghost Invulnerability & Boost | ORIGINAL_REQUEST § R4 | 4 | 4 | 2 | 2 |
| F22 | Game Modes, Ranks & Economy | ORIGINAL_REQUEST § R4 | 6 | 6 | 4 | 2 |
| F23 | Luau CarConfig.luau Module | ORIGINAL_REQUEST § R5 | 6 | 6 | 4 | 2 |
| F24 | Luau CarModelBuilder.luau | ORIGINAL_REQUEST § R5 | 6 | 6 | 4 | 2 |
| F25 | Luau RaycastVehicleController | ORIGINAL_REQUEST § R5 | 6 | 6 | 4 | 2 |
| F26 | Luau RaceAndRecoveryService | ORIGINAL_REQUEST § R5 | 6 | 6 | 4 | 2 |

## Test Execution Architecture
- Automated Test Runner: `node projects/apex-drift-gp/tools/verify-apex.mjs`
  - Validates `data/car-parts.json` schema, part completeness (15-22 parts per car), and stat consistency.
  - Runs `render-racing-assets.mjs` and checks that all 18 SVGs exist, are valid XML, and are > 3,000 bytes.
  - Validates `workspace.json` formatting, registration properties, and paths.
  - Validates `workspace/2026-10-24_apex-drift-gp/` HTML files: `<html data-mak-report="document" lang="id">`, `../_shared/` stylesheets/scripts, image references (`src="assets/..."`, `alt`, `loading="lazy"`), and zero broken images.
  - Validates all 4 Luau modules in `projects/apex-drift-gp/src/` for `--!strict`, exports, syntax, and compliance with `GEMINI.md` / `game_dev.md`.
- Exit criteria: Exit code 0, 100% test assertions pass, 0 warnings.
