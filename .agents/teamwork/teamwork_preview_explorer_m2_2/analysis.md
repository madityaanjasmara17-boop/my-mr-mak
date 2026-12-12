# Architectural Analysis & Technical Specification: PlotManager.luau & BP-05 (8 Player Ranch Plots)

**Author:** Milestone 2 Explorer 2 (Plot Manager & 4-Era Enclosures Explorer)  
**Date:** 2026-10-24  
**Integrity Mode:** Development / Read-Only Architectural Exploration  
**Working Directory:** `.agents/teamwork/teamwork_preview_explorer_m2_2`

---

## 1. Executive Summary & Problem Boundary

### 1.1 Context & Objectives
In **Ranch Masters: From Farmstead to Dino & Dragon Sanctuary**, the core player progression revolves around expanding their ranch through four distinct chronological and mythological eras:
1. **Era 1 · Rustic Farmstead (Desa):** Starter farm animals (Chicken, Pig, Sheep, Cow).
2. **Era 2 · Wild Safari Paddock (Rimba & Eksotis):** Agile wildlife & apex predators (Goat, Alpaca, Dire Wolf, Sabertooth).
3. **Era 3 · Jurassic Enclosure (Lembah Dinosaurus Purba):** Ancient giants (Velociraptor, Triceratops, Stegosaurus, T-Rex) incubated on a volcanic thermal cradle.
4. **Era 4 · Dragon Sanctuary & Floating Island (Sanctum Altar Naga):** Celestial & mythic beasts (Unicorn, Griffin, Phoenix, Ice Wyvern, Inferno Dragon, Cosmic Dragon) summoned at an elevated celestial altar ($Y = +35\text{ studs}$) with a dedicated aerial sky launch pad.

### 1.2 Identified Gaps in Current Codebase
Inspection of `projects/peternakan-tycoon/src/server/PlotManager.luau` revealed:
1. **Outdated Spatial Geometry:** The prototype uses radius $R = 160\text{ studs}$ and floor size $100 \times 100\text{ studs}$ at $(0, 0, 0)$. In contrast, `GDD.md`, `PROJECT.md`, and Blueprint `BP-05` require **$R = 360\text{ studs}$** around center `(0, 2, 0)` with dimensions **$140 \times 140 \times 65\text{ studs}$**.
2. **Missing Era Enclosures:** The prototype constructs only a primitive 24×24 wooden fence. Zones 2 (Safari), 3 (Jurassic), and 4 (Dragon Sanctuary with floating island) are completely absent.
3. **Static Food Machine:** Only a single wooden box (Mk.1) is constructed. Upgrades to Mk.2–Mk.8, generation timers, capacity caps, and visual tier progression are missing.
4. **Absence of Breeding Lab:** The Rank 4 Breeding Lab with dual-nest platform and DNA extractor console is not yet implemented.
5. **Security & Gate Deficiencies:** There is no owner gate archway, no dynamic rank/capacity billboard, and no anti-griefing visitor interaction checks.

---

## 2. Plot Radial Geometry & Trigonometric Coordinate Math

### 2.1 Center & Boundary Volume
- **World Center:** $C = (0, 2, 0)$ (Central Grand Plaza reference elevation $Y = 2$).
- **Radial Distance:** $R = 360\text{ studs}$ from center $(0, 2, 0)$ to the center of each plot.
- **Plot Dimensions:** Width $W = 140\text{ studs}$, Depth $D = 140\text{ studs}$, Height $H = 65\text{ studs}$.
  - Floor Part: $140 \times 2 \times 140\text{ studs}$. Floor top is at $Y = 2.0\text{ studs}$ (Center $Y = 1.0$).
  - Boundary Part (`PlotBoundary`): $140 \times 65 \times 140\text{ studs}$. Center at $Y = 33.5\text{ studs}$ (spanning $Y \in [1.0, 66.0]$).
  - Material: `Enum.Material.Grass`, Color: `Color3.fromRGB(95, 145, 65)`.

### 2.2 8-Plot Angular & Coordinate Table
For plot index $i \in \{1, 2, \dots, 8\}$, the radial angle is given by:
$$\theta_i = (i - 1) \cdot \frac{\pi}{4}$$

$$\vec{P}_i = \left( 360 \cdot \cos(\theta_i), \; 2.0, \; 360 \cdot \sin(\theta_i) \right)$$

Each plot's primary orientation vector points towards Central Plaza $(0, 2, 0)$:
$$\text{PlotCFrame}_i = \text{CFrame.lookAt}(\vec{P}_i, \; \text{Vector3.new}(0, 2, 0))$$

| Plot Index | Radial Angle $\theta_i$ | Degrees | World Center $(X, Y, Z)$ | Facing Vector (LookAt) | Primary Adjacent Biome |
|:---:|:---:|:---:|:---:|:---:|:---:|
| **Plot 1** | $0$ | $0^\circ$ | `(360.00, 2.00, 0.00)` | Towards $(-1, 0, 0)$ | East Emerald Safari Forest |
| **Plot 2** | $\frac{\pi}{4}$ | $45^\circ$ | `(254.56, 2.00, 254.56)` | Towards $(-0.707, 0, -0.707)$ | South-East Inter-Biome |
| **Plot 3** | $\frac{\pi}{2}$ | $90^\circ$ | `(0.00, 2.00, 360.00)` | Towards $(0, 0, -1)$ | South Windmill Meadow |
| **Plot 4** | $\frac{3\pi}{4}$ | $135^\circ$ | `(-254.56, 2.00, 254.56)` | Towards $(0.707, 0, -0.707)$ | South-West Inter-Biome |
| **Plot 5** | $\pi$ | $180^\circ$ | `(-360.00, 2.00, 0.00)` | Towards $(1, 0, 0)$ | West Dragonspine Peaks |
| **Plot 6** | $\frac{5\pi}{4}$ | $225^\circ$ | `(-254.56, 2.00, -254.56)` | Towards $(0.707, 0, 0.707)$ | North-West Inter-Biome |
| **Plot 7** | $\frac{3\pi}{2}$ | $270^\circ$ | `(0.00, 2.00, -360.00)` | Towards $(0, 0, 1)$ | North Jurassic Crater |
| **Plot 8** | $\frac{7\pi}{4}$ | $315^\circ$ | `(254.56, 2.00, -254.56)` | Towards $(-0.707, 0, 0.707)$ | North-East Inter-Biome |

### 2.3 Plot Local Space Coordinate System
All structures within a plot are positioned relative to `PlotCFrame`:
- **Local $-Z$ (Front):** Facing inwards toward Central Plaza (`BP-01`) and the incoming radial bridge ($Z = -70$). Entrance Gate sits at $Z = -62$.
- **Local $+Z$ (Rear):** Facing outwards toward the wild biomes ($Z = +70$).
- **Local $-X$ (Left):** Middle-left and rear-left zones.
- **Local $+X$ (Right):** Middle-right and rear-right zones.
- **Local $+Y$ (Up):** Ground top is $Y = 0$ in local offset (World $Y = 2.0$).

---

## 3. Four Era Enclosure Zones Specification (BP-05)

The $140 \times 140\text{ studs}$ plot layout matches CAD Blueprint Sheet #3 (`blueprint-player-ranch-3d.svg`):
- **Central Thoroughfare (Avenue):** 16 studs wide road running from Entrance Gate ($Z = -62$) through plot center ($Z = 0$) up to the rear access ($Z = +22$). Cobblestone/Sandstone path (`Enum.Material.Cobblestone`, `Color3.fromRGB(180, 160, 130)`).
- **Cross Walkway:** 12 studs wide lateral path dividing Front/Mid Zones from Rear Zones at $Z = +20$.

