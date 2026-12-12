import { Bridge } from '../scripts/adfree-bridge/client.mjs';

async function main() {
  const b = new Bridge();
  const res = await b.evalIn(2, () => {
    // Look for cards in the media library grid
    const tiles = Array.from(document.querySelectorAll('.media-grid-item, mat-grid-tile, .card, [role="gridcell"]'));
    if (!tiles.length) {
      // Find containers with img
      const imgs = Array.from(document.querySelectorAll('img')).filter(i => i.src.includes('/asb/'));
      return imgs.slice(0, 21).map((img, i) => {
        const card = img.closest('.media-card') || img.closest('[role="listitem"]') || img.parentElement?.parentElement;
        return {
          idx: i,
          src: img.src,
          alt: img.alt,
          cardText: card?.innerText?.slice(0, 60) || ''
        };
      });
    }
    return tiles.map((t, i) => ({
      idx: i,
      text: t.innerText?.slice(0, 60),
      img: t.querySelector('img')?.src
    }));
  });

  console.log(JSON.stringify(res, null, 2));
}

main().catch(console.error);
