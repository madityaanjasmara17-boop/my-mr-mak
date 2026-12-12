# Specification Analysis & Requirements Survey
# Ranch Masters: From Farmstead to Dino & Dragon Sanctuary

- **Author:** teamwork_preview_explorer (Specification Explorer)
- **Date:** 2026-10-24
- **Working Directory:** `.agents/teamwork/teamwork_preview_explorer_survey_1/`
- **Target Project:** `projects/peternakan-tycoon`
- **Status:** Complete & Authoritative

---

## 1. Executive Summary & Document Control

This survey synthesizes all authoritative project requirements from:
1. `ORIGINAL_REQUEST.md` (Authoritative user scope & deliverables)
2. `projects/peternakan-tycoon/GDD.md` (Game Design Document v2.0.0)
3. `projects/peternakan-tycoon/data/animal-parts.json` (Canonical 18-species 3D part specs & stats)
4. `workspace/2026-10-20_peternakan-tycoon/index.html` & `bestiary.html` & `codebase.html`
5. `C:\Users\Admin\.gemini\GEMINI.md` & `C:\Users\Admin\.gemini\role\game_dev.md` (Mandatory Roblox game development standards)

The project is an 8-player multiplayer fantasy ranch tycoon on Roblox where players evolve through 4 Eras: **Farmstead**, **Wild Safari**, **Jurassic Dinos**, and **Mythic Dragons**. The architecture demands 100% script-generated procedural models stored in `ServerStorage.AnimalTemplates` (54 templates total), procedural `Motor6D` animations across 4 rig architectures, a 1200×1200 radial map with Central Grand Plaza (`BP-01` to `BP-04`) and 8 4-Era plots (`BP-05`), 4 outer exploration biomes, 10 Tamer Ranks, 20 Skill Tree nodes, 9 Adult Mutation Tiers, 3 acquisition flows, 3 monetization flows, and an 8-step interactive FTUE tutorial.

---

## 2. 18 Species Master Catalog across 4 Eras

Every species features 3 template variations (`Baby_<Species>`, `Adult_<Species>`, `Egg_<Species>`), yielding **54 templates** in `ServerStorage.AnimalTemplates`.

### 2.1 Full Species Properties Matrix

