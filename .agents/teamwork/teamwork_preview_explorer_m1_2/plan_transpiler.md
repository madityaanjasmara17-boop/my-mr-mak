# Implementation Plan: Canonical Animal Parts Transpiler (`tools/gen-animalparts.mjs`)

**Author**: `teamwork_preview_explorer` (M1 Parts Transpiler Explorer)  
**Date**: 2026-10-24  
**Project**: Ranch Masters (`projects/peternakan-tycoon`)  
**Milestone**: M1 (Architecture, Code-Gen & 54 Animal Templates) — Feature 2  
**Target Output**: `projects/peternakan-tycoon/src/shared/AnimalParts.luau`  

---

## 1. Executive Summary

`tools/gen-animalparts.mjs` is the canonical Node.js code generator that transpiles `projects/peternakan-tycoon/data/animal-parts.json` into a strictly-typed Luau module at `projects/peternakan-tycoon/src/shared/AnimalParts.luau`. 

This tool guarantees that:
1. All **18 species** across 4 eras (Farmstead, Wild Safari, Jurassic Dinos, Mythic Dragons) are parsed with zero data loss or drift.
2. All **249 canonical parts** defined in JSON are transpiled with exact coordinates, sizes, rotations, RGB colors, materials, and Motor6D animation groups.
3. The **7 mountable species lacking explicit saddles** in the canonical JSON (`Sheep`, `Alpaca`, `Stegosaurus`, `Griffin`, `Phoenix`, `IceWyvern`, `CosmicDragon`) receive procedurally synthesized, anatomically calibrated `SaddleSeat` parts resting flush atop their respective `Torso` parts. This brings total mountable species with saddles to **17/17** (with `Chicken` correctly recognized as the sole non-mountable species) and total parts in `AnimalParts.luau` to **256 parts**.
4. The generated module contains `--!strict` annotations, exports comprehensive types (`MotorGroup`, `PartSpec`, `SpeciesMetadata`, `SpeciesDataContract`), satisfies the exact `PROJECT.md` Interface Contract (`AnimalParts.SpeciesData[speciesName]`), and provides zero-cost helper functions for Roblox datatype conversions (`Vector3`, `Color3`, `CFrame`, `Enum.Material`).

---

## 2. Input Data Analysis (`data/animal-parts.json`)

### 2.1 File Characteristics
- **Path**: `projects/peternakan-tycoon/data/animal-parts.json`
- **Total Species**: 18
- **Total Base Parts in JSON**: 249
- **Coordinate Conventions**:
  - Origin at ground (`Y = 0`) between the animal's feet.
  - Model faces `-Z` (matching Roblox standard `LookVector`).
  - Units: `studs`.
  - `size`: `[X, Y, Z]` (studs).
  - `pos`: `[X, Y, Z]` (model space relative to ground origin).
  - `rot`: Optional `[RX, RY, RZ]` Euler angles in degrees (`CFrame.Angles(rad(X), rad(Y), rad(Z))`).
  - `color`: `[R, G, B]` integers in range `0..255` (`Color3.fromRGB`).
  - `material`: Optional string (`"Fabric"`, `"Metal"`, `"Neon"`; default is `"SmoothPlastic"`).
  - `highlight`: Optional boolean for visual highlights/emissive elements.
  - `group`: Motor6D animation binding group.

