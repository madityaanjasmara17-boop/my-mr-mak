#!/usr/bin/env node
// Opens the Colab MCP connection page in the user's own Chrome and approves the
// connection there, so the user does not have to click it. Started by
// scripts/colab-mcp.py with the page address; logs go to %TEMP%\colab-connect.log.
//
// The user approved on 2026-11-07 that the AI accepts this prompt itself. It acts
// only on a colab.research.google.com / colab.google.com page whose address holds
// the mcpProxyToken that the local server just made, and only clicks Connect in
// the "Connect to a local Colab MCP server" dialog. It never signs in: on a Google
// sign-in page it logs BLOCKED and stops, and the user signs in.
//
// Without the Mr. Mak Chrome Bridge (node scripts/chrome.mjs setup) the page still
// opens in Chrome, and the user approves it by hand.
import { Bridge, startChrome } from './chrome-bridge/client.mjs';

const url = process.argv[2] || '';
const log = (...words) => console.log(new Date().toISOString(), ...words);
const sleep = ms => new Promise(resolve => setTimeout(resolve, ms));
const WAIT_MS = 55000; // the server gives up after 60 s

if (!/^https:\/\/colab\.(research\.)?google\.com\/.*[#&]mcpProxyToken=/.test(url)) {
  log('refused: not a Colab MCP connection address');
  process.exit(1);
}
log('open', url.replace(/mcpProxyToken=[^&]+/, 'mcpProxyToken=***'));

// Runs in the page. Colab shows a dialog titled "Connect to a local Colab MCP
// server" with the buttons Cancel and Connect (seen 2026-11-07). This finds the
// button whose whole text is "Connect" inside that dialog only, also through
// Colab's shadow roots, so it never presses the toolbar's "Connect to a new
// runtime" or "Connect separately". With click=true it clicks it.
const finder = click => `(() => {
  const up = el => el.parentElement || el.getRootNode()?.host || null;
  const textOf = el => (el.innerText || el.textContent || '').replace(/\\s+/g, ' ').trim();
  const inMcpDialog = el => {
    for (let node = up(el), steps = 0; node && steps < 25; node = up(node), steps++) {
      // Seen 2026-11-07: <body> > <mwc-dialog class="wide local-mcp-connect-dialog">
      // holding <colab-local-mcp-connect-dialog> and the Connect md-text-button.
      if (node.classList?.contains('local-mcp-connect-dialog')) return true;
      if (node.querySelector?.(':scope > colab-local-mcp-connect-dialog')) return true;
      const text = textOf(node);
      if (text.length > 3000) return false;
      if (/local Colab MCP server/i.test(text)) return true;
    }
    return false;
  };
  let hit = null;
  const walk = root => {
    for (const el of root.querySelectorAll('*')) {
      if (hit) return;
      if (el.shadowRoot) walk(el.shadowRoot);
      if (!el.matches('button, [role="button"], md-text-button, md-filled-button, mwc-button, paper-button')) continue;
      const box = el.getBoundingClientRect();
      if (box.width === 0 || box.height === 0 || el.disabled) continue;
      if (/^(connect|hubungkan)$/i.test(textOf(el)) && inMcpDialog(el)) hit = el;
    }
  };
  walk(document);
  if (hit && ${click}) hit.click();
  return hit ? textOf(hit) : (location.hostname === 'accounts.google.com' ? 'SIGN-IN' : null);
})()`;

const bridge = new Bridge({ client: 'colab-mcp' });
try {
  await bridge.call('open', { url, newTab: true });
  const end = Date.now() + WAIT_MS;
  let done = false;
  while (!done && Date.now() < end) {
    await sleep(1500);
    const text = await bridge.call('evaluate', { expression: finder(false) }).catch(() => null);
    const label = typeof text === 'string' ? text : text?.result ?? text?.value ?? null;
    if (!label) continue;
    if (label === 'SIGN-IN') {
      log('BLOCKED: Google sign-in is needed in Chrome; the user signs in, the AI never does');
      break;
    }
    // Clicked on that exact element: a click by text could hit another "Connect".
    await bridge.call('evaluate', { expression: finder(true) });
    log('clicked', label, 'in the Colab MCP dialog');
    done = true;
  }
  if (!done) log('no approve button appeared within', WAIT_MS / 1000, 's; the user can approve it in the tab');
} catch (error) {
  log(error.message);
  startChrome([url]);
  log('opened in plain Chrome; the user approves the connection by hand');
} finally {
  bridge.close();
}