| # | Species ID | Display Name (ID) | Alias (EN) | Era | Tier | Rig Style | Min Rank | Buy Method | Buy Price | Base Sell Price | Growth Time | Egg Hatch Time | Feed Req | Diet | Base Wt (kg) | Byproduct (Yield / Interval) | Mountable | Flyable | Ride Speed |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | `Chicken` | Ayam Peternak Emas | Golden Clucker | Era 1 · Ternak Desa | 0 | `BipedalDino` | Rank 1 | Toko Bibit (Langsung) | $25 | $60 | 45s | 0s (Direct) | 15 | Omnivore | 2.5 kg | Telur Ayam ($10 / 20s) | No (Leash) | No | 0 |
| 2 | `Pig` | Babi Lumpur Pink | Starter Mud Pig | Era 1 · Ternak Desa | 1 | `Quadruped` | Rank 1 | Toko Bibit (Starter 1x) | $50 | $150 | 90s (1m30s) | 0s (Direct) | 30 | Omnivore | 60 kg | Jamur Truffle ($25 / 35s) | Yes | No | 16 |
| 3 | `Sheep` | Domba Wol Awan | Cloudwool Sheep | Era 1 · Ternak Desa | 2 | `Quadruped` | Rank 2 | Toko Bibit (Langsung) | $180 | $480 | 150s (2m30s) | 0s (Direct) | 50 | Herbivore | 75 kg | Wol Awan Halus ($65 / 40s) | Yes | No | 17 |
| 4 | `Cow` | Sapi Perah Holstina | Holstein Dairy Cow | Era 1 · Ternak Desa | 2 | `Quadruped` | Rank 2 | Toko Bibit (Langsung) | $550 | $1,600 | 210s (3m30s) | 0s (Direct) | 75 | Herbivore | 450 kg | Susu Segar Murni ($160 / 45s) | Yes | No | 20 |
| 5 | `Goat` | Kambing Gunung Tanduk Baja | Ironhorn Alpine Goat | Era 2 · Satwa Rimba | 3 | `Quadruped` | Rank 3 | Toko Bibit Eksotis | $1,200 | $3,400 | 240s (4m) | 0s (Direct) | 85 | Herbivore | 70 kg | Susu Kambing Etawa ($280 / 45s) | Yes | No | 23 |
| 6 | `Alpaca` | Alpaka Sutra Andes | Royal Silk Alpaca | Era 2 · Satwa Rimba | 3 | `Quadruped` | Rank 3 | Toko Bibit Eksotis | $2,800 | $8,200 | 300s (5m) | 0s (Direct) | 110 | Herbivore | 85 kg | Benang Sutra Emas ($650 / 50s) | Yes | No | 22 |
| 7 | `DireWolf` | Serigala Belantara | Shadowfang Dire Wolf | Era 2 · Satwa Rimba | 4 | `Quadruped` | Rank 3 | Toko Satwa Liar (Besi) | $6,500 | $19,500 | 360s (6m) | 0s (Direct) | 130 | Carnivore | 95 kg | Taring Perak Serigala ($1,400 / 60s) | Yes | No | 28 |
| 8 | `SaberTiger` | Harimau Taring Pedang | Emberstripe Sabertooth | Era 2 · Satwa Rimba | 4 | `Quadruped` | Rank 4 | Toko Satwa Liar (Besi) | $18,000 | $56,000 | 420s (7m) | 0s (Direct) | 160 | Carnivore | 280 kg | Taring Gading Purba ($3,800 / 70s) | Yes | No | 34 |
| 9 | `Velociraptor` | Pyro-Raptor Jambul Api | Crested Velociraptor | Era 3 · Lembah Dino | 5 | `BipedalDino` | Rank 5 | Inkubator Telur Fosil | $45,000 | $140,000 | 480s (8m) | 60s | 190 | Carnivore | 180 kg | Cakar Fosil Raptor ($8,500 / 75s) | Yes | No | 38 |
| 10 | `Triceratops` | Triceratops Perisai 3 Tanduk | Tri-Horn Shieldbeast | Era 3 · Lembah Dino | 5 | `Quadruped` | Rank 5 | Inkubator Telur Fosil | $110,000 | $350,000 | 600s (10m) | 90s | 240 | Herbivore | 4,200 kg | Amber Fosil Purba ($19,000 / 80s) | Yes | No | 24 |
| 11 | `Stegosaurus` | Stegosaurus Lempeng Kristal | Crystalplate Stegosaur | Era 3 · Lembah Dino | 6 | `Quadruped` | Rank 6 | Inkubator Telur Fosil | $260,000 | $820,000 | 720s (12m) | 120s | 300 | Herbivore | 5,000 kg | Pecahan Lempeng Kristal ($42,000 / 90s) | Yes | No | 22 |
| 12 | `TRex` | Tyrannosaurus Rex Purba | Apex Sovereign T-Rex | Era 3 · Lembah Dino | 6 | `BipedalDino` | Rank 6 | Inkubator Telur Fosil | $650,000 | $2,100,000 | 900s (15m) | 150s | 380 | Carnivore | 8,500 kg | Gigi Raja T-Rex ($95,000 / 100s) | Yes | No | 32 |
| 13 | `Unicorn` | Unicorn Cahaya Bintang | Starlight Unicorn | Era 4 · Mitologi & Naga | 7 | `Quadruped` | Rank 7 | Altar Pemanggilan Fabel | $1,500,000 | $4,800,000 | 1080s (18m) | 180s | 420 | Herbivore | 380 kg | Debu Tanduk Bintang ($220,000 / 110s) | Yes | No | 36 |
| 14 | `Griffin` | Griffin Sayap Elang Emas | Sunwing Royal Griffin | Era 4 · Mitologi & Naga | 7 | `WingedQuadruped` | Rank 7 | Altar Pemanggilan Fabel | $3,800,000 | $12,500,000 | 1200s (20m) | 210s | 480 | Carnivore | 520 kg | Bulu Emas Griffin ($550,000 / 120s) | Yes | Yes | 42 |
| 15 | `Phoenix` | Phoenix Api Abadi | Immortal Solar Phoenix | Era 4 · Mitologi & Naga | 8 | `WingedWyvern` | Rank 8 | Altar Pemanggilan Fabel | $6,200,000 | $21,000,000 | 1500s (25m) | 220s | 520 | Omnivore | 310 kg | Bulu Abu Kebangkitan ($950,000 / 125s) | Yes | Yes | 45 |
| 16 | `IceWyvern` | Wyvern Es Kutub | Glacierborne Wyvern | Era 4 · Mitologi & Naga | 8 | `WingedWyvern` | Rank 8 | Altar Telur Naga | $9,500,000 | $32,000,000 | 1800s (30m) | 240s | 560 | Carnivore | 2,400 kg | Sisik Kristal Beku ($1,400,000 / 130s) | Yes | Yes | 46 |
| 17 | `InfernoDragon` | Naga Kaisar Api | Sovereign Magma Dragon | Era 4 · Mitologi & Naga | 9 | `WingedQuadruped` | Rank 9 | Altar Telur Naga Kuno | $28,000,000 | $95,000,000 | 2400s (40m) | 300s | 700 | Carnivore | 6,500 kg | Inti Jantung Magma ($4,200,000 / 150s) | Yes | Yes | 52 |
| 18 | `CosmicDragon` | Naga Kosmik Bintang | Celestial Astral Dragon | Era 4 · Mitologi & Naga | 9 | `WingedQuadruped` | Rank 10 | Altar Kosmik Rank 10 | $85,000,000 | $300,000,000 | 3000s (50m) | 360s | 900 | Omnivore | 9,999 kg | Inti Galaksi Astral ($15,000,000 / 180s) | Yes | Yes | 60 |

