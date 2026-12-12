import { readFile, stat } from 'node:fs/promises';
import path from 'node:path';
import { execFile } from 'node:child_process';
import { promisify } from 'node:util';
import { CARD_TYPE_KEYS } from './project-card.mjs';
import { realFile, saveJson, sleep } from './util.mjs';

const execute = promisify(execFile);
export const localDay = (date = new Date()) => `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')}`;
const brief = ({ id, title, description, status, category, created, updated, pinned, steps, chatGroup, cardType, places, placeGame, placeNumber, placeName }) => ({
  id, title, description, status, category, created, updated, pinned: !!pinned, chatGroup: chatGroup || null, cardType: cardType || 'game',
  ...(Array.isArray(places) && places.length ? { places } : {}),
  ...(placeGame ? { placeGame, placeNumber, placeName } : {}),
  steps: (steps || []).map(({ name, place, kind }, index) => ({ name, index, ...(place ? { place } : {}), ...(kind ? { kind } : {}) })),
});
const invalid = message => Object.assign(new Error(message), { status: 400 });
// One folder name, never a path or `..`.
const segment = value => typeof value === 'string' && /^[\w][\w.-]*$/.test(value) && !value.includes('..');

// Removes <script> and <style> blocks in one pass. A lazy regex up to the closing
// tag rescans the rest of the text for every unclosed opening tag, which lets a
// report stall the service. An unclosed block hides the rest, as it does in a browser.
export function stripCodeBlocks(text) {
  const opening = /<(script|style)\b/gi, closing = { script: /<\/script>/gi, style: /<\/style>/gi };
  let result = '', kept = 0, match;
  while ((match = opening.exec(text))) {
    const tagEnd = text.indexOf('>', opening.lastIndex);
    if (tagEnd < 0) break;
    const close = closing[match[1].toLowerCase()];
    close.lastIndex = tagEnd + 1;
    result += text.slice(kept, match.index) + ' ';
    if (!close.exec(text)) return result;
    kept = opening.lastIndex = close.lastIndex;
  }
  return result + text.slice(kept);
}

// UI requests can only change card metadata, never report paths or contents.
export function metadataPatch(value) {
  if (!value || typeof value !== 'object' || Array.isArray(value) || !Object.keys(value).length || Object.keys(value).some(key => !['status', 'category', 'pinned', 'chatGroup', 'cardType'].includes(key))) {
    throw invalid('Choose a status, category, pin, chat group or card type change.');
  }
  return value;
}

