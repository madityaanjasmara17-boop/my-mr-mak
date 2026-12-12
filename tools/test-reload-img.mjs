import { Bridge } from '../scripts/adfree-bridge/client.mjs';

async function main() {
  const b = new Bridge();
  const res = await b.evalIn(2, async (src) => {
    return new Promise((resolve) => {
      const img = new Image();
      img.crossOrigin = 'anonymous';
      img.onload = () => {
        const canvas = document.createElement('canvas');
        canvas.width = img.naturalWidth;
        canvas.height = img.naturalHeight;
        const ctx = canvas.getContext('2d');
        ctx.drawImage(img, 0, 0);
        resolve({ width: img.naturalWidth, height: img.naturalHeight, dataLen: canvas.toDataURL('image/png').length });
      };
      img.onerror = (e) => resolve({ error: 'Failed to load' });
      img.src = src;
    });
  }, 'https://flow.google.com/asb/ANqvLOZtntIvJPa_8QqnvJuNlkTTCX3VMIBPiMUTyBGSyQ2FLd_gZc7LIPAEYLLEhscoLQoEiVzsTSXOkhggaX8eqwcpnDIqfIKU4xiYpw-Jk4x4RLpDYCQzw7kfpIDPOV66XbQ5F54Qv_8tcU0JEVKe2Vo-5BJRF5uMcY4JRCcK9A=s512-rw');

  console.log('Result:', res);
}

main().catch(console.error);
