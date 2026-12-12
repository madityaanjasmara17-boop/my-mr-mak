import { Bridge } from '../scripts/adfree-bridge/client.mjs';

async function main() {
  const b = new Bridge();
  const info = await b.evalIn(4, () => {
    const imgs = Array.from(document.querySelectorAll('img')).filter(i => i.src && i.src.includes('/asb/'));
    return [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10].map(idx => {
      const img = imgs[idx];
      let p = img ? img.parentElement : null;
      let prompt = '';
      while (p && p !== document.body) {
        const text = p.innerText || '';
        if (text.includes('Outfit reference sheet') || text.includes('Prop reference sheet') || text.includes('Character reference sheet') || text.includes('skirt') || text.includes('boot') || text.includes('glove')) {
          prompt = text;
          break;
        }
        p = p.parentElement;
      }
      return { idx, prompt: prompt.slice(0, 150).replace(/\n/g, ' ') };
    });
  });

  console.log('Unlabeled items context:', info);
}

main().catch(console.error);
