import fs from 'node:fs';
import path from 'node:path';

const [,, inputFile, destFile] = process.argv;
if (!inputFile || !destFile) {
  console.error("Usage: node tools/save-tpose.mjs <inputFile> <destFile>");
  process.exit(1);
}

const txt = fs.readFileSync(inputFile, 'utf8');
const match = txt.match(/data:image\/[^;]+;base64,([A-Za-z0-9+/=]+)/);
if (!match) {
  console.error("No base64 image data found in", inputFile);
  process.exit(1);
}

const buf = Buffer.from(match[1], 'base64');
const dest = path.resolve(destFile);
fs.mkdirSync(path.dirname(dest), { recursive: true });
fs.writeFileSync(dest, buf);
console.log(`Successfully saved ${buf.length} bytes to ${dest}`);