---

## 3. Rig Classification & Procedural Motor6D Animation

### 3.1 Rig Styles Breakdown
1. **`Quadruped` (8 Species):** `Pig`, `Sheep`, `Cow`, `Goat`, `Alpaca`, `DireWolf`, `SaberTiger`, `Triceratops`, `Stegosaurus`, `Unicorn`.
   - Gait: 4-legged diagonal gait (Leg1 & Leg4 move in opposition to Leg2 & Leg3).
   - Frequency: 11.5 rad/s, swing amplitude: 36° (ground).
   - Head bob: `sin(clock * 5.75) * 0.09` rad.
2. **`BipedalDino` (3 Species):** `Chicken`, `Velociraptor`, `TRex`.
   - Gait: 2-legged alternating stride with tail balance sway.
   - Frequency: 10.5 rad/s, swing amplitude: 36°.
   - Head bob: `sin(clock * 5.25) * 0.09` rad.
   - Small arms/wings twitch: `sin(clock * 5.0) * 12°`.
3. **`WingedQuadruped` (3 Species):** `Griffin`, `InfernoDragon`, `CosmicDragon`.
   - Gait: 4-legged diagonal walk on ground + 2 wide wings flapping.
   - Flight mode: Wings flap with frequency 9.5 rad/s, amplitude 42°; reduced leg swing 16°.
   - Moving flap: frequency 6.0 rad/s, amplitude 26°.
   - Idle breathing flap: frequency 2.2 rad/s, amplitude 10°.
   - Special Halo (`CosmicDragon`): Motor6D `HaloJoint` continuously rotating at `clock * 1.4` rad/s with a `sin(clock * 2) * 0.08` axial wobble.
4. **`WingedWyvern` (2 Species):** `Phoenix`, `IceWyvern`.
   - Gait: 2 taloned hind legs alternating gait + 2 massive membrane wings.
   - Flight mode: frequency 9.5 rad/s, amplitude 42°.

