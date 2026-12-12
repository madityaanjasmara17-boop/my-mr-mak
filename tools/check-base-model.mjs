import { Bridge } from '../scripts/adfree-bridge/client.mjs';

async function main() {
  const b = new Bridge();
  const list = await b.evalIn(2, () => {
    return Array.from(document.querySelectorAll('img'))
      .map(img => ({ src: img.src, alt: img.alt, width: img.naturalWidth, height: img.naturalHeight }))
      .filter(x => x.src.includes('flow.google.com/asb') || x.src.includes('flow-content.google'));
  });

  const baseModelImages = list.filter(x => x.alt.toLowerCase().includes('base character model'));
  console.log('Base model images:', JSON.stringify(baseModelImages, null, 2));
}

main().catch(console.error);
