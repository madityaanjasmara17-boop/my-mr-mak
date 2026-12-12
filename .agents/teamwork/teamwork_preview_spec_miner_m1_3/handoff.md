# Handoff Report: M1 Procedural Animal Models & Motor6D Animation Specification

## 1. Observation
1. **Assignment & Role**: Assigned as `teamwork_preview_spec_miner` (M1 Spec Miner: Model Builder & Animations) to investigate and specify `AnimalModelBuilder.luau`, `AnimalAnimationController.luau`, and `AnimalParts.luau` in `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_spec_miner_m1_3`.
2. **Authoritative Sources**:
   - `ORIGINAL_REQUEST.md` (lines 19-20, 51-53): Mandates building and storing all 54 templates (`Baby_<Species>`, `Adult_<Species>`, `Egg_<Species>` for 18 species) in `ServerStorage.AnimalTemplates` using `data/animal-parts.json` part specifications, real-time Motor6D animations for 4 rig styles (`Quadruped`, `BipedalDino`, `WingedQuadruped`, `WingedWyvern`), 42° wing flapping, rotating astral halos, Attachment-based ProximityPrompts, and Scale-only BillboardGui NameTags.
   - `PROJECT.md` (lines 17-20, 63-71, 105-137): Outlines Rojo layout (`src/shared`, `src/server`, `src/client`), `tools/gen-animalparts.mjs`, `AnimalParts.luau`, `AnimalModelBuilder.luau`, and interface contracts (`BuildAnimalModel`, `BuildEggModel`, `InitializeServerStorageTemplates`, `CreateBlockyAnimal`).
   - `GEMINI.md` and `role/game_dev.md` (lines 22-26, 37-40):
     - Line 23: "WAJIB MENGGUNAKAN SCALE, BUKAN OFFSET: Saat membuat atau mengedit UI... DILARANG KERAS menggunakan ukuran pixel absolut (Offset). Anda WAJIB menggunakan Scale untuk Size maupun Position..."
     - Line 24: "WAJIB MENGAKTIFKAN TEXTSCALED... TextScaled = true..."
     - Line 25: "WAJIB MENGGUNAKAN UIASPECTRATIOCONSTRAINT..."
     - Line 38-40: "DILARANG TARUH PROMPT DI TENGAH PART RAKSASA... WAJIB GUNAKAN ATTACHMENT... sejajar dengan tinggi mata/dada karakter pemain..."
   - `projects/peternakan-tycoon/src/AnimalModelBuilder.luau`:
     - Line 385: `tagGui.Size = UDim2.new(0, 210, 0, 70)` uses pixel offsets instead of scale-only sizing.
     - Lines 115-159 & 206-252: Uses hardcoded imperative `if/else` checks for specific parts rather than systematically consuming a transpiled `AnimalParts.luau` data module.
     - Line 463-496: `InitializeServerStorageTemplates()` builds 54 templates across 18 species in `ServerStorage.AnimalTemplates`.
   - `projects/peternakan-tycoon/src/AnimalAnimationController.luau`:
     - Lines 77-81: Wing flapping amplitude: `local flapAmp = if isFlying then math.rad(42) elseif isMoving then math.rad(26) else math.rad(10)`.
     - Lines 71: Cosmic Dragon halo rotation: `haloJoint.C0 = initHaloC0 * CFrame.Angles(0, clock * 1.4, math.sin(clock * 2) * 0.08)`.
     - Lines 117-134: Diagonal quadruped leg swing vs bipedal dino alternating stride.
   - `data/animal-parts.json`:
     - 18 species: Chicken, Pig, Sheep, Cow, Goat, Alpaca, DireWolf, SaberTiger, Velociraptor, Triceratops, Stegosaurus, TRex, Unicorn, Griffin, Phoenix, IceWyvern, InfernoDragon, CosmicDragon.
     - 4 rigs: BipedalDino (3), Quadruped (10), WingedQuadruped (3), WingedWyvern (2).
     - Standardized part groups: `root`, `head`, `jaw`, `tail`, `wingL`, `wingR`, `leg1`, `leg2`, `leg3`, `leg4`.

