# Physical Blueprint Specifications: Central Grand Plaza & 4 Outer Biomes
**Milestone:** M2 (Level & Plot Architecture)  
**Author:** Milestone 2 Spec Miner 1 (`teamwork_preview_spec_miner_m2_1`)  
**Target Engine:** Roblox Luau (`--!strict`), Rojo 7+  
**Canonical Sources:** `ORIGINAL_REQUEST.md`, `projects/peternakan-tycoon/GDD.md`, `PROJECT.md`, `tools/render-ranch-assets.mjs`, `assets/blueprint-central-plaza-3d.svg`, `assets/map-blueprint.svg`, `GEMINI.md`, `game_dev.md`

---

## 1. Executive Summary & Coordinate System Architecture

The world of **Ranch Masters: From Farmstead to Dino & Dragon Sanctuary** is laid out in a strict **Hub-and-Spoke Radial** coordinate system bounded by $1200 \times 1200$ studs:
- **World Origin:** `(0, 0, 0)` with nominal ground plane at $Y = 0$.
- **Central Grand Plaza (`BP-01` to `BP-04`):** Spans $300 \times 300 \times 45$ studs centered at `(0, 2, 0)`.
- **8 Radial Bridges:** Width 20 studs, Length 180 studs, extending from the Plaza perimeter at radius $r = 150$ studs to the plot ring at radius $r = 330$ studs.
- **8 Player Ranch Plots (`BP-05`):** $140 \times 140 \times 65$ studs centered at radius $R = 360$ studs at 8 radial angles $\theta \in \{0, \frac{\pi}{4}, \frac{\pi}{2}, \frac{3\pi}{4}, \pi, \frac{5\pi}{4}, \frac{3\pi}{2}, \frac{7\pi}{4}\}$.
- **4 Outer Exploration Biomes:** Occupy the map extremities between $r = 450$ and $r = 600$ studs in the cardinal directions:
  - **South Meadow:** $X \in [-450, 450]$, $Z \in [450, 600]$
  - **East Forest:** $X \in [450, 600]$, $Z \in [-450, 450]$
  - **North Crater:** $X \in [-450, 450]$, $Z \in [-600, -450]$
  - **West Dragonspine:** $X \in [-600, -450]$, $Z \in [-450, 450]$

All physical interactive elements adhere strictly to `game_dev.md` anti-camera culling standards: every `ProximityPrompt` is childed to an `Attachment` positioned at human eye level ($Y \approx +2.5$ to $+3.5$ studs from ground/counter surface), with `RequiresLineOfSight = false`.

---

## 2. BP-01: Central Grand Plaza & 8 Radial Bridges

### 2.1 Plaza Floor & Foundation Hierarchy
- **Parent Container:** `Workspace.World.Plaza.BP01_CentralPlaza`
- **Plaza Main Foundation (`PlazaBase`):**
  - Dimensions: `Vector3.new(300, 4, 300)`
  - Position: `Vector3.new(0, 2, 0)` (Top surface at $Y = 4$)
  - Material: `Enum.Material.Cobblestone`
  - Color: `Color3.fromRGB(35, 58, 92)` (Deep Bluestone Cobblestone)
  - Anchored: `true`, CanCollide: `true`, CanQuery: `true`, CastShadow: `true`
  - CollisionGroup: `"Default"`
- **Inner Octagonal Paver Promenade (`InnerOctagon`):**
  - Dimensions: `Vector3.new(210, 0.6, 210)`
  - Position: `Vector3.new(0, 4.3, 0)`
  - Material: `Enum.Material.Slate`
  - Color: `Color3.fromRGB(48, 78, 118)` (Royal Blue Pavers)
  - Anchored: `true`, CanCollide: `true`
- **4 Cardinal Axial Boulevards (`RoadNorth`, `RoadSouth`, `RoadEast`, `RoadWest`):**
  - Dimensions:
    - North/South Roads: `Vector3.new(28, 0.4, 75)` at `(0, 4.4, ±112.5)`
    - East/West Roads: `Vector3.new(75, 0.4, 28)` at `(±112.5, 4.4, 0)`
  - Material: `Enum.Material.SmoothPlastic` / `Concrete`
  - Color: `Color3.fromRGB(58, 90, 135)`

### 2.2 Golden Dragon Fountain (Landmark Centerpiece & Spawn Point)
- **Model Name:** `GoldenDragonFountain` at `(0, 4, 0)`
- **Fountain Basin Rim (`FountainRim`):**
  - Shape: Cylinder / Octagonal Extrusion
  - Dimensions: `Vector3.new(42, 3.5, 42)`
  - Position: `Vector3.new(0, 5.75, 0)`
  - Material: `Enum.Material.Marble`
  - Color: `Color3.fromRGB(215, 225, 240)` (Pure White Veined Marble)
- **Fountain Water Basin (`FountainWater`):**
  - Dimensions: `Vector3.new(38, 2.8, 38)`
  - Position: `Vector3.new(0, 5.9, 0)`
  - Material: `Enum.Material.Glass` (or `Neon` with 0.35 transparency)
  - Color: `Color3.fromRGB(56, 225, 255)` (Electric Azure Water)
  - Particles: `ParticleEmitter` emitting upward gentle water spray (Rate: 15, Speed: 6-10, Lifetime: 1.5s)
- **Pedestal Column (`FountainPedestal`):**
  - Dimensions: `Vector3.new(12, 10, 12)`
  - Position: `Vector3.new(0, 11, 0)`
  - Material: `Enum.Material.Marble`
  - Color: `Color3.fromRGB(230, 235, 245)`
- **Golden Dragon Statue (`GoldenDragonStatue`):**
  - Dimensions: `Vector3.new(10, 14, 12)`
  - Position: `Vector3.new(0, 23, 0)`
  - Material: `Enum.Material.Metal`
  - Color: `Color3.fromRGB(255, 205, 45)` (Gilded Royal Gold)
  - PointLight: Range 20, Brightness 2.5, Color `Color3.fromRGB(255, 215, 60)`
