// Removes installers of other versions from dist/ so old builds do not pile up.
// node build/clean-dist.js exe|apk
const fs = require('node:fs');
const path = require('node:path');

const kind = process.argv[2] || 'exe';
const root = path.resolve(__dirname, '..');
const { version } = JSON.parse(fs.readFileSync(path.join(root, 'package.json'), 'utf8'));
const dist = path.join(root, 'dist');
const pattern = kind === 'apk' ? /^AdFree-Browser-([\d.]+)\.apk(\.idsig)?$/ : /^AdFree-Browser-Setup-([\d.]+)\.exe(\.blockmap)?$/;
let removed = 0;
for (const name of fs.existsSync(dist) ? fs.readdirSync(dist) : []) {
  const m = pattern.exec(name);
  if (m && m[1] !== version) { fs.rmSync(path.join(dist, name), { force: true }); removed++; }
}
if (removed) console.log(`removed ${removed} old ${kind} file(s) from dist/`);
