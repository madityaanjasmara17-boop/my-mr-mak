import { Bridge } from '../scripts/adfree-bridge/client.mjs';
import fs from 'fs';

async function main() {
  const b = new Bridge();
  const res = await b.evalIn(4, () => {
    const img = document.querySelector('img[src*="/asb/ANqvLOZJ4CRl-oPOzvV7dp_J2zUMPFpgXOA8-x5qzc"]');
    if (!img) return { error: 'Image element not found' };
    const canvas = document.createElement('canvas');
    canvas.width = img.naturalWidth || img.width;
    canvas.height = img.naturalHeight || img.height;
    const ctx = canvas.getContext('2d');
    try {
      ctx.drawImage(img, 0, 0);
      return { dataUrl: canvas.toDataURL('image/png').substring(0, 100), width: canvas.width, height: canvas.height };
    } catch (e) {
      return { error: e.message };
    }
  });

  console.log('Result:', res);
}

main().catch(console.error);
