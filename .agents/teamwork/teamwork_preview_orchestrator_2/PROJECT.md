# Project: Apex Drift GP: Open-Top Rush

## Architecture
"Apex Drift GP: Open-Top Rush" is a complete, production-ready Roblox Open-Top Arcade Racing Game Design Document, procedural 3D SVG asset pipeline, and modular Luau game engine.

### Package & Module Boundaries
```
mr-mak-workspace/
├── workspace/
│   ├── workspace.json                     # Workspace card registry (id: "apex-drift-gp")
│   └── 2026-10-24_apex-drift-gp/          # Multi-Tab GDD Workspace Card
│       ├── index.html                     # Tab 1: GDD Utama, Core Loop, Drift-Nitro, Skills, Controls, Recovery
│       ├── cars.html                      # Tab 2: 10 Open-Top Cars Catalog, SVG Model Sheets, Stats, 3D Parts
│       ├── tracks.html                    # Tab 3: Grand Lobby + 5 Race Circuits, Blueprints, Hazards, 10 Shortcuts
│       ├── codebase.html                  # Tab 4: Technical Architecture, Raycast Physics Math, VFX/SFX, Luau Code
│       └── assets/                        # 18 Deterministically Generated SVGs (> 3 KB each)
│           ├── car-01-solaris.svg ... car-10-hyperion.svg  (10 3D model sheets)
│           ├── lineup-cars-1-5.svg, lineup-cars-6-10.svg   (2 scale comparison lineups)
│           ├── map-00-lobby.svg                            (1 Grand Horizon Paddock blueprint)
│           └── map-01-mountain.svg ... map-05-jungle.svg   (5 track blueprints with shortcuts)
└── projects/
    └── apex-drift-gp/
        ├── data/
        │   └── car-parts.json             # Canonical 3D part geometries & stats for 10 open-top cars
        ├── tools/
        │   ├── render-racing-assets.mjs   # Node.js deterministic SVG generator (18 SVGs)
        │   └── verify-apex.mjs            # Comprehensive automated verification script
        └── src/
            ├── shared/
            │   ├── CarConfig.luau         # Pure configuration: 10 cars, 10 skills, 5 tracks, 10 ranks
            │   └── CarModelBuilder.luau   # Procedural 3D model builder populating ServerStorage.CarTemplates
            ├── client/
            │   └── RaycastVehicleController.luau # 4-wheel raycast suspension, drift, nitro, mobile/PC UX, camera
            └── server/
                └── RaceAndRecoveryService.luau   # Checkpoint spline, skill boxes, RNG, instant Auto-Recovery
```

---

