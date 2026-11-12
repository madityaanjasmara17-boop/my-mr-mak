#!/usr/bin/env node
// Claude Code hook that keeps every Colab notebook saved in tools/colab/<name>/,
// whether the work finishes, the GPU runtime times out, a tool call fails or the
// session stops. Registered in .claude/settings.json:
//   PostToolUse + PostToolUseFailure (matcher mcp__colab-mcp__.*)  → colab-hook.mjs post
//   Stop                                                            → colab-hook.mjs stop
//   SessionEnd                                                      → colab-hook.mjs end
//
// post  Journals every colab-mcp call to tools/colab/.journal/<session>.jsonl.
//       A cell change (add/update/delete/move/run) marks the notebook unsaved and asks
//       Claude to call get_cells; a successful get_cells is saved right away with
//       save-colab.mjs once the notebook has a name.
// stop  Notebook still unsaved: writes <name>.pulihan.ipynb from the journal (works
//       without Colab), then blocks the stop once so Claude saves the real notebook.
// end   Same journal recovery, without blocking.
//
// post also serves the GPU account rotation (skill colab-gpu-rotation): when a
// run or a failed call reports Colab's GPU usage limit, the current account is
// logged with scripts/colab-accounts.mjs and the next one becomes current, and
// limits older than 24 hours (real time) are removed from the log.
import fs from 'node:fs';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath, pathToFileURL } from 'node:url';

const mode = process.argv[2] ?? 'post';
let input = {};
try { input = JSON.parse(fs.readFileSync(0, 'utf8') || '{}'); } catch { process.exit(0); }

const root = path.resolve(process.env.CLAUDE_PROJECT_DIR || input.cwd || process.cwd());
const saveScript = path.join(path.dirname(fileURLToPath(import.meta.url)), 'save-colab.mjs');
const rel = (p) => path.relative(root, p).replaceAll('\\', '/');
const sid = String(input.session_id ?? 'tanpa-sesi').replace(/[^A-Za-z0-9_-]/g, '') || 'tanpa-sesi';
const journalDir = path.join(root, 'tools', 'colab', '.journal');
const journalPath = path.join(journalDir, `${sid}.jsonl`);
const statePath = path.join(journalDir, `${sid}.state.json`);
const cellsPath = path.join(journalDir, `${sid}-cells.json`);
const loadState = () => { try { return JSON.parse(fs.readFileSync(statePath, 'utf8')); } catch { return {}; } };
const saveState = (s) => { fs.mkdirSync(journalDir, { recursive: true }); fs.writeFileSync(statePath, JSON.stringify(s, null, 1)); };
let rotationNote = null;
const out = (o) => {
  if (rotationNote && o.hookSpecificOutput) o.hookSpecificOutput.additionalContext = `${rotationNote}\n${o.hookSpecificOutput.additionalContext ?? ''}`;
  process.stdout.write(JSON.stringify(o)); process.exit(0);
};

// GPU limit → log it and switch account; otherwise drop limits whose 24 h are over.
async function gpuRotation(tool, failed) {
  try {
    const rotation = await import(pathToFileURL(path.join(root, 'scripts', 'colab-accounts.mjs')).href);
    const ran = failed || /(^|__)(run|execute)_/.test(tool);
    const text = ran ? JSON.stringify([input.tool_response ?? null, input.error ?? null]) : '';
    const limitHit = text.match(rotation.LIMIT_PATTERN);
    const busyHit = limitHit ? null : text.match(rotation.BUSY_PATTERN);
    const hit = limitHit || busyHit;
    if (hit && rotation.loadState().accounts.length) {
      const state = rotation.loadState();
      const reason = text.slice(Math.max(0, hit.index - 80), hit.index + 160);
      // The page that shows the message names the right account even when
      // several agents work at once; otherwise the current account.
      const seen = await rotation.detect(state).catch(() => []);
      const account = seen.find(s => s.kind === (limitHit ? 'limit' : 'busy'))?.account ?? null;
      const busy = await rotation.busyAccounts(state).catch(() => new Map());
      const result = limitHit
        ? await rotation.limitAndSwitch(account, { reason, busy })
        : await rotation.switchAway(account, { why: reason, busy });
      const what = limitHit ? 'Colab melaporkan limit GPU.' : 'Akun ini sedang dipakai di tempat lain (too many sessions).';
      return result.ok
        ? `[colab-gpu-rotation] ${what} ${result.line} Sekarang: (1) get_cells supaya notebook tersimpan, (2) node scripts/colab-accounts.mjs close-tabs ${result.entry.account}, (3) open_colab_browser_connection (terbuka dengan akun bebas berikutnya), (4) pilih runtime GPU, bangun ulang sel dari tools/colab/<nama>/<nama>.ipynb dan lanjutkan.`
        : `[colab-gpu-rotation] ${what} ${result.line} Simpan notebook (get_cells), lalu sampaikan baris BLOCKED itu ke pengguna dan berhenti.`;
    }
    await rotation.refreshIfDue();
  } catch { /* the rotation never breaks notebook saving */ }
  return null;
}
const runSave = (extra) => spawnSync(process.execPath, [saveScript, ...extra, '--root', root], { encoding: 'utf8', cwd: root });
const saveCmd = (name, rest) => `node .agents/skills/colab-save-local/scripts/save-colab.mjs --name ${name} ${rest}`;

function recoverFromJournal(state) {
  if (!fs.existsSync(journalPath)) return null;
  const name = state.name ?? `tanpa-nama-${sid.slice(0, 8).toLowerCase()}`;
  const r = runSave(['--name', name, '--journal', journalPath, '--session', sid]);
  return { name, ok: r.status === 0, text: (r.status === 0 ? r.stdout : r.stderr).trim() };
}

