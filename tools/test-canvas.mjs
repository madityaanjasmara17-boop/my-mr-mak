import { Bridge } from '../scripts/adfree-bridge/client.mjs';
import fs from 'fs';

async function main() {
  const b = new Bridge();
  const dataUrl = await b.evalIn(2, () => {
    const img = Array.from(document.querySelectorAll('img')).find(i => i.src.includes('asb/ANqvLOaA1Wyz'));
    if (!img) return { error: 'img not found' };
    const canvas = document.createElement('canvas');
    canvas.width = img.naturalWidth;
    canvas.height = img.naturalHeight;
    const ctx = canvas.getContext('2d');
    try {
      ctx.drawImage(img, 0, 0);
      return { data: canvas.toDataURL('image/png') };
    } catch (e) {
      return { error: e.message };
    }
  });

  if (dataUrl.data) {
    const base64 = dataUrl.data.replace(/^data:image\/\w+;base64,/, '');
    fs.writeFileSync('test_canvas.png', Buffer.from(base64, 'base64'));
    console.log('Successfully saved test_canvas.png via canvas!');
  } else {
    console.error('Canvas error:', dataUrl.error);
  }
}

main().catch(console.error);