## Feature Inventory
| # | Feature | Description | Milestone | Source |
|---|---------|-------------|-----------|--------|
| F01 | 10 Open-Top Cars Specification | 10 convertible/roadster/buggy/F1 cars with open cockpits and stats | M1 | ORIGINAL_REQUEST § R2 |
| F02 | 15–22 Physical 3D Parts Schema | Standardized 3D part breakdown, coordinates, materials, Motor6D rigging | M1 | ORIGINAL_REQUEST § R2 |
| F03 | Canonical Part Data Module | `data/car-parts.json` storing complete geometry & stats for 10 cars | M1 | ORIGINAL_REQUEST § R5 |
| F04 | Deterministic SVG Render Script | `tools/render-racing-assets.mjs` rendering 18 SVGs without binary deps | M1 | ORIGINAL_REQUEST § R5 |
| F05 | 10 3D Car Model Sheets SVGs | `car-01-solaris.svg` .. `car-10-hyperion.svg` (Front, Side, Iso 3D) | M1 | ORIGINAL_REQUEST § R2 |
| F06 | 2 Scale Lineup SVGs | `lineup-cars-1-5.svg` and `lineup-cars-6-10.svg` scale comparisons | M1 | ORIGINAL_REQUEST § R2 |
| F07 | Grand Lobby Blueprint SVG | `map-00-lobby.svg` Grand Horizon Festival Paddock (600x600 studs) | M1 | ORIGINAL_REQUEST § R3 |
| F08 | 5 Track Blueprint SVGs | `map-01-mountain.svg` .. `map-05-jungle.svg` with hazards & shortcuts | M1 | ORIGINAL_REQUEST § R3 |
| F09 | 10 Track Shortcuts (Jalan Pintas) | Exactly 2 shortcuts per map with entry requirements and time saved | M1, M2 | ORIGINAL_REQUEST § R3 |
| F10 | Workspace Card Index Tab | `index.html` (GDD Utama, Core Loop, Drift-to-Nitro, Skills, Controls, Recovery) | M2 | ORIGINAL_REQUEST § R1, R4 |
| F11 | Workspace Card Cars Tab | `cars.html` (10 Open-Top Cars Catalog, SVG sheets, stats, collapsible parts) | M2 | ORIGINAL_REQUEST § R1, R2 |
| F12 | Workspace Card Tracks Tab | `tracks.html` (Lobby + 5 Circuit blueprints, hazards, 10 detailed shortcuts) | M2 | ORIGINAL_REQUEST § R1, R3 |
| F13 | Workspace Card Codebase Tab | `codebase.html` (Technical architecture, raycast math, full Luau source) | M2 | ORIGINAL_REQUEST § R1, R5 |
| F14 | Workspace Card Registry Entry | `workspace/workspace.json` registered (`id: "apex-drift-gp"`, pinned, active) | M2 | ORIGINAL_REQUEST § R1 |
| F15 | Shared Styles & Report Scripts | `<html data-mak-report="document" lang="id">`, `report.css`, `report.js` | M2 | AGENTS.md, workspace-authoring |
| F16 | 3-Tier Drift-to-Nitro Mechanics | Blue Mini-Turbo, Orange Super-Turbo, Purple-Gold Ultra-Turbo + Multi-Bar | M2, M3 | ORIGINAL_REQUEST § R4 |
| F17 | 10 Mystery Skill Boxes & RNG | Position-weighted rubber-banding RNG table (1st-2nd, 3rd-5th, 6th-8th) | M2, M3 | ORIGINAL_REQUEST § R4 |
| F18 | Mobile HP UX First Controls | Auto-Gas, 3 steering modes (split, stick, gyro), radial arc buttons, Scale-only | M2, M3 | ORIGINAL_REQUEST § R4, game_dev.md |
| F19 | PC & Gamepad Control Mapping | WASD/Arrows, Space drift, Q nitro, E skill, C rearview, R reset | M2, M3 | ORIGINAL_REQUEST § R4 |
| F20 | Instant Auto-Recovery System | 4 auto triggers (flip, void, stuck, wrong-way) + manual reset, <0.6s downtime | M2, M3 | ORIGINAL_REQUEST § R4 |
| F21 | Ghost Racer Invulnerability & Boost | 2.5s Ghost invulnerability + 25% rolling start boost on recovery | M2, M3 | ORIGINAL_REQUEST § R4 |
| F22 | Extended Modes, Ranks & Economy | 4 Game modes, 10 Racer License ranks, garage tuning, Coach Raka tutorial | M2, M3 | ORIGINAL_REQUEST § R4 |
| F23 | Shared Configuration Module | `src/shared/CarConfig.luau` (--!strict data tables) | M3 | ORIGINAL_REQUEST § R5 |
| F24 | Procedural 3D Car Model Builder | `src/shared/CarModelBuilder.luau` populating `ServerStorage.CarTemplates` | M3 | ORIGINAL_REQUEST § R5 |
| F25 | 4-Wheel Raycast Suspension Controller | `src/client/RaycastVehicleController.luau` (PreSimulation physics, drift, camera) | M3 | ORIGINAL_REQUEST § R5 |
| F26 | Race & Recovery Server Service | `src/server/RaceAndRecoveryService.luau` (Spline checkpoint, skill RNG, recovery) | M3 | ORIGINAL_REQUEST § R5 |
| F27 | Verification Harness & Test Runner | `projects/apex-drift-gp/tools/verify-apex.mjs` verifying 100% of deliverables | M4 | ORIGINAL_REQUEST § Verification |
| F28 | Forensic Integrity & Anti-Cheat Audit | Automated static analysis & execution verification confirming 0 cheating | M4 | Integrity Protocol |

