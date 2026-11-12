import fs from 'fs';
import path from 'path';

const [,, stepFile] = process.argv;
if (!stepFile) {
  console.error('Usage: node extract-saved-step.mjs <stepFile>');
  process.exit(1);
}

const raw = fs.readFileSync(stepFile, 'utf8');
const jsonMatch = raw.match(/```json\r?\n([\s\S]*?)\r?\n```/);
if (!jsonMatch) {
  console.error('Could not find json in', stepFile);
  process.exit(1);
}

const parsed = JSON.parse(jsonMatch[1]);
const list = Array.isArray(parsed) ? parsed : [parsed];
const baseDir = path.resolve('workspace/2026-11-04_kabur-dari-tom');

for (const data of list) {
  const targetFile = path.join(baseDir, data.file);
  const targetDir = path.dirname(targetFile);

  if (!fs.existsSync(targetDir)) {
    fs.mkdirSync(targetDir, { recursive: true });
  }

  const buf = Buffer.from(data.b64, 'base64');
  fs.writeFileSync(targetFile, buf);
  console.log(`Successfully saved ${data.file} (${buf.length} bytes, PNG header: ${buf[0] === 0x89 && buf[1] === 0x50})`);
}
