# Apex Drift GP: Open-Top Rush — Authoritative Specification Survey

**Document Status**: Specification Survey Complete & Authoritative  
**Source Baseline**: `ORIGINAL_REQUEST.md` (2026-10-24T12:50:23Z), `AGENTS.md`, `GEMINI.md`, `role/game_dev.md`  
**Target Project**: `projects/apex-drift-gp/` & `workspace/2026-10-24_apex-drift-gp/`  
**Document Author**: Teamwork Preview Explorer (Specification Miner)

---

## 1. Executive Summary & Design Pillar Overview

**"Apex Drift GP: Open-Top Rush"** is a high-octane Roblox open-top arcade racing experience engineered for high-accessibility mobile play (HP UX First) and precision PC/gamepad competition. Racers drive distinct open-top convertibles, speedsters, roadsters, buggies, and open-cockpit formula cars where player avatars are visibly seated, actively steering and leaning into sharp drifts.

### Core Pillars
1. **Open-Cockpit Avatar Kinematics**: Every car is explicitly roofless (*tanpa atap*), with visible driver seats, interactive steering wheels, and procedural avatar leaning physics.
2. **Juicy 3-Tier Drift-to-Nitro Loop**: Drift hops trigger slip angle physics; holding slides and counter-steering near the apex charges Blue, Orange, and Purple-Gold sparks that refund raw Nitro into a 3-segment tank.
3. **Tactical Skill Play with Fair Counterplay**: 10 mystery skills with position-weighted rubberbanding, transparent audible/visual telegraphs, and skillful counterplay.
4. **Zero-Frustration Instant Recovery ("Holo-Drone Rescue")**: 4 automated triggers (flip, out-of-bounds, wedged, wrong-way) plus manual reset with <0.6s total downtime, 2.5s Ghost invulnerability, and +25% rolling start boost.
5. **Universal Ergonomics**: Scale-only responsive UI, mobile auto-throttle, radial touch layout, and 3 distinct mobile steering schemes.

---

## 2. Catalog of 10 Open-Top Cars

### 2.1 Vehicle Themes & Quantitative Performance Matrix

| # | Car ID / Name | Class / Theme | Top Speed (studs/s / km/h) | 0–100 km/h (s / studs/s²) | Handling (deg/s / grip) | Drift Charge (Mult / Slip Angle) | Nitro Tank (Units / Boost / Dur) | Mass (Weight / Air-Ctrl) | Passive Chassis Perk | Unlock / Price |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | `solaris_roadster` **Solaris Roadster MK-I** | Starter Balanced Roadster | 135 studs/s (136 km/h) | 3.4s (29.8 st/s²) | 68°/s (0.88 grip) | 1.00× (20°–48°) | 300 units (+22 st/s / 2.0s) | 1,150 kg (1.00× air) | **Slipstream Harmony**: +25% slipstream draft cone radius and +15% draft acceleration. | Starter (Free) / Rank 1 |
| 2 | `baja_dune_buggy` **Baja Dune Buggy X** | Off-Road Tubular Buggy | 130 studs/s (131 km/h) | 3.1s (32.7 st/s²) | 64°/s (0.92 grip) | 1.05× (22°–52°) | 280 units (+20 st/s / 2.2s) | 1,220 kg (1.25× air) | **Dune Master**: 100% immune to mud, sand, and water slowdowns; +15% suspension dampening. | 2,500 Coins / 50 Trophies / Rank 1 |
| 3 | `kyoto_touge_s2000` **Kyoto Touge S2000** | JDM Drift Roadster | 142 studs/s (143 km/h) | 3.2s (31.7 st/s²) | 74°/s (0.85 grip) | 1.25× (18°–50°) | 300 units (+24 st/s / 1.9s) | 1,080 kg (0.95× air) | **Apex Kinematics**: +25% faster Tier-2 and Tier-3 spark accumulation; +10% counter-steer bonus. | 6,000 Coins / 150 Trophies / Rank 2 |
| 4 | `valkyrie_classic_67` **Valkyrie Classic '67** | Retro Muscle Convertible | 148 studs/s (149 km/h) | 2.9s (35.0 st/s²) | 58°/s (0.78 grip) | 1.10× (24°–55°) | 340 units (+28 st/s / 2.4s) | 1,480 kg (0.70× air) | **V8 Heavy Momentum**: +35% collision mass; ramming rivals deflects them without user speed penalty. | 12,500 Coins / 300 Trophies / Rank 3 |
| 5 | `glacier_spike` **Glacier Spike Barchetta** | Twin-Fin Speedster | 146 studs/s (147 km/h) | 3.0s (33.8 st/s²) | 72°/s (0.94 grip) | 1.15× (18°–46°) | 300 units (+25 st/s / 2.0s) | 1,120 kg (1.05× air) | **Cryo Grip Blade**: 100% traction on mirror-ice surfaces; immune to Cryo Slick trap spin-outs. | 20,000 Coins / 500 Trophies / Rank 4 |
| 6 | `vulcan_forge` **Vulcan Forge Track-Day** | Ultra-Light Exo-Chassis | 152 studs/s (153 km/h) | 2.6s (39.0 st/s²) | 82°/s (0.96 grip) | 1.10× (16°–44°) | 260 units (+26 st/s / 1.7s) | 880 kg (1.40× air) | **Featherweight Agility**: Instant steering transitions; +20% jump distance and air-pitch authority. | 32,000 Coins / 800 Trophies / Rank 5 |
| 7 | `cyberpunk_neon_spider` **Cyberpunk Neon Spider** | Futuristic Open Cruiser | 155 studs/s (156 km/h) | 2.8s (36.2 st/s²) | 70°/s (0.86 grip) | 1.20× (20°–50°) | 320 units (+30 st/s / 2.1s) | 1,260 kg (0.90× air) | **Neon Overcharge**: Spending 1 full Nitro segment triggers a 3-second energy shield absorbing 1 projectile. | 48,000 Coins / 1,200 Trophies / Rank 6 |
| 8 | `jungle_viper` **Jungle Viper Ralley-Raid** | Safari Armored Open 4x4 | 150 studs/s (151 km/h) | 2.9s (35.0 st/s²) | 66°/s (0.95 grip) | 1.05× (22°–52°) | 300 units (+26 st/s / 2.3s) | 1,420 kg (1.10× air) | **Ravage Battering**: Ramming track hazards (boulders/stalactites) smashes them with 0 km/h deceleration. | 68,000 Coins / 1,800 Trophies / Rank 7 |
| 9 | `aero_formula_zero` **Aero Formula Zero** | Open-Wheel Single-Seater | 164 studs/s (165 km/h) | 2.3s (44.1 st/s²) | 86°/s (0.99 grip) | 0.95× (14°–38°) | 280 units (+32 st/s / 1.6s) | 920 kg (1.15× air) | **Ground-Effect Downforce**: Lateral grip scales with speed; at >140 studs/s, sharp grip turns lose 0 speed. | 95,000 Coins / 2,500 Trophies / Rank 8 |
| 10 | `hyperion_astral` **Hyperion Astral Speedster** | Mythic Twin-Turbine Barchetta | 170 studs/s (171 km/h) | 2.1s (48.3 st/s²) | 78°/s (0.92 grip) | 1.35× (16°–48°) | 360 units (+36 st/s / 2.5s) | 1,180 kg (1.20× air) | **Astral Warp Core**: Hyper-Sonic Rush duration +35%; initial boost burst emits an EMP clearing incoming missiles. | 150,000 Coins / 4,000 Trophies / Rank 10 |

