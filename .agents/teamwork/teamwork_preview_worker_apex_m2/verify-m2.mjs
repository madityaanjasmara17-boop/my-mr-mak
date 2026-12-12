import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';

const root = path.resolve('.');
console.log('--- Apex Drift GP Milestone 2 Verification Suite ---');

// 1. workspace.json verification
const wsPath = path.join(root, 'workspace/workspace.json');
const wsContent = fs.readFileSync(wsPath, 'utf8');
const wsJson = JSON.parse(wsContent);
const apexEntity = wsJson.entities.find(e => e.id === 'apex-drift-gp');
assert.ok(apexEntity, 'apex-drift-gp must be present in workspace.json');
assert.equal(apexEntity.folder, '2026-10-24_apex-drift-gp');
assert.equal(apexEntity.pinned, true);
assert.equal(apexEntity.status, 'active');
assert.equal(apexEntity.defaultStep, 0);
assert.equal(apexEntity.steps.length, 4);
console.log('✓ workspace.json validation passed (valid JSON, apex-drift-gp registered, 4 steps)');

// 2. HTML Files existence and standards
const folder = path.join(root, 'workspace', apexEntity.folder);
const requiredFiles = ['index.html', 'cars.html', 'tracks.html', 'codebase.html'];

for (const file of requiredFiles) {
  const filePath = path.join(folder, file);
  assert.ok(fs.existsSync(filePath), `Missing file: ${filePath}`);
  const html = fs.readFileSync(filePath, 'utf8');
  assert.ok(html.length > 5000, `${file} is too short (${html.length} bytes)`);
  assert.match(html, /<html\s+data-mak-report="document"\s+lang="id">/i, `${file} must include data-mak-report="document" and lang="id"`);
  assert.match(html, /\.\.\/_shared\/report\.css/, `${file} must link report.css`);
  assert.match(html, /\.\.\/_shared\/examples\.css/, `${file} must link examples.css`);
  assert.match(html, /\.\.\/_shared\/report\.js/, `${file} must link report.js`);
  assert.match(html, /<nav class="nav-tabs">/, `${file} must have navigation tabs`);
  assert.match(html, new RegExp(`<a href="${file}" class="nav-tab active">`), `${file} must have active nav tab`);

  // Verify all image links
  const imgMatches = [...html.matchAll(/<img[^>]+src="([^">]+)"[^>]*>/g)];
  for (const match of imgMatches) {
    const src = match[1];
    const imgPath = path.join(folder, src);
    assert.ok(fs.existsSync(imgPath), `Broken image reference in ${file}: ${src}`);
    const imgStat = fs.statSync(imgPath);
    assert.ok(imgStat.size > 1000, `Image asset ${src} is suspiciously small: ${imgStat.size} bytes`);
  }
  console.log(`✓ ${file} verified (${html.length} bytes, valid standard markup, ${imgMatches.length} images confirmed on disk)`);
}

// 3. Tab-specific deep checks
const indexHtml = fs.readFileSync(path.join(folder, 'index.html'), 'utf8');
assert.match(indexHtml, /Pilar 1: Kinematika Avatar Open-Cockpit/);
assert.match(indexHtml, /Pilar 2: Rantai Drift-to-Nitro 3-Tier/);
assert.match(indexHtml, /Pilar 3: Kotak Skill Taktis &amp; Fair Counterplay/);
assert.match(indexHtml, /Pilar 4: Holo-Drone Auto-Recovery Instan/);
assert.match(indexHtml, /Pilar 5: Ergonomi Universal/);
assert.match(indexHtml, /Stage 1: Blue Spark/);
assert.match(indexHtml, /Stage 2: Orange Flame/);
assert.match(indexHtml, /Stage 3: Purple-Gold Plasma/);
assert.match(indexHtml, /1\. Plasma Homing Missile/);
assert.match(indexHtml, /10\. Storm Magnet/);
assert.match(indexHtml, /Auto-Accelerate/);
assert.match(indexHtml, /Capsized \/ Kebalik/);
assert.match(indexHtml, /GhostRacer/);
console.log('✓ index.html content checks passed (5 pillars, 3 drift sparks, 10 skills, mobile UX, holo-drone)');

