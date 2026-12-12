import fs from 'fs';

const mapBlueprint = fs.readFileSync('workspace/2026-11-10_nusa-food/map-blueprint.html', 'utf8');
const lines = mapBlueprint.split('\n');
lines.forEach((l, idx) => {
  if (/Rendang|Rawon|Mie Aceh|Bika Ambon|Gudeg/.test(l)) {
    console.log(`L${idx+1}: ${l}`);
  }
});
