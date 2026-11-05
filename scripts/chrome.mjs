#!/usr/bin/env node
// The user's own Chrome from any terminal, for every AI in Mr. Mak:
//   node scripts/chrome.mjs open https://labs.google/fx/tools/flow
//   node scripts/chrome.mjs snapshot
//   node scripts/chrome.mjs click e12
// Same tools as the mrmak-chrome MCP server. See processes/chrome-live.md.
import { execFileSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import path from 'node:path';
import { Bridge, chromeRunning, startChrome } from './chrome-bridge/client.mjs';
import { extensionDir, install } from './chrome-bridge/install.mjs';
import { runTool, TOOLS } from './chrome-bridge/tools.mjs';

const [name, ...rest] = process.argv.slice(2);

function help() {
  console.log('Usage: node scripts/chrome.mjs <command>\n\n  setup   One-time setup: registers every AI and shows the 3 clicks in Chrome\n  status  Is the bridge connected? (never opens Chrome)');
  for (const tool of TOOLS) console.log(`  ${tool.usage}`);
  console.log('\nOptions are written --name value; true and false are flags. Results print to the terminal; a screenshot is saved to a file.');
}

async function status() {
  const bridge = new Bridge();
  const link = await bridge.tryConnect();
  if (!link) {
    const running = await chromeRunning();
    console.log(running ? 'Chrome is open, but the Mr. Mak Chrome Bridge extension is not connected. Run: node scripts/chrome.mjs setup' : 'Chrome is closed. The next browser command from an AI opens it.');
    return false;
  }
  let info = await bridge.call('ping');
  // Chrome keeps running the old extension code until the extension reloads.
  const { version } = JSON.parse(readFileSync(path.join(extensionDir, 'manifest.json'), 'utf8'));
  if (info.version !== version && info.canReload) {
    await bridge.call('reload_extension');
    bridge.close();
    await new Promise(resolve => setTimeout(resolve, 2500));
    info = await bridge.call('ping');
  }
  if (info.version !== version) {
    console.log(`Connected, but Chrome still runs extension ${info.version} and this update has ${version}. Open chrome://extensions and press the reload arrow on Mr. Mak Chrome Bridge once.`);
    bridge.close();
    return false;
  }
  console.log(`Connected to your Chrome. Extension ${info.version}.`);
  bridge.close();
  return true;
}

async function setup() {
  const { host, agents } = await install();
  console.log(`Native host registered: ${host.manifest}`);
  console.log(`AIs set up: ${agents.done.join(', ') || 'none'}`);
  if (agents.skipped.length) console.log(`Not installed or skipped: ${agents.skipped.join(', ')}`);
  if (await status()) return;
  try {
    if (process.platform === 'win32') execFileSync('clip', { input: extensionDir, windowsHide: true });
  } catch { /* The path is printed below as well. */ }
  startChrome(['chrome://extensions']);
  console.log(`\nOne-time step in Chrome (the Extensions page just opened):\n  1. Turn on "Developer mode" (top right).\n  2. Click "Load unpacked".\n  3. Paste this folder (it is on the clipboard) and press Select Folder:\n     ${extensionDir}\n\nThen check it with: node scripts/chrome.mjs status`);
}

function parse(tool, words) {
  const args = {};
  const properties = tool.properties;
  const positional = [...(tool.positional || [])];
  const convert = (key, value) => {
    const type = properties[key]?.type;
    if (type === 'number') return Number(value);
    if (type === 'boolean') return value !== 'false';
    return value;
  };
  for (let i = 0; i < words.length; i++) {
    const word = words[i];
    if (word.startsWith('--')) {
      const key = word.slice(2);
      if (!properties[key]) throw new Error(`Unknown option ${word}. Usage: ${tool.usage}`);
      if (properties[key].type === 'boolean' && (i + 1 === words.length || !/^(true|false)$/.test(words[i + 1]))) args[key] = true;
      else args[key] = convert(key, words[++i]);
      continue;
    }
    const slot = positional[0];
    if (!slot) throw new Error(`Too many values. Usage: ${tool.usage}`);
    if (slot.endsWith('...')) { const key = slot.slice(0, -3); (args[key] ||= []).push(word); continue; }
    positional.shift();
    args[slot] = convert(slot, word);
  }
  for (const key of tool.required || []) if (args[key] === undefined) throw new Error(`Missing ${key}. Usage: ${tool.usage}`);
  return args;
}

try {
  if (!name || name === 'help' || name === '--help') help();
  else if (name === 'setup') await setup();
  else if (name === 'status') process.exitCode = await status() ? 0 : 1;
  else {
    const tool = TOOLS.find(item => item.name === `chrome_${name}`);
    if (!tool) throw new Error(`Unknown command ${name}. Run: node scripts/chrome.mjs help`);
    const bridge = new Bridge();
    const { text } = await runTool(bridge, tool, parse(tool, rest), { terminal: true });
    console.log(text);
    bridge.close();
  }
} catch (error) {
  console.error(error.message || error);
  process.exitCode = 1;
}