---

### 2.2 Standard 15–22 Part Roblox 3D Breakdown Per Vehicle

Every vehicle model in `ServerStorage.CarTemplates` is constructed with precise spatial coordinates, materials, and Motor6D animation groups.

#### Master Part Structure Checklist
1. `ChassisBase` (Root BasePart, CollisionGroup = "VehicleChassis", anchored false, mass center)
2. `FrontBumper` (Aerodynamic splitter or heavy steel brush guard)
3. `HoodSlope` (Sloped engine cowling)
4. `SidePodL` (Left aerodynamic intake / side sill)
5. `SidePodR` (Right aerodynamic intake / side sill)
6. `RearDeck` (Rear engine bay deck / trunk shelf)
7. `SpoilerWing` (Rear downforce wing or ducktail spoiler)
8. `CockpitTub` (Open interior cockpit cavity with footwell)
9. `RollHoop` / `RollCage` (Exposed roll-bar or tubular safety cage directly behind driver)
10. `WindshieldVisor` (Low-profile tinted aerodynamic wind deflector, no roof)
11. `DriverSeat` (VehicleSeat, Local Position `[0, 1.25, 0.3]`, Faces `-Z`, enables avatar driving)
12. `SteeringWheel` (Steering column part attached via Motor6D `SteerJoint` to `ChassisBase`)
13. `NitroThrusterL` (Left rear exhaust nozzle with particle emitter attachment)
14. `NitroThrusterR` (Right rear exhaust nozzle with particle emitter attachment)
15. `WheelFL` (Front-Left wheel cylinder attached via Motor6D/Spring `SuspensionFL`)
16. `WheelFR` (Front-Right wheel cylinder attached via Motor6D/Spring `SuspensionFR`)
17. `WheelRL` (Rear-Left wheel cylinder attached via Motor6D/Spring `SuspensionRL`)
18. `WheelRR` (Rear-Right wheel cylinder attached via Motor6D/Spring `SuspensionRR`)
19. `HeadlightL` (Left LED / projector beam part with Spotlight)
20. `HeadlightR` (Right LED / projector beam part with Spotlight)
21. `TaillightBar` (Rear neon horizontal brake/running light)
22. `UnderglowNeon` (Under-chassis ground glow strip with PointLight)

#### Exact Part Coordinates & Properties (Exemplar: `solaris_roadster`)
- **Coordinate Convention**: Origin `(0, 0, 0)` is at ground contact level below the chassis center. Vehicle faces `-Z` (Roblox `LookVector`).
```json
[
  { "name": "ChassisBase", "group": "root", "size": [4.8, 1.0, 9.4], "pos": [0, 1.1, 0], "rot": [0, 0, 0], "mat": "Metal", "color": [40, 44, 52] },
  { "name": "FrontBumper", "group": "body", "size": [5.0, 0.7, 1.8], "pos": [0, 0.85, -5.2], "rot": [4, 0, 0], "mat": "SmoothPlastic", "color": [245, 158, 11] },
  { "name": "HoodSlope", "group": "body", "size": [4.4, 0.8, 3.8], "pos": [0, 1.5, -2.6], "rot": [6, 0, 0], "mat": "SmoothPlastic", "color": [245, 158, 11] },
  { "name": "SidePodL", "group": "body", "size": [0.8, 0.9, 5.0], "pos": [-2.2, 1.1, 0.2], "rot": [0, 0, 0], "mat": "SmoothPlastic", "color": [217, 119, 6] },
  { "name": "SidePodR", "group": "body", "size": [0.8, 0.9, 5.0], "pos": [2.2, 1.1, 0.2], "rot": [0, 0, 0], "mat": "SmoothPlastic", "color": [217, 119, 6] },
  { "name": "RearDeck", "group": "body", "size": [4.6, 1.1, 3.4], "pos": [0, 1.65, 3.2], "rot": [-3, 0, 0], "mat": "SmoothPlastic", "color": [245, 158, 11] },
  { "name": "SpoilerWing", "group": "aero", "size": [5.2, 0.25, 1.2], "pos": [0, 2.7, 4.6], "rot": [-6, 0, 0], "mat": "SmoothPlastic", "color": [30, 41, 59] },
  { "name": "CockpitTub", "group": "interior", "size": [3.6, 0.7, 3.6], "pos": [0, 1.1, 0.3], "rot": [0, 0, 0], "mat": "SmoothPlastic", "color": [15, 23, 42] },
  { "name": "RollHoop", "group": "safety", "size": [3.4, 1.4, 0.4], "pos": [0, 2.3, 1.9], "rot": [8, 0, 0], "mat": "Metal", "color": [226, 232, 240] },
  { "name": "WindshieldVisor", "group": "glass", "size": [3.8, 0.9, 0.2], "pos": [0, 2.1, -0.9], "rot": [-26, 0, 0], "mat": "Glass", "color": [186, 230, 253] },
  { "name": "DriverSeat", "group": "seat", "size": [2.0, 0.5, 2.0], "pos": [0, 1.2, 0.4], "rot": [0, 0, 0], "mat": "SmoothPlastic", "color": [30, 41, 59] },
  { "name": "SteeringWheel", "group": "steering", "size": [1.1, 1.1, 0.25], "pos": [0, 1.85, -0.45], "rot": [-24, 0, 0], "mat": "SmoothPlastic", "color": [15, 23, 42] },
  { "name": "NitroThrusterL", "group": "vfx", "size": [0.6, 0.6, 1.2], "pos": [-1.4, 1.2, 4.9], "rot": [0, 0, 0], "mat": "Metal", "color": [100, 116, 139] },
  { "name": "NitroThrusterR", "group": "vfx", "size": [0.6, 0.6, 1.2], "pos": [1.4, 1.2, 4.9], "rot": [0, 0, 0], "mat": "Metal", "color": [100, 116, 139] },
  { "name": "WheelFL", "group": "wheel", "size": [1.1, 2.4, 2.4], "pos": [-2.45, 1.2, -3.2], "rot": [0, 0, 90], "mat": "SmoothPlastic", "color": [15, 23, 42] },
  { "name": "WheelFR", "group": "wheel", "size": [1.1, 2.4, 2.4], "pos": [2.45, 1.2, -3.2], "rot": [0, 0, 90], "mat": "SmoothPlastic", "color": [15, 23, 42] },
  { "name": "WheelRL", "group": "wheel", "size": [1.3, 2.6, 2.6], "pos": [-2.5, 1.3, 3.1], "rot": [0, 0, 90], "mat": "SmoothPlastic", "color": [15, 23, 42] },
  { "name": "WheelRR", "group": "wheel", "size": [1.3, 2.6, 2.6], "pos": [2.5, 1.3, 3.1], "rot": [0, 0, 90], "mat": "SmoothPlastic", "color": [15, 23, 42] },
  { "name": "HeadlightL", "group": "lights", "size": [0.9, 0.35, 0.4], "pos": [-1.8, 1.2, -5.3], "rot": [0, -6, 0], "mat": "Neon", "color": [254, 240, 138] },
  { "name": "HeadlightR", "group": "lights", "size": [0.9, 0.35, 0.4], "pos": [1.8, 1.2, -5.3], "rot": [0, 6, 0], "mat": "Neon", "color": [254, 240, 138] },
  { "name": "TaillightBar", "group": "lights", "size": [4.0, 0.3, 0.25], "pos": [0, 1.6, 5.0], "rot": [0, 0, 0], "mat": "Neon", "color": [239, 68, 68] },
  { "name": "UnderglowNeon", "group": "lights", "size": [3.6, 0.1, 7.2], "pos": [0, 0.5, 0.2], "rot": [0, 0, 0], "mat": "Neon", "color": [245, 158, 11] }
]
```

