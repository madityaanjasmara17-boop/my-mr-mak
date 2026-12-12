import { Bridge } from '../scripts/adfree-bridge/client.mjs';
import * as page from '../scripts/adfree-bridge/page.mjs';
import fs from 'fs';
import path from 'path';

async function main() {
  const b = new Bridge();
  const filePath = "D:\\Data Dari C\\1.projek\\claude projek\\mr-mak-workspace - update\\.simpan\\elaina_front.jpg";
  const fileData = fs.readFileSync(filePath).toString('base64');
  const files = [{ name: 'elaina_front.jpg', mime: 'image/jpeg', data: fileData }];

  console.log('1. Checking open menu or clicking + bahan button...');
  await b.evalIn(2, () => {
    const btn = document.querySelector('button[aria-label*="bahan"]') || 
                Array.from(document.querySelectorAll('button')).find(b => b.innerText.includes('Tambahkan bahan'));
    if (btn) btn.click();
  });

  await new Promise(r => setTimeout(r, 600));

  console.log('2. Arming page for file upload...');
  await b.evalIn(2, page.pageUploadArm, { files });

  console.log('3. Clicking Upload media button...');
  const clicked = await b.evalIn(2, () => {
    const uploadBtn = Array.from(document.querySelectorAll('button, [role="button"], [role="menuitem"]')).find(b => 
      b.innerText?.includes('Upload media') || 
      b.getAttribute('aria-label')?.includes('Upload media') ||
      b.innerText?.includes('Upload') ||
      b.getAttribute('aria-label')?.includes('Upload')
    );
    if (!uploadBtn) return { success: false, error: 'No upload button found' };
    uploadBtn.click();
    return { success: true, text: uploadBtn.innerText || uploadBtn.getAttribute('aria-label') };
  });
  console.log('Click result:', clicked);

  console.log('4. Waiting for upload state...');
  const end = Date.now() + 10000;
  while (Date.now() < end) {
    const state = await b.evalIn(2, page.pageUploadState, null);
    if (state?.given) {
      console.log('SUCCESS: Upload file given to input!');
      break;
    }
    if (state?.error) {
      console.error('Upload state error:', state.error);
      break;
    }
    await new Promise(r => setTimeout(r, 300));
  }
}

main().catch(console.error);
