# Visual Asset & SVG Architecture Survey: Apex Drift GP

**Project Title:** Apex Drift GP: Open-Top Rush  
**Author:** Visual Asset & SVG Architecture Explorer  
**Target Generator Tool:** `projects/apex-drift-gp/tools/render-racing-assets.mjs`  
**Target Canonical Data:** `projects/apex-drift-gp/data/car-parts.json`  
**Target Output Directory:** `workspace/2026-10-24_apex-drift-gp/assets/`  
**Timestamp:** 2026-10-24T13:05:00Z  

---

## 1. Executive Summary & Asset Inventory

This document defines the mathematical, architectural, and data specifications for deterministically rendering all **18 production-grade SVG visual assets** required by the GDD for **"Apex Drift GP: Open-Top Rush"**. 

All 18 assets are generated using pure Node.js (`node:fs`, `node:path`, `node:url`) with zero external binary or npm dependencies (such as Puppeteer, Cairo, Sharp, or Canvas). Every asset is guaranteed to exceed the `> 3 KB` size threshold (averaging **15 KB to 75 KB** per file) through dense vector path definitions, gradients, drop shadows, dimension calipers, and technical annotations.

### Table 1.1: Complete 18 SVG Asset Inventory

| # | Asset Filename | ViewBox / Size | Category | Estimated Size | Core Visual Content |
|---|---|---|---|---|---|
| 01 | `assets/car-01-solaris.svg` | `1080 × 520` | Model Sheet | ~24 KB | Front, Side & 3D Isometric View: Solaris Roadster MK-I, Amber Gold body, open cockpit tub, cyan thrusters |
| 02 | `assets/car-02-buggy.svg` | `1080 × 520` | Model Sheet | ~26 KB | Front, Side & 3D Isometric View: Baja Dune Buggy X, Desert Orange, tubular roll-cage, spare tire, knobby wheels |
| 03 | `assets/car-03-kyoto.svg` | `1080 × 520` | Model Sheet | ~25 KB | Front, Side & 3D Isometric View: Kyoto Touge S2000, Pearl White/Crimson, low aeroscreen, ducktail spoiler |
| 04 | `assets/car-04-valkyrie.svg` | `1080 × 520` | Model Sheet | ~27 KB | Front, Side & 3D Isometric View: Valkyrie Classic '67, Deep Cherry, exposed chrome supercharger scoop, dual roll hoops |
| 05 | `assets/car-05-glacier.svg` | `1080 × 520` | Model Sheet | ~26 KB | Front, Side & 3D Isometric View: Glacier Spike Barchetta, Frost Cyan, aerodynamic twin buttresses, ice rims |
| 06 | `assets/car-06-vulcan.svg` | `1080 × 520` | Model Sheet | ~25 KB | Front, Side & 3D Isometric View: Vulcan Forge Track-Day, Magma Red, exposed space-frame chassis, bare bucket seat |
| 07 | `assets/car-07-cyber.svg` | `1080 × 520` | Model Sheet | ~28 KB | Front, Side & 3D Isometric View: Cyberpunk Neon Spider, Midnight Indigo/Violet, synthwave magenta glow, angular aero |
| 08 | `assets/car-08-jungle.svg` | `1080 × 520` | Model Sheet | ~27 KB | Front, Side & 3D Isometric View: Jungle Viper Rally-Raid, Olive Drab, bull-bar, snorkel intake, high ground clearance |
| 09 | `assets/car-09-formula.svg` | `1080 × 520` | Model Sheet | ~29 KB | Front, Side & 3D Isometric View: Aero Formula Zero, Emerald Green/Gold, open-wheel slick tires, Titanium Halo, DRS wing |
| 10 | `assets/car-10-hyperion.svg` | `1080 × 520` | Model Sheet | ~32 KB | Front, Side & 3D Isometric View: Hyperion Astral Speedster, Obsidian/Platinum, dual plasma turbines, ionized glow |
| 11 | `assets/lineup-cars-1-5.svg` | `1240 × 520` | Scale Lineup | ~62 KB | Side-by-side scale comparison of Cars 01–05, ground shadows, height calipers, stud measurements, Tier 1–5 badges |
| 12 | `assets/lineup-cars-6-10.svg` | `1240 × 520` | Scale Lineup | ~68 KB | Side-by-side scale comparison of Cars 06–10, ground shadows, height calipers, stud measurements, Tier 6–10 badges |
| 13 | `assets/map-00-lobby.svg` | `1200 × 800` | Architectural Blueprint | ~22 KB | Grand Horizon Festival Paddock (600×600 studs): Spawn Plaza, 10 Turntables, Garage, Skidpad, 4 Gates, Hall of Champions |
| 14 | `assets/map-01-mountain.svg` | `1200 × 800` | Track Blueprint | ~24 KB | Puncak Awan & Jurang Pinus: Touge hairpins, wooden bridge, falling boulders, Shortcuts A (Gorge Leap) & B (Waterfall) |
| 15 | `assets/map-02-lava.svg` | `1200 × 800` | Track Blueprint | ~26 KB | Kaldera Magma & Pabrik Geothermal: Basalt highway, geysers, sinking slabs, Shortcuts A (Updraft Ramp) & B (Slag Pipe) |
| 16 | `assets/map-03-ice.svg` | `1200 × 800` | Track Blueprint | ~25 KB | Gletser Aurora & Danau Beku: Mirror-ice lake, icicles, snowdrifts, Shortcuts A (Iceberg Hopping) & B (Crystal Wall-Ride) |
| 17 | `assets/map-04-cybercity.svg` | `1200 × 800` | Track Blueprint | ~27 KB | Neon Cyber-Tollway & Pelabuhan: Multi-deck highway, port cranes, Shortcuts A (Holo-Billboard Jump) & B (Subway Tunnel) |
| 18 | `assets/map-05-jungle.svg` | `1200 × 800` | Track Blueprint | ~26 KB | Reruntuhan Kuil Zamrud: Stepped pyramids, stone pendulums, mud swamp, Shortcuts A (Vine-Ramp) & B (Serpent Gate) |

---

## 2. Deterministic 3D SVG Rendering Engine Architecture

Following the proven architecture in `projects/peternakan-tycoon/tools/render-ranch-assets.mjs`, the renderer executes an oblique cabinet 3D projection model to transform 3D box parts into SVG polygon primitives without external 3D engines.

### 2.1 Coordinate Space & Projection Mathematics

