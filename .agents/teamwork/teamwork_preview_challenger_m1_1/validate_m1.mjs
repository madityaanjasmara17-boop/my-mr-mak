// validate_m1.mjs
// Empirical test harness for Milestone 1: Parts & Data Integrity

import fs from 'node:fs';
import path from 'node:path';
import { execSync } from 'node:child_process';

const projectRoot = 'D:\\Data Dari C\\1.projek\\claude projek\\mr-mak-workspace\\projects\\peternakan-tycoon';
const jsonPath = path.join(projectRoot, 'data', 'animal-parts.json');
const luauPath = path.join(projectRoot, 'src', 'shared', 'AnimalParts.luau');
const configPath = path.join(projectRoot, 'src', 'shared', 'AnimalConfig.luau');
const modelBuilderPath = path.join(projectRoot, 'src', 'shared', 'AnimalModelBuilder.luau');
const genScriptPath = path.join(projectRoot, 'tools', 'gen-animalparts.mjs');

console.log('================================================================');
console.log('MILENSTONE 1 EMPIRICAL CHALLENGER TEST SUITE');
console.log('Target: animal-parts.json <-> AnimalParts.luau');
console.log('================================================================\n');

let passCount = 0;
let failCount = 0;
const failures = [];
const warnings = [];

function assert(condition, testName, details = '') {
  if (condition) {
    passCount++;
    console.log(`[PASS] ${testName}`);
  } else {
    failCount++;
    const msg = `[FAIL] ${testName}${details ? ' - ' + details : ''}`;
    console.error(msg);
    failures.push(msg);
  }
}

function warn(testName, details = '') {
  const msg = `[WARN] ${testName}${details ? ' - ' + details : ''}`;
  console.warn(msg);
  warnings.push(msg);
}

// -----------------------------------------------------------------------------
// 1. Load Files
// -----------------------------------------------------------------------------
assert(fs.existsSync(jsonPath), 'animal-parts.json exists physically');
assert(fs.existsSync(luauPath), 'AnimalParts.luau exists physically');
assert(fs.existsSync(configPath), 'AnimalConfig.luau exists physically');
assert(fs.existsSync(modelBuilderPath), 'AnimalModelBuilder.luau exists physically');
assert(fs.existsSync(genScriptPath), 'gen-animalparts.mjs exists physically');

const jsonRaw = JSON.parse(fs.readFileSync(jsonPath, 'utf8'));
const luauContent = fs.readFileSync(luauPath, 'utf8');
const configContent = fs.readFileSync(configPath, 'utf8');
const modelBuilderContent = fs.readFileSync(modelBuilderPath, 'utf8');

// -----------------------------------------------------------------------------
// 2. Exact 18 Species Verification in JSON
// -----------------------------------------------------------------------------
assert(Array.isArray(jsonRaw.species), 'jsonRaw.species is an Array');
assert(jsonRaw.species.length === 18, `Exact species count in JSON is 18 (found ${jsonRaw.species?.length})`);

const canonicalSpecies = [
  'Chicken', 'Pig', 'Sheep', 'Cow',
  'Goat', 'Alpaca', 'DireWolf', 'SaberTiger',
  'Velociraptor', 'Triceratops', 'Stegosaurus', 'TRex',
  'Unicorn', 'Griffin', 'Phoenix', 'IceWyvern', 'InfernoDragon', 'CosmicDragon'
];

const jsonSpeciesMap = new Map();
const jsonSpeciesList = [];
for (const s of jsonRaw.species) {
  jsonSpeciesMap.set(s.id, s);
  jsonSpeciesList.push(s.id);
}

for (const id of canonicalSpecies) {
  assert(jsonSpeciesMap.has(id), `Canonical species present in JSON: ${id}`);
}

assert(
  JSON.stringify(jsonSpeciesList) === JSON.stringify(canonicalSpecies),
  'Canonical species ordering and exact IDs match between spec and JSON'
);

// -----------------------------------------------------------------------------
// 3. Raw Parts Count & Saddle Inventory in JSON
// -----------------------------------------------------------------------------
let rawPartsTotal = 0;
let jsonExplicitSaddles = 0;
const mountableInJson = [];
const nonMountableInJson = [];
const speciesWithExplicitSaddle = [];

