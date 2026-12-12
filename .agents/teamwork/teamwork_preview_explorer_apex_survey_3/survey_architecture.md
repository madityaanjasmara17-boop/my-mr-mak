# Survey & Architecture Specification: "Apex Drift GP: Open-Top Rush"
**Workspace Authoring & Modular Luau Architecture Investigation**
**Target Working Directory:** `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_apex_survey_3\`  
**Date:** 2026-10-24  
**Author:** Workspace Authoring & Luau Architecture Explorer Agent  

---

## 1. Executive Summary & Design Vision

**Apex Drift GP: Open-Top Rush** is a high-octane Roblox arcade racing experience engineered specifically around open-cockpit, convertible, and barchetta-style speedsters. By intentionally eliminating vehicle roofs, the game places the player's personalized Roblox avatar front and center—visible leaning into sharp drifts, gripping the steering wheel, and reacting to high-G turns.

### Core Experience Pillars
1. **Dynamic Open-Cockpit Avatar Expression:** Real-time procedural avatar leaning, head-turning toward apexes, and responsive steering animation through `Motor6D` manipulation of `Waist` and `Neck` joints.
2. **Drift-to-Nitro Arcade Flow:** Intuitive hop-initiated drift physics with a 3-tier spark progression (Blue Spark → Orange Flame → Purple-Gold Plasma) rewarding precision counter-steering with instant mini-turbos and direct multi-bar Nitro gauge replenishment.
3. **Ergonomic Cross-Platform Controls (Mobile UX First):** Scaled, thumb-friendly radial arc HUD with zero pixel offsets, `UIAspectRatioConstraint`, Auto-Accelerate toggle, and 3 selectable mobile steering modes (Touch Split, Dynamic Thumbstick, Gyro/Tilt).
4. **Instant Auto-Recovery System ("Holo-Drone Rescue"):** Sub-0.6s automatic crash/flip/out-of-bounds rescue granting 2.5s ghost invulnerability and a +25% rolling start boost, eliminating frustrating stuck-in-place downtime without camera disorientation.
5. **Architectural Purity & Hukum Mutlak Compliance:** 100% adherence to `GEMINI.md` and `game_dev.md`—server-authoritative race checkpoints, client-predicted raycast suspension, anti-lag scaled searches (`CollectionService`), `Attachment`-parented `ProximityPrompt`s, and strict separation of UI controllers from physics services.

---

## 2. Workspace HTML GDD Card Architecture (`workspace/2026-10-24_apex-drift-gp/`)

### 2.1 Workspace Registry Entry (`workspace/workspace.json`)
The card registration entry must follow repository standards established in `AGENTS.md` and `processes/workspace-authoring.md`.

```json
{
  "id": "apex-drift-gp",
  "title": "Apex Drift GP: Open-Top Rush",
  "description": "Complete Game Design Document (GDD) and modular Luau codebase for an open-top arcade racing game featuring 10 procedural open-cockpit cars (Roadsters, Speedsters, Buggies, and Single-Seaters) with visible avatar leaning, 4-wheel raycast suspension, 3-tier drift-to-nitro chaining, 10 mystery skills, 1 Grand Lobby + 5 racing track blueprints with shortcuts, and an instant sub-0.6s Holo-Drone Auto-Recovery system.",
  "type": "group",
  "category": "project",
  "created": "2026-10-24",
  "updated": "2026-10-24",
  "folder": "2026-10-24_apex-drift-gp",
  "steps": [
    {
      "name": "GDD Utama & Sistem Balap",
      "path": "index.html"
    },
    {
      "name": "Katalog 10 Mobil Tanpa Atap",
      "path": "cars.html"
    },
    {
      "name": "Blueprint 5 Sirkuit & Shortcut",
      "path": "tracks.html"
    },
    {
      "name": "Arsitektur Teknis & Kode Luau",
      "path": "codebase.html"
    }
  ],
  "status": "active",
  "pinned": true,
  "defaultStep": 0
}
```

### 2.2 Shared Styling & HTML Standards
All 4 HTML pages must strictly use:
- `<html data-mak-report="document" lang="id">`
- Meta tags: `<meta charset="utf-8"/>` and `<meta name="viewport" content="width=device-width, initial-scale=1"/>`
- Shared CSS and JS tokens:
  - `<link rel="stylesheet" href="../_shared/report.css"/>`
  - `<link rel="stylesheet" href="../_shared/examples.css"/>`
  - `<script defer src="../_shared/report.js"></script>`
- All images: `<img src="assets/..." alt="..." loading="lazy"/>`
- High-contrast visual tokens:
  - `--accent-racing: #ef4444;` (Crimson apex red)
  - `--accent-gold: #f59e0b;` (Trophy gold)
  - `--accent-cyan: #06b6d4;` (Nitro plasma cyan)
  - `--accent-purple: #a855f7;` (Ultra drift purple)
  - `--bg-card: rgba(255, 255, 255, 0.04);`
  - `--border-subtle: rgba(255, 255, 255, 0.12);`

### 2.3 Tab Structure & Page Responsibilities