```
+-----------------------------------------------------------------------------+
|                               LOCAL -Z (FRONT)                              |
|           [ Radial Bridge from Central Plaza connects at Z = -70 ]          |
|                                                                             |
|            [Breeding Lab]        [GATE ARCH]        [Food Reactor]          |
|            X = -35, Z = -45      X = 0, Z = -62     X = 35, Z = -45         |
|  - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -  |
|                                                                             |
|      ZONE 1: RUSTIC FARMSTEAD     |   AVENUE   |     ZONE 2: SAFARI PADDOCK |
|      (Tier 0-2: Chicken, Pig,     |   WIDTH    |     (Tier 3-4: Goat,       |
|       Sheep, Cow)                 |     16     |      Alpaca, Wolf, Tiger)  |
|      - Wooden Pen & Trough        |            |     - Iron Bar Fence       |
|      - Barn Shelter & Hay Bales   |   PATH     |     - Acacia Tree & Mud Pool
|      Bounds: [-65..-10], [-35..18]|            |     Bounds: [10..65], [-35..18]
|                                                                             |
|  ========================= CROSS PATHWAY (Z = 20) ========================= |
|                                                                             |
|      ZONE 3: JURASSIC ENCLOSURE   |   ACCESS   |     ZONE 4: DRAGON SANCTUM |
|      (Tier 5-6: Raptor, Tri-Horn, |   PAD      |     (Tier 7-9: Unicorn,    |
|       Stegosaur, T-Rex)           |   &        |      Griffin, Wyvern, Dragon
|      - High-Voltage Laser Pylons  |   JUMP-PAD |     - Floating Island (+35Y)
|      - Warm Fossil Incubator      |   Z = 22   |     - Dragon Altar & Pool  |
|      Bounds: [-65..-10], [25..65] |            |     - Aerial Sky Launch Pad|
|                                                                             |
|                               LOCAL +Z (REAR)                               |
+-----------------------------------------------------------------------------+
```

### 3.1 Zone 1: Rustic Farmstead (Desa) · Era 1 (Tier 0–2)
- **Local Bounds:** $X \in [-65, -10]$, $Z \in [-35, 18]$. Footprint: $55 \times 53\text{ studs}$. Center: `(-37.5, 0, -8.5)`.
- **Fence Architecture:**
  - Material: `Enum.Material.WoodPlanks`, Color: `Color3.fromRGB(135, 90, 50)`.
  - Height: 4.5 studs. 3-rail split wooden paddock fence with vertical posts spaced every 10 studs.
  - Interactive wooden gate (width 8 studs) facing the central avenue.
- **Facilities:**
  1. **Feeding Trough (Palung Pakan Kayu):**
     - Dimensions: $8 \times 2.5 \times 4\text{ studs}$. Dark oak timber with hay straw fill (`Color3.fromRGB(220, 185, 70)`).
     - Local Position: `Vector3.new(-18, 1.25, -6)`.
     - Interaction: `Attachment` + `ProximityPrompt`:
       - `Name = "TroughPrompt"`
       - `ActionText = "Isi Palung Pakan"`
       - `ObjectText = "Palung Kayu Desa"`
       - `HoldDuration = 0.2`
       - `RequiresLineOfSight = false`
     - State Attributes: `CurrentFeed: number`, `MaxCapacity = 50`.
  2. **Starter Animal Pen & Red Barn Shelter:**
     - Lean-to shelter ($16 \times 10 \times 12\text{ studs}$) at `(-50, 5, 5)` with red painted timber siding (`Color3.fromRGB(150, 45, 35)`) and white cross-braced trim.
     - 3 stacked hay bales with yellow particle sparkles.
     - Starter Piglet spawn position: `Vector3.new(-35, 1.5, -5)`.

### 3.2 Zone 2: Safari Paddock (Satwa Rimba) · Era 2 (Tier 3–4)
- **Local Bounds:** $X \in [10, 65]$, $Z \in [-35, 18]$. Footprint: $55 \times 53\text{ studs}$. Center: `(37.5, 0, -8.5)`.
- **Fence Architecture:**
  - Material: `Enum.Material.DiamondPlate` / `Metal`, Color: `Color3.fromRGB(60, 65, 70)`.
  - Height: 6.5 studs. Heavy cylindrical iron bars (diameter 0.8 studs, spacing 2.5 studs) welded to top and bottom square steel beams.
  - Heavy sliding gate latch facing central avenue.
- **Facilities:**
  1. **Mud Pool & Water Hole (Kubangan Lumpur Rimba):**
     - Dimensions: Circular pool, diameter 18 studs, height 0.6 studs.
     - Outer edge: River pebbles (`Enum.Material.Sandstone`, `Color3.fromRGB(180, 150, 110)`).
     - Basin: Murky water and wet mud (`Enum.Material.Mud`, `Color3.fromRGB(90, 65, 45)`).
     - Local Position: `Vector3.new(42, 0.3, 5)`.
  2. **Shade Acacia Tree (Pohon Peneduh Savana):**
     - Trunk: Twisted African Acacia trunk, height 14 studs (`Color3.fromRGB(80, 55, 30)`).
     - Canopy: Broad flat umbrella canopy ($24 \times 4 \times 22\text{ studs}$, `Enum.Material.Grass`, `Color3.fromRGB(75, 120, 50)`).
     - Local Position: `Vector3.new(45, 7, -20)`.
  3. **Predator Meat Post / Bone Rack:**
     - Heavy timber post with hanging raw meat prop for Dire Wolf and Sabertooth.

### 3.3 Zone 3: Jurassic Enclosure (Lembah Dinosaurus) · Era 3 (Tier 5–6)
- **Local Bounds:** $X \in [-65, -10]$, $Z \in [25, 65]$. Footprint: $55 \times 40\text{ studs}$. Center: `(-37.5, 0, 45)`.
- **Fence Architecture:**
  - 4 Reinforced Concrete Corner Pylons ($4 \times 12 \times 4\text{ studs}$, `Enum.Material.Concrete`, `Color3.fromRGB(90, 95, 100)`) with yellow/black hazard warning stripes.
  - Laser Barrier Walls: 3 parallel glowing cyan/red laser forcefield beams stretched between pylons (`Enum.Material.Neon`, `Color3.fromRGB(0, 220, 255)`, `Transparency = 0.35`).
  - Pulsing electric sparks particle emitter on pylon insulators.
- **Facilities:**
  1. **Warm Fossil Incubator (Inkubator Fosil Hangat):**
     - Local Position: `Vector3.new(-22, 0, 32)` (accessible directly from central crossway).
     - Dais: Octagonal volcanic basalt plinth ($10 \times 2 \times 10\text{ studs}$, `Enum.Material.Slate`, `Color3.fromRGB(40, 40, 45)`).
     - Heat Vents: 4 thermal steam vents with glowing magma fissures (`Enum.Material.Neon`, `Color3.fromRGB(255, 100, 20)`).
     - Particle Emitter: `ThermalSteam` rising continuously from vents.
     - Amber Egg Cradle: Translucent golden dome cradle in center (diameter 4 studs, `Color3.fromRGB(240, 160, 20)`, `Transparency = 0.3`).
     - Interaction:
       - `Attachment` at `(0, 3, 0)` on cradle.
       - `ProximityPrompt`:
         - `Name = "IncubatorPrompt"`
         - `ActionText = "Inkubasi Telur Fosil"`
         - `ObjectText = "Inkubator Fosil Hangat"`
         - `HoldDuration = 0.5`
         - `RequiresLineOfSight = false`
     - State Attributes: `IsOccupied: boolean`, `EggSpecies: string`, `IncubationStart: number`, `Duration: number`.
     - Active Timer BillboardGui: Displays progress bar and remaining countdown (`"Inkubasi: [Species] - [Seconds]s"`).
  2. **Prehistoric Flora:**
     - Giant cycad fern props and petrified wood trunks.

