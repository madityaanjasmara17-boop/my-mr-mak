// Functions that run inside the page in AdFree Browser (through its eval
// command, in the page's main world). Each one is sent as source text, so it
// must not use anything from this module's scope.

export function pageSnapshot(options) {
  const state = globalThis.__mrmak ||= { next: 1, byRef: new Map(), ids: new WeakMap() };
  const refOf = element => {
    let ref = state.ids.get(element);
    if (!ref) { ref = `e${state.next++}`; state.ids.set(element, ref); }
    state.byRef.set(ref, new WeakRef(element));
    return ref;
  };
  const clip = (text, max = 90) => { const value = String(text ?? '').replace(/\s+/g, ' ').trim(); return value.length > max ? `${value.slice(0, max)}…` : value; };
  const interactiveTags = new Set(['A', 'BUTTON', 'INPUT', 'SELECT', 'TEXTAREA', 'SUMMARY', 'VIDEO', 'AUDIO']);
  const interactiveRoles = new Set(['button', 'link', 'menuitem', 'menuitemcheckbox', 'menuitemradio', 'option', 'radio', 'checkbox', 'switch', 'tab', 'textbox', 'combobox', 'searchbox', 'slider', 'spinbutton', 'treeitem']);
  const skip = new Set(['SCRIPT', 'STYLE', 'NOSCRIPT', 'TEMPLATE', 'META', 'LINK', 'HEAD']);
  const lines = [];
  const viewport = { width: innerWidth, height: innerHeight };
  let size = 0, truncated = false;
  const nameOf = element => {
    const labelled = element.getAttribute('aria-labelledby');
    if (labelled) { const text = labelled.split(/\s+/).map(id => document.getElementById(id)?.innerText || '').join(' '); if (text.trim()) return clip(text); }
    const direct = element.getAttribute('aria-label') || element.getAttribute('alt') || element.getAttribute('title') || element.getAttribute('placeholder') || element.labels?.[0]?.innerText;
    if (direct) return clip(direct);
    if (['INPUT', 'TEXTAREA', 'SELECT'].includes(element.tagName)) return '';
    return clip(element.innerText || element.textContent);
  };
  const visible = element => {
    const box = element.getBoundingClientRect();
    if (box.width <= 0 && box.height <= 0) return false;
    const style = getComputedStyle(element);
    return style.visibility !== 'hidden' && style.display !== 'none' && style.opacity !== '0';
  };
  const add = line => {
    if (size + line.length > options.maxChars) { truncated = true; return; }
    lines.push(line); size += line.length + 1;
  };
  const walk = (node, depth) => {
    if (truncated) return;
    for (const child of node.childNodes) {
      if (truncated) return;
      if (child.nodeType === Node.TEXT_NODE) {
        if (options.interactive) continue;
        const text = clip(child.textContent, 200);
        if (text) add(`${'  '.repeat(depth)}"${text}"`);
        continue;
      }
      if (child.nodeType !== Node.ELEMENT_NODE || skip.has(child.tagName)) continue;
      const role = child.getAttribute('role');
      const editable = child.isContentEditable && !child.parentElement?.isContentEditable;
      const media = ['IMG', 'VIDEO', 'AUDIO', 'CANVAS'].includes(child.tagName);
      const fileInput = child.tagName === 'INPUT' && child.type === 'file';
      if (!fileInput && !visible(child) && child.tagName !== 'BODY') {
        if (getComputedStyle(child).display === 'none') continue;
      }
      const pointer = !interactiveTags.has(child.tagName) && child.hasAttribute('onclick');
      const interactive = interactiveTags.has(child.tagName) || interactiveRoles.has(role) || editable || pointer || (child.tabIndex >= 0 && child.hasAttribute('tabindex')) || fileInput;
      const nextDepth = interactive || media ? depth + 1 : depth;
      if ((interactive || media) && (visible(child) || fileInput)) {
        const box = child.getBoundingClientRect();
        const off = box.bottom < 0 || box.top > viewport.height || box.right < 0 || box.left > viewport.width;
        const kind = editable ? 'textbox' : role || (child.tagName === 'INPUT' ? `input:${child.type}` : child.tagName.toLowerCase());
        const bits = [`${'  '.repeat(depth)}${kind}`];
        const name = nameOf(child);
        if (name) bits.push(`"${name}"`);
        if ('value' in child && child.value && child.tagName !== 'BUTTON') bits.push(`value="${clip(child.value, 200)}"`);
        if (editable && child.innerText?.trim()) bits.push(`value="${clip(child.innerText, 200)}"`);
        if (child.tagName === 'A' && child.href) bits.push(`href=${clip(child.href, 160)}`);
        if (media && (child.currentSrc || child.src)) bits.push(`src=${clip(child.currentSrc || child.src, 200)}`);
        if (child.disabled || child.getAttribute('aria-disabled') === 'true') bits.push('disabled');
        if (child.checked || child.getAttribute('aria-checked') === 'true') bits.push('checked');
        if (off) bits.push('offscreen');
        bits.push(`[${refOf(child)}]`);
        add(bits.join(' '));
      }
      // A named control already shows its text.
      if (!(interactive && !options.interactive && !child.children.length)) walk(child, nextDepth);
      if (child.shadowRoot) walk(child.shadowRoot, nextDepth);
    }
  };
  if (document.body) walk(document.body, 0);
  return { url: location.href, title: document.title, viewport, truncated, text: lines.join('\n') };
}

