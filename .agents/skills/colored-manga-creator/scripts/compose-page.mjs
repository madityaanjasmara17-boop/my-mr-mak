#!/usr/bin/env node
// Compose one colored-manga page: panel grid, gutters, borders, speech bubbles
// and sound effects — then render it to a print-ready PNG.
//
//   node .agents/skills/colored-manga-creator/scripts/compose-page.mjs <spec.json> \
//     --out <page.png> [--html <page.html>] [--html-only] [--scale 0.5] [--dpi 300]
//
// The page is built as HTML and shot with Chromium, so lettering is wrapped by a
// real typesetter instead of a hand-rolled text engine. No extra dependency:
// @playwright/test already ships the browser driver. --html-only writes the page
// without a browser, for a machine that has none.
import { chromium } from '@playwright/test';
import { access, mkdir, readFile, rm, writeFile } from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { pathToFileURL } from 'node:url';

const PRESETS = {
  a4: { size: [2480, 3508], dpi: 300 },
  'a4-150': { size: [1240, 1754], dpi: 150 },
  webtoon: { size: [1080, 1920], dpi: 72 },
  square: { size: [2048, 2048], dpi: 300 },
};

const BUBBLE_STYLES = ['speech', 'shout', 'thought', 'whisper', 'narration'];
const PAGE_KEYS = ['size', 'dpi', 'background', 'reading', 'margin', 'gutter', 'border', 'borderColor', 'font', 'sfxFont'];
const PANEL_KEYS = ['src', 'span', 'focus', 'zoom', 'fit', 'background'];
const BUBBLE_KEYS = ['text', 'style', 'at', 'tail', 'align', 'size', 'fill', 'ink', 'line', 'rotate'];
const SFX_KEYS = ['text', 'at', 'size', 'color', 'ink', 'rotate', 'font'];

// Style defaults. `size` and `line` are fractions of the page width; `pad` is a
// fraction of the bubble box, kept away from the outline so no letter touches it.
const STYLE = {
  speech: { size: 0.0165, line: 0.0017, pad: [0.15, 0.17], align: 'center', weight: 600 },
  shout: { size: 0.0215, line: 0.0019, pad: [0.19, 0.2], align: 'center', weight: 800 },
  thought: { size: 0.0155, line: 0.0015, pad: [0.17, 0.19], align: 'center', weight: 500, italic: true },
  whisper: { size: 0.0145, line: 0.0015, pad: [0.15, 0.18], align: 'center', weight: 500, italic: true },
  narration: { size: 0.0148, line: 0.0012, pad: [0.055, 0.06], align: 'left', weight: 500 },
};

class SpecError extends Error {}

const round = value => Math.round(value);
const num = (value, fallback) => (typeof value === 'number' && Number.isFinite(value) ? value : fallback);
const esc = value => String(value).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);
const fraction = (value, label, errors) => {
  if (typeof value !== 'number' || !Number.isFinite(value)) { errors.push(`${label} must be a number between 0 and 1`); return 0; }
  if (value < 0 || value > 1) errors.push(`${label} must be between 0 and 1, got ${value}`);
  return value;
};

function checkKeys(object, allowed, label, errors) {
  for (const key of Object.keys(object)) {
    if (!allowed.includes(key)) errors.push(`${label} has an unknown key "${key}" (allowed: ${allowed.join(', ')})`);
  }
}

function readArgs(argv) {
  const files = [];
  const flags = {};
  for (let index = 0; index < argv.length; index++) {
    const item = argv[index];
    if (!item.startsWith('--')) { files.push(item); continue; }
    const name = item.slice(2);
    const next = argv[index + 1];
    if (next !== undefined && !next.startsWith('--')) { flags[name] = next; index++; }
    else flags[name] = true;
  }
  return { files, flags };
}

