import fs from 'fs';
import path from 'path';

const promptText = fs.readFileSync(path.join(process.env.TEMP, 'flow_prompt.txt'), 'utf8');

const jsContent = `() => {
  const text = ${JSON.stringify(promptText)};
  const editor = document.querySelector('.ProseMirror');
  if (!editor) return { success: false, error: 'No editor' };
  editor.focus();
  document.execCommand('selectAll', false, null);
  const ok = document.execCommand('insertText', false, text);
  
  // Also check if start generation button is found
  const btns = Array.from(document.querySelectorAll('button'));
  const startBtn = btns.find(b => b.innerText && b.innerText.includes('Start generation'));
  
  return {
    success: ok,
    length: editor.innerText.length,
    firstLine: editor.innerText.substring(0, 80),
    lastLine: editor.innerText.substring(editor.innerText.length - 80),
    startBtnFound: !!startBtn,
    startBtnDisabled: startBtn ? startBtn.disabled : null
  };
}`;

const outPath = path.join(process.env.TEMP, 'inject_prompt.js');
fs.writeFileSync(outPath, jsContent, 'utf8');
console.log('Created inject_prompt.js, size:', jsContent.length);
