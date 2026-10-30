// Delivers Mr. Mak's brief as the first message of an Antigravity agent chat.
// The agent panel loads about half a minute after a cold window opens
// (2026-10-30) and Antigravity's commands report success whether or not the
// message arrived. So each try is checked against the agent's conversation
// store: a new conversation means the brief arrived, and only then it stops.
const fs = require('fs');
const os = require('os');
const path = require('path');

// Where Antigravity keeps one entry per conversation.
const conversationFolders = (home = os.homedir()) => [path.join(home, '.gemini', 'antigravity', 'conversations'), path.join(home, '.gemini', 'antigravity', 'brain')];

const entries = folder => { try { return fs.readdirSync(folder).filter(name => !/-(wal|shm|journal)$/.test(name)); } catch { return null; } };

// A check that is true once a conversation appears that was not there when it
// was made, or null when the store cannot be read (then nothing can be checked).
function conversationStarted(folders = conversationFolders()) {
  const before = folders.map(folder => [folder, entries(folder)]).filter(([, names]) => names);
  if (!before.length) return null;
  return () => before.some(([folder, names]) => (entries(folder) || []).some(name => !names.includes(name)));
}

// Sends after `first` ms, then watches for `every` ms and sends again while no
// conversation started, until `until` ms have passed. Without a check it sends
// once, since a second send could arrive as a second message.
async function deliverBrief({ send, started, wait = ms => new Promise(resolve => setTimeout(resolve, ms)), first = 8000, every = 15000, until = 180000 }) {
  await wait(first);
  if (!started) { await send(); return null; }
  for (let elapsed = first; ; ) {
    if (started()) return true;
    await send();
    for (let watched = 0; watched < every; watched += 1000) {
      await wait(1000);
      if (started()) return true;
    }
    elapsed += every;
    if (elapsed >= until) return false;
  }
}

module.exports = { conversationFolders, conversationStarted, deliverBrief };
