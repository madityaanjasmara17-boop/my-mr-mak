import { execSync } from 'child_process';
import fs from 'fs';
import path from 'path';

const expr = "(() => {" +
  "const items = Array.from(document.querySelectorAll('[role=\"option\"]'));" +
  "const skirt = items.find(el => el.innerText.includes('skirt'));" +
  "const boots = items.find(el => el.innerText.includes('boot'));" +
  "return {" +
  "  skirt: skirt ? (skirt.querySelector('img') ? skirt.querySelector('img').src : null) : null," +
  "  boots: boots ? (boots.querySelector('img') ? boots.querySelector('img').src : null) : null" +
  "};" +
"})()";

const raw = execSync(`node scripts/adfree.mjs evaluate "${expr}"`, { encoding: 'utf8' });
const res = JSON.parse(raw).value || {};
console.log('Found full URLs:', res);

async function download(url, filename) {
  if (!url) {
    console.warn('No URL for', filename);
    return;
  }
  const destDir = path.resolve('workspace/2026-11-16_magical-girl-parts-breakdown/visuals/parts');
  const userDestDir = 'C:\\Users\\Admin\\Downloads\\magical_girl_parts\\generated_parts';
  const response = await fetch(url);
  const buf = Buffer.from(await response.arrayBuffer());
  fs.writeFileSync(path.join(destDir, filename), buf);
  fs.writeFileSync(path.join(userDestDir, filename), buf);
  console.log(`Saved ${filename} (${Math.round(buf.length / 1024)} KB)`);
}

async function run() {
  if (res.skirt) await download(res.skirt, '05_rok.png');
  if (res.boots) await download(res.boots, '06_sepatu_boots.png');
}

run().catch(console.error);
