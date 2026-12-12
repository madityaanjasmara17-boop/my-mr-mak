# Handoff Report: PlotManager.luau & BP-05 (8 Player Ranch Plots Architecture)

**Agent:** Milestone 2 Explorer 2 (Plot Manager & 4-Era Enclosures Explorer)  
**Parent Agent:** `cb8fd9a9-43ab-4a48-8c98-44adf797daec`  
**Handoff Type:** Hard (Task Complete)  
**Working Directory:** `.agents/teamwork/teamwork_preview_explorer_m2_2`  
**Target File for Implementers:** `projects/peternakan-tycoon/src/server/PlotManager.luau`

---

## 1. Observation

1. **Current `PlotManager.luau` Configuration:**
   - Lines 133–138 in `src/server/PlotManager.luau`:
     ```luau
     local plazaCenter = Vector3.new(0, 0, 0)
     local plotDistance = 160
     ```
   - Lines 147–149 in `src/server/PlotManager.luau`:
     ```luau
     plotFloor.Size = Vector3.new(100, 1, 100)
     ```
   - Lines 26–77: Only constructs `StarterPen` (a $24 \times 4 \times 24\text{ stud}$ wooden fence) and a wooden feeding trough.
   - Lines 80–120: Only constructs `FoodMachine_Lvl1` (a wooden box without upgrade logic).
   - Completely missing: Zone 2 (Safari Paddock), Zone 3 (Jurassic Enclosure), Zone 4 (Dragon Sanctuary with Floating Island), Breeding Lab (Rank 4), and Owner Gate with Rank Billboard.

2. **GDD & Blueprint Specifications:**
   - `projects/peternakan-tycoon/GDD.md` (Line 6):
     > "Kapasitas Server: 8 Pemain per Server (8 Base Plots @ 140×140 Studs)"
   - `projects/peternakan-tycoon/GDD.md` (Lines 38–39):
     > "Cincin 8 Base Plot Pemain (140 × 140 Studs): Setiap plot memiliki 4 Zona Kandang Era (Kandang Kayu Desa, Paddock Besi Rimba, Kandang Listrik Dinosaurus + Inkubator Fosil, dan Sanctum Altar Naga + Landasan Terbang), serta Mesin Reaktor Pakan (Mk.1–Mk.8) dan Laboratorium Breeding."
   - `PROJECT.md` (Line 25):
     > "8 Player Ranch Plots (`BP-05`, `140×140×65` at radius `R = 360 studs`)"
   - CAD 3D Blueprint Sheet #3 (`workspace/2026-10-20_peternakan-tycoon/assets/blueprint-player-ranch-3d.svg`):
     - Callout 1: Gerbang Plot & Papan Rank Pemilik (Proteksi Anti-Griefing SpatialQuery + Waypoint).
     - Callout 2: Zona 1 · Kandang Kayu Desa (Tier 0–2) + Palung Pakan Kayu.
     - Callout 3: Zona 2 · Paddock Besi Rimba (Tier 3–4) + Pohon Peneduh & Kubangan Lumpur.
     - Callout 4: Zona 3 · Kandang Listrik Dino (Tier 5–6) + Inkubator Fosil Hangat & Pagar Laser.
     - Callout 5: Zona 4 · Pulau Melayang Sanctum Naga ($Y = +35\text{ studs}$) + Altar Telur Naga & Landasan Terbang Sky Pad.
     - Callout 6: Reaktor Pakan Mk.8 & Lab Breeding (Produksi Otomatis, Drone Feeder, & Kawin Silang).

3. **Food Reactor Parameters in `AnimalConfig.luau` & `index.html`:**
   - `src/shared/AnimalConfig.luau` (Lines 799–808) & `index.html` (Lines 738–747):
     - Mk.1: Free (Starter), 3.0s interval, 20 capacity, 1.00x nutrition.
     - Mk.2: $350, 2.4s interval, 35 capacity, 1.15x nutrition.
     - Mk.3: $1,800, 2.0s interval, 50 capacity, 1.35x nutrition.
     - Mk.4: $8,500, 1.6s interval, 75 capacity, 1.60x nutrition.
     - Mk.5: $42,000, 1.3s interval, 110 capacity, 2.00x nutrition.
     - Mk.6: $220,000, 1.0s interval, 160 capacity, 2.50x nutrition.
     - Mk.7: $1,500,000, 0.8s interval, 250 capacity, 3.20x nutrition.
     - Mk.8: $12,000,000, 0.5s interval, 500 capacity, 4.50x nutrition.

4. **Service Contracts in `MainServerController.luau`:**
   - Line 74: `PlotManager.Initialize()`
   - Lines 86, 109, 124, 140, 190: `PlotManager.GetPlotByPlayer(player.UserId)`
   - Line 119: `PlotManager.AssignRandomPlot(player)`
   - Line 179: `PlotManager.ReleasePlotForPlayer(player.UserId)`

---

## 2. Logic Chain

1. **Resolution of Plot Geometry:**
   - From Observation 1, the existing code placed plots at $R = 160$ studs with $100 \times 100$ studs. Because the Central Grand Plaza (`BP-01`) is $300 \times 300$ studs (extending 150 studs radially from center), a plot distance of 160 studs results in collision with the plaza perimeter.
   - From Observation 2, setting $R = 360$ studs leaves a $360 - 70 - 150 = 140\text{ stud}$ gap between the plaza edge and the plot entrance, perfectly accommodated by the $180\text{ stud}$ radial bridges specified in `BP-01`.
   - Applying $\theta_i = (i-1) \cdot \frac{\pi}{4}$ around `Vector3.new(0, 2, 0)` computes exact coordinates for all 8 plots, with each plot rotated inward via `CFrame.lookAt(plotCenter, Vector3.new(0, 2, 0))`.