if (mode === 'post') {
  const tool = String(input.tool_name ?? '');
  const short = tool.replace(/^mcp__colab-mcp__/, '');
  const kind = /get_cells/.test(short) ? 'snapshot'
    : /^(add|update|delete|move|run|insert|edit|execute|replace|set)_/.test(short) ? 'change' : null;
  const failed = input.hook_event_name === 'PostToolUseFailure';
  const event = input.hook_event_name ?? 'PostToolUse';
  rotationNote = await gpuRotation(short, failed);
  if (!kind) {
    if (rotationNote) out({ hookSpecificOutput: { hookEventName: event, additionalContext: rotationNote } });
    process.exit(0);
  }
  const now = new Date().toISOString();
  fs.mkdirSync(journalDir, { recursive: true });
  fs.appendFileSync(journalPath, `${JSON.stringify({ time: now, tool, kind, failed, input: input.tool_input ?? null, response: input.tool_response ?? null, error: input.error ?? null })}\n`);
  const state = loadState();
  const recoverHint = `Kalau get_cells tidak bisa dipanggil (runtime/GPU putus, tab tertutup): ${saveCmd(state.name ?? '<nama>', `--journal ${rel(journalPath)}`)}`;

  if (kind === 'change') {
    saveState({ ...state, dirty: true, lastChange: now });
    const why = failed ? `Panggilan ${short} gagal${input.error ? ` (${String(input.error).slice(0, 200)})` : ''}, mungkin runtime/GPU terputus. ` : `Notebook Colab berubah (${short}). `;
    const how = state.name
      ? `Panggil get_cells sekarang: hasilnya otomatis disimpan ke ${state.target ?? `tools/colab/${state.name}/`}.`
      : `Panggil get_cells sekarang; notebook ini belum punya folder, jadi setelah itu jalankan perintah simpan yang diberikan hook.`;
    out({ hookSpecificOutput: { hookEventName: event, additionalContext: `[colab-save-local] ${why}Belum tersimpan di tools/colab. ${how} ${recoverHint}` } });
  }

  // snapshot
  if (failed) {
    out({ hookSpecificOutput: { hookEventName: event, additionalContext: `[colab-save-local] get_cells gagal, notebook belum tersimpan. ${recoverHint}` } });
  }
  const ti = input.tool_input ?? {};
  if ((ti.cellIndexStart ?? 0) > 0 || ti.cellIndexEnd !== undefined) {
    // only part of the notebook: saving it would replace the full copy with a few cells
    out({ hookSpecificOutput: { hookEventName: event, additionalContext: `[colab-save-local] get_cells dengan rentang sel tidak disimpan (hanya sebagian notebook). ${state.dirty ? 'Panggil get_cells tanpa rentang untuk menyimpan.' : ''}`.trim() } });
  }
  let response = input.tool_response ?? null;
  // a result too large for the context is replaced by a note naming the file that holds it
  const spilled = JSON.stringify(response ?? '').match(/Output has been saved to (.+?\.txt)/);
  if (spilled) {
    const file = spilled[1].replace(/\\\\/g, '\\');
    if (fs.existsSync(file)) response = fs.readFileSync(file, 'utf8');
  }
  fs.writeFileSync(cellsPath, typeof response === 'string' ? response : JSON.stringify(response));
  if (!state.name) {
    out({ hookSpecificOutput: { hookEventName: event, additionalContext: `[colab-save-local] Hasil get_cells disalin ke ${rel(cellsPath)}. Simpan sekarang sebagai notebook baru: ${saveCmd('<nama>', `--cells ${rel(cellsPath)} --session ${sid} --title "<Judul AI>" --gpu T4`)} (folder yang sudah ada tidak ditimpa; skrip memakai folder baru <nama>-2 dst.). Hanya kalau pengguna menyuruh mengedit file tertentu dan memberi lokasinya, pakai --edit <lokasi file> sebagai ganti --name. Setelah itu setiap get_cells disimpan otomatis.` } });
  }
  const r = runSave(['--name', state.name, '--cells', cellsPath, '--session', sid]);
  if (r.status === 0) {
    out({
      systemMessage: `Notebook Colab tersimpan: ${loadState().target ?? `tools/colab/${state.name}/`}`,
      hookSpecificOutput: { hookEventName: event, additionalContext: `[colab-save-local] Tersimpan otomatis. ${r.stdout.trim()}` },
    });
  }
  out({ hookSpecificOutput: { hookEventName: event, additionalContext: `[colab-save-local] Penyimpanan otomatis gagal: ${r.stderr.trim()} Perbaiki lalu simpan lagi (get_cells).` } });
}

if (mode === 'stop' || mode === 'end') {
  const state = loadState();
  if (!state.dirty) process.exit(0);
  const rec = recoverFromJournal(state);
  const recLine = rec ? (rec.ok ? `Salinan darurat dari jurnal: ${rec.text.split('\n')[0]}` : `Salinan darurat dari jurnal gagal: ${rec.text}`) : 'Jurnal tidak ada.';
  if (mode === 'end' || input.stop_hook_active) {
    out({ systemMessage: `Notebook Colab berubah sejak penyimpanan terakhir. ${recLine}` });
  }
  out({
    decision: 'block',
    reason: `[colab-save-local] Notebook Colab berubah sejak penyimpanan terakhir di tools/colab. ${recLine} Simpan versi aslinya sekarang: panggil get_cells (hook menyimpannya${state.target ? ` ke ${state.target}` : ''}). Kalau Colab tidak bisa dibaca lagi (GPU habis waktu, tab tertutup), salinan darurat itu yang tersimpan: sebutkan ke pengguna, lalu selesai.`,
  });
}