### 3.2 Required Part Separation & Motor6D Hierarchy
Each model MUST contain physically separated parts according to `animal-parts.json`:
- `Torso` (Root Part for animation, welded to transparent `HumanoidRootPart`)
- `Head` connected via `NeckJoint` (Motor6D, handles breathing, head bobs, eating dips)
- `Snout` / `Beak` (welded to Head)
- `LowerJaw` connected via `JawJoint` (Motor6D, present on Dinos and Dragons for roars & eating)
- `EyeLeft`, `EyeRight` (welded to Head)
- Special head ornaments: `HornLeft`, `HornRight`, `ShieldFrill` (Triceratops), `SpiralHorn` (Unicorn), `FeatherCrest` (Velociraptor, Phoenix), `SaberFangLeft/Right` (SaberTiger)
- `WingLeft`, `WingRight` connected via `WingLJoint`, `WingRJoint` (Motor6D)
- `AstralHalo` connected via `HaloJoint` (Motor6D on CosmicDragon)
- `BackPlate1..4` (welded to Torso on Stegosaurus)
- `Tail` connected via `TailJoint` (Motor6D, yaw amplitude 20° when moving, 8° idle, pitch 6°)
- `TailTipFlare` / `TailFan` (welded to Tail)
- `Leg1`, `Leg2`, `Leg3`, `Leg4` connected via `Leg1Joint`..`Leg4Joint` (Motor6D)
- `SaddleSeat` (`VehicleSeat`, present on all adult mountable species)
- `PromptAttachment` on Torso holding `ProximityPrompt`s (`FeedPrompt`, `WalkPrompt`, `RidePrompt`)
- `StatusTag` (`BillboardGui` with `UIAspectRatioConstraint`, `TextScaled = true`)

---

## 4. 9 Adult Mutation Tiers

Mutations are rolled upon adulthood metamorphosis (`GrowthProgress = 100`).

### 4.1 Mutation Probabilities & Modifiers Table

| Tier # | Mutation Key | Display Name | Base Weight | Probability | Sell & Byproduct Multiplier | Visual Material | Primary Visual Color | Particle Emitter Effect | Light Source |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `None` | Normal | 720 | 72.0% | **1.0x** | SmoothPlastic / Fabric | Species Default | None | None |
| 2 | `Albino` | Albino Murni | 75 | 7.5% | **2.5x** | SmoothPlastic | RGB(250, 250, 255) | None | None |
| 3 | `SpottedGold` | Bintik Emas (Spotted Gold) | 60 | 6.0% | **3.2x** | Foil | RGB(240, 210, 120) | Glitter Sparkles | None |
| 4 | `Magma` | Elemental Magma | 45 | 4.5% | **5.5x** | Neon | RGB(255, 80, 20) | Fire (Flame & Smoke) | PointLight (Range 12, Brightness 3) |
| 5 | `Frostbite` | Elemental Frostbite | 40 | 4.0% | **6.0x** | Ice | RGB(100, 220, 255) | Snow (Frozen Blizzard) | PointLight (Range 12, Brightness 3) |
| 6 | `ShadowPhantom` | Siluman Bayangan (Shadow Beast) | 30 | 3.0% | **9.0x** | ForceField | RGB(35, 20, 55) | Shadow (Dark Mist) | PointLight (Range 12, Brightness 3) |
| 7 | `PureGold` | Midas Emas Murni | 18 | 1.8% | **18.0x** | Metal | RGB(255, 205, 35) | Sparkle Coin Shower | PointLight (Range 12, Brightness 3) |
| 8 | `CrystalAmethyst`| Kristal Ametis | 8 | 0.8% | **25.0x** | Glass | RGB(190, 75, 255) | Amethyst Crystals | PointLight (Range 12, Brightness 3) |
| 9 | `CosmicVoid` | Cosmic Astral Void | 4 | 0.4% | **65.0x** | ForceField | RGB(85, 240, 255) | Galaxy Void Nebula | PointLight (Range 12, Brightness 3) |
| **Total** | | | **1,000** | **100.0%** | | | | | |