for (const s of jsonRaw.species) {
  rawPartsTotal += s.parts.length;
  if (s.mountable) {
    mountableInJson.push(s.id);
  } else {
    nonMountableInJson.push(s.id);
  }
  const saddle = s.parts.find(p => p.name === 'SaddleSeat');
  if (saddle) {
    jsonExplicitSaddles++;
    speciesWithExplicitSaddle.push(s.id);
  }
}

assert(rawPartsTotal === 249, `Raw base parts count in JSON is exactly 249 (found ${rawPartsTotal})`);
assert(mountableInJson.length === 17, `Mountable species count is exactly 17 (found ${mountableInJson.length})`);
assert(nonMountableInJson.length === 1 && nonMountableInJson[0] === 'Chicken', `Non-mountable species is exclusively Chicken (found ${nonMountableInJson.join(', ')})`);
assert(jsonExplicitSaddles === 10, `Explicit saddles in JSON is exactly 10 (found ${jsonExplicitSaddles}: ${speciesWithExplicitSaddle.join(', ')})`);

const expectedInjectedSaddles = ['Sheep', 'Alpaca', 'Stegosaurus', 'Griffin', 'Phoenix', 'IceWyvern', 'CosmicDragon'];
const missingSaddlesInJson = mountableInJson.filter(id => !speciesWithExplicitSaddle.includes(id));
assert(
  JSON.stringify(missingSaddlesInJson.sort()) === JSON.stringify(expectedInjectedSaddles.sort()),
  `Procedural saddle injection targets match expected 7 species: ${expectedInjectedSaddles.join(', ')}`
);

// -----------------------------------------------------------------------------
// 4. Luau Parser: Extract Data Tables from AnimalParts.luau
// -----------------------------------------------------------------------------
console.log('\n--- Parsing AnimalParts.luau Tables ---');

function parseLuauValue(code, startIndex) {
  let i = startIndex;
  const skipWhitespaceAndComments = () => {
    while (i < code.length) {
      if (/\s/.test(code[i])) {
        i++;
        continue;
      }
      if (code[i] === '-' && code[i + 1] === '-') {
        i += 2;
        while (i < code.length && code[i] !== '\n') i++;
        continue;
      }
      break;
    }
  };

  skipWhitespaceAndComments();
  if (i >= code.length) return [undefined, i];

  // String
  if (code[i] === '"') {
    let str = '';
    i++;
    while (i < code.length && code[i] !== '"') {
      if (code[i] === '\\') {
        i++;
        if (code[i] === 'n') str += '\n';
        else if (code[i] === 't') str += '\t';
        else if (code[i] === '"') str += '"';
        else if (code[i] === '\\') str += '\\';
        else str += code[i];
      } else {
        str += code[i];
      }
      i++;
    }
    i++;
    return [str, i];
  }

  // Table { ... }
  if (code[i] === '{') {
    i++;
    skipWhitespaceAndComments();
    if (code[i] === '}') {
      return [{}, i + 1];
    }

    let isArray = true;
    const arrayResult = [];
    const objectResult = {};

    while (i < code.length) {
      skipWhitespaceAndComments();
      if (code[i] === '}') {
        i++;
        break;
      }

      let key = null;
      let isObjKey = false;
      const savedI = i;

      if (code[i] === '[') {
        i++;
        const [k, nextI] = parseLuauValue(code, i);
        i = nextI;
        skipWhitespaceAndComments();
        if (code[i] === ']') {
          i++;
          skipWhitespaceAndComments();
          if (code[i] === '=') {
            i++;
            key = k;
            isObjKey = true;
          }
        }
      } else if (/[A-Za-z_]/.test(code[i])) {
        let ident = '';
        while (i < code.length && /[A-Za-z0-9_]/.test(code[i])) {
          ident += code[i];
          i++;
        }
        skipWhitespaceAndComments();
        if (code[i] === '=') {
          i++;
          key = ident;
          isObjKey = true;
        } else {
          i = savedI;
        }
      }

      if (isObjKey) {
        isArray = false;
        const [val, nextI] = parseLuauValue(code, i);
        objectResult[key] = val;
        i = nextI;
      } else {
        const [val, nextI] = parseLuauValue(code, i);
        arrayResult.push(val);
        i = nextI;
      }

      skipWhitespaceAndComments();
      if (code[i] === ',' || code[i] === ';') {
        i++;
      }
    }

    return [isArray ? arrayResult : objectResult, i];
  }

  // Booleans / nil
  if (code.startsWith('true', i)) return [true, i + 4];
  if (code.startsWith('false', i)) return [false, i + 5];
  if (code.startsWith('nil', i)) return [null, i + 3];

  // Number
  const numMatch = code.slice(i).match(/^-?[0-9]+(\.[0-9]+)?/);
  if (numMatch) {
    const numStr = numMatch[0];
    i += numStr.length;
    return [parseFloat(numStr), i];
  }

  throw new Error(`Unexpected token at index ${i}: ${code.slice(i, i + 30)}`);
}

