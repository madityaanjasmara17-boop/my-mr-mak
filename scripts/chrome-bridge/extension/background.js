// Mr. Mak Chrome Bridge: runs AI commands in the user's own Chrome.
// Chrome starts the native host (host.mjs) for this extension and the open port
// keeps this worker alive, so the bridge is up exactly while Chrome runs. There
// is no network port and no debugging flag: the extension is the only way in.
const HOST = 'com.mrmak.chrome_bridge';
const GROUP = 'Mr. Mak';
const IDLE_DETACH_MS = 180000;

const sleep = ms => new Promise(resolve => setTimeout(resolve, ms));
let port = null;
const parts = new Map();

function connect() {
  if (port) return;
  try { port = chrome.runtime.connectNative(HOST); } catch { port = null; return; }
  port.onMessage.addListener(onMessage);
  port.onDisconnect.addListener(() => { void chrome.runtime.lastError; port = null; setTimeout(connect, 3000); });
}
chrome.runtime.onStartup.addListener(connect);
chrome.runtime.onInstalled.addListener(connect);
chrome.alarms.create('mrmak-bridge', { periodInMinutes: 0.5 });
chrome.alarms.onAlarm.addListener(connect);
connect();

function onMessage(message) {
  // The host may send at most 1 MB at a time, so large requests arrive in parts.
  if (message.part !== undefined) {
    const list = parts.get(message.part) || [];
    list[message.i] = message.data;
    parts.set(message.part, list);
    if (Object.keys(list).length === message.n) { parts.delete(message.part); onMessage(JSON.parse(list.join(''))); }
    return;
  }
  const handler = handlers[message.command];
  const reply = body => { try { port?.postMessage({ id: message.id, ...body }); } catch { /* Host went away. */ } };
  if (!handler) return reply({ ok: false, error: `Unknown command ${message.command}` });
  Promise.resolve().then(() => handler(message.args || {})).then(result => reply({ ok: true, result }), error => reply({ ok: false, error: String(error?.message || error) }));
}

// ---- Tabs ------------------------------------------------------------------

const publicTab = tab => ({ tabId: tab.id, url: tab.url || tab.pendingUrl || '', title: tab.title || '', active: !!tab.active, windowId: tab.windowId });

async function intoGroup(tab) {
  try {
    const found = await chrome.tabGroups.query({ title: GROUP, windowId: tab.windowId });
    if (found[0]) { await chrome.tabs.group({ tabIds: [tab.id], groupId: found[0].id }); return; }
    const id = await chrome.tabs.group({ tabIds: [tab.id], createProperties: { windowId: tab.windowId } });
    await chrome.tabGroups.update(id, { title: GROUP, color: 'orange' });
  } catch { /* A tab can stay outside the group; it still works. */ }
}

async function waitLoaded(tabId, timeout = 30000) {
  const end = Date.now() + timeout;
  await sleep(150);
  while (Date.now() < end) {
    const tab = await chrome.tabs.get(tabId);
    if (tab.status === 'complete') return tab;
    await sleep(200);
  }
  return chrome.tabs.get(tabId);
}

async function show(tab) {
  await chrome.tabs.update(tab.id, { active: true });
  await chrome.windows.update(tab.windowId, { focused: true }).catch(() => {});
}

const sameAddress = (a, b) => { try { const x = new URL(a), y = new URL(b); return x.origin === y.origin && x.pathname === y.pathname; } catch { return false; } };

async function open({ url, newTab = false, background = false }) {
  if (!url) throw new Error('Give a url.');
  let tab = newTab ? null : (await chrome.tabs.query({})).find(item => sameAddress(item.url, url));
  if (!tab) {
    const windows = await chrome.windows.getAll({ windowTypes: ['normal'] });
    if (!windows.length) {
      const made = await chrome.windows.create({ url, focused: !background });
      tab = made.tabs[0];
    } else {
      const focused = windows.find(item => item.focused) || windows[0];
      tab = await chrome.tabs.create({ url, windowId: focused.id, active: !background });
    }
    await intoGroup(tab);
  }
  if (!background) await show(tab);
  return publicTab(await waitLoaded(tab.id));
}

// ---- Debugger: trusted input and pixels ------------------------------------

const attached = new Map();
let cancelledByUser = new Set();

