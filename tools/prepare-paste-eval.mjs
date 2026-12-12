import fs from 'node:fs';

const txt = fs.readFileSync('workspace/2026-10-28_bertahan-100-hari-parasite/assets/_batch_65_81.txt', 'utf8');

const jsCode = `() => {
  const promptText = ${JSON.stringify(txt)};
  const pm = document.querySelector('.ProseMirror');
  pm.focus();
  document.execCommand('selectAll', false, null);
  document.execCommand('delete', false, null);
  const ok = document.execCommand('insertText', false, promptText);
  return { ok, len: pm.innerText.length };
}`;

fs.writeFileSync('workspace/2026-10-28_bertahan-100-hari-parasite/assets/_eval_paste_65_81.js', jsCode);
console.log('Saved _eval_paste_65_81.js, length:', jsCode.length);