- **Statue Golden Wings (`DragonWingL`, `DragonWingR`):**
  - Dimensions: `Vector3.new(18, 1.8, 8)` each
  - Positions: `Vector3.new(-10, 26, 0)` (Rot: `0, 0, 22°`) and `Vector3.new(10, 26, 0)` (Rot: `0, 0, -22°`)
  - Material: `Enum.Material.Neon`
  - Color: `Color3.fromRGB(255, 215, 60)`
- **Central World Spawn Location (`PlazaSpawnLocation`):**
  - Class: `SpawnLocation`
  - Size: `Vector3.new(12, 1, 12)`
  - Position: `Vector3.new(0, 4.5, -28)` (In front of fountain)
  - Enabled: `true`, Neutral: `true`, Duration: 0, Transparency: 1

### 2.3 8 Radial Bridges Connecting Plaza to Plot Rings
- **Folder Name:** `Workspace.World.Plaza.BP01_CentralPlaza.Bridges`
- **Bridge Geometry:**
  - Radial Extent: From $r_{start} = 150$ studs to $r_{end} = 330$ studs.
  - Length: 180 studs along the radial vector.
  - Width: 20 studs perpendicular to radial vector.
  - Deck Thickness: 3 studs.
  - Midpoint Radius: $r_{mid} = 240$ studs.
  - Deck Surface Height: $Y = 4.5$ (matching plaza deck).
- **8 Radial Angles & Coordinates ($\theta_i = (i-1) \times 45^\circ$):**

| Bridge # | Target Plot | Angle $\theta$ | Midpoint $(X, Y, Z)$ | CFrame Orientation |
|---|---|---|---|---|
| `Bridge_1` | Plot 1 (E) | $0^\circ$ | `(240, 3, 0)` | `CFrame.new(240, 3, 0) * CFrame.Angles(0, -math.pi/2, 0)` |
| `Bridge_2` | Plot 2 (SE) | $45^\circ$ | `(169.71, 3, 169.71)` | `CFrame.new(169.71, 3, 169.71) * CFrame.Angles(0, -math.pi/4, 0)` |
| `Bridge_3` | Plot 3 (S) | $90^\circ$ | `(0, 3, 240)` | `CFrame.new(0, 3, 240) * CFrame.Angles(0, 0, 0)` |
| `Bridge_4` | Plot 4 (SW) | $135^\circ$ | `(-169.71, 3, 169.71)` | `CFrame.new(-169.71, 3, 169.71) * CFrame.Angles(0, math.pi/4, 0)` |
| `Bridge_5` | Plot 5 (W) | $180^\circ$ | `(-240, 3, 0)` | `CFrame.new(-240, 3, 0) * CFrame.Angles(0, math.pi/2, 0)` |
| `Bridge_6` | Plot 6 (NW) | $225^\circ$ | `(-169.71, 3, -169.71)` | `CFrame.new(-169.71, 3, -169.71) * CFrame.Angles(0, 3*math.pi/4, 0)` |
| `Bridge_7` | Plot 7 (N) | $270^\circ$ | `(0, 3, -240)` | `CFrame.new(0, 3, -240) * CFrame.Angles(0, math.pi, 0)` |
| `Bridge_8` | Plot 8 (NE) | $315^\circ$ | `(169.71, 3, -169.71)` | `CFrame.new(169.71, 3, -169.71) * CFrame.Angles(0, -3*math.pi/4, 0)` |

- **Bridge Component Parts per Bridge:**
  - `Deck`: Size `Vector3.new(20, 3, 180)`, Material `Enum.Material.WoodPlanks`, Color `Color3.fromRGB(75, 105, 145)`.
  - `RailingLeft` & `RailingRight`: Size `Vector3.new(1.2, 4.5, 180)` positioned at $X_{rel} = \pm 9.4$, Material `Enum.Material.Wood`, Color `Color3.fromRGB(165, 115, 65)`.
  - `BalustradePosts`: 6 decorative vertical posts along each side (spaced every 36 studs), Size `Vector3.new(2, 6, 2)`, topped with glowing lantern lamps (`Color3.fromRGB(255, 235, 150)`, Neon, PointLight Range 12).
  - `SupportPillars`: 3 concrete foundation pillars extending downward to base terrain ($Y = 0$ to $Y = 3$), Size `Vector3.new(16, 6, 6)`.

---

## 3. BP-02: Beast & Egg Emporium

### 3.1 Overview & Footprint
- **Model Name:** `Workspace.World.Plaza.BP02_BeastAndEggEmporium`
- **Location:** Centered at `(-95, 4, -75)` (Plaza North-West quadrant)
- **Envelope:** $75 \times 40 \times 80$ studs total architectural footprint
- **Function:** Main retail emporium for obtaining animals across all 4 Eras.

### 3.2 Wing Architecture & Parts Breakdown

#### Wing 1: Common Nursery (Farmstead & Wild Safari)
- **Placement:** Western wing at `(-118, 4, -75)`
- **Dimensions:** $32 \times 24 \times 36$ studs
- **Main Walls (`NurseryBarnBody`):**
  - Dimensions: `Vector3.new(28, 18, 32)`
  - Position: `Vector3.new(-118, 13, -75)`
  - Material: `Enum.Material.WoodPlanks`
  - Color: `Color3.fromRGB(155, 95, 52)` (Rustic Barnwood)
- **Gambrel Roof (`NurseryRoof`):**
  - Dimensions: `Vector3.new(30, 6, 34)`
  - Position: `Vector3.new(-118, 25, -75)`
  - Material: `Enum.Material.SmoothPlastic`
  - Color: `Color3.fromRGB(215, 55, 45)` (Barn Crimson Red)
- **Front Counter & Display Pens:**
  - Counter desk: Size `Vector3.new(16, 3.5, 3)` at `(-106, 5.75, -75)`
  - Material: `Enum.Material.Wood`, Color `Color3.fromRGB(110, 70, 35)`
  - Display baby models: Non-interactive miniature `Baby_Chicken` and `Baby_Pig` in hay pens.
