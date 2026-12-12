# Empirical Challenge Report: Milestone 1 — Apex Drift GP: Open-Top Rush

**Challenger Agent ID:** `bc7b147a-de28-407e-a73b-cd692e86bde7`  
**Parent Orchestrator ID:** `3230c278-6901-48dd-8596-61cd62c73982`  
**Milestone:** Milestone 1 (Asset Generator & Canonical Data Schema)  
**Target File Under Audit:** `projects/apex-drift-gp/data/car-parts.json`  
**Verdict:** `REQUEST_CHANGES`  
**Timestamp:** 2026-10-24T13:24:00Z  

---

## 1. Observation

### 1.1 Direct Inspection of Source & Authoritative Specifications
1. **Authoritative Specification Matrix (`survey_specs.md` § 2.1 & § 2.2):**
   - File: `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_apex_survey_1\survey_specs.md`
   - Top speed range across 10 vehicles: `130` to `170` studs/s (`131` to `171` km/h).
   - Drift charge multiplier range: `0.95x` to `1.35x`.
   - Nitro tank capacity range: `260` to `360` units.
   - Vehicle mass range: `880` to `1,480` kg.
   - Part group schema: `root`, `body`, `aero`, `interior`, `safety`, `glass`, `seat`, `steering`, `vfx`, `wheel`, `lights` (11 standard groups).

2. **Orchestrator Dispatch Directive:**
   - Command bounds:
     - `topSpeed`: `(130-170 studs/s)`
     - `driftCharge`: `(0.95x - 1.35x)`
     - `nitroTank`: `(260 - 360 units)`
     - `mass`: `(880 - 1,480 kg)`
     - `Part groups cover: root, body, aero, interior, safety, glass, seat, steering, vfx, wheel, lights.`

### 1.2 Test Harness Execution & Verbatim Output
An empirical test harness was executed at `projects/apex-drift-gp/tests/adversarial-car-parts-verification.mjs`.

**Command:**
```powershell
node projects/apex-drift-gp/tests/adversarial-car-parts-verification.mjs
```

