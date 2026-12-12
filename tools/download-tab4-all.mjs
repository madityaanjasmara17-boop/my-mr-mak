import { Bridge } from '../scripts/adfree-bridge/client.mjs';
import fs from 'fs';
import path from 'path';

async function main() {
  const b = new Bridge();
  const tmpDir = path.resolve('scratch/inspect_tab4');
  fs.mkdirSync(tmpDir, { recursive: true });

  const imgs = await b.evalIn(4, () => {
    return Array.from(document.querySelectorAll('img'))
      .filter(i => i.src && i.src.includes('/asb/'))
      .map(i => ({ src: i.src, alt: i.alt || '' }));
  });

  console.log(`Found ${imgs.length} /asb/ images on tab 4.`);

  for (let idx = 0; idx < imgs.length; idx++) {
    const item = imgs[idx];
    const dataUrl = await b.evalIn(4, (src) => {
      const img = Array.from(document.querySelectorAll('img')).find(i => i.src === src);
      if (!img) return null;
      const canvas = document.createElement('canvas');
      canvas.width = img.naturalWidth || img.width;
      canvas.height = img.naturalHeight || img.height;
      const ctx = canvas.getContext('2d');
      try {
        ctx.drawImage(img, 0, 0);
        return canvas.toDataURL('image/png');
      } catch (e) {
        return null;
      }
    }, item.src);

    if (dataUrl && dataUrl.startsWith('data:image/png;base64,')) {
      const base64Data = dataUrl.replace(/^data:image\/png;base64,/, '');
      const buf = Buffer.from(base64Data, 'base64');
      const filename = `tab4_img_${String(idx).padStart(2, '0')}.png`;
      fs.writeFileSync(path.join(tmpDir, filename), buf);
      console.log(`Saved [${idx}] as ${filename} (${Math.round(buf.length / 1024)} KB) - Alt: ${item.alt.slice(0, 40)}`);
    } else {
      console.log(`Failed to extract [${idx}]`);
    }
  }
}

main().catch(console.error);