export class Workspace {
  constructor(repo, changed = () => {}) { this.repo = repo; this.file = path.join(repo, 'workspace', 'workspace.json'); this.changed = changed; this.writes = Promise.resolve(); }
  async registry() {
    const registry = JSON.parse(await readFile(this.file, 'utf8'));
    if (!Array.isArray(registry.entities)) throw new Error('Workspace registry is not ready.');
    return registry;
  }
  async list({ query = '', date, status } = {}) {
    const { entities } = await this.registry();
    const q = query.toLowerCase();
    return entities.filter(item => {
      if (date && item.created !== date && item.updated !== date) return false;
      if (status && item.status !== status) return false;
      if (!q) return true;
      const placeTokens = [
        ...(Array.isArray(item.places) ? item.places.flatMap(p => [`p${p.number}`, `place ${p.number}`, p.name || '', p.role || '']) : []),
        ...(Number.isInteger(item.placeNumber) ? [`p${item.placeNumber}`, `place ${item.placeNumber}`, item.placeName || '', item.placeGameName || ''] : []),
      ].join(' ');
      return `${item.id} ${item.title} ${item.description} ${placeTokens}`.toLowerCase().includes(q);
    }).map(brief);
  }
  async read(id, step = 0) {
    const entity = (await this.registry()).entities.find(item => item.id === id);
    if (!entity) throw new Error('Workspace card was not found.');
    const result = { ...brief(entity), text: '' };
    const selected = entity.steps?.[step];
    if (!selected) return result;
    const relative = path.join(entity.folder, selected.path.split('?')[0]);
    const { file } = await realFile(path.join(this.repo, 'workspace'), relative);
    if (!/\.(html?|md|txt)$/i.test(file) || (await stat(file)).size > 3 * 1024 * 1024) return { ...result, note: 'The card uses a visual or large report. Open it for the full content.' };
    const text = await readFile(file, 'utf8');
    result.text = stripCodeBlocks(text).replace(/<[^<>]*>/g, ' ').replace(/&nbsp;/g, ' ').replace(/&amp;/g, '&').replace(/\s+/g, ' ').trim().slice(0, 12000);
    return result;
  }
  async activity(date) {
    if (!/^\d{4}-\d{2}-\d{2}$/.test(date || '')) throw new Error('Use a date in YYYY-MM-DD format.');
    const registry = await this.registry();
    const { stdout = '' } = await execute('git', ['log', `--since=${date}T00:00:00`, `--until=${date}T23:59:59`, '--format=%s', '--name-only', '--max-count=45', '--', 'workspace'], { cwd: this.repo, windowsHide: true, maxBuffer: 128 * 1024 }).catch(() => ({}));
    const lines = stdout.split(/\r?\n/).filter(Boolean);
    const paths = lines.filter(line => line.startsWith('workspace/'));
    const cards = registry.entities.filter(item => item.created === date || item.updated === date || paths.some(file => file.startsWith(`workspace/${item.folder}/`))).map(brief);
    return { date, cards, commits: [...new Set(lines.filter(line => !line.startsWith('workspace/')))].slice(0, 15), basis: 'Workspace dates and recorded Git changes; not a complete record of unsaved work.' };
  }
  // The card a chat group belongs to, by its chatGroup link (names compare without case).
  async cardForGroup(group) {
    if (!group) return null;
    const { entities } = await this.registry().catch(() => ({ entities: [] }));
    return entities.find(item => typeof item.chatGroup === 'string' && item.chatGroup.toLowerCase() === group.toLowerCase()) || null;
  }
  // A renamed group keeps its card; a deleted group leaves it.
  relinkGroup(from, to) {
    return this.edit(registry => {
      const linked = registry.entities.filter(item => item.chatGroup && item.chatGroup.toLowerCase() === String(from).toLowerCase());
      for (const entity of linked) { if (to) entity.chatGroup = to; else delete entity.chatGroup; }
      return linked.length ? linked.map(brief) : null;
    });
  }
  update(id, patch) {
    if (patch.status !== undefined && !['active', 'done', 'archived'].includes(patch.status)) return Promise.reject(invalid('Use active, done or archived status.'));
    if (patch.pinned !== undefined && typeof patch.pinned !== 'boolean') return Promise.reject(invalid('Pinned must be true or false.'));
    if (patch.category !== undefined && (typeof patch.category !== 'string' || !/^[a-z0-9][a-z0-9-]{0,63}$/.test(patch.category))) return Promise.reject(invalid('Use a category with lowercase letters, numbers and hyphens.'));
    if (patch.cardType !== undefined && !CARD_TYPE_KEYS.includes(patch.cardType)) return Promise.reject(invalid(`Use one of these card types: ${CARD_TYPE_KEYS.join(', ')}.`));
    if (patch.chatGroup !== undefined && patch.chatGroup !== null && (typeof patch.chatGroup !== 'string' || !patch.chatGroup.trim() || patch.chatGroup.length > 60)) return Promise.reject(invalid('Choose a chat group.'));
    if (patch.status === undefined && patch.pinned === undefined && patch.category === undefined && patch.chatGroup === undefined && patch.cardType === undefined) return Promise.reject(invalid('Choose a status, category, pin, chat group or card type change.'));
    return this.edit(registry => {
      const entity = registry.entities.find(item => item.id === id);
      if (!entity) throw Object.assign(new Error('Workspace card was not found.'), { status: 404 });
      if (patch.status !== undefined) entity.status = patch.status;
      if (patch.pinned !== undefined) entity.pinned = patch.pinned;
      if (patch.category !== undefined) entity.category = patch.category;
      if (patch.cardType !== undefined) entity.cardType = patch.cardType;
      if (patch.chatGroup !== undefined) {
        // One group opens one card.
        const group = patch.chatGroup?.trim().replace(/\s+/g, ' ') || null;
        for (const other of registry.entities) if (other !== entity && group && other.chatGroup?.toLowerCase() === group.toLowerCase()) delete other.chatGroup;
        if (group) entity.chatGroup = group; else delete entity.chatGroup;
      }
      entity.updated = localDay();
      return brief(entity);
    });
  }
  // What deleting a card takes with it: its own folder (never one another card
  // shares) and the projects/<name> and assets/<name> folders named after its
  // id or its folder (without the date). The game a project's chats built often
  // has another name, so the projects/ and assets/ folders its group's chats
  // worked in go too (`chatFolders`), unless another card is named after one or
  // a chat outside the group works there (`otherChatFolders`).
  async deletionPlan(id, { chatFolders = [], otherChatFolders = [] } = {}) {
    const { entities } = await this.registry();
    const entity = entities.find(item => item.id === id);
    if (!entity) throw Object.assign(new Error('Workspace card was not found.'), { status: 404 });
    const own = segment(entity.folder) && !entities.some(other => other !== entity && other.folder === entity.folder) ? path.join('workspace', entity.folder) : null;
    const plain = folder => String(folder || '').replace(/^\d{4}-\d{2}-\d{2}[_-]/, '');
    const claimed = new Set(entities.filter(other => other !== entity).flatMap(other => [other.id, plain(other.folder)]).filter(Boolean).map(name => name.toLowerCase()));
    // The projects/<name> or assets/<name> folder a chat's working folder lies in.
    const projectOf = cwd => {
      if (typeof cwd !== 'string' || !path.isAbsolute(cwd)) return null;
      const [top, name] = path.relative(this.repo, path.resolve(cwd)).split(/[\\/]/);
      return ['projects', 'assets'].includes(top) && segment(name) ? name : null;
    };
    const busy = new Set(otherChatFolders.map(projectOf).filter(Boolean).map(name => name.toLowerCase()));
    const names = [...new Set([id, plain(entity.folder), ...chatFolders.map(projectOf)].filter(segment))];
    const candidates = [own];
    for (const name of names) {
      if (name !== id && (claimed.has(name.toLowerCase()) || busy.has(name.toLowerCase()))) continue;
      candidates.push(path.join('projects', name), path.join('assets', name));
    }
    const folders = [];
    for (const relative of new Set(candidates)) {
      if (relative && (await stat(path.join(this.repo, relative)).catch(() => null))?.isDirectory()) folders.push(relative);
    }
    return { ...brief(entity), folders };
  }
  remove(id) {
    return this.edit(registry => {
      const index = registry.entities.findIndex(item => item.id === id);
      if (index < 0) throw Object.assign(new Error('Workspace card was not found.'), { status: 404 });
      return brief(registry.entities.splice(index, 1)[0]);
    });
  }
  // Removes one tab of a card. Its file goes too unless another tab opens it.
  // `expected` is the tab's path, so a list another agent just changed is not cut at the wrong place.
  async removeStep(id, index, expected) {
    let file = null;
    const result = await this.edit(registry => {
      const entity = registry.entities.find(item => item.id === id);
      if (!entity) throw Object.assign(new Error('Workspace card was not found.'), { status: 404 });
      const step = entity.steps?.[index];
      if (!step || (expected !== undefined && step.path !== expected)) throw Object.assign(new Error('That tab changed or no longer exists. Reload and try again.'), { status: 409 });
      entity.steps.splice(index, 1);
      if (Number.isInteger(entity.defaultStep)) {
        if (entity.defaultStep === index || !entity.steps.length) delete entity.defaultStep;
        else if (entity.defaultStep > index) entity.defaultStep--;
      }
      const base = value => String(value).split(/[?#]/)[0];
      file = entity.steps.some(other => base(other.path) === base(step.path)) ? null : base(step.path);
      entity.updated = localDay();
      return brief(entity);
    });
    const folder = (await this.registry()).entities.find(item => item.id === id)?.folder;
    const target = file && folder ? await realFile(path.join(this.repo, 'workspace', folder), file).catch(() => null) : null;
    return { ...result, file: target?.info.isFile() ? target.file : null };
  }
  edit(change) {
    const operation = this.writes.catch(() => {}).then(async () => {
      for (let attempt = 0; attempt < 6; attempt++) {
        const source = await readFile(this.file, 'utf8');
        const registry = JSON.parse(source);
        const result = change(registry);
        if (result === null) return null;
        // Preserve other agents' latest registry changes instead of saving a stale snapshot.
        if (await readFile(this.file, 'utf8') !== source) continue;
        try { await saveJson(this.file, registry); }
        catch (error) {
          // Windows indexers/readers can briefly lock atomic replacements. Retry
          // from a fresh registry so another agent's edits are still retained.
          if (!['EPERM', 'EACCES', 'EBUSY'].includes(error.code) || attempt === 5) throw error;
          await sleep(40 * (attempt + 1));
          continue;
        }
        this.changed();
        return result;
      }
      throw new Error('Workspace is being updated by another task. Try the change again.');
    });
    // Closing waits for pending writes, never for their errors.
    this.writes = operation.catch(() => {});
    return operation;
  }
}