---

## 3. World Architecture: 1 Grand Lobby + 5 Racing Maps

### 3.1 Grand Horizon Festival Paddock Lobby (`Place Utama`)
- **Dimensions**: 600×600 studs flat plaza bounded by decorative coastal cliffs, festival lights, and palm trees.
- **8 Core Zones & Functional Specifications**:
  1. **Spawn Plaza & Welcome Gateway (`(0, 2, 0)`)**: Golden truss archway with glowing "APEX DRIFT GP" marquee, player spawn points (16 slots), and welcome audio emitter.
  2. **Rotating 10-Car Showroom Turntables (`(0, 3, -120)`)**: 10 circular rotating pedestals ($R = 12$ studs, $\omega = 12^\circ$/s) displaying all 10 open-top models. ProximityPrompt on each car opens purchase/inspection modal.
  3. **Garage & Customization Tuning Bay (`(-180, 2, -80)`)**: 4 hydraulic lift ramps. Players drive onto pads to open real-time tuning menu: Livery/Color picker, Underglow neon selector, Wheel rims, Drift smoke particle picker, and Horn sound test.
  4. **Free-Roam Drift Practice Skidpad (`(150, 1, 150)`)**: 200×200 studs smooth asphalt skidpad with slalom cones, donut circle, and automatic live Drift Point HUD counter.
  5. **Matchmaking Gates & Track Voting Portals (`(0, 2, 160)`)**: 4 glowing holographic portal gates:
     - Gate 1: *Grand Prix Cup* (3-Track Championship, 1–8 Players)
     - Gate 2: *Quick Race* (Single Track Vote, 1–8 Players)
     - Gate 3: *Knockout Elimination* (Survival Mode, 4–8 Players)
     - Gate 4: *Time Trial Chamber* (Solo / Ghost Replay)
     - Features 15-second matchmaking countdown and interactive track voting billboard.
  6. **Hall of Champions Podium (`(-180, 4, 120)`)**: Elevated marble 1st-2nd-3rd podium featuring gold/silver/bronze statues of top weekly racers, with 3 digital billboard leaderboards (Global Trophies, Weekly Fastest Lap, Most Drift Points).
  7. **Trophy & Season Pass Emporium (`(180, 2, -80)`)**: Festival marquee staffed by NPC "Mba Maya", offering cosmetic spoilers, custom engine sounds, driver helmets, and trophy milestone rewards.
  8. **Coach Raka Driving Academy Pit (`(0, 2, 60)`)**: Interactive NPC "Coach Raka" offering the onboarding tutorial ("Lap Nol"), drift hop training, and practice licenses.

---

### 3.2 Detailed Track Blueprints & Hazards

#### Track 1: Alpine Mountain Pass (*Puncak Awan & Jurang Pinus*)
- **Theme**: High-elevation asphalt touge carving through pine forests, granite cliffs, wooden trestle bridges, and rushing mist.
- **Track Length & Laps**: 2,400 studs / lap · 3 Laps standard · Lap Record ~42.5s.
- **Hazards**:
  - *Granite Rockfall Zone (Turn 3)*: Dust telegraph warns for 1.2s before a 4-stud boulder falls onto the road; direct hits cause a 1.2s spin-out.
  - *Wet Cliffside Gravel (Outer Verge)*: Drifting too wide onto the gravel reduces lateral grip by 40%.
- **Item Boxes**: 4 rows of 4 boxes (Start Straight, Pine Bridge Entry, Mid-Hairpin Exit, Final Descent).
- **Boost Pads**: 8 orange acceleration strips (+30% speed for 1.2s).
- **2 Authoritative Shortcuts (Jalan Pintas)**:
  1. **Broken Bridge Nitro Gorge Leap**: At Turn 5, an abandoned wooden trestle is severed by a 65-stud chasm. Approaching with active Nitro or Tier-2/3 Super-Turbo clears the abyss onto an express downhill cliff ledge. Failing the leap plunges into the canyon, triggering instant Holo-Drone recovery.  
     *Requirement*: Nitro Boost / Super-Turbo at $\ge 120$ studs/s.  
     *Time Saved*: **4.2 seconds**.
  2. **Hidden Waterfall Mist Tunnel**: At Turn 4 outer apex, a cascading waterfall masks an opening into a narrow natural basalt tube. Requires entering at a sharp $30^\circ$ angle behind the mist sheet; cuts straight through the mountain core bypassing the outer hairpin chicane.  
     *Requirement*: Tight drift alignment; width 14 studs.  
     *Time Saved*: **2.8 seconds**.

#### Track 2: Volcanic Lava Citadel (*Kaldera Magma & Pabrik Geothermal*)
- **Theme**: Active volcanic caldera, industrial geothermal smelting plant, suspended basalt bridges over bubbling molten magma.
- **Track Length & Laps**: 2,600 studs / lap · 3 Laps standard · Lap Record ~46.0s.
- **Hazards**:
  - *Magma Geyser Eruptions (Sector 2)*: Thermal vents bubble and erupt vertical lava plumes every 4.0s; touching deals 1.5s car flip & spin.
  - *Sinking Basalt Slabs*: 4 road slabs over the lava sink 1.5 studs if driven over at speeds $<60$ studs/s.
