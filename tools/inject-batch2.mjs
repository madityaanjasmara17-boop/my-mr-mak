import fs from 'fs';
import path from 'path';

const promptJson = fs.readFileSync(path.join(process.env.TEMP, 'batch2_prompt.json'), 'utf8');

const jsContent = `() => {
  const text = ${promptJson};
  const editor = document.querySelector('.ProseMirror');
  if (!editor) return { success: false, error: 'No editor' };
  editor.focus();
  document.execCommand('selectAll', false, null);
  const ok = document.execCommand('insertText', false, text);
  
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

const outPath = path.join(process.env.TEMP, 'inject_batch2.js');
fs.writeFileSync(outPath, jsContent, 'utf8');
console.log('Created inject_batch2.js, total JS length:', jsContent.length);
