## 2026-10-24T05:46:56Z
You are the Implementation Worker for Milestone 2: World Builder, Central Grand Plaza & 8-Player 4-Era Ranch Plots.

Your working directory is:
D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_worker_m2\

Read and follow all instructions in:
1. ORIGINAL_REQUEST.md: `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\ORIGINAL_REQUEST.md`
2. PROJECT.md: `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\PROJECT.md`
3. Anti-Amnesia rules: `C:\Users\Admin\.gemini\GEMINI.md` and `C:\Users\Admin\.gemini\role\game_dev.md`
4. Predecessor Explorer Reports:
   - Spec Miner 1 (Plaza BP-01..04 & Biomes): `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_spec_miner_m2_1\analysis.md` and `handoff.md`
   - Explorer 2 (Plot Manager & BP-05): `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_m2_2\analysis.md` and `handoff.md`
   - Explorer 3 (Level Architecture & Sync Tooling): `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_m2_3\analysis.md` and `handoff.md`

MANDATORY INTEGRITY WARNING:
DO NOT CHEAT. All implementations must be genuine. DO NOT hardcode test results, create dummy/facade implementations, or circumvent the intended task. A teamwork_preview_auditor will independently verify your work. Integrity violations WILL be detected and your work WILL be rejected.

EXCLUSIVE WRITE OWNERSHIP:
- `projects/peternakan-tycoon/src/server/Level.luau`
- `projects/peternakan-tycoon/src/server/PlotManager.luau`
- `projects/peternakan-tycoon/src/server/MainServerController.luau` (if integrating Level.BuildWorld)
- `projects/peternakan-tycoon/tools/sync-studio.mjs` (adding `--world` option to bake world into Studio)

TASKS:
1. Implement `src/server/Level.luau`:
   - Central Grand Plaza (`BP-01`, $300 \times 4 \times 300$ at `(0, 2, 0)`), Golden Dragon Fountain (azure neon, golden dragon statue, spawn point), 8 radial bridges ($W=20, L=140..180$) with lantern posts.
   - Beast & Egg Emporium (`BP-02`, `(-95, 4, -75)`) with 3 shop wings and Pak Budi NPC (Attachment-parented `ShopPrompt` with `RequiresLineOfSight = false`).
   - Grand Weighbridge & Royal Bounty Board (`BP-03`, `(95, 4, -75)`) with scale platform, digital display SurfaceGui, and 15m Royal Bounty Board with `BountyPrompt`.
   - Tamer's Guild Hall (`BP-04`, `(-95, 4, 75)`) with marble colonnade, rank counter (`GuildSkillPrompt`), 4 mastery pillars, and Top Tamers Leaderboard.
   - 10-Minute Server Event Stage at `(0, 4, 95)` (or `(95, 4, 75)`) with cyan portal arch and countdown marquee.
   - 4 Outer Exploration Biomes ($1200 \times 1200$ bounds): South Windmill Meadow ($Z \in [450, 600]$), East Emerald Safari ($X \in [450, 600]$ with 3 meat chests), North Jurassic Crater ($Z \in [-600, -450]$ with 4 steam geysers), and West Dragonspine ($X \in [-600, -450]$ with 6-8 aerial `SkyRing` models).
   - $O(1)$ Cartesian coordinate checking: `Level.GetBiomeBuff(pos)` and 4 trigger parts (`SouthMeadowZoneTrigger`, etc.) for client ambiance.
2. Refactor `src/server/PlotManager.luau`:
   - Adopt Explorer 2's comprehensive implementation (see `analysis.md` Section 8).
   - 8 Player Plots at radius $R = 360$ studs, $140 \times 2 \times 140$ studs floor, inward orientation.
   - 4 Era Enclosures: Zone 1 (Rustic Farmstead + Trough), Zone 2 (Safari Paddock + Tree/Mud), Zone 3 (Jurassic Enclosure + Laser Fence + Fossil Incubator), Zone 4 (Dragon Sanctuary + Elevated Floating Island at $Y = +35$ studs + Altar + Mana Pool + Sky Launch Pad + Jump Pad).
   - Upgradable Food Reactor Mk.1–Mk.8 with dynamic models and upgrade prompts.
   - Rank 4 Breeding Lab with Dual-Nest Platform, DNA Extractor, and newborn cradle.
   - Owner Gate Archway, Dynamic Rank Billboard, and Anti-Griefing Security (`assert(plot.OwnerUserId == player.UserId)`).
   - All ProximityPrompts parented to `Attachment` at eye/chest level with `RequiresLineOfSight = false`.
3. Update `tools/sync-studio.mjs`:
   - Add `--world` option to bake `WorldMap` and `Plots` into the live Roblox Studio `.rbxl` file via MCP in Edit mode (`datamodel_type: "Edit"`).
   - Ensure existing prototype `WorldMap` and `Plots` in Workspace are cleanly upgraded/replaced without leaving orphan parts.
4. Synchronize into Roblox Studio and execute live verification:
   - Run `node tools/sync-studio.mjs --world --templates --validate`
   - Run `node tools/build-gdd-pages.mjs`
   - Test in Roblox Studio Edit/Play mode via MCP to ensure 0 errors, all prompts exist and are parented to `Attachment`, all 8 plots exist at $R = 360$ studs, and all biomes respond correctly.
5. Deliver comprehensive 5-component `handoff.md` in `.agents/teamwork/teamwork_preview_worker_m2/handoff.md`. Notify parent via `send_message`.
