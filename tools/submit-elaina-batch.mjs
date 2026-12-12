import { Bridge } from '../scripts/adfree-bridge/client.mjs';
import fs from 'fs';
import path from 'path';

async function main() {
  const b = new Bridge();
  
  // Extract prompts from visuals.html
  const visualsPath = 'workspace/2026-11-13_elaina-parts-breakdown/visuals.html';
  const html = fs.readFileSync(visualsPath, 'utf8');
  const match = html.match(/<pre id="master-batch-prompt"[^>]*>([\s\S]*?)<\/pre>/);
  if (!match) throw new Error('Could not find master batch prompt in visuals.html');
  
  const batchPrompt = match[1].trim();
  console.log(`Loaded batch prompt (${batchPrompt.length} chars). Total items: 21.`);

  console.log('Injecting text into Google Flow editor (.ProseMirror)...');
  const injectRes = await b.evalIn(2, (text) => {
    const editor = document.querySelector('.ProseMirror') || document.querySelector('[contenteditable="true"]');
    if (!editor) return { success: false, error: 'No editor found' };
    editor.focus();
    document.execCommand('selectAll', false, null);
    const ok = document.execCommand('insertText', false, text);
    
    // Find start button
    const startBtn = Array.from(document.querySelectorAll('button')).find(b => 
      b.getAttribute('aria-label')?.toLowerCase().includes('pembuatan') || 
      b.getAttribute('aria-label')?.toLowerCase().includes('generate') ||
      b.getAttribute('aria-label')?.toLowerCase().includes('start') ||
      b.innerText?.includes('Mulai pembuatan') ||
      b.innerText?.includes('Start generation') ||
      b.innerText?.includes('arrow_forward') ||
      b.querySelector('span.google-symbols')?.innerText?.includes('arrow_forward')
    );
    
    return {
      success: ok,
      length: editor.innerText.length,
      startBtnFound: !!startBtn,
      startBtnDisabled: startBtn ? startBtn.disabled : null,
      startBtnAria: startBtn ? startBtn.getAttribute('aria-label') : null,
      startBtnText: startBtn ? startBtn.innerText : null
    };
  }, batchPrompt);

  console.log('Injection result:', JSON.stringify(injectRes, null, 2));

  if (!injectRes.success) {
    throw new Error('Failed to insert text into ProseMirror editor');
  }

  // Small delay for UI validation to enable the submit button
  await new Promise(r => setTimeout(r, 1000));

  console.log('Clicking Start Generation button...');
  const clickRes = await b.evalIn(2, () => {
    const startBtn = Array.from(document.querySelectorAll('button')).find(b => 
      (b.getAttribute('aria-label')?.toLowerCase().includes('pembuatan') || 
       b.getAttribute('aria-label')?.toLowerCase().includes('generate') ||
       b.getAttribute('aria-label')?.toLowerCase().includes('start') ||
       b.innerText?.includes('Mulai pembuatan') ||
       b.innerText?.includes('Start generation') ||
       b.innerText?.includes('arrow_forward') ||
       b.querySelector('span.google-symbols')?.innerText?.includes('arrow_forward')) &&
      !b.disabled
    );
    if (!startBtn) return { clicked: false, error: 'Button disabled or not found' };
    startBtn.click();
    return { clicked: true, text: startBtn.innerText || startBtn.getAttribute('aria-label') };
  });

  console.log('Click result:', JSON.stringify(clickRes, null, 2));
}

main().catch(console.error);