- **Interaction Attachment & ProximityPrompt:**
  - Attachment: `PromptAttachment` at `(-106, 7.5, -75)` (Chest height)
  - ProximityPrompt:
    - Name: `NurseryShopPrompt`
    - ActionText: `"Beli Bibit Ternak"`
    - ObjectText: `"Kios Bibit Desa (Era 1 & 2)"`
    - KeyboardKeyCode: `Enum.KeyCode.E`
    - HoldDuration: `0.2`
    - MaxActivationDistance: `10`
    - RequiresLineOfSight: `false`

#### Wing 2: Dino Incubators / Fossil Lab (Jurassic Valley)
- **Placement:** Northern wing at `(-95, 4, -102)`
- **Dimensions:** $34 \times 28 \times 30$ studs
- **Lab Base & Walls (`DinoLabBody`):**
  - Dimensions: `Vector3.new(30, 16, 26)`
  - Position: `Vector3.new(-95, 12, -102)`
  - Material: `Enum.Material.Basalt` / `Slate`
  - Color: `Color3.fromRGB(55, 60, 70)` (Prehistoric Slate)
- **Geodesic Glass Incubator Dome (`DinoDome`):**
  - Dimensions: `Vector3.new(26, 12, 22)`
  - Position: `Vector3.new(-95, 22, -102)`
  - Material: `Enum.Material.Glass` / `Neon`
  - Color: `Color3.fromRGB(249, 115, 22)` (Translucent Thermal Amber)
- **3 Thermal Fossil Incubator Pods:**
  - Positioned at `(-95 ± 8, 7, -102)`
  - Dimensions: `Vector3.new(4, 6, 4)`
  - Material: `Enum.Material.Neon`, Color: `Color3.fromRGB(251, 146, 60)`
- **Interaction Attachment & ProximityPrompt:**
  - Attachment: `PromptAttachment` at `(-95, 7.5, -90)` (Console surface)
  - ProximityPrompt:
    - Name: `DinoShopPrompt`
    - ActionText: `"Beli Fosil Telur Dino"`
    - ObjectText: `"Laboratorium Fosil Purba (Era 3)"`
    - KeyboardKeyCode: `Enum.KeyCode.E`
    - HoldDuration: `0.2`
    - MaxActivationDistance: `10`
    - RequiresLineOfSight: `false`

#### Wing 3: Dragon Altar / Mythic Temple (Mythic Sanctuary)
- **Placement:** Southern wing at `(-95, 4, -48)`
- **Dimensions:** $32 \times 36 \times 30$ studs
- **Obsidian Gothic Sanctum Body (`DragonSanctumBody`):**
  - Dimensions: `Vector3.new(28, 22, 26)`
  - Position: `Vector3.new(-95, 15, -48)`
  - Material: `Enum.Material.Slate`
  - Color: `Color3.fromRGB(35, 30, 48)` (Midnight Obsidian)
- **Astral Spire Peak (`DragonAltarSpire`):**
  - Dimensions: `Vector3.new(10, 14, 10)`
  - Position: `Vector3.new(-95, 33, -48)`
  - Material: `Enum.Material.Neon`
  - Color: `Color3.fromRGB(168, 85, 247)` (Astral Mana Purple)
  - PointLight: Range 25, Brightness 3, Color `Color3.fromRGB(192, 132, 252)`
- **Floating Astral Summoning Altar (`AltarCore`):**
  - Dimensions: `Vector3.new(8, 3, 8)`
  - Position: `Vector3.new(-95, 6.5, -48)`
  - Material: `Enum.Material.Neon`, Color: `Color3.fromRGB(192, 132, 252)`
- **Interaction Attachment & ProximityPrompt:**
  - Attachment: `PromptAttachment` at `(-95, 7.5, -58)`
  - ProximityPrompt:
    - Name: `DragonShopPrompt`
    - ActionText: `"Panggil Telur Naga & Mitologi"`
    - ObjectText: `"Kuil Altar Naga (Era 4)"`
    - KeyboardKeyCode: `Enum.KeyCode.E`
    - HoldDuration: `0.3`
    - MaxActivationDistance: `10`
    - RequiresLineOfSight: `false`

### 3.3 NPC Pak Budi Interaction Spot
- **NPC Model Name:** `PakBudi_NPC` (parented to `BP02_BeastAndEggEmporium`)
- **Location:** Front foyer at `(-84, 4, -75)` (facing East toward central fountain)
- **HumanoidRootPart:**
  - Size: `Vector3.new(2, 2, 1)`
  - Position: `Vector3.new(-84, 7, -75)`
  - Anchored: `true`, CanCollide: `false`
- **Rig Parts:** Standard R6 blocky humanoid mesh with straw hat, plaid work shirt (`Color3.fromRGB(56, 125, 200)`), work trousers (`Color3.fromRGB(120, 75, 40)`).
- **Overhead NameTag (`BillboardGui`):**
  - Sizing: `Size = UDim2.fromScale(5, 1.6)`, `StudsOffset = Vector3.new(0, 3.2, 0)`
  - TextLabel: `TextScaled = true`, `Font = Enum.Font.GothamBold`, `TextColor3 = Color3.fromRGB(254, 240, 138)`
  - Line 1: `"Pak Budi"`
  - Line 2: `"Kepala Peternak & Pedagang Bibit"`
  - Constraint: `UIAspectRatioConstraint` (Aspect ratio: 3.125)
- **Attachment-parented ProximityPrompt:**
  - Attachment: `Attachment` parented to `HumanoidRootPart` at offset `Vector3.new(0, 0, -1.2)` (chest level facing players)
  - ProximityPrompt:
    - Name: `TalkPrompt`
    - ActionText: `"Bicara"`
    - ObjectText: `"Pak Budi"`
    - KeyboardKeyCode: `Enum.KeyCode.E`
    - HoldDuration: `0.2`
    - MaxActivationDistance: `10`
    - RequiresLineOfSight: `false`

---

## 4. BP-03: Grand Weighbridge & Royal Bounty Board

### 4.1 Overview & Footprint
- **Model Name:** `Workspace.World.Plaza.BP03_GrandWeighbridge`
- **Location:** Centered at `(95, 4, -75)` (Plaza North-East quadrant)
- **Footprint:** $70 \times 32 \times 70$ studs
- **Function:** Authoritative livestock sale terminal, live digital scale measurement, and 15-minute rotating Royal Bounty matching terminal.

