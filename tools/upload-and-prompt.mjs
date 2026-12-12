import { Bridge } from '../scripts/adfree-bridge/client.mjs';
import * as page from '../scripts/adfree-bridge/page.mjs';
import fs from 'fs';
import path from 'path';

async function main() {
  const b = new Bridge();
  const filePath = "D:\\Data Dari C\\1.projek\\claude projek\\mr-mak-workspace - update\\.simpan\\elaina_front.jpg";
  const fileData = fs.readFileSync(filePath).toString('base64');
  const files = [{ name: 'elaina_front.jpg', mime: 'image/jpeg', data: fileData }];

  console.log('1. Checking popup...');
  let uploadBtnExists = await b.evalIn(2, () => !!document.querySelector('button.sidebar-upload-btn'));
  if (!uploadBtnExists) {
    console.log('Opening popup menu...');
    await b.evalIn(2, () => {
      const btn = document.querySelector('button[aria-label*="bahan"]') || 
                  Array.from(document.querySelectorAll('button')).find(b => b.innerText.includes('Tambahkan bahan'));
      if (btn) btn.click();
    });
    await new Promise(r => setTimeout(r, 600));
  }

  console.log('2. Arming page for upload...');
  await b.evalIn(2, page.pageUploadArm, { files });

  console.log('3. Clicking button.sidebar-upload-btn...');
  await b.evalIn(2, () => {
    const btn = document.querySelector('button.sidebar-upload-btn');
    if (btn) btn.click();
  });

  console.log('4. Waiting for file to be accepted...');
  const end = Date.now() + 15000;
  let uploadDone = false;
  while (Date.now() < end) {
    const state = await b.evalIn(2, page.pageUploadState, null);
    if (state?.given) {
      console.log('SUCCESS: File given to input!');
      uploadDone = true;
      break;
    }
    if (state?.error) {
      console.error('Upload error:', state.error);
      break;
    }
    await new Promise(r => setTimeout(r, 300));
  }

  if (!uploadDone) {
    console.log('Upload state did not confirm within 15s. Checking page...');
  }

  await new Promise(r => setTimeout(r, 2000));
}

main().catch(console.error);
