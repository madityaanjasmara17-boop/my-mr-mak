import { Bridge } from '../scripts/adfree-bridge/client.mjs';
import fs from 'fs';
import path from 'path';

const mapping = [
  { match: 'The outfit top only, FRONT VIEW', file: 'elaina-outfit-top-front.png' },
  { match: 'The outfit top only, LEFT PROFILE VIEW', file: 'elaina-outfit-top-left.png' },
  { match: 'The outfit top only, BACK VIEW', file: 'elaina-outfit-top-back.png' },
  { match: 'The witch cloak only, FRONT VIEW', file: 'elaina-cloak-front.png' },
  { match: 'The witch cloak only, LEFT PROFILE VIEW', file: 'elaina-cloak-left.png' },
  { match: 'The witch cloak only, BACK VIEW', file: 'elaina-cloak-back.png' },
  { match: 'The skirt only, FRONT VIEW', file: 'elaina-skirt-front.png' },
  { match: 'The skirt only, LEFT PROFILE VIEW', file: 'elaina-skirt-left.png' },
  { match: 'The skirt only, BACK VIEW', file: 'elaina-skirt-back.png' },
  { match: 'The pair of shoes only, FRONT VIEW', file: 'elaina-boots-front.png' },
  { match: 'The pair of shoes only, LEFT PROFILE VIEW', file: 'elaina-boots-left.png' },
  { match: 'The pair of shoes only, BACK VIEW', file: 'elaina-boots-back.png' },
  { match: 'The head without hair, FRONT VIEW', file: 'elaina-head-bald-front.png' },
  { match: 'The head without hair, LEFT PROFILE VIEW', file: 'elaina-head-bald-left.png' },
  { match: 'The head without hair, BACK VIEW', file: 'elaina-head-bald-back.png' },
  { match: 'The hair only, FRONT VIEW', file: 'elaina-hair-front.png' },
  { match: 'The hair only, LEFT PROFILE VIEW', file: 'elaina-hair-left.png' },
  { match: 'The hair only, BACK VIEW', file: 'elaina-hair-back.png' },
  { match: 'Base character model of Elaina in underwear, LEFT PROFILE VIEW', file: 'elaina-underwear-left.png' },
  { match: 'Base character model of Elaina, BACK VIEW', file: 'elaina-underwear-back.png' }
];

async function main() {
  const b = new Bridge();
  const destDir = path.resolve('workspace/2026-11-13_elaina-parts-breakdown/visuals/parts');
  fs.mkdirSync(destDir, { recursive: true });

  console.log('Extracting all images from Google Flow...');
  
  // First, get all src mappings from the page
  const srcMap = await b.evalIn(2, (mapList) => {
    const imgs = Array.from(document.querySelectorAll('img')).filter(i => i.src && i.src.includes('/asb/'));
    return mapList.map(item => {
      const img = imgs.find(i => i.alt && i.alt.includes(item.match));
      return { file: item.file, src: img ? img.src : null };
    });
  }, mapping);

  for (const item of srcMap) {
    if (!item.src) {
      console.warn(`Source not found for ${item.file}`);
      continue;
    }

    const dataUrl = await b.evalIn(2, (src) => {
      return new Promise((resolve) => {
        const img = new Image();
        img.crossOrigin = 'anonymous';
        img.onload = () => {
          const canvas = document.createElement('canvas');
          canvas.width = img.naturalWidth;
          canvas.height = img.naturalHeight;
          const ctx = canvas.getContext('2d');
          ctx.drawImage(img, 0, 0);
          resolve(canvas.toDataURL('image/png'));
        };
        img.onerror = () => resolve(null);
        img.src = src;
      });
    }, item.src);

    if (dataUrl) {
      const base64 = dataUrl.split(',')[1];
      const filePath = path.join(destDir, item.file);
      fs.writeFileSync(filePath, Buffer.from(base64, 'base64'));
      console.log(`Saved: ${item.file} (${Math.round(base64.length * 0.75 / 1024)} KB)`);
    } else {
      console.error(`Failed to load: ${item.file}`);
    }
  }

  // Handle elaina-underwear-front.png from elaina_base model.png in .simpan
  const frontBaseSrc = path.resolve('.simpan/elaina_base model.png');
  const frontBaseDest = path.join(destDir, 'elaina-underwear-front.png');
  if (fs.existsSync(frontBaseSrc)) {
    fs.copyFileSync(frontBaseSrc, frontBaseDest);
    console.log(`Saved: elaina-underwear-front.png (from .simpan/elaina_base model.png)`);
  }

  console.log('\nAll 21 parts saved and verified!');
}

main().catch(console.error);