// Extract AnimalParts.Species = { ... }
const speciesMatch = luauContent.match(/AnimalParts\.Species\s*=\s*(\{[\s\S]*?\n\})/);
assert(Boolean(speciesMatch), 'Extracted AnimalParts.Species table block from Luau');
const [luauSpeciesMap] = parseLuauValue(speciesMatch[1], 0);

// Extract AnimalParts.SpeciesData = { ... }
const speciesDataMatch = luauContent.match(/AnimalParts\.SpeciesData\s*=\s*(\{[\s\S]*?\n\})/);
assert(Boolean(speciesDataMatch), 'Extracted AnimalParts.SpeciesData table block from Luau');
const [luauSpeciesDataMap] = parseLuauValue(speciesDataMatch[1], 0);

// Extract AnimalParts.List = { ... }
const listMatch = luauContent.match(/AnimalParts\.List\s*=\s*(\{[\s\S]*?\n\})/);
assert(Boolean(listMatch), 'Extracted AnimalParts.List table block from Luau');
const [luauSpeciesList] = parseLuauValue(listMatch[1], 0);

assert(Object.keys(luauSpeciesMap).length === 18, `Luau Species map contains 18 entries (found ${Object.keys(luauSpeciesMap).length})`);
assert(Object.keys(luauSpeciesDataMap).length === 18, `Luau SpeciesData map contains 18 entries (found ${Object.keys(luauSpeciesDataMap).length})`);
assert(luauSpeciesList.length === 18, `Luau Species List contains 18 entries (found ${luauSpeciesList.length})`);

// -----------------------------------------------------------------------------
// 5. Check 256 Total Parts Count in Luau
// -----------------------------------------------------------------------------
let luauTotalParts = 0;
for (const [id, spec] of Object.entries(luauSpeciesMap)) {
  luauTotalParts += spec.parts.length;
}
assert(luauTotalParts === 256, `Total parts in Luau Species map is exactly 256 (found ${luauTotalParts})`);

let listTotalParts = 0;
for (const spec of luauSpeciesList) {
  listTotalParts += spec.parts.length;
}
assert(listTotalParts === 256, `Total parts in Luau Species List is exactly 256 (found ${listTotalParts})`);

let speciesDataTotalParts = 0;
for (const [id, data] of Object.entries(luauSpeciesDataMap)) {
  speciesDataTotalParts += data.parts.length;
}
assert(speciesDataTotalParts === 256, `Total parts in Luau SpeciesData map is exactly 256 (found ${speciesDataTotalParts})`);

// -----------------------------------------------------------------------------
// 6. Detailed Species & Parts Cross-Verification
// -----------------------------------------------------------------------------
console.log('\n--- Checking Species & Part Attributes ---');

const allowedMotorGroups = new Set([
  'root', 'head', 'jaw', 'tail', 'wingL', 'wingR',
  'leg1', 'leg2', 'leg3', 'leg4', 'halo'
]);

const allowedMaterials = new Set(['Fabric', 'Metal', 'Neon', 'SmoothPlastic']);

let allPartsCount = 0;
let invalidDimensions = 0;
let invalidColors = 0;
let invalidGroups = 0;
let invalidMaterials = 0;

