import { Bridge } from '../scripts/adfree-bridge/client.mjs';

async function main() {
  const b = new Bridge();
  const inputInfo = await b.evalIn(4, () => {
    const inputArea = document.querySelector('form') || document.querySelector('.input-area') || document.body;
    const attachedImgs = Array.from(document.querySelectorAll('img')).filter(i => {
      // Find thumbnails in input area
      return i.closest('form') || i.closest('.input-container') || i.width < 100 && i.height < 100;
    });
    return {
      attachedCount: attachedImgs.length,
      attachedSrcs: attachedImgs.map(i => i.src.slice(0, 60))
    };
  });

  console.log('Input area info:', inputInfo);
}

main().catch(console.error);
