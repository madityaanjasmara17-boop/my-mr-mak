import fs from 'fs';
import path from 'path';

async function main() {
  const destDir = path.resolve('workspace/2026-11-16_magical-girl-parts-breakdown/visuals/parts');
  const userDestDir = 'C:\\Users\\Admin\\Downloads\\magical_girl_parts\\generated_parts';
  fs.mkdirSync(destDir, { recursive: true });
  fs.mkdirSync(userDestDir, { recursive: true });

  console.log('Fetching generated image list via adfree evaluate...');

  const { execSync } = await import('child_process');
  
  const evalExpr = "(() => {" +
    "const imgs = Array.from(document.querySelectorAll('img')).filter(i => i.src && i.src.includes('/asb/'));" +
    "return imgs.map(i => ({ alt: i.alt || '', src: i.src }));" +
    "})()";

  const raw = execSync(`node scripts/adfree.mjs evaluate "${evalExpr}"`, { encoding: 'utf8' });
  const parsed = JSON.parse(raw);
  const imgs = parsed.value || [];

  console.log(`Found ${imgs.length} images total on page.`);

  const targets = [
    { name: '02_kepala_tanpa_rambut_dan_badan.png', match: ['head and neck', 'character reference sheet anime'] },
    { name: '03_rambut.png', match: ['only the long white hair', 'magical girl hair'] },
    { name: '04_baju_corset.png', match: ['only the outfit top', 'magical girl outfit'] },
    { name: '05_rok.png', match: ['only the skirt', 'magical girl skirt'] },
    { name: '06_sepatu_boots.png', match: ['knee-high boots', 'magical girl boot'] },
    { name: '07_sarung_tangan.png', match: ['pair of gloves', 'magical girl gloves'] },
    { name: '08_jubah_cape.png', match: ['witch cape', 'cape/cloak'] },
    { name: '09_tongkat_sihir.png', match: ['magic wand', 'wand reference'] }
  ];

  for (const t of targets) {
    const found = imgs.find(i => {
      const alt = (i.alt || '').toLowerCase();
      return t.match.some(m => alt.includes(m.toLowerCase()));
    });

    if (found) {
      console.log(`Matched ${t.name} -> downloading ${found.src.substring(0, 60)}...`);
      const res = await fetch(found.src);
      const buf = Buffer.from(await res.arrayBuffer());
      fs.writeFileSync(path.join(destDir, t.name), buf);
      fs.writeFileSync(path.join(userDestDir, t.name), buf);
      console.log(`  Saved ${t.name} (${Math.round(buf.length / 1024)} KB)`);
    } else {
      console.warn(`  Not found for ${t.name}`);
    }
  }

  console.log('Finished saving all ready parts!');
}

main().catch(console.error);
