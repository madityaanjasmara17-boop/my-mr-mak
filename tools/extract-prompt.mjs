import fs from 'fs';
import path from 'path';

const mdPath = 'workspace/2026-10-28_bertahan-100-hari-parasite/assets/flow-prompts-clips.md';
const content = fs.readFileSync(mdPath, 'utf8');

const startMarker = '## Flow message (all 53 items in one message)';
const startIndex = content.indexOf(startMarker);
if (startIndex === -1) throw new Error('Start marker not found');

const codeBlockStart = content.indexOf('```\n', startIndex) !== -1 ? content.indexOf('```\n', startIndex) + 4 : content.indexOf('```\r\n', startIndex) + 5;
const codeBlockEnd = content.indexOf('\n```', codeBlockStart);

const promptText = content.substring(codeBlockStart, codeBlockEnd).trim();
console.log('Extracted prompt, length:', promptText.length);
console.log('Starts with:', promptText.substring(0, 80));
console.log('Ends with:', promptText.substring(promptText.length - 80));

const outPath = path.join(process.env.TEMP, 'flow_prompt.txt');
fs.writeFileSync(outPath, promptText, 'utf8');
console.log('Written to:', outPath);