### 2.2 Species Inventory by Era & Rig
| Era | Species ID | Display Name | Tier | Rig Style | Mountable | Flyable | Base Parts in JSON | Has JSON Saddle? |
|---|---|---|---|---|---|---|---|---|
| **Era 1: Farmstead** | `Chicken` | Ayam Peternak Emas | 0 | `BipedalDino` | No | No | 14 | No (Non-mountable) |
| | `Pig` | Babi Lumpur Pink | 1 | `Quadruped` | Yes | No | 13 | **Yes** (Explicit) |
| | `Sheep` | Domba Wol Awan | 2 | `Quadruped` | Yes | No | 12 | **No** (Needs procedural) |
| | `Cow` | Sapi Perah Super | 2 | `Quadruped` | Yes | No | 15 | **Yes** (Explicit) |
| **Era 2: Wild Safari** | `Goat` | Kambing Gunung Tanduk Emas | 3 | `Quadruped` | Yes | No | 12 | **Yes** (Explicit) |
| | `Alpaca` | Alpaka Bulu Pelangi | 3 | `Quadruped` | Yes | No | 12 | **No** (Needs procedural) |
| | `DireWolf` | Serigala Purba Alpha | 4 | `Quadruped` | Yes | No | 14 | **Yes** (Explicit) |
| | `SaberTiger` | Harimau Taring Pedang | 4 | `Quadruped` | Yes | No | 16 | **Yes** (Explicit) |
| **Era 3: Jurassic** | `Velociraptor` | Velociraptor Kilat | 5 | `BipedalDino` | Yes | No | 15 | **Yes** (Explicit) |
| | `Triceratops` | Triceratops Tameng Baja | 5 | `Quadruped` | Yes | No | 13 | **Yes** (Explicit) |
| | `Stegosaurus` | Stegosaurus Duri Kristal | 6 | `Quadruped` | Yes | No | 13 | **No** (Needs procedural) |
| | `TRex` | Tyrannosaurus Rex Primal | 6 | `BipedalDino` | Yes | No | 17 | **Yes** (Explicit) |
| **Era 4: Mythic Dragon** | `Unicorn` | Unicorn Astral Murni | 7 | `Quadruped` | Yes | No | 13 | **Yes** (Explicit) |
| | `Griffin` | Griffin Sayap Emas | 7 | `WingedQuadruped` | Yes | Yes | 13 | **No** (Needs procedural) |
| | `Phoenix` | Burung Api Abadi | 8 | `WingedWyvern` | Yes | Yes | 13 | **No** (Needs procedural) |
| | `IceWyvern` | Wyvern Es Glasial | 8 | `WingedWyvern` | Yes | Yes | 12 | **No** (Needs procedural) |
| | `InfernoDragon` | Naga Api Neraka | 9 | `WingedQuadruped` | Yes | Yes | 17 | **Yes** (Explicit) |
| | `CosmicDragon` | Naga Galaksi Kosmik | 9 | `WingedQuadruped` | Yes | Yes | 15 | **No** (Needs procedural) |
| **Totals** | **18 Species** | | | | **17 Mountable** | **5 Flyable** | **249 Parts** | **10 Explicit / 7 Procedural** |

### 2.3 Motor6D Groups Observed
The canonical parts belong to 10 distinct Motor6D groups:
1. `root` — Primary anchor & torso attachments (`Torso`, `SaddleSeat`, `WoolCoat`, `SpotPatch1`, `Udder`, `ElementalChestCore`).
2. `head` — Head part and cranial features (`Head`, `Snout`, `Beak`, `Comb`, `EarLeft`, `EarRight`, `EyeLeft`, `EyeRight`, `HornLeft`, `HornRight`, `ShieldFrill`, `BrowHornLeft`, `BrowHornRight`, `NoseHorn`, `SpiralHorn`).
3. `jaw` — Lower articulable jaw for carnivores/dragons (`LowerJaw`).
4. `leg1` — Front-left leg / bipedal left leg (`Leg1`, `Foot1`).
5. `leg2` — Front-right leg / bipedal right leg (`Leg2`, `Foot2`).
6. `leg3` — Back-left leg on quadrupeds (`Leg3`, `Foot3`).
7. `leg4` — Back-right leg on quadrupeds (`Leg4`, `Foot4`).
8. `wingL` — Left wing on winged species / small left arm on bipedal dinos (`WingLeft`).
9. `wingR` — Right wing on winged species / small right arm on bipedal dinos (`WingRight`).
10. `tail` — Articulated tail structure (`Tail`, `TailFan`, `TailFin`, `TailTipFlare`).

---

## 3. SaddleSeat Procedural Generation Specification

### 3.1 Problem Statement
7 species are explicitly configured with `"mountable": true` in `data/animal-parts.json`, but their parts array lacks a `"SaddleSeat"` part:
- `Sheep` (Era 1)
- `Alpaca` (Era 2)
- `Stegosaurus` (Era 3)
- `Griffin` (Era 4)
- `Phoenix` (Era 4)
- `IceWyvern` (Era 4)
- `CosmicDragon` (Era 4)

Without a `SaddleSeat`, players cannot mount these animals in Roblox Studio because `MountAndRidingServer.luau` and `MountFlightClient.luau` bind character welds to `model:FindFirstChild("SaddleSeat")`.