### 4.2 Breeding & Inheritance Mechanics
- **Breeding Eligibility:** Both parents must be of identical species, 100% adult, and have `BreedCooldown <= os.time()`.
- **Cooldown:** 300 seconds (5 minutes) applied to both parents upon mating.
- **Super-Baby Weight Bonus:** Offspring receives `BaseWeight × (1.2 + math.random() * 0.4)` (120%–160% of standard species weight).
- **Base Inheritance Chance:** 35% chance to inherit parent A's mutation; 35% chance parent B's mutation.
- **Skill Modifiers:**
  - `GeneSplicing Lv.3 (Selective Breeding)` boosts inheritance chance to **50%**.
  - `GeneSplicing Lv.5 (Astral Resonance)` provides **20% chance of Twin Birth** (spawning 2 super-babies simultaneously).

---

## 5. 10 Tamer Ranks Progression Matrix

XP is earned by feeding (+5 XP), harvesting byproducts (+15% of XPReward), buying animals (+25% of XPReward), breeding (+50 XP), and selling adults (+100% of XPReward).

| Rank | Title | Total XP Required | Pen Capacity | Passive Sell Multiplier | SP Awarded | Unlocked Species & Sanctuary Features |
|---|---|---|---|---|---|---|
| **Rank 1** | Novice Rancher | 0 XP | 4 Animals | 1.00x | +1 SP | `Chicken`, `Pig` (Era 1 Starter) |
| **Rank 2** | Village Herdsman | 150 XP | 6 Animals | 1.05x | +2 SP | `Sheep`, `Cow` |
| **Rank 3** | Safari Whisperer | 600 XP | 8 Animals | 1.10x | +2 SP | `Goat`, `Alpaca`, `DireWolf` (Era 2 Safari) |
| **Rank 4** | Mutation Alchemist | 2,000 XP | 10 Animals | 1.18x | +2 SP | `SaberTiger` + **Breeding Lab Facility** |
| **Rank 5** | Dino Pioneer | 7,500 XP | 12 Animals | 1.25x | +3 SP | `Velociraptor`, `Triceratops` + **Warm Fossil Incubator (Era 3)** |
| **Rank 6** | Apex Paleo-Tamer | 25,000 XP | 14 Animals | 1.35x | +3 SP | `Stegosaurus`, `TRex` |
| **Rank 7** | Mythic Warden | 80,000 XP | 16 Animals | 1.50x | +3 SP | `Unicorn`, `Griffin` + **Fable Summoning Altar (Era 4)** |
| **Rank 8** | Sky Cavalry Rider | 250,000 XP | 18 Animals | 1.65x | +4 SP | `Phoenix`, `IceWyvern` + **Flight Riding License** |
| **Rank 9** | Sovereign Dragonlord | 900,000 XP | 20 Animals | 1.80x | +4 SP | `InfernoDragon` (Ancient Dragon Egg Altar) |
| **Rank 10** | Celestial Beastmaster| 3,000,000 XP | 24 Animals | **2.00x** | +5 SP | `CosmicDragon` (Rank 10 Altar) + Celestial Aura |
| **Total** | | | | | **29 SP** | |

---

## 6. 4 Skill Trees & 20 Nodes Technical Matrix

Each branch has 5 levels. Total SP to max all 4 branches: **44 SP** (11 SP per branch).

### Branch 1: NutriMastery (Pakan & Otomasi)
- **Lv.1 — Turbo Grinder (1 SP):** Food machine production speed +20% (`IntervalSec * 0.833`).
- **Lv.2 — Silo Expansion (1 SP):** Food machine & trough tank capacity +50% (`MaxTank * 1.5`).
- **Lv.3 — Vitamin Enricher (2 SP):** 1 feed pellet fills 1.35x more hunger (+35% efficiency).
- **Lv.4 — Auto-Feeder Drone (3 SP):** Autonomous drone automatically feeds any animal below 30% hunger.
- **Lv.5 — Mana Reactor Core (4 SP):** 25% chance that feed pellets are NOT consumed when feeding.

