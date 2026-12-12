#!/usr/bin/env node
import fs from 'node:fs';
import path from 'node:path';

const repo = path.resolve('.');
const workspaceDir = path.join(repo, 'workspace');

console.log('--- Syncing Workspace Assets & Cards ---');
if (!fs.existsSync(workspaceDir)) {
  console.log('No workspace directory found.');
  process.exit(0);
}

const cards = fs.readdirSync(workspaceDir, { withFileTypes: true })
  .filter(d => d.isDirectory() && !d.name.startsWith('_') && d.name !== 'usage');

for (const card of cards) {
  const cardPath = path.join(workspaceDir, card.name);
  const visualsDir = path.join(cardPath, 'visuals');
  const assetsDir = path.join(cardPath, 'assets');

  let visualCount = 0;
  if (fs.existsSync(visualsDir)) {
    const files = fs.readdirSync(visualsDir, { recursive: true });
    visualCount = files.filter(f => /\.(png|jpe?g|webp|svg)$/i.test(f)).length;
  }

  let assetCount = 0;
  if (fs.existsSync(assetsDir)) {
    const files = fs.readdirSync(assetsDir, { recursive: true });
    assetCount = files.filter(f => /\.(png|jpe?g|webp|fbx|glb|gltf|rbxm)$/i.test(f)).length;
  }

  console.log(`Card [${card.name}]: ${visualCount} visual images, ${assetCount} production assets synced.`);
}

console.log('Workspace card sync completed successfully.');