### 4.2 60×60 Scale Platform Architecture
- **Scale Foundation Pit (`ScalePit`):**
  - Dimensions: `Vector3.new(64, 2.5, 64)`
  - Position: `Vector3.new(95, 2.75, -75)`
  - Material: `Enum.Material.Slate` / `Cobblestone`, Color `Color3.fromRGB(45, 55, 70)`
- **Steel Scale Plate (`ScaleSteelPlate`):**
  - Dimensions: `Vector3.new(60, 1.5, 60)`
  - Position: `Vector3.new(95, 4.25, -75)` (Walkable scale surface at $Y = 5.0$)
  - Material: `Enum.Material.DiamondPlate`
  - Color: `Color3.fromRGB(71, 85, 105)` (Heavy Industrial Slate Gray)
  - Anchored: `true`, CanCollide: `true`, CanQuery: `true`
  - CollisionGroup: `"Default"`
- **Glowing Neon Edge Bezel (`ScaleFrameGlow`):**
  - 4 Perimeter borders (Width 1, Height 1.8, Length 60)
  - Positions: `(95 ± 29.5, 4.4, -75)` and `(95, 4.4, -75 ± 29.5)`
  - Material: `Enum.Material.Neon`
  - Color: `Color3.fromRGB(250, 204, 21)` (Golden Neon Warning Line)
- **4 Hydraulic Corner Suspension Pistons (`ScalePiston1..4`):**
  - Cylinders of size `Vector3.new(3.5, 4.5, 3.5)` at `(95 ± 28, 3.5, -75 ± 28)`
  - Material: `Enum.Material.Metal`, Color: `Color3.fromRGB(120, 130, 145)`
- **2 Entrance Ramps (West & East):**
  - WedgeParts of size `Vector3.new(6, 1.0, 24)` at `(62, 4.5, -75)` and `(128, 4.5, -75)`
  - Material: `Enum.Material.DiamondPlate`, Color: `Color3.fromRGB(90, 100, 115)`
- **Scale Control Terminal & Sale Prompt:**
  - Control Podium Part: Size `Vector3.new(3, 4, 2)` at `(95, 6.0, -43)`
  - Attachment: `ScalePromptAttachment` at `Vector3.new(0, 1.5, 0)`
  - ProximityPrompt:
    - Name: `WeighSalePrompt`
    - ActionText: `"Timbang & Jual Hewan"`
    - ObjectText: `"Grand Weighbridge"`
    - KeyboardKeyCode: `Enum.KeyCode.E`
    - HoldDuration: `0.5`
    - MaxActivationDistance: `12`
    - RequiresLineOfSight: `false`

### 4.3 Digital Weight & Payout Readout Billboard
- **Gantry Framework:**
  - 2 Heavy Industrial Steel Gantry Towers: Size `Vector3.new(3.5, 26, 3.5)` at `(128, 15, -95)` and `(128, 15, -55)`
  - Cross-beam Header: Size `Vector3.new(4, 3.5, 44)` at `(128, 27, -75)`
  - Material: `Enum.Material.Metal`, Color: `Color3.fromRGB(35, 45, 60)`
- **Billboard Screen Part (`DigitalDisplay`):**
  - Dimensions: `Vector3.new(1.2, 16, 40)`
  - Position: `Vector3.new(125.8, 18, -75)`
  - Material: `Enum.Material.SmoothPlastic`, Color: `Color3.fromRGB(12, 18, 14)`
- **SurfaceGui Interface:**
  - Parent: `DigitalDisplay`, Face: `Enum.NormalId.West` (facing scale)
  - SizingMode: `PixelsPerStud`, `PixelsPerStud = 50`
  - Elements:
    - Title Banner: `"TIMBANGAN KERAJAAN · GRAND WEIGHBRIDGE"` (Gold, TextScaled = true)
    - Value Line 1: `"HEWAN TERPILIH: [Ayam / Sapi / T-Rex / Dragon]"`
    - Value Line 2: `"BERAT TERUKUR: [00.00] KG  (RASIO: [0.00]x)"`
    - Value Line 3: `"MUTASI: [Normal / SpottedGold / CosmicVoid] ([0.0]x)"`
    - Value Line 4: `"TOTAL HARGA JUAL: $[000,000,000] CASH"` (Bright Green Neon, TextScaled = true)

### 4.4 Rotating 15-Minute Royal Bounty Board
- **Model Name:** `RoyalBountyBoard` (adjacent to weighbridge at `(95, 4, -42)`)
- **Signboard Frame (`BountyBoardFrame`):**
  - Dimensions: `Vector3.new(24, 14, 2.5)`
  - Position: `Vector3.new(95, 12, -42)`
  - Material: `Enum.Material.WoodPlanks`, Color: `Color3.fromRGB(70, 45, 25)`
  - Border: Gilded dragon corner reliefs, Material `Enum.Material.Neon`, Color `Color3.fromRGB(245, 158, 11)`
- **SurfaceGui Interface:**
  - Parent: `BountyBoardFrame`, Face: `Enum.NormalId.South` (facing plaza walkway)
  - Header: `"👑 PAPAN KONTRAK PESANAN SULTAN (ROYAL BOUNTY)"`
  - Multiplier Callout: `"BONUS SPESIAL: 3.0x CASH + 2 SKILL POINTS (SP)"`
  - Active Target Box: `"DICARI: [Spesies Terpilih] DENGAN MUTASI [Mutasi Target]"`
  - Live Countdown Timer: `"ROTASI KONTRAK DALAM: [14:59]"` (Driven by `EventManager.luau`)
- **Attachment & ProximityPrompt:**
  - Attachment: `BountyAttachment` at `(95, 7.5, -40.5)`
  - ProximityPrompt:
    - Name: `BountyClaimPrompt`
    - ActionText: `"Klaim Kontrak Sultan"`
    - ObjectText: `"Papan Kontrak Sultan"`
    - KeyboardKeyCode: `Enum.KeyCode.E`
    - HoldDuration: `0.3`
    - MaxActivationDistance: `10`
    - RequiresLineOfSight: `false`