### Branch 2: ChronoGrowth (Percepatan Waktu Tunggu)
- **Lv.1 — Warm Bedding (1 SP):** Baby growth duration -12% (effective speed 1.12x).
- **Lv.2 — Thermal Incubator (1 SP):** Egg hatch countdown -25% (effective speed 1.25x).
- **Lv.3 — Joyful Leash (2 SP):** Leash walking happiness growth bonus boosted from 1.4x to 1.6x.
- **Lv.4 — Hyper Metabolism (3 SP):** Baby growth duration -35% (effective speed 1.35x).
- **Lv.5 — Time-Warp Sanctuary (4 SP):** 15% proc chance on feeding to instantly advance growth by +25%.

### Branch 3: GeneSplicing (Mutasi & Breeding)
- **Lv.1 — Lucky Chromosome (1 SP):** Mutation luck multiplier +25% on roll.
- **Lv.2 — Elemental Affinity (1 SP):** Magma and Frostbite mutation weights multiplied by 2.0x.
- **Lv.3 — Selective Breeding (2 SP):** Offspring mutation inheritance chance increased to 50%.
- **Lv.4 — Midas & Crystal Touch (3 SP):** Pure Gold and Amethyst Crystal mutation weights multiplied by 2.5x.
- **Lv.5 — Astral Resonance (4 SP):** Cosmic Void mutation weight multiplied by 3.5x + 20% twin birth chance.

### Branch 4: Beastmastery & Mercantile (Pasar & Tunggangan)
- **Lv.1 — Silver Tongue (1 SP):** Weighbridge livestock sale payout +15% (`SellPriceMultiplier * 1.15`).
- **Lv.2 — Bulk Nursery (1 SP):** Animal, fossil, and egg purchase prices discounted by -15%.
- **Lv.3 — Multi-Leash Master (2 SP):** Simultaneously attach leashes to up to 3 animals to guide to market.
- **Lv.4 — Sky Cavalry (3 SP):** Ground riding and flight mount speeds increased by +30%.
- **Lv.5 — Sultan Magnate (4 SP):** Livestock sale payout +45% AND passive byproduct harvest yield doubled (2.0x).

---

## 7. 3 Acquisition Methods

1. **Direct Nursery Purchase (Era 1–2, Tiers 0–4):**
   - Interacting with NPC Pak Budi at Central Plaza (`BP-02`).
   - Validates Rank requirement, plot animal capacity, and cash balance (less `Bulk Nursery` discount).
   - Instantly clones `Baby_<Species>` from `ServerStorage.AnimalTemplates` directly into the player's ranch enclosure.
2. **Dino Fossil Incubator Countdown (Era 3 Jurassic, Tiers 5–6):**
   - Unlocked at Rank 5 (`Dino Pioneer`).
   - Purchase fossil eggs (Velociraptor: 60s, Triceratops: 90s, Stegosaurus: 120s, TRex: 150s).
   - Placed onto Plot Zone 3's *Warm Fossil Incubator*.
   - Countdown is accelerated by `Thermal Incubator` (-25%) and proximity to North Jurassic Crater Geysers (+25%).
   - On completion, shell fractures with VFX and spawns `Baby_<Dino>`.
3. **Dragon Altar Ritual (Era 4 Mythic Dragons, Tiers 7–9):**
   - Unlocked at Rank 7 (`Mythic Warden`).
   - Purchase or breed Mythic Eggs / Astral Cores (Unicorn: 180s, Griffin: 210s, Phoenix: 220s, IceWyvern: 240s, InfernoDragon: 300s, CosmicDragon: 360s).
   - Placed onto Plot Zone 4's *Sanctum Altar* on the floating island.
   - On completion, a skyward beam of light strikes the altar, hatching `Baby_<Mythic/Dragon>`.

---

## 8. 3 Monetization Methods

### 8.1 Grand Weighbridge Sale Formula
Executed when an adult animal is brought onto the scale pad at Central Plaza (`BP-03`):
$$\text{Total Payout} = \lfloor \text{BaseSellPrice} \times \left(\frac{\text{ActualWeight}}{\text{BaseWeight}}\right) \times \text{MutationMultiplier} \times \text{RankSellBonus} \times \text{SkillSellMult} \times \text{ServerEventMult} \times \text{BountyBonus} \rfloor$$
- **Weight Ratio Clamp:** Minimum 0.5x, up to 1.6x for super-babies.
- **MutationMultiplier:** 1.0x (Normal) up to 65.0x (Cosmic Void).
- **RankSellBonus:** 1.00x (Rank 1) to 2.00x (Rank 10).
- **SkillSellMult:** 1.15x (Lv.1) or 1.45x (Lv.5).
- **ServerEventMult:** Up to 2.5x during `TravelingSultan`.
- **BountyBonus:** 3.0x if matching active Royal Bounty contract.