// Finds the element for ref, selector, visible text or x/y and marks it, so
// AdFree's real mouse click can find it by a selector. Elements inside a shadow
// root cannot be reached by a document selector: those report shadow=true.
export function pageMark(target) {
  const state = globalThis.__mrmak;
  let element = null;
  if (target.ref) {
    element = state?.byRef.get(target.ref)?.deref();
    if (!element || !element.isConnected) throw new Error(`${target.ref} is gone from the page. Take a new adfree_snapshot.`);
  } else if (target.selector) {
    element = document.querySelector(target.selector);
    if (!element) throw new Error(`No element matches ${target.selector}.`);
  } else if (target.text) {
    const wanted = target.text.toLowerCase();
    const candidates = [];
    const collect = root => {
      for (const el of root.querySelectorAll('*')) {
        if (el.matches('button, a, [role=button], [role=menuitem], [role=tab], [role=option], label, summary, input[type=submit]')) candidates.push(el);
        if (el.shadowRoot) collect(el.shadowRoot);
      }
    };
    collect(document);
    const label = item => (item.innerText || item.value || item.getAttribute('aria-label') || '').trim().toLowerCase();
    element = candidates.find(item => label(item) === wanted) || candidates.find(item => label(item).includes(wanted));
    if (!element) throw new Error(`No clickable element has the text "${target.text}".`);
  } else if (target.x !== undefined && target.y !== undefined) {
    element = document.elementFromPoint(Number(target.x), Number(target.y));
    while (element?.shadowRoot) {
      const inner = element.shadowRoot.elementFromPoint(Number(target.x), Number(target.y));
      if (!inner || inner === element) break;
      element = inner;
    }
    if (!element) throw new Error(`Nothing is at ${target.x},${target.y}.`);
  } else throw new Error('Give ref, selector, text or x and y.');
  const before = element.getBoundingClientRect();
  if (before.top < 0 || before.left < 0 || before.bottom > innerHeight || before.right > innerWidth) element.scrollIntoView({ block: 'center', inline: 'center', behavior: 'instant' });
  const box = element.getBoundingClientRect();
  const mark = `m${Date.now().toString(36)}${Math.random().toString(36).slice(2, 7)}`;
  for (const old of document.querySelectorAll('[data-mrmak-mark]')) old.removeAttribute('data-mrmak-mark');
  element.setAttribute('data-mrmak-mark', mark);
  (globalThis.__mrmakMarks ||= new Map()).set(mark, new WeakRef(element));
  const x = target.x !== undefined && !target.ref && !target.selector && !target.text ? Number(target.x) : box.left + box.width / 2;
  const y = target.y !== undefined && !target.ref && !target.selector && !target.text ? Number(target.y) : box.top + box.height / 2;
  return { mark, selector: `[data-mrmak-mark="${mark}"]`, shadow: element.getRootNode() !== document, x, y, tag: element.tagName };
}