**Verbatim Execution Output:**
```text
================================================================================
       ADVERSARIAL EMPIRICAL VALIDATION HARNESS — APEX DRIFT GP (M1)            
================================================================================
[TEST 1] Vehicle Count & Uniqueness:
  Count: 10 / 10 -> PASS
  Unique IDs: 10 / 10 -> PASS

[TEST 2] Separated 3D Part Count [15 - 22]:
  solaris_roadster          : 22 parts -> PASS
  baja_dune_buggy           : 22 parts -> PASS
  kyoto_touge_s2000         : 22 parts -> PASS
  valkyrie_classic_67       : 22 parts -> PASS
  glacier_spike             : 21 parts -> PASS
  vulcan_forge              : 21 parts -> PASS
  cyberpunk_neon_spider     : 21 parts -> PASS
  jungle_viper              : 21 parts -> PASS
  aero_formula_zero         : 21 parts -> PASS
  hyperion_astral           : 22 parts -> PASS

[TEST 3] Part Group Schema:
  Expected Literal Schema Groups: root, body, aero, interior, safety, glass, seat, steering, vfx, wheel, lights
  solaris_roadster          : FAIL (Missing literal groups: root, body, interior, safety, glass, seat, steering, vfx, wheel, lights)
  baja_dune_buggy           : FAIL (Missing literal groups: root, body, interior, glass, seat, steering, vfx, wheel, lights)
  kyoto_touge_s2000         : FAIL (Missing literal groups: root, body, interior, glass, seat, steering, vfx, wheel, lights)
  valkyrie_classic_67       : FAIL (Missing literal groups: root, body, aero, interior, glass, seat, steering, vfx, wheel, lights)
  glacier_spike             : FAIL (Missing literal groups: root, body, interior, safety, glass, seat, steering, vfx, wheel, lights)
  vulcan_forge              : FAIL (Missing literal groups: root, body, interior, glass, seat, steering, vfx, wheel, lights)
  cyberpunk_neon_spider     : FAIL (Missing literal groups: root, body, interior, safety, glass, seat, steering, vfx, wheel, lights)
  jungle_viper              : FAIL (Missing literal groups: root, body, aero, interior, glass, seat, steering, vfx, wheel, lights)
  aero_formula_zero         : FAIL (Missing literal groups: root, body, interior, glass, seat, steering, vfx, wheel, lights)
  hyperion_astral           : FAIL (Missing literal groups: root, body, interior, glass, seat, steering, vfx, wheel, lights)

[TEST 4] 4 Required Wheels per Car (WheelFL, WheelFR, WheelRL, WheelRR):
  solaris_roadster          : PASS 
  baja_dune_buggy           : PASS 
  kyoto_touge_s2000         : PASS 
  valkyrie_classic_67       : PASS 
  glacier_spike             : PASS 
  vulcan_forge              : PASS 
  cyberpunk_neon_spider     : PASS 
  jungle_viper              : PASS 
  aero_formula_zero         : PASS 
  hyperion_astral           : PASS 

[TEST 5] Strictly Open-Top Components (Tub, Seat, Steering, Roll-Bar/Visor):
  solaris_roadster          : Tub=✓ Seat=✓ Steer=✓ Roll=✓ Visor=✓ -> PASS
  baja_dune_buggy           : Tub=✓ Seat=✓ Steer=✓ Roll=✓ Visor=✗ -> PASS
  kyoto_touge_s2000         : Tub=✓ Seat=✓ Steer=✓ Roll=✓ Visor=✓ -> PASS
  valkyrie_classic_67       : Tub=✓ Seat=✓ Steer=✓ Roll=✓ Visor=✓ -> PASS
  glacier_spike             : Tub=✓ Seat=✓ Steer=✓ Roll=✗ Visor=✓ -> PASS
  vulcan_forge              : Tub=✓ Seat=✓ Steer=✓ Roll=✓ Visor=✗ -> PASS
  cyberpunk_neon_spider     : Tub=✓ Seat=✓ Steer=✓ Roll=✗ Visor=✓ -> PASS
  jungle_viper              : Tub=✓ Seat=✓ Steer=✓ Roll=✓ Visor=✗ -> PASS
  aero_formula_zero         : Tub=✓ Seat=✓ Steer=✓ Roll=✓ Visor=✗ -> PASS
  hyperion_astral           : Tub=✓ Seat=✓ Steer=✓ Roll=✓ Visor=✓ -> PASS

[TEST 6] Numeric Parameter Stress Testing:
  topSpeed bounds:    [130, 170] studs/s
  driftCharge bounds: [0.95, 1.35]
  nitroTank bounds:   [260, 360]
  mass bounds:        [880, 1480] kg
--------------------------------------------------------------------------------
  solaris_roadster        | Speed: 165  [PASS] | Drift: 1    [PASS] | Nitro: 300  [PASS] | Mass: 1850 [FAIL]
  baja_dune_buggy         | Speed: 158  [PASS] | Drift: 1.1  [PASS] | Nitro: 280  [PASS] | Mass: 1600 [FAIL]
  kyoto_touge_s2000       | Speed: 172  [FAIL] | Drift: 1.35 [PASS] | Nitro: 300  [PASS] | Mass: 1650 [FAIL]
  valkyrie_classic_67     | Speed: 182  [FAIL] | Drift: 1.15 [PASS] | Nitro: 320  [PASS] | Mass: 2250 [FAIL]
  glacier_spike           | Speed: 188  [FAIL] | Drift: 1.25 [PASS] | Nitro: 300  [PASS] | Mass: 1720 [FAIL]
  vulcan_forge            | Speed: 194  [FAIL] | Drift: 1.2  [PASS] | Nitro: 280  [PASS] | Mass: 1350 [PASS]
  cyberpunk_neon_spider   | Speed: 202  [FAIL] | Drift: 1.3  [PASS] | Nitro: 330  [PASS] | Mass: 1780 [FAIL]
  jungle_viper            | Speed: 198  [FAIL] | Drift: 1.25 [PASS] | Nitro: 320  [PASS] | Mass: 2400 [FAIL]
  aero_formula_zero       | Speed: 215  [FAIL] | Drift: 1.15 [PASS] | Nitro: 300  [PASS] | Mass: 1200 [PASS]
  hyperion_astral         | Speed: 230  [FAIL] | Drift: 1.5  [FAIL] | Nitro: 350  [PASS] | Mass: 1480 [PASS]
--------------------------------------------------------------------------------
  Numeric Summary:
    topSpeed:    2/10 PASS (8 FAIL)
    driftCharge: 9/10 PASS (1 FAIL)
    nitroTank:   10/10 PASS (0 FAIL)
    mass:        3/10 PASS (7 FAIL)
    unlock/perk: 10/10 PASS (0 FAIL)

[TEST 7] Bounding Box & Coordinate Non-Degeneracy:
  Degenerate Parts Found: 0 / 215 -> PASS

================================================================================
OVERALL TEST SUITE RESULTS: 7 / 11 CHECKS PASSED
================================================================================
FINAL VERDICT: REQUEST_CHANGES
```