## 2. Logic Chain
1. *From Observation 2 (`animal-parts.json` & `PROJECT.md` Feature 2)*: Each animal is already specified as an exact collection of 3D parts with names, groups, dimensions, coordinates, colors, and materials. Generating `src/shared/AnimalParts.luau` via `tools/gen-animalparts.mjs` provides a type-safe, canonical Lua table for runtime consumption.
2. *From Observation 2 (`AnimalModelBuilder.luau` line 115-252)*: Hardcoded conditional blocks in `AnimalModelBuilder.luau` only cover a subset of parts and duplicate logic. Refactoring `BuildAnimalModel` to iterate over `speciesData.Parts` allows 100% of the parts across all 18 species to be created automatically.
3. *From Observation 2 (`animal-parts.json` group structure)*: Grouping parts into `root`, `head`, `jaw`, `tail`, `wingL`, `wingR`, and `leg1..4` establishes a clean two-tier rigging hierarchy:
   - Primary part per group connects to `Torso` (or `Head` for `jaw`) via `Motor6D`.
   - All secondary parts in the group weld to the primary part via `WeldConstraint`.
   - As a result, when `Head`, `Tail`, or limbs rotate in procedural animations, all attached features (horns, eyes, plates, spikes, crests, fur) move with their parent bone without needing separate Motor6Ds.
4. *From Observation 2 (`game_dev.md` lines 37-40)*: For giant species (T-Rex, Triceratops, Dragons), placing prompts at torso center causes camera frustum culling when the player is close to the head or feet. Parenting `FeedPrompt`, `WalkPrompt`, and `RidePrompt` to `PromptAttachment` at chest/eye level (`Y = 2.5–5.0` studs) with `RequiresLineOfSight = false` eliminates prompt disappearance.
5. *From Observation 2 (`game_dev.md` lines 22-26 & `AnimalModelBuilder.luau` line 385)*: `tagGui.Size = UDim2.new(0, 210, 0, 70)` violates the mandatory Scale-only rule. Replacing this with `UDim2.new(0.14, 0, 0.05, 0)`, combined with `TextScaled = true` and `UIAspectRatioConstraint (3.0)`, ensures responsive scaling across mobile, tablet, and PC screens.
6. *From Observation 2 (`AnimalAnimationController.luau`)*: Running the procedural animation loop on the client (via `CollectionService` tag `"RanchAnimal"`) frees the server from high-frequency Heartbeat overhead while rendering smooth 60–120 FPS animations locally.

## 3. Caveats
- No code was implemented or modified in the repository, adhering strictly to the read-only Spec Miner role.
- While `data/animal-parts.json` contains full geometry for all 18 species, `tools/gen-animalparts.mjs` and `src/shared/AnimalParts.luau` are scheduled to be implemented by the M1 developer agent.
- `BillboardGui` in Roblox sizes relative to screen viewport when using Scale. A Scale value of `UDim2.new(0.14, 0, 0.05, 0)` with `UIAspectRatioConstraint (3.0)` was specified to guarantee compliance with `game_dev.md` (zero pixel offsets).

## 4. Conclusion
The comprehensive specification for `AnimalModelBuilder.luau`, `AnimalAnimationController.luau`, and `AnimalParts.luau` has been completed and saved to:
`D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_spec_miner_m1_3\spec_models_anim.md`.
It provides full data schemas, Motor6D joint hierarchy tables, exact mathematical formulas for all 6 animation states, anti-camera culling prompt positions, scale-only UI rules, and the complete 54-template ServerStorage persistence strategy.

## 5. Verification Method
1. Inspect the specification document:
   `view_file` at `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_spec_miner_m1_3\spec_models_anim.md`.
2. Cross-reference the specified 18 species and 4 rig styles against `data/animal-parts.json` using PowerShell:
   `(Get-Content "projects\peternakan-tycoon\data\animal-parts.json" -Raw | ConvertFrom-Json).species | Select-Object id, era, rig`.
3. Invalidation Conditions:
   - If `AnimalParts.SpeciesData` does not contain all 18 species.
   - If any UI element in `BillboardGui` retains non-zero pixel offset.
   - If any interactive prompt is parented directly to a Part rather than an eye-level `Attachment`.
