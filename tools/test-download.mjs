import { Bridge } from '../scripts/adfree-bridge/client.mjs';
import fs from 'fs';

async function main() {
  const b = new Bridge();
  const url = 'https://flow.google.com/asb/ANqvLOaA1Wyz6BnXQJrGpmLsV5tTOihNuPon7rEhsanLKrYIO2pV';
  const res = await b.call('fetch_file', { tabId: 2, url });
  console.log('Fetched mime:', res.mime, 'data len:', res.data.length);
  fs.writeFileSync('test_download.png', Buffer.from(res.data, 'base64'));
  console.log('Saved test_download.png successfully!');
}

main().catch(console.error);