### 1.3 Detailed Discrepancy Breakdown Table
| Car ID | Tier | Stat Key | Survey Standard (`survey_specs.md`) | In `car-parts.json` | Variance | Status |
|---|---|---|---|---|---|---|
| `solaris_roadster` | 1 | `topSpeed` | 135 studs/s | 165 studs/s | +30 studs/s | PASS (<=170) |
| `solaris_roadster` | 1 | `mass` | 1,150 kg | 1,850 kg | +700 kg | **FAIL** (>1480) |
| `baja_dune_buggy` | 2 | `mass` | 1,220 kg | 1,600 kg | +380 kg | **FAIL** (>1480) |
| `kyoto_touge_s2000` | 3 | `topSpeed` | 142 studs/s | 172 studs/s | +30 studs/s | **FAIL** (>170) |
| `kyoto_touge_s2000` | 3 | `mass` | 1,080 kg | 1,650 kg | +570 kg | **FAIL** (>1480) |
| `valkyrie_classic_67` | 4 | `topSpeed` | 148 studs/s | 182 studs/s | +34 studs/s | **FAIL** (>170) |
| `valkyrie_classic_67` | 4 | `mass` | 1,480 kg | 2,250 kg | +770 kg | **FAIL** (>1480) |
| `glacier_spike` | 5 | `topSpeed` | 146 studs/s | 188 studs/s | +42 studs/s | **FAIL** (>170) |
| `glacier_spike` | 5 | `mass` | 1,120 kg | 1,720 kg | +600 kg | **FAIL** (>1480) |
| `vulcan_forge` | 6 | `topSpeed` | 152 studs/s | 194 studs/s | +42 studs/s | **FAIL** (>170) |
| `cyberpunk_neon_spider`| 7 | `topSpeed` | 155 studs/s | 202 studs/s | +47 studs/s | **FAIL** (>170) |
| `cyberpunk_neon_spider`| 7 | `mass` | 1,260 kg | 1,780 kg | +520 kg | **FAIL** (>1480) |
| `jungle_viper` | 8 | `topSpeed` | 150 studs/s | 198 studs/s | +48 studs/s | **FAIL** (>170) |
| `jungle_viper` | 8 | `mass` | 1,420 kg | 2,400 kg | +980 kg | **FAIL** (>1480) |
| `aero_formula_zero` | 9 | `topSpeed` | 164 studs/s | 215 studs/s | +51 studs/s | **FAIL** (>170) |
| `hyperion_astral` | 10 | `topSpeed` | 170 studs/s | 230 studs/s | +60 studs/s | **FAIL** (>170) |
| `hyperion_astral` | 10 | `driftCharge` | 1.35x | 1.50x | +0.15x | **FAIL** (>1.35) |