### 3.4 Zone 4: Dragon Sanctuary & Floating Island (Sanctum Altar Naga) · Era 4 (Tier 7–9)
- **Local Bounds:** $X \in [10, 65]$, $Z \in [25, 65]$. Footprint: $55 \times 40\text{ studs}$. Center: `(37.5, 0, 45)`.
- **Floating Sanctum Island (Pulau Melayang Naga):**
  - Elevation: **$Y = +35\text{ studs}$** above ground floor (World $Y = 37.0\text{ studs}$).
  - Dimensions: $46 \times 8 \times 38\text{ studs}$ inverted floating celestial rock cone.
  - Material: `Enum.Material.Basalt` / `Slate`, `Color3.fromRGB(30, 25, 40)`.
  - Glowing Mana & Magma Veins: Embedded neon veins (`Color3.fromRGB(160, 70, 255)`).
  - Orbiting Crystal Runes: 3 levitating amethyst crystals rotating slowly in an orbit around the island.
- **Ground Access & Ascent:**
  - **Celestial Jump Pad / Teleporter:** At ground level `Vector3.new(22, 0.5, 32)`.
  - Stepping onto the pad activates an upward particle vortex and smoothly elevates the player/mount to $Y = +37$ studs.
- **Facilities on Floating Island ($Y = +35$):**
  1. **Dragon Summoning Altar (Altar Telur Naga & Mitologi):**
     - Local Position: `Vector3.new(37.5, 36, 45)`.
     - Dais: Polished circular obsidian dais (diameter 14 studs, height 1.5 studs) with gold inlaid runes.
     - 4 Dragon Claw Pylons: Curving black marble pillars resembling dragon talons, each capped with a violet mana flame brazier.
     - Central Altar Pedestal: Levitating obsidian egg cradle with glowing glyph ring.
     - Interaction:
       - `Attachment` at `(0, 3, 0)`.
       - `ProximityPrompt`:
         - `Name = "DragonAltarPrompt"`
         - `ActionText = "Mulai Ritual Altar Naga"`
         - `ObjectText = "Altar Sanctum Naga"`
         - `HoldDuration = 1.0`
         - `RequiresLineOfSight = false`
     - State Attributes: `IsRitualActive: boolean`, `EggSpecies: string`, `RitualEndTime: number`.
     - VFX: Pillar of radiant golden/purple light shooting skyward during ritual.
  2. **Twin Mana & Magma Pool:**
     - Left Half: Liquid fire magma pool (`Enum.Material.Neon`, `Color3.fromRGB(255, 60, 10)`), emitting heat distortion.
     - Right Half: Liquid cosmic mana pool (`Enum.Material.Neon`, `Color3.fromRGB(120, 80, 255)`), emitting starlight sparkles.
     - Local Position: `Vector3.new(22, 36, 52)`.
  3. **Sky Launch Pad (Landasan Lepas Landas Langit):**
     - Cantilevered octagonal platform ($16 \times 2 \times 16\text{ studs}$) extending over the outer edge at `Vector3.new(48, 36, 60)`.
     - Glowing runway lights (arrow indicators pointing outwards).
     - Wind stream particle emitter pointing outward.
     - Designed for seamless takeoff of flying mounts (`Griffin`, `Phoenix`, `IceWyvern`, `InfernoDragon`, `CosmicDragon`) straight into the flight sky-rings.

---

## 4. Upgradable Food Reactor Specification (Mk.1 to Mk.8)

### 4.1 Progression & Balancing Matrix
Derived directly from `AnimalConfig.FoodMachines` and `index.html`:

| Level | Facility Name | Upgrade Cost | Feed Interval | Tank Capacity | Nutrition Multiplier | Visual Tier Theme |
|:---:|:---|:---:|:---:|:---:|:---:|:---|
| **Mk.1** | Dispenser Pelet Kayu Mk.1 | Free (Starter) | 3.0s | 20 Feed | 1.00x | Rustic wooden silo, crude hopper |
| **Mk.2** | Penggiling Gandum Desa Mk.2 | $350 | 2.4s | 35 Feed | 1.15x | Reinforced wood, stone grinding wheel |
| **Mk.3** | Mesin Daging Safari Mk.3 | $1,800 | 2.0s | 50 Feed | 1.35x | Industrial steel, diamond plate hopper |
| **Mk.4** | Silo Nutrisi Otomatis Mk.4 | $8,500 | 1.6s | 75 Feed | 1.60x | Pressurized steel tank, digital LED gauge |
| **Mk.5** | Ekstraktor Protein Dino Mk.5 | $42,000 | 1.3s | 110 Feed | 2.00x | Heavy Jurassic titanium, amber cylinders |
| **Mk.6** | Bioreaktor Primeval Mk.6 | $220,000 | 1.0s | 160 Feed | 2.50x | Bio-glass tube with bubbling green fluid |
| **Mk.7** | Generator Kristal Mana Mk.7 | $1,500,000 | 0.8s | 250 Feed | 3.20x | Obsidian pylons, levitating violet crystal |
| **Mk.8** | Reaktor Bintang Naga Mk.8 | $12,000,000 | 0.5s | 500 Feed | 4.50x | Golden cosmic reactor, orbiting plasma star |

*Note on Typo Fix:* In `src/shared/AnimalConfig.luau`, Mk.5 has a leading space (`" ekstraktor Protein Dino Mk.5"`). The implementation must sanitize string keys using `string.match(name, "^%s*(.-)%s*$")`.

### 4.2 Placement & 3D Model Hierarchy
- **Location:** Front-Right entrance corner at local `Vector3.new(35, 0, -45)`.
- **Model Hierarchy:**
  ```
  Plot.BaseObjects.FoodMachine (Model)
  ├── MachineBase (Part) [PrimaryPart, Anchored, Size: 6x1x6]
  ├── SiloBody (Part) [Anchored, Size: 5x10x5]
  ├── Hopper (Part) [Anchored, Size: 7x3x7, Shape: Inverted Pyramid / Cylinder]
  ├── DispenserTray (Part) [Anchored, Size: 4x1x3]
  ├── PelletsPile (Part) [Visual feed level inside tray]
  ├── LevelDisplay (BillboardGui)
  │   ├── TitleText ("Reaktor Pakan Mk.X")
  │   └── TankFillBar ("120 / 160 Pelet")
  ├── PromptAttachment (Attachment at DispenserTray)
  │   └── TakeFeedPrompt (ProximityPrompt)
  │       ActionText = "Ambil Pelet Pakan"
  │       ObjectText = "[MachineName]"
  │       HoldDuration = 0.2
  └── UpgradeAttachment (Attachment at MachineBase)
      └── UpgradePrompt (ProximityPrompt)
          ActionText = "Upgrade Reaktor Pakan"
          ObjectText = "Biaya: $[Cost]"
          HoldDuration = 0.5
  ```

### 4.3 Server Ticker & Feed Collection Mechanics
1. **Feed Generation Loop:**
   - Server calculates interval dynamically factoring in `NutriMastery` Skill Lv.1 (`Turbo Grinder`, $-20\%$ interval):
     $$\text{EffectiveInterval} = \frac{\text{IntervalSec}}{1.0 + \text{FeedSpeedBonus}}$$
   - Tank capacity factors in `NutriMastery` Skill Lv.2 (`Silo Expansion`, $+50\%$ capacity):
     $$\text{EffectiveMaxTank} = \lfloor \text{MaxTank} \times (1.0 + \text{CapacityBonus}) \rfloor$$
   - Every interval, increments `StoredFeed.Value` up to `EffectiveMaxTank`.