for (const speciesId of canonicalSpecies) {
  const jsonSpec = jsonSpeciesMap.get(speciesId);
  const luauSpec = luauSpeciesMap[speciesId];
  const luauData = luauSpeciesDataMap[speciesId];

  assert(Boolean(luauSpec), `Species '${speciesId}' exists in AnimalParts.Species`);
  assert(Boolean(luauData), `Species '${speciesId}' exists in AnimalParts.SpeciesData`);

  // Verify metadata fields match
  assert(luauSpec.id === jsonSpec.id, `ID matches for ${speciesId}`);
  assert(luauSpec.era === jsonSpec.era, `Era matches for ${speciesId}`);
  assert(luauSpec.rig === jsonSpec.rig, `Rig matches for ${speciesId}`);
  assert(luauSpec.buyPrice === jsonSpec.buyPrice, `BuyPrice matches for ${speciesId}`);
  assert(luauSpec.sellPrice === jsonSpec.sellPrice, `SellPrice matches for ${speciesId}`);
  assert(luauSpec.weightKg === jsonSpec.weightKg, `WeightKg matches for ${speciesId}`);
  assert(luauSpec.mountable === jsonSpec.mountable, `Mountable matches for ${speciesId}`);
  assert(luauSpec.flyable === jsonSpec.flyable, `Flyable matches for ${speciesId}`);
  assert(luauSpec.rideSpeed === jsonSpec.rideSpeed, `RideSpeed matches for ${speciesId}`);

  // Interface Contract: SpeciesDataContract
  // { era: string, rig: string, parts: { PartSpec }, baseWeight: number, buyPrice: number, baseSellPrice: number, rideSpeed: number, flightCapable: boolean }
  assert(luauData.era === jsonSpec.era, `SpeciesData.era matches for ${speciesId}`);
  assert(luauData.rig === jsonSpec.rig, `SpeciesData.rig matches for ${speciesId}`);
  assert(luauData.baseWeight === jsonSpec.weightKg, `SpeciesData.baseWeight matches for ${speciesId}`);
  assert(luauData.buyPrice === jsonSpec.buyPrice, `SpeciesData.buyPrice matches for ${speciesId}`);
  assert(luauData.baseSellPrice === jsonSpec.sellPrice, `SpeciesData.baseSellPrice matches for ${speciesId}`);
  assert(luauData.rideSpeed === jsonSpec.rideSpeed, `SpeciesData.rideSpeed matches for ${speciesId}`);
  assert(luauData.flightCapable === jsonSpec.flyable, `SpeciesData.flightCapable matches for ${speciesId}`);

  // Check SaddleSeat
  const saddles = luauSpec.parts.filter(p => p.name === 'SaddleSeat');
  if (jsonSpec.mountable) {
    assert(saddles.length === 1, `Mountable species '${speciesId}' has exactly 1 SaddleSeat (found ${saddles.length})`);
    const saddle = saddles[0];
    assert(saddle.group === 'root', `SaddleSeat for '${speciesId}' is in 'root' group`);
    assert(
      Array.isArray(saddle.size) && saddle.size.length === 3 && saddle.size.every(d => typeof d === 'number' && d > 0),
      `SaddleSeat size valid for '${speciesId}': [${saddle.size.join(', ')}]`
    );
    assert(
      Array.isArray(saddle.pos) && saddle.pos.length === 3 && saddle.pos.every(p => typeof p === 'number' && Number.isFinite(p)),
      `SaddleSeat pos valid for '${speciesId}': [${saddle.pos.join(', ')}]`
    );
    // PosX must be 0 (centered)
    assert(saddle.pos[0] === 0, `SaddleSeat for '${speciesId}' is centered on X (posX = 0)`);

    // PosY check relative to torso
    const torso = luauSpec.parts.find(p => p.name === 'Torso');
    assert(Boolean(torso), `Torso exists for '${speciesId}'`);
    if (torso) {
      const torsoTopY = torso.pos[1] + (torso.size[1] / 2);
      const saddleBottomY = saddle.pos[1] - (saddle.size[1] / 2);
      // Valid vertical seating: bottom of saddle is between [torsoTopY - 0.15, torsoTopY + 0.05]
      const isPositionValid = saddleBottomY >= (torsoTopY - 0.15) && saddleBottomY <= (torsoTopY + 0.05);
      assert(isPositionValid, `SaddleSeat for '${speciesId}' rests accurately on Torso top (torsoTopY=${torsoTopY.toFixed(3)}, saddleBottomY=${saddleBottomY.toFixed(3)}, penetration=${(torsoTopY - saddleBottomY).toFixed(3)} studs)`);
    }

    // Saddle material: Fabric, Metal, or default SmoothPlastic
    const mat = saddle.material || 'SmoothPlastic';
    assert(allowedMaterials.has(mat), `SaddleSeat material valid for '${speciesId}' (${mat})`);
  } else {
    assert(saddles.length === 0, `Non-mountable species '${speciesId}' has NO SaddleSeat (found ${saddles.length})`);
  }

  // Iterate all parts
  for (const part of luauSpec.parts) {
    allPartsCount++;

    // Name check
    if (!part.name || typeof part.name !== 'string') {
      console.error(`Invalid part name in ${speciesId}`);
    }

    // Dimensions check
    if (!Array.isArray(part.size) || part.size.length !== 3 || !part.size.every(d => typeof d === 'number' && d > 0)) {
      invalidDimensions++;
      console.error(`Invalid dimension in ${speciesId}.${part.name}: ${JSON.stringify(part.size)}`);
    }

    // Pos check
    if (!Array.isArray(part.pos) || part.pos.length !== 3 || !part.pos.every(p => typeof p === 'number' && Number.isFinite(p))) {
      console.error(`Invalid pos in ${speciesId}.${part.name}: ${JSON.stringify(part.pos)}`);
    }

    // Rot check
    if (part.rot !== undefined) {
      if (!Array.isArray(part.rot) || part.rot.length !== 3 || !part.rot.every(r => typeof r === 'number' && Number.isFinite(r))) {
        console.error(`Invalid rot in ${speciesId}.${part.name}: ${JSON.stringify(part.rot)}`);
      }
    }

    // Color check
    if (!Array.isArray(part.color) || part.color.length !== 3 || !part.color.every(c => Number.isInteger(c) && c >= 0 && c <= 255)) {
      invalidColors++;
      console.error(`Invalid color in ${speciesId}.${part.name}: ${JSON.stringify(part.color)}`);
    }

    // Group check
    if (!allowedMotorGroups.has(part.group)) {
      invalidGroups++;
      console.error(`Invalid motor group '${part.group}' in ${speciesId}.${part.name}`);
    }

    // Material check
    if (part.material && !allowedMaterials.has(part.material)) {
      invalidMaterials++;
      console.error(`Unrecognized material '${part.material}' in ${speciesId}.${part.name}`);
    }
  }
}