function loadSpec(raw, specPath) {
  const errors = [];
  if (!raw || typeof raw !== 'object') throw new SpecError(`${specPath}: the spec must be a JSON object`);
  checkKeys(raw, ['id', 'meta', 'page', 'rows', 'bubbles', 'sfx'], 'the spec', errors);
  const page = raw.page || {};
  checkKeys(page, PAGE_KEYS, 'page', errors);
  const presetName = typeof page.size === 'string' ? page.size : null;
  const preset = presetName ? PRESETS[presetName] : null;
  if (presetName && !preset) throw new SpecError(`page.size "${presetName}" is unknown. Use one of: ${Object.keys(PRESETS).join(', ')}, or [width, height].`);
  let [width, height] = preset ? preset.size : Array.isArray(page.size) ? page.size : [2480, 3508];
  if (!Number.isInteger(width) || !Number.isInteger(height) || width < 200 || height < 200 || width > 12000 || height > 12000) {
    throw new SpecError('page.size must be two integers between 200 and 12000, e.g. [2480, 3508]');
  }
  const dpi = num(page.dpi, preset ? preset.dpi : 300);
  const margin = num(page.margin, 0.03);
  const gutter = num(page.gutter, 0.011);
  const border = num(page.border, 0.0022);
  for (const [name, value] of Object.entries({ margin, gutter, border })) {
    if (value < 0 || value > 0.2) errors.push(`page.${name} must be between 0 and 0.2 (a fraction of the page width), got ${value}`);
  }
  const reading = page.reading === 'ltr' ? 'ltr' : 'rtl';
  const rows = Array.isArray(raw.rows) ? raw.rows : [];
  if (!Array.isArray(raw.rows)) errors.push('rows must be an array of rows (an empty array makes a page with no panels, such as a title page)');

  const panels = [];
  const content = {
    x: margin * width,
    y: margin * width,
    w: width - 2 * margin * width,
    h: height - 2 * margin * width,
  };
  const gutterPx = gutter * width;
  const weights = rows.map(row => num(row.height, 1));
  const weightSum = weights.reduce((sum, value) => sum + value, 0) || 1;
  const rowSpace = content.h - gutterPx * (rows.length - 1);
  if (rowSpace <= 0) errors.push('page.gutter leaves no room for the rows');

  rows.forEach((row, rowIndex) => {
    const label = `rows[${rowIndex}]`;
    if (!row || typeof row !== 'object') { errors.push(`${label} must be an object`); return; }
    checkKeys(row, ['height', 'panels'], label, errors);
    const list = Array.isArray(row.panels) ? row.panels : [];
    if (!list.length) { errors.push(`${label}.panels must be a non-empty array`); return; }
    if (weights[rowIndex] <= 0) errors.push(`${label}.height must be greater than zero`);
    const rowHeight = rowSpace * weights[rowIndex] / weightSum;
    const rowTop = content.y + rowSpace * weights.slice(0, rowIndex).reduce((sum, value) => sum + value, 0) / weightSum + gutterPx * rowIndex;
    const spans = list.map(panel => num(panel && panel.span, 1));
    const spanSum = spans.reduce((sum, value) => sum + value, 0) || 1;
    const panelSpace = content.w - gutterPx * (list.length - 1);
    let offset = 0;
    list.forEach((panel, panelIndex) => {
      const name = `${label}.panels[${panelIndex}]`;
      if (!panel || typeof panel !== 'object') { errors.push(`${name} must be an object`); return; }
      checkKeys(panel, PANEL_KEYS, name, errors);
      if (typeof panel.src !== 'string' || !panel.src) errors.push(`${name}.src must be a file path`);
      const panelWidth = panelSpace * spans[panelIndex] / spanSum;
      const left = reading === 'rtl' ? content.w - offset - panelWidth : offset;
      const focus = Array.isArray(panel.focus) ? panel.focus : [0.5, 0.5];
      if (panel.focus !== undefined && (!Array.isArray(panel.focus) || panel.focus.length !== 2 || panel.focus.some(value => typeof value !== 'number'))) {
        errors.push(`${name}.focus must be [x, y] with two numbers from 0 to 1`);
      }
      panels.push({
        index: panels.length + 1,
        src: path.resolve(path.dirname(specPath), String(panel.src || '')),
        left: content.x + left,
        top: rowTop,
        width: panelWidth,
        height: rowHeight,
        focus: [Math.min(1, Math.max(0, num(focus[0], 0.5))), Math.min(1, Math.max(0, num(focus[1], 0.5)))],
        zoom: Math.max(1, num(panel.zoom, 1)),
        fit: panel.fit === 'contain' ? 'contain' : 'cover',
        background: typeof panel.background === 'string' ? panel.background : '#101014',
      });
      offset += panelWidth + gutterPx;
    });
  });

  const bubbles = (Array.isArray(raw.bubbles) ? raw.bubbles : []).map((bubble, index) => {
    const name = `bubbles[${index}]`;
    if (!bubble || typeof bubble !== 'object') throw new SpecError(`${name} must be an object`);
    checkKeys(bubble, BUBBLE_KEYS, name, errors);
    const style = BUBBLE_STYLES.includes(bubble.style) ? bubble.style : 'speech';
    if (bubble.style !== undefined && !BUBBLE_STYLES.includes(bubble.style)) {
      errors.push(`${name}.style must be one of: ${BUBBLE_STYLES.join(', ')}`);
    }
    if (typeof bubble.text !== 'string' || !bubble.text.trim()) errors.push(`${name}.text must be a non-empty string`);
    if (!Array.isArray(bubble.at) || bubble.at.length !== 4) { errors.push(`${name}.at must be [x, y, width, height], each 0 to 1`); return null; }
    const at = bubble.at.map((value, part) => fraction(value, `${name}.at[${part}]`, errors));
    if (at[2] <= 0 || at[3] <= 0) errors.push(`${name}.at needs a width and a height greater than zero`);
    const tail = Array.isArray(bubble.tail) ? bubble.tail : null;
    if (tail && tail.length !== 2) errors.push(`${name}.tail must be [x, y]`);
    if (!tail && (style === 'speech' || style === 'shout')) errors.push(`${name}.tail is required for a ${style} balloon`);
    return {
      index: index + 1,
      text: String(bubble.text ?? ''),
      style,
      at,
      tail: tail ? [fraction(tail[0], `${name}.tail[0]`, errors), fraction(tail[1], `${name}.tail[1]`, errors)] : null,
      align: ['left', 'center'].includes(bubble.align) ? bubble.align : STYLE[style].align,
      size: Math.min(0.06, Math.max(0.004, num(bubble.size, STYLE[style].size))),
      fill: typeof bubble.fill === 'string' ? bubble.fill : '#ffffff',
      ink: typeof bubble.ink === 'string' ? bubble.ink : '#101010',
      line: Math.max(0, num(bubble.line, STYLE[style].line)),
      rotate: num(bubble.rotate, 0),
    };
  }).filter(Boolean);

  const sfx = (Array.isArray(raw.sfx) ? raw.sfx : []).map((item, index) => {
    const name = `sfx[${index}]`;
    if (!item || typeof item !== 'object') throw new SpecError(`${name} must be an object`);
    checkKeys(item, SFX_KEYS, name, errors);
    if (typeof item.text !== 'string' || !item.text.trim()) errors.push(`${name}.text must be a non-empty string`);
    if (!Array.isArray(item.at) || item.at.length !== 4) { errors.push(`${name}.at must be [x, y, width, height], each 0 to 1`); return null; }
    return {
      index: index + 1,
      text: String(item.text),
      at: item.at.map((value, part) => fraction(value, `${name}.at[${part}]`, errors)),
      size: Math.min(0.2, Math.max(0.01, num(item.size, 0.07))),
      color: typeof item.color === 'string' ? item.color : '#ffffff',
      ink: typeof item.ink === 'string' ? item.ink : '#101010',
      rotate: num(item.rotate, 0),
      font: typeof item.font === 'string' ? item.font : null,
    };
  }).filter(Boolean);

  for (const bubble of bubbles) {
    const [x, y, w, h] = bubble.at;
    if (x < 0 || y < 0 || x + w > 1.0001 || y + h > 1.0001) errors.push(`bubbles[${bubble.index - 1}] leaves the page`);
    if (bubble.tail && (bubble.tail[0] < 0 || bubble.tail[0] > 1 || bubble.tail[1] < 0 || bubble.tail[1] > 1)) errors.push(`bubbles[${bubble.index - 1}].tail leaves the page`);
  }
  for (let a = 0; a < bubbles.length; a++) {
    for (let b = a + 1; b < bubbles.length; b++) {
      const [ax, ay, aw, ah] = bubbles[a].at;
      const [bx, by, bw, bh] = bubbles[b].at;
      const overlapX = Math.min(ax + aw, bx + bw) - Math.max(ax, bx);
      const overlapY = Math.min(ay + ah, by + bh) - Math.max(ay, by);
      if (overlapX > 0.01 && overlapY > 0.01) errors.push(`bubbles ${a + 1} and ${b + 1} overlap; move one of them`);
    }
  }

  if (errors.length) throw new SpecError(`${specPath}: ${errors.length} problem${errors.length > 1 ? 's' : ''}:\n- ${errors.join('\n- ')}`);

  return {
    id: typeof raw.id === 'string' ? raw.id : path.basename(specPath, '.json'),
    meta: raw.meta && typeof raw.meta === 'object' ? raw.meta : {},
    page: {
      width, height, dpi, reading,
      background: typeof page.background === 'string' ? page.background : '#ffffff',
      border: border * width,
      borderColor: typeof page.borderColor === 'string' ? page.borderColor : '#111111',
      font: typeof page.font === 'string' ? path.resolve(path.dirname(specPath), page.font) : null,
      sfxFont: typeof page.sfxFont === 'string' ? path.resolve(path.dirname(specPath), page.sfxFont) : null,
    },
    panels, bubbles, sfx,
  };
}