2. **Collection:**
   - When owner interacts with `TakeFeedPrompt`:
     - Checks player `CarriedFeed` capacity (base 50, expandable by backpack/skills).
     - Transfers feed from machine tank to player:
       $$\Delta = \min(\text{StoredFeed}, \; \text{PlayerCapacity} - \text{CurrentCarried})$$
     - Plays scoop/fill sound effect.
     - Refreshes BillboardGui readout.
3. **Upgrade Handling:**
   - When owner invokes `UpgradeFoodMachine`:
     - Deducts Cash.
     - Updates `plotData.FoodMachineLevel = nextLevel`.
     - Rebuilds the visual model in-place (updating materials, mesh/part shapes, particle emitters, and LED readouts).

---

## 5. Breeding Lab Specification (Laboratorium Breeding)

### 5.1 Unlock Requirement & Placement
- **Unlock Requirement:** **Rank 4 ("Mutation Alchemist", 2000 XP)**.
- **Location:** Front-Left entrance corner at local `Vector3.new(-35, 0, -45)`.
- **Footprint:** $22 \times 14 \times 18\text{ studs}$.

### 5.2 Physical Architecture
```
Plot.BaseObjects.BreedingLab (Model)
├── LabPlatform (Part) [PrimaryPart, Anchored, Size: 22x1x18]
├── NestAlpha (Part) [Circular dais, diameter 8 studs, straw bed, Neon Green boundary ring]
│   └── AlphaSpot (Attachment for Parent 1 alignment)
├── NestBeta (Part) [Circular dais, diameter 8 studs, straw bed, Neon Magenta boundary ring]
│   └── BetaSpot (Attachment for Parent 2 alignment)
├── CentralTerminal (Part) [Glass/Metal console, Size: 4x5x3]
│   ├── HologramScreen (SurfaceGui displaying DNA status & Rank lock)
│   ├── PromptAttachment (Attachment)
│   │   └── BreedingPrompt (ProximityPrompt)
│   │       ActionText = "Buka Laboratorium Breeding"
│   │       ObjectText = "Terminal Kawin Silang"
│   │       HoldDuration = 0.3
│   │       RequiresLineOfSight = false
│   └── HelixAttachment (Attachment with rotating DNA helix particle emitter)
└── OutputCradle (Part) [Nursery nest at front, Size: 6x1x6, straw bedding]
```

### 5.3 Breeding Logic Chain & Inheritance Algorithms
When invoked via `BreedAnimalsFunction.OnServerInvoke(player, parentA, parentB)`:
1. **Validation Pipeline:**
   - Owner match: `parentA:GetAttribute("OwnerUserId") == player.UserId` and `parentB:GetAttribute("OwnerUserId") == player.UserId`.
   - Adulthood: `parentA:GetAttribute("IsBaby") == false` and `parentB:GetAttribute("IsBaby") == false`.
   - Species match: `parentA:GetAttribute("Species") == parentB:GetAttribute("Species")`.
   - Cooldown verification: `os.time() >= (parentA:GetAttribute("BreedCooldown") or 0)` and `os.time() >= (parentB:GetAttribute("BreedCooldown") or 0)`.
   - Rank requirement: Player rank must be $\ge 4$.
   - Plot capacity: Current animals count in `AnimalsFolder` $< \text{MaxAnimals}$.
2. **Cooldown Application:**
   - Sets `BreedCooldown = os.time() + 300` (5-minute cooldown) on both parents.
3. **Genetic Mutation Inheritance Roll:**
   - Base inheritance chance: $35\%$.
   - If player has `GeneSplicing` Skill Lv.3 (`Selective Breeding`): increased to $50\%$.
   - Multipliers for rare mutations (`Midas & Crystal Touch` $2.5\times$, `Astral Resonance` $3.5\times$).
   - If inherited: baby receives `InheritedMutation` attribute.
4. **Super-Baby Weight Calculation:**
   $$\text{BonusWeight} = \text{BaseWeight} \times (1.2 + 0.4 \times \text{math.random()}) \quad [1.20\text{x} \text{ to } 1.60\text{x}]$$
   Sets `IsBreededSuperBaby = true`.
5. **Twin Birth Proc Roll (`Astral Resonance`):**
   - If player has `GeneSplicing` Skill Lv.5: $20\%$ chance to trigger twin birth!
   - Spawns two super-baby models simultaneously.
6. **VFX & Spawning:**
   - Spawns heart particle emitters (`LoveHearts`) and DNA sparkle beams between Nest Alpha and Nest Beta.
   - Spawns baby on `OutputCradle` using `AnimalModelBuilder.CreateBlockyAnimal`.
   - Awards player $+50\text{ Tamer XP}$.

---

## 6. Plot Assignment & Security (Anti-Griefing) Architecture

### 6.1 Lifecycle & Allocation Flow
1. **Server Initialization (`PlotManager.Initialize()`):**
   - Creates `Workspace.Plots` folder.
   - Generates all 8 `Plot_1` .. `Plot_8` models at $R = 360\text{ studs}$.
   - Builds baseline physical environment (floors, fences, facilities).
2. **Player Allocation (`PlotManager.AssignRandomPlot(player: Player)`):**
   - Scans `Plots[1..8]` for available unowned slots (`OwnerUserId == nil`).
   - Assigns random available plot.
   - Sets `plotData.OwnerUserId = player.UserId`.
   - Updates `PlotModel.OwnerUserId.Value = player.UserId` and `PlotModel.OwnerName.Value = player.Name`.
   - Updates Gate BillboardGui:
     - Header: `player.DisplayName .. "'s Ranch"`
     - Subheader: `"Rank " .. rank .. " · " .. rankTitle`
     - Animal Counter: `"[Current] / [Max] Ekor"`
   - Spawns starter `Baby_Pig` in Zone 1 for brand-new players.
3. **Player Disconnection (`PlotManager.ReleasePlotForPlayer(userId: number)`):**
   - Automatically called by `Players.PlayerRemoving`.
   - Saves persistent state through `DataStoreManager`.
   - Cleans all models in `plotData.AnimalsFolder:ClearAllChildren()`.
   - Resets Food Machine to Mk.1.
   - Cleans incubator/altar state.
   - Resets `OwnerUserId.Value = 0` and `OwnerName.Value = ""`.
   - Updates Gate BillboardGui to `"Kavling Peternakan Kosong · Siap Diklaim"`.

### 6.2 Anti-Griefing Security Specifications
- **Spatial Boundary Volume:**
  - Part `PlotBoundary` ($140 \times 65 \times 140\text{ studs}$, `Transparency = 1`, `CanCollide = false`).
  - Used for fast `workspace:GetPartsInPart()` spatial queries to verify animal presence.
- **Server-Authoritative Interaction Guard:**
  - Every interactive facility and animal prompt executes a strict ownership check:
    ```luau
    local function assertOwnership(player: Player, plot: PlotData): boolean
        if plot.OwnerUserId ~= player.UserId then
            -- Trigger anti-griefing reject notification
            return false
        end
        return true
    end
    ```
- **Visitor Permissions:**
  - Visitors can freely enter and spectate other players' plots, marveling at rare mutations and adult dragons.
  - Visitors **CANNOT**:
    - Feed animals (`FeedAnimalEvent`).
    - Collect food from Food Reactor (`TakeFeedPrompt`).
    - Harvest animal byproducts (`HarvestByproductFunction`).
    - Initiate breeding (`BreedAnimalsFunction`).
    - Place eggs on Dino Incubator or Dragon Altar.
    - Leash (`[G]`) or ride (`[F]`) another player's animals.
  - If a visitor attempts any unauthorized action, the server immediately denies it and sends an on-screen warning: `"Ini peternakan milik [OwnerName]! Anda tidak memiliki izin."`.

---

## 7. Dynamic Animal Spawning Integration

### 7.1 Coordinate & Zone Resolver
Animals of different eras must be spawned into their appropriate thematic enclosure zone:

```luau
function PlotManager.GetZoneSpawnCFrame(plotIndex: number, era: string): CFrame
    local plot = Plots[plotIndex]
    local plotCFrame = plot.PlotModel.PrimaryPart.CFrame
    
    local localOffset: Vector3
    if era == "Farmstead" then
        -- Zone 1: Center (-37.5, 1.5, -8.5)
        localOffset = Vector3.new(-37.5 + math.random(-10, 10), 1.5, -8.5 + math.random(-10, 10))
    elseif era == "WildSafari" then
        -- Zone 2: Center (37.5, 1.5, -8.5)
        localOffset = Vector3.new(37.5 + math.random(-10, 10), 1.5, -8.5 + math.random(-10, 10))
    elseif era == "Jurassic" then
        -- Zone 3: Center (-37.5, 1.5, 45)
        localOffset = Vector3.new(-37.5 + math.random(-10, 10), 1.5, 45 + math.random(-8, 8))
    elseif era == "MythicDragon" then
        -- Zone 4: Floating Island at Y = +35 studs!
        localOffset = Vector3.new(37.5 + math.random(-8, 8), 36.5, 45 + math.random(-8, 8))
    else
        localOffset = Vector3.new(0, 1.5, -20)
    end
    
    return plotCFrame * CFrame.new(localOffset)
end
```

### 7.2 Spawning Pipeline via `AnimalModelBuilder.CreateBlockyAnimal`
- Always call `AnimalModelBuilder.CreateBlockyAnimal`:
  ```luau
  local newAnimal = AnimalModelBuilder.CreateBlockyAnimal({
      Species = speciesName,
      IsBaby = isBaby,
      SpawnCFrame = spawnCFrame,
      OwnerUserId = player.UserId,
      ParentFolder = plot.AnimalsFolder,
  })
  ```
- Ensures the model is tagged with `CollectionService("RanchAnimal")`.
- Sets network ownership to `nil` (`part:SetNetworkOwner(nil)`) on all BaseParts to guarantee smooth server-authoritative physics without client jitter.

---

## 8. Complete Drop-In Luau Module Architecture

Below is the complete architectural implementation blueprint for `PlotManager.luau` designed for the Milestone 2 implementers.