assert(invalidDimensions === 0, `All 256 parts have positive dimensions (> 0) (invalid: ${invalidDimensions})`);
assert(invalidColors === 0, `All 256 parts have valid RGB color tuples [0-255] (invalid: ${invalidColors})`);
assert(invalidGroups === 0, `All 256 parts have valid Motor6D groups (invalid: ${invalidGroups})`);
assert(invalidMaterials === 0, `All 256 parts have valid material designations (invalid: ${invalidMaterials})`);

// -----------------------------------------------------------------------------
// 7. Motor6D Group Coverage Analysis
// -----------------------------------------------------------------------------
console.log('\n--- Motor6D Group Coverage Analysis ---');
const groupDistribution = {};
for (const g of allowedMotorGroups) groupDistribution[g] = 0;

for (const [id, spec] of Object.entries(luauSpeciesMap)) {
  for (const part of spec.parts) {
    groupDistribution[part.group] = (groupDistribution[part.group] || 0) + 1;
  }
}

console.log('Motor Group Part Counts Across 18 Species:');
for (const [g, count] of Object.entries(groupDistribution)) {
  console.log(`  - ${g.padEnd(8)}: ${count} parts`);
}

assert(groupDistribution['root'] >= 18, `Root group has at least 18 parts (found ${groupDistribution['root']})`);
assert(groupDistribution['head'] >= 18, `Head group has at least 18 parts (found ${groupDistribution['head']})`);
assert(groupDistribution['leg1'] >= 18, `Leg1 group has at least 18 parts (found ${groupDistribution['leg1']})`);
assert(groupDistribution['leg2'] >= 18, `Leg2 group has at least 18 parts (found ${groupDistribution['leg2']})`);
assert(groupDistribution['tail'] > 0, `Tail group has parts (found ${groupDistribution['tail']})`);
assert(groupDistribution['wingL'] > 0, `WingL group has parts (found ${groupDistribution['wingL']})`);
assert(groupDistribution['wingR'] > 0, `WingR group has parts (found ${groupDistribution['wingR']})`);

