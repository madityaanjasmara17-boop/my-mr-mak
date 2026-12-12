import { Bridge } from '../scripts/adfree-bridge/client.mjs';

async function main() {
  const b = new Bridge();
  const imgs = await b.evalIn(4, () => {
    return Array.from(document.querySelectorAll('img'))
      .filter(i => i.src && (i.src.includes('/asb/') || i.src.includes('googleusercontent.com')))
      .map(i => ({
        alt: i.alt || '',
        src: i.src,
        w: i.naturalWidth,
        h: i.naturalHeight
      }));
  });

  console.log(`Found ${imgs.length} images on Tab 4:`);
  imgs.forEach((img, i) => {
    console.log(`\n--- [${i}] (${img.w}x${img.h}) ---`);
    console.log('Alt:', img.alt);
    console.log('Src:', img.src.substring(0, 80));
  });
}

main().catch(console.error);