- **Item Boxes**: 4 rows of 4 boxes (Turbine Exit, Basalt Causeway, Smelting Room Entry, Caldera Rim Straight).
- **Boost Pads**: 10 geothermal steam vents (+35% speed for 1.0s).
- **2 Authoritative Shortcuts (Jalan Pintas)**:
  1. **Geyser Updraft Sky-Ramp**: Beside the main lava lake, an intense geothermal steam vent pulses every 4.0s (indicated by a glowing orange ring). Hitting the vent launches the car 28 studs upward onto an elevated steel catwalk suspended over the smelting vats, bypassing 2 wide S-bends.  
     *Requirement*: Timing the vent eruption cycle; accurate landing alignment.  
     *Time Saved*: **4.8 seconds**.
  2. **Cooling Slag Heat-Pipe Cut-Through**: Directly after the turbine hall, a glowing cylindrical exhaust tube with heat grates opens on the inside apex. Requires high-speed drift entry into the 12-stud wide tube; exits onto the caldera bridge.  
     *Requirement*: High-precision drift angle $\ge 35^\circ$.  
     *Time Saved*: **3.1 seconds**.

#### Track 3: Frozen Glacier Circuit (*Gletser Aurora & Danau Beku*)
- **Theme**: Glacial canyon, mirror-ice lake, glowing aurora borealis skybox, crystalline ice caves, banked snow curves.
- **Track Length & Laps**: 2,500 studs / lap · 3 Laps standard · Lap Record ~44.5s.
- **Hazards**:
  - *Mirror-Ice Low-Friction Surface (Danau Beku)*: Reduces tire lateral grip by 45%; requires aggressive counter-steering to prevent uncontrolled spinning.
  - *Falling Stalactites (Ice Cavern)*: 5 sharp icicles drop with circular floor shadow telegraphs (1.0s warning).
- **Item Boxes**: 4 rows of 4 boxes (Aurora Straight, Cavern Mouth, Lake Crossing, Glacier Crest).
- **Boost Pads**: 9 cryo-blue acceleration pads (+28% speed for 1.5s).
- **2 Authoritative Shortcuts (Jalan Pintas)**:
  1. **Floating Iceberg Hopping Path**: Rather than navigating the long perimeter road around the frozen fjord, racers can cut across 3 floating ice floes in open water. Requires maintaining speed $>120$ studs/s and executing 2 micro-hops over freezing gaps.  
     *Requirement*: Speed $\ge 120$ studs/s + Hop button timing.  
     *Time Saved*: **4.5 seconds**.
  2. **Crystal Half-Pipe Wall-Ride**: In the ice cavern hairpin, a concave crystalline wall curves at $55^\circ$. Entering high on the wall allows centrifugal wall-riding, maintaining top speed and bypassing the deep outer snow bank.  
     *Requirement*: Approaching wall at $\ge 110$ studs/s; continuous steer into wall.  
     *Time Saved*: **3.0 seconds**.

#### Track 4: Cyberpunk Night Expressway (*Neon Cyber-Tollway & Pelabuhan Malam*)
- **Theme**: Rain-slicked elevated highways through a neon metropolis, container port docks, holographic billboards, underwater transparent tunnel.
- **Track Length & Laps**: 2,750 studs / lap · 3 Laps standard · Lap Record ~48.2s.
- **Hazards**:
  - *Hydroplaning Rain Puddles*: Standing water on the expressway induces 0.6s traction loss if hit at full speed without drifting.
  - *Moving Container Gantry Cranes*: Automated cranes swing shipping containers across the port chicane every 6.0s.
- **Item Boxes**: 5 rows of 4 boxes (Tollway Plaza, Cyber Tunnel Entry, Port Crane Chicane, Skybridge Crest, Neon Boulevard).
- **Boost Pads**: 12 neon-cyan acceleration strips (+32% speed for 1.2s).
- **2 Authoritative Shortcuts (Jalan Pintas)**:
  1. **Holo-Billboard Rooftop Jump**: At the expressway interchange, a maintenance ramp points directly through a flickering holographic advertisement ("APEX HYPERDRIVE"). Boosting through the billboard smashes onto an elevated disused monorail track running above the skyline, landing past Turn 7.  
     *Requirement*: Active Nitro or Super-Turbo boost.  
     *Time Saved*: **3.9 seconds**.
  2. **Subway Maintenance Service Tunnel**: An industrial maintenance gate on the tunnel wall flashes an amber warning beacon. Can be smashed open using EMP, Sonic Horn, or ramming with Active Nitro, routing through an underground subway service bay.  
     *Requirement*: Active Nitro ram or Sonic/EMP weapon blast.  
     *Time Saved*: **2.7 seconds**.

#### Track 5: Emerald Temple Ruins (*Reruntuhan Kuil Zamrud & Rawa Kuno*)
- **Theme**: Ancient overgrown jungle ruins, stepped mossy pyramids, swinging temple pendulums, swamp estuaries, and roaring river rapids.
- **Track Length & Laps**: 2,800 studs / lap · 3 Laps standard · Lap Record ~50.0s.
- **Hazards**:
  - *Deep Mud Swamp (Rawa Kuno)*: Thick mud slows unboosted vehicles by 60% (negated by Baja Dune Buggy or Jungle Viper perks, or active Nitro).
  - *Stone Temple Pendulums*: Giant stone blades swing back and forth across the inner temple corridor; hits cause a 1.4s spin-out.
- **Item Boxes**: 5 rows of 4 boxes (Canopy Approach, Stepped Pyramid Plaza, Temple Hall, Swamp Crossing, Stone Aqueduct).
- **Boost Pads**: 8 ancient jade glowing pads (+30% speed for 1.3s).
- **2 Authoritative Shortcuts (Jalan Pintas)**:
  1. **Overgrown Temple Roof Vine-Ramp**: Before the grand pyramid, thick twisted jungle vines form a steep ramp ascending the stone wall. Launching off the vine ramp catapults the vehicle completely over the mud swamp, landing directly on the elevated stone aqueduct.  
     *Requirement*: Speed $\ge 125$ studs/s or single Nitro boost.  
     *Time Saved*: **4.6 seconds**.
  2. **Sunken Serpent Idol Gate**: Behind a jungle cascade, the carved stone jaws of a giant serpent idol open and shut on a 3.0s cycle. Threading through the open jaws takes a direct underground passage through the tomb, bypassing a punishing $180^\circ$ mud hairpin.  
     *Requirement*: Timing the 3.0s jaw opening cycle; narrow 10-stud clearance.  
     *Time Saved*: **3.3 seconds**.

---

## 4. Core Gameplay Mechanics & Mathematical Formulations

### 4.1 3-Tier Drift-to-Nitro Kinematics
1. **Initiation**: Triggered by pressing `Drift` (`Space` / `LeftShift` / Mobile `DRIFT` button) while turning with vehicle speed $\ge 35\%$ of top speed.
   - Vehicle executes a vertical micro-hop ($V_y = +8.5$ studs/s for 0.15s).
   - Tire lateral grip is relaxed into a controlled slip model:
     $$\theta_{slip} = \arccos\left(\frac{\vec{V} \cdot \vec{F}_{look}}{|\vec{V}|}\right), \quad 18^\circ \le \theta_{slip} \le 52^\circ$$