---

## 5. BP-04: Tamer's Guild Hall & Server Event Stage

### 5.1 Overview & Footprint
- **Model Name:** `Workspace.World.Plaza.BP04_TamersGuildHall`
- **Location:** Centered at `(-95, 4, 75)` (Plaza South-West quadrant)
- **Footprint:** $65 \times 44 \times 70$ studs
- **Function:** Headquarters for Tamer Rank progression (Ranks 1–10), 4-branch Skill Tree allocation, trophy hall, and Server Event Stage.

### 5.2 Guild Hall Architecture & Colonnade
- **Colonnade Steps (`GuildSteps`):**
  - Dimensions: `Vector3.new(58, 3, 66)`
  - Position: `Vector3.new(-95, 2.5, 75)`
  - Material: `Enum.Material.Cobblestone` / `Marble`, Color: `Color3.fromRGB(185, 195, 215)`
- **8 Fluted Marble Pillars:**
  - Arranged along front entrance at $Z = 48$:
  - Dimensions: `Vector3.new(3, 24, 3)` each
  - Material: `Enum.Material.Marble`, Color: `Color3.fromRGB(235, 240, 248)`
- **Grand Hall Body (`GuildHallBody`):**
  - Dimensions: `Vector3.new(50, 26, 56)`
  - Position: `Vector3.new(-95, 16, 76)`
  - Material: `Enum.Material.Slate`
  - Color: `Color3.fromRGB(75, 55, 135)` (Royal Amethyst Slate)
- **Gilded Pediment & Roof (`GuildRoof`):**
  - Dimensions: `Vector3.new(54, 7, 60)`
  - Position: `Vector3.new(-95, 30.5, 76)`
  - Material: `Enum.Material.SmoothPlastic`, Color: `Color3.fromRGB(245, 195, 45)`
- **Astral Spire Crystal (`GuildSpire`):**
  - Dimensions: `Vector3.new(6, 12, 6)`
  - Position: `Vector3.new(-95, 39, 76)`
  - Material: `Enum.Material.Neon`, Color: `Color3.fromRGB(192, 132, 252)`
  - PointLight: Range 30, Brightness 3.5

### 5.3 Rank Rewards Counter & 4 Skill Tree Pillars
- **Reception Desk (`RankCounter`):**
  - Dimensions: `Vector3.new(22, 3.5, 4)`
  - Position: `Vector3.new(-95, 5.75, 54)`
  - Material: `Enum.Material.WoodPlanks`, Color: `Color3.fromRGB(115, 65, 35)`
- **Attachment & Rank Prompt:**
  - Attachment: `PromptAttachment` at `(-95, 7.5, 52)`
  - ProximityPrompt:
    - Name: `GuildRankPrompt`
    - ActionText: `"Buka Akademi Rank & Skill"`
    - ObjectText: `"Meja Tamer's Guild"`
    - KeyboardKeyCode: `Enum.KeyCode.E`
    - HoldDuration: `0.2`
    - MaxActivationDistance: `10`
    - RequiresLineOfSight: `false`
- **4 Mastery Skill Pillars in Foyer Arc:**

| Pillar Name | Skill Branch | Position | Size | Neon Color (RGB) |
|---|---|---|---|---|
| `SkillPillar_Nutri` | NutriMastery | `(-108, 12, 60)` | `(2.5, 16, 2.5)` | `(74, 222, 128)` (Emerald) |
| `SkillPillar_Chrono` | ChronoGrowth | `(-100, 12, 60)` | `(2.5, 16, 2.5)` | `(56, 189, 248)` (Sapphire) |
| `SkillPillar_Gene` | GeneSplicing | `(-90, 12, 60)` | `(2.5, 16, 2.5)` | `(192, 132, 252)` (Amethyst) |
| `SkillPillar_Beast` | Beastmastery | `(-82, 12, 60)` | `(2.5, 16, 2.5)` | `(251, 191, 36)` (Topaz) |

### 5.4 Trophy Room & Hall of Fame Leaderboard
- **Inner Gallery Room:** Located at `(-95, 10, 88)`
- **3 Pedestals with Golden Statuettes:**
  - `Trophy_Clucker`: Gilded Chicken statue at `(-106, 6.5, 88)`
  - `Trophy_TRex`: Gilded T-Rex Skull at `(-95, 7.0, 92)`
  - `Trophy_AstralDragon`: Celestial Dragon statuette with halo at `(-84, 7.0, 88)`
- **Hall of Fame Leaderboard Screen:**
  - Dimensions: `Vector3.new(24, 12, 1.2)` at `(-95, 14, 98)`
  - SurfaceGui: `Face = Enum.NormalId.North`, displaying Top Tamers by XP, Net Worth, and Legendary Mutations.

### 5.5 Server Event Stage & 10-Minute Countdown Display
- **Placement:** Southern Plaza axis at `(0, 4, 95)` (Facing North toward fountain)
- **Stage Platform (`EventStageBase`):**
  - Dimensions: `Vector3.new(50, 4, 32)`
  - Position: `Vector3.new(0, 4, 95)` (Surface at $Y = 6.0$)
  - Material: `Enum.Material.WoodPlanks`, Color: `Color3.fromRGB(120, 53, 15)`
- **Electric Cyan Portal Archway (`EventPortalArch`):**
  - Dimensions: `Vector3.new(38, 22, 4)`
  - Position: `Vector3.new(0, 16, 108)`
  - Material: `Enum.Material.Neon`, Color: `Color3.fromRGB(56, 189, 248)`
  - ParticleEmitter: Swirling portal vortex particles
- **Event Status & Countdown Billboard:**
  - Dimensions: `Vector3.new(28, 8, 1.2)`
  - Position: `Vector3.new(0, 24, 108)`
  - SurfaceGui: `Face = Enum.NormalId.North`
  - Elements:
    - Line 1: `"PANGGUNG EVENT SULTAN & BOSS SERANGAN"`
    - Line 2: `"EVENT BERIKUTNYA DALAM: [09:59]"` (Rotates every 10 minutes)
    - Line 3: `"STATUS: SIAGA KERETA SAUDAGAR / NAGA KRISTAL"`