| File | Indonesian Title | Key Contents & Diagrams |
|---|---|---|
| `index.html` | 📘 1. GDD Utama & Sistem Balap | Core loop, 3-tier drift physics formulas, multi-bar nitro chaining, 10 mystery skills with counterplay tables, mobile/PC ergonomic control schemas, and Holo-Drone auto-recovery triggers. |
| `cars.html` | 🏎️ 2. Katalog 10 Mobil Tanpa Atap | Lineup scale SVGs (`lineup-cars-1-5.svg`, `lineup-cars-6-10.svg`), 10 individual 3D oblique SVG model sheets (`car-01-solaris.svg` .. `car-10-hyperion.svg`), full quantitative stat bars, and collapsible 3D part tables (15–22 parts/car). |
| `tracks.html` | 🏁 3. Blueprint 5 Sirkuit & Shortcut | Grand Horizon Lobby (600×600) + 5 circuit CAD-style blueprints (`map-00-lobby.svg` .. `map-05-jungle.svg`), elevation profiles, hazard mechanics, item box spawn rows, and 10 detailed shortcuts with entry requirements and time delta. |
| `codebase.html` | 💻 4. Arsitektur Teknis & Kode Luau | Physics execution diagram (`RunService.PreSimulation`), `ServerStorage.CarTemplates` physical hierarchy, 4 production Luau modules (`CarConfig`, `CarModelBuilder`, `RaycastVehicleController`, `RaceAndRecoveryService`), generator tools, and test suites. |

---

## 3. 10 Open-Top Cars (Mobil Tanpa Atap) Specifications

Every vehicle is designed **without a solid roof** to showcase the driver avatar. Drivers are seated in an open `VehicleSeat` behind a low aero visor or exposed roll-bar.

```
       [Open Cockpit / Visible Avatar]
                 \       /
         ┌───────-───────-───────┐
         │  Roll-Hoop / Visor   │
 ┌───────┴───────────────────────┴───────┐
 │ Front Bumper ── Hood ── Chassis ── Wing│ ===> Dual Nitro Thrusters
 └───────┬───────────────────────┬───────┘
     [Wheel FL]              [Wheel RL]
```

### 3.1 Fleet Lineup Overview

| ID | Vehicle Name | Body Style & Archetype | Tier | Top Speed (studs/s / km/h) | Accel (0-100 km/h) | Drift Grip / Charge | Nitro Boost | Passive Trait / Perk |
|---|---|---|:---:|:---:|:---:|:---:|:---:|---|
| `car-01` | **Solaris Roadster MK-I** | Balanced Modern Convertible | 1 | 95 / 91 km/h | 3.4s | 75% / 1.00x | +22 / 200u | *Quick Learner*: +15% Drift gauge charge on tarmac |
| `car-02` | **Baja Dune Buggy X** | Off-Road Tubular Roll-Cage Buggy | 1 | 90 / 86 km/h | 3.1s | 68% / 1.10x | +20 / 220u | *Sand Dune Master*: Zero speed penalty on mud, sand & snow |
| `car-03` | **Kyoto Touge S2000** | JDM High-Revving Drift Roadster | 2 | 108 / 103 km/h | 2.8s | 88% / 1.35x | +25 / 240u | *Apex Hunter*: Tier-2 & Tier-3 drift charge 25% faster |
| `car-04` | **Valkyrie Classic '67** | Retro American Muscle Convertible | 2 | 114 / 109 km/h | 2.6s | 62% / 0.95x | +34 / 280u | *Heavy Torque*: +40% mass stability; resists ramming from rivals |
| `car-05` | **Glacier Spike Barchetta** | Twin-Fin Arctic Speedster | 3 | 118 / 113 km/h | 2.4s | 82% / 1.20x | +28 / 260u | *Ice Tread*: Immune to ice sliding; cryo traps slow 50% less |
| `car-06` | **Vulcan Forge Track-Day** | Lightweight Exposed Exocet/Caterham | 3 | 122 / 117 km/h | 2.1s | 94% / 1.30x | +30 / 250u | *Featherweight*: +30% air pitch/roll control; ultra-responsive steer |
| `car-07` | **Cyberpunk Neon Spider** | Futuristic Synthwave Open Cruiser | 4 | 128 / 122 km/h | 1.9s | 85% / 1.25x | +36 / 300u | *EMP Overclock*: EMP hits convert into an instant full Nitro segment |
| `car-08` | **Jungle Viper Rally-Raid** | Reinforced Safari 4x4 Open-Top | 4 | 124 / 119 km/h | 2.0s | 78% / 1.15x | +32 / 290u | *Suspension Travel*: Absorbs jump impacts without speed bleed |
| `car-09` | **Aero Formula Zero** | Open-Wheel Single-Seater GP Racer | 5 | 138 / 132 km/h | 1.6s | 98% / 1.45x | +40 / 300u | *Ground Effect Downforce*: Grip scales with speed; +20% slipstream |
| `car-10` | **Hyperion Astral Speedster** | Mythic Twin-Turbine Plasma Barchetta | 5 | 145 / 139 km/h | 1.4s | 92% / 1.50x | +48 / 320u | *Plasma Warp*: 3-bar Nitro triggers supersonic shockwave deflecting hazards |

### 3.2 3D Roblox Physical Part Breakdown (Per-Car Architecture)
Each car template inside `ServerStorage.CarTemplates` is constructed from **15 to 22 separated `BasePart` instances** welded to `ChassisBase` (PrimaryPart) with `Motor6D` joints for wheels and steering:

