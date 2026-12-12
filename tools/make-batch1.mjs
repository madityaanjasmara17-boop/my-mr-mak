import fs from 'fs';
import path from 'path';

const mdPath = 'workspace/2026-10-28_bertahan-100-hari-parasite/assets/flow-prompts-clips.md';
const content = fs.readFileSync(mdPath, 'utf8');

const startMarker = '## Flow message (all 53 items in one message)';
const startIndex = content.indexOf(startMarker);
const codeBlockStart = content.indexOf('```\n', startIndex) !== -1 ? content.indexOf('```\n', startIndex) + 4 : content.indexOf('```\r\n', startIndex) + 5;
const codeBlockEnd = content.indexOf('\n```', codeBlockStart);

const fullText = content.substring(codeBlockStart, codeBlockEnd).trim();
const lines = fullText.split(/\r?\n/).filter(Boolean);

// lines[0] is the header
// lines[1] is Video 1
// lines[20] is Video 20
console.log('Total lines:', lines.length);

const header = 'Generate the first 20 videos (Video 1 to Video 20), one per item, in this order. Each item uses only the attached image it names.';
const batch1Lines = [header, ...lines.slice(1, 21)];

const batch1Text = batch1Lines.join('\n');
console.log('Batch 1 items:', batch1Lines.length - 1);
console.log('First line:', batch1Lines[0]);
console.log('First item:', batch1Lines[1].substring(0, 50));
console.log('Last item:', batch1Lines[batch1Lines.length - 1].substring(0, 50));

fs.writeFileSync(path.join(process.env.TEMP, 'batch1.txt'), batch1Text, 'utf8');

const jsContent = `() => {
  const text = ${JSON.stringify(batch1Text)};
  const editor = document.querySelector('.ProseMirror');
  if (!editor) return { success: false, error: 'No editor' };
  editor.focus();
  document.execCommand('selectAll', false, null);
  const ok = document.execCommand('insertText', false, text);
  return { success: ok, length: editor.innerText.length };
}`;

fs.writeFileSync(path.join(process.env.TEMP, 'inject_batch1.js'), jsContent, 'utf8');
console.log('Created inject_batch1.js');