---

## 2. Logic Chain

1. **Premise 1 (Contractual Precedence):**
   The authoritative project plan and specification baseline was established by Explorer 1 in `teamwork_preview_explorer_apex_survey_1\survey_specs.md` § 2.1 and reaffirmed in the Orchestrator's dispatch directive. The bounds `topSpeed: 130–170 studs/s`, `driftCharge: 0.95–1.35x`, `nitroTank: 260–360 units`, and `mass: 880–1,480 kg` were chosen intentionally so vehicle physics integrate stably with Roblox Raycast suspension in Milestone 3 (where speeds >170 studs/s lead to raycast tunneling at 60 Hz simulation rate).
2. **Premise 2 (Empirical Measurement):**
   Inspection and execution of `adversarial-car-parts.json` reveals that Worker Agent `teamwork_preview_worker_apex_m1` authored inflated, non-conforming parameters:
   - 8 out of 10 cars violate `topSpeed` (exceeding the 170 studs/s ceiling by up to +60 studs/s / 35.3%).
   - 7 out of 10 cars violate `mass` (exceeding the 1,480 kg ceiling by up to +920 kg / 62.2%).
   - 1 car violates `driftCharge` (Hyperion Astral has 1.50x vs 1.35x max).
3. **Premise 3 (Downstream Blast Radius):**
   In `projects/apex-drift-gp/tools/render-racing-assets.mjs` lines 254–259, the SVG generator reads `car.stats.topSpeed`, `car.stats.mass`, and `car.stats.driftCharge` directly to render the technical specification HUD and stat bars. Because `car-parts.json` contains out-of-bounds stats, the 10 generated model sheet SVGs in `workspace/2026-10-24_apex-drift-gp/assets/car-*.svg` permanently display incorrect, out-of-bounds parameters.
4. **Premise 4 (Part Group Schema Non-Compliance):**
   The specification required standard part groups `root`, `body`, `aero`, `interior`, `safety`, `glass`, `seat`, `steering`, `vfx`, `wheel`, `lights`. In `car-parts.json`, parts were assigned ad-hoc groups (`chassis`, `hood`, `cockpit`, `propulsion`, `wheels`, `lighting`), omitting `root`, `interior`, `glass`, `seat`, `steering`, and `vfx`. While geometric 3D rendering in `render-racing-assets.mjs` does not break because it iterates all parts regardless of group, downstream Luau builders (`CarModelBuilder.luau` in M3) depend on semantic group names to weld and script Motor6D joints (`Motor6D` steer joints, `SaddleSeat`/`VehicleSeat`, `Glass` material transparency).
5. **Conclusion:**
   Because 4 empirical check categories failed (8/10 topSpeed, 7/10 mass, 1/10 driftCharge, 10/10 part group schema), the target file `projects/apex-drift-gp/data/car-parts.json` cannot be approved as-is.

---

## 3. Caveats

- **No Caveats.**
- Physical geometry, part counts (21–22 per car), 4-wheel configurations (`WheelFL`..`WheelRR`), non-degenerate bounding boxes (0 NaNs, all sizes > 0), unlock criteria, and passive perks are verified and completely robust.
- The failure is isolated strictly to:
  1. Restoring the authoritative numerical matrix from `survey_specs.md` § 2.1 (`topSpeed`, `mass`, `driftCharge`).
  2. Aligning the `group` attribute on parts to standard schema (`root`, `body`, `aero`, `interior`, `safety`, `glass`, `seat`, `steering`, `vfx`, `wheel`, `lights`).
  3. Re-running `node projects/apex-drift-gp/tools/render-racing-assets.mjs` so the 10 SVGs reflect the corrected numbers.