### 8.2 Royal Bounty Board Contracts
- Displayed on digital billboard at `BP-03` adjacent to Weighbridge.
- Automatically refreshes every **15 minutes**.
- Displays specific target (e.g., *Wanted: Frostbite Stegosaurus* or *Wanted: Albino Cow*).
- Matching submission awards **300% (3.0x) Cash Payout + 2 Skill Points (SP)**.

### 8.3 Passive Byproduct Harvesting
Animals left living in enclosures produce passive income every 20–180 seconds:
- Yield formula: $\text{Value} = \lfloor \text{BaseByproductValue} \times \text{MutationMultiplier} \times \text{SultanMagnateMultiplier} \rfloor$
- Ranging from $10 Chicken Eggs up to $15,000,000 Astral Galaxy Cores (which scales to $1,950,000,000 for a Cosmic Void dragon with Sultan Magnate!).

---

## 9. 8-Step Interactive Tutorial (FTUE) Sequence

Adheres strictly to *Show, Don't Tell* and UI non-intrusiveness:
1. **Step 1 — Enter Ranch Plot (0–10s):** Golden 3D Beam guide from Plaza to player's Plot gate. Plot contains 1 Starter Pig (`Baby_Pig`) and player receives $100 Cash.
2. **Step 2 — Collect Feed Pellets (10–20s):** Highlight on *Food Dispenser Mk.1*. Press `[E]` to harvest starter feed.
3. **Step 3 — Feed Starter Baby Pig (20–30s):** Waypoint beam to `Baby_Pig`. Press `[E]` to feed; head dips and eating sound plays.
4. **Step 4 — Fast-Track First Growth (30–40s):** Special tutorial trigger reduces growth time to **10 seconds**! Guaranteed metamorphosis into `Adult_Pig` with **Spotted Gold (3.2x)** mutation.
5. **Step 5 — Guide or Ride to Market (40–60s):** Press `[G]` to attach leash or `[F]` to mount pig and travel to Central Plaza.
6. **Step 6 — First Weighbridge Sale (60–75s):** Step onto scale. Payout reads $480 Cash. Press sell button -> Coin explosion VFX, level up to **Rank 1 (+1 SP)**.
7. **Step 7 — Unlock First Skill & Buy Seedlings (75–95s):** Guide beam to *Tamer's Guild Hall* (`BP-04`) to unlock `Turbo Grinder Lv.1`, then visit *Beast & Egg Emporium* (`BP-02`) to buy 2 new animals.
8. **Step 8 — Guest Trial Mount Grand Finale (95–120s):** An **Inferno Elder Dragon (`InfernoDragon`)** lands directly in front of the player's plot for **60 seconds**! Player mounts with `[F]` and flies freely around the volcanic crater and dragon peaks before graduation.

---

## 10. 1200×1200 World Blueprint & Architecture Specifications

### 10.1 Central Grand Plaza & Facilities
- **`BP-01` Central Grand Plaza (`300 × 300 × 45` studs at `(0, 2, 0)`):**
  - Golden Dragon Fountain center landmark.
  - 8 radial arched stone bridges connecting to player plot paths.
  - 10-Minute Server Event Stage for Travelling Sultan and Golden Rush.
- **`BP-02` Beast & Egg Emporium (`95 × 55 × 28` studs at `(-95, 4, -75)`):**
  - 3 Dedicated Wings: Farmstead/Safari Nursery, Paleo Dino Fossil Lab, Mythic Dragon Altar Temple.
  - NPC Pak Budi with `Attachment`-based `ProximityPrompt`.