chrome.debugger.onDetach.addListener(({ tabId }, reason) => {
  attached.delete(tabId);
  if (reason === 'canceled_by_user') cancelledByUser.add(tabId);
});
chrome.debugger.onEvent.addListener(({ tabId }, method, params) => {
  const state = attached.get(tabId);
  if (!state) return;
  if (method === 'Page.javascriptDialogOpening') state.dialog = { type: params.type, message: params.message };
  if (method === 'Page.javascriptDialogClosed') state.dialog = null;
  if (method === 'Page.fileChooserOpened') state.chooser?.(params);
});
chrome.tabs.onRemoved.addListener(tabId => { attached.delete(tabId); cancelledByUser.delete(tabId); });

async function attach(tabId) {
  const known = attached.get(tabId);
  if (known) { known.used = Date.now(); return known; }
  if (cancelledByUser.delete(tabId)) throw new Error('BLOCKED: the user pressed Cancel on Chrome\'s debugging bar for this tab. Ask before continuing there.');
  await chrome.debugger.attach({ tabId }, '1.3');
  const state = { used: Date.now(), dialog: null };
  attached.set(tabId, state);
  await chrome.debugger.sendCommand({ tabId }, 'Page.enable');
  // Keeps focus and input working while the user is in another window.
  await chrome.debugger.sendCommand({ tabId }, 'Emulation.setFocusEmulationEnabled', { enabled: true }).catch(() => {});
  // Chrome's bar shrinks the page; measure elements only after it is shown.
  await sleep(350);
  return state;
}

setInterval(() => {
  for (const [tabId, state] of attached) if (Date.now() - state.used > IDLE_DETACH_MS) chrome.debugger.detach({ tabId }).catch(() => {});
}, 30000);

async function cdp(tabId, method, params = {}) {
  const state = await attach(tabId);
  state.used = Date.now();
  if (state.dialog && method !== 'Page.handleJavaScriptDialog') throw new Error(`A ${state.dialog.type} dialog is open: "${state.dialog.message}". Use chrome_dialog.`);
  return chrome.debugger.sendCommand({ tabId }, method, params);
}

async function front(tabId) {
  const tab = await chrome.tabs.get(tabId);
  if (!tab.active) await chrome.tabs.update(tabId, { active: true });
}

// ---- In-page helpers (run in the extension's isolated world) ---------------

async function inPage(tabId, func, ...args) {
  let results;
  try { results = await chrome.scripting.executeScript({ target: { tabId }, func, args }); }
  catch (error) { throw new Error(`This page cannot be read (${error.message}). Chrome keeps chrome:// pages and the Web Store closed to extensions.`); }
  const [first] = results;
  if (first?.error) throw new Error(first.error.message || String(first.error));
  return first?.result;
}

