import { Bridge } from '../scripts/adfree-bridge/client.mjs';

async function main() {
  const b = new Bridge();

  const promptText = `Image 1: Outfit reference sheet, 2D Japanese anime, plain white background #FFFFFF. ONLY the skirt of the magical girl from the attached image, isolated in space. Front view, side view, and back view. Layered ruffles, deep blue and violet-purple layers with gold ribbon edges, voluminous white petticoat ruffles underneath. No body, no legs, no top. Flat neutral lighting.

Image 2: Prop reference sheet, 2D Japanese anime, plain white background #FFFFFF. ONLY the pair of knee-high boots of the magical girl from the attached image, standing side by side. Front view, side profile view, and back view. Dark navy/black leather, front purple lacing, gold star emblem at knees, folded purple cuff, and purple heels. No legs, no character. Flat neutral lighting.

Image 3: Prop reference sheet, 2D Japanese anime, plain white background #FFFFFF. ONLY the pair of gloves of the magical girl from the attached image. Front view, side view, and back view. White wrist gloves with dark blue flared cuffs, gold star trim, and gold edge lines. No arms, no body. Flat neutral lighting.`;

  console.log('Injecting prompt into editor...');
  const res = await b.evalIn(4, (text) => {
    const editor = document.querySelector('.ProseMirror') || document.querySelector('[contenteditable="true"]');
    if (!editor) return { ok: false, error: 'No editor' };
    editor.focus();
    document.execCommand('selectAll', false, null);
    document.execCommand('insertText', false, text);

    return { ok: true, length: editor.innerText.length };
  }, promptText);

  console.log('Insert result:', res);

  // Wait 1 second
  await new Promise(r => setTimeout(r, 1000));

  console.log('Clicking submit button...');
  const submitRes = await b.evalIn(4, () => {
    const btns = Array.from(document.querySelectorAll('button'));
    const submitBtn = btns.find(btn => {
      const aria = (btn.getAttribute('aria-label') || '').toLowerCase();
      const text = (btn.innerText || '').toLowerCase();
      return aria.includes('buat') || aria.includes('generate') || aria.includes('kirim') || aria.includes('send') || aria.includes('mulai') || text.includes('mulai') || text.includes('buat') || btn.querySelector('.google-symbols')?.innerText?.includes('arrow_forward');
    });

    if (!submitBtn) return { ok: false, error: 'Submit button not found' };
    submitBtn.click();
    return { ok: true, aria: submitBtn.getAttribute('aria-label'), text: submitBtn.innerText };
  });

  console.log('Submit result:', submitRes);
}

main().catch(console.error);
