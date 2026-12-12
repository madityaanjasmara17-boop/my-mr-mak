## 2026-10-24T03:59:44Z
You are teamwork_preview_spec_miner (M1 Spec Miner: Model Builder & Animations).
Your working directory is: `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_spec_miner_m1_3`

MANDATORY FIRST STEP:
Read the following authoritative files in full before beginning:
1. `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\ORIGINAL_REQUEST.md` (MUST READ FIRST)
2. `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\PROJECT.md`
3. `C:\Users\Admin\.gemini\GEMINI.md` and `C:\Users\Admin\.gemini\role\game_dev.md`
4. `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\projects\peternakan-tycoon\src\AnimalModelBuilder.luau`
5. `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\projects\peternakan-tycoon\src\AnimalAnimationController.luau`
6. `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\workspace\2026-10-20_peternakan-tycoon\bestiary.html`

OBJECTIVE:
Investigate and specify the exact logic for:
1. `AnimalModelBuilder.luau`:
   - How `BuildAnimalModel(speciesName, isBaby)` will consume `AnimalParts.luau` to instantiate all multi-part models with accurate dimensions, colors, materials, and Motor6D joints connecting child parts to the root torso.
   - `BuildEggModel(speciesName)` for all 18 species with pulsing aesthetic and prompts.
   - `InitializeServerStorageTemplates()`: Building all 54 templates (`Baby_<Species>`, `Adult_<Species>`, `Egg_<Species>` for 18 species) inside `ServerStorage.AnimalTemplates`.
   - Ensuring every interactive prompt is parented to an `Attachment` at eye level (anti-camera culling per `game_dev.md`).
   - Ensuring `BillboardGui` NameTags follow Scale-only and `TextScaled = true`.
2. `AnimalAnimationController.luau`:
   - Real-time procedural Motor6D animations for all 4 rig styles (`Quadruped`, `BipedalDino`, `WingedQuadruped`, `WingedWyvern`).
   - Mathematical oscillation parameters for idle breathing, diagonal/bipedal gait, head dips, jaw movement, 42° wing flapping, and rotating astral halos.

SCOPE BOUNDARIES:
- Read-only investigation. DO NOT write or modify source code files or tests.

OUTPUT REQUIREMENTS:
Write your recommendations to:
`D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_spec_miner_m1_3\spec_models_anim.md`
and write your standard `handoff.md` in your working directory.
When finished, notify me via send_message with your handoff report path.