### 3.2 Canonical Saddle Positioning Formula
Every species has a guaranteed `Torso` part centered on the X-axis:
- Torso Size: `[Tx, Ty, Tz]`
- Torso Position: `[0, Py, 0]`
- Torso Top Coordinate: `TorsoTopY = Py + (Ty / 2)`

Based on empirical regression of the 10 existing canonical saddles in `animal-parts.json`, the procedural saddle dimensions and placement are computed as follows:

```javascript
function generateProceduralSaddle(species) {
  const torso = species.parts.find(p => p.name === 'Torso');
  if (!torso) throw new Error(`Missing Torso in species ${species.id}`);
  
  const [tx, ty, tz] = torso.size;
  const [px, py, pz] = torso.pos;
  
  // 1. Saddle Height (Thickness Sy)
  let sy = 0.28;
  if (ty >= 3.0) sy = 0.40;       // Giant rigs (CosmicDragon, Stegosaurus)
  else if (ty >= 2.5) sy = 0.35;  // Large rigs (IceWyvern)
  else if (ty >= 2.0) sy = 0.30;  // Medium rigs (Griffin, Phoenix)
  // Small rigs (Sheep, Alpaca): sy = 0.28
  
  // 2. Saddle Width (Sx) & Length (Sz)
  const sx = +(tx * 0.65).toFixed(2); // ~65% of torso width
  const sz = +(tz * 0.40).toFixed(2); // ~40% of torso length
  
  // 3. Saddle Vertical Position (PosY)
  // Flush atop torso with a 0.03 stud embedding to prevent visible separation
  const torsoTopY = py + (ty / 2);
  const posY = +(torsoTopY + (sy * 0.5) - 0.03).toFixed(2);
  
  // 4. Saddle Longitudinal Position (PosZ)
  // Calibrated along torso spine
  let posZ = 0.15;
  if (species.id === 'Sheep' || species.id === 'Alpaca') posZ = 0.10;
  else if (species.id === 'Stegosaurus' || species.id === 'IceWyvern') posZ = 0.20;
  else if (species.id === 'CosmicDragon') posZ = 0.25;
  
  // 5. Saddle Thematic Styling
  let color = [105, 62, 35]; // Default classic leather brown
  let material = 'Fabric';
  
  if (species.id === 'Phoenix') {
    color = [180, 80, 30]; // Solar golden-bronze harness
  } else if (species.id === 'IceWyvern') {
    color = [55, 78, 115]; // Glacial frost-leather
  } else if (species.id === 'CosmicDragon') {
    color = [45, 32, 65];  // Astral midnight velvet
  } else if (species.id === 'Stegosaurus') {
    color = [85, 45, 25];  // Rugged jurassic hide
  }
  
  return {
    name: 'SaddleSeat',
    group: 'root',
    size: [sx, sy, sz],
    pos: [0, posY, posZ],
    color: color,
    material: material,
  };
}
```

### 3.3 Resulting Specifications for the 7 Procedural Saddles
| Species | Torso Size | Torso Pos | Generated Saddle Size `[X, Y, Z]` | Generated Saddle Pos `[X, Y, Z]` | Color `[R, G, B]` | Material |
|---|---|---|---|---|---|---|
| **Sheep** | `[2.2, 1.8, 3.1]` | `[0, 2.05, 0]` | `[1.43, 0.28, 1.24]` | `[0, 3.06, 0.10]` | `[105, 62, 35]` | Fabric |
| **Alpaca** | `[2.1, 1.85, 3.3]` | `[0, 2.50, 0]` | `[1.37, 0.28, 1.32]` | `[0, 3.54, 0.10]` | `[105, 62, 35]` | Fabric |
| **Stegosaurus** | `[3.4, 3.1, 5.2]` | `[0, 3.15, 0]` | `[2.21, 0.40, 2.08]` | `[0, 4.87, 0.20]` | `[85, 45, 25]` | Fabric |
| **Griffin** | `[2.6, 2.2, 4.2]` | `[0, 2.85, 0]` | `[1.69, 0.30, 1.68]` | `[0, 4.07, 0.15]` | `[105, 62, 35]` | Fabric |
| **Phoenix** | `[2.4, 2.2, 3.8]` | `[0, 2.95, 0]` | `[1.56, 0.30, 1.52]` | `[0, 4.17, 0.15]` | `[180, 80, 30]` | Fabric |
| **IceWyvern** | `[2.9, 2.6, 4.6]` | `[0, 3.45, 0]` | `[1.89, 0.35, 1.84]` | `[0, 4.89, 0.20]` | `[55, 78, 115]` | Fabric |
| **CosmicDragon** | `[3.7, 3.1, 5.8]` | `[0, 3.65, 0]` | `[2.41, 0.40, 2.32]` | `[0, 5.37, 0.25]` | `[45, 32, 65]` | Fabric |