// A polygon path from points, closed.
const polygonPath = points => `M ${points.map(([x, y]) => `${x.toFixed(2)} ${y.toFixed(2)}`).join(' L ')} Z`;

function ellipsePoints(cx, cy, rx, ry, steps = 180) {
  const points = [];
  const angles = [];
  for (let step = 0; step < steps; step++) {
    const angle = (step / steps) * Math.PI * 2;
    angles.push(angle);
    points.push([cx + rx * Math.cos(angle), cy + ry * Math.sin(angle)]);
  }
  return { points, angles };
}

function withTail(points, angles, apex, geometry, halfAngle) {
  if (!apex) return points;
  const { cx, cy, rx, ry } = geometry;
  // The tail meets the outline at the parametric angle that faces the apex.
  const centerAngle = Math.atan2((apex[1] - cy) / ry, (apex[0] - cx) / rx);
  const merged = [];
  let inserted = false;
  angles.forEach((angle, index) => {
    const distance = Math.abs(Math.atan2(Math.sin(angle - centerAngle), Math.cos(angle - centerAngle)));
    if (distance < halfAngle) {
      if (!inserted) { merged.push(apex); inserted = true; }
      return;
    }
    merged.push(points[index]);
  });
  if (!inserted) merged.push(apex);
  return merged;
}