2. **Counter-Steering Multiplier**:
   - When the player steers in the opposite direction of the drift slide (counter-steer), a dynamic charge multiplier is applied:
     $$M_{counter} = 1.0 + 0.45 \cdot \left(\frac{|\text{SteerInput}|}{\text{MaxSteer}}\right) \cdot \mathbb{I}(\text{Sign}(\text{Steer}) \neq \text{Sign}(\text{DriftDir}))$$
   - Effective drift accumulation rate: $\dot{Q}_{drift} = \text{BaseRate} \times M_{counter} \times \text{CarPerkMultiplier}$.
3. **3 Spark Stages & Turbo Release**:
   - **Tier 1 · Blue Sparks ($t \ge 1.0\text{s}$)**:
     - Visual: Electric cyan wheel sparks and tire squeal.
     - Release Reward: **Mini-Turbo** ($+15\%$ Top Speed for $0.8\text{s}$) + instant $+18\%$ (+54 units) Nitro Gauge.
   - **Tier 2 · Orange Flame ($t \ge 2.2\text{s}$)**:
     - Visual: Blazing orange exhaust flames and tire smoke plumes.
     - Release Reward: **Super-Turbo** ($+25\%$ Top Speed for $1.4\text{s}$) + instant $+42\%$ (+126 units) Nitro Gauge.
   - **Tier 3 · Purple-Gold Plasma ($t \ge 3.5\text{s}$)**:
     - Visual: Pulsing purple-gold lightning arcs, exhaust backfire crackle, and chassis vibration.
     - Release Reward: **Ultra-Turbo** ($+38\%$ Top Speed for $2.2\text{s}$) + instant $+80\%$ (+240 units) Nitro Gauge + radial wind shockwave pushing adjacent rivals.

4. **Multi-Bar 3-Segment Nitro Tank**:
   - Total Capacity: $300\text{ units}$ (3 discrete bars of $100\text{ units}$ each).
   - Modes:
     - **Single Boost (1 Bar / 100 units)**: $+20\%$ Top Speed for $2.0\text{s}$. Standard blue thruster flare.
     - **Overboost Chain (2 Bars / 200 units)**: Double-tap Nitro. $+32\%$ Top Speed for $3.8\text{s}$, violet plasma trail, $+30\%$ ramming mass.
     - **Hyper-Sonic Rush (3 Bars / 300 units)**: Full tank dump. $+48\%$ Top Speed for $5.5\text{s}$, cyan-magenta afterburner, dynamic camera FOV jump to $94^\circ$, warp speed lines, 100% immune to terrain drag (mud/sand/ice), destroys dynamic debris obstacles.

---

### 4.2 10 Mystery Skill Boxes (`Kotak Skill`) & Position-Weighted RNG

- **Respawn & Structure**: Polyhedral holographic floating boxes with rotating diamond core. Respawn after $4.0\text{s}$ with scale-bounce and sparkle VFX.
- **Inventory System**: 2-slot queue (Active Primary Slot + Reserve Slot).

#### Authoritative Skill Catalog
1. **Plasma Homing Missile**
   - *Behavior*: Locks onto the nearest rival ahead within $180\text{ studs}$. Emits a pulsing $1.8\text{s}$ audible lock-on warning tone to target before firing at $180\text{ studs/s}$. Hits cause a $1.2\text{s}$ spin-out.
   - *Counterplay*: Holo-Shield, dropping Cryo Slick / Decoy Box behind as an interceptor, or ducking behind track pillars.
2. **Aegis Holo-Shield**
   - *Behavior*: Envelopes vehicle in a hexagonal energy barrier for $5.0\text{s}$. Absorbs 1 incoming hazard/skill attack; when struck, barrier shatters and triggers an instant $+15\%$ mini-boost for $1.0\text{s}$.
   - *Counterplay*: EMP Pulse disables shields instantly; Magma Meteor center pierces shields.
3. **Cryo Slick Trap**
   - *Behavior*: Deploys a frozen cyan ice sheet onto the road surface lasting $12.0\text{s}$. Trailing cars that touch the patch suffer an instant $1.1\text{s}$ spin-out and reduced traction for $2.0\text{s}$.
   - *Counterplay*: Jump over trap, steer around, or use Glacier Barchetta chassis perk.
4. **EMP Pulse Wave**
   - *Behavior*: Charges for $1.0\text{s}$ with an expanding electric ground ring before unleashing a $45\text{-stud}$ spherical shockwave. Disables enemy active Nitro boosts and drains $30\%$ of their current Nitro bar.
   - *Counterplay*: Out-accelerate past the $45\text{-stud}$ radius during the $1.0\text{s}$ telegraph or activate Holo-Shield.
5. **Grapple Tow Beam**
   - *Behavior*: Fires a magnetic energy cable locking onto a target car within $60\text{ studs}$ ahead. Pulls the user forward at $+35\%$ speed for $1.8\text{s}$ while slowing the target by $10\%$.
   - *Counterplay*: Break line-of-sight around a sharp corner or deploy Cryo Slick / Decoy.
6. **Sonic Boom Horn**
   - *Behavior*: Emits a high-frequency $360^\circ$ acoustic shockwave in a $25\text{-stud}$ radius. Shatters incoming homing missiles, clears road obstacles, and knocks sideways adjacent rival cars.
   - *Counterplay*: Maintain spatial distance; avoid close side-by-side bumping.
7. **Magma Meteor Strike**
   - *Behavior*: Summons an orbital magma meteor targeting the current 1st-place leader. A glowing red reticle appears on the road beneath the leader for $1.5\text{s}$ before a volcanic pillar impacts (causes $1.5\text{s}$ flip/spin).
   - *Counterplay*: Swiftly veer outside the marked reticle circle or activate Holo-Shield.
8. **Overdrive Warp Thruster**
   - *Behavior*: Comeback super-thruster for trailing racers ($6\text{th}–8\text{th}$ place). Autopilot takes over steering along the track spline for $3.5\text{s}$ at $+45\%$ top speed with full hazard immunity.
   - *Counterplay*: None; rubber-banding equalizer to maintain competitive pack density.
9. **Mirage Decoy Box**
   - *Behavior*: Drops a replica Mystery Box with a subtle flickering yellow warning sign (`⚠`) and red glitch aura. Unsuspecting racers picking it up suffer a $0.9\text{s}$ spin-out.
   - *Counterplay*: Visual observation of glitch tell; memorizing authentic item box row coordinates.
10. **Storm Magnet**
    - *Behavior*: Generates an electromagnetic vortex for $6.0\text{s}$ that attracts loose track coins and nitro orbs within $35\text{ studs}$, and grants $+20\%$ slipstream draft bonus behind any car within $80\text{ studs}$.
    - *Counterplay*: Brake-check or evade to deny slipstream alignment.

#### Position-Weighted Probability Matrix (Rubber-Banding)