```
CarModel (Model)
 ├── ChassisBase (Part, PrimaryPart, Massless=false, CastShadow=true)
 │    ├── DriverSeat (VehicleSeat, MaxSpeed=0, Disabled Default Script)
 │    │    └── SeatAttachment (Attachment)
 │    │         └── ProximityPrompt (HoldDuration=0, MaxDistance=10)
 │    ├── HubFL (Attachment) [Raycast Origin FL]
 │    ├── HubFR (Attachment) [Raycast Origin FR]
 │    ├── HubRL (Attachment) [Raycast Origin RL]
 │    ├── HubRR (Attachment) [Raycast Origin RR]
 │    ├── FrontBumper, HoodSlope, SidePodL, SidePodR, RearDeck, SpoilerWing (Weld)
 │    ├── CockpitTub, RollHoop, WindshieldVisor (Weld)
 │    ├── HeadlightL, HeadlightR, UnderglowNeon (Weld, Neon Material)
 │    ├── NitroThrusterL, NitroThrusterR (Weld, ParticleEmitter + Light)
 │    ├── SteeringWheelJoint (Motor6D -> SteeringWheel)
 │    ├── SteerJointFL (Motor6D -> WheelFL) [Yaw Angle]
 │    ├── SteerJointFR (Motor6D -> WheelFR) [Yaw Angle]
 │    ├── SpinJointRL (Motor6D -> WheelRL) [Pitch Spin]
 │    └── SpinJointRR (Motor6D -> WheelRR) [Pitch Spin]
 └── Wheels (CanCollide=false, purely visual, suspension handled via raycast)
```

#### Detailed Part Specification Sample (`car-01-solaris`):
- `ChassisBase`: Size `(4.8, 0.8, 11.2)`, Pos `(0, 0.9, 0)`, Material `Metal`, Color `(35, 38, 45)`
- `CockpitTub`: Size `(3.4, 0.9, 4.4)`, Pos `(0, 1.25, 0.1)`, Material `SmoothPlastic`, Color `(20, 20, 24)`
- `DriverSeat`: Size `(2.0, 0.6, 2.0)`, Pos `(0, 1.35, 0.15)`, Open cockpit seat
- `SteeringWheel`: Size `(1.2, 1.2, 0.2)`, Pos `(0, 2.15, -1.1)`, Motor6D animated
- `WindshieldVisor`: Size `(3.6, 0.7, 0.4)`, Pos `(0, 2.3, -1.8)`, Material `Glass`, Transparency `0.45`
- `RollHoop`: Size `(3.2, 1.2, 0.4)`, Pos `(0, 2.6, 1.8)`, Material `Metal`, Tubular safety bar
- `NitroThrusterL/R`: Size `(0.7, 0.7, 1.4)`, Pos `(±1.3, 1.2, 5.6)`, Material `Neon`, Cyan thruster cone
- `WheelFL/FR`: Size `(1.1, 2.4, 2.4)`, Pos `(±2.6, 1.2, -3.8)`, Cylinder, Motor6D steer/spin
- `WheelRL/RR`: Size `(1.3, 2.6, 2.6)`, Pos `(±2.7, 1.3, 3.8)`, Cylinder, Motor6D spin

---

## 4. 1 Grand Lobby + 5 Racing Tracks Architecture & Blueprints

### 4.1 Lobby: Grand Horizon Festival Paddock (`map-00-lobby`, 600×600 Studs)
- **Place Category:** `Place Utama` (Lobby Place).
- **Core Facilities:**
  1. **Spawn Plaza & Welcome Stage:** Central circular deck at `(0, 4, 0)` with welcoming banners and leaderboard boards.
  2. **10-Car Rotating Turntable Showroom:** 10 pedestals displaying the full open-top lineup with interactive info prompts.
  3. **Customization Tuning Bay:** Paint booth, neon underglow selector, drift smoke particle swapper, and horn sound test.
  4. **Free-Roam Drift Skidpad (200×200 studs):** Dedicated wet tarmac zone with donut pillars and figure-8 markers for players to test drift feel and sensitivity without matchmaking pressure.
  5. **4 Matchmaking Departure Gates:** Teleport portals with countdown timers:
     - Gate 1: Casual Cup (Alpine + Lava + Ice)
     - Gate 2: Pro GP (All 5 maps, competitive rules)
     - Gate 3: Single Map Voting
     - Gate 4: Knockout Elimination (30s countdown timer)
  6. **Onboarding NPC ("Coach Raka"):** Attachment-parented ProximityPrompt offering interactive tutorial "Lap Nol".

### 4.2 5 Circuit Arenas (`Subplace`) Overview & Shortcut Matrix

```
[Start Line] ────► [Turn 1: Chicane] ────► [Sector 2: Hazard Area]
     ▲                                                │
     │                                                ▼
[Final Straight] ◄── [Sector 3: Apex Hairpin] ◄── [Shortcut Split]
                            ▲                          │
                            └──── (High-Risk Line) ────┘
```

