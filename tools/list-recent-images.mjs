import { execSync } from 'child_process';

const raw = execSync('node scripts/adfree.mjs evaluate "Array.from(document.querySelectorAll(\'img\')).filter(i => i.src && i.src.includes(\'/asb/\')).map(i => i.alt).slice(-15)"', { encoding: 'utf8' });
const list = JSON.parse(raw).value || [];
console.log('Recent 15 images alt:');
list.forEach((alt, idx) => console.log(`[${idx}] ${alt}`));