| Skill Name | 1st – 2nd Place | 3rd – 5th Place | 6th – 8th Place |
|---|---|---|---|
| **Aegis Holo-Shield** | **28%** | 15% | 4% |
| **Cryo Slick Trap** | **25%** | 14% | 3% |
| **Mirage Decoy Box** | **20%** | 12% | 2% |
| **Sonic Boom Horn** | **15%** | 10% | 5% |
| **Storm Magnet** | 5% | 10% | 10% |
| **EMP Pulse Wave** | 3% | **16%** | 10% |
| **Grapple Tow Beam** | 2% | **15%** | 12% |
| **Plasma Homing Missile** | 2% | **22%** | 12% |
| **Magma Meteor Strike** | 0% | 4% | **18%** |
| **Overdrive Warp Thruster** | 0% | 2% | **24%** |
| **Total** | **100%** | **100%** | **100%** |

---

### 4.3 Controls Architecture & Mobile HP UX First

#### UI Engineering Standards (Compliance with `game_dev.md` & `ui-gui-mastery`)
- **UDim2 Scale Sizing Only**: 0 pixel offsets across all interactive elements (`UDim2.new(scaleX, 0, scaleY, 0)`).
- **TextScaled = true**: Applied to all labels and buttons for automatic resolution scaling.
- **UIAspectRatioConstraint**: Implemented on all touch buttons, speedometers, and modals to prevent aspect distortion on mobile devices.
- **Zero Exit Traps**: Every menu features a clear close button (`'X'` or `'Tutup'`) with minimum $44\times 44$ pt touch target.

#### Mobile (HP) First Layout
- **Auto-Accelerate Toggle**: Enabled by default on mobile. Automatically drives forward at max throttle unless brake/reverse is pressed, allowing thumbs to focus on steering and tactical drift/nitro timing.
- **3 Selectable Steering Schemes**:
  1. *Touch Split-Buttons*: Left Arrow (`UDim2.new(0.04, 0, 0.72, 0)`, size `0.13, 0.13`) and Right Arrow (`UDim2.new(0.18, 0, 0.72, 0)`, size `0.13, 0.13`).
  2. *Dynamic Floating Thumbstick*: Appears anywhere in the lower-left screen quadrant (`X: 0.0–0.45, Y: 0.45–1.0`).
  3. *Tilt / Gyroscope*: Uses `UserInputService.DeviceGravityChanged` to translate physical phone tilt to steering angle $\pm 30^\circ$.
- **Radial Action Arc (Lower-Right Screen)**:
  - `DRIFT` Anchor Button: Largest circular button (`Size: 0.17, 0.17`, Pos: `(0.82, 0.72)`).
  - `NITRO` Flame Button: Medium circular button (`Size: 0.13, 0.13`, Pos: `(0.70, 0.65)`).
  - `SKILL` Slot Button: Medium circular button (`Size: 0.13, 0.13`, Pos: `(0.85, 0.52)`).
  - `RESCUE / RESET` Button: Safety button (`Size: 0.08, 0.08`, Pos: `(0.92, 0.18)`).
  - `REARVIEW` Button: Mirror toggle (`Size: 0.08, 0.08`, Pos: `(0.08, 0.18)`).

#### PC & Gamepad Control Mappings

| Action | PC Keyboard & Mouse | Gamepad / Console | Mobile Touch |
|---|---|---|---|
| **Throttle / Accelerate** | `W` / `Up Arrow` | `R2` (Right Trigger) | Auto-Gas (or Forward button) |
| **Brake / Reverse** | `S` / `Down Arrow` | `L2` (Left Trigger) | Brake Button (`(0.04, 0.56)`) |
| **Steer Left / Right** | `A` / `D` or `Left` / `Right` | Left Thumbstick | Split Touch / Dynamic Stick / Gyro |
| **Drift Hop & Slide** | `Space` / `Left Shift` | `R1` (Right Bumper) | `DRIFT` Button (Large Anchor) |
| **Activate Nitro Boost** | `Q` / `Right Mouse Click` | `A` Button (Cross) | `NITRO` Button |
| **Deploy Mystery Skill** | `E` / `Left Mouse Click` | `X` Button (Square) | `SKILL` Button |
| **Rearview Camera** | `C` / `Middle Mouse Click` | `R3` (Stick Click) | `REARVIEW` Button |
| **Holo-Drone Reset** | `R` Key | `Y` Button (Triangle) | `RESCUE` Button |

---

### 4.4 4-Wheel Raycast Suspension & Vehicle Kinematics

#### Mathematical Suspension Model
For each wheel $i \in \{\text{FL}, \text{FR}, \text{RL}, \text{RR}\}$:
$$\vec{O}_i = \text{Chassis.CFrame} \times \vec{P}_{local, i}$$
$$\text{Raycast}(\vec{O}_i, -\text{Chassis.CFrame.UpVector} \times L_{max})$$

When ground intersection occurs at distance $L_i$:
- Compression: $x_i = L_{rest} - L_i$ ($L_{rest} = 2.2\text{ studs}$, $L_{max} = 2.8\text{ studs}$).
- Damper compression velocity: $v_{comp, i} = (\vec{V}_{\text{hub}, i} \cdot \vec{U}_{\text{chassis}})$.
- Net normal spring force:
  $$F_{spring, i} = \max\left(0, k_{spring} \cdot x_i - c_{damper} \cdot v_{comp, i}\right)$$
  where $k_{spring} = 32,000\text{ N/stud}$, $c_{damper} = 2,800\text{ N}\cdot\text{s/stud}$.

#### Visual & Audio Juiciness
- **Wheel Compression & Steering Rotation**: Wheel models translate locally along $Y$ by $x_i$, rotate around pitch axis by $\omega = V_{forward} / R_{tire}$, and front wheels steer yaw $\pm 28^\circ$.
- **Driver Avatar Procedural Leaning**: Driver's `UpperTorso` and `Head` Motor6D joints lean into turns by $\theta = -\text{SteerInput} \times 16^\circ$.
- **Dynamic Camera FOV**: Spring-damped `Scriptable` chase camera:
  $$\text{TargetFOV} = 70^\circ + 14^\circ \cdot \left(\frac{V}{V_{max}}\right) + \Delta \text{FOV}_{nitro}$$
  ($\Delta \text{FOV}_{nitro} = +10^\circ$ on Hyper-Sonic Rush, reaching $94^\circ$).
- **Dynamic Audio Pitch**: Engine loop pitch is modulated from $0.85\times$ to $2.20\times$ based on normalized transmission RPM.

---

### 4.5 Instant Auto-Recovery System ("Holo-Drone Rescue")

#### 4 Automatic Triggers + 1 Manual Reset