- **Attachment & Interaction Prompt:**
  - Attachment: `EventStageAttachment` at `(0, 7.5, 95)`
  - ProximityPrompt:
    - Name: `EventStagePrompt`
    - ActionText: `"Periksa Jadwal Event"`
    - ObjectText: `"Panggung Event Sultan"`
    - HoldDuration: `0.2`
    - MaxActivationDistance: `12`
    - RequiresLineOfSight: `false`

---

## 6. 4 Outer Exploration Biomes ($1200 \times 1200$ Boundary)

### 6.1 Biome Map Overview & Partitioning

```
                             Z = -600 (NORTH)
                  +-----------------------------------+
                  |      NORTH: JURASSIC CRATER       |
                  |     Basalt, Lava & Geysers        |
                  |    (+25% Dino Growth Trigger)     |
                  +-----------------------------------+
                  |                 |                 |
  WEST:           |                 |                 |           EAST:
  DRAGONSPINE     |   PLOTS 1..8    |   PLOTS 1..8    |           EMERALD FOREST
  CRYSTAL PEAKS   |   (R = 360)     |   (R = 360)     |           Canopy & Logs
  Amethyst Spire  |                 |                 |           (Agility Track
  & Sky Rings     |        CENTRAL PLAZA (0,0)        |           & Meat Chests)
  (Flying Mounts) |                 |                 |
                  |                 |                 |
                  +-----------------------------------+
                  |       SOUTH: WINDMILL MEADOW      |
                  |     Rolling Hills & Windmills     |
                  |  (+50% Leash Happiness Trigger)  |
                  +-----------------------------------+
                             Z = +600 (SOUTH)
```

### 6.2 South Meadow (Padang Rumput Kincir Angin)
- **Boundary Range:** $X \in [-450, 450]$, $Z \in [450, 600]$, $Y \in [0, 60]$
- **Visual Scenery & Parts:**
  - 6 Rolling Hills: Ellipsoid parts / smooth stepped wedges (Diameter 60–120 studs, Height 8–18 studs), Material `Enum.Material.Grass`, Color `Color3.fromRGB(86, 152, 63)`.
  - 2 Grand Dutch Windmills:
    - Windmill 1 at `(-150, 20, 525)`: Octagonal base $18 \times 40 \times 18$, WoodPlanks `Color3.fromRGB(140, 95, 55)`, 4 Rotor Blades (wingspan 36 studs, `Color3.fromRGB(240, 235, 220)`).
    - Windmill 2 at `(180, 22, 545)`: Octagonal base $20 \times 44 \times 20$, 4 Rotor Blades (wingspan 40 studs).
  - Wildflower and Sunflower clusters: Scattered across coordinates, Color `Color3.fromRGB(250, 204, 21)` and `Color3.fromRGB(235, 95, 120)`.
- **Gameplay Buff Trigger (`MeadowHappinessZone`):**
  - Class: `Part`
  - Name: `MeadowHappinessZone`
  - Dimensions: `Vector3.new(880, 50, 140)`
  - Position: `Vector3.new(0, 25, 525)`
  - Properties: `Anchored = true`, `CanCollide = false`, `CanTouch = true`, `CanQuery = true`, `Transparency = 1`
  - CollisionGroup: `"Triggers"`
  - **Authoritative Mechanism:**
    - Evaluated via `PlotManager.GetBiomeBuff(position: Vector3) -> string?`
    - When `position.Z >= 450 and math.abs(position.X) <= 450`: returns `"MeadowHappiness"`.
    - `AnimalGrowthAndMutationService.luau` detects this buff on leashed animals: increases Happiness accumulation by **+50%** (multiplies leash delta by 1.5).

### 6.3 East Forest (Hutan Rimba Zamrud)
- **Boundary Range:** $X \in [450, 600]$, $Z \in [-450, 450]$, $Y \in [0, 80]$
- **Visual Scenery & Parts:**
  - 24 Tall Pine Trees: Brown trunks (Diameter 3, Height 28, `Color3.fromRGB(90, 60, 35)`, Wood) + 3 conical needle foliage tiers (Diameter 18, `Color3.fromRGB(30, 85, 45)`, Grass/Leaf).
  - Mossy boulders & slate outcrops: `Color3.fromRGB(60, 75, 65)`, Slate.
  - Agility Track Hurdles: 5 fallen mossy wood logs (Diameter 4, Length 24) placed across paths at $Z = -250, -125, 0, 125, 250$.
- **Interactive Carnivore Meat Chests (`CarnivoreBonusChest`):**
  - 3 Chest models placed along the agility track at:
    - Chest 1: `(515, 3.5, -180)`
    - Chest 2: `(535, 3.5, 0)`
    - Chest 3: `(520, 3.5, 200)`
  - Model Construction:
    - Base box: Size `Vector3.new(4, 3, 3)`, Wood `Color3.fromRGB(110, 70, 35)`, Iron straps `Color3.fromRGB(80, 85, 95)`.
    - Glowing Lock: Size `Vector3.new(0.8, 1.2, 0.4)`, Neon `Color3.fromRGB(245, 158, 11)`.
  - Attachment & ProximityPrompt:
    - Attachment at `Vector3.new(0, 1.8, 0)`
    - ProximityPrompt:
      - Name: `MeatChestPrompt`
      - ActionText: `"Buka Peti Daging Segar"`
      - ObjectText: `"Peti Hutan Rimba"`
      - KeyboardKeyCode: `Enum.KeyCode.E`
      - HoldDuration: `0.5`
      - MaxActivationDistance: `8`
      - RequiresLineOfSight: `false`
  - Authoritative Mechanism: Awards +15 Carnivore Raw Meat feed + 50 Mount XP on touch/open (per-player 5-minute cooldown).

