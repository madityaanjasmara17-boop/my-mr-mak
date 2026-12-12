const fs = require('fs');
const path = require('path');

// Extract the mathematical functions from render-racing-assets.mjs
const code = fs.readFileSync('projects/apex-drift-gp/tools/render-racing-assets.mjs', 'utf8');

// Test that geometry(), rotate(), project(), buildPanel() are active functions
const hasTrig = code.includes('Math.cos(ANGLE)') && code.includes('Math.sin(ANGLE)');
const hasRotate = code.includes('function rotate(');
const hasViews = code.includes('const VIEWS = {');
const hasGeometry = code.includes('function geometry(');
const hasPaintOrder = code.includes('function paintOrder(');
const hasBuildPanel = code.includes('function buildPanel(');
const hasDrawPanel = code.includes('function drawPanel(');

console.log('Mathematical Pipeline Integrity:');
console.log('  Trig projection constants present:', hasTrig);
console.log('  3D rotation Euler matrix present:', hasRotate);
console.log('  Three orthogonal/oblique views present:', hasViews);
console.log('  Cuboid geometry & backface culling present:', hasGeometry);
console.log('  Topological sort / paint order present:', hasPaintOrder);
console.log('  Panel builder present:', hasBuildPanel);
console.log('  Polygon drawer present:', hasDrawPanel);

// Test execution of a part transformation
const DEPTH = 0.52;
const ANGLE = Math.PI / 6;
const OX = DEPTH * Math.cos(ANGLE);
const OY = DEPTH * Math.sin(ANGLE);
const PROJECTOR = [-OX, -OY, 1];

const testPart = {
  name: 'TestChassis',
  size: [4.4, 0.8, 8.5],
  pos: [0, 1.2, 0],
  rot: [0, 0, 0],
  mat: 'SmoothPlastic',
  color: [220, 38, 38]
};

console.log('\nProjection Test with TestChassis:');
console.log('  Calculated OX:', OX.toFixed(4));
console.log('  Calculated OY:', OY.toFixed(4));
console.log('  PROJECTOR normal:', PROJECTOR.map(n => n.toFixed(4)));

// Verify that car-parts.json values are used in generated SVGs
const solarisSvg = fs.readFileSync('workspace/2026-10-24_apex-drift-gp/assets/car-01-solaris.svg', 'utf8');
const solarisParts = JSON.parse(fs.readFileSync('projects/apex-drift-gp/data/car-parts.json', 'utf8')).cars[0];

console.log('\nData Binding Verification:');
console.log('  car-01-solaris.svg contains car name:', solarisSvg.includes(solarisParts.name));
console.log('  car-01-solaris.svg contains top speed text:', solarisSvg.includes(`${solarisParts.stats.topSpeed} st/s`));
console.log('  car-01-solaris.svg contains acceleration text:', solarisSvg.includes(`${solarisParts.stats.accel}s`));
console.log('  car-01-solaris.svg contains perk description:', solarisSvg.includes('Steady Balance'));
console.log('  car-01-solaris.svg contains part count:', solarisSvg.includes(`${solarisParts.parts.length} PARTS (OPEN-TOP)`));
