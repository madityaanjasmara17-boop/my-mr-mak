#!/usr/bin/env node
// Copy the code of a Google Colab notebook into the AI Colab folder.
//
// Input is what colab-mcp `get_cells` returned, saved to a JSON file as is, or a
// downloaded .ipynb. Writes only the code and text cells, with every output removed.
// Nothing the notebook downloaded or produced (model weights, packages, generated
// files) is copied.
//
// Never overwrites by default. A new notebook goes to tools/colab/<name>/<name>.ipynb;
// when tools/colab/<name>/ already exists (another AI, or an older one with the same
// name), it goes to a new folder <name>-2, <name>-3, … instead, unless the content is
// identical to what is there. Later saves in the same --session update the notebook
// this session created. An existing file is changed only with --edit <path>, used
// when the user asked for that file to be edited and said where it is; its previous
// version is kept in history/ beside it (once per session).
//
// Usage (from the repository root, or pass --root):
//   save-colab.mjs --name <slug> --cells <file.json> [--title "Title"] [--gpu T4|none] [--session <id>]
//   save-colab.mjs --edit <tools/colab/…/file.ipynb> --cells <file.json> [--session <id>]
//   save-colab.mjs --name <slug> --journal <session.jsonl> [--session <id>]
//        recovery when get_cells cannot be called any more: writes <name>.pulihan.ipynb from
//        the last get_cells snapshot in the hook journal plus the cell code sent after it.
import fs from 'node:fs';
import path from 'node:path';

const args = process.argv.slice(2);
const opt = (flag) => { const i = args.indexOf(flag); return i >= 0 ? args[i + 1] : undefined; };
const fail = (message) => { console.error(`save-colab: ${message}`); process.exit(1); };

const cellsFile = opt('--cells');
const journalFile = opt('--journal');
const editArg = opt('--edit');
const root = path.resolve(opt('--root') ?? process.cwd());
if (!fs.existsSync(path.join(root, 'package.json'))) fail(`run from the repository root or pass --root (no package.json in ${root})`);
const colabRoot = path.join(root, 'tools', 'colab');
let editPath;
if (editArg) {
  editPath = path.resolve(root, editArg);
  if (!/\.ipynb$/i.test(editPath) || !fs.existsSync(editPath)) fail(`--edit needs an existing .ipynb file (got ${editArg})`);
  if (path.relative(colabRoot, editPath).startsWith('..')) fail(`--edit only changes notebooks inside tools/colab (got ${editArg})`);
}
let name = opt('--name') ?? (editPath && path.basename(path.dirname(editPath)));
if (!name || (!cellsFile && !journalFile)) fail('usage: (--name <slug> | --edit <path>) (--cells <file.json> | --journal <session.jsonl>) [--title "…"] [--gpu T4|none] [--session <id>]');
if (!editPath && !/^[a-z0-9][a-z0-9-]*$/.test(name)) fail(`--name must be a lowercase slug such as "ai-suara" (got "${name}")`);
const session = opt('--session')?.replace(/[^A-Za-z0-9_-]/g, '');