| Map ID | Circuit Name & Biome | Lap Length / Ideal Time | Key Dynamic Hazards | Shortcut 1 (High-Risk / High-Reward) | Shortcut 2 (Technical Line) |
|---|---|:---:|---|---|---|
| `map-01` | **Puncak Awan & Jurang Pinus** (Alpine Mountain Pass) | 2,800 studs / 1m 24s | Falling boulders at Sector 2, sheer cliff edge drop-offs, wooden suspension bridge sway. | **Broken Bridge Nitro Gorge Leap:** 65-stud canyon gap across ruined bridge; requires active Nitro/Turbo (saves 4.2s). | **Hidden Waterfall Mist Tunnel:** Concealed entrance behind cascading waterfall at Turn 4 apex (saves 2.8s). |
| `map-02` | **Kaldera Magma & Pabrik Geothermal** (Volcanic Lava Citadel) | 3,100 studs / 1m 32s | Lava geyser eruptions, sinking basalt slabs, boiling slag channels. | **Geyser Updraft Sky-Ramp:** Timed thermal vent launches the car directly onto upper smelter catwalk (saves 4.8s). | **Cooling Slag Pipe Cut-Through:** Tight heat-shielded tube requiring a precise drift entry angle (saves 3.1s). |
| `map-03` | **Gletser Aurora & Danau Beku** (Frozen Glacier Circuit) | 2,950 studs / 1m 28s | Ultra-low friction mirror ice, falling stalactites, snowstorm blinding blizzards. | **Floating Iceberg Hopping Path:** 3 bouncing ice floes across freezing fjord; requires boost timing (saves 4.5s). | **Crystal Half-Pipe Wall-Ride:** High-banked aurora crystal ledge bypassing treacherous hairpin (saves 3.0s). |
| `map-04` | **Neon Cyber-Tollway & Pelabuhan Malam** (Cyberpunk Night City) | 3,300 studs / 1m 36s | Moving gantry cranes, shifting holographic chicane walls, rain-slick elevated asphalt. | **Holo-Billboard Rooftop Jump:** Ramp launching through a neon hologram onto elevated monorail deck (saves 3.9s). | **Subway Maintenance Service Tunnel:** Tight underground conduit opened by EMP/Nitro strike (saves 2.7s). |
| `map-05` | **Reruntuhan Kuil Zamrud & Rawa Kuno** (Ancient Jungle Ruins) | 3,450 studs / 1m 40s | Swinging stone pendulum axes, deep muddy bog pits (slows non-nitro cars), crumbling stairs. | **Overgrown Temple Roof Vine-Ramp:** Steep stone ramp over bog directly onto pyramid aqueduct (saves 4.6s). | **Sunken Serpent Idol Gate:** Timed stone serpent jaws snapping shut behind river rapids (saves 3.3s). |

---

## 5. Core Gameplay Systems & Mathematical Models

### 5.1 4-Wheel Raycast Suspension Physics (`PreSimulation`)
Instead of unstable constraint cylinders or default Roblox `VehicleSeat` torque, vehicle movement is solved with an authoritative raycast spring-damper suspension loop:

```
F_suspension = (k * x) + (c * v_suspension)
F_drive = Throttle * EngineForce * ForwardVector
F_lateral = -LateralVelocity * TireGrip * Mass * CounterSteerBonus
```

Where:
- $k$ (Spring Stiffness) = `32,000 N/m`
- $c$ (Damping Factor) = `2,800 N·s/m`
- $x$ (Compression) = `RestLength - (RayHitDistance - WheelRadius)`
- $v_{suspension}$ (Compression Velocity) = $(x_t - x_{t-1}) / \Delta t$
- Raycast executed downward from each wheel hub attachment (`HubFL/FR/RL/RR`) with length = `RestLength + WheelRadius + 0.5`.

### 5.2 3-Tier Drift-to-Nitro Mechanics & Formulas
Drift is engaged by pressing `Drift` (Space/Shift/Mobile Button) while turning at speeds $> 35\%$ of top speed:

1. **Slip Angle Calculation:**
   $$\theta_{slip} = \arctan\left(\frac{v_{local, x}}{|v_{local, z}|}\right)$$
   Optimal drift maintained between $18^\circ$ and $52^\circ$.
2. **Counter-Steer Bonus:**
   If $\text{sign}(\text{SteerInput}) \neq \text{sign}(v_{local, x})$, a counter-steer bonus multiplier is applied to drift accumulation rate:
   $$R_{charge} = 1.0 + 0.45 \times \left|\text{SteerInput}\right|$$
3. **3 Drift Stages:**
   - **Stage 1 (1.0s) · Blue Sparks:** Emits electric blue spark particles from rear hubs. Releasing awards `Mini-Turbo` (+15% top speed for 0.8s) and fills `+18%` Nitro gauge.
   - **Stage 2 (2.2s) · Orange Flame:** Wheel sparks turn into blazing orange exhaust flames. Releasing awards `Super-Turbo` (+25% top speed for 1.4s) and fills `+42%` Nitro gauge.
   - **Stage 3 (3.5s) · Purple-Gold Plasma:** High-voltage plasma arcs erupt with sonic hum. Releasing awards `Ultra-Turbo` (+38% top speed for 2.2s + aerodynamic shockwave) and fills `+80%` Nitro gauge.