function bubbleShape(bubble, width, height, stroke) {
  const inset = stroke / 2;
  const cx = width / 2;
  const cy = height / 2;
  const rx = Math.max(1, width / 2 - inset);
  const ry = Math.max(1, height / 2 - inset);
  // Tail point in this balloon's own pixel space.
  const tail = bubble.tail ? [(bubble.tail[0] - bubble.at[0]) / bubble.at[2] * width, (bubble.tail[1] - bubble.at[1]) / bubble.at[3] * height] : null;
  // A tail that ends inside the balloon has nothing to point at.
  const tailDepth = tail ? Math.hypot((tail[0] - cx) / rx, (tail[1] - cy) / ry) : 0;
  const usableTail = tail && tailDepth > 1.06 ? tail : null;

  if (bubble.style === 'narration') {
    const points = [[inset, inset], [width - inset, inset], [width - inset, height - inset], [inset, height - inset]];
    return { path: polygonPath(points), dash: null, trail: [] };
  }
  if (bubble.style === 'shout') {
    const steps = 40;
    const points = [];
    const angles = [];
    for (let step = 0; step < steps; step++) {
      const angle = (step / steps) * Math.PI * 2;
      const scale = step % 2 === 0 ? 1 : 0.8;
      angles.push(angle);
      points.push([cx + rx * scale * Math.cos(angle), cy + ry * scale * Math.sin(angle)]);
    }
    const merged = withTail(points, angles, usableTail, { cx, cy, rx, ry }, 0.42);
    return { path: polygonPath(merged), dash: null, trail: [] };
  }
  if (bubble.style === 'thought') {
    const steps = 160;
    const points = [];
    const angles = [];
    const bumps = 9;
    for (let step = 0; step < steps; step++) {
      const angle = (step / steps) * Math.PI * 2;
      const scale = 0.93 + 0.075 * Math.abs(Math.cos((bumps / 2) * angle));
      angles.push(angle);
      points.push([cx + rx * scale * Math.cos(angle), cy + ry * scale * Math.sin(angle)]);
    }
    const trail = [];
    if (tail) {
      for (let step = 1; step <= 3; step++) {
        const t = step / 4.2;
        const x = tail[0] + (cx - tail[0]) * t * 0.55;
        const y = tail[1] + (cy - tail[1]) * t * 0.55;
        trail.push({ x, y, r: Math.max(2, Math.min(width, height) * (0.055 - step * 0.011)) });
      }
    }
    return { path: polygonPath(points), dash: null, trail };
  }
  // speech and whisper share the ellipse outline; whisper is dashed.
  const { points, angles } = ellipsePoints(cx, cy, rx, ry);
  const merged = withTail(points, angles, usableTail, { cx, cy, rx, ry }, 0.3);
  return {
    path: polygonPath(merged),
    dash: bubble.style === 'whisper' ? `${Math.max(4, stroke * 3)} ${Math.max(4, stroke * 2.4)}` : null,
    trail: [],
  };
}

