import { execSync } from 'child_process';
import fs from 'fs';
import path from 'path';

const expr = "(() => {" +
  "const imgs = Array.from(document.querySelectorAll('img')).filter(i => i.src && i.src.includes('/asb/'));" +
  "const matches = imgs.filter(i => (i.alt || '').includes('Character turnaround reference sheet, 2D Japanese anime cel shading, plain white backgroun'));" +
  "return matches.map(i => i.src);" +
"})()";

const raw = execSync(`node scripts/adfree.mjs evaluate "${expr}"`, { encoding: 'utf8' });
const urls = JSON.parse(raw).value || [];
console.log('Found base body URLs:', urls.length);

async function download(url, filename) {
  const destDir = path.resolve('workspace/2026-11-16_magical-girl-parts-breakdown/visuals/parts');
  const userDestDir = 'C:\\Users\\Admin\\Downloads\\magical_girl_parts\\generated_parts';
  const response = await fetch(url);
  const buf = Buffer.from(await response.arrayBuffer());
  fs.writeFileSync(path.join(destDir, filename), buf);
  fs.writeFileSync(path.join(userDestDir, filename), buf);
  console.log(`Saved ${filename} (${Math.round(buf.length / 1024)} KB)`);
}

async function run() {
  if (urls.length > 0) {
    await download(urls[0], '01_badan_bra_underwear.png');
    // Save variations if any
    for (let i = 1; i < urls.length; i++) {
      await download(urls[i], `01_badan_bra_underwear_v${i + 1}.png`);
    }
  }
}

run().catch(console.error);
