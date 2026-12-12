# Handoff Report: Specification Analysis & Requirements Survey
# Ranch Masters: From Farmstead to Dino & Dragon Sanctuary

- **Author:** teamwork_preview_explorer (Specification Explorer)
- **Role:** Explorer (Read-only Investigation & Synthesis)
- **Working Directory:** `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_survey_1`
- **Date:** 2026-10-24T03:52:00Z
- **Target Deliverable:** `survey_requirements.md`

---

## 1. Observation

1. **Authoritative Specification Sources Inspected:**
   - `ORIGINAL_REQUEST.md:1-60`: Outlines requirements R1 to R5 (18-species procedural templates, 1200×1200 world blueprint, 3 acquisition & 3 monetization methods, 10 ranks & 4 skill trees, 8-step tutorial with 10s SpottedGold pig and 60s InfernoDragon trial mount, and verification harness).
   - `projects/peternakan-tycoon/GDD.md:1-326`: Defines executive summary, map blueprints (BP-01 to BP-05), 10 Tamer Ranks, 18 Species full specs, 9 adult mutation tiers, and active time reduction formulas.
   - `projects/peternakan-tycoon/data/animal-parts.json:1-706`: Canonical part coordinates, scales, color tuples, materials, diet types, buy/sell prices, weights, and ride speeds for all 18 species.
   - `workspace/2026-10-20_peternakan-tycoon/index.html:1-859`: Complete HTML GDD report with map layout, 10 ranks, 4 skill trees (20 nodes), 3 acquisition methods, 3 monetization methods, wait time matrix, 8-level food machines, 9 mutation tiers, 8-step tutorial, and blueprint dimensions.
   - `workspace/2026-10-20_peternakan-tycoon/bestiary.html:1-3021`: 18 visual model sheets with part-separation specifications.
   - `C:\Users\Admin\.gemini\GEMINI.md:1-98` and `C:\Users\Admin\.gemini\role\game_dev.md:1-84`: Mandatory rules including no script-generated UI (StarterGui physical GUI + controllers), UDim2 Scale only, TextScaled = true, UIAspectRatioConstraint, explicit 'X' exit buttons, attachment-based ProximityPrompts for large parts, and network ownership rules.

2. **Codebase Discrepancies & Existing Implementation Findings:**
   - In `projects/peternakan-tycoon/src/PlotManager.luau:133-148`: Uses placeholder `plotDistance = 160` studs and `Vector3.new(100, 1, 100)` plot floor, missing Central Plaza (`BP-01` to `BP-04`), $R = 360$ radius, $140 \times 140$ 4-era enclosures, incubator, altar, breeding lab, and 4 biomes.
   - In `projects/peternakan-tycoon/src/TutorialController.luau:18-70, 107-160`: Contains only 5 tutorial steps, builds UI via script (`createTutorialHUD` using `Instance.new("ScreenGui")` — violating `game_dev.md:26`), and lacks the 10s fast-growth `SpottedGold` starter pig trigger and the 60s `InfernoDragon` Guest Trial Mount landing sequence.
   - In `projects/peternakan-tycoon/src/AnimalConfig.luau:804`: Food machine Level 5 name has a typo: `" ekstraktor Protein Dino Mk.5"` with leading whitespace and lowercase 'e'.
   - In `projects/peternakan-tycoon/src/`: All 13 Luau files are currently stored in a flat directory, which does not match the standard Rojo layout (`src/shared`, `src/server`, `src/client`) seen in reference sibling `projects/nasgor-km13/default.project.json`.

---

## 2. Logic Chain

1. **From Observation 1 to Game Parameter Completeness:**
   Cross-referencing `animal-parts.json` with `GDD.md` and `index.html` confirmed exact numerical consistency across all 18 species (growth times 45s to 3000s, incubation times 0s to 360s, diet categories, buy prices $25 to $85M, base sell prices $60 to $300M, ride speeds 0 to 60 studs/s, and base weights 2.5 kg to 9,999 kg).
2. **From Observation 1 to Mathematical Consistency in Systems:**
   - The 9 mutation tier weights sum to exactly $720 + 75 + 60 + 45 + 40 + 30 + 18 + 8 + 4 = 1,000$, yielding exact integer percentages from 72.0% down to 0.4%, with multipliers from 1.0x to 65.0x.
   - The 10 Tamer Ranks require total XP from 0 to 3,000,000 and award a cumulative total of 29 Skill Points.
   - The 4 Skill Trees require 11 SP per tree (1 + 1 + 2 + 3 + 4 = 11 SP), totaling 44 SP for complete mastery.
   - The Grand Weighbridge formula properly multiplies BaseSellPrice, weight ratio, mutation tier, rank bonus, skill bonus, event bonus, and bounty multiplier.
3. **From Observation 2 to Implementation Roadmap Requirements:**
   - Because `PlotManager.luau` currently places plots at radius 160 with single wooden pens, it must be rewritten to instantiate the full CAD blueprint: Central Plaza (`BP-01`), Emporium (`BP-02`), Weighbridge (`BP-03`), Guild Hall (`BP-04`), 8 plots at radius $R=360$ (`BP-05`) with 4 Era zones, and the 4 outer exploration biomes with proximity triggers.
   - Because `TutorialController.luau` violates `game_dev.md` by constructing GUI in code and implements only 5 of 8 steps, it must be restructured to control physical `StarterGui` assets across all 8 FTUE steps including the 10s fast-growth `SpottedGold` pig and 60s `InfernoDragon` Guest Trial Mount.

---

## 3. Caveats

- **Network / Live Studio Execution:** No live Roblox Studio instance was modified during this turn as per the read-only exploration boundary.
- **Source Code Preserved:** No source code in `projects/peternakan-tycoon/src/` was edited or modified. All findings are purely observational and synthesized into documentation.

---

## 4. Conclusion

All required game specifications, entity attributes, mathematical constants, rig classifications, and world coordinates for "Ranch Masters: From Farmstead to Dino & Dragon Sanctuary" have been comprehensively enumerated and documented in `survey_requirements.md`. 

The downstream implementation team has an unambiguous, fully reconciled technical contract covering:
1. 18 Species (54 templates) and 4 rig procedural animations.
2. 9 Adult Mutation Tiers (exact weights, multipliers, visuals).
3. 10 Tamer Ranks & 4 Skill Trees (20 nodes).
4. 3 Acquisition & 3 Monetization methods.
5. 8-Step FTUE Tutorial sequence.
6. 1200×1200 World Blueprint (`BP-01` to `BP-05`) and 4 Biomes.
7. Architectural remediation items (Rojo folder layout, UI physical separation, typo fix).

---

## 5. Verification Method

To verify the findings and specifications independently:
1. **Inspect Survey Deliverable:**
   Check `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_survey_1\survey_requirements.md` using `view_file`.
2. **Verify 18 Species Data Alignment:**
   Compare `survey_requirements.md` Section 2 against `projects/peternakan-tycoon/data/animal-parts.json` and `projects/peternakan-tycoon/GDD.md`.
3. **Verify Blueprint Coordinates:**
   Compare Section 10 against `workspace/2026-10-20_peternakan-tycoon/index.html` Section 8 (`BP-01` to `BP-05`).
4. **Invalidation Conditions:**
   Any change to base sell prices, species rig assignments, rank XP thresholds, or blueprint coordinates in `GDD.md` or `animal-parts.json` would necessitate an update to `survey_requirements.md`.
