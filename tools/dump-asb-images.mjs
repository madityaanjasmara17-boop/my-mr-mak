import { Bridge } from '../scripts/adfree-bridge/client.mjs';

async function main() {
  const b = new Bridge();
  const res = await b.evalIn(2, () => {
    return Array.from(document.querySelectorAll('img'))
      .filter(img => img.src.includes('/asb/'))
      .map(img => ({
        src: img.src,
        alt: img.alt || ''
      }));
  });

  console.log(`Found ${res.length} images with /asb/`);
  res.forEach((item, idx) => {
    console.log(`[${idx}] ${item.alt.slice(0, 70)} -> ${item.src.slice(0, 50)}...`);
  });
}

main().catch(console.error);
