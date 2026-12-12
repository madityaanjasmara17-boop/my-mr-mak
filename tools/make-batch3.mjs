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

// lines[41] = Video 41
// lines[53] = Video 53

const header = 'Yes, please generate the remaining 13 videos (Video 41 to Video 53), one per item, in this order. Each item uses only the attached image it names.';
const batch3Lines = [header, ...lines.slice(41, 54)];

const batch3Text = batch3Lines.join('\n');
console.log('Batch 3 items:', batch3Lines.length - 1);
console.log('First item:', batch3Lines[1].substring(0, 50));
console.log('Last item:', batch3Lines[batch3Lines.length - 1].substring(0, 50));

const outPath = path.join(process.env.TEMP, 'batch3_prompt.json');
fs.writeFileSync(outPath, JSON.stringify(batch3Text), 'utf8');

const jsContent = `() => {
  const text = ${JSON.stringify(batch3Text)};
  const editor = document.querySelector('.ProseMirror');
  if (!editor) return { success: false, error: 'No editor' };
  editor.focus();
  document.execCommand('selectAll', false, null);
  const ok = document.execCommand('insertText', false, text);
  editor.dispatchEvent(new Event('input', { bubbles: true, composed: true }));
  editor.dispatchEvent(new Event('change', { bubbles: true, composed: true }));
  
  const startBtn = Array.from(document.querySelectorAll('button')).find(b => 
    b.getAttribute('aria-label') === 'Start generation' || (b.innerText && b.innerText.includes('Start generation'))
  );
  
  return { 
    success: ok, 
    editorLength: editor.innerText.length,
    firstLine: editor.innerText.split('\\n')[0],
    startBtnFound: !!startBtn,
    startBtnDisabled: startBtn ? startBtn.disabled : null
  };
}`;

fs.writeFileSync(path.join(process.env.TEMP, 'inject_batch3.js'), jsContent, 'utf8');
console.log('Created inject_batch3.js');
