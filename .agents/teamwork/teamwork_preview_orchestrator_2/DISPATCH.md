# Dispatch Instructions

## 2026-10-24T12:53:50Z

- **Sender**: `dfcb5587-67db-42ec-a964-b9f8a0ead6a3` (Sentinel / Parent)
- **Role**: Project Orchestrator
- **Project**: "Apex Drift GP: Open-Top Rush"
- **Working Directory**: `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_orchestrator_2\`
- **Authoritative Request**: Section timestamped 2026-10-24T12:50:23Z in `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\ORIGINAL_REQUEST.md`

### Mission & Scope
Create a complete, production-ready Roblox Open-Top Arcade Racing Game Design Document (GDD) titled "Apex Drift GP: Open-Top Rush" (Bahasa Indonesia primary content matching existing Roblox GDD cards in `workspace/`, with English technical identifiers) along with procedural 3D SVG vehicle model sheets, SVG track blueprints, and a modular Luau implementation in `projects/apex-drift-gp/` and `workspace/2026-10-24_apex-drift-gp/`.

### Key Requirements
- R1: Multi-Tab HTML GDD Card in `workspace/2026-10-24_apex-drift-gp/` (`index.html`, `cars.html`, `tracks.html`, `codebase.html`) registered in `workspace/workspace.json` (`id: "apex-drift-gp"`, `category: "project"`, `created: "2026-10-24"`, `updated: "2026-10-24"`, `pinned: true`, `defaultStep: 0`).
- R2: 10 distinct open-top / convertible racing cars (Solaris Roadster MK-I, Baja Dune Buggy X, Kyoto Touge S2000, Valkyrie Classic '67, Glacier Spike Barchetta, Vulcan Forge Track-Day, Cyberpunk Neon Spider, Jungle Viper Ralley-Raid, Aero Formula Zero, Hyperion Astral Speedster) with complete quantitative stats, visual stat bars, collapsible 15-22 part 3D specs, 10 individual 3D oblique/isometric SVG model sheets + 2 scale lineup SVGs.
- R3: 1 Grand Lobby (Grand Horizon Festival Paddock 600x600) + 5 Racing Maps (Mountain Pass, Volcanic Lava Citadel, Frozen Glacier Circuit, Cyberpunk Night Expressway, Emerald Temple Ruins) with SVG blueprints, dynamic hazards, item box rows, boost pads, and 2 detailed shortcuts per map.
- R4: Core Gameplay Systems specified and implemented: 3-Tier Drift-to-Nitro, 10 Mystery Box Skills with weighted RNG, Mobile (HP UX first) & PC controls, 4-wheel raycast suspension + camera/VFX, instant Auto-Recovery system (flip, out-of-bounds, stuck, wrong-way detection + Ghost respawn), game modes, ranks, tuning, economy.
- R5: Modular Luau codebase in `projects/apex-drift-gp/` (`data/car-parts.json`, `tools/render-racing-assets.mjs`, `src/shared/CarConfig.luau`, `src/shared/CarModelBuilder.luau`, `src/client/RaycastVehicleController.luau`, `src/server/RaceAndRecoveryService.luau`).