### 5.3 Multi-Bar Nitro Chaining
The Nitro meter consists of **3 discrete segments (100 units each, 300 units max)**:
- **1 Segment · Boost (1.5s):** +20 studs/s forward thrust, cyan trail particles.
- **2 Segments · Overboost (2.8s):** +35 studs/s forward thrust, cyan-orange exhaust plume, camera FOV ramps from $70^\circ \to 84^\circ$.
- **3 Segments · Hyper-Sonic Rush (4.0s):** +55 studs/s supersonic rush, cyan-magenta afterburner, camera FOV ramps to $94^\circ$, radial speed lines, complete immunity to mud/snow slowdowns.

### 5.4 10 Mystery Skills & Position-Weighted Rubber-Banding Table
Floating holographic boxes respawn every 4.0s with scale-pop and particle burst.

```
Box Picked Up ──► Server Validates Timestamp ──► RNG Roll Weighted by Position
                                                 ├── 1st-2nd: Defense & Traps
                                                 ├── 3rd-5th: Mid-pack Attacks & Tow
                                                 └── 6th-8th: Overdrive Warp & Meteors
```

#### RNG Probability Distribution:
- **1st–2nd Place:** Aegis Holo-Shield (35%), Cryo Slick Trap (30%), Mirage Decoy Box (20%), Sonic Boom Horn (15%).
- **3rd–5th Place:** Plasma Homing Missile (30%), EMP Pulse Wave (25%), Grapple Tow Beam (20%), Aegis Holo-Shield (15%), Storm Magnet (10%).
- **6th–8th Place:** Overdrive Warp Thruster (35%), Magma Meteor Strike (25%), Plasma Homing Missile (20%), EMP Pulse Wave (10%), Storm Magnet (10%).

#### Complete 10 Skills Specification:
1. **Plasma Homing Missile:** Fires lock-on rocket targeting the car ahead. 1.8s audible HUD warning beep before impact. Can be blocked by Shield, destroyed by Sonic Horn, or out-maneuvered behind hard corners.
2. **Aegis Holo-Shield:** Translucent hexagonal bubble absorbing 1 incoming hit/hazard for 5.0s. If hit, detonates in a small forward burst (+15% speed for 0.8s).
3. **Cryo Slick Trap:** Drops 3 slippery cryogenic puddles behind vehicle. Running over causes a 1.1s tail spin and drops traction to 20%.
4. **EMP Pulse Wave:** 45-stud radial electromagnetic pulse. 1.0s expanding ring telegraph. Disables victims' active Nitro and siphons 30% Nitro bar.
5. **Grapple Tow Beam:** Fires magnetic energy tether locking onto a rival ahead (up to 60 studs). Pulls your car forward at +35% speed for 1.8s while dragging rival -10%.
6. **Sonic Boom Horn:** 360-degree acoustic blast. Shatters incoming missiles, blows away oil/cryo traps, and knocks flanking cars 25 studs outward.
7. **Magma Meteor Strike:** Summons a flaming meteor targeting 1st place. Displays a glowing red ground reticle for 1.5s before striking with a 20-stud blast. Counterable by driving out of the reticle or using Holo-Shield.
8. **Overdrive Warp Thruster:** Comeback golden turbine for lagging racers. Grants auto-steering spline navigation at +45% speed for 3.5s; racer is invincible and phases through opponents.
9. **Mirage Decoy Box:** Drops a glitched mystery item box (`⚠` glitch flicker). Victims hitting it suffer 0.9s spin-out and loss of 15% Nitro.
10. **Storm Magnet:** Creates an electrical vortex around vehicle for 6.0s that vacuums nearby track Nitro canisters and grants +20% slipstream suction behind any car within 80 studs.

---

## 6. Instant Auto-Recovery System ("Holo-Drone Rescue")

A common fatal flaw in arcade racers is cars getting wedged on guardrails, flipped upside-down, or lost in the abyss, forcing players to abandon the race. Apex Drift GP solves this with an instant, multi-stage recovery system.

```
[Detection Monitor (10 Hz)]
 ├── UpVector:Dot(Vector3.yAxis) < 0.25 for 0.85s (Kebalik)
 ├── BoundaryKillVolume / Lateral Spline Deviation > 80 studs (Jatuh / Out-of-Bounds)
 ├── Throttle > 0 & Speed < 3 studs/s for 2.0s & Wheels Ungrounded (Nyangkut)
 ├── Velocity:Dot(TrackTangent) < -0.5 for > 1.5s (Lawan Arah Warning / 3.5s Rescue)
 └── Manual Reset Button Pressed (Cooldowned)
           │
           ▼
[Execution (< 0.6s Downtime)]
 ├── Zero Linear & Angular Velocity
 ├── Holo-Drone Particle Beam VFX Spawns Above Vehicle
 ├── PivotTo(LastValidTrackNode.CFrame + Vector3.new(0, 3.5, 0))
 ├── CollisionGroup = "GhostRacer" (2.5s Invulnerability)
 └── Apply +25% Rolling Start Forward Impulse (Instant Racing Pace)
```