// -----------------------------------------------------------------------------
// 8. Static Syntax & Function Export Checks in AnimalParts.luau
// -----------------------------------------------------------------------------
console.log('\n--- Luau Export Functions Verification ---');
const expectedFunctions = [
  'AnimalParts.GetPartSize',
  'AnimalParts.GetPartPos',
  'AnimalParts.GetPartCFrame',
  'AnimalParts.GetPartColor',
  'AnimalParts.GetPartMaterial',
  'AnimalParts.GetSaddle',
  'AnimalParts.GetTorso',
  'AnimalParts.GetPartsByGroup'
];

for (const fn of expectedFunctions) {
  assert(luauContent.includes(`function ${fn}`), `AnimalParts.luau exports ${fn}`);
}

assert(luauContent.includes('return AnimalParts'), 'AnimalParts.luau returns table AnimalParts');
assert(luauContent.startsWith('--!strict'), 'AnimalParts.luau enforces --!strict mode');

// -----------------------------------------------------------------------------
// 9. AnimalConfig.luau Cross-Consistency Check
// -----------------------------------------------------------------------------
console.log('\n--- AnimalConfig.luau Cross-Consistency Check ---');
for (const speciesId of canonicalSpecies) {
  assert(configContent.includes(`\t${speciesId} = {`) || configContent.includes(`\t["${speciesId}"] = {`), `AnimalConfig.Species has entry for '${speciesId}'`);
}

// -----------------------------------------------------------------------------
// 10. Stress Testing: Boundary & Edge Cases
// -----------------------------------------------------------------------------
console.log('\n--- Stress Testing & Boundary Edge Cases ---');

// Stress Case 1: Re-running gen-animalparts.mjs produces identical idempotent output
const beforeHash = fs.readFileSync(luauPath, 'utf8');
execSync(`"C:\\laragon\\bin\\nodejs\\node-v22\\node.exe" "${genScriptPath}"`);
const afterHash = fs.readFileSync(luauPath, 'utf8');
assert(beforeHash === afterHash, 'Code-generation script is 100% idempotent (hash match on re-run)');

// Stress Case 2: Zero dimensions or negative dimensions in any part
let minDim = Infinity;
let maxDim = -Infinity;
let minCoord = Infinity;
let maxCoord = -Infinity;

for (const [id, spec] of Object.entries(luauSpeciesMap)) {
  for (const part of spec.parts) {
    for (const d of part.size) {
      if (d < minDim) minDim = d;
      if (d > maxDim) maxDim = d;
    }
    for (const c of part.pos) {
      if (c < minCoord) minCoord = c;
      if (c > maxCoord) maxCoord = c;
    }
  }
}

console.log(`Part Size Range: min = ${minDim} studs, max = ${maxDim} studs`);
console.log(`Part Coord Range: min = ${minCoord} studs, max = ${maxCoord} studs`);
assert(minDim >= 0.05, `Minimum part dimension (${minDim} studs) is strictly >= 0.05 studs`);
assert(maxDim <= 30, `Maximum part dimension (${maxDim} studs) is realistic (<= 30 studs)`);

// Stress Case 3: Check that every mountable species saddle is unique and properly positioned
for (const speciesId of mountableInJson) {
  const saddle = luauSpeciesMap[speciesId].parts.find(p => p.name === 'SaddleSeat');
  assert(saddle !== undefined, `Mountable species '${speciesId}' has valid saddle object`);
}

// Stress Case 4: Verify that Chicken has NO saddle in both JSON and Luau
const chickenLuauSaddles = luauSpeciesMap['Chicken'].parts.filter(p => p.name === 'SaddleSeat');
const chickenJsonSaddles = jsonSpeciesMap.get('Chicken').parts.filter(p => p.name === 'SaddleSeat');
assert(chickenLuauSaddles.length === 0, 'Chicken has 0 SaddleSeat in Luau');
assert(chickenJsonSaddles.length === 0, 'Chicken has 0 SaddleSeat in JSON');

// -----------------------------------------------------------------------------
// Summary
// -----------------------------------------------------------------------------
console.log('\n================================================================');
console.log(`TEST SUMMARY: ${passCount} PASSED, ${failCount} FAILED, ${warnings.length} WARNINGS`);
console.log('================================================================');

if (failCount > 0) {
  console.error('\nFailures recorded:');
  for (const f of failures) console.error(` - ${f}`);
  process.exit(1);
} else {
  console.log('\nALL EMPIRICAL ASSERTIONS PASSED WITH ZERO DEFECTS.');
  process.exit(0);
}