- **`BP-03` Grand Weighbridge & Royal Bounty Board (`88 × 52 × 26` studs at `(95, 4, -75)`):**
  - Giant pressure plate sensor with live digital weight readout (`SurfaceGui`).
  - Royal Bounty Board contracts display with rotating countdown.
- **`BP-04` Tamer's Guild Hall (`88 × 52 × 30` studs at `(-95, 4, 75)`):**
  - Academy columns, Rank progression altar, and 4-branch Skill Tree interactive terminal.

### 10.2 8 Player Ranch Plots (`BP-05`)
- Positioned in a radial circle at radius **$R = 360$ studs** from origin.
- Plot dimensions: **$140 \times 140 \times 65$ studs**.
- 4 Era Enclosures per plot:
  - **Zone 1:** Rustic Wooden Pen + Feeding Trough (Farmstead animals).
  - **Zone 2:** Safari Iron Paddock (Wild beasts).
  - **Zone 3:** Jurassic Laser Enclosure + Warm Fossil Incubator (Dinos).
  - **Zone 4:** Floating Dragon Sanctum Island + Summoning Altar + Magma/Mana Pool + Sky Pad.
- Facilities: Upgradable Food Reactor (Mk.1–Mk.8) + Breeding Lab (Rank 4).

### 10.3 4 Outer Exploration Biomes & Proximity Buffs
- **South Meadow (Windmill Plains):** Bukit kincir angin. Walking animals on leash here yields **+50% Happiness accumulation rate**.
- **East Emerald Safari Forest:** Dense jungle obstacle course with ground mount agility tracks and bonus meat chests.
- **North Jurassic Crater Valley:** Volcanic calderas and warm steam geysers; proximity grants **+25% Dino incubation and growth speed**.
- **West Dragonspine Crystal Peaks:** Floating crystal spires with floating sky rings; flying through rings awards **XP and Mana Cash**.

---

## 11. Codebase Gap Analysis & Implementation Roadmap

| Subsystem | Existing Implementation Status | Gap / Discrepancy Found | Required Remediation |
|---|---|---|---|
| **Directory Structure** | Flat in `projects/peternakan-tycoon/src/` | Not organized per Rojo `default.project.json` layout (`src/shared`, `src/server`, `src/client`). | Reorganize into `shared`, `server`, and `client` directories with standard mappings. |
| **World & Plots (`PlotManager`)** | Radius 160 studs, 100×100 plot, single wooden fence, no plaza. | Missing BP-01 to BP-04 plaza buildings, 1200×1200 world terrain, R=360 radius, 140×140 plots with 4 Era zones, incubator, altar, breeding lab, and 4 biomes. | Overhaul `PlotManager.luau` to construct full world geometry and plot structures. |
| **Tutorial Sequence (`TutorialController`)** | 5 rudimentary steps, UI generated via script (`Instance.new("ScreenGui")`). | GDD mandates 8 steps; missing 10s SpottedGold pig trigger and 60s InfernoDragon Guest Trial Mount; script-generated UI violates `game_dev.md`. | Re-implement as an 8-step client controller binding to physical `StarterGui` elements. |
| **Food Machine Config (`AnimalConfig`)** | Line 804: `" ekstraktor Protein Dino Mk.5"` | Contains leading space and lowercase letter. | Sanitize to `"Ekstraktor Protein Dino Mk.5"`. |
| **Interactive Prompts** | Various locations | Some prompts could be culled on large parts. | Ensure all prompts use eye-level `Attachment` parents per `game_dev.md`. |
| **Test & Simulation Harness** | None | Acceptance criteria requires `ServerStorage.RanchDebug` BindableFunction and Node verification. | Build end-to-end debug harness and automated verification script. |
| **Client UI & HUD** | Missing dedicated HUD modals | Needs responsive HUD for Cash, XP, Rank, SP, Emporium, Skill Tree, Breeding Lab, and Weighbridge. | Implement physical Gui elements in `StarterGui` with UDim2 Scale, TextScaled, UIAspectRatioConstraint, and explicit 'X' buttons. |

---
*Report generated and validated for teamwork execution.*
