import { mkdir, readFile, stat, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { saveJson } from './util.mjs';

export const REALTIME_LOG_HEADER = '| Time | Duration | Trigger | Done | Files / assets | Checked | Next |';
export const REALTIME_LOG_DIVIDER = '| --- | --- | --- | --- | --- | --- | --- |';
const LEGACY_LOG_DIVIDER = /^\| --- \| --- \| --- \| --- \| --- \|\s*$/m;
const REALTIME_LOG_DIVIDER_RE = /^\| --- \| --- \| --- \| --- \| --- \| --- \| --- \|\s*$/m;

const pad = n => String(n).padStart(2, '0');

export function localTimestamp(date = new Date()) {
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())} ${pad(date.getHours())}:${pad(date.getMinutes())}:${pad(date.getSeconds())}`;
}

export function localDay(date = new Date()) {
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;
}

export function formatDuration(msOrText) {
  if (typeof msOrText === 'string' && msOrText.trim()) return msOrText.trim();
  const ms = Number(msOrText);
  if (!Number.isFinite(ms) || ms < 0) return '—';
  if (ms < 1000) return `${Math.max(1, Math.round(ms))}ms`;
  const totalSec = Math.round(ms / 1000);
  if (totalSec < 60) return `${totalSec}s`;
  const mins = Math.floor(totalSec / 60);
  const secs = totalSec % 60;
  if (mins < 60) return secs ? `${mins}m ${secs}s` : `${mins}m`;
  const hrs = Math.floor(mins / 60);
  const remMins = mins % 60;
  return remMins ? `${hrs}h ${remMins}m` : `${hrs}h`;
}

const cleanCell = value => String(value ?? '—').replace(/\r?\n/g, ' ').replace(/\|/g, '\\|').replace(/\s+/g, ' ').trim() || '—';

export function realtimeLogStarter(project) {
  return `# ${project} · Execution log

> **MRMAK-TODO:** add the first realtime entry, then delete this line.

**Mandatory realtime log.** Newest entry first. Every action — whether requested by the user or initiated by the AI — MUST be recorded immediately with timestamp, exact duration, trigger (\`User\` or \`AI\`), what changed, files/assets touched, verification result, and next step. Skipping an update is forbidden.

${REALTIME_LOG_HEADER}
${REALTIME_LOG_DIVIDER}
`;
}

/**
 * Parses the newest row from an execution-log.md file (supports both 7-column realtime and 5-column legacy tables).
 */
export function parseLatestLogEntry(markdown) {
  const lines = String(markdown || '').split(/\r?\n/);
  for (let i = 0; i < lines.length; i++) {
    if (/^\| --- \|/.test(lines[i].trim())) {
      const next = (lines[i + 1] || '').trim();
      if (!next.startsWith('|')) return null;
      const cells = next.replace(/^\||\|$/g, '').split(/(?<!\\)\|/).map(c => c.replace(/\\\|/g, '|').trim());
      if (cells.length >= 7) {
        return { time: cells[0], duration: cells[1], trigger: cells[2], done: cells[3], files: cells[4], checked: cells[5], next: cells[6] };
      }
      if (cells.length >= 5) {
        return { time: cells[0], duration: '—', trigger: '—', done: cells[1], files: cells[2], checked: cells[3], next: cells[4] };
      }
    }
  }
  return null;
}

/**
 * Prepends a realtime entry directly under the execution-log.md table header.
 * Upgrades a legacy 5-column log header cleanly if needed, preserving existing rows.
 */
