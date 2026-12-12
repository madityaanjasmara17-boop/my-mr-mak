import fs from 'node:fs';
import path from 'node:path';
import { execSync } from 'node:child_process';

const proj = path.resolve('shorts/cokelat-dan-radar');
const tikus = path.resolve('shorts/tikus-dan-pengacara');
const voiceSrc = 'C:\\Users\\Admin\\Downloads\\ElevenLabs_2026-11-23T01_54_48_Wibowo - Friendly and Inviting_pvc_s14_sim78_v4.mp3';

// Remove partial node_modules if exists
const projNm = path.join(proj, 'node_modules');
if (fs.existsSync(projNm)) {
  fs.rmSync(projNm, { recursive: true, force: true });
}

// Create junction
execSync(`cmd /c mklink /J "${projNm}" "${path.join(tikus, 'node_modules')}"`);

// Copy package.json
fs.copyFileSync(path.join(tikus, 'package.json'), path.join(proj, 'package.json'));
fs.copyFileSync(path.join(tikus, 'package-lock.json'), path.join(proj, 'package-lock.json'));

// Copy voiceover
fs.copyFileSync(voiceSrc, path.join(proj, 'voice.mp3'));

// Script text
const scriptText = `Seorang insinyur radar menemukan microwave modern hanya karena sebatang cokelat meleleh di saku celananya.
Tahun sembilan belas empat puluh lima, Percy Spencer sedang berdiri di depan tabung pemancar radar militer.
Anehnya, cokelat di sakunya mendadak mendidih menjadi bubur panas tanpa ada hawa panas sama sekali.
Penasaran, Percy menaruh segenggam biji jagung di depan tabung itu.
Seketika, jagung meletup-letup liar menghujani seluruh laboratorium.
Rupanya, gelombang tak kasat mata itu langsung mengocok molekul air di dalam makanan dengan kecepatan luar biasa.
Yakin telah menemukan masa depan kuliner, rekannya ikut mendekat sambil memegang sebutir telur mentah.
Telur itu meledak telak tepat di wajahnya.`;

fs.writeFileSync(path.join(proj, 'script.txt'), scriptText, 'utf-8');

console.log('Setup completed instantly!');

// Run timing.py
console.log('Running timing.py...');
const timingOutput = execSync('python tools/timing.py voice.mp3 script.txt --out work', { cwd: proj, encoding: 'utf-8' });
console.log(timingOutput);