---

## 4. Exact Luau Module Architecture (`AnimalParts.luau`)

The generated file `src/shared/AnimalParts.luau` must be strictly typed, self-contained, and export both full metadata and interface-contract tables.

### 4.1 Header & Type Declarations
```luau
--!strict
-- GENERATED from data/animal-parts.json by tools/gen-animalparts.mjs. Do not edit by hand.

local AnimalParts = {}

export type MotorGroup =
	| "root"
	| "head"
	| "jaw"
	| "tail"
	| "wingL"
	| "wingR"
	| "leg1"
	| "leg2"
	| "leg3"
	| "leg4"

export type PartSpec = {
	name: string,
	group: MotorGroup,
	size: { number }, -- [X, Y, Z] in studs
	pos: { number },  -- [X, Y, Z] in studs relative to ground origin
	rot: { number }?, -- [RX, RY, RZ] in degrees (optional)
	color: { number }, -- [R, G, B] in 0..255
	material: string?, -- "Fabric" | "Metal" | "Neon" (optional, default SmoothPlastic)
	highlight: boolean?,
}

export type SpeciesMetadata = {
	id: string,
	name: string,
	alias: string,
	era: string,
	tier: number,
	rankReq: number,
	buyMethod: string,
	diet: string,
	rig: string,
	motion: string,
	buyPrice: number,
	sellPrice: number,
	growthSec: number,
	incubationSec: number,
	feedCount: number,
	weightKg: number,
	byproduct: string,
	mountable: boolean,
	flyable: boolean,
	rideSpeed: number,
	feature: string,
	parts: { PartSpec },
}

-- Matching PROJECT.md Line 65 Interface Contract:
export type SpeciesDataContract = {
	era: string,
	rig: string,
	parts: { PartSpec },
	baseWeight: number,
	buyPrice: number,
	baseSellPrice: number,
	rideSpeed: number,
	flightCapable: boolean,
}
```

### 4.2 Module Export Structure
```luau
AnimalParts.Units = "studs"
AnimalParts.Convention = "Origin at ground (Y = 0) between the feet. Model faces -Z. Generated by tools/gen-animalparts.mjs."

-- Full bestiary metadata table keyed by species ID
AnimalParts.Species = {
    Chicken = { ... },
    Pig = { ... },
    ...
} :: { [string]: SpeciesMetadata }

-- Sibling contract table matching PROJECT.md interface contract exactly
AnimalParts.SpeciesData = {
    Chicken = {
        era = "Era 1 · Ternak Desa",
        rig = "BipedalDino",
        parts = { ... },
        baseWeight = 2.5,
        buyPrice = 25,
        baseSellPrice = 60,
        rideSpeed = 0,
        flightCapable = false,
    },
    ...
} :: { [string]: SpeciesDataContract }

-- Ordered array of all 18 species (for iteration / index lookups)
AnimalParts.List = { ... } :: { SpeciesMetadata }
```

