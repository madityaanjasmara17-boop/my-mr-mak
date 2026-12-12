#!/usr/bin/env node
// Packs Luau sources into one .rbxmx so they reach Studio without retyping them:
//   node tools/pack.mjs <out.rbxmx> <dir> [<dir>...]
// A file path inside <dir> becomes the instance path. Suffix sets the class:
//   X.server.luau -> Script, X.client.luau -> LocalScript, anything else -> ModuleScript.
// The top instance is a Folder named Pack; Studio moves each child to its service.
import { readdirSync, readFileSync, statSync, writeFileSync } from 'node:fs';
import path from 'node:path';

const [out, ...dirs] = process.argv.slice(2);
if (!out || !dirs.length) { console.error('usage: pack.mjs <out.rbxmx> <dir>...'); process.exit(1); }
let ref = 0;
const cdata = text => `<![CDATA[${text.replaceAll(']]>', ']]]]><![CDATA[>')}]]>`;
const esc = text => text.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');
function item(cls, name, inner = '', children = '') {
  return `<Item class="${cls}" referent="RBX${++ref}"><Properties><string name="Name">${esc(name)}</string>${inner}</Properties>${children}</Item>`;
}
function walk(dir) {
  let xml = '';
  for (const name of readdirSync(dir).sort()) {
    const full = path.join(dir, name);
    if (statSync(full).isDirectory()) { xml += item('Folder', name, '', walk(full)); continue; }
    const match = /^(.*?)(\.server|\.client)?\.luau$/.exec(name);
    if (!match) continue;
    const cls = match[2] === '.server' ? 'Script' : match[2] === '.client' ? 'LocalScript' : 'ModuleScript';
    xml += item(cls, match[1], `<ProtectedString name="Source">${cdata(readFileSync(full, 'utf8'))}</ProtectedString>`);
  }
  return xml;
}
const body = dirs.map(dir => item('Folder', path.basename(dir), '', walk(dir))).join('');
writeFileSync(out, `<roblox version="4">${item('Folder', 'Pack', '', body)}</roblox>`);
console.log(`${out}: ${ref} instances`);
