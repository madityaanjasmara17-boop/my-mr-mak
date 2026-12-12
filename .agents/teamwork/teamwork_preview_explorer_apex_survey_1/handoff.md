# Handoff Report — Apex Drift GP Specification Mining Survey

**Agent**: `teamwork_preview_explorer_apex_survey_1` (Specification Miner)  
**Task**: Specification Discovery & Exhaustive Survey for "Apex Drift GP: Open-Top Rush"  
**Target Recipient**: Orchestrator (`3230c278-6901-48dd-8596-61cd62c73982`)  
**Date**: 2026-10-24T13:01:00Z  

---

## 1. Observation
- **Authoritative Dispatch & Request**: Reviewed `ORIGINAL_REQUEST.md` lines 62–196 timestamped `2026-10-24T12:50:23Z`. The request mandates a complete Roblox open-top arcade racing GDD and Luau reference implementation entitled **"Apex Drift GP: Open-Top Rush"**.
- **Mandatory Standards & Protocols**:
  - `C:\Users\Admin\.gemini\GEMINI.md`: Core Protocols 1 through 5, enforcing strict anti-amnesia re-reading, zero assumptions, Roblox MCP usage over Rojo/filesystem sync, anti-monolithic script architectures, and mandatory real-world verification.
  - `C:\Users\Admin\.gemini\role\game_dev.md`: Specific Roblox standards including scale-only UI (`UDim2`), `TextScaled = true`, `UIAspectRatioConstraint`, no script-generated UI for static elements, ProximityPrompt attachment standards to prevent camera culling, server authority on RemoteEvents, and no tight-loop `workspace:GetDescendants()`.
  - `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\AGENTS.md`: English workspace deliverables default, skills sync, `.env` privacy, and multi-tab HTML cards.
- **Reference Architectures & Existing Assets**:
  - Inspected `projects/peternakan-tycoon/data/animal-parts.json` (lines 1–60) and `tools/render-ranch-assets.mjs` (lines 1–60) for 3D part schema conventions (stud dimensions, local coordinates relative to ground-origin center, Motor6D joint rigging, cabinet oblique 3D projection formulas).
  - Inspected `workspace/workspace.json` (lines 1–217) and `workspace/2026-10-20_peternakan-tycoon/index.html` (lines 1–60) for HTML report card styling (`data-mak-report="document"`, `../_shared/report.css`, `../_shared/examples.css`, `../_shared/report.js`).
- **Discovery Deliverable**: Completed the exhaustive specification survey at `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_apex_survey_1\survey_specs.md` covering:
  - 10 open-top cars with exact quantitative statistics (Top Speed in studs/s & km/h, 0–100 km/h acceleration, turn rate, drift charge multiplier, nitro capacity, mass, passive perks, unlock costs) and standardized 22-part 3D model breakdowns.
  - 1 Grand Horizon Festival Paddock Lobby (600×600 studs, 8 zones) and 5 themed racing maps (Alpine, Volcanic, Glacier, Cyberpunk, Emerald Temple) with hazards, item boxes, boost pads, and exactly 2 detailed shortcuts per map (entry requirement and time saved).
  - Core gameplay mechanics: 3-tier drift-to-nitro math (slip angle $18^\circ–52^\circ$, counter-steer $1.0\times–1.45\times$, Blue/Orange/Purple-Gold sparks, 3-segment tank with Overboost & Hyper-Sonic Rush), 10 mystery skills with position-weighted RNG table, Mobile HP UX First (auto-gas, 3 steering modes, radial arc) and PC controls, 4-wheel raycast spring-damper suspension ($k=32,000, c=2,800$), and the instant Holo-Drone Auto-Recovery System (4 auto-triggers + 1 manual reset, <0.6s downtime, 2.5s Ghost invulnerability, +25% rolling start boost).
  - Extended progression: 4 game modes, 10 license ranks, garage tuning, economy, and Coach Raka onboarding tutorial.

---

## 2. Logic Chain
1. **From User Intent to Open-Top Definition**:
   The prompt specifically emphasizes "Open-Top Rush" where avatars are visibly seated in open cockpits. In Roblox racing, standard mesh cars with opaque tinted windows obscure player customization and animations. Defining roofless roadsters, barchettas, exocets, and buggies allows driver avatar procedural leaning (`Motor6D` torso roll into drifts) and steering wheel rotation to provide high visual juiciness.