### 6.4 North Crater (Lembah Kawah Jurassic)
- **Boundary Range:** $X \in [-450, 450]$, $Z \in [-600, -450]$, $Y \in [0, 75]$
- **Visual Scenery & Parts:**
  - Jagged Caldera Basalt Ridges: Dark volcanic cliffs `Color3.fromRGB(45, 40, 42)`, `Enum.Material.Basalt`.
  - Magma Trenches: Sinuous ground fissures filled with glowing lava parts `Color3.fromRGB(255, 75, 15)`, `Enum.Material.Neon`, PointLights (Range 18, Brightness 2.5).
  - Prehistoric Fossil Ribcages: 4 giant bone arches spanning pathways `Color3.fromRGB(225, 220, 200)`.
  - 4 Thermal Geyser Steam Chimneys:
    - Chimney 1: `(-220, 5, -525)`
    - Chimney 2: `(-70, 6, -555)`
    - Chimney 3: `(80, 6, -540)`
    - Chimney 4: `(230, 7, -515)`
    - Chimney size: `Vector3.new(8, 6, 8)` with central vertical steam vent.
    - ParticleEmitter: Vertical high-pressure white steam plume shooting 24 studs high.
- **Gameplay Buff Trigger (`JurassicGeyserZone`):**
  - Class: `Part`
  - Name: `JurassicGeyserZone`
  - Dimensions: `Vector3.new(880, 60, 140)`
  - Position: `Vector3.new(0, 30, -525)`
  - Properties: `Anchored = true`, `CanCollide = false`, `CanTouch = true`, `CanQuery = true`, `Transparency = 1`
  - CollisionGroup: `"Triggers"`
  - **Authoritative Mechanism:**
    - Evaluated via `PlotManager.GetBiomeBuff(position: Vector3) -> string?`
    - When `position.Z <= -450 and math.abs(position.X) <= 450`: returns `"JurassicIncubation"`.
    - Accelerates Dino egg incubation countdowns and Dino growth ticks by **+25%** (1.25x tick speed).

### 6.5 West Dragonspine (Puncak Kristal Naga)
- **Boundary Range:** $X \in [-600, -450]$, $Z \in [-450, 450]$, $Y \in [0, 250]$
- **Visual Scenery & Parts:**
  - 8 Sharp Amethyst Monolith Spires: Dark slate spires (`Color3.fromRGB(45, 32, 78)`) rising up to $Y = 160$ studs, crowned with amethyst neon crystals (`Color3.fromRGB(192, 132, 252)`).
  - 4 Floating Sky Sanctum Islands: Drifting rock platforms at altitudes $Y = 85, 115, 140, 175$, with glowing turquoise mana pools (`Color3.fromRGB(56, 189, 248)`).
- **8 Floating Aerial Flight Sky Rings (`SkyRing_1` .. `SkyRing_8`):**

| Ring # | Center Position $(X, Y, Z)$ | Inner Ring Radius | Outer Ring Dimensions | Neon Color (RGB) |
|---|---|---|---|---|
| `SkyRing_1` | `(-480, 85, -280)` | 9 studs | `Vector3.new(24, 24, 2.5)` | `(56, 225, 255)` (Electric Cyan) |
| `SkyRing_2` | `(-520, 110, -180)` | 9 studs | `Vector3.new(24, 24, 2.5)` | `(56, 225, 255)` |
| `SkyRing_3` | `(-550, 135, -80)` | 9 studs | `Vector3.new(24, 24, 2.5)` | `(56, 225, 255)` |
| `SkyRing_4` | `(-530, 155, 0)` | 9 studs | `Vector3.new(24, 24, 2.5)` | `(192, 132, 252)` (Mana Purple) |
| `SkyRing_5` | `(-560, 170, 80)` | 9 studs | `Vector3.new(24, 24, 2.5)` | `(192, 132, 252)` |
| `SkyRing_6` | `(-530, 145, 180)` | 9 studs | `Vector3.new(24, 24, 2.5)` | `(56, 225, 255)` |
| `SkyRing_7` | `(-490, 120, 280)` | 9 studs | `Vector3.new(24, 24, 2.5)` | `(56, 225, 255)` |
| `SkyRing_8` | `(-460, 95, 360)` | 9 studs | `Vector3.new(24, 24, 2.5)` | `(56, 225, 255)` |

- **Sky Ring Construction & Collision Properties:**
  - Frame: Hexagonal / Torus ring frame, `Anchored = true`, `CanCollide = false` (to prevent high-speed flight physics snagging), `Enum.Material.Neon`.
  - Inner Detector Part (`RingDetector`):
    - Dimensions: `Vector3.new(18, 18, 3)`
    - Position: Coincident with ring center
    - `Anchored = true`, `CanCollide = false`, `CanTouch = true`, `CanQuery = true`, `Transparency = 0.9`
    - CollisionGroup: `"Triggers"`
    - Attributes: `RingIndex = number`, `Cooldown = 15`
- **Flight Detection & Buff Mechanism:**
  - Evaluated via `PlotManager.GetBiomeBuff(position: Vector3) -> string?`
  - When `position.X <= -450 and math.abs(position.Z) <= 450`: returns `"DragonFlightXP"`.
  - Passive buff: All players flying a winged mount (Griffin, Phoenix, IceWyvern, InfernoDragon, CosmicDragon) in this airspace gain **+20% Flight XP**.
  - Active Ring Passing: Flying through `RingDetector` plays a chime SFX, flashes the ring to golden neon, and awards **+150 Tamer XP** and **+50 Mana Cash** with a 4-second +20% flight speed burst.

---

## 7. Features Discovered

