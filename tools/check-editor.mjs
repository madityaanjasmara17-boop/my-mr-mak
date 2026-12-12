import { Bridge } from '../scripts/adfree-bridge/client.mjs';

async function main() {
  const b = new Bridge();
  const res = await b.evalIn(4, () => {
    const editor = document.querySelector('.ProseMirror');
    const sendBtn = document.querySelector('button[aria-label*="Kirim"], button[aria-label*="Send"], button.send-button');
    return {
      hasEditor: !!editor,
      editorText: editor ? editor.innerText.slice(0, 100) : null,
      hasSendBtn: !!sendBtn
    };
  });
  console.log('Editor status in Tab 4:', res);
}

main().catch(console.error);
