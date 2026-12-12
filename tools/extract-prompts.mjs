import fs from 'node:fs';

const content = fs.readFileSync('workspace/2026-10-28_bertahan-100-hari-parasite/assets/flow-prompts-tpose.md', 'utf8');

const regex = /##\s*(\d+)\.\s*([a-zA-Z0-9_-]+)[^\n]*\r?\n\r?\n-\s*Attach:[^\n]*\r?\n-\s*Save as:\s*([^\n]+)\r?\n\r?\n```text\r?\n([\s\S]*?)```/g;

let match;
const items = [];
while ((match = regex.exec(content)) !== null) {
  const num = parseInt(match[1], 10);
  const id = match[2].trim();
  const saveAs = match[3].trim();
  const prompt = match[4].trim();
  items.push({ num, id, saveAs, prompt });
}

const remaining = items.filter(i => i.num >= 65);
console.log('Items 65-81 count:', remaining.length);

const formatted = remaining.map(i => {
  const filename = i.id + '-front-tpose.png';
  return `${filename} : ${i.prompt}`;
}).join('\n\n');

fs.writeFileSync('workspace/2026-10-28_bertahan-100-hari-parasite/assets/_batch_65_81.txt', formatted);
console.log('Saved _batch_65_81.txt length:', formatted.length);