function bubbleMarkup(bubble, page) {
  const { width: pageWidth, height: pageHeight } = page;
  const x = bubble.at[0] * pageWidth;
  const y = bubble.at[1] * pageHeight;
  const width = bubble.at[2] * pageWidth;
  const height = bubble.at[3] * pageHeight;
  const stroke = bubble.line * pageWidth;
  const style = STYLE[bubble.style];
  const shape = bubbleShape(bubble, width, height, stroke);
  const padX = style.pad[0] * width;
  const padY = style.pad[1] * height;
  const fontSize = bubble.size * pageWidth;
  const fontFamily = page.font ? 'MangaPage' : "'Segoe UI', 'Helvetica Neue', Arial, 'Noto Sans', sans-serif";
  const rotation = bubble.rotate ? `transform:rotate(${bubble.rotate}deg);transform-origin:50% 50%;` : '';
  const trail = shape.trail.map(part => `<circle cx="${part.x.toFixed(2)}" cy="${part.y.toFixed(2)}" r="${part.r.toFixed(2)}" fill="${bubble.fill}" stroke="${bubble.ink}" stroke-width="${stroke.toFixed(2)}"/>`).join('');
  return `<div class="bubble" data-bubble="${bubble.index}" style="left:${x.toFixed(2)}px;top:${y.toFixed(2)}px;width:${width.toFixed(2)}px;height:${height.toFixed(2)}px;${rotation}">
  <svg class="shape" width="${width.toFixed(2)}" height="${height.toFixed(2)}" viewBox="0 0 ${width.toFixed(2)} ${height.toFixed(2)}" xmlns="http://www.w3.org/2000/svg">
    ${trail}
    <path d="${shape.path}" fill="${bubble.fill}" stroke="${bubble.ink}" stroke-width="${stroke.toFixed(2)}" stroke-linejoin="round"${shape.dash ? ` stroke-dasharray="${shape.dash}"` : ''}/>
  </svg>
  <div class="text" data-text="${bubble.index}" style="left:${padX.toFixed(2)}px;top:${padY.toFixed(2)}px;width:${(width - padX * 2).toFixed(2)}px;height:${(height - padY * 2).toFixed(2)}px;color:${bubble.ink};text-align:${bubble.align};">
    <span class="label" style="font-size:${fontSize.toFixed(2)}px;font-weight:${style.weight};font-family:${fontFamily};${style.italic ? 'font-style:italic;' : ''}${bubble.align === 'left' ? 'width:100%;' : ''}">${esc(bubble.text).replace(/\n/g, '<br>')}</span>
  </div>
</div>`;
}