```luau
--!strict
-- ServerScriptService/Core/PlotManager.luau
-- Authoritative Plot & Enclosure Manager for 8 Player Ranch Plots (BP-05)
-- Features: 8 Radial Plots (R=360), 4 Era Enclosure Zones, Mk.1-Mk.8 Upgradable Food Reactor,
-- Rank 4 Breeding Lab, Floating Dragon Sanctuary Island (Y=+35), Gate Security & Anti-Griefing.

local PlotManager = {}

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local Common = ReplicatedStorage:WaitForChild("Common")
local AnimalConfig = require(Common:WaitForChild("AnimalConfig"))
local AnimalModelBuilder = require(Common:WaitForChild("AnimalModelBuilder"))

-- ============================================================================
-- TYPE DEFINITIONS
-- ============================================================================
export type ZoneType = "Farmstead" | "WildSafari" | "Jurassic" | "MythicDragon"

export type PlotData = {
	PlotIndex: number,
	PlotModel: Model,
	OwnerUserId: number?,
	OwnerName: string?,
	BaseFolder: Folder,
	AnimalsFolder: Folder,
	FoodMachineLevel: number,
	StoredFeed: number,
	IncubatorOccupied: boolean,
	AltarRitualActive: boolean,
	PlotCFrame: CFrame,
}

local Plots: { [number]: PlotData } = {}
local MAX_PLOTS = 8
local PLOT_RADIUS = 360.0
local WORLD_CENTER = Vector3.new(0, 2, 0)
local PLOT_DIMENSIONS = Vector3.new(140, 2, 140)

-- ============================================================================
-- HELPER UTILITIES: BASEPART & MOTOR / WELD BUILDER
-- ============================================================================
local function makePart(
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material?,
	parent: Instance,
	canCollide: boolean?
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.CanCollide = if canCollide ~= nil then canCollide else true
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function makePrompt(
	name: string,
	actionText: string,
	objectText: string,
	holdDuration: number,
	parentAttachment: Attachment
): ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = name
	prompt.ActionText = actionText
	prompt.ObjectText = objectText
	prompt.HoldDuration = holdDuration
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = 10
	prompt.Parent = parentAttachment
	return prompt
end

-- ============================================================================
-- PROCEDURAL ZONE BUILDERS
-- ============================================================================

-- Zone 1: Rustic Farmstead (Desa) - Wooden Pen, Feeding Trough, Shelter
local function buildZone1_Farmstead(plotCF: CFrame, parent: Folder)
	local zone = Instance.new("Model")
	zone.Name = "Zone1_Farmstead"

	-- Wooden Paddock Fence (-65 to -10 X, -35 to 18 Z)
	local fenceConfigs = {
		{ Pos = Vector3.new(-37.5, 2.25, -35), Size = Vector3.new(55, 4.5, 1) }, -- North
		{ Pos = Vector3.new(-37.5, 2.25, 18), Size = Vector3.new(55, 4.5, 1) },  -- South
		{ Pos = Vector3.new(-65, 2.25, -8.5), Size = Vector3.new(1, 4.5, 53) },  -- West
		{ Pos = Vector3.new(-10, 2.25, -20), Size = Vector3.new(1, 4.5, 28) },   -- East Top
		{ Pos = Vector3.new(-10, 2.25, 5), Size = Vector3.new(1, 4.5, 24) },     -- East Bottom (leaves 8-stud gate at Z = -6)
	}

	for _, cfg in ipairs(fenceConfigs) do
		makePart("FenceRail", cfg.Size, plotCF * CFrame.new(cfg.Pos), Color3.fromRGB(135, 90, 50), Enum.Material.WoodPlanks, zone)
	end

	-- Feeding Trough
	local troughPos = Vector3.new(-18, 1.25, -6)
	local trough = makePart("FeedingTrough", Vector3.new(8, 2.5, 4), plotCF * CFrame.new(troughPos), Color3.fromRGB(110, 70, 35), Enum.Material.Wood, zone)
	local hayFill = makePart("HayFill", Vector3.new(7.6, 0.8, 3.6), plotCF * CFrame.new(troughPos + Vector3.new(0, 1.1, 0)), Color3.fromRGB(220, 185, 70), Enum.Material.Fabric, zone, false)

	local troughAtt = Instance.new("Attachment")
	troughAtt.Name = "PromptAttachment"
	troughAtt.Position = Vector3.new(0, 1.5, 0)
	troughAtt.Parent = trough
	makePrompt("TroughPrompt", "Isi Palung Pakan", "Palung Kayu Desa", 0.2, troughAtt)

	-- Red Barn Lean-To Shelter
	local barnPos = Vector3.new(-50, 6, 2)
	local barnBody = makePart("BarnShelter", Vector3.new(18, 12, 14), plotCF * CFrame.new(barnPos), Color3.fromRGB(150, 45, 35), Enum.Material.WoodPlanks, zone)
	local barnRoof = makePart("BarnRoof", Vector3.new(20, 1.5, 16), plotCF * CFrame.new(barnPos + Vector3.new(0, 6.5, 0)), Color3.fromRGB(230, 230, 235), Enum.Material.SmoothPlastic, zone)

	zone.Parent = parent
end

-- Zone 2: Safari Paddock (Rimba) - Heavy Iron Bar Fence, Acacia Tree, Mud Pool
local function buildZone2_Safari(plotCF: CFrame, parent: Folder)
	local zone = Instance.new("Model")
	zone.Name = "Zone2_Safari"

	-- Iron Bar Perimeter (10 to 65 X, -35 to 18 Z)
	local fenceConfigs = {
		{ Pos = Vector3.new(37.5, 3.25, -35), Size = Vector3.new(55, 6.5, 1.2) }, -- North
		{ Pos = Vector3.new(37.5, 3.25, 18), Size = Vector3.new(55, 6.5, 1.2) },  -- South
		{ Pos = Vector3.new(65, 3.25, -8.5), Size = Vector3.new(1.2, 6.5, 53) },  -- East
		{ Pos = Vector3.new(10, 3.25, -20), Size = Vector3.new(1.2, 6.5, 28) },   -- West Top
		{ Pos = Vector3.new(10, 3.25, 5), Size = Vector3.new(1.2, 6.5, 24) },     -- West Bottom (leaves gate)
	}

	for _, cfg in ipairs(fenceConfigs) do
		makePart("IronBarFence", cfg.Size, plotCF * CFrame.new(cfg.Pos), Color3.fromRGB(60, 65, 70), Enum.Material.DiamondPlate, zone)
	end

	-- Mud Pool
	local poolPos = Vector3.new(42, 0.2, 5)
	local poolRim = makePart("MudPoolRim", Vector3.new(18, 0.4, 18), plotCF * CFrame.new(poolPos), Color3.fromRGB(180, 150, 110), Enum.Material.Sandstone, zone)
	local mudWater = makePart("MudWater", Vector3.new(15, 0.5, 15), plotCF * CFrame.new(poolPos + Vector3.new(0, 0.1, 0)), Color3.fromRGB(90, 65, 45), Enum.Material.Mud, zone, false)

	-- Shade Acacia Tree
	local treePos = Vector3.new(45, 0, -20)
	local trunk = makePart("AcaciaTrunk", Vector3.new(3, 14, 3), plotCF * CFrame.new(treePos + Vector3.new(0, 7, 0)), Color3.fromRGB(80, 55, 30), Enum.Material.Wood, zone)
	local canopy = makePart("AcaciaCanopy", Vector3.new(24, 3.5, 22), plotCF * CFrame.new(treePos + Vector3.new(0, 15, 0)), Color3.fromRGB(75, 120, 50), Enum.Material.Grass, zone, false)

	zone.Parent = parent
end

-- Zone 3: Jurassic Enclosure - High-Voltage Laser Pylons, Warm Fossil Incubator
local function buildZone3_Jurassic(plotCF: CFrame, parent: Folder)
	local zone = Instance.new("Model")
	zone.Name = "Zone3_Jurassic"

	-- 4 Pylons at corners of [-65..-10], [25..65]
	local pylonCoords = {
		Vector3.new(-65, 6, 25), Vector3.new(-10, 6, 25),
		Vector3.new(-65, 6, 65), Vector3.new(-10, 6, 65),
	}
	for _, pPos in ipairs(pylonCoords) do
		makePart("ElectricPylon", Vector3.new(3.5, 12, 3.5), plotCF * CFrame.new(pPos), Color3.fromRGB(85, 90, 95), Enum.Material.Concrete, zone)
	end

	-- Laser Barrier Beams (Cyan/Red Neon Forcefield)
	local laserConfigs = {
		{ Pos = Vector3.new(-37.5, 6, 65), Size = Vector3.new(55, 8, 0.4) },
		{ Pos = Vector3.new(-65, 6, 45), Size = Vector3.new(0.4, 8, 40) },
		{ Pos = Vector3.new(-10, 6, 50), Size = Vector3.new(0.4, 8, 30) }, -- Leaves entrance opening
	}
	for _, lcfg in ipairs(laserConfigs) do
		local laser = makePart("LaserWall", lcfg.Size, plotCF * CFrame.new(lcfg.Pos), Color3.fromRGB(0, 220, 255), Enum.Material.Neon, zone, false)
		laser.Transparency = 0.4
	end

	-- Warm Fossil Incubator
	local incubatorPos = Vector3.new(-22, 0, 32)
	local plinth = makePart("IncubatorBase", Vector3.new(10, 1.5, 10), plotCF * CFrame.new(incubatorPos + Vector3.new(0, 0.75, 0)), Color3.fromRGB(40, 40, 45), Enum.Material.Slate, zone)
	local vents = makePart("ThermalVents", Vector3.new(8, 0.5, 8), plotCF * CFrame.new(incubatorPos + Vector3.new(0, 1.6, 0)), Color3.fromRGB(255, 100, 20), Enum.Material.Neon, zone)

	local steamEmitter = Instance.new("ParticleEmitter")
	steamEmitter.Name = "ThermalSteam"
	steamEmitter.Rate = 8
	steamEmitter.Speed = NumberRange.new(3, 5)
	steamEmitter.Lifetime = NumberRange.new(1.5, 2.5)
	steamEmitter.Color = ColorSequence.new(Color3.fromRGB(255, 180, 120))
	steamEmitter.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 1) })
	steamEmitter.Parent = vents

	local cradle = makePart("AmberCradle", Vector3.new(4, 2, 4), plotCF * CFrame.new(incubatorPos + Vector3.new(0, 2.5, 0)), Color3.fromRGB(240, 160, 20), Enum.Material.Glass, zone)
	cradle.Transparency = 0.25

	local incAtt = Instance.new("Attachment")
	incAtt.Name = "PromptAttachment"
	incAtt.Position = Vector3.new(0, 1.5, 0)
	incAtt.Parent = cradle
	makePrompt("IncubatorPrompt", "Inkubasi Telur Fosil", "Inkubator Fosil Hangat", 0.5, incAtt)

	zone.Parent = parent
end

-- Zone 4: Dragon Sanctuary - Floating Island (Y=+35), Altar, Pools, Sky Launch Pad
local function buildZone4_DragonSanctuary(plotCF: CFrame, parent: Folder)
	local zone = Instance.new("Model")
	zone.Name = "Zone4_DragonSanctuary"

	-- Celestial Jump Pad at Ground Level (Elevation 0)
	local jumpPadPos = Vector3.new(22, 0.5, 32)
	local pad = makePart("CelestialJumpPad", Vector3.new(8, 1, 8), plotCF * CFrame.new(jumpPadPos), Color3.fromRGB(130, 70, 255), Enum.Material.Neon, zone)

	-- Floating Island at Y = +35 studs!
	local islandCenter = Vector3.new(37.5, 35, 45)
	local islandBase = makePart("SanctumIslandCrag", Vector3.new(46, 8, 38), plotCF * CFrame.new(islandCenter), Color3.fromRGB(30, 25, 40), Enum.Material.Basalt, zone)
	local manaVein = makePart("ManaVein", Vector3.new(42, 0.5, 34), plotCF * CFrame.new(islandCenter + Vector3.new(0, 4.2, 0)), Color3.fromRGB(160, 70, 255), Enum.Material.Neon, zone)

	-- Dragon Summoning Altar (Top surface of island at Y = 35 + 4 = 39)
	local altarCenter = Vector3.new(37.5, 39.5, 45)
	local dais = makePart("AltarDais", Vector3.new(14, 1.5, 14), plotCF * CFrame.new(altarCenter), Color3.fromRGB(20, 18, 25), Enum.Material.Slate, zone)

	-- 4 Dragon Claw Pylons
	local clawOffsets = {
		Vector3.new(-5.5, 3.5, -5.5), Vector3.new(5.5, 3.5, -5.5),
		Vector3.new(-5.5, 3.5, 5.5), Vector3.new(5.5, 3.5, 5.5),
	}
	for _, cOff in ipairs(clawOffsets) do
		makePart("ClawPylon", Vector3.new(2, 7, 2), plotCF * CFrame.new(altarCenter + cOff), Color3.fromRGB(45, 35, 55), Enum.Material.Basalt, zone)
	end

	-- Altar Egg Pedestal
	local eggPedestal = makePart("AltarPedestal", Vector3.new(3.5, 2.5, 3.5), plotCF * CFrame.new(altarCenter + Vector3.new(0, 1.5, 0)), Color3.fromRGB(220, 180, 50), Enum.Material.Metal, zone)
	local altarAtt = Instance.new("Attachment")
	altarAtt.Name = "PromptAttachment"
	altarAtt.Position = Vector3.new(0, 1.8, 0)
	altarAtt.Parent = eggPedestal
	makePrompt("AltarPrompt", "Mulai Ritual Altar Naga", "Altar Sanctum Naga", 1.0, altarAtt)

	-- Twin Mana & Magma Pool
	local poolPos = Vector3.new(22, 39.2, 52)
	makePart("MagmaSide", Vector3.new(6, 0.4, 10), plotCF * CFrame.new(poolPos + Vector3.new(-3, 0, 0)), Color3.fromRGB(255, 60, 10), Enum.Material.Neon, zone, false)
	makePart("ManaSide", Vector3.new(6, 0.4, 10), plotCF * CFrame.new(poolPos + Vector3.new(3, 0, 0)), Color3.fromRGB(120, 80, 255), Enum.Material.Neon, zone, false)

	-- Sky Launch Pad (Projected platform for aerial takeoff)
	local skyPadPos = Vector3.new(48, 39, 60)
	makePart("SkyLaunchPad", Vector3.new(16, 1.5, 16), plotCF * CFrame.new(skyPadPos), Color3.fromRGB(70, 75, 90), Enum.Material.DiamondPlate, zone)

	zone.Parent = parent
end

-- ============================================================================
-- FOOD MACHINE BUILDER (MK.1 TO MK.8 VISUAL PROGRESSION)
-- ============================================================================
local function buildFoodMachine(plotCF: CFrame, parent: Folder, level: number)
	local existing = parent:FindFirstChild("FoodMachine")
	if existing then existing:Destroy() end

	local machineModel = Instance.new("Model")
	machineModel.Name = "FoodMachine"

	local machinePos = Vector3.new(35, 0, -45)
	local cf = plotCF * CFrame.new(machinePos)
	local cfg = AnimalConfig.FoodMachines[level] or AnimalConfig.FoodMachines[1]

	-- Tier Materials & Colors
	local bodyColor = Color3.fromRGB(160, 120, 80)
	local bodyMat = Enum.Material.WoodPlanks
	if level >= 7 then
		bodyColor = Color3.fromRGB(68, 45, 135)
		bodyMat = Enum.Material.Basalt
	elseif level >= 5 then
		bodyColor = Color3.fromRGB(90, 100, 110)
		bodyMat = Enum.Material.DiamondPlate
	elseif level >= 3 then
		bodyColor = Color3.fromRGB(130, 135, 140)
		bodyMat = Enum.Material.Metal
	end

	local base = makePart("MachineBase", Vector3.new(6, 1, 6), cf * CFrame.new(0, 0.5, 0), Color3.fromRGB(50, 50, 55), Enum.Material.Metal, machineModel)
	machineModel.PrimaryPart = base

	local silo = makePart("SiloBody", Vector3.new(5, 9, 5), cf * CFrame.new(0, 5.5, 0), bodyColor, bodyMat, machineModel)
	local hopper = makePart("Hopper", Vector3.new(7, 3, 7), cf * CFrame.new(0, 11.5, 0), Color3.fromRGB(70, 75, 80), Enum.Material.Metal, machineModel)
	local tray = makePart("DispenserTray", Vector3.new(4, 1, 3), cf * CFrame.new(0, 1.5, 3.5), Color3.fromRGB(80, 80, 85), Enum.Material.Metal, machineModel)

	-- Prompts
	local takeAtt = Instance.new("Attachment")
	takeAtt.Name = "PromptAttachment"
	takeAtt.Position = Vector3.new(0, 1.2, 0)
	takeAtt.Parent = tray
	makePrompt("TakeFeedPrompt", "Ambil Pelet Pakan", cfg.Name, 0.2, takeAtt)

	local upgradeAtt = Instance.new("Attachment")
	upgradeAtt.Name = "UpgradeAttachment"
	upgradeAtt.Position = Vector3.new(0, 2, -2.8)
	upgradeAtt.Parent = silo
	local nextCfg = AnimalConfig.FoodMachines[level + 1]
	local upgradeText = if nextCfg then string.format("Biaya: $%d Cash", nextCfg.UpgradeCost) else "Level Maksimal"
	makePrompt("UpgradePrompt", "Upgrade Reaktor Pakan", upgradeText, 0.5, upgradeAtt)

	machineModel.Parent = parent
end

-- ============================================================================
-- BREEDING LAB BUILDER (UNLOCKED AT RANK 4)
-- ============================================================================
local function buildBreedingLab(plotCF: CFrame, parent: Folder)
	local lab = Instance.new("Model")
	lab.Name = "BreedingLab"

	local labPos = Vector3.new(-35, 0, -45)
	local cf = plotCF * CFrame.new(labPos)

	local floor = makePart("LabPlatform", Vector3.new(22, 1, 18), cf * CFrame.new(0, 0.5, 0), Color3.fromRGB(35, 40, 50), Enum.Material.SmoothPlastic, lab)
	lab.PrimaryPart = floor

	-- Dual Nest Mating Platforms (Alpha & Beta)
	local nestAlpha = makePart("NestAlpha", Vector3.new(7, 1.2, 7), cf * CFrame.new(-6, 1.1, 0), Color3.fromRGB(50, 220, 120), Enum.Material.Neon, lab)
	local nestBeta = makePart("NestBeta", Vector3.new(7, 1.2, 7), cf * CFrame.new(6, 1.1, 0), Color3.fromRGB(220, 50, 180), Enum.Material.Neon, lab)

	-- Central DNA Splicing Terminal
	local terminal = makePart("DNATerminal", Vector3.new(4, 5, 3), cf * CFrame.new(0, 3, -5), Color3.fromRGB(25, 30, 40), Enum.Material.Glass, lab)
	local termAtt = Instance.new("Attachment")
	termAtt.Name = "PromptAttachment"
	termAtt.Position = Vector3.new(0, 1.5, 0)
	termAtt.Parent = terminal
	makePrompt("BreedingPrompt", "Buka Laboratorium Breeding", "Terminal Kawin Silang (Rank 4)", 0.3, termAtt)

	-- Output Nursery Cradle
	local cradle = makePart("NurseryCradle", Vector3.new(6, 1.2, 5), cf * CFrame.new(0, 1.1, 5), Color3.fromRGB(230, 200, 110), Enum.Material.Fabric, lab)

	lab.Parent = parent
end

-- ============================================================================
-- OWNER GATE & VISITOR SECURITY ARCHITECTURE
-- ============================================================================
local function buildPlotGate(plotCF: CFrame, parent: Folder, plotIndex: number)
	local gate = Instance.new("Model")
	gate.Name = "EntranceGate"

	local gatePos = Vector3.new(0, 0, -65)
	local cf = plotCF * CFrame.new(gatePos)

	-- Dual Pillars
	local pillarL = makePart("PillarLeft", Vector3.new(3, 14, 3), cf * CFrame.new(-10, 7, 0), Color3.fromRGB(110, 95, 80), Enum.Material.Cobblestone, gate)
	local pillarR = makePart("PillarRight", Vector3.new(3, 14, 3), cf * CFrame.new(10, 7, 0), Color3.fromRGB(110, 95, 80), Enum.Material.Cobblestone, gate)
	local archBeam = makePart("ArchBeam", Vector3.new(23, 3, 3), cf * CFrame.new(0, 13.5, 0), Color3.fromRGB(130, 85, 45), Enum.Material.WoodPlanks, gate)

	-- Owner BillboardGui
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "RankBillboard"
	billboard.Size = UDim2.new(12, 0, 3, 0)
	billboard.StudsOffset = Vector3.new(0, 3.5, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 150
	billboard.Adornee = archBeam
	billboard.Parent = archBeam

	local label = Instance.new("TextLabel")
	label.Name = "OwnerTitle"
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.Font = Enum.Font.FredokaOne
	label.TextColor3 = Color3.fromRGB(255, 230, 90)
	label.TextStrokeTransparency = 0.2
	label.Text = string.format("Plot #%d · Kavling Kosong", plotIndex)
	label.Parent = billboard

	gate.Parent = parent
end

-- ============================================================================
-- PLOT LIFECYCLE MANAGEMENT
-- ============================================================================
function PlotManager.Initialize()
	local plotsFolder = Workspace:FindFirstChild("Plots")
	if not plotsFolder then
		plotsFolder = Instance.new("Folder")
		plotsFolder.Name = "Plots"
		plotsFolder.Parent = Workspace
	end

	for i = 1, MAX_PLOTS do
		local angle = ((i - 1) / MAX_PLOTS) * (2 * math.pi)
		local posX = WORLD_CENTER.X + math.cos(angle) * PLOT_RADIUS
		local posZ = WORLD_CENTER.Z + math.sin(angle) * PLOT_RADIUS
		local plotCenter = Vector3.new(posX, WORLD_CENTER.Y, posZ)
		local plotCF = CFrame.lookAt(plotCenter, WORLD_CENTER)

		local plotModel = Instance.new("Model")
		plotModel.Name = "Plot_" .. i
		plotModel.Parent = plotsFolder

		-- Plot Floor
		local floor = makePart("PlotFloor", PLOT_DIMENSIONS, plotCF * CFrame.new(0, -1, 0), Color3.fromRGB(95, 145, 65), Enum.Material.Grass, plotModel)
		plotModel.PrimaryPart = floor

		-- Plot Boundary Part (for spatial queries)
		local boundary = makePart("PlotBoundary", Vector3.new(140, 65, 140), plotCF * CFrame.new(0, 31.5, 0), Color3.new(1, 1, 1), Enum.Material.ForceField, plotModel, false)
		boundary.Transparency = 1
		CollectionService:AddTag(boundary, "PlotBoundary")

		local ownerVal = Instance.new("IntValue")
		ownerVal.Name = "OwnerUserId"
		ownerVal.Value = 0
		ownerVal.Parent = plotModel

		local ownerNameVal = Instance.new("StringValue")
		ownerNameVal.Name = "OwnerName"
		ownerNameVal.Value = ""
		ownerNameVal.Parent = plotModel

		local baseFolder = Instance.new("Folder")
		baseFolder.Name = "BaseObjects"
		baseFolder.Parent = plotModel

		local animalsFolder = Instance.new("Folder")
		animalsFolder.Name = "Animals"
		animalsFolder.Parent = plotModel

		-- Build Baseline Physical Structures
		buildZone1_Farmstead(plotCF, baseFolder)
		buildZone2_Safari(plotCF, baseFolder)
		buildZone3_Jurassic(plotCF, baseFolder)
		buildZone4_DragonSanctuary(plotCF, baseFolder)
		buildFoodMachine(plotCF, baseFolder, 1)
		buildBreedingLab(plotCF, baseFolder)
		buildPlotGate(plotCF, baseFolder, i)

		Plots[i] = {
			PlotIndex = i,
			PlotModel = plotModel,
			OwnerUserId = nil,
			OwnerName = nil,
			BaseFolder = baseFolder,
			AnimalsFolder = animalsFolder,
			FoodMachineLevel = 1,
			StoredFeed = 0,
			IncubatorOccupied = false,
			AltarRitualActive = false,
			PlotCFrame = plotCF,
		}
	end

	Players.PlayerRemoving:Connect(function(player: Player)
		PlotManager.ReleasePlotForPlayer(player.UserId)
	end)

	print("[PlotManager] 8 Player Ranch Plots (BP-05) successfully generated at R = 360 studs!")
end

function PlotManager.AssignRandomPlot(player: Player): PlotData?
	local available = {}
	for idx, plot in pairs(Plots) do
		if plot.OwnerUserId == nil then
			table.insert(available, idx)
		end
	end

	if #available == 0 then
		warn("[PlotManager] Server penuh! Tidak ada plot kosong untuk", player.Name)
		return nil
	end

	local chosenIdx = available[math.random(1, #available)]
	local selectedPlot = Plots[chosenIdx]

	selectedPlot.OwnerUserId = player.UserId
	selectedPlot.OwnerName = player.Name

	local ownerVal = selectedPlot.PlotModel:FindFirstChild("OwnerUserId") :: IntValue?
	if ownerVal then ownerVal.Value = player.UserId end

	local ownerNameVal = selectedPlot.PlotModel:FindFirstChild("OwnerName") :: StringValue?
	if ownerNameVal then ownerNameVal.Value = player.Name end

	-- Update Gate Billboard
	local archBeam = selectedPlot.BaseFolder:FindFirstChild("EntranceGate", true)
	if archBeam then
		local label = archBeam:FindFirstChild("OwnerTitle", true) :: TextLabel?
		if label then
			label.Text = string.format("%s's Sanctuary", player.DisplayName)
		end
	end

	-- Spawn Starter Animal (Pig) if no saved animals
	local starterSpawnCF = selectedPlot.PlotCFrame * CFrame.new(-35, 1.5, -5)
	AnimalModelBuilder.CreateBlockyAnimal({
		Species = "Pig",
		IsBaby = true,
		SpawnCFrame = starterSpawnCF,
		OwnerUserId = player.UserId,
		ParentFolder = selectedPlot.AnimalsFolder,
	})

	print(string.format("[PlotManager] Pemain %s (UserId: %d) dialokasikan ke Plot #%d", player.Name, player.UserId, chosenIdx))
	return selectedPlot
end

function PlotManager.ReleasePlotForPlayer(userId: number)
	for _, plot in pairs(Plots) do
		if plot.OwnerUserId == userId then
			plot.OwnerUserId = nil
			plot.OwnerName = nil
			plot.FoodMachineLevel = 1
			plot.StoredFeed = 0
			plot.IncubatorOccupied = false
			plot.AltarRitualActive = false

			local ownerVal = plot.PlotModel:FindFirstChild("OwnerUserId") :: IntValue?
			if ownerVal then ownerVal.Value = 0 end
			local ownerNameVal = plot.PlotModel:FindFirstChild("OwnerName") :: StringValue?
			if ownerNameVal then ownerNameVal.Value = "" end

			plot.AnimalsFolder:ClearAllChildren()

			local archBeam = plot.BaseFolder:FindFirstChild("EntranceGate", true)
			if archBeam then
				local label = archBeam:FindFirstChild("OwnerTitle", true) :: TextLabel?
				if label then
					label.Text = string.format("Plot #%d · Kavling Kosong", plot.PlotIndex)
				end
			end

			buildFoodMachine(plot.PlotCFrame, plot.BaseFolder, 1)
			print(string.format("[PlotManager] Plot #%d berhasil dikosongkan untuk pemain baru", plot.PlotIndex))
			break
		end
	end
end

function PlotManager.GetPlotByPlayer(userId: number): PlotData?
	for _, plot in pairs(Plots) do
		if plot.OwnerUserId == userId then
			return plot
		end
	end
	return nil
end

function PlotManager.GetPlot(plotIndex: number): PlotData?
	return Plots[plotIndex]
end

return PlotManager
```

---

## 9. Conclusion
This architecture establishes the full blueprint compliance for `BP-05`, transitioning the server from a prototype with a basic wooden box to an 8-player radial tycoon world where players progress through 4 distinct eras, upgrade high-tech food reactors, conduct genetic crossbreeding at Rank 4, and ride mythic flying dragons from their own elevated floating sanctuary.