const carsHtml = fs.readFileSync(path.join(folder, 'cars.html'), 'utf8');
assert.match(carsHtml, /lineup-cars-1-5\.svg/);
assert.match(carsHtml, /lineup-cars-6-10\.svg/);
for (let i = 1; i <= 10; i++) {
  const pad = String(i).padStart(2, '0');
  assert.match(carsHtml, new RegExp(`car-${pad}-`));
}
assert.match(carsHtml, /Solaris Roadster MK-I/);
assert.match(carsHtml, /Baja Dune Buggy X/);
assert.match(carsHtml, /Kyoto Touge S2000/);
assert.match(carsHtml, /Valkyrie Classic '67/);
assert.match(carsHtml, /Glacier Spike Barchetta/);
assert.match(carsHtml, /Vulcan Forge Track-Day/);
assert.match(carsHtml, /Cyberpunk Neon Spider/);
assert.match(carsHtml, /Jungle Viper Ralley-Raid/);
assert.match(carsHtml, /Aero Formula Zero/);
assert.match(carsHtml, /Hyperion Astral Speedster/);
assert.match(carsHtml, /ChassisBase/);
assert.match(carsHtml, /DriverSeat/);
assert.match(carsHtml, /SteeringWheel/);
assert.match(carsHtml, /RollHoop/);
assert.match(carsHtml, /NitroThrusterL/);
console.log('✓ cars.html content checks passed (2 lineups, all 10 cars, parts tables, stats)');

const tracksHtml = fs.readFileSync(path.join(folder, 'tracks.html'), 'utf8');
assert.match(tracksHtml, /map-00-lobby\.svg/);
assert.match(tracksHtml, /map-01-mountain\.svg/);
assert.match(tracksHtml, /map-02-lava\.svg/);
assert.match(tracksHtml, /map-03-ice\.svg/);
assert.match(tracksHtml, /map-04-cybercity\.svg/);
assert.match(tracksHtml, /map-05-jungle\.svg/);
assert.match(tracksHtml, /Coach Raka/);
assert.match(tracksHtml, /Broken Bridge Nitro Gorge Leap/);
assert.match(tracksHtml, /Hidden Waterfall Tunnel/);
assert.match(tracksHtml, /Geyser Updraft Sky-Ramp/);
assert.match(tracksHtml, /Cooling Slag Pipe Cut-Through/);
assert.match(tracksHtml, /Floating Iceberg Hopping Path/);
assert.match(tracksHtml, /Crystal Half-Pipe Wall-Ride/);
assert.match(tracksHtml, /Holo-Billboard Rooftop Jump/);
assert.match(tracksHtml, /Subway Maintenance Service Tunnel/);
assert.match(tracksHtml, /Overgrown Temple Roof Vine-Ramp/);
assert.match(tracksHtml, /Sunken Serpent Idol Gate/);
console.log('✓ tracks.html content checks passed (Lobby + 5 tracks + 10 shortcuts)');

const codebaseHtml = fs.readFileSync(path.join(folder, 'codebase.html'), 'utf8');
assert.match(codebaseHtml, /ReplicatedStorage/);
assert.match(codebaseHtml, /ServerScriptService/);
assert.match(codebaseHtml, /StarterPlayerScripts/);
assert.match(codebaseHtml, /StarterGui/);
assert.match(codebaseHtml, /Hooke's Law/);
assert.match(codebaseHtml, /Ackermann/);
assert.match(codebaseHtml, /Pacejka/);
assert.match(codebaseHtml, /CarConfig\.luau/);
assert.match(codebaseHtml, /CarModelBuilder\.luau/);
assert.match(codebaseHtml, /RaycastVehicleController\.luau/);
assert.match(codebaseHtml, /RaceAndRecoveryService\.luau/);
assert.match(codebaseHtml, /Rule 22/);
assert.match(codebaseHtml, /Rule 25/);
assert.match(codebaseHtml, /Rule 43/);
console.log('✓ codebase.html content checks passed (Architecture, raycast math, full Luau code, compliance table)');

console.log('--- ALL MILESTONE 2 CHECKS PASSED PERFECTLY (100%) ---');
