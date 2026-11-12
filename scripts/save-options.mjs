import fs from 'fs';
import path from 'path';

const [,, jsonPath, entityId] = process.argv;
if (!jsonPath || !entityId) {
  console.error('Usage: node save-options.mjs <jsonPath> <entityId>');
  process.exit(1);
}

const raw = fs.readFileSync(jsonPath, 'utf8');
const data = JSON.parse(raw);

const targetDir = path.resolve(`workspace/2026-10-28_bertahan-100-hari-parasite/visuals/${entityId}`);
if (!fs.existsSync(targetDir)) {
  fs.mkdirSync(targetDir, { recursive: true });
}

// 4 views: front, left, right, back
const angles = ['front', 'left', 'right', 'back'];

data.forEach((item, idx) => {
  const angle = angles[idx] || `angle-${idx}`;
  const outFile = path.join(targetDir, `${entityId}-${angle}.png`);
  const buf = Buffer.from(item.base64, 'base64');
  fs.writeFileSync(outFile, buf);
  
  // verify PNG header
  const isPng = buf[0] === 0x89 && buf[1] === 0x50 && buf[2] === 0x4e && buf[3] === 0x47;
  console.log(`Saved ${outFile}: ${buf.length} bytes, valid PNG: ${isPng}, dimensions: ${item.width}x${item.height}`);
});