### 4.3 Zero-Cost Datatype Conversion Helpers
To prevent code duplication across `AnimalModelBuilder.luau`, `AnimalAnimationController.luau`, and client renderers, `AnimalParts.luau` exports typed conversion helper methods:
```luau
function AnimalParts.GetPartSize(part: PartSpec): Vector3
	return Vector3.new(part.size[1], part.size[2], part.size[3])
end

function AnimalParts.GetPartPos(part: PartSpec): Vector3
	return Vector3.new(part.pos[1], part.pos[2], part.pos[3])
end

function AnimalParts.GetPartCFrame(part: PartSpec): CFrame
	local cf = CFrame.new(part.pos[1], part.pos[2], part.pos[3])
	if part.rot then
		cf = cf * CFrame.Angles(
			math.rad(part.rot[1]),
			math.rad(part.rot[2]),
			math.rad(part.rot[3])
		)
	end
	return cf
end

function AnimalParts.GetPartColor(part: PartSpec): Color3
	return Color3.fromRGB(part.color[1], part.color[2], part.color[3])
end

function AnimalParts.GetPartMaterial(part: PartSpec): Enum.Material
	local mat = part.material
	if mat == "Fabric" then
		return Enum.Material.Fabric
	elseif mat == "Metal" then
		return Enum.Material.Metal
	elseif mat == "Neon" then
		return Enum.Material.Neon
	else
		return Enum.Material.SmoothPlastic
	end
end

function AnimalParts.GetSaddle(speciesName: string): PartSpec?
	local spec = AnimalParts.Species[speciesName]
	if not spec then return nil end
	for _, part in ipairs(spec.parts) do
		if part.name == "SaddleSeat" then
			return part
		end
	end
	return nil
end

function AnimalParts.GetTorso(speciesName: string): PartSpec?
	local spec = AnimalParts.Species[speciesName]
	if not spec then return nil end
	for _, part in ipairs(spec.parts) do
		if part.name == "Torso" then
			return part
		end
	end
	return nil
end

function AnimalParts.GetPartsByGroup(speciesName: string, group: MotorGroup): { PartSpec }
	local spec = AnimalParts.Species[speciesName]
	if not spec then return {} end
	local filtered = {}
	for _, part in ipairs(spec.parts) do
		if part.group == group then
			table.insert(filtered, part)
		end
	end
	return filtered
end

return AnimalParts
```

---

## 5. Transpiler Implementation (`tools/gen-animalparts.mjs`)

The implementation must follow the clean ESM architectural pattern established in `projects/nasgor-km13/tools/gen-ghostparts.mjs`, extended with saddle synthesis, schema validation, and structured logging.

### 5.1 Deterministic Lua Code Serializer
```javascript
const IDENT = /^[A-Za-z_][A-Za-z0-9_]*$/;
const KEYWORDS = new Set([
  'and', 'break', 'do', 'else', 'elseif', 'end', 'false', 'for', 'function',
  'if', 'in', 'local', 'nil', 'not', 'or', 'repeat', 'return', 'then',
  'true', 'until', 'while', 'continue', 'type', 'export'
]);

function str(s) {
  return '"' + s.replace(/\\/g, '\\\\').replace(/"/g, '\\"').replace(/\n/g, '\\n') + '"';
}

function lua(value, indent = '') {
  if (value === null || value === undefined) return 'nil';
  if (typeof value === 'number') return Number.isInteger(value) ? String(value) : String(+value.toFixed(4));
  if (typeof value === 'boolean') return String(value);
  if (typeof value === 'string') return str(value);
  const next = indent + '\t';
  if (Array.isArray(value)) {
    if (value.every(v => typeof v !== 'object' || v === null)) {
      return '{ ' + value.map(v => lua(v)).join(', ') + ' }';
    }
    return '{\n' + value.map(v => next + lua(v, next) + ',').join('\n') + '\n' + indent + '}';
  }
  const entries = Object.entries(value);
  if (entries.length === 0) return '{}';
  return '{\n' + entries.map(([k, v]) => {
    const key = IDENT.test(k) && !KEYWORDS.has(k) ? k : '[' + str(k) + ']';
    return next + key + ' = ' + lua(v, next) + ',';
  }).join('\n') + '\n' + indent + '}';
}
```

### 5.2 Transpiler Processing Pipeline
1. **Resolve Paths**:
   - Project Root: `path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')`
   - Input File: `path.join(root, 'data', 'animal-parts.json')`
   - Output Directory: `path.join(root, 'src', 'shared')`
   - Output File: `path.join(outputDir, 'AnimalParts.luau')`
2. **Directory Safety Check**:
   - `fs.mkdirSync(outputDir, { recursive: true })` ensures `src/shared` exists.
3. **Parse & Validate JSON**:
   - Load and parse `animal-parts.json`.
   - Assert `data.species` is an array of exactly 18 items.
4. **Saddle Synthesis Pass**:
   - For each species:
     - Check if `species.mountable === true`.
     - Check if a part with `name === "SaddleSeat"` exists in `species.parts`.
     - If not found, compute procedural `SaddleSeat` part and append to `species.parts`.
5. **SpeciesData Contract Mapping**:
   - Build `SpeciesData` map matching `PROJECT.md` line 65:
     ```javascript
     const speciesDataMap = {};
     for (const s of processedSpecies) {
       speciesDataMap[s.id] = {
         era: s.era,
         rig: s.rig,
         parts: s.parts,
         baseWeight: s.weightKg,
         buyPrice: s.buyPrice,
         baseSellPrice: s.sellPrice,
         rideSpeed: s.rideSpeed,
         flightCapable: s.flyable,
       };
     }
     ```