2. **From Arcade Physics to 3-Tier Drift & Counter-Steer Math**:
   Pure physics-driven raycast vehicle simulations often suffer from sluggish or unpredictable drift behavior. By decoupling forward momentum from lateral slip during a drift hop and applying a bounded slip angle ($18^\circ–52^\circ$) modulated by counter-steering ($M_{counter} \le 1.45\times$), skilled apex clipping is rewarded while wall-grinding is penalized with instant charge resets.
3. **From Rubber-Banding to Fair Counterplay**:
   Arcade racing games must keep pack density high without feeling artificially punitive. The 10 mystery skills use position-weighted distribution (leaders receive shields, oil slicks, decoys; trailers receive meteors and autopilot overdrive), while every offensive skill includes a transparent audio-visual telegraph ($1.5\text{s}–1.8\text{s}$) and explicit counterplay (shields, evasive steering, obstacle cover).
4. **From Player Pain Points to Instant Holo-Drone Recovery**:
   Capsizing, falling off track edges, or wedging against guardrails causes extreme frustration in physics racing. Conventional 3–5 second respawn timers ruin race momentum. The specified Holo-Drone system executes in $<0.6\text{s}$ total downtime, teleports to the forward track tangent, and grants $2.5\text{s}$ Ghost invulnerability plus $+25\%$ rolling start boost, eliminating standing-start vulnerability and chain-ramming.
5. **From Mobile-First Imperative to Ergonomic UI**:
   Over 75% of Roblox players play on mobile devices. Standard WASD virtual layouts clutter small phone screens. An Auto-Gas toggle combined with a radial action arc on the bottom-right and selectable steering (split-touch, dynamic stick, gyro) ensures effortless thumb ergonomics.

---

## 3. Caveats
- **Read-Only Mining Scope**: As a specification investigator, this turn did not create source code in `projects/apex-drift-gp/` or HTML files in `workspace/2026-10-24_apex-drift-gp/`. All findings are documented in `survey_specs.md` as the authoritative blueprint for downstream builder and authoring subagents.
- **Physical Collision Meshes in Roblox**: The 15–22 parts per vehicle are designed to be generated procedurally as BaseParts inside a Model. When spawned in Roblox Studio, `ChassisBase` acts as the root physics part with `CustomPhysicalProperties`, while cosmetic parts (bumpers, lights, roll hoop) should have `CanCollide = false` to avoid suspension snagging against track curbs.

---

## 4. Conclusion
The specification survey for "Apex Drift GP: Open-Top Rush" is comprehensive, mathematically closed, and completely aligned with the user prompt, `ORIGINAL_REQUEST.md`, `GEMINI.md`, and `game_dev.md`. The design accounts for all 10 open-top vehicles, 1 lobby + 5 race circuits, 10 shortcuts, 3-tier drift physics, 10 mystery skills with rubberbanding RNG, Mobile/PC controls, raycast suspension, instant Holo-Drone auto-recovery, and full progression. Downstream engineering and workspace authoring agents can proceed with implementation without ambiguity.

---

## 5. Verification Method
1. **File Existence & Integrity Check**:
   - Inspect `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_apex_survey_1\survey_specs.md` to verify all quantitative tables, formulas, and part breakdowns.
   - Inspect `progress.md` and `DISPATCH.md` to verify heartbeat and workflow compliance.
2. **Quantitative Cross-Verification**:
   - Verify that all 10 cars sum to 10 unique perks and exactly 15–22 standardized part definitions.
   - Verify that all 5 maps have exactly 2 detailed shortcuts with explicit entry conditions and quantified time savings (ranging from 2.7s to 4.8s).
   - Verify that the position-weighted RNG table sums to 100% across all 3 race placement brackets (`1st–2nd`, `3rd–5th`, `6th–8th`).
   - Verify that the Holo-Drone recovery specification satisfies the 4 auto-triggers (`<0.25` up-vector for 0.85s, out-of-bounds, `<3` studs/s for 2.0s, `< -0.5` dot for 1.5s/3.5s) and $<0.6\text{s}$ total recovery downtime.
