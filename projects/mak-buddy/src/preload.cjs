'use strict';
// The only bridge between the pages and the app: named calls, no Node access.
const { contextBridge, ipcRenderer } = require('electron');

const on = channel => callback => {
  const listener = (_event, payload) => callback(payload);
  ipcRenderer.on(channel, listener);
  return () => ipcRenderer.removeListener(channel, listener);
};
const call = name => (...args) => ipcRenderer.invoke(name, ...args);
const tell = name => (...args) => ipcRenderer.send(name, ...args);

contextBridge.exposeInMainWorld('buddy', {
  state: call('state'),
  onState: on('state'), onPerform: on('perform'), onThinking: on('thinking'), onNotice: on('notice'), onPlay: on('play'),
  onMotionStart: on('motion-start'), onMotionEnd: on('motion-end'), onTab: on('tab'), onProgress: on('progress'),
  ignore: tell('ignore'), focusable: tell('focusable'), dragStart: tell('drag-start'), dragEnd: tell('drag-end'),
  walk: call('walk'), walkStop: tell('walk-stop'), openPanel: tell('open-panel'), closePanel: tell('close-panel'),
  react: tell('react'), models: call('models'), ask: call('ask'), say: call('say'), preview: tell('preview'),
  saveSettings: call('settings-save'), autostart: call('autostart'),
  createCharacter: call('char-create'), saveCutout: call('char-cutout'), saveCharacter: call('char-save'), removeCharacter: call('char-remove'),
  importAnimation: call('anim-import'), removeAnimation: call('anim-remove'), requestAnimation: call('anim-request'),
  voiceRun: call('voice-run'), playLine: call('play-line'),
  quit: tell('quit'),
});