| Trigger ID | Trigger Name | Exact Evaluation Condition | Detection Window | Recovery Action |
|---|---|---|---|---|
| **TR-01** | **Capsized / Flipped (`Kebalik`)** | `Chassis.CFrame.UpVector:Dot(Vector3.yAxis) < 0.25` or roof raycast contact | Continuous for `0.85s` | Instant Holo-Drone Rescue |
| **TR-02** | **Out-of-Bounds (`Keluar Jalur / Jurang`)** | Contact with `BoundaryKillVolume` OR distance to spline $D > 45\text{ studs}$ without ground contact | `0.40s` after ground loss | Instant Holo-Drone Rescue |
| **TR-03** | **Wedged / High-Centered (`Nyangkut`)** | Throttle active $>0.5$ while linear velocity $< 3.0\text{ studs/s}$ and 0 wheels grounded | Continuous for `2.0s` | Instant Holo-Drone Rescue |
| **TR-04** | **Wrong-Way Driving (`Lawan Arah`)** | `Velocity:Dot(TrackForwardVector) < -0.5` | Warning at `1.5s`, auto-reset at `3.5s` | Instant Holo-Drone Rescue |
| **TR-05** | **Manual Reset Button** | Player presses `R` (PC) or taps `RESCUE` (Mobile) | Immediate (cooldown 4.0s) | Instant Holo-Drone Rescue |

#### Execution Sequence (<0.6s Total Downtime)
1. **$t = 0.00\text{s}$ [Freeze & Zero]**: Linear and angular velocities are set to `Vector3.zero`. Input is briefly clamped.
2. **$t = 0.10\text{s}$ [Drone Beam VFX]**: A holographic blue drone laser beam projects from the sky onto the vehicle with a dissolve scanline shader.
3. **$t = 0.25\text{s}$ [Tangent Teleport]**: Vehicle `PivotTo` teleports to:
   $$\vec{P}_{spawn} = \text{LastValidTrackNode.Position} + \text{Vector3.new}(0, 3.5, 0)$$
   Oriented facing exactly forward along the track tangent vector:
   $$\text{CFrame.lookAt}(\vec{P}_{spawn}, \vec{P}_{spawn} + \vec{T}_{\text{spline}})$$
4. **$t = 0.35\text{s}$ [Touchdown & Beam Release]**: Wheels contact track surface; drone beam dissipates with a high-tech acoustic chirp.
5. **$t = 0.40\text{s}$ to $2.90\text{s}$ [2.5s Ghost Invulnerability]**:
   - `CollisionGroup = "GhostRacer"` (phases through all racers, immune to all missiles, shockwaves, and traps).
   - Visual: 30% transparency cyan ForceField shimmer.
6. **$t = 0.40\text{s}$ [Rolling Start Boost]**: Injects $+25\%$ base top speed instantly forward, eliminating standing-start vulnerability.
7. **Guaranteed Camera Continuity**: Chase camera smoothly re-anchors to vehicle; zero camera-lock bugs.

---

## 5. Extended Progression, Economy & Onboarding

### 5.1 4 Game Modes
1. **Grand Prix Cup**: 3 consecutive racing tracks with cumulative championship points ($15, 12, 10, 8, 6, 4, 2, 1$). Grand podium celebration in Lobby Hall of Champions.
2. **Quick Race**: Single track competition against 7 players or filled AI bots with customizable lap counts ($2, 3, 5\text{ laps}$).
3. **Time Trial & Ghost Replay**: Solo lap attack with precision telemetry recording, local personal best ghost, and global leaderboard replay download.
4. **Knockout Elimination**: Battle royale format where the last-place vehicle is eliminated every $30\text{ seconds}$ until only the champion remains.

### 5.2 10 Racer License Ranks & Economy

| Rank # | License Title | Trophy Requirement | Unlocks & Privileges |
|---|---|---|---|
| **1** | Novice Cadet | 0 Trophies | Solaris Roadster MK-I, Baja Dune Buggy X, Alpine Mountain Pass |
| **2** | Street Rookie | 100 Trophies | Kyoto Touge S2000, Custom Paint Shop, Volcanic Lava Citadel |
| **3** | Drift Specialist | 300 Trophies | Valkyrie Classic '67, Neon Underglow Customization |
| **4** | Apex Contender | 600 Trophies | Glacier Spike Barchetta, Frozen Glacier Circuit |
| **5** | Circuit Pro | 1,000 Trophies | Vulcan Forge Track-Day, Grand Prix Cup Mode |
| **6** | Horizon Master | 1,500 Trophies | Cyberpunk Neon Spider, Cyberpunk Night Expressway |
| **7** | Grand Prix Elite | 2,200 Trophies | Jungle Viper Ralley-Raid, Emerald Temple Ruins |
| **8** | Cyber Champion | 3,000 Trophies | Aero Formula Zero, Knockout Elimination Mode |
| **9** | Velocity Legend | 4,000 Trophies | Hyperion Astral Speedster, Astral Gold Livery |
| **10** | Apex Grandmaster | 5,500 Trophies | Mythic Crown Particle Trail, Hall of Champions Golden Plaque |

#### Garage Tuning Attributes (5 Tiers Each)
- **Top Speed**: Increases max forward velocity by $+3\text{ studs/s}$ per tier (Cost: 500 – 6,000 Coins).
- **Acceleration**: Increases motor drive torque by $+8\%$ per tier (Cost: 500 – 6,000 Coins).
- **Handling Grip**: Increases tire lateral friction coefficient by $+0.04$ per tier (Cost: 500 – 6,000 Coins).
- **Nitro Efficiency**: Increases drift spark accumulation rate by $+6\%$ per tier (Cost: 500 – 6,000 Coins).
- *Competitive Stock Equalizer Mode*: High-tier tournaments enforce baseline stock stats, isolating driver skill.

### 5.3 Onboarding Tutorial ("Lap Nol" with Coach Raka)
- **Step 1: Throttle & Braking**: Drive through 3 checkpoint arches on the Lobby Skidpad.
- **Step 2: Drift Hop & Mini-Turbo**: Initiate a drift around the center donut and release a Blue Mini-Turbo spark.
- **Step 3: Multi-Bar Nitro Boost**: Accumulate 2 full bars and fire an Overboost chain through the speed trap.
- **Step 4: Skill Pickup & Recovery Drill**: Pick up a practice Mystery Box, fire a Homing Missile at a drone target, and trigger a manual Holo-Drone reset. Completing awards 1,000 Coins and the Novice Cadet License.

---

## Features Discovered