### 6.1 The 4 Automatic Triggers + 1 Manual Reset
1. **Capsized / Flipped (`Kebalik`):** `ChassisBase.CFrame.UpVector:Dot(Vector3.yAxis) < 0.25` continuously for `0.85s`.
2. **Out-of-Bounds (`Keluar Jalur / Jurang`):** Contact with any part tagged `BoundaryKillVolume` or lateral deviation $> 80\text{ studs}$ from the nearest track centerline spline node.
3. **High-Center / Wall-Wedged (`Nyangkut`):** Throttle input held $> 0$ for `2.0s` continuously while `AssemblyLinearVelocity.Magnitude < 3.0 studs/s` and zero wheels report ground contact.
4. **Wrong-Way Driving (`Lawan Arah`):** When linear velocity satisfies $\vec{v} \cdot \vec{t}_{\text{track}} < -0.5$ for $> 1.5s$, a pulsing red warning arrow (`⚠ PUTAR BALIK!`) appears on screen. If uncorrected after `3.5s`, the auto-recovery fires to reorient the car forward.
5. **Manual Reset (`Tombol Darurat`):** PC `[R]` key or Mobile screen reset button. Debounced with a 10s cooldown to prevent exploit abuse.

### 6.2 Seamless Recovery Execution
- **Zero Velocity:** Eliminates catastrophic residual physics impulses.
- **Node Re-alignment:** Teleports vehicle to the last validated spline checkpoint node $+ 3.5\text{ studs}$ elevation, perfectly aligned with the forward track tangent.
- **Ghost Invulnerability (2.5s):** Assigned to `CollisionGroup = "GhostRacer"`, enabling the car to phase through rivals, hazards, and missiles while shimmering with a cyan holographic ForceField.
- **Rolling Start Boost (+25%):** Applies an instantaneous forward impulse ($0.25 \times \text{TopSpeed}$) so the player instantly re-enters the race flow rather than stalling at 0 km/h.
- **Camera State Guarantee:** Chase camera remains smoothly attached without snapping, and `CameraType` is guaranteed never locked.

---

## 7. Cross-Platform Input & UI Architecture (`game_dev.md` Compliance)

### 7.1 Mobile-First Radial Arc HUD
In strict accordance with `game_dev.md` Rule 22–26:
- **Zero Pixel Offsets:** Every `Size` and `Position` property is defined 100% in `Scale` (e.g. `UDim2.new(0.14, 0, 0.14, 0)`).
- **Aspect Ratio Locking:** Every button and gauge contains a `UIAspectRatioConstraint` (AspectType = FitOutside/ScaleWithParentSize) preventing squashed circles on phones.
- **Text Scaling:** All labels use `TextScaled = true`.
- **Radial Arc Geometry (Bottom-Right):**
  - Anchor button: `DRIFT` (Large circular button at `{0.82, 0}, {0.72, 0}`).
  - Companion button: `NITRO` (Flame icon at `{0.70, 0}, {0.62, 0}`).
  - Companion button: `SKILL` (Item slot icon at `{0.84, 0}, {0.52, 0}`).
  - Safety button: `RESET` (Top right corner `{0.92, 0}, {0.05, 0}`).
- **Auto-Accelerate Mode:** On mobile touch devices, Auto-Accelerate is enabled by default. The player's left thumb steers while the right thumb controls Drift and Nitro/Skills. Holding the `BRAKE` button overrides acceleration.
- **3 Mobile Steering Options (Toggleable in Settings):**
  1. *Touch Split:* Left half of screen divided into Left and Right touch zones.
  2. *Dynamic Virtual Thumbstick:* Spawns under thumb touch point.
  3. *Tilt / Gyroscope:* Uses device accelerometer for intuitive kart-style tilting.

### 7.2 PC & Gamepad Mapping Matrix

| Action | PC Keyboard & Mouse | Gamepad / Console | Mobile Touch Screen |
|---|---|---|---|
| **Steering** | `A` / `D` or `Left` / `Right` Arrows | Left Thumbstick X-Axis | Touch Buttons / Dynamic Stick / Tilt |
| **Throttle / Gas** | `W` or `Up` Arrow | Right Trigger (`R2`) | Auto-Accelerate (Default) or Gas Pedal |
| **Brake / Reverse** | `S` or `Down` Arrow | Left Trigger (`L2`) | Hold `BRAKE` Button |
| **Drift-Hop / Slide** | `Space` or `Left Shift` | Right Bumper (`R1`) | Radial Arc `DRIFT` Button |
| **Nitro Boost** | `Q` or Mouse Right-Click | Button `X` / Square | Radial Arc `NITRO` Flame Button |
| **Use Mystery Skill** | `E` or Mouse Left-Click | Button `A` / Cross | Radial Arc `SKILL` Slot Button |
| **Rearview Camera** | `C` or Mouse Middle-Click | Right Thumbstick Click (`R3`) | Top Screen `MIRROR` Icon |
| **Quick Auto-Recovery** | `R` Key | Button `Y` / Triangle | Top-Right `RESET` Emergency Button |

---

## 8. Modular Luau Codebase Architecture (`projects/apex-drift-gp/src/`)

### 8.1 Module Dependency Graph