export function prependLogRow(existing, entry) {
  const time = cleanCell(entry.time || localTimestamp());
  const duration = cleanCell(formatDuration(entry.duration ?? entry.durationMs ?? '—'));
  const triggerRaw = String(entry.trigger || 'AI').trim().toLowerCase();
  const trigger = cleanCell(triggerRaw === 'user' || triggerRaw === 'pengguna' ? 'User' : triggerRaw === 'ai' || triggerRaw === 'auto' || triggerRaw === 'initiative' ? 'AI' : entry.trigger || 'AI');
  const placePrefix = entry.place ? `[${String(entry.place).toUpperCase()}] ` : '';
  const done = cleanCell(`${placePrefix}${entry.done || ''}`);
  const files = cleanCell(Array.isArray(entry.files) ? entry.files.join(', ') : entry.files);
  const checked = cleanCell(entry.checked);
  const next = cleanCell(entry.next);
  const row = `| ${time} | ${duration} | ${trigger} | ${done} | ${files} | ${checked} | ${next} |`;

  let log = String(existing || '').replace(/^> \*\*MRMAK-TODO:\*\*.*\r?\n\r?\n?/m, '');
  if (REALTIME_LOG_DIVIDER_RE.test(log)) {
    return log.replace(REALTIME_LOG_DIVIDER_RE, match => `${match.trimEnd()}\n${row}`);
  }
  if (LEGACY_LOG_DIVIDER.test(log)) {
    // Keep legacy rows intact in a 7-column table by converting existing 5-col rows cleanly.
    const lines = log.split(/\r?\n/);
    const out = [];
    let inLegacy = false;
    for (let i = 0; i < lines.length; i++) {
      const line = lines[i];
      if (/^\| Time \| Done \| Files \/ assets \| Checked \| Next \|\s*$/i.test(line.trim())) {
        out.push(REALTIME_LOG_HEADER);
        continue;
      }
      if (LEGACY_LOG_DIVIDER.test(line)) {
        out.push(REALTIME_LOG_DIVIDER);
        out.push(row);
        inLegacy = true;
        continue;
      }
      if (inLegacy && line.trim().startsWith('|')) {
        const cells = line.trim().replace(/^\||\|$/g, '').split(/(?<!\\)\|/).map(c => c.trim());
        if (cells.length === 5) {
          out.push(`| ${cells[0]} | — | — | ${cells[1]} | ${cells[2]} | ${cells[3]} | ${cells[4]} |`);
          continue;
        }
      } else if (inLegacy && !line.trim().startsWith('|')) {
        inLegacy = false;
      }
      out.push(line);
    }
    return `${out.join('\n').trimEnd()}\n`;
  }
  return `${log.trimEnd()}\n\n${REALTIME_LOG_HEADER}\n${REALTIME_LOG_DIVIDER}\n${row}\n`;
}

/**
 * Appends a realtime execution log entry to a Workspace card and updates `entity.updated`.
 */