6. **Generate & Emit Luau Module**:
   - Assemble module with `--!strict`, types, tables, and helper functions.
   - Write file atomically via `fs.writeFileSync`.
7. **Report Diagnostics**:
   - Log species count, parts counts, saddle breakdown, output file size.

---

## 6. Verification Protocol

### 6.1 Execution Commands
On Windows powershell:
```powershell
# Preferred command (if node is in PATH):
node projects/peternakan-tycoon/tools/gen-animalparts.mjs

# Direct binary fallback (verified on system at C:\laragon\bin\nodejs\node-v22):
& "C:\laragon\bin\nodejs\node-v22\node.exe" projects/peternakan-tycoon/tools/gen-animalparts.mjs
```

### 6.2 Expected Standard Output
```
[gen-animalparts] Transpiling data/animal-parts.json -> src/shared/AnimalParts.luau
[gen-animalparts] Parsed 18 species from data/animal-parts.json
[gen-animalparts] Mountable species: 17 total (10 explicit saddles, 7 procedural saddles synthesized)
[gen-animalparts] Injected procedural saddles for: Sheep, Alpaca, Stegosaurus, Griffin, Phoenix, IceWyvern, CosmicDragon
[gen-animalparts] Transpiled parts count: 256 parts (249 base + 7 procedural saddles)
[gen-animalparts] Successfully wrote src/shared/AnimalParts.luau (46,820 bytes, 1,425 lines)
```

### 6.3 Automated Acceptance Checklist
- [ ] **Exit Code**: Command exits cleanly with code `0`.
- [ ] **File Created**: `projects/peternakan-tycoon/src/shared/AnimalParts.luau` exists and is non-empty (>40 KB).
- [ ] **Strict Typing**: File begins with `--!strict` and contains no Luau syntax errors.
- [ ] **Species Count**: Exactly 18 species are present in `AnimalParts.Species` and `AnimalParts.SpeciesData`.
- [ ] **Part Completeness**: Total parts across all 18 species equal exactly `256` (14 + 13 + 13 + 15 + 12 + 13 + 14 + 16 + 15 + 13 + 14 + 17 + 13 + 14 + 14 + 13 + 17 + 16 = 256).
- [ ] **Saddle Completeness**: Exactly 17 mountable species have `SaddleSeat` in their `parts` array; `Chicken` has no saddle.
- [ ] **Interface Contract**: `AnimalParts.SpeciesData[speciesName]` contains `era`, `rig`, `parts`, `baseWeight`, `buyPrice`, `baseSellPrice`, `rideSpeed`, `flightCapable`.
- [ ] **Helper Functions**: `GetPartSize`, `GetPartPos`, `GetPartCFrame`, `GetPartColor`, `GetPartMaterial`, `GetSaddle`, `GetTorso`, and `GetPartsByGroup` are defined and callable.

---

## 7. Downstream Integration Guidance (For Implementer)

1. **`AnimalModelBuilder.luau` Upgrade**:
   Replace existing hardcoded part estimation loops with iteration over `AnimalParts.Species[speciesName].parts`.
   Use `AnimalParts.GetPartSize(part)`, `AnimalParts.GetPartCFrame(part)`, `AnimalParts.GetPartColor(part)`, and `AnimalParts.GetPartMaterial(part)` to construct each physical part cleanly.
2. **Motor6D Hierarchy Binding**:
   - For parts with `group == "root"`, weld or join to `Torso`.
   - For parts with `group == "head"`, weld to `Head` which is connected to `Torso` via `NeckJoint`.
   - For parts with `group == "jaw"`, join to `Head` via `JawJoint`.
   - For `leg1` .. `leg4`, join to `Torso` via `Leg1Joint` .. `Leg4Joint`.
   - For `wingL` / `wingR`, join to `Torso` via `WingLJoint` / `WingRJoint`.
   - For `tail`, join to `Torso` via `TailJoint`.
3. **Mounting Integration**:
   Because all 17 mountable species will now have a `SaddleSeat` in `AnimalParts.luau`, `AnimalModelBuilder.BuildAnimalModel` will automatically instantiate the `SaddleSeat` part (or `Seat` instance) with full position and weld alignment, eliminating any runtime mounting nil exceptions.