// Synthetic pointer events for what AdFree has no real input for: hover, right
// click, double click and drag, and clicks inside shadow roots.
export function pageSynthetic({ mark, toMark, kind, x, y, toX, toY }) {
  const marks = globalThis.__mrmakMarks || new Map();
  const element = marks.get(mark)?.deref();
  if (!element) throw new Error('The element is gone. Take a new adfree_snapshot.');
  const fire = (target, type, at, extra = {}) => {
    const init = { bubbles: true, cancelable: true, composed: true, clientX: at.x, clientY: at.y, view: window, ...extra };
    const Ctor = type.startsWith('pointer') ? PointerEvent : type.startsWith('drag') || type === 'drop' ? DragEvent : MouseEvent;
    const event = new Ctor(type, type.startsWith('pointer') ? { pointerId: 1, pointerType: 'mouse', isPrimary: true, ...init } : init);
    target.dispatchEvent(event);
    return event;
  };
  const at = { x, y };
  if (kind === 'hover') {
    for (const type of ['pointerover', 'pointerenter', 'mouseover', 'mouseenter', 'pointermove', 'mousemove']) fire(element, type, at);
    return { hovered: true };
  }
  if (kind === 'click' || kind === 'right' || kind === 'double') {
    const button = kind === 'right' ? 2 : 0;
    const buttons = kind === 'right' ? 2 : 1;
    fire(element, 'pointerdown', at, { button, buttons }); fire(element, 'mousedown', at, { button, buttons });
    element.focus?.();
    fire(element, 'pointerup', at, { button }); fire(element, 'mouseup', at, { button });
    if (kind === 'right') fire(element, 'contextmenu', at, { button });
    else {
      fire(element, 'click', at, { button, detail: 1 });
      if (kind === 'double') { fire(element, 'click', at, { button, detail: 2 }); fire(element, 'dblclick', at, { button, detail: 2 }); }
    }
    return { clicked: true };
  }
  if (kind === 'drag') {
    const target = marks.get(toMark)?.deref() || element.ownerDocument.elementFromPoint(toX, toY);
    if (!target) throw new Error('Nothing to drop on.');
    const to = { x: toX, y: toY };
    const data = new DataTransfer();
    fire(element, 'pointerdown', at, { buttons: 1 }); fire(element, 'mousedown', at, { buttons: 1 });
    fire(element, 'dragstart', at, { dataTransfer: data });
    for (let step = 1; step <= 8; step++) {
      const p = { x: x + (toX - x) * step / 8, y: y + (toY - y) * step / 8 };
      fire(document.elementFromPoint(p.x, p.y) || target, 'pointermove', p, { buttons: 1 });
      fire(document.elementFromPoint(p.x, p.y) || target, 'mousemove', p, { buttons: 1 });
    }
    fire(target, 'dragenter', to, { dataTransfer: data }); fire(target, 'dragover', to, { dataTransfer: data });
    fire(target, 'drop', to, { dataTransfer: data }); fire(element, 'dragend', to, { dataTransfer: data });
    fire(target, 'pointerup', to); fire(target, 'mouseup', to);
    return { dragged: true };
  }
  throw new Error(`Unknown pointer action ${kind}.`);
}

export function pageFocus({ mark, clear }) {
  let element = mark ? globalThis.__mrmakMarks?.get(mark)?.deref() : null;
  if (element) {
    let active = document.activeElement;
    while (active?.shadowRoot?.activeElement) active = active.shadowRoot.activeElement;
    if (active !== element && !element.contains(active)) element.focus();
  }
  if (!clear) return true;
  element = document.activeElement;
  while (element?.shadowRoot?.activeElement) element = element.shadowRoot.activeElement;
  if (element && typeof element.select === 'function' && 'value' in element) element.select();
  else document.execCommand('selectAll');
  document.execCommand('delete');
  return true;
}