function sfxMarkup(item, page) {
  const { width: pageWidth, height: pageHeight } = page;
  const x = item.at[0] * pageWidth;
  const y = item.at[1] * pageHeight;
  const width = item.at[2] * pageWidth;
  const height = item.at[3] * pageHeight;
  const fontSize = item.size * pageWidth;
  const stroke = Math.max(1.5, fontSize * 0.055);
  const fontFamily = item.font || (page.sfxFont ? 'MangaSfx' : "'Arial Black', 'Segoe UI Black', Impact, system-ui, sans-serif");
  const rotation = item.rotate ? `transform:rotate(${item.rotate}deg);transform-origin:50% 50%;` : '';
  return `<div class="sfx-block" data-sfx="${item.index}" style="left:${x.toFixed(2)}px;top:${y.toFixed(2)}px;width:${width.toFixed(2)}px;height:${height.toFixed(2)}px;${rotation}">
  <svg class="sfx" width="${width.toFixed(2)}" height="${height.toFixed(2)}" viewBox="0 0 ${width.toFixed(2)} ${height.toFixed(2)}" xmlns="http://www.w3.org/2000/svg" data-font-size="${fontSize.toFixed(2)}">
    <text x="50%" y="52%" text-anchor="middle" dominant-baseline="middle" font-family="${esc(fontFamily)}" font-weight="900" font-size="${fontSize.toFixed(2)}" fill="${item.color}" stroke="${item.ink}" stroke-width="${stroke.toFixed(2)}" stroke-linejoin="round" paint-order="stroke fill">${esc(item.text)}</text>
  </svg>
</div>`;
}

function pageHtml(spec, options) {
  const { page } = spec;
  const scale = options.scale;
  const border = page.border;
  const panelMarkup = spec.panels.map(panel => {
    const frame = border ? `border:${border.toFixed(2)}px solid ${page.borderColor};` : '';
    const origin = `${(panel.focus[0] * 100).toFixed(1)}% ${(panel.focus[1] * 100).toFixed(1)}%`;
    const transform = panel.zoom !== 1 ? `transform:scale(${panel.zoom});transform-origin:${origin};` : '';
    return `<div class="panel" style="left:${panel.left.toFixed(2)}px;top:${panel.top.toFixed(2)}px;width:${panel.width.toFixed(2)}px;height:${panel.height.toFixed(2)}px;${frame}">
  <img alt="" src="${pathToFileURL(panel.src).href}" style="object-fit:${panel.fit};object-position:${(panel.focus[0] * 100).toFixed(1)}% ${(panel.focus[1] * 100).toFixed(1)}%;background:${panel.background};${transform}">
</div>`;
  }).join('\n');

  const fontFace = [
    page.fontData ? `@font-face{font-family:'MangaPage';src:url('${page.fontData}');}` : '',
    page.sfxFontData ? `@font-face{font-family:'MangaSfx';src:url('${page.sfxFontData}');}` : '',
  ].join('\n');

  const title = [spec.meta.title, spec.meta.chapter, spec.meta.page ? `page ${spec.meta.page}` : ''].filter(Boolean).join(' · ') || spec.id;
  return `<!doctype html>
<html lang="und">
<head>
<meta charset="utf-8">
<title>${esc(title)}</title>
<style>
${fontFace}
*{box-sizing:border-box}
html,body{margin:0;padding:0;background:${page.background}}
#page{position:relative;width:${page.width}px;height:${page.height}px;background:${page.background};overflow:hidden;transform:scale(${scale});transform-origin:0 0}
.panel{position:absolute;overflow:hidden}
.panel img{position:absolute;inset:0;width:100%;height:100%;display:block}
.bubble,.sfx-block{position:absolute}
.shape,.sfx{position:absolute;inset:0;display:block;overflow:visible}
.text{position:absolute;display:flex;align-items:center;justify-content:center;overflow:hidden}
.text .label{display:block;line-height:1.13;letter-spacing:0;text-wrap:balance;max-width:100%}
</style>
</head>
<body>
<div id="page">
${panelMarkup}
${spec.bubbles.map(bubble => bubbleMarkup(bubble, page)).join('\n')}
${spec.sfx.map(item => sfxMarkup(item, page)).join('\n')}
</div>
</body>
</html>`;
}

async function launchRenderer() {
  const attempts = [
    ['bundled Chromium', () => chromium.launch({ headless: true })],
    ['Microsoft Edge', () => chromium.launch({ headless: true, channel: 'msedge' })],
    ['Google Chrome', () => chromium.launch({ headless: true, channel: 'chrome' })],
  ];
  const failures = [];
  for (const [name, launch] of attempts) {
    try { return await launch(); } catch (error) { failures.push(`${name}: ${String(error.message).split('\n')[0]}`); }
  }
  throw new Error(`No browser available to render with.\n${failures.join('\n')}\nInstall one with: npx playwright install chromium`);
}