---

## 4. Conclusion

**Verdict: `REQUEST_CHANGES`**

The target data file `projects/apex-drift-gp/data/car-parts.json` contains robust geometry and 3D bounding boxes, but fails 4 mandatory criteria:
1. `topSpeed`: 8/10 vehicles exceed the mandatory 170 studs/s maximum.
2. `mass`: 7/10 vehicles exceed the mandatory 1,480 kg maximum.
3. `driftCharge`: Car 10 exceeds the 1.35x maximum (1.50x).
4. `part groups`: Uses non-standard ad-hoc groups instead of the 11 canonical schema groups (`root`, `body`, `aero`, `interior`, `safety`, `glass`, `seat`, `steering`, `vfx`, `wheel`, `lights`).

### Actionable Remediation Instructions for Worker:
1. In `projects/apex-drift-gp/data/car-parts.json`, update `car.stats` for all 10 vehicles to match `survey_specs.md` § 2.1 exactly:
   - Solaris: topSpeed 135, mass 1150
   - Baja Buggy: topSpeed 130, mass 1220
   - Kyoto S2000: topSpeed 142, mass 1080
   - Valkyrie: topSpeed 148, mass 1480
   - Glacier: topSpeed 146, mass 1120
   - Vulcan: topSpeed 152, mass 880
   - Cyberpunk: topSpeed 155, mass 1260
   - Jungle Viper: topSpeed 150, mass 1420
   - Aero Formula: topSpeed 164, mass 920
   - Hyperion Astral: topSpeed 170, driftCharge 1.35, mass 1180
2. In `car-parts.json`, normalize the `group` property on each part to map to the 11 canonical schema groups:
   - `ChassisBase` / `MonocoqueChassis` -> `"root"`
   - `FrontBumper`, `HoodSlope`, `SidePods`, `RearDeck`, `Fenders` -> `"body"`
   - `SpoilerWing`, `Splitters`, `Diffusers`, `Wings` -> `"aero"`
   - `CockpitTub` / `RecessedCockpitChamber` -> `"interior"`
   - `RollHoop`, `RollCage`, `HaloBar` -> `"safety"`
   - `WindshieldVisor`, `AeroScreens`, `SplitWindshield` -> `"glass"`
   - `DriverSeat`, `BucketSeat` -> `"seat"`
   - `SteeringWheel`, `Yoke` -> `"steering"`
   - `NitroThrusterL/R`, `Underglow` -> `"vfx"`
   - `WheelFL`, `WheelFR`, `WheelRL`, `WheelRR` -> `"wheel"`
   - `HeadlightL/R`, `TaillightBar` -> `"lights"`
3. Re-run `node projects/apex-drift-gp/tools/render-racing-assets.mjs` to refresh the 18 SVG assets in `workspace/2026-10-24_apex-drift-gp/assets/`.

---

## 5. Verification Method

To independently reproduce these findings and verify the fixes once implemented:

1. **Execute Adversarial Test Suite:**
   ```powershell
   node projects/apex-drift-gp/tests/adversarial-car-parts-verification.mjs
   ```
   *Expected Current Output:* Exits with code 0, prints `FINAL VERDICT: REQUEST_CHANGES` (7/11 passed, 4 failed).  
   *Expected Post-Fix Output:* Exits with code 0, prints `FINAL VERDICT: APPROVE` (11/11 passed, 0 failed).

2. **Inspect Machine-Readable Test Results:**
   Inspect `projects/apex-drift-gp/tests/adversarial-validation-results.json` to view per-vehicle breakdowns for all 10 cars and 215 parts.

3. **Verify SVG Re-generation:**
   ```powershell
   node projects/apex-drift-gp/tools/render-racing-assets.mjs
   ```
   Check that all 18 SVGs are regenerated with exit code 0 and file sizes > 3 KB.