// ---- read and normalize cells -------------------------------------------------------
const parseLoose = (raw, where) => {
  raw = raw.replace(/^﻿/, '');
  try { return JSON.parse(raw); } catch {
    // A tool result with text around it: take the first JSON value in it.
    const start = raw.search(/[[{]/);
    try { return JSON.parse(raw.slice(start, Math.max(raw.lastIndexOf('}'), raw.lastIndexOf(']')) + 1)); }
    catch { fail(`${where} is not JSON. Save the get_cells result exactly as returned.`); }
  }
};
// MCP results wrap the payload: [{type:'text', text:'<json>'}], {content:[…]} or {result: …}.
const isTextBlocks = (a) => Array.isArray(a) && a.length > 0
  && a.every((c) => c && c.type === 'text' && typeof c.text === 'string' && Object.keys(c).every((k) => ['type', 'text', 'annotations', '_meta'].includes(k)));
const unwrap = (d) => {
  for (let i = 0; i < 6; i++) {
    if (typeof d === 'string') { try { d = JSON.parse(d); continue; } catch { return d; } }
    if (isTextBlocks(d)) { d = d.map((c) => c.text).join(''); continue; }
    if (d && !Array.isArray(d) && isTextBlocks(d.content)) { d = d.content.map((c) => c.text).join(''); continue; }
    if (d && !Array.isArray(d) && !d.cells && (d.result ?? d.data ?? d.notebook ?? d.structuredContent)) { d = d.result ?? d.data ?? d.notebook ?? d.structuredContent; continue; }
    return d;
  }
  return d;
};
const text = (v) => (Array.isArray(v) ? v.join('') : typeof v === 'string' ? v : '');
const normalize = (list) => list.map((c, i) => {
  const kind = String(c.cell_type ?? c.cellType ?? c.type ?? c.kind ?? 'code').toLowerCase();
  const source = text(c.source ?? c.content ?? c.text ?? c.code ?? c.value).replace(/\r\n/g, '\n').replace(/\n+$/, '');
  const isMd = /markdown|text|md/.test(kind);
  if (!isMd && !/code|python/.test(kind)) console.warn(`save-colab: cell ${i + 1} has unknown type "${kind}", kept as code`);
  return { isMd, source };
}).filter((c) => c.source.trim() !== '');
const cellsOf = (data) => { data = unwrap(data); const list = Array.isArray(data) ? data : data?.cells; return Array.isArray(list) ? list : null; };

let cells;
let recovered = 0;
if (cellsFile) {
  const list = cellsOf(parseLoose(fs.readFileSync(path.resolve(cellsFile), 'utf8'), cellsFile));
  if (!list || list.length === 0) fail('no cells found in the input');
  cells = normalize(list);
} else {
  // Recovery from the hook journal: last good snapshot, then the code sent after it.
  const entries = fs.readFileSync(path.resolve(journalFile), 'utf8').split('\n').filter(Boolean).map((l) => { try { return JSON.parse(l); } catch { return null; } }).filter(Boolean);
  let start = 0;
  cells = [];
  for (let i = entries.length - 1; i >= 0; i--) {
    const e = entries[i];
    if (e.kind !== 'snapshot' || e.failed) continue;
    const list = cellsOf(e.response);
    if (list?.length) { cells = normalize(list); start = i + 1; break; }
  }
  for (const e of entries.slice(start)) {
    if (e.kind !== 'change' || e.failed || !e.input) continue;
    const code = ['code', 'source', 'content', 'text', 'new_source', 'cell_content'].map((k) => e.input[k]).find((v) => typeof v === 'string' && v.trim());
    if (!code) continue;
    const isMd = /text|markdown/.test(e.tool) || /markdown|text/.test(String(e.input.cell_type ?? e.input.cellType ?? e.input.type ?? ''));
    const note = `dipulihkan dari jurnal: ${e.tool.replace(/^mcp__colab-mcp__/, '')} ${e.time ?? ''} — periksa urutan dan duplikat`;
    cells.push(isMd ? { isMd, source: `<!-- ${note} -->\n${code}` } : { isMd, source: `# ${note}\n${code}` });
    recovered++;
  }
}
if (!cells?.length) fail('every cell is empty');

// ---- refuse to copy secrets ---------------------------------------------------------
const secretPatterns = [
  [/\bhf_[A-Za-z0-9]{30,}\b/, 'Hugging Face token'],
  [/\bsk-(?:ant-|proj-)?[A-Za-z0-9_-]{20,}\b/, 'OpenAI/Anthropic-style key'],
  [/\bAIza[0-9A-Za-z_-]{35}\b/, 'Google API key'],
  [/\bgh[pousr]_[A-Za-z0-9]{36,}\b/, 'GitHub token'],
  [/\bxox[abpr]-[A-Za-z0-9-]{10,}\b/, 'Slack token'],
  [/\b(?:ngrok|NGROK)[A-Za-z_]*\s*[=:]\s*['"][0-9A-Za-z_]{20,}['"]/, 'ngrok token'],
];
for (const [i, c] of cells.entries()) {
  for (const [re, label] of secretPatterns) {
    if (re.test(c.source)) fail(`cell ${i + 1} contains what looks like a ${label}. Move it to Colab Secrets (userdata.get) and save again; nothing was written.`);
  }
}

// ---- session state (shared with colab-hook.mjs) --------------------------------------
const journalDir = path.join(colabRoot, '.journal');
const statePath = session && path.join(journalDir, `${session}.state.json`);
const state = statePath && fs.existsSync(statePath) ? JSON.parse(fs.readFileSync(statePath, 'utf8')) : {};
const rel = (p) => path.relative(root, p).replaceAll('\\', '/');
const mine = Boolean(session && state.name === name && state.target);
const gpu = (opt('--gpu') ?? (mine ? state.gpu : undefined) ?? 'T4').trim();

// ---- build the notebook -------------------------------------------------------------
const lines = (s) => s.split('\n').map((l, i, a) => (i < a.length - 1 ? `${l}\n` : l));
const firstHeading = cells.find((c) => c.isMd)?.source.match(/^#+\s*(.+)$/m)?.[1]?.trim();
const title = opt('--title') ?? (mine ? state.title : undefined) ?? firstHeading ?? name;
const notebook = {
  nbformat: 4,
  nbformat_minor: 5,
  metadata: {
    ...(gpu.toLowerCase() === 'none' ? {} : { accelerator: 'GPU' }),
    colab: { ...(gpu.toLowerCase() === 'none' ? {} : { gpuType: gpu }), provenance: [], name: title },
    kernelspec: { name: 'python3', display_name: 'Python 3' },
    language_info: { name: 'python' },
  },
  cells: cells.map((c) => (c.isMd
    ? { cell_type: 'markdown', metadata: {}, source: lines(c.source) }
    : { cell_type: 'code', metadata: {}, execution_count: null, outputs: [], source: lines(c.source) })),
};
const ipynb = `${JSON.stringify(notebook, null, 1)}\n`;

// ---- choose the file: never overwrite what this session did not make ------------------
let mainTarget;
let notice;
let unchangedExisting = false;
if (editPath) {
  mainTarget = editPath;                                   // the user named this file
} else if (mine) {
  mainTarget = path.join(root, state.target);              // made (or opened for editing) in this session
} else {
  const free = (n) => !fs.existsSync(path.join(colabRoot, n));
  const plain = path.join(colabRoot, name, `${name}.ipynb`);
  if (free(name)) mainTarget = plain;
  else if (!journalFile && fs.existsSync(plain) && fs.readFileSync(plain, 'utf8') === ipynb) { mainTarget = plain; unchangedExisting = true; }
  else {
    let n = 2;
    while (!free(`${name}-${n}`)) n++;
    const fresh = `${name}-${n}`;
    notice = `tools/colab/${name}/ already exists and was not overwritten; saved as a new notebook in tools/colab/${fresh}/ (to change the existing one, the user must ask for it to be edited and give its path: --edit)`;
    name = fresh;
    mainTarget = path.join(colabRoot, name, `${name}.ipynb`);
  }
}
const dir = path.dirname(mainTarget);
const stem = path.basename(mainTarget, '.ipynb');
const target = journalFile ? path.join(dir, `${stem}.pulihan.ipynb`) : mainTarget;
const stamp = () => new Date().toISOString().replace(/[-:]/g, '').replace('T', '-').slice(0, 15);

// ---- write, keeping the version from before this session -----------------------------
fs.mkdirSync(dir, { recursive: true });
let keptOld;
let changed = true;
const existedBefore = fs.existsSync(target);
if (existedBefore) {
  changed = fs.readFileSync(target, 'utf8') !== ipynb;
  const alreadyBackedUp = session && state.target === rel(mainTarget) && state.backedUp;
  if (changed && !journalFile && !alreadyBackedUp) {
    fs.mkdirSync(path.join(dir, 'history'), { recursive: true });
    keptOld = path.join(dir, 'history', `${stem}-${stamp()}.ipynb`);
    fs.copyFileSync(target, keptOld);
  }
}
if (changed) fs.writeFileSync(target, ipynb);
// A real save supersedes an emergency copy made from the journal: move it to history.
const emergency = path.join(dir, `${stem}.pulihan.ipynb`);
let movedEmergency;
if (!journalFile && fs.existsSync(emergency)) {
  fs.mkdirSync(path.join(dir, 'history'), { recursive: true });
  movedEmergency = path.join(dir, 'history', `${stem}-pulihan-${stamp()}.ipynb`);
  fs.renameSync(emergency, movedEmergency);
}

// The session owns the file it created or was told to edit; an identical file someone
// else made stays theirs, so a later change goes to a new folder.
if (statePath && !journalFile && !unchangedExisting) {
  fs.mkdirSync(journalDir, { recursive: true });
  const sameTarget = state.target === rel(mainTarget);
  fs.writeFileSync(statePath, JSON.stringify({
    ...state,
    name, title, gpu,
    target: rel(mainTarget),
    edit: Boolean(editPath) || (sameTarget && state.edit) || false,
    // true once the pre-session copy is safe (in history, or there was none)
    backedUp: (sameTarget && state.backedUp) || Boolean(keptOld) || !existedBefore,
    dirty: false,
    lastSave: new Date().toISOString(),
    cells: cells.length,
  }, null, 1));
}

const codeCells = cells.filter((c) => !c.isMd).length;
if (notice) console.log(`NEW: ${notice}`);
console.log(`Saved "${title}" to ${rel(target)}: ${cells.length} cells (${codeCells} code, ${cells.length - codeCells} text)${recovered ? `, ${recovered} recovered from the journal` : ''}.`);
console.log(unchangedExisting ? '  identical to the notebook already there; nothing written' : changed ? `  wrote ${rel(target)}` : '  notebook unchanged since the last copy');
if (keptOld) console.log(`  kept previous version ${rel(keptOld)}`);
if (movedEmergency) console.log(`  emergency copy superseded, moved to ${rel(movedEmergency)}`);