const CRC_TABLE = (() => {
  const table = new Int32Array(256);
  for (let index = 0; index < 256; index++) {
    let value = index;
    for (let bit = 0; bit < 8; bit++) value = value & 1 ? 0xedb88320 ^ (value >>> 1) : value >>> 1;
    table[index] = value;
  }
  return table;
})();

function crc32(buffer) {
  let crc = -1;
  for (const byte of buffer) crc = (crc >>> 8) ^ CRC_TABLE[(crc ^ byte) & 0xff];
  return (crc ^ -1) >>> 0;
}

// Playwright screenshots carry no physical size. Write a pHYs chunk so the PNG
// prints at the DPI the page was drawn for.
function stampDpi(png, dpi) {
  const signature = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);
  if (png.length < 8 || !png.subarray(0, 8).equals(signature)) return png;
  const chunks = [];
  let offset = 8;
  while (offset + 8 <= png.length) {
    const length = png.readUInt32BE(offset);
    const type = png.toString('ascii', offset + 4, offset + 8);
    chunks.push({ type, data: png.subarray(offset + 8, offset + 8 + length) });
    offset += 12 + length;
  }
  const pixelsPerMeter = Math.round(dpi / 0.0254);
  const phys = Buffer.alloc(9);
  phys.writeUInt32BE(pixelsPerMeter, 0);
  phys.writeUInt32BE(pixelsPerMeter, 4);
  phys[8] = 1;
  const output = [signature];
  for (const chunk of chunks) {
    if (chunk.type === 'pHYs') continue;
    const body = Buffer.concat([Buffer.from(chunk.type, 'ascii'), chunk.data]);
    const length = Buffer.alloc(4);
    length.writeUInt32BE(chunk.data.length, 0);
    const crc = Buffer.alloc(4);
    crc.writeUInt32BE(crc32(body), 0);
    output.push(length, body, crc);
    if (chunk.type === 'IHDR') {
      const physBody = Buffer.concat([Buffer.from('pHYs', 'ascii'), phys]);
      const physLength = Buffer.alloc(4);
      physLength.writeUInt32BE(phys.length, 0);
      const physCrc = Buffer.alloc(4);
      physCrc.writeUInt32BE(crc32(physBody), 0);
      output.push(physLength, physBody, physCrc);
    }
  }
  return Buffer.concat(output);
}