| # | Category | Feature | Description | Inputs | Outputs | Error Behavior | Discovered Via |
|---|----------|---------|-------------|--------|---------|----------------|----------------|
| 1 | Plaza Foundation | `PlazaBase` & `InnerOctagon` | 300×300×45 bluestone foundation with royal blue octagonal paver promenade | World coordinates `(0, 2, 0)` | Anchored physical geometry | None (Static) | `ORIGINAL_REQUEST.md`, `GDD.md`, `blueprint-central-plaza-3d.svg` |
| 2 | Fountain | `GoldenDragonFountain` | Landmark centerpiece with marble basin, azure neon water, and golden dragon statue with neon wings | World center `(0, 4, 0)` | Physical model + point light | None (Static) | `ORIGINAL_REQUEST.md`, `render-ranch-assets.mjs` |
| 3 | Radial Bridges | 8 Radial Bridges | 20-wide, 180-long radial bridges connecting plaza ($r=150$) to plot ring ($r=330$) | 8 angles $\theta \in [0, 2\pi)$ | 8 `Bridge_1..8` models with balustrades & lanterns | None (Static) | `ORIGINAL_REQUEST.md`, `map-blueprint.svg` |
| 4 | Emporium | `BP02_BeastAndEggEmporium` | 3-wing emporium (Nursery, Dino Dome, Dragon Sanctum) at `(-95, 4, -75)` | Position `(-95, 4, -75)` | 3 shop wings + interaction points | None (Static) | `ORIGINAL_REQUEST.md`, `GDD.md` |
| 5 | NPC | `PakBudi_NPC` | Head rancher NPC at emporium entrance with name tag and dialog prompt | Position `(-84, 4, -75)` | Attachment-parented ProximityPrompt | Clamped if out of range | `ORIGINAL_REQUEST.md`, `game_dev.md` |
| 6 | Weighbridge | `BP03_GrandWeighbridge` | 60×60 industrial steel diamond-plate scale platform with glowing bezel & ramps | Position `(95, 4, -75)` | Scale model + Sale ProximityPrompt | Rejects un-leashed / invalid animals | `ORIGINAL_REQUEST.md`, `GDD.md` |
| 7 | Digital Readout | `DigitalDisplay` Billboard | Gantry billboard displaying live weight, ratio, mutation, and total cash payout | Animal on scale | SurfaceGui dynamic text updates | Shows $0 if scale empty | `ORIGINAL_REQUEST.md`, `GDD.md` |
| 8 | Bounty Board | `RoyalBountyBoard` | Rotating 15-minute bounty contract board awarding 3.0x Cash + 2 SP | Rotating timer & contract | SurfaceGui + Claim ProximityPrompt | Rejects if animal doesn't match contract | `ORIGINAL_REQUEST.md`, `GDD.md` |
| 9 | Guild Hall | `BP04_TamersGuildHall` | Neoclassical hall with 8 pillars, rank counter, 4 mastery pillars, trophy room | Position `(-95, 4, 75)` | Guild model + Rank ProximityPrompt | Rejects rank-up if XP insufficient | `ORIGINAL_REQUEST.md`, `GDD.md` |
| 10 | Event Stage | `ServerEventStage` | 50×4×32 stage with electric cyan portal arch and 10-minute event timer | Position `(0, 4, 95)` | Stage model + Event countdown display | Shows standby status between events | `ORIGINAL_REQUEST.md`, `GDD.md` |
| 11 | Biome 1 | South Windmill Meadow | Rolling hills, 2 Dutch windmills, and +50% leash walk happiness buff zone | Bounds $Z \in [450, 600]$ | Invisible trigger part `MeadowHappinessZone` | Silently ignores non-leashed animals | `ORIGINAL_REQUEST.md`, `GDD.md` |
| 12 | Biome 2 | East Emerald Forest | Pine forest with agility hurdles and 3 bonus carnivore meat chests | Bounds $X \in [450, 600]$ | Agility course + 3 `CarnivoreBonusChest`s | 5-min cooldown if chest already claimed | `ORIGINAL_REQUEST.md`, `GDD.md` |
| 13 | Biome 3 | North Jurassic Crater | Volcanic basalt caldera with lava fissures, 4 steam geysers, +25% dino buff | Bounds $Z \in [-600, -450]$ | Invisible trigger part `JurassicGeyserZone` | Only buffs dinosaur species | `ORIGINAL_REQUEST.md`, `GDD.md` |
| 14 | Biome 4 | West Dragonspine Peaks | Amethyst spires, 4 floating islands, 8 aerial sky rings with flight boost | Bounds $X \in [-600, -450]$ | 8 `SkyRing_1..8` detection rings | Rejects ground animals (winged mount only) | `ORIGINAL_REQUEST.md`, `GDD.md` |

---

## 8. Edge Cases & Boundary Handling

| # | Feature | Input | Observed / Expected Behavior |
|---|---------|-------|------------------------------|
| 1 | Grand Weighbridge | Player steps on scale without an animal | ProximityPrompt shows `"Pilih hewan ternak untuk ditimbang"`, no cash awarded. |
| 2 | Grand Weighbridge | Giant animal (e.g. Apex T-Rex or Cosmic Dragon) steps on scale | 60×60 platform accommodates up to size 30 models without hanging over; Attachment prompt remains at player eye level at the podium. |
| 3 | Radial Bridges | Player/Mounted Beast jumps off bridge railing | Bridge height is $Y = 3.0$ above terrain ($Y = 0$), so player falls 3 studs onto ground below without falling out of world. |
| 4 | Sky Rings | Ground mount (Pig, Cow, T-Rex) walks through ring projected at $Y=85$ | Ground mount cannot reach $Y = 85$ altitude; if launched via physics, `FlightRingTrigger` verifies `animal.FlightCapable == true` before awarding XP. |
| 5 | North Crater Geyser | Player walks baby Chicken or Cow into geyser zone | `PlotManager.GetBiomeBuff` returns `"JurassicIncubation"`, but `AnimalGrowthAndMutationService` only applies tick multiplier if species era is `"Jurassic"` (Tier 5–6). |
| 6 | South Meadow Leash Buff | Animal wanders into meadow without being leashed | Leash distance check in `MountAndRidingServer` verifies active rope constraint before applying +50% happiness gain. |
| 7 | Pak Budi Dialog Prompt | Player stands behind the Emporium back wall | Attachment is positioned in the front foyer with `MaxActivationDistance = 10`; distance culling prevents activation through building walls. |
| 8 | Royal Bounty Board | Bounty timer expires while player has prompt open | Server authoritative timer updates; attempting to claim expired bounty triggers `"Kontrak telah kedaluwarsa!"` feedback. |
| 9 | World Perimeter | Player walks past $X = \pm 600$ or $Z = \pm 600$ | World border forcefield / mountain walls block player from falling into the void. |
| 10 | Multi-animal leashes on Weighbridge | Player enters scale with 3 leashed animals | Scale detects closest animal to scale center or displays selector modal on client to choose which animal to sell. |