| # | Category | Feature | Description | Inputs | Outputs | Error Behavior | Discovered Via |
|---|---|---|---|---|---|---|---|
| 1 | Vehicle Architecture | 10 Open-Top Cars | 10 distinct open-cockpit vehicles without roofs, with visible driver seat and animated steering wheel | Vehicle selection in Lobby or garage | 3D model template spawned in `ServerStorage.CarTemplates` | Fallback to `solaris_roadster` if requested ID invalid | `ORIGINAL_REQUEST.md` R2 |
| 2 | Vehicle Architecture | 15–22 Part Standardization | Standardized 3D Roblox BasePart breakdown with dimensions, local offsets, materials, and Motor6D joints | Procedural builder execution | Fully rigged vehicle hierarchy | Clamps part sizes to positive values | `ORIGINAL_REQUEST.md` R2 & `animal-parts.json` baseline |
| 3 | Core Gameplay | 3-Tier Drift Mechanics | Lateral slip angle calculation ($18^\circ–52^\circ$) with counter-steer bonus ($1.00\times–1.45\times$) | Steer input + Drift button press when speed $>35\%$ | Blue ($1.0\text{s}$), Orange ($2.2\text{s}$), Purple-Gold ($3.5\text{s}$) sparks | Over-rotation ($>55^\circ$) triggers spin-out | `ORIGINAL_REQUEST.md` R4.1 |
| 4 | Core Gameplay | Multi-Bar 3-Segment Nitro | 300-unit tank with single Boost ($100\text{u}$), Overboost ($200\text{u}$), and Hyper-Sonic Rush ($300\text{u}$) | Nitro button tap / double-tap | Forward acceleration impulse, speed trail VFX, FOV jump | Ignored if current segment $<100$ units | `ORIGINAL_REQUEST.md` R4.1 |
| 5 | Tactical Combat | 10 Mystery Skill Boxes | 10 distinct offensive, defensive, and mobility items with telegraphs and counterplay | Box collision overlap | Item stored in active/reserve inventory slot | Ignored if inventory full; box respawns in 4.0s | `ORIGINAL_REQUEST.md` R4.2 |
| 6 | Tactical Combat | Position-Weighted RNG | Rubberbanding probability table biasing shields/traps to leaders and warp/meteors to trailers | Vehicle race placement index (1–8) | Sampled skill ID from weighted table | Clamped to index 1–8 | `ORIGINAL_REQUEST.md` R4.2 |
| 7 | World Architecture | Grand Festival Paddock Lobby | 600×600 studs lobby place with 8 interactive functional zones | Player join / teleport | Physical 3D hub with matchmaking, garage, and skidpad | Re-anchors player if out of bounds | `ORIGINAL_REQUEST.md` R3 |
| 8 | World Architecture | 5 Themed Racing Tracks | Mountain, Lava, Ice, Cyber City, and Jungle circuits with dynamic hazards and boost pads | Map voting selection | Loaded circuit subplace with 3-lap race loop | Graceful fallback to Mountain map if vote tie | `ORIGINAL_REQUEST.md` R3 |
| 9 | World Architecture | 10 Authoritative Shortcuts | Exactly 2 detailed secret shortcuts per track with entrance criteria and time saved | High speed / Nitro / precise angle | 2.7s to 4.8s lap time reduction | Missed shortcut triggers Holo-Drone recovery | `ORIGINAL_REQUEST.md` R3 |
| 10 | Ergonomics & UX | Mobile HP UX First | Auto-gas default, radial thumb layout, split touch, dynamic stick, and gyro steering | Touch events / Device accelerometer | Responsive vehicle steering and throttle | Auto-gas disables if brake pressed | `ORIGINAL_REQUEST.md` R4.3 & `game_dev.md` |
| 11 | Physics & Kinematics | 4-Wheel Raycast Suspension | Spring-damper physics with compression travel, body roll, and dynamic camera FOV ($70^\circ–94^\circ$) | `RunService.PreSimulation` raycasts | Downforce, spring normal force, wheel mesh translation | Raycast miss treats wheel as ungrounded (free hang) | `ORIGINAL_REQUEST.md` R4.4 |
| 12 | Safety & Integrity | Instant Auto-Recovery | Holo-Drone rescue with 4 automatic triggers (flip, out-of-bounds, wedged, wrong-way) + 1 manual reset | Inverted UpVector, boundary contact, low velocity, wrong-way | Teleport to track tangent, 2.5s Ghost invulnerability, +25% boost | Recovery downtime bounded $<0.6\text{s}$ | `ORIGINAL_REQUEST.md` R4.5 |
| 13 | Progression & Social | Extended Progression | 4 game modes, 10 license ranks, garage stat tuning, and Coach Raka onboarding | Race completions, trophy earnings | License level-up, cosmetic liveries, leaderboard standing | Transaction validation wrapped in pcall | `ORIGINAL_REQUEST.md` R4.6 |

---

## Edge Cases

| # | Feature | Input | Observed Behavior |
|---|---|---|---|
| 1 | Auto-Recovery (TR-01) | Car flips upside down on roof on steep mountain bank | `UpVector:Dot(Vector3.yAxis) < 0.25` for $>0.85\text{s}$ triggers Holo-Drone; car is safely righted and placed on track tangent facing forward with 2.5s Ghost protection. |
| 2 | Auto-Recovery (TR-02) | Car misses Broken Bridge leap and falls into lava or canyon abyss | Collision with `BoundaryKillVolume` immediately executes rescue (<0.6s total time); prevents falling into infinity. |
| 3 | Auto-Recovery (TR-03) | Car is high-centered on a curb or stuck against a track barrier | Linear velocity $<3.0\text{ studs/s}$ for $>2.0\text{s}$ with throttle pressed detects wedged state; auto-teleports back onto center racing line. |
| 4 | Auto-Recovery (TR-04) | Player drives backward to troll oncoming racers | Warning banner `⚠ PUTAR BALIK!` pulses for $1.5\text{s}$. If reversed motion persists past $3.5\text{s}$, vehicle is automatically rotated $180^\circ$ and given a $+25\%$ forward boost. |
| 5 | Drift Spark Accumulation | Player holds drift while colliding into a concrete track wall | Wall collision immediately zeroes drift spark charge timer and cancels Mini-Turbo accumulation, preventing wall-grind exploit. |
| 6 | Mystery Skill Inventory | Player collects a Mystery Box while both primary and secondary slots are occupied | Contact does not consume or break the Mystery Box; existing items are preserved and box remains for trailing racers. |
| 7 | EMP Pulse vs Active Shield | Player with Aegis Holo-Shield is inside a rival's 45-stud EMP Pulse radius | EMP wave instantly shatters the Holo-Shield without draining Nitro; shield absorbs the primary EMP burst. |
| 8 | Hyper-Sonic Rush vs Mud | Vehicle enters Track 5 deep mud swamp while 3-bar Hyper-Sonic Rush is engaged | Terrain slowdown multiplier ($0.40\times$) is completely overridden; car cruises across mud at full boosted velocity ($+48\%$). |
| 9 | Mobile Device Orientation | Player rotates smartphone from landscape-left to landscape-right | `UIAspectRatioConstraint` preserves 1:1 circular button shapes; UI scales dynamically with zero pixel clipping. |
| 10 | Disconnect / Exit During Race | Player disconnects or leaves during active Ghost state | Server `PlayerRemoving` cleanup removes ghost ForceField, destroys vehicle clone, and frees server slot without memory leaks. |

---

*Survey Specification compiled in accordance with Teamwork Protocol and Roblox Game Dev Mandatory Standards.*
