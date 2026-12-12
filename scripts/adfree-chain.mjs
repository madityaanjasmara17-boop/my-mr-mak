#!/usr/bin/env node
// Helper: run multiple adfree commands in sequence in the same process,
// so the session tab tracking (PID) works across commands.
// Usage: node scripts/adfree-chain.mjs <sessionId> <cmd1> [args...] --- <cmd2> [args...] --- ...
import { Bridge } from './adfree-bridge/client.mjs';
import { runTool, TOOLS } from './adfree-bridge/tools.mjs';
import { readFileSync } from 'node:fs';

const args = process.argv.slice(2);
const sessionId = args.shift();
process.env.MRMAK_SESSION_ID = sessionId;

// Split args by '---' delimiter
const commands = [];
let current = [];
for (const arg of args) {
  if (arg === '---') {
    if (current.length) commands.push(current);
    current = [];
  } else {
    current.push(arg);
  }
}
if (current.length) commands.push(current);

const bridge = new Bridge();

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
      if (!properties[key]) throw new Error(`Unknown option ${word}`);
      if (properties[key].type === 'boolean' && (i + 1 === words.length || !/^(true|false)$/.test(words[i + 1]))) args[key] = true;
      else args[key] = convert(key, words[++i]);
      continue;
    }
    const slot = positional[0];
    if (!slot) throw new Error(`Too many values`);
    if (slot.endsWith('...')) { const key = slot.slice(0, -3); (args[key] ||= []).push(word); continue; }
    positional.shift();
    args[slot] = convert(slot, word);
  }
  for (const key of tool.required || []) if (args[key] === undefined) throw new Error(`Missing ${key}`);
  return args;
}

for (const cmdArgs of commands) {
  const name = cmdArgs.shift();
  const tool = TOOLS.find(item => item.name === `adfree_${name}`);
  if (!tool) { console.error(`Unknown command: ${name}`); process.exit(1); }
  try {
    const { text } = await runTool(bridge, tool, parse(tool, cmdArgs), { terminal: true });
    console.log(`=== ${name} ===`);
    console.log(text);
  } catch (err) {
    console.error(`=== ${name} ERROR ===`);
    console.error(err.message);
    process.exit(1);
  }
}