// Reports what the box really holds, so a lost click cannot pass as typed text.
export function pageHolds({ mark, sample }) {
  let element = mark ? globalThis.__mrmakMarks?.get(mark)?.deref() : null;
  if (!element) {
    element = document.activeElement;
    while (element?.shadowRoot?.activeElement) element = element.shadowRoot.activeElement;
  }
  if (!element) return false;
  const value = typeof element.value === 'string' ? element.value : element.innerText || '';
  const plain = text => String(text).replace(/\s+/g, ' ').trim();
  return plain(value).includes(plain(sample));
}

// Editors such as Slate or Lexical take several lines best as one paste.
export function pagePaste({ text }) {
  let target = document.activeElement || document.body;
  while (target?.shadowRoot?.activeElement) target = target.shadowRoot.activeElement;
  const data = new DataTransfer();
  data.setData('text/plain', text);
  const event = new ClipboardEvent('paste', { bubbles: true, cancelable: true, composed: true, clipboardData: data });
  target.dispatchEvent(event);
  return event.defaultPrevented;
}

export function pageKey({ key, code, ctrl, alt, shift, meta, command }) {
  let target = document.activeElement || document.body;
  while (target?.shadowRoot?.activeElement) target = target.shadowRoot.activeElement;
  const init = { key, code, ctrlKey: !!ctrl, altKey: !!alt, shiftKey: !!shift, metaKey: !!meta, bubbles: true, cancelable: true, composed: true };
  const down = new KeyboardEvent('keydown', init);
  target.dispatchEvent(down);
  if (!down.defaultPrevented && command) document.execCommand(command);
  target.dispatchEvent(new KeyboardEvent('keyup', init));
  return true;
}

export function pageScroll({ mark, x, y, deltaX, deltaY }) {
  if (mark && !deltaX && !deltaY) return { scrolledTo: true };
  const px = x ?? innerWidth / 2, py = y ?? innerHeight / 2;
  let element = document.elementFromPoint(px, py) || document.scrollingElement;
  const wheel = new WheelEvent('wheel', { bubbles: true, cancelable: true, composed: true, clientX: px, clientY: py, deltaX, deltaY, deltaMode: 0 });
  element.dispatchEvent(wheel);
  if (wheel.defaultPrevented) return { scrolled: true, by: 'page' };
  const scrollable = el => {
    const style = getComputedStyle(el);
    return (deltaY && el.scrollHeight > el.clientHeight && /(auto|scroll|overlay)/.test(style.overflowY)) || (deltaX && el.scrollWidth > el.clientWidth && /(auto|scroll|overlay)/.test(style.overflowX));
  };
  while (element && element !== document.body && element !== document.documentElement && !scrollable(element)) element = element.parentElement || element.getRootNode()?.host || null;
  if (element && element !== document.body && element !== document.documentElement) element.scrollBy(deltaX, deltaY);
  else window.scrollBy(deltaX, deltaY);
  return { scrolled: true };
}

export function pageWait({ text, selector, gone }) {
  let found = false;
  if (selector) found = !!document.querySelector(selector);
  if (text) found = (document.body?.innerText || '').toLowerCase().includes(text.toLowerCase());
  return gone ? !found : found;
}

export function pageUpload({ mark, files }) {
  const make = list => {
    const transfer = new DataTransfer();
    for (const file of list) {
      const bytes = Uint8Array.from(atob(file.data), char => char.charCodeAt(0));
      transfer.items.add(new File([bytes], file.name, { type: file.mime }));
    }
    return transfer;
  };
  const transfer = make(files);
  let element = mark ? globalThis.__mrmakMarks?.get(mark)?.deref() : null;
  if (!element) element = document.querySelector('input[type=file]');
  if (!element) throw new Error('No file input on this page. Open the upload control first, or name the drop area with ref or selector.');
  if (element.tagName === 'INPUT' && element.type === 'file') {
    element.files = transfer.files;
    element.dispatchEvent(new Event('input', { bubbles: true }));
    element.dispatchEvent(new Event('change', { bubbles: true }));
    return { via: 'file input', files: files.length };
  }
  for (const type of ['dragenter', 'dragover', 'drop']) element.dispatchEvent(new DragEvent(type, { bubbles: true, cancelable: true, composed: true, dataTransfer: transfer }));
  return { via: 'drop', files: files.length };
}

