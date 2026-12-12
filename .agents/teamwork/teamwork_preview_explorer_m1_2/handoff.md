# Handoff Report: Canonical Animal Parts Transpiler Explorer

**Author**: `teamwork_preview_explorer` (M1 Parts Transpiler Explorer)  
**Date**: 2026-10-24  
**Working Directory**: `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_m1_2`  
**Handoff Type**: Hard (Investigation & Transpiler Plan Complete)  
**Deliverable**: `plan_transpiler.md`  

---

## 1. Observation

1. **Canonical Bestiary JSON**:
   - File `projects/peternakan-tycoon/data/animal-parts.json` contains:
     - 18 species definitions across 4 eras: `Chicken`, `Pig`, `Sheep`, `Cow`, `Goat`, `Alpaca`, `DireWolf`, `SaberTiger`, `Velociraptor`, `Triceratops`, `Stegosaurus`, `TRex`, `Unicorn`, `Griffin`, `Phoenix`, `IceWyvern`, `InfernoDragon`, `CosmicDragon`.
     - 249 base parts in total (14 + 13 + 12 + 15 + 12 + 12 + 14 + 16 + 15 + 13 + 13 + 17 + 13 + 13 + 13 + 12 + 17 + 15 = 249).
     - Each part specifies `name` (string), `group` (string), `size` ([X, Y, Z] numbers), `pos` ([X, Y, Z] numbers), `color` ([R, G, B] integers), and optional `rot` ([RX, RY, RZ] Euler degrees), `material` (observed: `"Fabric"`, `"Metal"`, `"Neon"`), and `highlight` (boolean).
     - 10 distinct Motor6D groups are present: `"root"`, `"head"`, `"jaw"`, `"tail"`, `"wingL"`, `"wingR"`, `"leg1"`, `"leg2"`, `"leg3"`, `"leg4"`.

2. **Mountable Species & Saddle Deficit**:
   - In `animal-parts.json`, 17 of 18 species have `"mountable": true` (`Chicken` is the only species with `"mountable": false`).
   - Exactly 10 species have an explicit `"SaddleSeat"` part defined in `parts`: `Pig`, `Cow`, `Goat`, `DireWolf`, `SaberTiger`, `Velociraptor`, `Triceratops`, `TRex`, `Unicorn`, `InfernoDragon`.
   - Exactly 7 mountable species lack a `"SaddleSeat"` part in `parts`: `Sheep`, `Alpaca`, `Stegosaurus`, `Griffin`, `Phoenix`, `IceWyvern`, `CosmicDragon`.
   - All 18 species have a `"Torso"` part centered at X = 0: `pos: [0, Py, 0]`, `size: [Tx, Ty, Tz]`.

3. **Interface Contract & Project Layout**:
   - `PROJECT.md` line 64–65 specifies:
     ```
     AnimalParts.SpeciesData[speciesName]:
     { era: string, rig: string, parts: { [number]: PartSpec }, baseWeight: number, buyPrice: number, baseSellPrice: number, rideSpeed: number, flightCapable: boolean }
     ```
   - Notice property name differences between JSON and Contract:
     - JSON `weightKg` maps to Contract `baseWeight`
     - JSON `sellPrice` maps to Contract `baseSellPrice`
     - JSON `flyable` maps to Contract `flightCapable`
   - `projects/peternakan-tycoon/src/` currently does not have `shared/`, `server/`, or `client/` subdirectories created yet.

4. **Sibling Architecture (`projects/nasgor-km13`)**:
   - `projects/nasgor-km13/tools/gen-ghostparts.mjs` converts `data/ghost-parts.json` into `src/shared/GhostParts.luau` using a clean ESM serializer.
   - Node runtime: Node.js v22.22.0 is installed on the machine at `C:\laragon\bin\nodejs\node-v22\node.exe`.

---

## 2. Logic Chain

1. **Data Completeness & Ingestion (Step 1 -> Step 2)**:
   - Direct inspection of `data/animal-parts.json` confirmed 18 species and 249 parts.
   - The transpiler must read `animal-parts.json`, iterate through each species, and validate that all 18 species and their part properties are correctly retained.

