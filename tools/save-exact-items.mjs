import fs from 'fs';
import path from 'path';

async function main() {
  const destDir = path.resolve('workspace/2026-11-16_magical-girl-parts-breakdown/visuals/parts');
  const userDestDir = 'C:\\Users\\Admin\\Downloads\\magical_girl_parts\\generated_parts';

  const exactItems = [
    {
      name: '05_rok.png',
      src: 'https://flow.google.com/asb/ANqvLObC_VCDGJpsbBnmzW88j3F2S2X8Ij2_NYZb5-rxhjQS9AYopxxHgsgex9jxR3BvHglUiX8cnSIEG8kT03PCJER7fbgWhnLGxji251lKdGp7Jb02IPEfi_S8JaGPELy9NgtduYpGO0QAtKeVYHVC2guWKYPixZM6UGBzdWRF'
    },
    {
      name: '06_sepatu_boots.png',
      src: 'https://flow.google.com/asb/ANqvLObNCj3F6AqmbrHypNb9fa3-mFPq7CIhL6PP_9f0AAipn3qPZSbs5IhYcVyzgsxjpkhsosoxTTKXTHKwuOKa1ZCv_6iTzG9FON9_PPZimHPo2lqK2ADCTSTS6GBO05p0ZzwZgaoomyPLP6tU5venvwAZmm5sC_KlV-xViGop'
    },
    {
      name: '07_sarung_tangan.png',
      src: 'https://flow.google.com/asb/ANqvLOZ2lIcYPtOite3xxhvxg8g0FSEq5TdDHI86iUb8N4_1xt72dvjRBGW3rU5P1oqRlDLcTUKe45a5XCh23uih7j1qBUIT6TSU14VJ2p_fFtzZJ01lzWH4qTUhXDC6y2gTnPXxqgO3JYviqS-blSqr7q0K1WfN0u9ixkJsVbc6'
    }
  ];

  for (const item of exactItems) {
    console.log(`Downloading ${item.name}...`);
    const res = await fetch(item.src);
    const buf = Buffer.from(await res.arrayBuffer());
    fs.writeFileSync(path.join(destDir, item.name), buf);
    fs.writeFileSync(path.join(userDestDir, item.name), buf);
    console.log(`  Saved ${item.name} (${Math.round(buf.length / 1024)} KB)`);
  }
}

main().catch(console.error);
