import path from 'node:path';

/**
 * Parses a place shorthand or label into a 1-based place number.
 * Accepts: "p1", "P2", "p03", "place 1", "place2", "place-3", "tempat 2", "plc1", or plain integer "1".
 */
export function parsePlaceRef(input) {
  if (typeof input === 'number' && Number.isInteger(input) && input >= 1 && input <= 999) return input;
  const raw = String(input ?? '').trim();
  if (!raw) return null;
  if (/^\d{1,3}$/.test(raw)) {
    const n = Number(raw);
    return n >= 1 ? n : null;
  }
  const direct = /^(?:p|place|tempat|plc)[\s._-]*0*(\d{1,3})$/i.exec(raw);
  if (direct) {
    const n = Number(direct[1]);
    return n >= 1 ? n : null;
  }
  return null;
}

/**
 * Extracts a place number mentioned anywhere inside a natural-language command or query.
 * Examples: "buka p1", "lihat gdd p2", "kerjakan place 2", "p1 lantai 10", "gdd tempat 3".
 */
export function extractPlaceMention(text) {
  const value = String(text ?? '');
  const match = /(?:^|[\s/([{-])(?:p|place|tempat|plc)[\s._-]*0*(\d{1,3})(?=$|[\s.,;:!?)}\]-])/i.exec(value);
  if (!match) return null;
  const n = Number(match[1]);
  return n >= 1 && n <= 999 ? n : null;
}

/**
 * Extracts place number and human-readable place name from a filename or folder path.
 * Handles:
 *   "GDD_Place1_Lobby_Menara_Cakra.pdf" -> { number: 1, code: "p1", name: "Lobby Menara Cakra" }
 *   "place2_gameplay/01_backdrop.jpg"   -> { number: 2, code: "p2", name: "Gameplay" }
 *   "bgm_p1_lobby_menara_cakra.mp3"     -> { number: 1, code: "p1", name: "Lobby Menara Cakra" }
 *   "sfx_p2_panel_unlock.wav"           -> { number: 2, code: "p2", name: "Panel Unlock" }
 */
export function parsePlaceFromPath(filePath) {
  const normalized = String(filePath || '').replace(/\\/g, '/');
  const base = path.posix.basename(normalized).replace(/\.[^.]+$/, '');
  const dirs = path.posix.dirname(normalized).split('/').filter(d => d && d !== '.');

  const scanTokens = str => {
    const tokens = str.split(/[\s_.\-]+/).filter(Boolean);
    let number = null;
    const rest = [];
    for (let i = 0; i < tokens.length; i++) {
      const token = tokens[i];
      const joined = /^(?:place|tempat|plc|p)0*(\d{1,3})$/i.exec(token);
      if (joined && number === null) {
        const n = Number(joined[1]);
        if (n >= 1 && n <= 999) { number = n; continue; }
      }
      if (/^(?:place|tempat|plc)$/i.test(token) && /^\d{1,3}$/.test(tokens[i + 1] || '') && number === null) {
        const n = Number(tokens[i + 1]);
        if (n >= 1 && n <= 999) { number = n; i++; continue; }
      }
      if (/^(?:gdd|bgm|sfx|voice|voices|audio|img|image|images|pdf|pdfs)$/i.test(token)) continue;
      rest.push(token);
    }
    return { number, name: rest.join(' ').trim() };
  };

  const fromBase = scanTokens(base);
  if (fromBase.number !== null) {
    return { number: fromBase.number, code: `p${fromBase.number}`, name: fromBase.name };
  }
  for (let i = dirs.length - 1; i >= 0; i--) {
    const fromDir = scanTokens(dirs[i]);
    if (fromDir.number !== null) {
      return { number: fromDir.number, code: `p${fromDir.number}`, name: fromDir.name };
    }
  }
  return { number: null, code: null, name: fromBase.name };
}

/**
 * Returns the step index for a specific place's GDD inside a unified multi-place entity.
 */
export function findPlaceGddStepIndex(entity, placeNumber) {
  if (!entity || !Array.isArray(entity.steps)) return -1;
  const num = parsePlaceRef(placeNumber);
  if (!num) return -1;
  const place = (entity.places || []).find(item => item.number === num);
  if (place?.gddPath) {
    const exact = entity.steps.findIndex(step => String(step.path || '').split(/[?#]/)[0] === place.gddPath);
    if (exact >= 0) return exact;
  }
  const byMeta = entity.steps.findIndex(step => step.place === num && (step.kind === 'gdd' || /\bgdd\b/i.test(step.name || '')));
  if (byMeta >= 0) return byMeta;
  const anyForPlace = entity.steps.findIndex(step => step.place === num);
  return anyForPlace;
}

/**
 * Collects all places for an entity: either its embedded `entity.places`
 * or sibling legacy place cards sharing the same `placeGame`.
 */
export function collectEntityPlaces(entity, allEntities = []) {
  if (!entity) return [];
  if (Array.isArray(entity.places) && entity.places.length) {
    return [...entity.places]
      .filter(item => Number.isInteger(item?.number) && item.number >= 1)
      .sort((a, b) => a.number - b.number)
      .map(item => ({
        number: item.number,
        code: item.code || `p${item.number}`,
        name: item.name || `Place ${item.number}`,
        role: item.role || '',
        gddPath: item.gddPath || '',
        gddSource: item.gddSource || '',
        placeId: item.placeId || '',
        entityId: entity.id,
        mode: 'embedded',
      }));
  }
  if (entity.placeGame && Number.isInteger(entity.placeNumber)) {
    return (allEntities || [])
      .filter(item => item.placeGame === entity.placeGame && Number.isInteger(item.placeNumber))
      .sort((a, b) => a.placeNumber - b.placeNumber)
      .map(item => ({
        number: item.placeNumber,
        code: `p${item.placeNumber}`,
        name: item.placeName || `Place ${item.placeNumber}`,
        role: '',
        gddPath: (item.steps || []).find(s => /\bgdd\b/i.test(s.name || '') || /\.pdf$/i.test(s.path || ''))?.path || '',
        gddSource: item.gddSource || '',
        placeId: '',
        entityId: item.id,
        mode: 'sibling',
      }));
  }
  return [];
}

export function formatPlaceCode(number) {
  return `p${number}`;
}