---

## Milestones

| # | Name | Scope | Dependencies | Status |
|---|------|-------|--------------|--------|
| M1 | Asset Generator & SVG Visuals | `data/car-parts.json`, `tools/render-racing-assets.mjs`, all 18 SVGs in `assets/` | none | DONE |
| M2 | Workspace Multi-Tab GDD Card | `workspace/2026-10-24_apex-drift-gp/` (4 HTML tabs) + `workspace.json` | M1 | PLANNED |
| M3 | Modular Luau Racing Engine | `CarConfig.luau`, `CarModelBuilder.luau`, `RaycastVehicleController.luau`, `RaceAndRecoveryService.luau` | M1 | PLANNED |
| M4 | Comprehensive Verification & Audit | `verify-apex.mjs`, E2E test verification, Challenger stress testing, Forensic Auditor sign-off | M1, M2, M3 | PLANNED |

---

## Interface Contracts

### 1. `car-parts.json` ↔ `render-racing-assets.mjs` & `CarModelBuilder.luau`
- JSON schema: Array of 10 vehicle objects with keys:
  - `id`: string (e.g. `"solaris_roadster"`)
  - `name`: string (e.g. `"Solaris Roadster MK-I"`)
  - `class`: string (e.g. `"Starter Balanced Roadster"`)
  - `stats`: `{ topSpeed, accel, handling, driftCharge, nitroTank, mass, passivePerk, unlock }`
  - `parts`: Array of 15-22 part objects: `{ name, group, size: [x,y,z], pos: [x,y,z], rot: [rx,ry,rz], mat: string, color: [r,g,b] }`

### 2. `CarConfig.luau` ↔ `RaycastVehicleController.luau` & `RaceAndRecoveryService.luau`
- `CarConfig.Cars[carId]`: Returns immutable vehicle configuration tuple and physics parameters.
- `CarConfig.Skills[skillId]`: Returns skill definition, telegraph time, duration, and effects.
- `CarConfig.SkillRNG[positionBracket]`: Returns weighted skill selection table.
- `CarConfig.Tracks[trackId]`: Returns track metadata, length, lap count, and shortcuts table.
- `CarConfig.Recovery`: Returns constants for Flip threshold (0.25), Stuck time (2.0s), Wrong-way dot (-0.5), Ghost duration (2.5s), Rolling boost factor (1.25).

### 3. `CarModelBuilder.luau` ↔ `RaycastVehicleController.luau`
- `CarModelBuilder.BuildCar(carId: string, spawnCFrame: CFrame): Model`
  - Creates physical model with `VehicleSeat`, `ChassisBase`, 4 `WheelFL/FR/RL/RR` parts rigged via `Motor6D`, `SteeringWheel` rigged via `Motor6D`, and visual neon/mesh parts.
  - Ensures collision group `VehicleChassis` for body, `GhostRacer` for recovery ghost mode.

---

## Code Layout
- `workspace/workspace.json`: Registered card entry.
- `workspace/2026-10-24_apex-drift-gp/`: HTML tabs and asset directory.
- `projects/apex-drift-gp/data/car-parts.json`: Canonical vehicle data.
- `projects/apex-drift-gp/tools/render-racing-assets.mjs`: Zero-dependency SVG generator.
- `projects/apex-drift-gp/tools/verify-apex.mjs`: Automated deliverable verification script.
- `projects/apex-drift-gp/src/shared/`: Shared Luau modules.
- `projects/apex-drift-gp/src/client/`: Client-side controllers and UI.
- `projects/apex-drift-gp/src/server/`: Server-side services and state management.
