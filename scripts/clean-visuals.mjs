import fs from 'fs';
import path from 'path';

function getFiles(dir) {
  let results = [];
  if (!fs.existsSync(dir)) return results;
  const list = fs.readdirSync(dir);
  for (const file of list) {
    const full = path.join(dir, file);
    const stat = fs.statSync(full);
    if (stat.isDirectory()) {
      results = results.concat(getFiles(full));
    } else if (full.endsWith('.png') || full.endsWith('.jpg')) {
      results.push(full);
    }
  }
  return results;
}

const targetDir = path.resolve('workspace/2026-10-28_bertahan-100-hari-parasite/visuals');
const files = getFiles(targetDir);

console.log(`Found ${files.length} image files in ${targetDir}`);
let validPng = 0;
let fakePng = 0;
const deleted = [];

for (const f of files) {
  const buf = Buffer.alloc(4);
  const fd = fs.openSync(f, 'r');
  fs.readSync(fd, buf, 0, 4, 0);
  fs.closeSync(fd);
  const isPng = buf[0] === 0x89 && buf[1] === 0x50 && buf[2] === 0x4e && buf[3] === 0x47;
  const isJpg = buf[0] === 0xff && buf[1] === 0xd8;

  if (!isPng && !isJpg) {
    fakePng++;
    fs.unlinkSync(f);
    deleted.push(f);
  } else {
    validPng++;
  }
}

console.log(`Valid images: ${validPng}`);
console.log('Valid file list:', files.filter(f => !deleted.includes(f)));
console.log(`Corrupted/Login HTML deleted: ${deleted.length}`);
if (deleted.length > 0) {
  console.log('Sample deleted:', deleted.slice(0, 5));
}
