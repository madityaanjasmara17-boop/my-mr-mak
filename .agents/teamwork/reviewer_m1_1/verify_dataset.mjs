import fs from 'fs';
import path from 'path';

const appDir = path.resolve('workspace/2026-11-10_nusa-food/app');
const foodsPath = path.join(appDir, 'assets/data/foods.json');
const imagesDir = path.join(appDir, 'assets/images');

const foods = JSON.parse(fs.readFileSync(foodsPath, 'utf8'));
const files = fs.readdirSync(imagesDir);

console.log('Total foods in JSON:', foods.length);
console.log('Total images in folder:', files.length);

const usedImages = new Set();
const missingImages = [];
const seenIds = new Set();
const regionCounts = {};
const categoryCounts = {};

for (const f of foods) {
  if (seenIds.has(f.id)) console.error('DUPLICATE ID:', f.id);
  seenIds.add(f.id);

  regionCounts[f.islandRegion] = (regionCounts[f.islandRegion] || 0) + 1;
  categoryCounts[f.category] = (categoryCounts[f.category] || 0) + 1;

  const relImage = f.imagePath.replace(/^assets\/images\//, '');
  usedImages.add(relImage);
  if (!fs.existsSync(path.join(imagesDir, relImage))) {
    missingImages.push({ dish: f.name, path: f.imagePath });
  }

  // Field validation
  if (!f.id || !f.name || !f.originCity || !f.originProvince || !f.islandRegion || !f.category || !f.description || !f.history) {
    console.error('MISSING REQUIRED TEXT IN DISH:', f.name);
  }
  if (!Array.isArray(f.tasteCharacteristics) || f.tasteCharacteristics.length === 0) {
    console.error('MISSING TASTE CHARS:', f.name);
  }
  if (!Array.isArray(f.ingredients) || f.ingredients.length === 0) {
    console.error('MISSING INGREDIENTS:', f.name);
  }
  if (!Array.isArray(f.recipeSteps) || f.recipeSteps.length === 0) {
    console.error('MISSING RECIPE STEPS:', f.name);
  }
  if (typeof f.rating !== 'number' || f.rating < 1.0 || f.rating > 5.0) {
    console.error('INVALID RATING:', f.name, f.rating);
  }
}

const unusedImages = files.filter(f => !usedImages.has(f));

console.log('Seen IDs count:', seenIds.size);
console.log('Region distribution:', JSON.stringify(regionCounts, null, 2));
console.log('Category distribution:', JSON.stringify(categoryCounts, null, 2));
console.log('Missing images referenced by dishes:', missingImages.length);
console.log('Unused images in assets folder:', unusedImages);
