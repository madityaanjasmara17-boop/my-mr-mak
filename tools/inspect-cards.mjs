import { Bridge } from '../scripts/adfree-bridge/client.mjs';

async function main() {
  const b = new Bridge();
  const info = await b.evalIn(4, () => {
    // Check if the image card or parent container has text/prompt
    const cards = Array.from(document.querySelectorAll('div, section, article')).filter(el => {
      return el.querySelector('img[src*="/asb/"]') && el.innerText && el.innerText.trim().length > 0;
    });
    return cards.slice(0, 15).map(c => ({
      text: c.innerText.slice(0, 150).replace(/\n/g, ' '),
      imgSrc: (c.querySelector('img[src*="/asb/"]') || {}).src
    }));
  });

  console.log('Cards found:', info.length);
  info.forEach((item, idx) => {
    console.log(`[${idx}] ${item.text} -> ${item.imgSrc?.slice(0, 60)}`);
  });
}

main().catch(console.error);
