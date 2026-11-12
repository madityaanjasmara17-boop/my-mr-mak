import fs from 'fs';
import path from 'path';
import { ASSETS, fileOf } from '../workspace/2026-11-04_kabur-dari-tom/source/assets-data.mjs';

let report = '# Kabur dari Tom · images\n\n';
report += 'BLOCKED: Google Flow anti-bot rate limit (\'We noticed some unusual activity\') encountered on item 53 after generating 52 images.\n\n';
report += '## Status\n';
report += '- **Generated & verified:** 52 / 82 images saved as valid PNGs in `workspace/2026-11-04_kabur-dari-tom/visuals/`\n';
report += '- **Blocked:** Items 53 to 82\n';
report += '- **Cause:** Google Flow reCAPTCHA Enterprise flagged the session with `We noticed some unusual activity. Note that browser extensions that modify the page may cause issues...`.\n';
report += '- **Action required from user:** Open Google Flow in AdFree Browser, perform one prompt manually or wait for the cooldown to pass, then continue with batch for items 53–82.\n\n';

report += '| message · item | asset | image | reference checked | problems |\n';
report += '| --- | --- | --- | --- | --- |\n';

ASSETS.forEach((asset, idx) => {
  const itemNum = idx + 1;
  const relFile = fileOf(asset);
  const fullPath = path.resolve('workspace/2026-11-04_kabur-dari-tom', relFile);
  const exists = fs.existsSync(fullPath);

  if (exists) {
    report += `| img 1 · ${itemNum} | ${asset.id} | ${relFile} | – | – |\n`;
  } else {
    report += `| img 1 · ${itemNum} | ${asset.id} | ${relFile} | – | BLOCKED: Google Flow anti-bot rate limit ('We noticed some unusual activity') |\n`;
  }
});

const outDir = path.resolve('inbox/handoffs');
if (!fs.existsSync(outDir)) {
  fs.mkdirSync(outDir, { recursive: true });
}

const outFile = path.join(outDir, 'report-kabur-dari-tom-images-2ffe038e.md');
fs.writeFileSync(outFile, report);
console.log('Report written to:', outFile, 'size:', report.length);