```
ReplicatedStorage.ApexDrift
 ├── shared.CarConfig (ModuleScript) [Data Types, 10 Cars, 10 Skills, 5 Tracks, Ranks]
 └── shared.CarModelBuilder (ModuleScript) [Procedural 3D Model Generator -> ServerStorage]

StarterPlayerScripts.ApexClient
 └── client.RaycastVehicleController (LocalScript / ModuleScript)
      ├── 4-Wheel Raycast Suspension Engine (PreSimulation)
      ├── 3-Tier Drift Physics & Counter-Steer Math
      ├── Multi-Bar Nitro Chain Controller
      ├── Mobile Radial Arc Input & Auto-Gas
      ├── Driver Avatar Motor6D Lean Controller
      └── Spring Chase Camera (Scriptable -> Custom Fallback)

ServerScriptService.ApexServer
 └── server.RaceAndRecoveryService (Script / ModuleScript)
      ├── Spline Checkpoint Tracking & Lap Progression
      ├── Mystery Skill Box Spawner & Weighted RNG (Rubber-banding)
      ├── Timestamp-Validated Skill Execution & Combat Arbiter
      └── Holo-Drone Instant Auto-Recovery Monitor (Flip, Void, Stuck, Wrong-Way)
```

### 8.2 Production Luau Modules Specifications

#### Module 1: `shared/CarConfig.luau`
- `--!strict` enabled.
- Exports comprehensive table types:
  - `type StatRange = { topSpeed: number, accel: number, handling: number, driftGrip: number, nitroBoost: number, weight: number }`
  - `type CarDefinition = { id: string, name: string, bodyStyle: string, tier: number, price: number, unlockRank: number, stats: StatRange, passiveTrait: { id: string, name: string, desc: string, bonus: number } }`
  - `type SkillDefinition = { id: string, name: string, category: "Attack" | "Defense" | "Buff" | "Trap", duration: number, cooldown: number, telegraphSec: number, vfxType: string, counterplay: string }`
  - `type TrackDefinition = { id: string, name: string, biome: string, laps: number, lengthStuds: number, shortcuts: { name: string, req: string, timeSaved: number, risk: string }[] }`
  - `type RankDefinition = { rank: number, title: string, reqXP: number, rewardCoins: number }`

#### Module 2: `shared/CarModelBuilder.luau`
- `--!strict` enabled.
- Populates `ServerStorage.CarTemplates` with all 10 open-top vehicles.
- Constructs `ChassisBase` as PrimaryPart, sets custom physical properties (Density = 1.2, Friction = 0.5, Elasticity = 0.1).
- Sets up `DriverSeat` (VehicleSeat, MaxSpeed = 0, Steer = 0, Throttle = 0, disabled default vehicle scripts).
- Adds `Attachment`-parented `ProximityPrompt` on driver seat for seamless mounting in Lobby.
- Configures `Motor6D` joints for `SteeringWheel`, `SteerJointFL`, `SteerJointFR`, `SpinJointRL`, `SpinJointRR`.
- Adds `Attachment` points for wheel suspension raycasts (`HubFL`, `HubFR`, `HubRL`, `HubRR`).
- Sets all 4 wheel meshes/parts to `CanCollide = false` to guarantee pure raycast suspension dynamics.

#### Module 3: `client/RaycastVehicleController.luau`
- `--!strict` enabled.
- Connects to `RunService.PreSimulation` for stable, physics-rate suspension simulation.
- Raycasts downwards with `RaycastParams` ignoring current car and local player.
- Computes spring-damper reaction forces: $F = k \cdot x + c \cdot v$.
- Applies forces to `ChassisBase` using `VectorForce` or `ApplyForceAtPosition`.
- Detects drift initiation, evaluates counter-steer angle, tracks spark accumulation, and emits sound/particle stage changes.
- Manages 3-bar Nitro consumption, trail particles, and dynamic FOV tweening ($70^\circ \to 84^\circ \to 94^\circ$).
- Listens to `ContextActionService` and touch inputs; manages Auto-Accelerate and radial arc buttons.
- Procedurally animates driver avatar's `Waist` and `Neck` joints:
  - Leans body inward into the turn: `Waist.C0 = BaseWaistC0 * CFrame.Angles(0, 0, -slipAngle * 0.45)`.
  - Turns head toward track apex: `Neck.C0 = BaseNeckC0 * CFrame.Angles(0, steerInput * 0.35, 0)`.
- Updates `CameraType.Scriptable` chase camera; automatically restores to `CameraType.Custom` on vehicle exit (`game_dev.md` compliance).

#### Module 4: `server/RaceAndRecoveryService.luau`
- `--!strict` enabled.
- Server-authoritative lap and checkpoint tracking along track spline nodes.
- Mystery Skill Box lifecycle: spawns floating boxes, handles player touch, generates weighted RNG based on racer rank, and manages 4.0s respawn timer.
- Anti-exploit skill validation: validates server timestamps (`time()`) to enforce cooldowns and prevent rapid firing (`game_dev.md` Rule 53).
- Holo-Drone Auto-Recovery Monitor:
  - Throttled loop (10 Hz) scanning active racer vehicles.
  - Checks 4 automatic triggers: Flip (<0.25 up-vector for 0.85s), Void/BoundaryKillVolume, Stuck (<3 studs/s for 2.0s with throttle), Wrong-Way (< -0.5 dot for 3.5s).
  - Teleports vehicle to `LastValidTrackNode.CFrame + Vector3.new(0, 3.5, 0)` aligned to track tangent.
  - Assigns `CollisionGroup = "GhostRacer"` for 2.5s and applies +25% rolling start boost.

---

## 9. Generator Tooling Architecture (`car-parts.json` & `render-racing-assets.mjs`)

