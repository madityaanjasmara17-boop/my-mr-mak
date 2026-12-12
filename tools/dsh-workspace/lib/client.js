// Mr. Mak Workspace for DeepSeek Harness, browser half.
//
// A "Workspace" page in the dsh sidebar: the project board of deepseek projek,
// the way Mr. Mak shows it. It reads workspace/workspace.json, lists every card
// with its progress (the ticked boxes of its execution plan), and previews each
// step (GDD, visuals, execution log, map blueprint, execution plan):
//   - HTML reports in a sandboxed frame, with their stylesheets, images and
//     videos read from disk and inlined, so they look as they do in Mr. Mak;
//   - Markdown rendered here, images included;
//   - images directly; anything else in dsh's own preview on the right.
// "Lanjutkan di sesi baru" starts a session in deepseek projek with a prompt
// that points DeepSeek Harness at the project's plan and log.
//
// Files are read through dsh's workspace-files remote with any open session as
// the authorizing session (reads take absolute paths). The project folder is
// filled in by scripts/dsh.mjs when the plugin is installed.
window.__ModuleLoader__.load({
  id: 'mrmak-dsh-workspace',
  factory: (require) => {
    const React = require('react');
    const h = React.createElement;
    const { useCallback, useEffect, useMemo, useRef, useState, useSyncExternalStore } = React;

    const PROJECT = '__MRMAK_PROJECT__'.replace(/\\/g, '/');
    const PANEL_ID = 'mrmak-workspace';
    const UI_KEY = 'mrmak.workspace.ui.v1';
    let ctxRef = null;

    // ── paths ───────────────────────────────────────────────────────────────
    const join = (...parts) => normalize(parts.filter(Boolean).join('/'));
    function normalize(value) {
      const drive = /^[A-Za-z]:/.exec(value)?.[0] || '';
      const rest = value.slice(drive.length).replace(/\\/g, '/');
      const out = [];
      for (const part of rest.split('/')) {
        if (!part || part === '.') continue;
        if (part === '..') out.pop(); else out.push(part);
      }
      return `${drive}/${out.join('/')}`;
    }
    const dirname = (file) => file.replace(/\/[^/]*$/, '');
    const extOf = (file) => (/\.([a-z0-9]+)$/i.exec(file)?.[1] || '').toLowerCase();
    const isRelative = (url) => !!url && !/^(?:[a-z][a-z0-9+.-]*:|\/\/|#|\/)/i.test(url.trim());
    function resolveAgainst(file, url) {
      let clean = url.trim().replace(/[?#].*$/, '');
      try { clean = decodeURIComponent(clean); } catch { /* Keep as written. */ }
      return join(dirname(file), clean);
    }
    const MIME = { css: 'text/css', js: 'text/javascript', mjs: 'text/javascript', png: 'image/png', jpg: 'image/jpeg', jpeg: 'image/jpeg', gif: 'image/gif', webp: 'image/webp', svg: 'image/svg+xml', ico: 'image/x-icon', bmp: 'image/bmp', avif: 'image/avif', mp4: 'video/mp4', webm: 'video/webm', mov: 'video/quicktime', mp3: 'audio/mpeg', wav: 'audio/wav', ogg: 'audio/ogg', woff: 'font/woff', woff2: 'font/woff2', ttf: 'font/ttf', otf: 'font/otf', json: 'application/json', pdf: 'application/pdf', html: 'text/html', htm: 'text/html' };
    const IMAGE = new Set(['png', 'jpg', 'jpeg', 'gif', 'webp', 'svg', 'bmp', 'avif', 'ico']);

    // ── session and file reads ──────────────────────────────────────────────
    function files() {
      const service = ctxRef.remote.namespaces.get('workspaceFiles')?.service;
      if (!service) throw new Error('Layanan file dsh belum siap. Muat ulang halaman.');
      return service;
    }
    const sameRoot = (value) => normalize(value || '').toLowerCase() === normalize(PROJECT).toLowerCase();
    function workspaceItems() {
      try { return ctxRef.workspaces.model.getSnapshot().items || []; } catch { return []; }
    }
    function projectWorkspace() { return workspaceItems().find((item) => sameRoot(item.path)) || null; }
    function readerSession() {
      const own = projectWorkspace();
      if (own?.sessionIds?.length) return own.sessionIds[0];
      try { const selected = ctxRef.uiWorkspace.selection.getSnapshot()?.sessionId; if (selected) return selected; } catch { /* No selection yet. */ }
      for (const item of workspaceItems()) if (item.sessionIds?.length) return item.sessionIds[0];
      return null;
    }
    function unwrap(result) {
      if (result && typeof result === 'object' && 'ok' in result) {
        if (result.ok) return result.value;
        const error = new Error(result.error?.message || result.error?.code || 'File tidak bisa dibaca');
        error.code = result.error?.code;
        throw error;
      }
      return result;
    }
    function needSession() {
      const session = readerSession();
      if (!session) { const error = new Error('no-session'); error.code = 'no-session'; throw error; }
      return session;
    }
    async function readText(file) {
      const session = needSession();
      let text = '', offset = 1;
      for (let page = 0; page < 40; page++) {
        const value = unwrap(await files().read(session, file, { offset }));
        text += (text && value.text !== undefined ? '\n' : '') + (value.text || '');
        if (value.eof || !value.lines) break;
        offset += value.lines;
      }
      return text;
    }
    async function readBytes(file) {
      return unwrap(await files().readBytes(needSession(), file, {})).data;
    }

    // ── HTML reports: inline relative assets so they render like Mr. Mak ────
    // The report frame is sandboxed with its own opaque origin, which may not
    // load this page's blob: URLs, so the report's own files go in as data: URLs.
    // Markdown images in this page keep using blob: URLs (revoked on change).
    const toDataUrl = (blob) => new Promise((resolve, reject) => {
      const reader = new FileReader();
      reader.onload = () => resolve(reader.result);
      reader.onerror = () => reject(reader.error);
      reader.readAsDataURL(blob);
    });
    async function assetUrl(file, cache, revoke, { inline: asData = false } = {}) {
      if (cache.has(file)) return cache.get(file);
      const job = (async () => {
        let data = await readBytes(file);
        const ext = extOf(file);
        if (ext === 'css') data = new TextEncoder().encode(await rewriteCss(new TextDecoder().decode(data), file, cache, revoke, asData));
        const blob = new Blob([data], { type: MIME[ext] || 'application/octet-stream' });
        if (asData) return toDataUrl(blob);
        const url = URL.createObjectURL(blob);
        revoke.push(url);
        return url;
      })().catch(() => null);
      cache.set(file, job);
      return job;
    }
    async function rewriteCss(css, file, cache, revoke, asData = true) {
      const found = [...css.matchAll(/url\(\s*(['"]?)([^'")]+)\1\s*\)/g)].filter((match) => isRelative(match[2]));
      const urls = await Promise.all(found.map((match) => assetUrl(resolveAgainst(file, match[2]), cache, revoke, { inline: asData })));
      let index = 0;
      return css.replace(/url\(\s*(['"]?)([^'")]+)\1\s*\)/g, (whole, quote, url) => {
        if (!isRelative(url)) return whole;
        const next = urls[index++];
        return next ? `url("${next}")` : whole;
      });
    }
    async function buildHtml(file) {
      const revoke = [], cache = new Map();
      const doc = new DOMParser().parseFromString(new TextDecoder().decode(await readBytes(file)), 'text/html');
      const jobs = [];
      for (const element of doc.querySelectorAll('[src], link[href], [poster], image[href]')) {
        for (const attr of ['src', 'href', 'poster']) {
          const value = element.getAttribute(attr);
          if (!value || !isRelative(value)) continue;
          if (attr === 'href' && element.tagName === 'LINK' && !/stylesheet|icon|preload/i.test(element.getAttribute('rel') || '')) continue;
          if (attr === 'href' && !['LINK', 'image'].includes(element.tagName)) continue;
          jobs.push(assetUrl(resolveAgainst(file, value), cache, revoke, { inline: true }).then((url) => { if (url) element.setAttribute(attr, url); }));
        }
      }
      for (const style of doc.querySelectorAll('style')) jobs.push(rewriteCss(style.textContent || '', file, cache, revoke, true).then((css) => { style.textContent = css; }));
      for (const element of doc.querySelectorAll('[style*="url("]')) jobs.push(rewriteCss(element.getAttribute('style'), file, cache, revoke, true).then((css) => element.setAttribute('style', css)));
      await Promise.all(jobs);
      for (const anchor of doc.querySelectorAll('a[href]')) if (!isRelative(anchor.getAttribute('href'))) anchor.setAttribute('target', '_blank');
      const html = `<!doctype html>\n${doc.documentElement.outerHTML}`;
      const url = URL.createObjectURL(new Blob([html], { type: 'text/html' }));
      revoke.push(url);
      return { url, revoke };
    }

    // ── Markdown ────────────────────────────────────────────────────────────
    const escapeHtml = (value) => value.replace(/[&<>"']/g, (char) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[char]));
    function inline(text) {
      const codes = [];
      let out = escapeHtml(text).replace(/`([^`]+)`/g, (whole, code) => { codes.push(code); return `\u0000${codes.length - 1}\u0000`; });
      out = out
        .replace(/!\[([^\]]*)\]\(([^)\s]+)(?:\s+&quot;[^&]*&quot;)?\)/g, (whole, alt, src) => `<img alt="${alt}" data-src="${src}">`)
        .replace(/\[([^\]]+)\]\(([^)\s]+)\)/g, (whole, label, href) => /^https?:/i.test(href) ? `<a href="${href}" target="_blank" rel="noreferrer">${label}</a>` : `<a data-href="${href}">${label}</a>`)
        .replace(/\*\*([^*]+)\*\*/g, '<strong>$1</strong>')
        .replace(/(^|[^*])\*([^*\s][^*]*)\*/g, '$1<em>$2</em>')
        .replace(/(^|\W)_([^_\s][^_]*)_(?=\W|$)/g, '$1<em>$2</em>');
      return out.replace(/\u0000(\d+)\u0000/g, (whole, index) => `<code>${codes[Number(index)]}</code>`);
    }
    function markdown(source) {
      const lines = source.replace(/\r\n?/g, '\n').split('\n');
      const out = [];
      let index = 0;
      if (lines[0] === '---') { const end = lines.indexOf('---', 1); if (end > 0) index = end + 1; }
      const isTable = (line) => /^\s*\|.*\|\s*$/.test(line);
      while (index < lines.length) {
        const line = lines[index];
        if (/^\s*$/.test(line)) { index++; continue; }
        const fence = /^\s*(```|~~~)(.*)$/.exec(line);
        if (fence) {
          const body = [];
          index++;
          while (index < lines.length && !lines[index].trim().startsWith(fence[1])) body.push(lines[index++]);
          index++;
          out.push(`<pre><code>${escapeHtml(body.join('\n'))}</code></pre>`);
          continue;
        }
        const heading = /^(#{1,6})\s+(.*)$/.exec(line);
        if (heading) { out.push(`<h${heading[1].length}>${inline(heading[2].replace(/\s+#+\s*$/, ''))}</h${heading[1].length}>`); index++; continue; }
        if (/^\s*([-*_])\s*(\1\s*){2,}$/.test(line)) { out.push('<hr>'); index++; continue; }
        if (isTable(line) && isTable(lines[index + 1] || '') && /^[\s|:-]+$/.test(lines[index + 1])) {
          const cells = (row) => row.trim().replace(/^\||\|$/g, '').split('|').map((cell) => cell.trim());
          const head = cells(line);
          index += 2;
          const rows = [];
          while (index < lines.length && isTable(lines[index])) rows.push(cells(lines[index++]));
          out.push(`<div class="mws-table"><table><thead><tr>${head.map((cell) => `<th>${inline(cell)}</th>`).join('')}</tr></thead><tbody>${rows.map((row) => `<tr>${row.map((cell) => `<td>${inline(cell)}</td>`).join('')}</tr>`).join('')}</tbody></table></div>`);
          continue;
        }
        if (/^\s*>/.test(line)) {
          const body = [];
          while (index < lines.length && /^\s*>/.test(lines[index])) body.push(lines[index++].replace(/^\s*>\s?/, ''));
          out.push(`<blockquote>${markdown(body.join('\n'))}</blockquote>`);
          continue;
        }
        const listItem = /^(\s*)([-*+]|\d+[.)])\s+(.*)$/;
        if (listItem.test(line)) {
          const ordered = /\d/.test(listItem.exec(line)[2]);
          const items = [];
          while (index < lines.length && (listItem.test(lines[index]) || (/^\s{2,}\S/.test(lines[index]) && items.length))) {
            const match = listItem.exec(lines[index]);
            if (match) items.push({ depth: Math.floor(match[1].replace(/\t/g, '  ').length / 2), text: match[3] });
            else items[items.length - 1].text += ` ${lines[index].trim()}`;
            index++;
          }
          out.push(`<${ordered ? 'ol' : 'ul'}>${items.map((item) => {
            const task = /^\[( |x|X)\]\s+(.*)$/.exec(item.text);
            const body = task ? `<span class="mws-task" data-done="${task[1] !== ' '}">${task[1] !== ' ' ? '✓' : ''}</span><span>${inline(task[2])}</span>` : inline(item.text);
            return `<li${task ? ' class="mws-task-item"' : ''} style="margin-left:${item.depth * 18}px">${body}</li>`;
          }).join('')}</${ordered ? 'ol' : 'ul'}>`);
          continue;
        }
        const paragraph = [];
        while (index < lines.length && !/^\s*$/.test(lines[index]) && !/^(#{1,6}\s|\s*```|\s*>|\s*([-*+]|\d+[.)])\s+)/.test(lines[index]) && !(isTable(lines[index]) && isTable(lines[index + 1] || ''))) paragraph.push(lines[index++]);
        out.push(`<p>${inline(paragraph.join(' '))}</p>`);
      }
      return out.join('\n');
    }

    // ── progress from the execution plan's checkboxes ──────────────────────
    function progressOf(text) {
      const done = (text.match(/^\s*[-*+]\s+\[[xX]\]/gm) || []).length;
      const open = (text.match(/^\s*[-*+]\s+\[ \]/gm) || []).length;
      return { done, total: done + open };
    }

    // ── small shared store for the page's UI choices ────────────────────────
    let ui = (() => { try { return { filter: 'active', selected: null, step: 0, ...JSON.parse(localStorage.getItem(UI_KEY) || '{}') }; } catch { return { filter: 'active', selected: null, step: 0 }; } })();
    const uiListeners = new Set();
    function setUi(patch) {
      ui = { ...ui, ...patch };
      try { localStorage.setItem(UI_KEY, JSON.stringify(ui)); } catch { /* Private window. */ }
      uiListeners.forEach((listener) => listener());
    }
    const useUi = () => useSyncExternalStore((listener) => { uiListeners.add(listener); return () => uiListeners.delete(listener); }, () => ui);

    // ── components ──────────────────────────────────────────────────────────
    function BoardIcon({ size = 16 }) {
      return h('svg', { width: size, height: size, viewBox: '0 0 24 24', fill: 'none', stroke: 'currentColor', strokeWidth: 1.6, strokeLinecap: 'round', strokeLinejoin: 'round', 'aria-hidden': true },
        h('rect', { x: 3, y: 4, width: 7.5, height: 16, rx: 2 }),
        h('rect', { x: 13.5, y: 4, width: 7.5, height: 9, rx: 2 }),
        h('path', { d: 'M13.5 17h7.5M13.5 20h4.5' }));
    }
    const Glyph = ({ d, size = 15 }) => h('svg', { width: size, height: size, viewBox: '0 0 24 24', fill: 'none', stroke: 'currentColor', strokeWidth: 1.7, strokeLinecap: 'round', strokeLinejoin: 'round', 'aria-hidden': true }, ...[].concat(d).map((path, index) => h('path', { key: index, d: path })));
    const ICONS = {
      refresh: ['M20 11a8 8 0 1 0-2.3 5.7', 'M20 5v6h-6'],
      play: ['M7 5l11 7-11 7z'],
      side: ['M4 5h16v14H4z', 'M14 5v14'],
      back: ['M15 6l-6 6 6 6'],
      search: ['M11 18a7 7 0 1 1 0-14 7 7 0 0 1 0 14z', 'M20 20l-4-4'],
    };

    function Progress({ value }) {
      if (!value) return h('span', { className: 'mws-progress mws-progress-empty' }, 'belum ada rencana');
      if (!value.total) return h('span', { className: 'mws-progress mws-progress-empty' }, 'rencana tanpa checklist');
      const ratio = value.done / value.total;
      return h('span', { className: 'mws-progress', title: `${value.done} dari ${value.total} langkah rencana selesai` },
        h('span', { className: 'mws-bar' }, h('span', { className: 'mws-bar-fill', style: { width: `${Math.round(ratio * 100)}%` }, 'data-complete': ratio === 1 })),
        h('span', { className: 'mws-count' }, `${value.done}/${value.total}`));
    }

    function ProjectCard({ entity, selected, progress, onSelect }) {
      return h('button', { type: 'button', className: 'mws-card', 'aria-pressed': selected, onClick: onSelect },
        h('span', { className: 'mws-card-top' },
          h('span', { className: 'mws-card-title' }, entity.title || entity.id),
          entity.status && entity.status !== 'active' ? h('span', { className: 'mws-pill', 'data-status': entity.status }, entity.status === 'done' ? 'selesai' : entity.status) : null),
        entity.description ? h('span', { className: 'mws-card-desc' }, entity.description) : null,
        h('span', { className: 'mws-card-meta' }, [entity.updated || entity.created, entity.chatGroup].filter(Boolean).join(' · ')),
        h(Progress, { value: progress }));
    }

    function Preview({ file, onOpenSide }) {
      const [state, setState] = useState({ kind: 'loading' });
      const holder = useRef(null);
      useEffect(() => {
        let alive = true, revoke = [];
        setState({ kind: 'loading' });
        const ext = extOf(file);
        (async () => {
          try {
            if (ext === 'html' || ext === 'htm') {
              const built = await buildHtml(file);
              revoke = built.revoke;
              if (alive) setState({ kind: 'html', url: built.url }); else built.revoke.forEach((url) => URL.revokeObjectURL(url));
            } else if (ext === 'md' || ext === 'markdown' || ext === 'txt') {
              const text = await readText(file);
              if (alive) setState(ext === 'txt' ? { kind: 'text', text } : { kind: 'markdown', html: markdown(text) });
            } else if (IMAGE.has(ext)) {
              const url = URL.createObjectURL(new Blob([await readBytes(file)], { type: MIME[ext] }));
              revoke = [url];
              if (alive) setState({ kind: 'image', url });
            } else if (alive) setState({ kind: 'other' });
          } catch (error) {
            if (alive) setState({ kind: 'error', code: error.code, message: error.message });
          }
        })();
        return () => { alive = false; revoke.forEach((url) => URL.revokeObjectURL(url)); };
      }, [file]);
      useEffect(() => {
        if (state.kind !== 'markdown' || !holder.current) return undefined;
        const urls = [], cache = new Map();
        for (const image of holder.current.querySelectorAll('img[data-src]')) {
          const src = image.getAttribute('data-src');
          if (/^https?:/i.test(src)) { image.src = src; continue; }
          if (!isRelative(src)) continue;
          assetUrl(resolveAgainst(file, src), cache, urls).then((url) => { if (url) image.src = url; else image.replaceWith(Object.assign(document.createElement('span'), { className: 'mws-missing', textContent: `gambar tidak ada: ${src}` })); });
        }
        return () => urls.forEach((url) => URL.revokeObjectURL(url));
      }, [state, file]);

      if (state.kind === 'loading') return h('div', { className: 'mws-preview-state' }, h('span', { className: 'mws-spinner', 'aria-hidden': true }), 'Membuka dokumen…');
      if (state.kind === 'error') {
        const missing = /not-found/.test(state.code || '');
        return h('div', { className: 'mws-preview-state' },
          h('strong', null, missing ? 'Dokumen ini belum dibuat' : 'Dokumen tidak bisa dibuka'),
          h('span', null, missing ? `Buat ${file.split('/').slice(-1)[0]} dulu (DeepSeek Harness bisa membuatnya), lalu Muat ulang.` : state.message));
      }
      if (state.kind === 'html') return h('iframe', { className: 'mws-frame', src: state.url, sandbox: 'allow-scripts allow-popups allow-popups-to-escape-sandbox', title: 'Pratinjau dokumen' });
      if (state.kind === 'image') return h('div', { className: 'mws-image' }, h('img', { src: state.url, alt: file.split('/').slice(-1)[0] }));
      if (state.kind === 'text') return h('pre', { className: 'mws-text' }, state.text);
      if (state.kind === 'markdown') return h('article', { ref: holder, className: 'mws-md', dangerouslySetInnerHTML: { __html: state.html } });
      return h('div', { className: 'mws-preview-state' }, h('strong', null, 'Tidak ada pratinjau di sini'), h('button', { type: 'button', className: 'mws-btn', onClick: onOpenSide }, h(Glyph, { d: ICONS.side }), 'Buka di panel kanan'));
    }

    function WorkspacePage() {
      const view = useUi();
      const [board, setBoard] = useState({ state: 'loading', entities: [] });
      const [progress, setProgress] = useState({});
      const [query, setQuery] = useState('');
      const [notice, setNotice] = useState('');
      const [reload, setReload] = useState(0);

      const load = useCallback(async () => {
        try {
          const text = await readText(join(PROJECT, 'workspace', 'workspace.json'));
          const entities = (JSON.parse(text).entities || []).filter((entity) => entity && entity.folder);
          setBoard({ state: 'ready', entities });
          const next = {};
          await Promise.all(entities.map(async (entity) => {
            const plan = (entity.steps || []).find((step) => /plan/i.test(step.path || '')) || { path: 'execution-plan.md' };
            try { next[entity.id] = progressOf(await readText(join(PROJECT, 'workspace', entity.folder, plan.path))); } catch { next[entity.id] = null; }
          }));
          setProgress(next);
        } catch (error) {
          setBoard({ state: error.code === 'no-session' ? 'no-session' : /not-found/.test(error.code || '') ? 'missing' : 'error', message: error.message, entities: [] });
        }
      }, []);
      useEffect(() => { load(); }, [load, reload]);
      useEffect(() => {
        const again = () => { if (document.visibilityState === 'visible') setReload((value) => value + 1); };
        window.addEventListener('focus', again);
        return () => window.removeEventListener('focus', again);
      }, []);

      const entities = useMemo(() => {
        const words = query.trim().toLowerCase();
        return board.entities
          .filter((entity) => view.filter === 'all' || (view.filter === 'done' ? entity.status === 'done' : entity.status !== 'done' && entity.status !== 'archived'))
          .filter((entity) => !words || `${entity.title} ${entity.description} ${entity.chatGroup} ${entity.id}`.toLowerCase().includes(words))
          .sort((a, b) => String(b.updated || b.created || '').localeCompare(String(a.updated || a.created || '')));
      }, [board.entities, query, view.filter]);
      const counts = useMemo(() => ({ active: board.entities.filter((entity) => entity.status !== 'done' && entity.status !== 'archived').length, done: board.entities.filter((entity) => entity.status === 'done').length, all: board.entities.length }), [board.entities]);
      const selected = board.entities.find((entity) => entity.id === view.selected) || null;
      const steps = selected?.steps?.length ? selected.steps : [];
      const step = steps[Math.min(view.step || 0, Math.max(0, steps.length - 1))];
      const file = selected && step ? join(PROJECT, 'workspace', selected.folder, step.path) : null;

      // dsh's right panel belongs to a session's conversation view, so the
      // session is opened first and the document follows beside it.
      async function openSide() {
        const session = readerSession();
        const sidebar = (() => { try { return ctxRef.get('sidebarRight'); } catch { return null; } })();
        if (!file || !session || !sidebar) { setNotice('Panel kanan belum tersedia. Buka satu sesi dulu.'); return; }
        const path = file.split('/').map((part) => encodeURIComponent(part).replace(/%3A/gi, ':')).join('/');
        const address = `dsh-resource://file/session/${encodeURIComponent(session)}/${path.replace(/^\//, '')}`;
        const open = () => sidebar.openResource(address, { destination: 'sidebar' });
        try { open(); setNotice(''); return; } catch (error) { if (!/surface/i.test(error.message)) { setNotice(`Tidak bisa dibuka di panel kanan: ${error.message}`); return; } }
        try { ctxRef.uiWorkspace.openSession(session); } catch (error) { setNotice(`Sesi tidak bisa dibuka: ${error.message}`); return; }
        for (let attempt = 0; attempt < 30; attempt++) {
          await new Promise((resolve) => setTimeout(resolve, 100));
          try { open(); return; } catch { /* The conversation view is still mounting. */ }
        }
        setNotice('Panel kanan belum siap. Coba sekali lagi.');
      }
      function continueProject() {
        if (!selected) return;
        const own = projectWorkspace();
        const folder = `workspace/${selected.folder}`;
        const prompt = `Lanjutkan proyek "${selected.title}" (${folder}). Baca dulu ${folder}/execution-plan.md dan ${folder}/execution-log.md, lalu kerjakan item rencana berikutnya yang belum selesai sesuai AGENTS.md. Perbarui execution log setiap satu item selesai.`;
        try { ctxRef.uiWorkspace.startSession(own?.workspaceId, { prompt, whenDraftExists: 'append' }); setNotice('Sesi baru dibuka dengan perintah lanjutkan proyek. Periksa lalu kirim.'); }
        catch (error) { setNotice(`Sesi tidak bisa dibuat: ${error.message}`); }
      }

      const empty = (title, body, action) => h('div', { className: 'mws-empty' }, h('strong', null, title), h('p', null, body), action || null);
      if (board.state === 'loading') return h('div', { className: 'mws' }, h('div', { className: 'mws-empty' }, h('span', { className: 'mws-spinner', 'aria-hidden': true }), 'Memuat papan proyek…'));
      if (board.state === 'no-session') return h('div', { className: 'mws' }, empty('Buka satu sesi dulu', 'DeepSeek Harness membaca file lewat sesi yang terbuka. Klik New Session di deepseek projek, lalu kembali ke Workspace.', h('button', { type: 'button', className: 'mws-btn', onClick: () => setReload((value) => value + 1) }, h(Glyph, { d: ICONS.refresh }), 'Coba lagi')));
      if (board.state === 'missing') return h('div', { className: 'mws' }, empty('Belum ada papan proyek', `Tidak ada ${PROJECT}/workspace/workspace.json. Minta DeepSeek Harness membuat proyek pertama: node scripts/new-project-card.mjs --title "Nama Proyek".`));
      if (board.state === 'error') return h('div', { className: 'mws' }, empty('Papan proyek tidak bisa dibuka', board.message, h('button', { type: 'button', className: 'mws-btn', onClick: () => setReload((value) => value + 1) }, h(Glyph, { d: ICONS.refresh }), 'Coba lagi')));

      return h('div', { className: 'mws', 'data-detail': !!selected },
        h('aside', { className: 'mws-list' },
          h('div', { className: 'mws-list-head' },
            h('div', { className: 'mws-title-row' },
              h('h1', null, 'Workspace'),
              h('button', { type: 'button', className: 'mws-icon-btn', title: 'Muat ulang', 'aria-label': 'Muat ulang', onClick: () => setReload((value) => value + 1) }, h(Glyph, { d: ICONS.refresh }))),
            h('p', { className: 'mws-root', title: PROJECT }, PROJECT.split('/').slice(-1)[0]),
            h('label', { className: 'mws-search' }, h(Glyph, { d: ICONS.search, size: 14 }), h('input', { type: 'search', placeholder: 'Cari proyek', value: query, onChange: (event) => setQuery(event.target.value), 'aria-label': 'Cari proyek' })),
            h('div', { className: 'mws-filter', role: 'group', 'aria-label': 'Saring proyek' },
              ...[['active', 'Aktif'], ['done', 'Selesai'], ['all', 'Semua']].map(([id, label]) => h('button', { key: id, type: 'button', 'aria-pressed': view.filter === id, onClick: () => setUi({ filter: id }) }, label, h('span', null, counts[id]))))),
          h('div', { className: 'mws-cards' },
            entities.length ? entities.map((entity) => h(ProjectCard, { key: entity.id, entity, selected: entity.id === view.selected, progress: progress[entity.id], onSelect: () => setUi({ selected: entity.id, step: 0 }) }))
              : h('p', { className: 'mws-none' }, query ? 'Tidak ada proyek yang cocok.' : 'Belum ada proyek di sini.'))),
        h('section', { className: 'mws-detail' },
          !selected ? h('div', { className: 'mws-empty mws-pick' }, h(BoardIcon, { size: 28 }), h('strong', null, 'Pilih proyek'), h('p', null, `${counts.all} proyek di deepseek projek. Pilih satu untuk melihat GDD, visual, log, peta dan rencananya.`))
            : h(React.Fragment, null,
              h('header', { className: 'mws-detail-head' },
                h('button', { type: 'button', className: 'mws-icon-btn mws-back', 'aria-label': 'Kembali ke daftar', onClick: () => setUi({ selected: null }) }, h(Glyph, { d: ICONS.back })),
                h('div', { className: 'mws-detail-title' },
                  h('h2', null, selected.title),
                  h('p', null, [selected.category, selected.created && `dibuat ${selected.created}`, selected.updated && selected.updated !== selected.created && `diperbarui ${selected.updated}`, `workspace/${selected.folder}`].filter(Boolean).join(' · '))),
                h('div', { className: 'mws-actions' },
                  h('button', { type: 'button', className: 'mws-btn', title: 'Buka dokumen ini di panel kanan, di samping percakapan', onClick: openSide, disabled: !file }, h(Glyph, { d: ICONS.side }), 'Panel kanan'),
                  h('button', { type: 'button', className: 'mws-btn', 'data-primary': true, onClick: continueProject }, h(Glyph, { d: ICONS.play }), 'Lanjutkan di sesi baru'))),
              notice ? h('p', { className: 'mws-notice', role: 'status' }, notice) : null,
              steps.length ? h('nav', { className: 'mws-steps', 'aria-label': 'Dokumen proyek' },
                ...steps.map((item, index) => h('button', { key: item.path + index, type: 'button', 'aria-current': step === item ? 'page' : undefined, onClick: () => setUi({ step: index }) }, item.name || item.path))) : null,
              h('div', { className: 'mws-preview' }, file ? h(Preview, { key: file, file, onOpenSide: openSide }) : h('div', { className: 'mws-preview-state' }, 'Kartu ini belum punya dokumen.')))));
    }

    // ── styles (dsh tokens; reports keep their own look inside the frame) ───
    const CSS = `
.mws { --mws-r-lg: 12px; --mws-r-md: 8px; --mws-r-sm: 4px; height: 100%; display: grid; grid-template-columns: minmax(270px, 330px) minmax(0, 1fr); color: var(--dsw-alias-label-primary); font-family: var(--dsw-font-family); min-height: 0; }
.mws-list { display: flex; flex-direction: column; min-height: 0; border-right: .5px solid var(--dsw-alias-border-l3); }
.mws-list-head { padding: 28px 16px 12px; display: flex; flex-direction: column; gap: 10px; }
.mws-title-row { display: flex; align-items: center; justify-content: space-between; }
.mws h1 { font-size: 22px; line-height: 1.15; letter-spacing: -0.02em; font-weight: 600; margin: 0; }
.mws-root { margin: -6px 0 0; font-size: 12px; color: var(--dsw-alias-label-tertiary); overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.mws-search { display: flex; align-items: center; gap: 8px; height: 34px; padding: 0 10px; border-radius: var(--mws-r-md); border: .5px solid var(--dsw-alias-border-l4); background: var(--dsw-alias-bg-layer-1); color: var(--dsw-alias-label-tertiary); }
.mws-search:focus-within { outline: 2px solid var(--dsw-alias-state-business-primary); outline-offset: 1px; }
.mws-search input { all: unset; flex: 1; min-width: 0; font-size: 13px; color: var(--dsw-alias-label-primary); }
.mws-filter { display: grid; grid-template-columns: repeat(3, 1fr); gap: 2px; padding: 2px; border-radius: var(--mws-r-md); background: var(--dsw-alias-bg-module-platform); }
.mws-filter button { all: unset; box-sizing: border-box; cursor: pointer; text-align: center; font-size: 12px; font-weight: 500; padding: 5px 6px; border-radius: calc(var(--mws-r-md) - 2px); color: var(--dsw-alias-label-secondary); display: inline-flex; align-items: center; justify-content: center; gap: 6px; }
.mws-filter button span { font-variant-numeric: tabular-nums; color: var(--dsw-alias-label-tertiary); }
.mws-filter button[aria-pressed="true"] { background: var(--dsw-alias-bg-layer-1); color: var(--dsw-alias-label-primary); box-shadow: 0 0 0 .5px var(--dsw-alias-border-l3); }
.mws-filter button:focus-visible { outline: 2px solid var(--dsw-alias-state-business-primary); }
.mws-cards { flex: 1; min-height: 0; overflow-y: auto; padding: 4px 8px 24px; display: flex; flex-direction: column; gap: 2px; }
.mws-card { all: unset; box-sizing: border-box; cursor: pointer; display: flex; flex-direction: column; gap: 5px; padding: 11px 10px 12px; border-radius: var(--mws-r-lg); transition: background-color .15s ease-out; }
.mws-card:hover { background: var(--dsw-alias-bg-module-platform); }
.mws-card[aria-pressed="true"] { background: var(--dsw-alias-state-business-tertiary); }
.mws-card:focus-visible { outline: 2px solid var(--dsw-alias-state-business-primary); outline-offset: -2px; }
.mws-card-top { display: flex; align-items: baseline; justify-content: space-between; gap: 8px; }
.mws-card-title { font-size: 14px; font-weight: 600; line-height: 1.3; }
.mws-card-desc { font-size: 12px; line-height: 1.45; color: var(--dsw-alias-label-secondary); display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; }
.mws-card-meta { font-size: 11px; color: var(--dsw-alias-label-tertiary); font-variant-numeric: tabular-nums; }
.mws-pill { flex: none; font-size: 10px; font-weight: 600; text-transform: uppercase; letter-spacing: .04em; padding: 2px 6px; border-radius: 999px; corner-shape: round; background: var(--dsw-alias-state-success-tertiary); color: var(--dsw-alias-state-success-primary); }
.mws-progress { display: flex; align-items: center; gap: 8px; margin-top: 2px; }
.mws-progress-empty { font-size: 11px; color: var(--dsw-alias-label-caption); }
.mws-bar { flex: 1; height: 4px; border-radius: 999px; corner-shape: round; background: var(--dsw-alias-border-l2); overflow: hidden; }
.mws-bar-fill { display: block; height: 100%; border-radius: inherit; background: var(--dsw-alias-state-business-primary); transition: width .3s ease-out; }
.mws-bar-fill[data-complete="true"] { background: var(--dsw-alias-state-success-primary); }
.mws-count { font-size: 11px; font-variant-numeric: tabular-nums; color: var(--dsw-alias-label-secondary); min-width: 34px; text-align: right; }
.mws-none { font-size: 13px; color: var(--dsw-alias-label-tertiary); padding: 12px 10px; margin: 0; }
.mws-detail { display: flex; flex-direction: column; min-width: 0; min-height: 0; }
.mws-detail-head { display: flex; align-items: flex-start; gap: 16px; padding: 26px 28px 14px; }
.mws-detail-title { flex: 1; min-width: 0; }
.mws h2 { font-size: 22px; line-height: 1.2; letter-spacing: -0.02em; font-weight: 600; margin: 0 0 6px; text-wrap: balance; }
.mws-detail-title p { margin: 0; font-size: 12px; color: var(--dsw-alias-label-tertiary); overflow-wrap: anywhere; }
.mws-actions { display: flex; gap: 8px; flex: none; }
.mws-icon-btn.mws-back { display: none; }
.mws-btn { all: unset; box-sizing: border-box; height: 34px; padding: 0 13px; border-radius: var(--mws-r-md); font-size: 13px; font-weight: 500; cursor: pointer; display: inline-flex; align-items: center; gap: 7px; white-space: nowrap; border: .5px solid var(--dsw-alias-border-l4); background: var(--dsw-alias-bg-layer-1); color: var(--dsw-alias-label-primary); transition: background-color .14s ease-out; }
.mws-btn:hover { background: var(--dsw-alias-bg-module-platform); }
.mws-btn:disabled { opacity: .45; cursor: default; }
.mws-btn:focus-visible, .mws-icon-btn:focus-visible { outline: 2px solid var(--dsw-alias-state-business-primary); outline-offset: 2px; }
.mws-btn[data-primary] { background: var(--dsw-alias-label-primary); color: var(--dsw-alias-label-primary-inverted); border-color: transparent; }
.mws-btn[data-primary]:hover { opacity: .88; }
.mws-icon-btn { all: unset; box-sizing: border-box; width: 30px; height: 30px; border-radius: var(--mws-r-md); display: inline-grid; place-items: center; cursor: pointer; color: var(--dsw-alias-label-secondary); }
.mws-icon-btn:hover { background: var(--dsw-alias-bg-module-platform); color: var(--dsw-alias-label-primary); }
.mws-notice { margin: 0 28px 10px; font-size: 12px; color: var(--dsw-alias-label-secondary); }
.mws-steps { display: flex; gap: 4px; padding: 0 28px; overflow-x: auto; border-bottom: .5px solid var(--dsw-alias-border-l3); scrollbar-width: none; }
.mws-steps button { all: unset; cursor: pointer; flex: none; font-size: 13px; padding: 9px 10px 10px; color: var(--dsw-alias-label-secondary); border-bottom: 2px solid transparent; margin-bottom: -.5px; white-space: nowrap; }
.mws-steps button:hover { color: var(--dsw-alias-label-primary); }
.mws-steps button[aria-current="page"] { color: var(--dsw-alias-label-primary); font-weight: 600; border-bottom-color: var(--dsw-alias-label-primary); }
.mws-steps button:focus-visible { outline: 2px solid var(--dsw-alias-state-business-primary); outline-offset: -2px; }
.mws-preview { flex: 1; min-height: 0; position: relative; display: flex; }
.mws-frame { flex: 1; width: 100%; border: 0; background: #fff; }
.mws-image { flex: 1; overflow: auto; display: grid; place-items: center; padding: 24px; }
.mws-image img { max-width: 100%; border-radius: var(--mws-r-md); }
.mws-text { flex: 1; margin: 0; padding: 24px 28px; overflow: auto; font-family: var(--ds-font-family-code); font-size: 12px; line-height: 1.6; white-space: pre-wrap; }
.mws-md { flex: 1; overflow-y: auto; padding: 26px 28px 64px; font-size: 14px; line-height: 1.65; }
.mws-md > * { max-width: 78ch; }
.mws-md h1, .mws-md h2, .mws-md h3, .mws-md h4 { line-height: 1.25; letter-spacing: -0.01em; margin: 1.6em 0 .5em; text-wrap: balance; }
.mws-md h1 { font-size: 22px; margin-top: 0; } .mws-md h2 { font-size: 18px; } .mws-md h3 { font-size: 15px; } .mws-md h4 { font-size: 14px; }
.mws-md p, .mws-md ul, .mws-md ol, .mws-md blockquote { margin: 0 0 .9em; }
.mws-md ul, .mws-md ol { padding-left: 1.3em; }
.mws-md li { margin: .2em 0; }
.mws-md li.mws-task-item { list-style: none; margin-left: -1.3em; display: flex; gap: 8px; align-items: baseline; }
.mws-task { flex: none; width: 15px; height: 15px; border-radius: var(--mws-r-sm); border: 1px solid var(--dsw-alias-border-l4); display: inline-grid; place-items: center; font-size: 11px; line-height: 1; transform: translateY(2px); }
.mws-task[data-done="true"] { background: var(--dsw-alias-state-success-primary); border-color: transparent; color: #fff; }
.mws-md code { font-family: var(--ds-font-family-code); font-size: .9em; padding: 1px 5px; border-radius: var(--mws-r-sm); background: var(--dsw-alias-bg-module-platform); }
.mws-md pre { padding: 12px 14px; border-radius: var(--mws-r-md); background: var(--dsw-alias-bg-module-platform); overflow-x: auto; }
.mws-md pre code { padding: 0; background: none; }
.mws-md blockquote { padding-left: 14px; border-left: 2px solid var(--dsw-alias-border-l4); color: var(--dsw-alias-label-secondary); }
.mws-md img { max-width: 100%; border-radius: var(--mws-r-md); }
.mws-md a { color: var(--dsw-alias-state-business-primary); }
.mws-md hr { border: 0; border-top: .5px solid var(--dsw-alias-border-l3); margin: 1.6em 0; }
.mws-table { overflow-x: auto; margin: 0 0 1em; }
.mws-md table { border-collapse: collapse; font-size: 13px; }
.mws-md th, .mws-md td { border-bottom: .5px solid var(--dsw-alias-border-l3); padding: 6px 12px 6px 0; text-align: left; vertical-align: top; }
.mws-md th { font-weight: 600; }
.mws-missing { font-size: 12px; color: var(--dsw-alias-label-tertiary); }
.mws-preview-state, .mws-empty { flex: 1; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 10px; padding: 32px; text-align: center; font-size: 13px; color: var(--dsw-alias-label-secondary); }
.mws-empty { grid-column: 1 / -1; }
.mws-empty strong, .mws-preview-state strong { font-size: 15px; color: var(--dsw-alias-label-primary); }
.mws-empty p { margin: 0; max-width: 52ch; line-height: 1.55; }
.mws-pick { color: var(--dsw-alias-label-tertiary); }
.mws-pick svg { color: var(--dsw-alias-label-caption); }
.mws-spinner { width: 18px; height: 18px; border-radius: 50%; corner-shape: round; border: 2px solid var(--dsw-alias-border-l3); border-top-color: var(--dsw-alias-label-secondary); animation: mws-spin .8s linear infinite; }
@keyframes mws-spin { to { transform: rotate(360deg); } }
@media (prefers-reduced-motion: reduce) { .mws-spinner { animation-duration: 2.4s; } .mws-bar-fill { transition: none; } }
@media (max-width: 767px) {
  .mws { grid-template-columns: 1fr; }
  .mws-list { border-right: 0; }
  .mws[data-detail="true"] .mws-list { display: none; }
  .mws:not([data-detail="true"]) .mws-detail { display: none; }
  .mws-list-head { padding: 20px 16px 10px; }
  .mws-detail-head { padding: 16px 16px 10px; flex-wrap: wrap; gap: 10px; }
  .mws-icon-btn.mws-back { display: inline-grid; margin-left: -6px; }
  .mws-actions { width: 100%; }
  .mws-actions .mws-btn { flex: 1; justify-content: center; }
  .mws-steps { padding: 0 12px; }
  .mws-md, .mws-text { padding: 18px 16px 48px; }
  .mws-notice { margin: 0 16px 8px; }
}`;

    function ensureStyle() {
      if (document.getElementById('mrmak-ws-style')) return;
      const style = document.createElement('style');
      style.id = 'mrmak-ws-style';
      style.textContent = CSS;
      document.head.appendChild(style);
    }

    // ── plugin ──────────────────────────────────────────────────────────────
    const inject = ['slots', 'remote', 'uiWorkspace', 'workspaces'];
    function apply(ctx) {
      ctxRef = ctx;
      ensureStyle();
      ctx.slots.inject('main', () => ctx.slots.register({ name: 'main', key: PANEL_ID }, WorkspacePage));
      ctx.slots.inject('sidebar.panellist', () => ctx.slots.register({ name: 'sidebar.panellist', id: PANEL_ID, order: 5, label: 'Workspace' }, BoardIcon));
    }

    return { apply, inject, name: 'mrmak-dsh-workspace' };
  },
});
