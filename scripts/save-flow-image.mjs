import fs from 'fs';
import path from 'path';

const [,, jsonPath] = process.argv;
if (!jsonPath) {
  console.error('Usage: node save-flow-image.mjs <jsonPath>');
  process.exit(1);
}

const raw = fs.readFileSync(jsonPath, 'utf8');
const items = JSON.parse(raw);
const baseDir = path.resolve('workspace/2026-11-04_kabur-dari-tom');

for (const item of items) {
  const fullPath = path.join(baseDir, item.file);
  const dir = path.dirname(fullPath);
  if (!fs.existsSync(dir)) {
    fs.mkdirSync(dir, { recursive: true });
  }
  const cleanBase64 = item.base64.replace(/^data:image\/\w+;base64,/, '');
  const buf = Buffer.from(cleanBase64, 'base64');
  fs.writeFileSync(fullPath, buf);
  console.log(`Saved ${item.file} (${buf.length} bytes)`);
}