export async function appendExecutionLog(repo, entityId, entry) {
  const registryFile = path.join(repo, 'workspace', 'workspace.json');
  const registry = JSON.parse((await readFile(registryFile, 'utf8')).replace(/^\uFEFF/, ''));
  const entity = (registry.entities || []).find(item => item.id === entityId);
  if (!entity) throw Object.assign(new Error(`Workspace card "${entityId}" was not found.`), { status: 404 });

  const folder = path.join(repo, 'workspace', entity.folder);
  await mkdir(folder, { recursive: true });
  let logStep = (entity.steps || []).find(step => step.kind === 'log' || String(step.path || '').split(/[?#]/)[0] === 'execution-log.md' || /\blog\b|catatan eksekusi/i.test(step.name || ''));
  if (!logStep) {
    logStep = { name: 'Execution log', path: 'execution-log.md', kind: 'log' };
    entity.steps ||= [];
    entity.steps.push(logStep);
  }
  const logFile = path.join(folder, String(logStep.path).split(/[?#]/)[0]);
  const existing = (await stat(logFile).catch(() => null))
    ? await readFile(logFile, 'utf8')
    : realtimeLogStarter(entity.title);

  const now = new Date();
  const updated = prependLogRow(existing, { ...entry, time: entry.time || localTimestamp(now) });
  await writeFile(logFile, updated, 'utf8');

  entity.updated = localDay(now);
  await saveJson(registryFile, registry);
  return {
    entityId: entity.id,
    logPath: path.relative(repo, logFile).replace(/\\/g, '/'),
    latest: parseLatestLogEntry(updated),
  };
}

/**
 * Updates an execution-plan.md checklist item in realtime:
 * - tick a matching `- [ ] ...` item to `- [x] ...`
 * - or add a new `- [ ] ...` item under a target phase heading (or at the end).
 */
export async function updateExecutionPlan(repo, entityId, { tick, untick, add, phase } = {}) {
  const registryFile = path.join(repo, 'workspace', 'workspace.json');
  const registry = JSON.parse((await readFile(registryFile, 'utf8')).replace(/^\uFEFF/, ''));
  const entity = (registry.entities || []).find(item => item.id === entityId);
  if (!entity) throw Object.assign(new Error(`Workspace card "${entityId}" was not found.`), { status: 404 });

  const folder = path.join(repo, 'workspace', entity.folder);
  const planStep = (entity.steps || []).find(step => step.kind === 'plan' || String(step.path || '').split(/[?#]/)[0] === 'execution-plan.md' || /\bplan\b|rencana eksekusi/i.test(step.name || ''));
  if (!planStep) throw new Error(`Card "${entityId}" has no execution-plan.md tab.`);

  const planFile = path.join(folder, String(planStep.path).split(/[?#]/)[0]);
  let text = await readFile(planFile, 'utf8').catch(() => `# ${entity.title} · Execution plan\n\n`);
  let changed = false;

  if (tick) {
    const needle = String(tick).toLowerCase();
    const lines = text.split(/\r?\n/);
    for (let i = 0; i < lines.length; i++) {
      if (/^\s*[-*] \[ \]/.test(lines[i]) && lines[i].toLowerCase().includes(needle)) {
        lines[i] = lines[i].replace(/^(\s*[-*] )\[ \]/, '$1[x]');
        changed = true;
        break;
      }
    }
    text = lines.join('\n');
  }

  if (untick) {
    const needle = String(untick).toLowerCase();
    const lines = text.split(/\r?\n/);
    for (let i = 0; i < lines.length; i++) {
      if (/^\s*[-*] \[[xX]\]/.test(lines[i]) && lines[i].toLowerCase().includes(needle)) {
        lines[i] = lines[i].replace(/^(\s*[-*] )\[[xX]\]/, '$1[ ]');
        changed = true;
        break;
      }
    }
    text = lines.join('\n');
  }

  if (add) {
    const itemLine = `- [ ] ${String(add).trim()}`;
    if (phase) {
      const lines = text.split(/\r?\n/);
      const phaseLower = String(phase).toLowerCase();
      let idx = lines.findIndex(line => /^##\s+/.test(line) && line.toLowerCase().includes(phaseLower));
      if (idx >= 0) {
        let insertAt = idx + 1;
        while (insertAt < lines.length && !/^##\s+/.test(lines[insertAt])) insertAt++;
        while (insertAt > idx + 1 && !lines[insertAt - 1].trim()) insertAt--;
        lines.splice(insertAt, 0, itemLine);
        text = lines.join('\n');
      } else {
        text = `${text.trimEnd()}\n\n## ${phase}\n${itemLine}\n`;
      }
    } else {
      text = `${text.trimEnd()}\n${itemLine}\n`;
    }
    changed = true;
  }

  if (changed) {
    text = text.replace(/^> \*\*MRMAK-TODO:\*\*.*\r?\n\r?\n?/m, '');
    await writeFile(planFile, text.endsWith('\n') ? text : `${text}\n`, 'utf8');
    entity.updated = localDay();
    await saveJson(registryFile, registry);
  }

  const open = (text.match(/^\s*[-*] \[ \]/gm) || []).length;
  const done = (text.match(/^\s*[-*] \[[xX]\]/gm) || []).length;
  return { entityId: entity.id, changed, done, total: open + done, planPath: path.relative(repo, planFile).replace(/\\/g, '/') };
}
