// Materialize portable, complete Claude skills from the maintained source, and
// Claude's slash commands for Command Code (which reads .agents/skills itself).
// No Windows symlink privileges are needed. Never delete recipient-added skills.
import { readdir, readFile, mkdir, copyFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const copies = [
  { source: path.join(root, '.agents/skills'), destination: path.join(root, '.claude/skills') },
  { source: path.join(root, '.claude/commands'), destination: path.join(root, '.commandcode/commands') },
];
const check = process.argv.includes('--check');
let files = 0;
const differences = [];

async function visit({ source, destination }, relative = '') {
  for (const entry of await readdir(path.join(source, relative), { withFileTypes: true })) {
    if (entry.name.startsWith('.') || ['__pycache__', 'node_modules'].includes(entry.name)) continue;
    const name = path.join(relative, entry.name);
    // Downloaded vision models and logs are local runtime state, not skill source.
    if (name.replaceAll('\\', '/') === 'img2threejs/runtime') continue;
    if (entry.isDirectory()) { await visit({ source, destination }, name); continue; }
    if (!entry.isFile() || /\.(?:pyc|pyo)$/.test(entry.name)) continue;
    const from = path.join(source, name), to = path.join(destination, name);
    const a = await readFile(from), b = await readFile(to).catch(() => null);
    if (!b || !a.equals(b)) {
      if (check) differences.push(path.relative(root, to));
      else { await mkdir(path.dirname(to), { recursive: true }); await copyFile(from, to); }
    }
    files++;
  }
}
for (const copy of copies) await visit(copy);
if (differences.length) {
  console.error(`Skill or command copies differ in ${differences.length} files (${differences.slice(0, 5).join(', ')}). Run npm run skills:sync after editing .agents/skills or .claude/commands, or move intended edits into that source first.`);
  process.exitCode = 1;
} else console.log(`${files} skill and command files ${check ? 'verified identical' : 'synchronized'} for Codex, Claude and Command Code.`);
