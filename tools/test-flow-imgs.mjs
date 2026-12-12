import { Bridge } from '../scripts/adfree-bridge/client.mjs';

async function main() {
  const b = new Bridge();
  const tabs = await b.tabs();
  const flowTabs = tabs.filter(t => t.url.includes('flow.google.com'));
  for (const t of flowTabs) {
    console.log(`\n=== Checking Tab ${t.tabId} (${t.title}) ===`);
    const imgs = await b.evalIn(t.tabId, () => {
      return Array.from(document.querySelectorAll('img'))
        .map(i => ({ alt: (i.alt || '').substring(0, 100), src: i.src, width: i.naturalWidth, height: i.naturalHeight }))
        .filter(i => i.src && (i.src.includes('googleusercontent.com') || i.src.includes('/asb/') || i.src.startsWith('blob:')));
    });
    console.log(`Found ${imgs.length} generated images:`);
    imgs.forEach((img, idx) => console.log(`[${idx}] (${img.width}x${img.height}) ${img.alt} -> ${img.src.substring(0, 70)}...`));
  }
}

main().catch(console.error);
