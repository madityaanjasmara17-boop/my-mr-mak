const fs = require('fs');
const path = require('path');

const carPartsPath = path.resolve('projects/apex-drift-gp/data/car-parts.json');
const assetsDir = path.resolve('workspace/2026-10-24_apex-drift-gp/assets');

console.log('--- 1. Testing car-parts.json ---');
const rawData = fs.readFileSync(carPartsPath, 'utf8');
const data = JSON.parse(rawData);
console.log('Total cars defined:', data.cars.length);

const expectedCarIds = [
  'solaris_roadster',
  'baja_dune_buggy',
  'kyoto_touge_s2000',
  'valkyrie_classic_67',
  'glacier_spike',
  'vulcan_forge',
  'cyberpunk_neon_spider',
  'jungle_viper',
  'aero_formula_zero',
  'hyperion_astral'
];

let idMismatch = false;
expectedCarIds.forEach((id, i) => {
  if (data.cars[i].id !== id) {
    console.error(`Mismatch at index ${i}: expected ${id}, found ${data.cars[i].id}`);
    idMismatch = true;
  }
});
if (!idMismatch) console.log('All 10 car IDs match expected specification in exact order.');

console.log('\n--- 2. Checking open-top geometry and parts count ---');
data.cars.forEach(c => {
  const parts = c.parts;
  const count = parts.length;
  const hasSeat = parts.some(p => p.name.toLowerCase().includes('seat'));
  const hasWheel = parts.some(p => p.name.toLowerCase().includes('wheel') || p.name.toLowerCase().includes('yoke'));
  const hasVisorOrRoll = parts.some(p => {
    const n = p.name.toLowerCase();
    return n.includes('roll') || n.includes('visor') || n.includes('screen') || n.includes('halo') || n.includes('cage');
  });
  const wheelCount = parts.filter(p => /^wheel[fr][lr]$/i.test(p.name)).length;
  console.log(`${c.id}: ${count} parts | seat: ${hasSeat} | steering: ${hasWheel} | roll/visor: ${hasVisorOrRoll} | road wheels: ${wheelCount}`);
});

console.log('\n--- 3. Checking all 18 SVG files in workspace assets ---');
const expectedFiles = [
  'car-01-solaris.svg',
  'car-02-buggy.svg',
  'car-03-kyoto.svg',
  'car-04-valkyrie.svg',
  'car-05-glacier.svg',
  'car-06-vulcan.svg',
  'car-07-cyber.svg',
  'car-08-jungle.svg',
  'car-09-formula.svg',
  'car-10-hyperion.svg',
  'lineup-cars-1-5.svg',
  'lineup-cars-6-10.svg',
  'map-00-lobby.svg',
  'map-01-mountain.svg',
  'map-02-lava.svg',
  'map-03-ice.svg',
  'map-04-cybercity.svg',
  'map-05-jungle.svg'
];

let assetsValid = true;
expectedFiles.forEach(f => {
  const fp = path.join(assetsDir, f);
  if (!fs.existsSync(fp)) {
    console.error(`MISSING: ${f}`);
    assetsValid = false;
    return;
  }
  const stat = fs.statSync(fp);
  const content = fs.readFileSync(fp, 'utf8');
  const validXml = content.startsWith('<svg') && content.trim().endsWith('</svg>');
  const sizeKb = (stat.size / 1024).toFixed(1);
  const sizePass = stat.size > 3000;
  if (!validXml || !sizePass) assetsValid = false;
  console.log(`${f.padEnd(24)} -> ${stat.size} bytes (${sizeKb} KB) | SVG tags: ${validXml} | > 3KB: ${sizePass}`);
});
console.log('Assets check result:', assetsValid ? 'ALL PASS' : 'FAILURES FOUND');

console.log('\n--- 4. Checking Shortcuts in Track Maps ---');
const trackMaps = ['map-01-mountain.svg', 'map-02-lava.svg', 'map-03-ice.svg', 'map-04-cybercity.svg', 'map-05-jungle.svg'];
trackMaps.forEach(m => {
  const content = fs.readFileSync(path.join(assetsDir, m), 'utf8');
  const hasScA = content.includes('JALAN PINTAS A:');
  const hasScB = content.includes('JALAN PINTAS B:');
  const hasTimeDelta = /-\d+\.\d+s/.test(content);
  console.log(`${m}: Shortcut A present: ${hasScA} | Shortcut B present: ${hasScB} | Time delta present: ${hasTimeDelta}`);
});
