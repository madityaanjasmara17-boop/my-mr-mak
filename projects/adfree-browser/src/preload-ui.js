'use strict';
const { contextBridge, ipcRenderer } = require('electron');

const send = (ch) => (...args) => ipcRenderer.send(ch, ...args);

contextBridge.exposeInMainWorld('browser', {
  onState: (fn) => ipcRenderer.on('state', (_e, s) => fn(s)),
  onFocusAddress: (fn) => ipcRenderer.on('focus-address', (_e, text) => fn(text)),
  onOpenFind: (fn) => ipcRenderer.on('open-find', () => fn()),
  onFindResult: (fn) => ipcRenderer.on('find-result', (_e, r) => fn(r)),
  ready: send('ui:ready'),
  newTab: send('ui:new-tab'),
  closeTab: send('ui:close-tab'),
  activateTab: send('ui:activate-tab'),
  muteTab: send('ui:mute-tab'),
  navigate: send('ui:navigate'),
  back: send('ui:back'),
  forward: send('ui:forward'),
  reload: send('ui:reload'),
  home: send('ui:home'),
  toggleSite: send('ui:toggle-site'),
  bookmark: send('ui:bookmark'),
  profileMenu: send('ui:profile-menu'),
  mainMenu: send('ui:main-menu'),
  downloads: send('ui:downloads'),
  find: send('ui:find'),
  findStop: send('ui:find-stop'),
  newWindow: send('ui:new-window'),
  dropdown: send('ui:dropdown'),
  removeHistory: send('ui:remove-history'),
  suggest: (text) => ipcRenderer.invoke('ui:suggest', text),
  suggestRemote: (text) => ipcRenderer.invoke('ui:suggest-remote', text),
});
