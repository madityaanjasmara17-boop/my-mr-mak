#!/usr/bin/env node
// Opens the Colab MCP connection page in the user's own AdFree Browser and approves the
// connection there, so the user does not have to click it. Started by
// scripts/colab-mcp.py with the page address; logs go to %TEMP%\colab-connect.log.
//
// The user approved on 2026-11-07 that the AI accepts this prompt itself. It acts
// only on a colab.research.google.com / colab.google.com page whose address holds
// the mcpProxyToken that the local server just made, and only clicks Connect in
// the "Connect to a local Colab MCP server" dialog. It never signs in: on a Google
// sign-in page it logs BLOCKED and stops, and the user signs in.
//
// When AdFree Browser's AI control cannot be reached (node scripts/adfree.mjs
// status), the page still opens in AdFree Browser and the user approves it by hand.
import { Bridge, startAdfree } from './adfree-bridge/client.mjs';
import { authuserOf, busyAccounts, chooseForConnection, loadState } from './colab-accounts.mjs';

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

// Colab opens with the AdFree profile's default Google account (authuser=0)
// unless the address names another. The account, in this order: COLAB_AUTHUSER
// when set; the first free account of the rotation (scripts/colab-accounts.mjs,
// skill colab-gpu-rotation), which skips accounts that hit the GPU limit in the
// last 24 hours and accounts in use right now (another agent's colab-mcp tab, or
// a notebook with a running runtime: the user's own work), so a running session
// is never disturbed; otherwise the authuser of a Colab tab that is already open
// in their AdFree Browser (e.g. colab.research.google.com/?authuser=3).
// Returns undefined when the rotation is not set up, false when no account is free.
const accountFromRotation = async bridge => {
  try {
    if (!loadState().accounts.length) return undefined;
    const busy = await busyAccounts(loadState(), { bridge }).catch(error => { log('in-use check failed:', error.message); return new Map(); });
    for (const [id, why] of busy) log('in use, skipped: authuser', id, '-', why);
    const { chosen, line } = await chooseForConnection({ timeoutMs: 3000, busy });
    if (!chosen) { log(line); return false; }
    log('rotation account authuser', authuserOf(chosen));
    return authuserOf(chosen);
  } catch (error) {
    log('rotation not read:', error.message);
    return undefined;
  }
};
const withAccount = (address, authuser) => {
  if (authuser === undefined || authuser === null || authuser === '' || /[?&]authuser=/.test(address.split('#')[0])) return address;
  const [base, hash = ''] = address.split('#');
  return `${base}${base.includes('?') ? '&' : '?'}authuser=${encodeURIComponent(authuser)}${hash ? '#' + hash : ''}`;
};
const accountFromTabs = async bridge => {
  const tabs = await bridge.call('tabs', {}).catch(() => null);
  const list = Array.isArray(tabs) ? tabs : tabs?.tabs || tabs?.result || [];
  const colab = list.filter(t => /^https:\/\/colab\.(research\.)?google\.com\//.test(t.url || '') && /[?&]authuser=\d+/.test(t.url));
  const pick = colab.find(t => t.active) || colab[0];
  return pick ? pick.url.match(/[?&]authuser=(\d+)/)[1] : null;
};

const bridge = new Bridge({ client: 'colab-mcp' });
try {
  const fromRotation = process.env.COLAB_AUTHUSER ?? await accountFromRotation(bridge);
  // No free account: open nothing, so no running session is touched. The agent
  // reads the reason with node scripts/colab-accounts.mjs list.
  if (fromRotation === false) process.exit(0);
  const authuser = fromRotation ?? await accountFromTabs(bridge);
  const target = withAccount(url, authuser);
  if (target !== url) log('using Google account authuser=' + authuser);
  await bridge.call('open', { url: target, newTab: true });
  const end = Date.now() + WAIT_MS;
  let done = false;
  while (!done && Date.now() < end) {
    await sleep(1500);
    const text = await bridge.call('evaluate', { expression: finder(false) }).catch(() => null);
    const label = typeof text === 'string' ? text : text?.result ?? text?.value ?? null;
    if (!label) continue;
    if (label === 'SIGN-IN') {
      log('BLOCKED: Google sign-in is needed in AdFree Browser; the user signs in, the AI never does');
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
  try { startAdfree([url]); log('opened in AdFree Browser; the user approves the connection by hand'); } catch (failure) { log(failure.message); }
}
