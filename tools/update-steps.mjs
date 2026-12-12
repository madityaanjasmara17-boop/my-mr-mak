import { readFileSync, writeFileSync } from 'node:fs';

const path = 'workspace/workspace.json';
const data = JSON.parse(readFileSync(path, 'utf8'));
const entity = data.entities.find(e => e.id === 'bertahan-100-hari-parasite');

if (entity) {
  if (!entity.steps.find(s => s.path === 'usage.html')) {
    entity.steps.push({
      name: '6 · Usage & Cost',
      path: 'usage.html'
    });
    writeFileSync(path, JSON.stringify(data, null, 2), 'utf8');
    console.log('SUCCESS: Added step 6 · Usage & Cost to workspace.json');
  } else {
    console.log('Step 6 already exists');
  }
} else {
  console.error('Entity bertahan-100-hari-parasite not found');
}