Following the proven architecture from `projects/peternakan-tycoon/tools/render-ranch-assets.mjs`, all visual assets must be deterministically rendered via Node.js:

### 9.1 Data Source: `projects/apex-drift-gp/data/car-parts.json`
- Stores exact stud dimensions, local coordinate offsets, RGB color tuples, materials, and Motor6D joints for all 10 open-top cars.
- Guarantees 100% parity between what is drawn on the SVG model sheets and what is constructed by `CarModelBuilder.luau` in Roblox Studio.

### 9.2 Rendering Script: `projects/apex-drift-gp/tools/render-racing-assets.mjs`
- **Output Directory:** `workspace/2026-10-24_apex-drift-gp/assets/`.
- **Renders 18 Canonical SVG Files:**
  1. `car-01-solaris.svg` through `car-10-hyperion.svg` (10 3D oblique/isometric model sheets showing Front View, Side Profile, and 3D Isometric View with open cockpit, driver seat, steering wheel, roll-bar, and thrusters).
  2. `lineup-cars-1-5.svg` and `lineup-cars-6-10.svg` (Scale comparison lineups).
  3. `map-00-lobby.svg` (Grand Horizon Festival Paddock CAD blueprint).
  4. `map-01-mountain.svg` through `map-05-jungle.svg` (5 racing circuit blueprints with track spline, elevation profile, item box rows, hazard zones, and highlighted **Shortcut Routes / Jalan Pintas**).
- **Projection Engine:** Cabinet oblique 3D projection (`DEPTH = 0.52`, `ANGLE = Math.PI / 6`) with face-normal lighting and painter's depth-sorting algorithm.

---

## 10. Compliance Audit against `GEMINI.md` and `game_dev.md`

| Requirement / Rule | Verification in Architecture Design | Compliance Status |
|---|---|:---:|
| **Rule 22: UI Scale Only** | All HUD frames, speedometer gauges, and buttons use pure `Scale` (`UDim2.new(sx, 0, sy, 0)`), zero pixel offsets. | **PASS** |
| **Rule 24: TextScaled = true** | All lap counters, position indicators, speedometers, and warning banners enable `TextScaled = true`. | **PASS** |
| **Rule 25: UIAspectRatioConstraint** | All circular buttons (`DRIFT`, `NITRO`, `SKILL`, `RESET`) contain `UIAspectRatioConstraint` (ratio 1.0). | **PASS** |
| **Rule 26: No Script-Generated UI** | Main game HUD and menu interfaces are designed for physical placement in `StarterGui`; script acts purely as Controller. | **PASS** |
| **Rule 38: Attachment-Parented Prompts** | Car entry prompts are parented inside `SeatAttachment` on `DriverSeat` to prevent large-part camera culling. | **PASS** |
| **Rule 43: No Exit Traps** | All modal dialogs (Garage, Tuning, Settings, Track Voting) feature prominent 'X' exit buttons. | **PASS** |
| **Rule 45: Camera & Character Recovery** | On car exit or race end, script restores `Camera.CameraType = Custom` and re-enables Humanoid movement. | **PASS** |
| **Rule 51: Server Authority** | Checkpoint progression, lap counts, skill inventory, and physics recovery are authoritatively validated by the server. | **PASS** |
| **Rule 53: Timestamp Cooldowns** | Skill box cooldowns use server timestamps (`time()`) rather than vulnerable `task.wait()`. | **PASS** |
| **Rule 54: WaitForChild with Timeout** | All dynamic UI and template queries specify safe timeouts (`WaitForChild("...", 5)`). | **PASS** |
| **Anti-Lag Scaled Search** | No rapid `workspace:GetDescendants()` calls; relies on `CollectionService:GetTagged()` for checkpoints and hazards. | **PASS** |

---

## 11. Implementation Roadmap & Next Steps for Builder Agents

To execute the full build smoothly, downstream builder agents should execute the following phased plan:

1. **Phase 1 · Data & Tooling Setup:**
   - Author `projects/apex-drift-gp/data/car-parts.json` with all 10 car part definitions.
   - Build `projects/apex-drift-gp/tools/render-racing-assets.mjs` and execute it to generate all 18 SVGs into `workspace/2026-10-24_apex-drift-gp/assets/`.
2. **Phase 2 · Workspace Multi-Tab HTML Deliverables:**
   - Author `index.html` (GDD Utama, Core Loop, Drift-Nitro, Kotak Skill, Kontrol, Auto-Recovery).
   - Author `cars.html` (10 Cars Catalog, SVG Model Sheets, Stats, Collapsible Part Tables).
   - Author `tracks.html` (Lobby + 5 Circuit Blueprints, Hazard Mechanics, Shortcuts).
   - Author `codebase.html` (Roblox Technical Architecture, Raycast Math, Full Luau Source).
   - Register card in `workspace/workspace.json`.
3. **Phase 3 · Production Luau Modules:**
   - Implement `shared/CarConfig.luau` (`--!strict`).
   - Implement `shared/CarModelBuilder.luau` (`--!strict`).
   - Implement `client/RaycastVehicleController.luau` (`--!strict`).
   - Implement `server/RaceAndRecoveryService.luau` (`--!strict`).
4. **Phase 4 · Automated Verification & Testing:**
   - Execute verification suite validating JSON schemas, Luau module exports, SVG asset sizes, and HTML link integrity.