2. **Resolving the Saddle Seat Gap (Step 2 -> Step 3)**:
   - Players mount animals via `SaddleSeat`. Downstream mounting controllers (`MountAndRidingServer.luau`, `MountFlightClient.luau`) expect every mountable animal model to contain a `SaddleSeat` part.
   - Inspection of the 10 existing saddles in `animal-parts.json` revealed consistent geometric relationships to the `Torso`:
     - Width `Sx`: `~0.65 * Tx`
     - Length `Sz`: `~0.40 * Tz`
     - Thickness `Sy`: `0.28` (small) to `0.40` (giant)
     - Height `PosY`: `TorsoTopY + (Sy * 0.5) - 0.03` (flush atop torso with 0.03 stud sink)
     - Longitude `PosZ`: `0.10` to `0.25`
   - By embedding this procedural generation formula into `tools/gen-animalparts.mjs`, all 7 missing saddles (`Sheep`, `Alpaca`, `Stegosaurus`, `Griffin`, `Phoenix`, `IceWyvern`, `CosmicDragon`) are automatically synthesized and appended to their species' `parts` list.
   - This results in `249 + 7 = 256` total transpiled parts, ensuring 100% of mountable species (17/17) have a functional `SaddleSeat`.

3. **Luau Strict Typing & Dual Contract Export (Step 3 -> Step 4)**:
   - `AnimalParts.luau` must start with `--!strict` to pass static type checking.
   - To serve both general tycoon services and the model builder:
     - `AnimalParts.Species` exports the full 21-attribute metadata table for each species.
     - `AnimalParts.SpeciesData` exports the exact `PROJECT.md` line 65 interface contract (`era`, `rig`, `parts`, `baseWeight`, `buyPrice`, `baseSellPrice`, `rideSpeed`, `flightCapable`).
     - Conversion helper functions (`GetPartSize`, `GetPartPos`, `GetPartCFrame`, `GetPartColor`, `GetPartMaterial`, `GetSaddle`, `GetTorso`, `GetPartsByGroup`) eliminate conversion boilerplate in `AnimalModelBuilder.luau`.

4. **Directory Resilience (Step 4 -> Step 5)**:
   - Because `src/shared` does not yet exist on disk, `tools/gen-animalparts.mjs` must call `fs.mkdirSync(outputDir, { recursive: true })` prior to `fs.writeFileSync`.

---

## 3. Caveats

- **Egg Template Parts**: `data/animal-parts.json` specifies parts for baby/adult animal bodies, but does not specify individual parts for eggs. Egg templates (`Egg_<Species>`) are constructed procedurally by `AnimalModelBuilder.BuildEggModel` using `shellSize` and `RuneBand` based on species scale and primary/accent colors.
- **Node PATH Environment**: On this Windows machine, `node` is not in the default PowerShell `$env:PATH`, but is verified at `C:\laragon\bin\nodejs\node-v22\node.exe`. Transpiler scripts and verification commands must support both `node` and the direct path `& "C:\laragon\bin\nodejs\node-v22\node.exe"`.
- **Read-Only Scope**: This agent is strictly an explorer and did NOT modify or write any production code in `projects/peternakan-tycoon/src/` or `tools/`. All specifications are documented in `plan_transpiler.md`.

---

## 4. Conclusion

The transpiler design for `tools/gen-animalparts.mjs` is completely specified in `plan_transpiler.md`. When implemented, the tool will:
1. Parse all 18 species from `data/animal-parts.json`.
2. Procedurally inject anatomically calibrated `SaddleSeat` parts for the 7 mountable species lacking explicit saddles.
3. Emit a `--!strict` Luau module `src/shared/AnimalParts.luau` containing 256 parts, full species metadata, the exact `SpeciesData` interface contract, and zero-cost conversion helpers.
4. Provide the exact foundational data layer required for `AnimalModelBuilder.luau` to build all 54 templates in `ServerStorage.AnimalTemplates`.

---

## 5. Verification Method

To verify the investigation findings and resulting plan independently:
1. **Inspect Plan Artifact**:
   - Read `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_m1_2\plan_transpiler.md`.
2. **Verify Species & Part Counts in Canonical JSON**:
   Run in terminal:
   ```powershell
   & "C:\laragon\bin\nodejs\node-v22\node.exe" -e "const d = JSON.parse(require('fs').readFileSync('projects/peternakan-tycoon/data/animal-parts.json', 'utf8')); console.log('Species:', d.species.length); console.log('Base parts:', d.species.reduce((acc, s) => acc + s.parts.length, 0)); console.log('Mountable lacking saddle:', d.species.filter(s => s.mountable && !s.parts.some(p => p.name === 'SaddleSeat')).map(s => s.id));"
   ```
   **Expected Result**:
   - `Species: 18`
   - `Base parts: 249`
   - `Mountable lacking saddle: [ 'Sheep', 'Alpaca', 'Stegosaurus', 'Griffin', 'Phoenix', 'IceWyvern', 'CosmicDragon' ]` (7 species).
3. **Invalidation Conditions**:
   - If any of the 18 species is omitted or altered in `AnimalParts.luau`.
   - If any of the 7 mountable species lacks a `SaddleSeat` in `AnimalParts.luau`.
   - If `AnimalParts.SpeciesData[speciesName]` keys do not match `PROJECT.md` line 65.
