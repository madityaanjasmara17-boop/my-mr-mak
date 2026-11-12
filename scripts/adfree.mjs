#!/usr/bin/env node
// The user's own AdFree Browser from any terminal, for every AI in Mr. Mak:
//   node scripts/adfree.mjs open https://labs.google/fx/tools/flow
//   node scripts/adfree.mjs snapshot
//   node scripts/adfree.mjs click e12
// Same tools as the mrmak-adfree MCP server. See processes/adfree-live.md.
import { adfreeExecutable, adfreeRunning, Bridge } from './adfree-bridge/client.mjs';
import { install } from './adfree-bridge/install.mjs';
import { runTool, TOOLS } from './adfree-bridge/tools.mjs';

const [name, ...rest] = process.argv.slice(2);

function help() {
  console.log('Usage: node scripts/adfree.mjs <command>\n\n  setup   Registers the tools with every AI and checks AdFree Browser\n  status  Is AdFree Browser reachable? (never opens it)');
  for (const tool of TOOLS) console.log(`  ${tool.usage}`);
  console.log('\nOptions are written --name value; true and false are flags. Results print to the terminal; a screenshot is saved to a file.');
}

async function status() {
  const bridge = new Bridge();
  if (await bridge.tryConnect()) {
    const info = await bridge.call('ping');
    console.log(`Connected to AdFree Browser (${info.windows} window${info.windows === 1 ? '' : 's'}).`);
    return true;
  }
  if (!adfreeExecutable()) console.log('AdFree Browser is not installed. Build it from projects/adfree-browser (npm run dist), install it and open it once.');
  else if (await adfreeRunning()) console.log('AdFree Browser is open, but its AI control is off. Turn it on in AdFree Browser: Settings → AI & MCP.');
  else console.log('AdFree Browser is closed. The next browser command from an AI opens it.');
  return false;
}

async function setup() {
  const { agents } = await install();
  console.log(`AIs set up: ${agents.done.join(', ') || 'none'}`);
  if (agents.skipped.length) console.log(`Not installed or skipped: ${agents.skipped.join(', ')}`);
  await status();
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
    const tool = TOOLS.find(item => item.name === `adfree_${name}`);
    if (!tool) throw new Error(`Unknown command ${name}. Run: node scripts/adfree.mjs help`);
    const { text } = await runTool(new Bridge(), tool, parse(tool, rest), { terminal: true });
    console.log(text);
  }
} catch (error) {
  console.error(error.message || error);
  process.exitCode = 1;
}