- **Model Space:**
  - Origin `(0, 0, 0)` is positioned at ground level directly centered between front and rear axles.
  - Forward orientation: `-Z` (matching Roblox's standard `LookVector`).
  - Vertical orientation: `+Y` (upwards).
  - Lateral orientation: `+X` (car's right side) and `-X` (car's left side).
- **Cabinet Oblique Projection:**
  - Depth foreshortening factor: $D = 0.52$
  - Projection angle: $\theta = 30^\circ = \pi / 6$
  - Offset multipliers:
    $$O_X = D \cdot \cos(\pi / 6) \approx 0.45033$$
    $$O_Y = D \cdot \sin(\pi / 6) = 0.26000$$
  - Projection Vector: $P = [-O_X, -O_Y, 1]$
  - 2D Screen Projection Formula:
    $$X_{proj} = X + Z \cdot O_X$$
    $$Y_{proj} = Y + Z \cdot O_Y$$
- **View Transforms:**
  - **Front View (`front`):** Rotates the car to view down the `-Z` axis facing front bumper: `[-x, y, z]`
  - **Side Profile (`side`):** Rotates the car to view the left profile side: `[-z, y, -x]`
  - **3D Isometric (`iso`):** Applies yaw rotation by $\phi = -36^\circ$ ($-\pi / 5$) prior to oblique projection:
    $$X_{iso} = X \cdot \cos(\phi) - Z \cdot \sin(\phi)$$
    $$Z_{iso} = X \cdot \sin(\phi) + Z \cdot \cos(\phi)$$
    $$Y_{iso} = Y$$

### 2.2 Face Culling, Lighting & Shading Formula

Each 3D cuboid part consists of 6 quadrilateral faces. Backface culling and directional shading are computed deterministically:
- Face normal $N_{world} = \text{rotate}(N_{local}, R_{part})$.
- Backface test:
  $$\text{Visible if } N_{world} \cdot P < -10^{-6}$$
- Directional Shading Multiplier:
  $$S = 1.0 + 0.16 \cdot N_{world}[1] - 0.24 \cdot N_{world}[0]$$
- Color Shading Application:
  $$\text{RGB}_{face} = \text{clamp}\Big(\text{round}\big(\text{RGB}_{base} \times (neon ? 1.06 : S)\big), 0, 255\Big)$$

### 2.3 Painter's Algorithm & Topological Depth Sorting

To prevent visual sorting artifacts (where background parts render on top of foreground parts), the engine implements a topological sort DAG (Directed Acyclic Graph):
1. **Screen Bounding Overlap Test:** Two parts $A$ and $B$ only require ordering if their projected 2D screen bounding boxes overlap.
2. **Depth Dominance Test (`paintsBefore(A, B)`):** Part $A$ must be painted before Part $B$ if:
   - $A_{max}[2] \le B_{min}[2] + \epsilon$ (strictly behind in camera Z), OR
   - $B$ projects in front along the view ray.
3. **Kahn's Topological DAG Sort:** Iteratively extracts non-blocked parts, falling back to camera center Z distance to break cyclic dependencies.

---

## 3. Canonical Data Structure: `projects/apex-drift-gp/data/car-parts.json`

The canonical data file `projects/apex-drift-gp/data/car-parts.json` serves as the single source of truth for both:
1. The deterministic SVG generator `render-racing-assets.mjs`
2. The runtime procedural Roblox car builder `projects/apex-drift-gp/src/shared/CarModelBuilder.luau`

### 3.1 JSON Top-Level Schema

```json
{
  "units": "studs",
  "convention": "Origin at ground (Y = 0) between front and rear axles. Car faces -Z (Roblox LookVector). size = [width, height, length], pos = [x, y, z] in model space, rot = [rx, ry, rz] in degrees, color = [r, g, b] 0-255. All open-top vehicles feature open cockpits, visible seats, steering wheels, roll-bars/visors, and rear thrusters.",
  "cars": [ ... 10 cars ... ]
}
```

### 3.2 Standard 15–22 Separated 3D Part Groups per Car

Every car in the catalog incorporates these structured component groups:
1. `chassis`: `ChassisBase` (low floor plate), `FrontBumper` / `Splitter`, `SidePodL`, `SidePodR`, `RearDeck` / `Diffuser`
2. `hood`: `HoodSlope` (aerodynamic engine bonnet or wedge)
3. `cockpit`: `CockpitTub` (recessed open tub), `DriverSeat` (bucket seat with headrest), `SteeringWheel` (racing wheel tilted at -25°), `RollHoop` / `RollCage` or `WindshieldVisor` (open-air protection)
4. `wheels`: `WheelFL`, `WheelFR`, `WheelRL`, `WheelRR` (black rubber tires with color-accented rims)
5. `propulsion`: `NitroThrusterL`, `NitroThrusterR` (exhaust nozzles with Neon plasma glow)
6. `aero`: `SpoilerWing` / `Ducktail` / `TwinFins` (rear aerodynamic downforce element)
7. `lighting`: `HeadlightL`, `HeadlightR` (aggressive angled front LEDs, Neon), `TaillightBar` (full-width rear LED strip, Neon), `UnderglowNeon` (ground neon tube)
8. `special`: Unique archetype-specific parts (e.g. Buggy Tubular Cage & Spare Tire, Exocet Space Frame, F1 Titanium Halo & Front Winglets, Hyperion Plasma Turbines).

---

## 4. Comprehensive 10 Open-Top Car Catalog & Model Sheet Specifications

Below are the complete mathematical, color, and dimensional specifications for all 10 open-top racing cars.

```
========================================================================================
CAR 01: SOLARIS ROADSTER MK-I (Starter Balanced Convertible)
========================================================================================
Tier: 1 | Rank Req: 1 | Price: Free (0 Coins) | Archetype: Modern Sport Convertible
Stats:
  - Top Speed: 165 studs/s (198 km/h)   [Bar: 55%]
  - Acceleration: 0-100 km/h in 3.4s     [Bar: 60%]
  - Handling / Turn Rate: 68 deg/s      [Bar: 65%]
  - Drift Charge Multiplier: 1.00x       [Bar: 50%]
  - Nitro Capacity: 300 units (6.0s)    [Bar: 50%]
  - Weight / Mass: 1,850 kg              [Bar: 55%]
  - Passive Trait: "Steady Balance" (+10% wall-bounce collision recovery)
Dimensions: Length: 13.0 | Width: 6.4 | Height: 3.6 | Wheelbase: 8.2 | Track: 5.6 studs
Color Palette:
  - Primary Body: Sunset Amber Gold [245, 158, 11] (#f59e0b)
  - Secondary Trim: Charcoal Slate [30, 41, 59] (#1e293b)
  - Neon Accents: High-Voltage Cyan [6, 182, 212] (#06b6d4)
  - Interior / Seat: Obsidian Fabric [15, 23, 42] (#0f172a)
  - Wheels / Rubber: Deep Tread Black [15, 15, 18] (#0f0f12) / Rims [203, 213, 225]
3D Parts (18 total):
  1. ChassisBase: size [5.4, 0.6, 12.0], pos [0, 0.7, 0], color [30, 41, 59]
  2. FrontBumper: size [5.8, 0.7, 1.6], pos [0, 0.75, -5.8], color [245, 158, 11]
  3. HoodSlope: size [5.2, 0.7, 4.0], pos [0, 1.3, -3.2], rot: [8, 0, 0], color [245, 158, 11]
  4. SidePodL: size [0.6, 1.1, 6.2], pos [-2.7, 1.25, 0], color [245, 158, 11]
  5. SidePodR: size [0.6, 1.1, 6.2], pos [2.7, 1.25, 0], color [245, 158, 11]
  6. RearDeck: size [5.4, 1.2, 3.4], pos [0, 1.4, 3.8], color [245, 158, 11]
  7. CockpitTub: size [4.0, 0.8, 4.4], pos [0, 0.8, 0.1], color [15, 23, 42]
  8. DriverSeat: size [2.0, 1.6, 1.8], pos [0, 1.5, 0.6], color [30, 41, 59]
  9. SteeringWheel: size [1.1, 1.1, 0.25], pos [0, 1.9, -0.6], rot: [-25, 0, 0], color [203, 213, 225]
  10. RollHoop: size [3.6, 1.2, 0.4], pos [0, 2.5, 1.8], color [203, 213, 225], material: "Metal"
  11. WindshieldVisor: size [4.6, 0.9, 0.2], pos [0, 2.05, -1.4], rot: [30, 0, 0], color [186, 230, 253], material: "Glass"
  12. SpoilerWing: size [5.6, 0.3, 1.4], pos [0, 2.4, 5.0], color [30, 41, 59]
  13. NitroThrusterL: size [0.7, 0.7, 1.2], pos [-1.5, 1.0, 5.4], color [6, 182, 212], material: "Neon"
  14. NitroThrusterR: size [0.7, 0.7, 1.2], pos [1.5, 1.0, 5.4], color [6, 182, 212], material: "Neon"
  15. WheelFL: size [1.0, 1.8, 1.8], pos [-2.8, 0.9, -4.1], color [15, 15, 18]
  16. WheelFR: size [1.0, 1.8, 1.8], pos [2.8, 0.9, -4.1], color [15, 15, 18]
  17. WheelRL: size [1.1, 1.9, 1.9], pos [-2.85, 0.95, 4.1], color [15, 15, 18]
  18. WheelRR: size [1.1, 1.9, 1.9], pos [2.85, 0.95, 4.1], color [15, 15, 18]
```

```
========================================================================================
CAR 02: BAJA DUNE BUGGY X (Off-Road Roll-Cage Buggy)
========================================================================================
Tier: 2 | Rank Req: 2 | Price: 12,500 Coins | Archetype: Off-Road Sand & Mud Buggy
Stats:
  - Top Speed: 158 studs/s (189 km/h)   [Bar: 50%]
  - Acceleration: 0-100 km/h in 3.1s     [Bar: 68%]
  - Handling / Turn Rate: 64 deg/s      [Bar: 60%]
  - Drift Charge Multiplier: 1.10x       [Bar: 55%]
  - Nitro Capacity: 300 units (6.0s)    [Bar: 50%]
  - Weight / Mass: 1,600 kg              [Bar: 45%]
  - Passive Trait: "Rough Terrain Mastery" (Immune to off-road sand/dirt slowdown)
Dimensions: Length: 12.8 | Width: 7.0 | Height: 4.6 | Wheelbase: 8.0 | Track: 6.2 studs
Color Palette:
  - Primary Body: Hazard Desert Orange [234, 88, 12] (#ea580c)
  - Tubular Cage: Steel Pipe Gray [71, 85, 105] (#475569)
  - Neon Accents: Amber Fire [245, 158, 11] (#f59e0b)
  - Tires: Giant Knobby Mud Tires [24, 24, 27] (#18181b)
3D Parts (20 total):
  1. ChassisBase: size [5.0, 0.7, 11.4], pos [0, 0.9, 0], color [71, 85, 105]
  2. FrontBullBar: size [5.4, 1.4, 1.2], pos [0, 1.3, -5.6], color [71, 85, 105]
  3. SkidPlate: size [3.6, 0.4, 3.2], pos [0, 0.6, -4.2], rot: [18, 0, 0], color [148, 163, 184]
  4. HoodSlope: size [4.2, 0.8, 3.4], pos [0, 1.6, -2.8], rot: [12, 0, 0], color [234, 88, 12]
  5. CockpitTub: size [4.2, 0.7, 4.4], pos [0, 1.0, 0.4], color [30, 41, 59]
  6. DriverSeat: size [2.0, 1.7, 1.8], pos [0, 1.8, 0.7], color [234, 88, 12]
  7. SteeringWheel: size [1.1, 1.1, 0.25], pos [0, 2.1, -0.4], rot: [-22, 0, 0], color [203, 213, 225]
  8. RollCageTop: size [4.2, 0.4, 4.2], pos [0, 3.8, 0.6], color [71, 85, 105]
  9. RollCagePillarFL: size [0.35, 2.2, 0.35], pos [-1.9, 2.7, -1.2], rot: [22, 0, -10], color [71, 85, 105]
  10. RollCagePillarFR: size [0.35, 2.2, 0.35], pos [1.9, 2.7, -1.2], rot: [22, 0, 10], color [71, 85, 105]
  11. RollCagePillarRL: size [0.35, 2.2, 0.35], pos [-1.9, 2.7, 2.4], rot: [-18, 0, -8], color [71, 85, 105]
  12. RollCagePillarRR: size [0.35, 2.2, 0.35], pos [1.9, 2.7, 2.4], rot: [-18, 0, 8], color [71, 85, 105]
  13. RoofLightBar: size [3.8, 0.5, 0.5], pos [0, 4.1, -1.0], color [254, 240, 138], material: "Neon"
  14. RearEngineBlock: size [3.8, 1.6, 2.6], pos [0, 1.7, 3.8], color [51, 65, 85]
  15. SpareTireRear: size [1.2, 2.2, 2.2], pos [0, 2.6, 5.0], rot: [45, 0, 0], color [24, 24, 27]
  16. NitroThrusterL: size [0.65, 0.65, 1.4], pos [-1.4, 1.3, 5.2], color [245, 158, 11], material: "Neon"
  17. NitroThrusterR: size [0.65, 0.65, 1.4], pos [1.4, 1.3, 5.2], color [245, 158, 11], material: "Neon"
  18. WheelFL: size [1.3, 2.2, 2.2], pos [-3.1, 1.1, -4.0], color [24, 24, 27]
  19. WheelFR: size [1.3, 2.2, 2.2], pos [3.1, 1.1, -4.0], color [24, 24, 27]
  20. WheelRL: size [1.4, 2.4, 2.4], pos [-3.15, 1.2, 4.0], color [24, 24, 27]
  21. WheelRR: size [1.4, 2.4, 2.4], pos [3.15, 1.2, 4.0], color [24, 24, 27]
```

```
========================================================================================
CAR 03: KYOTO TOUGE S2000 (JDM Drift Roadster)
========================================================================================
Tier: 3 | Rank Req: 3 | Price: 35,000 Coins | Archetype: Precision Drift Roadster
Stats:
  - Top Speed: 172 studs/s (206 km/h)   [Bar: 62%]
  - Acceleration: 0-100 km/h in 3.0s     [Bar: 70%]
  - Handling / Turn Rate: 76 deg/s      [Bar: 80%]
  - Drift Charge Multiplier: 1.35x       [Bar: 85%]
  - Nitro Capacity: 300 units (6.0s)    [Bar: 50%]
  - Weight / Mass: 1,650 kg              [Bar: 48%]
  - Passive Trait: "Apex Slipstream" (Charges Mini-Turbo in 0.8s instead of 1.0s)
Dimensions: Length: 13.2 | Width: 6.2 | Height: 3.4 | Wheelbase: 8.0 | Track: 5.4 studs
Color Palette:
  - Primary Body: Championship Pearl White [241, 245, 249] (#f1f5f9)
  - Racing Accent: Crimson Red [225, 29, 72] (#e11d48)
  - Underglow / Neon: Sakura Pink [244, 63, 94] (#f43f5e)
  - Rims: Bronze Lightweight Alloy [180, 110, 40]
3D Parts (19 total):
  1. ChassisBase: size [5.2, 0.55, 12.2], pos [0, 0.65, 0], color [30, 41, 59]
  2. FrontSplitter: size [5.6, 0.35, 1.8], pos [0, 0.55, -5.8], color [15, 23, 42]
  3. HoodSlope: size [4.8, 0.65, 4.2], pos [0, 1.2, -3.2], rot: [6, 0, 0], color [241, 245, 249]
  4. HoodCarbonVent: size [2.2, 0.15, 1.8], pos [0, 1.45, -3.0], color [15, 23, 42]
  5. SidePodL: size [0.55, 0.95, 6.4], pos [-2.6, 1.1, 0], color [241, 245, 249]
  6. SidePodR: size [0.55, 0.95, 6.4], pos [2.6, 1.1, 0], color [241, 245, 249]
  7. RearDeck: size [5.0, 1.0, 3.4], pos [0, 1.3, 3.8], color [241, 245, 249]
  8. DucktailSpoiler: size [5.2, 0.5, 0.8], pos [0, 2.0, 5.1], rot: [18, 0, 0], color [225, 29, 72]
  9. CockpitTub: size [3.8, 0.75, 4.2], pos [0, 0.75, 0.2], color [15, 23, 42]
  10. DriverSeat: size [1.9, 1.55, 1.7], pos [0, 1.45, 0.6], color [225, 29, 72]
  11. SteeringWheel: size [1.0, 1.0, 0.25], pos [0, 1.85, -0.6], rot: [-26, 0, 0], color [241, 245, 249]
  12. LowAeroVisor: size [4.4, 0.65, 0.2], pos [0, 1.8, -1.3], rot: [40, 0, 0], color [244, 63, 94], material: "Glass"
  13. DualRollHoops: size [3.2, 0.9, 0.35], pos [0, 2.3, 1.7], color [180, 110, 40], material: "Metal"
  14. NitroThrusterL: size [0.65, 0.65, 1.2], pos [-1.6, 0.95, 5.5], color [244, 63, 94], material: "Neon"
  15. NitroThrusterR: size [0.65, 0.65, 1.2], pos [1.6, 0.95, 5.5], color [244, 63, 94], material: "Neon"
  16. WheelFL: size [0.95, 1.75, 1.75], pos [-2.7, 0.85, -4.0], color [15, 15, 18]
  17. WheelFR: size [0.95, 1.75, 1.75], pos [2.7, 0.85, -4.0], color [15, 15, 18]
  18. WheelRL: size [1.05, 1.85, 1.85], pos [-2.75, 0.9, 4.0], color [15, 15, 18]
  19. WheelRR: size [1.05, 1.85, 1.85], pos [2.75, 0.9, 4.0], color [15, 15, 18]
```

```
========================================================================================
CAR 04: VALKYRIE CLASSIC '67 (Retro Muscle Convertible)
========================================================================================
Tier: 4 | Rank Req: 4 | Price: 75,000 Coins | Archetype: High-Torque Muscle Speedster
Stats:
  - Top Speed: 182 studs/s (218 km/h)   [Bar: 72%]
  - Acceleration: 0-100 km/h in 2.8s     [Bar: 75%]
  - Handling / Turn Rate: 60 deg/s      [Bar: 55%]
  - Drift Charge Multiplier: 1.15x       [Bar: 62%]
  - Nitro Capacity: 320 units (6.4s)    [Bar: 60%]
  - Weight / Mass: 2,250 kg              [Bar: 80%]
  - Passive Trait: "Heavy Torque Thrust" (+30% collision ramming defense, +15% boost length)
Dimensions: Length: 14.6 | Width: 6.8 | Height: 3.8 | Wheelbase: 9.0 | Track: 5.8 studs
Color Palette:
  - Primary Body: Deep Cherry Metallic [159, 18, 57] (#9f1239)
  - Racing Stripes: Polished Chrome Steel [203, 213, 225] (#cbd5e1)
  - Supercharger / Scoop: Mirror Chrome [241, 245, 249]
  - Neon / Flames: Molten Flame Orange [249, 115, 22] (#f97316)
3D Parts (20 total):
  1. ChassisBase: size [5.6, 0.7, 13.6], pos [0, 0.75, 0], color [30, 41, 59]
  2. HeavyFrontBumper: size [6.2, 0.9, 1.4], pos [0, 0.8, -6.6], color [203, 213, 225], material: "Metal"
  3. LongHood: size [5.6, 0.8, 5.2], pos [0, 1.4, -3.6], color [159, 18, 57]
  4. SuperchargerScoop: size [2.0, 1.1, 2.4], pos [0, 2.0, -3.2], color [241, 245, 249], material: "Metal"
  5. SidePipesL: size [0.5, 0.5, 7.0], pos [-2.9, 0.7, 0.2], color [203, 213, 225], material: "Metal"
  6. SidePipesR: size [0.5, 0.5, 7.0], pos [2.9, 0.7, 0.2], color [203, 213, 225], material: "Metal"
  7. RearTrunkDeck: size [5.6, 1.1, 4.0], pos [0, 1.5, 4.4], color [159, 18, 57]
  8. RearChromeBumper: size [6.0, 0.8, 1.2], pos [0, 0.9, 6.6], color [203, 213, 225], material: "Metal"
  9. CockpitTub: size [4.4, 0.8, 4.2], pos [0, 0.9, 0.4], color [15, 23, 42]
  10. DriverSeat: size [2.2, 1.7, 1.9], pos [0, 1.6, 0.8], color [136, 19, 55]
  11. ClassicWheel: size [1.2, 1.2, 0.3], pos [0, 2.0, -0.6], rot: [-22, 0, 0], color [203, 213, 225]
  12. ChromeRollBar: size [4.2, 1.3, 0.5], pos [0, 2.7, 2.2], color [241, 245, 249], material: "Metal"
  13. SplitWindshield: size [5.0, 0.85, 0.25], pos [0, 2.05, -1.3], rot: [28, 0, 0], color [186, 230, 253], material: "Glass"
  14. NitroThrusterL: size [0.8, 0.8, 1.4], pos [-1.8, 1.1, 6.7], color [249, 115, 22], material: "Neon"
  15. NitroThrusterR: size [0.8, 0.8, 1.4], pos [1.8, 1.1, 6.7], color [249, 115, 22], material: "Neon"
  16. WheelFL: size [1.1, 2.0, 2.0], pos [-2.9, 1.0, -4.6], color [15, 15, 18]
  17. WheelFR: size [1.1, 2.0, 2.0], pos [2.9, 1.0, -4.6], color [15, 15, 18]
  18. WheelRL: size [1.3, 2.2, 2.2], pos [-3.0, 1.1, 4.4], color [15, 15, 18]
  19. WheelRR: size [1.3, 2.2, 2.2], pos [3.0, 1.1, 4.4], color [15, 15, 18]
  20. HeadlightDual: size [5.2, 0.4, 0.2], pos [0, 1.3, -6.6], color [254, 240, 138], material: "Neon"
```

```
========================================================================================
CAR 05: GLACIER SPIKE BARCHETTA (Twin-Fin Ice Speedster)
========================================================================================
Tier: 5 | Rank Req: 5 | Price: 140,000 Coins | Archetype: Aerodynamic Ice Barchetta
Stats:
  - Top Speed: 188 studs/s (225 km/h)   [Bar: 78%]
  - Acceleration: 0-100 km/h in 2.6s     [Bar: 80%]
  - Handling / Turn Rate: 72 deg/s      [Bar: 74%]
  - Drift Charge Multiplier: 1.25x       [Bar: 75%]
  - Nitro Capacity: 300 units (6.0s)    [Bar: 50%]
  - Weight / Mass: 1,720 kg              [Bar: 50%]
  - Passive Trait: "Cryo Grip" (100% immune to ice slick sliding; +15% drift grip on ice)
Dimensions: Length: 13.8 | Width: 6.6 | Height: 3.2 | Wheelbase: 8.4 | Track: 5.6 studs
Color Palette:
  - Primary Body: Frost Crystal Cyan [14, 165, 233] (#0ea5e9)
  - Secondary Aero: Glacial White [240, 249, 255] (#f0f9ff)
  - Neon Accents: Aurora Borealis Teal [56, 189, 248] (#38bdf8)
  - Rims: Ice Spiked Diamond Alloy [186, 230, 253]
3D Parts (19 total):
  1. ChassisBase: size [5.4, 0.5, 12.8], pos [0, 0.6, 0], color [15, 23, 42]
  2. IceSplitterNose: size [5.8, 0.4, 2.0], pos [0, 0.5, -6.0], color [240, 249, 255]
  3. SlopedNose: size [5.0, 0.7, 4.4], pos [0, 1.1, -3.4], rot: [8, 0, 0], color [14, 165, 233]
  4. SidePodL: size [0.6, 0.9, 6.8], pos [-2.8, 1.0, 0], color [14, 165, 233]
  5. SidePodR: size [0.6, 0.9, 6.8], pos [2.8, 1.0, 0], color [14, 165, 233]
  6. TwinButtressL: size [0.5, 1.3, 3.8], pos [-1.6, 1.8, 2.8], rot: [-10, 0, 0], color [240, 249, 255]
  7. TwinButtressR: size [0.5, 1.3, 3.8], pos [1.6, 1.8, 2.8], rot: [-10, 0, 0], color [240, 249, 255]
  8. RearDeckIce: size [4.8, 0.9, 3.4], pos [0, 1.25, 4.2], color [14, 165, 233]
  9. CockpitTub: size [3.8, 0.7, 4.2], pos [0, 0.75, 0.1], color [15, 23, 42]
  10. DriverSeat: size [1.9, 1.5, 1.7], pos [0, 1.4, 0.5], color [2, 132, 199]
  11. YokeSteering: size [1.0, 0.8, 0.25], pos [0, 1.8, -0.6], rot: [-25, 0, 0], color [240, 249, 255]
  12. LowFrostedVisor: size [4.6, 0.6, 0.2], pos [0, 1.75, -1.3], rot: [42, 0, 0], color [186, 230, 253], material: "Glass"
  13. DualSpikeFinL: size [0.2, 1.1, 1.8], pos [-2.4, 2.0, 4.8], rot: [15, 0, -8], color [56, 189, 248], material: "Neon"
  14. DualSpikeFinR: size [0.2, 1.1, 1.8], pos [2.4, 2.0, 4.8], rot: [15, 0, 8], color [56, 189, 248], material: "Neon"
  15. NitroThrusterL: size [0.7, 0.7, 1.4], pos [-1.5, 0.9, 5.8], color [56, 189, 248], material: "Neon"
  16. NitroThrusterR: size [0.7, 0.7, 1.4], pos [1.5, 0.9, 5.8], color [56, 189, 248], material: "Neon"
  17. WheelFL: size [1.0, 1.8, 1.8], pos [-2.8, 0.9, -4.2], color [15, 15, 18]
  18. WheelFR: size [1.0, 1.8, 1.8], pos [2.8, 0.9, -4.2], color [15, 15, 18]
  19. WheelRL: size [1.1, 1.9, 1.9], pos [-2.85, 0.95, 4.2], color [15, 15, 18]
  20. WheelRR: size [1.1, 1.9, 1.9], pos [2.85, 0.95, 4.2], color [15, 15, 18]
```

```
========================================================================================
CAR 06: VULCAN FORGE TRACK-DAY (Lightweight Exposed-Chassis Exocet)
========================================================================================
Tier: 6 | Rank Req: 6 | Price: 240,000 Coins | Archetype: Ultra-Lightweight Spaceframe
Stats:
  - Top Speed: 194 studs/s (233 km/h)   [Bar: 82%]
  - Acceleration: 0-100 km/h in 2.3s     [Bar: 90%]
  - Handling / Turn Rate: 84 deg/s      [Bar: 92%]
  - Drift Charge Multiplier: 1.20x       [Bar: 70%]
  - Nitro Capacity: 280 units (5.6s)    [Bar: 45%]
  - Weight / Mass: 1,350 kg              [Bar: 30%]
  - Passive Trait: "Featherweight Reflex" (Instant directional flip; +20% acceleration from 0)
Dimensions: Length: 12.2 | Width: 6.2 | Height: 3.2 | Wheelbase: 7.6 | Track: 5.4 studs
Color Palette:
  - Spaceframe Chassis: Magma Red [220, 38, 38] (#dc2626)
  - Carbon Panels: Dark Carbon Fiber [15, 23, 42] (#0f172a)
  - Neon Accents: Molten Lava Orange [251, 146, 60] (#fb923c)
  - Wheels: Titanium Forged [100, 116, 139]
3D Parts (19 total):
  1. TubularFrameBase: size [4.8, 0.5, 11.2], pos [0, 0.6, 0], color [220, 38, 38]
  2. ExposedExoTubeL: size [0.35, 0.8, 6.4], pos [-2.5, 1.2, 0.2], color [220, 38, 38]
  3. ExposedExoTubeR: size [0.35, 0.8, 6.4], pos [2.5, 1.2, 0.2], color [220, 38, 38]
  4. MinimalNoseCone: size [3.6, 0.7, 2.6], pos [0, 1.0, -4.5], rot: [10, 0, 0], color [15, 23, 42]
  5. FrontAeroSplitter: size [5.4, 0.25, 1.4], pos [0, 0.45, -5.3], color [15, 23, 42]
  6. CockpitTub: size [3.8, 0.65, 4.0], pos [0, 0.7, 0.2], color [15, 23, 42]
  7. BareBucketSeat: size [1.8, 1.6, 1.6], pos [0, 1.4, 0.5], color [220, 38, 38]
  8. QuickReleaseWheel: size [0.95, 0.95, 0.2], pos [0, 1.8, -0.5], rot: [-25, 0, 0], color [203, 213, 225]
  9. SingleRaceRollHoop: size [2.2, 1.4, 0.4], pos [0, 2.7, 1.8], color [220, 38, 38], material: "Metal"
  10. ExposedIntakeTrumpets: size [1.8, 0.8, 1.4], pos [0, 2.1, 2.8], color [251, 146, 60], material: "Neon"
  11. RearCarbonDeck: size [4.2, 0.8, 2.6], pos [0, 1.1, 4.0], color [15, 23, 42]
  12. LightweightRaceWing: size [5.4, 0.25, 1.2], pos [0, 2.5, 4.8], color [15, 23, 42]
  13. WingStrutL: size [0.15, 1.2, 0.4], pos [-1.6, 1.9, 4.8], color [220, 38, 38]
  14. WingStrutR: size [0.15, 1.2, 0.4], pos [1.6, 1.9, 4.8], color [220, 38, 38]
  15. NitroThrusterL: size [0.65, 0.65, 1.3], pos [-1.4, 0.9, 5.0], color [251, 146, 60], material: "Neon"
  16. NitroThrusterR: size [0.65, 0.65, 1.3], pos [1.4, 0.9, 5.0], color [251, 146, 60], material: "Neon"
  17. WheelFL: size [0.95, 1.7, 1.7], pos [-2.7, 0.85, -3.8], color [15, 15, 18]
  18. WheelFR: size [0.95, 1.7, 1.7], pos [2.7, 0.85, -3.8], color [15, 15, 18]
  19. WheelRL: size [1.1, 1.8, 1.8], pos [-2.75, 0.9, 3.8], color [15, 15, 18]
  20. WheelRR: size [1.1, 1.8, 1.8], pos [2.75, 0.9, 3.8], color [15, 15, 18]
```

```
========================================================================================
CAR 07: CYBERPUNK NEON SPIDER (Synthwave Open-Cockpit Cruiser)
========================================================================================
Tier: 7 | Rank Req: 7 | Price: 420,000 Coins | Archetype: Futuristic Synthwave Spider
Stats:
  - Top Speed: 202 studs/s (242 km/h)   [Bar: 88%]
  - Acceleration: 0-100 km/h in 2.1s     [Bar: 92%]
  - Handling / Turn Rate: 78 deg/s      [Bar: 82%]
  - Drift Charge Multiplier: 1.30x       [Bar: 80%]
  - Nitro Capacity: 330 units (6.6s)    [Bar: 65%]
  - Weight / Mass: 1,780 kg              [Bar: 52%]
  - Passive Trait: "EMP Hardening & Nitro Recycle" (Immune to EMP pulse; +15% Nitro on item pickup)
Dimensions: Length: 14.0 | Width: 6.8 | Height: 3.0 | Wheelbase: 8.6 | Track: 6.0 studs
Color Palette:
  - Primary Body: Midnight Matte Indigo [49, 46, 129] (#312e81)
  - Cyber Facets: Electric Violet [147, 51, 234] (#9333ea)
  - Underglow / Lasers: Synth Neon Magenta [236, 72, 153] (#ec4899)
  - Rims: Holographic Turbine [192, 132, 252]
3D Parts (21 total):
  1. ChassisBase: size [5.6, 0.5, 13.0], pos [0, 0.55, 0], color [15, 23, 42]
  2. PolygonalFrontNose: size [6.0, 0.6, 2.4], pos [0, 0.65, -5.8], color [49, 46, 129]
  3. FacetedHood: size [5.2, 0.65, 4.4], pos [0, 1.1, -3.2], rot: [6, 0, 0], color [49, 46, 129]
  4. SynthSidePodL: size [0.65, 0.85, 6.8], pos [-2.9, 0.95, 0], color [147, 51, 234]
  5. SynthSidePodR: size [0.65, 0.85, 6.8], pos [2.9, 0.95, 0], color [147, 51, 234]
  6. AngledRearDeck: size [5.4, 0.95, 3.6], pos [0, 1.25, 4.2], color [49, 46, 129]
  7. CyberLightBarTail: size [5.6, 0.35, 0.35], pos [0, 1.4, 6.1], color [236, 72, 153], material: "Neon"
  8. CockpitTub: size [4.0, 0.7, 4.4], pos [0, 0.7, 0.1], color [15, 23, 42]
  9. FuturisticDriverSeat: size [2.0, 1.5, 1.8], pos [0, 1.35, 0.6], color [147, 51, 234]
  10. HoloHUDProjector: size [1.4, 0.3, 0.6], pos [0, 1.6, -0.9], color [236, 72, 153], material: "Neon"
  11. SteeringYokeHolo: size [1.0, 0.7, 0.2], pos [0, 1.7, -0.5], rot: [-25, 0, 0], color [192, 132, 252]
  12. AngledAeroScreens: size [4.8, 0.55, 0.2], pos [0, 1.65, -1.3], rot: [45, 0, 0], color [236, 72, 153], material: "Glass"
  13. DualNeonSpineL: size [0.2, 0.9, 3.4], pos [-1.6, 1.7, 3.0], color [236, 72, 153], material: "Neon"
  14. DualNeonSpineR: size [0.2, 0.9, 3.4], pos [1.6, 1.7, 3.0], color [236, 72, 153], material: "Neon"
  15. NitroThrusterL: size [0.75, 0.75, 1.4], pos [-1.7, 0.85, 5.9], color [236, 72, 153], material: "Neon"
  16. NitroThrusterR: size [0.75, 0.75, 1.4], pos [1.7, 0.85, 5.9], color [236, 72, 153], material: "Neon"
  17. WheelFL: size [1.0, 1.75, 1.75], pos [-2.9, 0.85, -4.3], color [15, 15, 18]
  18. WheelFR: size [1.0, 1.75, 1.75], pos [2.9, 0.85, -4.3], color [15, 15, 18]
  19. WheelRL: size [1.15, 1.85, 1.85], pos [-2.95, 0.9, 4.3], color [15, 15, 18]
  20. WheelRR: size [1.15, 1.85, 1.85], pos [2.95, 0.9, 4.3], color [15, 15, 18]
  21. CyberUnderglowBar: size [5.2, 0.15, 9.2], pos [0, 0.35, 0], color [236, 72, 153], material: "Neon"
```

```
========================================================================================
CAR 08: JUNGLE VIPER RALLY-RAID (Reinforced Safari Open-Top 4x4)
========================================================================================
Tier: 8 | Rank Req: 8 | Price: 680,000 Coins | Archetype: Armored Heavy Safari 4x4
Stats:
  - Top Speed: 198 studs/s (238 km/h)   [Bar: 85%]
  - Acceleration: 0-100 km/h in 2.2s     [Bar: 91%]
  - Handling / Turn Rate: 68 deg/s      [Bar: 70%]
  - Drift Charge Multiplier: 1.25x       [Bar: 75%]
  - Nitro Capacity: 320 units (6.4s)    [Bar: 60%]
  - Weight / Mass: 2,400 kg              [Bar: 88%]
  - Passive Trait: "All-Terrain Bulldozer" (Destroys wooden fences and mud obstacles without speed drop)
Dimensions: Length: 13.6 | Width: 7.2 | Height: 4.4 | Wheelbase: 8.4 | Track: 6.4 studs
Color Palette:
  - Primary Armor: Tactical Military Olive [63, 98, 18] (#3f6212)
  - Secondary Kevlar: Matte Carbon Black [24, 24, 27] (#18181b)
  - Neon Accents: Toxic Acid Lime [132, 204, 22] (#84cc16)
  - Rims: Heavy Beadlock Matte Steel [39, 39, 42]
3D Parts (20 total):
  1. ReinforcedChassis: size [5.4, 0.8, 12.2], pos [0, 0.95, 0], color [24, 24, 27]
  2. HeavyBullBarFront: size [6.4, 1.5, 1.4], pos [0, 1.4, -6.1], color [24, 24, 27]
  3. SnorkelIntakeRight: size [0.6, 2.6, 0.8], pos [2.6, 2.5, -2.4], rot: [0, 0, 5], color [24, 24, 27]
  4. ArmoredHood: size [5.2, 0.85, 4.2], pos [0, 1.7, -3.2], rot: [8, 0, 0], color [63, 98, 18]
  5. FlaredFenderFL: size [0.8, 1.1, 2.8], pos [-3.1, 1.7, -4.2], color [24, 24, 27]
  6. FlaredFenderFR: size [0.8, 1.1, 2.8], pos [3.1, 1.7, -4.2], color [24, 24, 27]
  7. FlaredFenderRL: size [0.8, 1.1, 2.8], pos [-3.1, 1.7, 4.2], color [24, 24, 27]
  8. FlaredFenderRR: size [0.8, 1.1, 2.8], pos [3.1, 1.7, 4.2], color [24, 24, 27]
  9. CockpitTub: size [4.4, 0.8, 4.4], pos [0, 1.1, 0.3], color [24, 24, 27]
  10. DriverSeat: size [2.1, 1.7, 1.8], pos [0, 1.8, 0.7], color [63, 98, 18]
  11. HeavySteeringWheel: size [1.1, 1.1, 0.3], pos [0, 2.2, -0.4], rot: [-22, 0, 0], color [148, 163, 184]
  12. HeavyRollCage: size [4.4, 1.5, 3.8], pos [0, 3.2, 1.2], color [24, 24, 27], material: "Metal"
  13. SpotlightsRoof: size [3.6, 0.45, 0.5], pos [0, 3.9, -0.4], color [254, 240, 138], material: "Neon"
  14. RearEquipmentDeck: size [5.2, 1.1, 3.2], pos [0, 1.7, 4.2], color [63, 98, 18]
  15. NitroThrusterL: size [0.75, 0.75, 1.4], pos [-1.6, 1.2, 5.8], color [132, 204, 22], material: "Neon"
  16. NitroThrusterR: size [0.75, 0.75, 1.4], pos [1.6, 1.2, 5.8], color [132, 204, 22], material: "Neon"
  17. WheelFL: size [1.3, 2.3, 2.3], pos [-3.1, 1.15, -4.2], color [15, 15, 18]
  18. WheelFR: size [1.3, 2.3, 2.3], pos [3.1, 1.15, -4.2], color [15, 15, 18]
  19. WheelRL: size [1.4, 2.4, 2.4], pos [-3.15, 1.2, 4.2], color [15, 15, 18]
  20. WheelRR: size [1.4, 2.4, 2.4], pos [3.15, 1.2, 4.2], color [15, 15, 18]
```

```
========================================================================================
CAR 09: AERO FORMULA ZERO (Open-Wheel Championship Single-Seater)
========================================================================================
Tier: 9 | Rank Req: 9 | Price: 1,100,000 Coins / 250 Trophies | Archetype: F1 Open-Wheel
Stats:
  - Top Speed: 215 studs/s (258 km/h)   [Bar: 95%]
  - Acceleration: 0-100 km/h in 1.8s     [Bar: 98%]
  - Handling / Turn Rate: 92 deg/s      [Bar: 98%]
  - Drift Charge Multiplier: 1.15x       [Bar: 65%]
  - Nitro Capacity: 300 units (6.0s)    [Bar: 50%]
  - Weight / Mass: 1,200 kg              [Bar: 20%]
  - Passive Trait: "Ground Effect Vortex" (+35% cornering grip; high-speed apex apex carving)
Dimensions: Length: 15.0 | Width: 6.6 | Height: 2.9 | Wheelbase: 9.4 | Track: 5.8 studs
Color Palette:
  - Primary Livery: British Racing Emerald [6, 95, 70] (#065f46)
  - Championship Trim: Sovereign Gold [234, 179, 8] (#eab308)
  - Titanium Halo / Carbon: Polished Platinum [203, 213, 225] / Carbon [15, 23, 42]
  - Tires: Slick Competition Ultra-Wides [20, 20, 20] (#141414)
3D Parts (21 total):
  1. MonocoqueChassis: size [3.6, 0.5, 13.6], pos [0, 0.55, 0], color [15, 23, 42]
  2. FrontWingStepped: size [6.4, 0.35, 1.8], pos [0, 0.45, -6.6], color [234, 179, 8]
  3. FrontNoseCone: size [2.4, 0.7, 4.8], pos [0, 0.95, -4.4], rot: [8, 0, 0], color [6, 95, 70]
  4. SidePodCoolingL: size [1.4, 0.85, 5.8], pos [-2.0, 0.95, 0.2], color [6, 95, 70]
  5. SidePodCoolingR: size [1.4, 0.85, 5.8], pos [2.0, 0.95, 0.2], color [6, 95, 70]
  6. EngineCoverDorsalFin: size [0.3, 1.4, 4.2], pos [0, 1.8, 2.8], color [234, 179, 8]
  7. DRSRearWing: size [5.8, 0.3, 1.4], pos [0, 2.5, 5.8], color [6, 95, 70]
  8. WingEndplateL: size [0.15, 1.4, 1.8], pos [-2.9, 2.2, 5.8], color [234, 179, 8]
  9. WingEndplateR: size [0.15, 1.4, 1.8], pos [2.9, 2.2, 5.8], color [234, 179, 8]
  10. SingleSeatTub: size [2.4, 0.7, 3.6], pos [0, 0.7, -0.2], color [15, 23, 42]
  11. CenterDriverSeat: size [1.8, 1.5, 1.6], pos [0, 1.3, 0.2], color [234, 179, 8]
  12. F1WheelSteering: size [0.95, 0.65, 0.2], pos [0, 1.65, -0.8], rot: [-20, 0, 0], color [203, 213, 225]
  13. TitaniumHaloBar: size [2.2, 1.2, 2.4], pos [0, 2.2, 0.2], color [203, 213, 225], material: "Metal"
  14. AirboxIntakeTop: size [1.2, 0.8, 1.4], pos [0, 2.4, 1.4], color [6, 95, 70]
  15. NitroThrusterL: size [0.65, 0.65, 1.2], pos [-0.85, 0.8, 6.2], color [250, 204, 21], material: "Neon"
  16. NitroThrusterR: size [0.65, 0.65, 1.2], pos [0.85, 0.8, 6.2], color [250, 204, 21], material: "Neon"
  17. WheelFL: size [1.2, 1.8, 1.8], pos [-2.85, 0.9, -4.8], color [20, 20, 20]
  18. WheelFR: size [1.2, 1.8, 1.8], pos [2.85, 0.9, -4.8], color [20, 20, 20]
  19. WheelRL: size [1.5, 2.0, 2.0], pos [-2.9, 1.0, 4.8], color [20, 20, 20]
  20. WheelRR: size [1.5, 2.0, 2.0], pos [2.9, 1.0, 4.8], color [20, 20, 20]
  21. RainLightRear: size [0.6, 0.6, 0.2], pos [0, 0.7, 6.4], color [239, 68, 68], material: "Neon"
```

```
========================================================================================
CAR 10: HYPERION ASTRAL SPEEDSTER (Mythic Twin-Turbine Plasma Hyper-Barchetta)
========================================================================================
Tier: 10 (Mythic) | Rank Req: 10 | Price: 2,500,000 Coins / 1,000 Trophies | Archetype: Plasma Hyper-Barchetta
Stats:
  - Top Speed: 230 studs/s (276 km/h)   [Bar: 100%]
  - Acceleration: 0-100 km/h in 1.5s     [Bar: 100%]
  - Handling / Turn Rate: 96 deg/s      [Bar: 100%]
  - Drift Charge Multiplier: 1.50x       [Bar: 100%]
  - Nitro Capacity: 350 units (7.0s)    [Bar: 100%]
  - Weight / Mass: 1,480 kg              [Bar: 35%]
  - Passive Trait: "Hyper-Sonic Surge" (Unlocks continuous Tier-4 Overboost when chaining drifts)
Dimensions: Length: 15.4 | Width: 7.0 | Height: 3.1 | Wheelbase: 9.6 | Track: 6.2 studs
Color Palette:
  - Primary Body: Cosmic Void Obsidian [10, 10, 18] (#0a0a12)
  - Secondary Inlays: Iridescent Liquid Platinum [226, 232, 240] (#e2e8f0)
  - Dual Plasma Thrusters: Ionized Starlight Cyan [34, 211, 238] (#22d3ee)
  - Astral Aura / Glow: Astral Nebula Magenta [217, 70, 239] (#d946ef)
3D Parts (22 total):
  1. QuantumChassisBase: size [5.8, 0.5, 14.2], pos [0, 0.55, 0], color [10, 10, 18]
  2. PlasmaInletNose: size [6.4, 0.65, 2.6], pos [0, 0.65, -6.4], color [226, 232, 240]
  3. ActiveVentedHood: size [5.4, 0.7, 4.8], pos [0, 1.15, -3.6], rot: [6, 0, 0], color [10, 10, 18]
  4. FlyingButtressL: size [0.65, 1.4, 5.2], pos [-2.2, 1.7, 2.2], rot: [-8, 0, -4], color [226, 232, 240]
  5. FlyingButtressR: size [0.65, 1.4, 5.2], pos [2.2, 1.7, 2.2], rot: [-8, 0, 4], color [226, 232, 240]
  6. DualAstralTurbineL: size [1.4, 1.4, 3.4], pos [-1.6, 1.4, 4.6], color [34, 211, 238], material: "Neon"
  7. DualAstralTurbineR: size [1.4, 1.4, 3.4], pos [1.6, 1.4, 4.6], color [34, 211, 238], material: "Neon"
  8. QuantumSpoilerBlade: size [6.2, 0.25, 1.4], pos [0, 2.4, 6.0], color [10, 10, 18]
  9. RecessedCockpitChamber: size [4.2, 0.7, 4.6], pos [0, 0.7, 0.2], color [10, 10, 18]
  10. AntiGravDriverSeat: size [2.0, 1.6, 1.8], pos [0, 1.35, 0.6], color [217, 70, 239]
  11. AstralYokeWheel: size [1.1, 0.8, 0.25], pos [0, 1.75, -0.6], rot: [-25, 0, 0], color [34, 211, 238]
  12. CrystallineAeroVisor: size [4.8, 0.65, 0.25], pos [0, 1.7, -1.4], rot: [45, 0, 0], color [34, 211, 238], material: "Glass"
  13. StarlightCanopyRing: size [3.6, 0.35, 3.6], pos [0, 2.3, 0.8], color [34, 211, 238], material: "Neon"
  14. DualIonThrusterL: size [0.85, 0.85, 1.6], pos [-1.6, 1.1, 6.4], color [34, 211, 238], material: "Neon"
  15. DualIonThrusterR: size [0.85, 0.85, 1.6], pos [1.6, 1.1, 6.4], color [217, 70, 239], material: "Neon"
  16. WheelFL: size [1.1, 1.8, 1.8], pos [-2.95, 0.9, -4.6], color [15, 15, 18]
  17. WheelFR: size [1.1, 1.8, 1.8], pos [2.95, 0.9, -4.6], color [15, 15, 18]
  18. WheelRL: size [1.25, 1.95, 1.95], pos [-3.0, 0.975, 4.6], color [15, 15, 18]
  19. WheelRR: size [1.25, 1.95, 1.95], pos [3.0, 0.975, 4.6], color [15, 15, 18]
  20. CosmicVortexUnderglow: size [5.6, 0.15, 10.4], pos [0, 0.3, 0], color [34, 211, 238], material: "Neon"
  21. RearPhotonDiffuser: size [6.0, 0.4, 1.8], pos [0, 0.6, 6.2], color [226, 232, 240]
```

---

## 5. Car Lineup Scale Comparison Specifications

The 2 lineup SVGs (`lineup-cars-1-5.svg` and `lineup-cars-6-10.svg`) display 5 cars placed side-by-side on an engineering CAD staging deck to communicate scale, stance, styling evolution, and stat comparisons.

### 5.1 Staging Geometry & Visual Elements

- **Canvas Size:** `viewBox="0 0 1240 520"`
- **Ground Baseline:** $Y = 380$ px
- **Drop Shadows:** Centered under each car's wheelbase:
  ```xml
  <ellipse cx="centerX" cy="380" rx="90" ry="16" fill="#000" opacity="0.45" />
  ```
- **Height Dimension Calipers:** Vertical dashed line with top horizontal tick and stud measurement:
  - Example: `↕ 3.6 studs (1.8m)`
- **Width Dimension Calipers:** Horizontal caliper below ground baseline.
- **Tier Badge Pill:** Located directly above each car ($Y = 120$):
  - Tier number, unlock rank, and vehicle class.
- **Mini Stat Comparison Bar:** Located at the base of each car column ($Y = 415$ to $480$):
  - Top Speed bar (Cyan)
  - Handling bar (Emerald Green)
  - Drift Charge bar (Amber)

---

## 6. Architectural Blueprint Specifications: 1 Lobby + 5 Racing Maps

Each of the 6 blueprint SVGs (`assets/map-00-lobby.svg` through `assets/map-05-jungle.svg`) uses an engineering CAD blueprint aesthetic:
- **Canvas Size:** `viewBox="0 0 1200 800"`
- **Background:** Multi-layer radial/linear gradient dark slate (`#07111e` to `#0d1e36`)
- **CAD Grid:** Repeated `24 × 24` stud vector grid (`<pattern id="cadgrid">`) with cyan hairline strokes (`stroke="#1e3a5f" stroke-width="0.6"`)
- **Outer Engineering Border:** Double rectangular border with technical registration marks, corner brackets, and dimension coordinates (`X: -600 s/d +600`, `Z: -600 s/d +600`)
- **Compass Rose:** North indicator arrow (`🧭 N`) in upper right
- **CAD Title Block:** Bottom footer stamp with track metadata, difficulty rating, length in studs/meters, record time, and author signature.

### 6.1 `assets/map-00-lobby.svg`: Grand Horizon Festival Paddock (600×600 Studs)

- **Place Type:** `Place Utama` (Main Hub)
- **Central Spawn Plaza (`(0, 0, 0)`, R = 75 studs):**
  - Circular paved concourse with concentric ring pavers.
  - Festival Main Stage (`80 × 35` studs) at north edge with giant holographic video screen and DJ booth.
  - Golden Trophy Fountain (`14 × 14` studs) at origin `(0, 0)`.
- **10-Car Showroom Turntables (`P01` to `P10`):**
  - Arranged in a south-facing semi-circular radial arc ($R = 140$ studs, angles $-150^\circ$ to $-30^\circ$).
  - Each turntable is a rotating chrome pedestal ($R = 12$ studs) with neon tier backlights.
- **Garage & Tuning Bay (West Wing, `(-190, 0)`, `130 × 90` studs):**
  - 4 specialized service bays: Bay 1 Paint & Livery, Bay 2 Underglow & Neon, Bay 3 Tire Smoke & Sparks, Bay 4 Horn & Audio.
- **Free-Roam Drift Practice Skidpad (East Wing, `(+190, 0)`, `150 × 120` studs):**
  - Asphalt doughnut pad with 3 concentric drift scoring rings (Bronze, Silver, Gold drift multiplier zones) and boundary pylons.
- **4 Party Matchmaking Gates (North Promenade, $Z = -180$):**
  - Gate 1: `Grand Prix Cup` (3-track championship)
  - Gate 2: `Quick Race` (single track arcade)
  - Gate 3: `Time Trial & Ghost` (solo leaderboard challenge)
  - Gate 4: `Knockout Elimination` (survival mode)
- **Hall of Champions Podium (Northwest, `(-140, -180)`):**
  - Tiered 1st, 2nd, 3rd place pedestals with seasonal leaderboard hologram.
- **Trophy & Season Pass Shop (Northeast, `(+140, -180)`):**
  - Glass-canopy kiosk for unlocking cars, liveries, and avatar racing suits.
- **Coach Raka Station (Southwest Concourse, `(-80, 80)`):**
  - Onboarding NPC waypoint with glowing gold beacon and tutorial prompt.

### 6.2 `assets/map-01-mountain.svg`: Puncak Awan & Jurang Pinus (Alpine Mountain Pass)

- **Track Layout:** S-curving downhill touge highway across alpine peaks. Length: `4,200 studs` (3 Laps).
- **Track Spline Path (Cubic Bézier Control Nodes):**
  - Start/Finish Gantry: `(180, 680)` heading North.
  - Turn 1 (Pine Forest Hairpin): sharp right-hand bend curving around `(180, 480)` into `(340, 420)`.
  - Turn 2 (Granite Ridge S-Bend): fast left-right flick through `(480, 320)` to `(420, 210)`.
  - Turn 3 (Chasm Hairpin): treacherous 180° hairpin around gorge at `(260, 160)`.
  - Turn 4 (Mist Waterfall Curve): wide sweep past waterfall curtain `(520, 140)` to `(740, 220)`.
  - Turn 5 (Alpine Suspension Bridge): narrow wooden crossing spanning canyon `(840, 360)` to `(840, 520)`.
  - Turn 6 (Cliffside Sweeper): banked asphalt ledge `(720, 640)` curving west.
  - Turn 7 (Valley Finish Straight): high-speed sprint `(460, 680)` connecting to Start/Finish line.
- **Hazards:**
  - **Falling Boulder Hazard Zone:** Between Turn 2 and Turn 3. Yellow hazard diagonal stripes, rock icons, falling rock trigger markers.
  - **Narrow Suspension Bridge:** Turn 5. Absence of concrete guardrails; direct drop to abyss on both sides.
- **Shortcut A (Jalan Pintas A) · Broken Bridge Nitro Gorge Leap:**
  - Route: Diverges at Turn 3 entry, launching over a 65-stud chasm gap directly into Turn 4.
  - Visual: Cyan neon dashed path (`#06b6d4`, `stroke-dasharray="8 5"`) with arrow markers.
  - Callout Box: `⚡ JALAN PINTAS A: -4.2s (Butuh Nitro / Turbo Hop · Jarak 65 Studs)`.
- **Shortcut B (Jalan Pintas B) · Hidden Waterfall Tunnel:**
  - Route: Enters behind the mist curtain at apex of Turn 4, emerging directly onto the Turn 5 bridge deck.
  - Visual: Emerald neon dashed path (`#10b981`, `stroke-dasharray="6 4"`).
  - Callout Box: `🌿 JALAN PINTAS B: -2.8s (Garis Drift Sempit Belakang Air Terjun)`.
- **Interactive Elements:**
  - 4 Mystery Skill Box Rows (4–5 floating polyhedrons per row).
  - 6 Boost Pad Strips (yellow/orange glowing chevrons).
  - Sector Splits: S1 (T2 exit), S2 (T5 entry), S3 (Finish line).

### 6.3 `assets/map-02-lava.svg`: Kaldera Magma & Pabrik Geothermal (Volcanic Lava Citadel)

- **Track Layout:** High-speed basalt superhighway cutting through boiling magma lakes and geothermal smelting plants. Length: `4,800 studs`.
- **Hazards:**
  - **Erupting Lava Geysers:** Intermittent thermal geysers erupting across the lower basalt causeway (timed cycle 4.0s).
  - **Sinking Obsidian Platforms:** 4 stepping stone slabs across the caldera that sink into lava if driven upon below 120 studs/s.
  - **Turbine Steam Jets:** Blasts cars laterally inside the industrial tunnel.
- **Shortcut A (Jalan Pintas A) · Geyser Updraft Sky-Ramp:**
  - Route: Timed volcanic updraft vent at Turn 2 launches cars onto an elevated smelting catwalk.
  - Visual: Vivid flame orange dashed path (`#f97316`, `stroke-dasharray="8 5"`).
  - Callout Box: `🔥 JALAN PINTAS A: -4.8s (Launch Ramp Termal Catwalk)`.
- **Shortcut B (Jalan Pintas B) · Cooling Slag Pipe Cut-Through:**
  - Route: Tight heat-shielded maintenance slag tube cutting through the central volcano core.
  - Visual: Bright magenta dashed path (`#d946ef`, `stroke-dasharray="6 4"`).
  - Callout Box: `⚙️ JALAN PINTAS B: -3.1s (Entry Drift Presisi Pipa Pendingin)`.
- **Interactive Elements:**
  - 5 Mystery Skill Box Rows.
  - 8 Boost Pad Strips.

### 6.4 `assets/map-03-ice.svg`: Gletser Aurora & Danau Beku (Frozen Glacier Circuit)

- **Track Layout:** Mirror-ice speed circuit looping across frozen lakes and crystalline aurora caves. Length: `4,400 studs`.
- **Surface Physics:** Lake section features zero-friction mirror-ice ($Friction = 0.22$).
- **Hazards:**
  - **Falling Icicle Stalactites:** Dropping crystal spikes inside the cave sector.
  - **Deep Snowdrift Banks:** Heavy snow on curve exteriors causing +50% drag.
  - **Blizzard Whiteout:** Reduced forward visibility.
- **Shortcut A (Jalan Pintas A) · Floating Iceberg Hopping Path:**
  - Route: 3 consecutive floating ice floes across the frozen bay requiring precise steering and boost chaining.
  - Visual: Diamond cyan dashed path (`#38bdf8`, `stroke-dasharray="8 5"`).
  - Callout Box: `❄️ JALAN PINTAS A: -4.5s (Lompatan Es 3-Tahap Melintasi Teluk)`.
- **Shortcut B (Jalan Pintas B) · Crystal Half-Pipe Wall-Ride:**
  - Route: High banked vertical aurora crystal ledge bypassing the hairpin snow-drift bend.
  - Visual: Purple starlight dashed path (`#c084fc`, `stroke-dasharray="6 4"`).
  - Callout Box: `💎 JALAN PINTAS B: -3.0s (Wall-Ride Kristal Aurora)`.
- **Interactive Elements:**
  - 4 Mystery Skill Box Rows.
  - 6 Boost Pad Strips.

### 6.5 `assets/map-04-cybercity.svg`: Neon Cyber-Tollway & Pelabuhan Malam (Cyberpunk Night Expressway)

- **Track Layout:** Elevated multi-deck neon expressway weaving between rain-slicked mega-skyscrapers, container docks, and an underwater transparent tube. Length: `5,100 studs`.
- **Hazards:**
  - **Moving Container Port Cranes:** Heavy cargo containers swinging pendulum-style across the port straightaway.
  - **Flickering Holographic Chicane Barriers:** Shifting forcefields requiring rapid lane changes.
  - **Harbor Oil Slicks:** Slippery patches near the loading dock.
- **Shortcut A (Jalan Pintas A) · Holo-Billboard Rooftop Jump:**
  - Route: Boost ramp crashing directly through a giant neon advertising hologram onto an elevated monorail transit line.
  - Visual: Synthwave hot pink dashed path (`#ec4899`, `stroke-dasharray="8 5"`).
  - Callout Box: `⚡ JALAN PINTAS A: -3.9s (Lompatan Reklame Holo ke Jalur Monorel)`.
- **Shortcut B (Jalan Pintas B) · Subway Maintenance Service Tunnel:**
  - Route: Breakable electronic blast gate cutting under the ocean harbor directly into the final bridge straight.
  - Visual: Electric cyan dashed path (`#06b6d4`, `stroke-dasharray="6 4"`).
  - Callout Box: `🚇 JALAN PINTAS B: -2.7s (Terowongan Servis Bawah Laut)`.
- **Interactive Elements:**
  - 5 Mystery Skill Box Rows.
  - 8 Boost Pad Strips.

### 6.6 `assets/map-05-jungle.svg`: Reruntuhan Kuil Zamrud & Rawa Kuno (Emerald Temple Ruins)

- **Track Layout:** Ancient stepped pyramid circuit cutting through deep jungle swamps, vine canopies, and temple corridors. Length: `4,600 studs`.
- **Hazards:**
  - **Swinging Giant Stone Pendulums:** Heavy stone blades swinging in the temple portico.
  - **Deep Mud Swamp Slow-Zones:** Sluggish mud reducing vehicle speed by 60% unless negated by off-road perks or active Nitro.
  - **Collapsing Stone Aqueduct:** Crumbling masonry bridge.
- **Shortcut A (Jalan Pintas A) · Overgrown Temple Roof Vine-Ramp:**
  - Route: Steep stone ramp over the swamp mud directly onto the upper pyramid aqueduct.
  - Visual: Toxic lime dashed path (`#84cc16`, `stroke-dasharray="8 5"`).
  - Callout Box: `🌿 JALAN PINTAS A: -4.6s (Ramp Atap Kuil Purba Melewati Rawa)`.
- **Shortcut B (Jalan Pintas B) · Sunken Serpent Idol Gate:**
  - Route: Hidden passage behind the sacred waterfall with timed stone serpent jaws opening every 8 seconds.
  - Visual: Aztec gold dashed path (`#eab308`, `stroke-dasharray="6 4"`).
  - Callout Box: `🐍 JALAN PINTAS B: -3.3s (Gerbang Patung Ular Air Purba)`.
- **Interactive Elements:**
  - 4 Mystery Skill Box Rows.
  - 7 Boost Pad Strips.

---

## 7. Implementation Blueprint for `render-racing-assets.mjs`

Below is the clean modular structure designed for `projects/apex-drift-gp/tools/render-racing-assets.mjs`.

```javascript
// projects/apex-drift-gp/tools/render-racing-assets.mjs
// Deterministic SVG asset generator for Apex Drift GP: Open-Top Rush
// Generates:
//   - 10 Individual 3D Car Model Sheets (Front, Side, Iso views + calipers)
//   - 2 Car Scale Lineup Comparison SVGs (Cars 1-5 and Cars 6-10)
//   - 6 Track & Lobby Architectural Blueprint SVGs (Lobby + 5 Race Tracks with Shortcuts)
// Usage: node projects/apex-drift-gp/tools/render-racing-assets.mjs

import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const here = path.dirname(fileURLToPath(import.meta.url))
const dataPath = path.join(here, '../data/car-parts.json')
const carData = JSON.parse(fs.readFileSync(dataPath, 'utf8'))
const assetsDir = path.resolve(here, '../../../workspace/2026-10-24_apex-drift-gp/assets')
fs.mkdirSync(assetsDir, { recursive: true })

// 1. Math, Projection & 3D Vector Geometry Engine
// [VIEWS: front, side, iso; rotate; project; FACES; paintOrder; hex; esc]

// 2. Car Model Sheet Generator Function
function renderCarModelSheet(car, index) { ... }

// 3. Scale Lineup Generator Function
function renderLineupSheet({ title, subtitle, cars, filename, tierRange }) { ... }

// 4. Architectural Blueprint Generator (Lobby & 5 Racing Maps)
function renderBlueprintSheet({ id, title, subtitle, trackSplines, hazards, shortcuts, itemBoxes, boostPads }) { ... }

// 5. Asset Execution Runner & Size Verification Loop
// Validates every generated SVG is > 3,000 bytes and logs summary.
```

---

## 8. Quality Assurance & Independent Verification Protocol

To verify that the generated visual assets conform to all project requirements:

1. **Deterministic Execution Check:**
   ```powershell
   node "projects/apex-drift-gp/tools/render-racing-assets.mjs"
   ```
   - Must complete with exit code 0 in `< 2.0 seconds`.
2. **File Existence & Size Threshold Check:**
   - All 18 files must exist in `workspace/2026-10-24_apex-drift-gp/assets/`.
   - Every file must exceed `3,000 bytes` (`fs.statSync(file).size > 3000`).
3. **XML Validity & Browser Rendering:**
   - Well-formed SVG XML with standard namespaces: `xmlns="http://www.w3.org/2000/svg"`.
   - Scalable responsive viewports (`viewBox` defined without hardcoded screen-locking pixel limits).
4. **HTML Report Integration:**
   - `workspace/2026-10-24_apex-drift-gp/cars.html` references all 10 car model sheets (`assets/car-01-solaris.svg` to `car-10-hyperion.svg`) and both lineup SVGs.
   - `workspace/2026-10-24_apex-drift-gp/tracks.html` references all 6 blueprints (`assets/map-00-lobby.svg` to `assets/map-05-jungle.svg`).
   - Zero broken image links (`alt` text and `loading="lazy"` present on all `<img>` tags).