// Before a real click on a site's upload button: the file input that button
// opens gets the files instead of showing the file window. It catches
// input.click(), input.showPicker() and a click that reaches the input (also
// through a <label>), and removes itself after one use or 15 s.
export function pageUploadArm({ files }) {
  const make = list => {
    const transfer = new DataTransfer();
    for (const file of list) {
      const bytes = Uint8Array.from(atob(file.data), char => char.charCodeAt(0));
      transfer.items.add(new File([bytes], file.name, { type: file.mime }));
    }
    return transfer;
  };
  const proto = HTMLInputElement.prototype;
  const original = { click: proto.click, showPicker: proto.showPicker };
  const state = globalThis.__mrmakUpload = { done: false, error: null };
  const disarm = () => {
    proto.click = original.click;
    if (original.showPicker) proto.showPicker = original.showPicker;
    window.removeEventListener('click', onClick, true);
  };
  const give = input => {
    if (state.done) return;
    state.done = true;
    disarm();
    setTimeout(() => {
      try {
        input.files = make(files).files;
        input.dispatchEvent(new Event('input', { bubbles: true }));
        input.dispatchEvent(new Event('change', { bubbles: true }));
      } catch (error) { state.error = String(error?.message || error); }
      state.given = true;
    }, 0);
  };
  const isFile = el => el instanceof HTMLInputElement && el.type === 'file';
  function onClick(event) {
    const el = event.composedPath?.()[0] || event.target;
    if (isFile(el)) { event.preventDefault(); give(el); }
  }
  proto.click = function click() { if (isFile(this)) { give(this); return undefined; } return original.click.call(this); };
  if (original.showPicker) proto.showPicker = function showPicker() { if (isFile(this)) { give(this); return undefined; } return original.showPicker.call(this); };
  window.addEventListener('click', onClick, true);
  setTimeout(() => { if (!state.done) { state.done = true; disarm(); state.expired = true; } }, 15000);
  return true;
}

export function pageUploadState() {
  const state = globalThis.__mrmakUpload;
  return state ? { done: !!state.done, given: !!state.given, error: state.error || null, expired: !!state.expired } : null;
}

export function pageUploadDisarm() {
  const state = globalThis.__mrmakUpload;
  if (state && !state.done) { state.done = true; state.expired = true; }
  return true;
}

// Downloads in parts: the whole file stays in the page until it is read.
export async function pageFetchStart({ url, self }) {
  const response = await fetch(self ? location.href : url, { credentials: 'include' });
  if (!response.ok) throw new Error(`Download failed: HTTP ${response.status}.`);
  const bytes = new Uint8Array(await response.arrayBuffer());
  globalThis.__mrmakFile = bytes;
  return { size: bytes.length, mime: response.headers.get('content-type') || 'application/octet-stream' };
}

export function pageFetchPart({ start, end }) {
  const all = globalThis.__mrmakFile;
  if (!all) throw new Error('The download is gone from the page.');
  const bytes = all.subarray(start, end);
  let out = '';
  for (let i = 0; i < bytes.length; i += 32768) out += String.fromCharCode(...bytes.subarray(i, i + 32768));
  if (end >= all.length) delete globalThis.__mrmakFile;
  return btoa(out);
}

export function pageText(limit) {
  return { url: location.href, title: document.title, text: (document.body?.innerText || '').slice(0, limit) };
}

// Electron hides the message of an error thrown in the page, so it comes back as data.
export const script = (fn, arg) => `(async () => { try { return { ok: await (${fn.toString()})(${JSON.stringify(arg ?? null)}) }; } catch (error) { return { error: String(error && error.message || error) }; } })()`;