async function composeOne(specPath, flags) {
  // Windows editors and PowerShell write a UTF-8 BOM; JSON.parse rejects it.
  const source = (await readFile(specPath, 'utf8')).replace(/^\uFEFF/, '');
  let raw;
  try {
    raw = JSON.parse(source);
  } catch (error) {
    throw new SpecError(`${specPath}: not valid JSON (${error.message})`);
  }
  const spec = loadSpec(raw, specPath);
  const missing = [];
  for (const panel of spec.panels) await access(panel.src).catch(() => missing.push(panel.src));
  if (missing.length) throw new SpecError(`${specPath}: these panel images do not exist:\n- ${missing.join('\n- ')}`);
  const scale = Math.min(1, Math.max(0.05, num(Number(flags.scale), 1)));
  // A local font file is embedded as a data URL: Chromium refuses file:// font
  // loads on an opaque file:// origin.
  for (const [key, dataKey] of [['font', 'fontData'], ['sfxFont', 'sfxFontData']]) {
    if (!spec.page[key]) continue;
    const bytes = await readFile(spec.page[key]);
    const type = path.extname(spec.page[key]).toLowerCase() === '.otf' ? 'font/otf' : 'font/ttf';
    spec.page[dataKey] = `data:${type};base64,${bytes.toString('base64')}`;
  }
  const html = pageHtml(spec, { scale });

  const outPath = flags.out
    ? path.resolve(String(flags.out))
    : path.resolve(path.dirname(specPath), '..', 'pages', `${spec.id}.png`);
  const htmlPath = flags.html ? path.resolve(String(flags.html)) : path.join(os.tmpdir(), `manga-${process.pid}-${spec.id}.html`);
  await mkdir(path.dirname(outPath), { recursive: true });
  await mkdir(path.dirname(htmlPath), { recursive: true });
  await writeFile(htmlPath, html);
  const report = { id: spec.id, spec: specPath, html: htmlPath, out: null, panels: spec.panels.length, bubbles: spec.bubbles.length, sfx: spec.sfx.length, warnings: [] };

  if (flags['html-only']) {
    console.log(JSON.stringify(report, null, 2));
    return report;
  }

  const browser = await launchRenderer();
  try {
    const pixelWidth = round(spec.page.width * scale);
    const pixelHeight = round(spec.page.height * scale);
    const context = await browser.newContext({ viewport: { width: pixelWidth, height: pixelHeight }, deviceScaleFactor: 1 });
    const page = await context.newPage();
    await page.goto(pathToFileURL(htmlPath).href, { waitUntil: 'load' });
    await page.evaluate(() => document.fonts.ready.then(() => true));
    const failures = await page.evaluate(() => {
      const broken = [];
      for (const image of document.images) if (!image.complete || image.naturalWidth === 0) broken.push(image.getAttribute('src'));
      return broken;
    });
    if (failures.length) throw new SpecError(`these panel images did not load:\n- ${failures.join('\n- ')}`);

    const fit = await page.evaluate(() => {
      const results = [];
      for (const box of document.querySelectorAll('.text')) {
        const label = box.querySelector('.label');
        const base = parseFloat(getComputedStyle(label).fontSize);
        let size = base;
        let steps = 0;
        const over = () => label.scrollHeight > box.clientHeight + 1 || label.scrollWidth > box.clientWidth + 1;
        while (over() && size > base * 0.5 && steps++ < 80) size *= 0.96;
        if (size !== base) label.style.fontSize = `${size}px`;
        results.push({ id: Number(box.dataset.text), base: Math.round(base), fitted: Math.round(size), overflow: over() });
      }
      for (const svg of document.querySelectorAll('.sfx')) {
        const text = svg.querySelector('text');
        const width = svg.viewBox.baseVal.width;
        const height = svg.viewBox.baseVal.height;
        const base = parseFloat(svg.dataset.fontSize);
        let size = base;
        let steps = 0;
        const over = () => {
          const box = text.getBBox();
          return box.width > width * 0.99 || box.height > height * 0.99;
        };
        while (over() && size > base * 0.35 && steps++ < 80) {
          size *= 0.94;
          text.setAttribute('font-size', `${size}`);
          text.setAttribute('stroke-width', `${Math.max(1.5, size * 0.055)}`);
        }
        results.push({ id: Number(svg.parentElement.dataset.sfx), sfx: true, base: Math.round(base), fitted: Math.round(size), overflow: over() });
      }
      return results;
    });

    for (const item of fit) {
      if (item.overflow) {
        const kind = item.sfx ? 'SFX' : 'balloon';
        report.warnings.push(`${kind} ${item.id} still overflows at the smallest size; shorten the text or enlarge its box`);
      } else if (item.fitted < item.base * 0.75) {
        const kind = item.sfx ? 'SFX' : 'balloon';
        report.warnings.push(`${kind} ${item.id} shrank from ${item.base}px to ${item.fitted}px to fit; widen the box for a better look`);
      }
    }

    const raw = await page.screenshot({ type: 'png', clip: { x: 0, y: 0, width: pixelWidth, height: pixelHeight } });
    const dpi = Math.max(1, Math.round(num(Number(flags.dpi), spec.page.dpi) * scale));
    await writeFile(outPath, stampDpi(raw, dpi));
    await context.close();
    report.out = outPath;
    report.size = [pixelWidth, pixelHeight];
    report.dpi = dpi;
  } finally {
    await browser.close();
    if (!flags.html) await rm(htmlPath, { force: true });
  }

  for (const warning of report.warnings) console.error(`warning: ${warning}`);
  console.log(`${path.relative(process.cwd(), outPath)}  ${report.size[0]}x${report.size[1]}  ${report.dpi}dpi  ${report.panels} panels, ${report.bubbles} balloons, ${report.sfx} sfx`);
  return report;
}

const { files, flags } = readArgs(process.argv.slice(2));
if (!files.length) {
  console.error('usage: node compose-page.mjs <page.json> [more.json…] [--out page.png] [--html page.html] [--html-only] [--scale 0.5] [--dpi 300]');
  process.exit(1);
}
try {
  const single = files.length === 1;
  for (const file of files) await composeOne(path.resolve(file), single ? flags : { ...flags, out: undefined, html: undefined });
} catch (error) {
  console.error(error instanceof SpecError ? error.message : error.stack || error.message);
  process.exit(1);
}
