import fs from 'fs';
import path from 'path';

const raw = fs.readFileSync('C:/Users/Admin/AppData/Local/Temp/elites_hulk_riot_rendered.json', 'utf8');
const data = JSON.parse(raw);
const angles = ['front', 'left', 'right', 'back'];

function saveEntity(entityId, items) {
  const targetDir = path.resolve(`workspace/2026-10-28_bertahan-100-hari-parasite/visuals/${entityId}`);
  if (!fs.existsSync(targetDir)) fs.mkdirSync(targetDir, { recursive: true });
  items.forEach((item, idx) => {
    const angle = angles[idx] || `angle-${idx}`;
    const outFile = path.join(targetDir, `${entityId}-${angle}.png`);
    const buf = Buffer.from(item.base64, 'base64');
    fs.writeFileSync(outFile, buf);
    console.log(`Saved ${outFile}: ${buf.length} bytes, valid PNG: ${buf[0] === 0x89}`);
  });
}

saveEntity('elite-hulk', data.hulk);
saveEntity('elite-riotcop', data.riot);

