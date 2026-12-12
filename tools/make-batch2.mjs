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

// lines[0] is the original header ("Generate 53 videos...")
// lines[1] is Video 1
// lines[21] is Video 21
// lines[40] is Video 40

console.log('Total lines extracted:', lines.length);
console.log('Line 21 check:', lines[21].substring(0, 40));
console.log('Line 40 check:', lines[40].substring(0, 40));

const header = 'Generate 20 videos (Video 21 to Video 40), one per item, in this order. Each item uses only the attached image it names.';
const batch2Lines = [header, ...lines.slice(21, 41)];

const batch2Text = batch2Lines.join('\n');
console.log('Batch 2 item count:', batch2Lines.length - 1);
console.log('First item:', batch2Lines[1].substring(0, 50));
console.log('Last item:', batch2Lines[batch2Lines.length - 1].substring(0, 50));

const outPath = path.join(process.env.TEMP, 'batch2_prompt.json');
fs.writeFileSync(outPath, JSON.stringify(batch2Text), 'utf8');
console.log('Wrote batch2_prompt.json, length:', batch2Text.length);