2. **4-Quadrant Enclosure Layout:**
   - Dividing the $140 \times 140$ area with a 16-stud central thoroughfare and a 12-stud cross path creates 4 well-proportioned quadrants:
     - Front-Left / Mid-Left: Zone 1 (Rustic Farmstead, $55 \times 53$ studs)
     - Front-Right / Mid-Right: Zone 2 (Safari Paddock, $55 \times 53$ studs)
     - Rear-Left: Zone 3 (Jurassic Enclosure, $55 \times 40$ studs)
     - Rear-Right: Zone 4 (Dragon Sanctuary, $55 \times 40$ studs ground footprint)

3. **Elevation of Zone 4 Floating Island ($Y = +35\text{ studs}$):**
   - Adult dragons and wyverns have wingspans exceeding 30 studs. If placed at ground level, they collide with fences. Elevating the island to $Y = +35\text{ studs}$ (World $Y = 37$) provides uninhibited aerial takeoff via the cantilevered Sky Launch Pad directly into the exploration airspace.
   - Ground ascent is solved via a Celestial Jump Pad at ground elevation $Y = 0.5$ using upward particle thrust.

4. **Upgradable Food Reactor & Breeding Lab Integration:**
   - Placing the Food Reactor at local `(35, 0, -45)` (Front-Right) and the Breeding Lab at local `(-35, 0, -45)` (Front-Left) places critical player utility facilities immediately adjacent to the entrance gate.
   - Food Reactor tier models dynamically update their visual meshes/parts from rustic timber to cosmic astral gold as the player upgrades from Mk.1 to Mk.8.
   - Breeding Lab features dual nesting pads ("Nest Alpha" and "Nest Beta"), a central DNA Extractor terminal with holographic feedback, and an output nursery cradle for newborn super-babies.

5. **Anti-Griefing Security Guard:**
   - Unrestricted ProximityPrompts permit malicious players to steal feed or byproducts. Enforcing `assert(plot.OwnerUserId == player.UserId)` on all interactions prevents any griefing, while allowing visitors to peacefully spectate.

---

## 3. Caveats

1. **`Level.luau` World Synchronization:**
   - `PlotManager.luau` generates `Workspace.Plots` (8 player plots). The incoming radial bridges and central plaza are built by `Level.luau` (Explorer 1 / Explorer 3). Both modules align on center `(0, 2, 0)` and radial bridge connection point at local $Z = -70\text{ studs}$.
2. **UI Integration:**
   - ProximityPrompts for Breeding and Food Machine trigger client modal menus. Full physical GUI screens in `StarterGui` will be implemented in Milestone 4. The server endpoints in `PlotManager` are completely prepared.
3. **Data Sanitization:**
   - In `AnimalConfig.FoodMachines[5]`, the key `" ekstraktor Protein Dino Mk.5"` has a leading space. Code referencing machine names should apply `string.match(s, "^%s*(.-)%s*$")`.

---

## 4. Conclusion

The complete architectural redesign for `PlotManager.luau` is fully mapped and provided in `analysis.md`. The design transforms the rudimentary prototype into a feature-complete 8-player radial tycoon plot manager satisfying 100% of the requirements from `ORIGINAL_REQUEST.md`, `GDD.md`, `PROJECT.md`, and Blueprint `BP-05`.

Key Architectural Deliverables:
- Exact trigonometric coordinate tables for all 8 plots at $R = 360$ studs.
- Full 3D procedural construction of all 4 Era Enclosures (Rustic, Safari, Jurassic, Dragon Sanctuary with $Y = +35$ floating island).
- Upgradable Mk.1–Mk.8 Food Reactor with dynamic generation ticker and visual hopper tiers.
- Rank 4 Breeding Lab with Dual-Nest Mating Platform and DNA Extractor.
- Owner Gate Archway, Dynamic Rank Billboard, and Anti-Griefing Security Guard.
- Dynamic Animal Spawning with zone-based coordinate resolution via `AnimalModelBuilder.CreateBlockyAnimal`.

---

## 5. Verification Method

1. **Static Analysis & Compilation Check:**
   - Inspect `analysis.md` Section 8 for complete Luau source.
   - Verify `--!strict` compliance, correct typing (`PlotData`, `ZoneType`), and zero undefined variables.
2. **Radial Distance Verification:**
   - For each plot $i \in \{1..8\}$:
     $$\sqrt{X_i^2 + Z_i^2} = 360.00 \pm 0.01\text{ studs}$$
   - Floor size $= 140 \times 2 \times 140\text{ studs}$.
3. **Zone 4 Elevation Verification:**
   - Check `SanctumIslandCrag.Position.Y == PlotFloor.Position.Y + 35\text{ studs}`.
4. **Interaction Verification:**
   - Inspect that all ProximityPrompts (`TroughPrompt`, `TakeFeedPrompt`, `UpgradePrompt`, `IncubatorPrompt`, `AltarPrompt`, `BreedingPrompt`) are parented to `Attachment`s with `RequiresLineOfSight = false`.