function pageSnapshot(options) {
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

function pageLocate(target) {
  const state = globalThis.__mrmak;
  let element = null;
  if (target.ref) {
    element = state?.byRef.get(target.ref)?.deref();
    if (!element || !element.isConnected) throw new Error(`${target.ref} is gone from the page. Take a new chrome_snapshot.`);
  } else if (target.selector) {
    element = document.querySelector(target.selector);
    if (!element) throw new Error(`No element matches ${target.selector}.`);
  } else if (target.text) {
    const wanted = target.text.toLowerCase();
    const candidates = [...document.querySelectorAll('button, a, [role=button], [role=menuitem], [role=tab], [role=option], label, summary, input[type=submit]')];
    element = candidates.find(item => (item.innerText || item.value || item.getAttribute('aria-label') || '').trim().toLowerCase() === wanted) || candidates.find(item => (item.innerText || item.value || item.getAttribute('aria-label') || '').toLowerCase().includes(wanted));
    if (!element) throw new Error(`No clickable element has the text "${target.text}".`);
  }
  // Scrolling an element that is already visible can shift a fixed layout under the mouse.
  const before = element.getBoundingClientRect();
  if (before.top < 0 || before.left < 0 || before.bottom > innerHeight || before.right > innerWidth) element.scrollIntoView({ block: 'center', inline: 'center', behavior: 'instant' });
  const box = element.getBoundingClientRect();
  return { x: box.left + box.width / 2, y: box.top + box.height / 2, width: box.width, height: box.height, tag: element.tagName };
}

function pageFocus(target) {
  const element = target.ref ? globalThis.__mrmak?.byRef.get(target.ref)?.deref() : target.selector ? document.querySelector(target.selector) : null;
  if (!element) return false;
  let active = document.activeElement;
  while (active?.shadowRoot?.activeElement) active = active.shadowRoot.activeElement;
  if (active !== element && !element.contains(active)) element.focus();
  return true;
}

// Reports what the box really holds, so a lost click cannot pass as typed text.
function pageHolds(target, sample) {
  let element = target.ref ? globalThis.__mrmak?.byRef.get(target.ref)?.deref() : target.selector ? document.querySelector(target.selector) : null;
  if (!element) {
    element = document.activeElement;
    while (element?.shadowRoot?.activeElement) element = element.shadowRoot.activeElement;
  }
  if (!element) return false;
  const value = typeof element.value === 'string' ? element.value : element.innerText || '';
  const plain = text => String(text).replace(/\s+/g, ' ').trim();
  return plain(value).includes(plain(sample));
}

function pageWait({ text, selector, gone }) {
  let found = false;
  if (selector) found = !!document.querySelector(selector);
  if (text) found = (document.body?.innerText || '').toLowerCase().includes(text.toLowerCase());
  return gone ? !found : found;
}

function pageUpload(target, files) {
  const state = globalThis.__mrmak;
  let element = target.ref ? state?.byRef.get(target.ref)?.deref() : target.selector ? document.querySelector(target.selector) : null;
  if (!element) element = document.querySelector('input[type=file]');
  if (!element) throw new Error('No file input on this page. Open the upload control first, or name the drop area with ref or selector.');
  const transfer = new DataTransfer();
  for (const file of files) {
    const bytes = Uint8Array.from(atob(file.data), char => char.charCodeAt(0));
    transfer.items.add(new File([bytes], file.name, { type: file.mime }));
  }
  if (element.tagName === 'INPUT' && element.type === 'file') {
    element.files = transfer.files;
    element.dispatchEvent(new Event('input', { bubbles: true }));
    element.dispatchEvent(new Event('change', { bubbles: true }));
    return { via: 'file input', files: files.length };
  }
  for (const type of ['dragenter', 'dragover', 'drop']) element.dispatchEvent(new DragEvent(type, { bubbles: true, cancelable: true, dataTransfer: transfer }));
  return { via: 'drop', files: files.length };
}

// ---- Input -----------------------------------------------------------------

async function pointAt(tabId, args) {
  if (args.x !== undefined && args.y !== undefined) return { x: Number(args.x), y: Number(args.y) };
  if (!args.ref && !args.selector && !args.text) throw new Error('Give ref, selector, text or x and y.');
  await attach(tabId);
  return inPage(tabId, pageLocate, { ref: args.ref, selector: args.selector, text: args.text });
}

const mouse = (tabId, type, x, y, extra = {}) => cdp(tabId, 'Input.dispatchMouseEvent', { type, x, y, button: 'none', buttons: 0, ...extra });

async function clickAt(tabId, { x, y }, { count = 1, button = 'left', modifiers = 0 } = {}) {
  await mouse(tabId, 'mouseMoved', x, y, { modifiers });
  await sleep(40);
  const mask = button === 'right' ? 2 : 1;
  for (let i = 1; i <= count; i++) {
    await mouse(tabId, 'mousePressed', x, y, { button, buttons: mask, clickCount: i, modifiers });
    await mouse(tabId, 'mouseReleased', x, y, { button, buttons: 0, clickCount: i, modifiers });
  }
}

const KEYS = {
  enter: ['Enter', 'Enter', 13, '\r'], tab: ['Tab', 'Tab', 9, '\t'], escape: ['Escape', 'Escape', 27], esc: ['Escape', 'Escape', 27], backspace: ['Backspace', 'Backspace', 8], delete: ['Delete', 'Delete', 46],
  arrowup: ['ArrowUp', 'ArrowUp', 38], up: ['ArrowUp', 'ArrowUp', 38], arrowdown: ['ArrowDown', 'ArrowDown', 40], down: ['ArrowDown', 'ArrowDown', 40], arrowleft: ['ArrowLeft', 'ArrowLeft', 37], left: ['ArrowLeft', 'ArrowLeft', 37], arrowright: ['ArrowRight', 'ArrowRight', 39], right: ['ArrowRight', 'ArrowRight', 39],
  home: ['Home', 'Home', 36], end: ['End', 'End', 35], pageup: ['PageUp', 'PageUp', 33], pagedown: ['PageDown', 'PageDown', 34], space: [' ', 'Space', 32, ' '],
};
const MODIFIERS = { alt: 1, ctrl: 2, control: 2, meta: 4, cmd: 4, shift: 8 };
const EDIT_COMMANDS = { a: 'selectAll', c: 'copy', v: 'paste', x: 'cut', z: 'undo', y: 'redo' };

async function pressOne(tabId, combo) {
  const pieces = String(combo).split('+').map(part => part.trim()).filter(Boolean);
  const name = pieces.pop();
  let modifiers = 0;
  for (const piece of pieces) {
    const bit = MODIFIERS[piece.toLowerCase()];
    if (!bit) throw new Error(`Unknown modifier ${piece}.`);
    modifiers |= bit;
  }
  const known = KEYS[name.toLowerCase()];
  let key, code, vk, text;
  if (known) [key, code, vk, text] = known;
  else if (name.length === 1) {
    key = name; text = name;
    const upper = name.toUpperCase();
    vk = upper.charCodeAt(0);
    code = /[a-z]/i.test(name) ? `Key${upper}` : /\d/.test(name) ? `Digit${name}` : '';
  } else if (/^f\d{1,2}$/i.test(name)) { key = name.toUpperCase(); code = key; vk = 111 + Number(name.slice(1)); }
  else throw new Error(`Unknown key ${name}.`);
  const plain = modifiers === 0 || modifiers === 8;
  const params = { modifiers, key, code, windowsVirtualKeyCode: vk, nativeVirtualKeyCode: vk };
  if (modifiers === 2 && EDIT_COMMANDS[name.toLowerCase()]) params.commands = [EDIT_COMMANDS[name.toLowerCase()]];
  await cdp(tabId, 'Input.dispatchKeyEvent', { type: text && plain ? 'keyDown' : 'rawKeyDown', ...params, ...(text && plain ? { text, unmodifiedText: text } : {}) });
  await cdp(tabId, 'Input.dispatchKeyEvent', { type: 'keyUp', ...params });
}

// Editors such as Slate or Lexical take several lines best as one paste.
const pasteScript = text => `(() => {
  const target = document.activeElement || document.body;
  const data = new DataTransfer();
  data.setData('text/plain', ${JSON.stringify(text)});
  const event = new ClipboardEvent('paste', { bubbles: true, cancelable: true, clipboardData: data });
  target.dispatchEvent(event);
  return event.defaultPrevented;
})()`;

async function evaluate(tabId, expression) {
  const { result, exceptionDetails } = await cdp(tabId, 'Runtime.evaluate', { expression, returnByValue: true, awaitPromise: true, userGesture: true });
  if (exceptionDetails) throw new Error(exceptionDetails.exception?.description || exceptionDetails.text || 'The script failed.');
  return result.value;
}

// ---- Commands --------------------------------------------------------------

const base64Of = buffer => {
  const bytes = new Uint8Array(buffer);
  let out = '';
  for (let i = 0; i < bytes.length; i += 32768) out += String.fromCharCode(...bytes.subarray(i, i + 32768));
  return btoa(out);
};

const handlers = {
  ping: async () => ({ version: chrome.runtime.getManifest().version, id: chrome.runtime.id, userAgent: navigator.userAgent, canReload: true }),

  tabs: async () => (await chrome.tabs.query({})).map(publicTab),
  open,
  tab_select: async ({ tabId }) => { const tab = await chrome.tabs.get(tabId); await show(tab); return publicTab(tab); },
  tab_close: async ({ tabId }) => { await chrome.tabs.remove(tabId); return { closed: tabId }; },

  navigate: async ({ tabId, url }) => {
    if (url === 'back') await chrome.tabs.goBack(tabId);
    else if (url === 'forward') await chrome.tabs.goForward(tabId);
    else if (url === 'reload') await chrome.tabs.reload(tabId);
    else if (url) await chrome.tabs.update(tabId, { url });
    else throw new Error('Give a url, back, forward or reload.');
    return publicTab(await waitLoaded(tabId));
  },

  snapshot: async ({ tabId, all = false, maxChars = 60000 }) => inPage(tabId, pageSnapshot, { interactive: !all, maxChars: Number(maxChars) }),
  find: async ({ tabId, query, maxChars = 200000 }) => {
    if (!query) throw new Error('Give a query.');
    const snapshot = await inPage(tabId, pageSnapshot, { interactive: true, maxChars: Number(maxChars) });
    const wanted = String(query).toLowerCase();
    return { url: snapshot.url, matches: snapshot.text.split('\n').filter(line => line.toLowerCase().includes(wanted)).slice(0, 40).map(line => line.trim()) };
  },
  text: async ({ tabId, maxChars = 50000 }) => {
    const value = await inPage(tabId, limit => ({ url: location.href, title: document.title, text: (document.body?.innerText || '').slice(0, limit) }), Number(maxChars));
    return value;
  },

  screenshot: async ({ tabId, format = 'jpeg', quality = 70 }) => {
    await front(tabId);
    const { cssVisualViewport: view } = await cdp(tabId, 'Page.getLayoutMetrics');
    const ratio = await evaluate(tabId, 'window.devicePixelRatio');
    // One image pixel is one CSS pixel, so x and y from the image click exactly there.
    const { data } = await cdp(tabId, 'Page.captureScreenshot', { format, ...(format === 'jpeg' ? { quality: Number(quality) } : {}), clip: { x: view.pageX, y: view.pageY, width: view.clientWidth, height: view.clientHeight, scale: 1 / (ratio || 1) } });
    return { data, mime: `image/${format}`, width: view.clientWidth, height: view.clientHeight };
  },

  click: async args => {
    const { tabId, count = 1, button = 'left' } = args;
    await front(tabId);
    const point = await pointAt(tabId, args);
    await clickAt(tabId, point, { count: Number(count), button });
    return { clicked: true, x: Math.round(point.x), y: Math.round(point.y) };
  },
  hover: async args => {
    await front(args.tabId);
    const point = await pointAt(args.tabId, args);
    await mouse(args.tabId, 'mouseMoved', point.x, point.y);
    return { x: Math.round(point.x), y: Math.round(point.y) };
  },
  drag: async args => {
    const { tabId, toX, toY, toRef, toSelector } = args;
    await front(tabId);
    const from = await pointAt(tabId, args);
    const to = await pointAt(tabId, { x: toX, y: toY, ref: toRef, selector: toSelector });
    await mouse(tabId, 'mouseMoved', from.x, from.y);
    await mouse(tabId, 'mousePressed', from.x, from.y, { button: 'left', buttons: 1, clickCount: 1 });
    for (let step = 1; step <= 8; step++) {
      await mouse(tabId, 'mouseMoved', from.x + (to.x - from.x) * step / 8, from.y + (to.y - from.y) * step / 8, { button: 'left', buttons: 1 });
      await sleep(25);
    }
    await mouse(tabId, 'mouseReleased', to.x, to.y, { button: 'left', buttons: 0, clickCount: 1 });
    return { dragged: true };
  },
  type: async args => {
    const { tabId, text, clear = false, submit = false, paste = false } = args;
    if (typeof text !== 'string') throw new Error('Give text.');
    await front(tabId);
    const target = { ref: args.ref, selector: args.selector };
    if (args.ref || args.selector || args.x !== undefined) await clickAt(tabId, await pointAt(tabId, args));
    else await attach(tabId);
    await sleep(120);
    await inPage(tabId, pageFocus, target).catch(() => {});
    if (clear) { await pressOne(tabId, 'ctrl+a'); await pressOne(tabId, 'backspace'); }
    let pasted = false;
    if (paste) pasted = await evaluate(tabId, pasteScript(text));
    if (!pasted) await cdp(tabId, 'Input.insertText', { text });
    await sleep(150);
    const sample = text.trim().split('\n')[0].slice(0, 40);
    if (sample && !await inPage(tabId, pageHolds, target, sample)) throw new Error('The text did not reach the box, and nothing was submitted. Take a new chrome_snapshot and try again with its ref.');
    if (submit) await pressOne(tabId, 'enter');
    return { typed: text.length, pasted, verified: true };
  },
  press: async ({ tabId, keys, repeat = 1 }) => {
    if (!keys) throw new Error('Give keys, for example enter or ctrl+a.');
    await front(tabId);
    await attach(tabId);
    for (let i = 0; i < Number(repeat); i++) for (const combo of String(keys).split(/\s+/)) await pressOne(tabId, combo);
    return { pressed: keys };
  },
  scroll: async args => {
    const { tabId, deltaX = 0, deltaY = 0 } = args;
    await front(tabId);
    await attach(tabId);
    if (args.ref || args.selector) { const point = await pointAt(tabId, args); if (!deltaX && !deltaY) return { scrolledTo: true, x: Math.round(point.x), y: Math.round(point.y) }; }
    const size = await evaluate(tabId, '({ width: innerWidth, height: innerHeight })');
    const x = args.x === undefined ? size.width / 2 : Number(args.x), y = args.y === undefined ? size.height / 2 : Number(args.y);
    await mouse(tabId, 'mouseWheel', x, y, { deltaX: Number(deltaX), deltaY: Number(deltaY) });
    return { scrolled: true };
  },

  wait: async ({ tabId, text, selector, gone = false, timeoutMs = 60000 }) => {
    if (!text && !selector) throw new Error('Give text or selector.');
    const end = Date.now() + Number(timeoutMs);
    while (Date.now() < end) {
      const done = await inPage(tabId, pageWait, { text, selector, gone }).catch(() => false);
      if (done) return { found: !gone, gone: !!gone };
      await sleep(500);
    }
    throw new Error(`Timed out after ${timeoutMs} ms waiting for ${text ? `the text "${text}"` : selector}${gone ? ' to go away' : ''}.`);
  },
  evaluate: async ({ tabId, expression }) => {
    if (!expression) throw new Error('Give an expression.');
    await attach(tabId);
    const value = await evaluate(tabId, expression);
    return { value: value === undefined ? null : value };
  },
  dialog: async ({ tabId, accept = true, promptText }) => {
    const state = await attach(tabId);
    if (!state.dialog) return { open: false };
    await cdp(tabId, 'Page.handleJavaScriptDialog', { accept: !!accept, ...(promptText ? { promptText } : {}) });
    return { open: false, handled: true };
  },

  upload: async ({ tabId, ref, selector, files, clickRef, clickText }) => {
    if (!clickRef && !clickText) return inPage(tabId, pageUpload, { ref, selector }, files);
    // A site's upload button opens Chrome's file window from a hidden input. Catch
    // that window before it shows and hand the files to the same input.
    await front(tabId);
    const state = await attach(tabId);
    await cdp(tabId, 'DOM.enable');
    await cdp(tabId, 'Page.setInterceptFileChooserDialog', { enabled: true });
    try {
      const opened = new Promise((resolve, reject) => {
        state.chooser = resolve;
        setTimeout(() => reject(new Error('The click did not open a file window. Check that this is the upload button.')), 8000);
      });
      await clickAt(tabId, await pointAt(tabId, { ref: clickRef, text: clickText }));
      const { backendNodeId } = await opened;
      const { object } = await cdp(tabId, 'DOM.resolveNode', { backendNodeId });
      const { exceptionDetails } = await cdp(tabId, 'Runtime.callFunctionOn', {
        objectId: object.objectId,
        arguments: [{ value: files }],
        functionDeclaration: `function (files) {
          const transfer = new DataTransfer();
          for (const file of files) {
            const bytes = Uint8Array.from(atob(file.data), char => char.charCodeAt(0));
            transfer.items.add(new File([bytes], file.name, { type: file.mime }));
          }
          this.files = transfer.files;
          this.dispatchEvent(new Event('input', { bubbles: true }));
          this.dispatchEvent(new Event('change', { bubbles: true }));
        }`,
      });
      if (exceptionDetails) throw new Error(exceptionDetails.exception?.description || 'The files could not be given to the page.');
      return { via: 'upload button', files: files.length };
    } finally {
      state.chooser = null;
      await cdp(tabId, 'Page.setInterceptFileChooserDialog', { enabled: false }).catch(() => {});
    }
  },

  reload_extension: async () => { setTimeout(() => chrome.runtime.reload(), 100); return { reloading: true }; },

  // The extension's fetch sends the signed-in cookies and has no CORS limit;
  // blob: and data: addresses exist only inside the page.
  fetch_file: async ({ tabId, url }) => {
    if (/^https?:/i.test(url)) {
      const response = await fetch(url, { credentials: 'include' });
      if (!response.ok) throw new Error(`Download failed: HTTP ${response.status}.`);
      return { mime: response.headers.get('content-type') || 'application/octet-stream', data: base64Of(await response.arrayBuffer()) };
    }
    await attach(tabId);
    return evaluate(tabId, `(async () => {
      const response = await fetch(${JSON.stringify(url)});
      const blob = await response.blob();
      const data = await new Promise((resolve, reject) => { const reader = new FileReader(); reader.onload = () => resolve(reader.result.split(',')[1]); reader.onerror = reject; reader.readAsDataURL(blob); });
      return { mime: blob.type, data };
    })()`);
  },
};
