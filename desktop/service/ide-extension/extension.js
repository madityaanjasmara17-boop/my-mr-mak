// Mr. Mak IDE helper. In a workspace that Mr. Mak opened (setting
// mrmak.chatOnly), it closes the editors, the bottom panel and the secondary
// side bar and shows only the agent chat in place of the file explorer. It puts
// Mr. Mak's brief for the chat on the clipboard and, in Antigravity, sends it to
// the agent until its conversation starts. Elsewhere it does nothing.
const vscode = require('vscode');
const fs = require('fs');
const { conversationStarted, deliverBrief } = require('./deliver');

// The first chat command the IDE has: Antigravity (IDE and VS Code extension),
// Claude Code, then the built-in chat.
const CHAT_COMMANDS = ['antigravity.panel.focus', 'claude-vscode.sidebar.open', 'workbench.action.chat.open'];
const run = (id, ...args) => Promise.resolve(vscode.commands.executeCommand(id, ...args)).then(() => true, () => false);

async function chatCommand() {
  // A chat extension may register its command a few seconds after startup.
  for (let attempt = 0; attempt < 20; attempt++) {
    const commands = await vscode.commands.getCommands(true);
    const found = CHAT_COMMANDS.find(id => commands.includes(id));
    if (found) return found;
    await new Promise(resolve => setTimeout(resolve, 500));
  }
  return null;
}

// A terminal agent (Claude Code with Claude in Chrome) fills the window as an
// editor terminal. The first start creates its conversation with Mr. Mak's
// brief; later starts resume the same conversation.
async function terminalAgent(spec) {
  await run('workbench.action.closeSidebar');
  await run('workbench.action.closeAuxiliaryBar');
  const started = spec.stateFile && fs.existsSync(spec.stateFile);
  const args = [...(spec.args || []), ...(spec.sessionId ? (started ? ['--resume', spec.sessionId] : ['--session-id', spec.sessionId]) : [])];
  // The prompt comes before --add-dir, which takes every following argument.
  if (!started && spec.prompt) args.push(spec.prompt);
  if (spec.readDir) args.push('--add-dir', spec.readDir);
  const terminal = vscode.window.createTerminal({ name: spec.name || 'Agent', shellPath: spec.command, shellArgs: args, cwd: vscode.workspace.workspaceFolders?.[0]?.uri, location: vscode.TerminalLocation.Editor });
  terminal.show();
  if (spec.stateFile && !started) try { fs.writeFileSync(spec.stateFile, new Date().toISOString()); } catch { /* It starts a new conversation next time. */ }
}

async function chatOnly(manual = false) {
  const config = vscode.workspace.getConfiguration('mrmak');
  if (!config.get('chatOnly') && !manual) return;
  await run('workbench.action.closeAllEditors');
  await run('workbench.action.closePanel');
  const spec = config.get('terminal');
  if (spec && spec.command) { await terminalAgent(spec); return; }
  const chat = await chatCommand();
  if (chat && /antigravity/i.test(vscode.env.appName)) {
    // Antigravity IDE keeps its agent in the secondary side bar: hide the file
    // explorer and let the chat fill the window.
    await run(chat);
    await run('workbench.action.closeSidebar');
    await run('workbench.action.maximizeAuxiliaryBar');
  } else if (chat) {
    // Elsewhere the chat replaces the explorer in the primary side bar.
    await run('workbench.action.closeAuxiliaryBar');
    await run(chat);
  } else vscode.window.showWarningMessage('Mr. Mak: no agent chat found in this IDE. Install or enable the Antigravity extension.');
  const brief = config.get('briefFile');
  if (!manual && brief && fs.existsSync(brief)) {
    const text = fs.readFileSync(brief, 'utf8');
    // Once per chat: reopening the window must not send it, or replace the user's clipboard, again.
    try { fs.renameSync(brief, `${brief}.used`); } catch { /* Read-only folder: it is delivered again next time. */ }
    await deliver(text, config.get('chatName') || 'this chat', config.get('sendDelay'));
  }
}

// The brief is on the clipboard at once; Antigravity also gets it as the first
// message of the window's chat, sent until a conversation starts.
async function deliver(text, name, delay) {
  await vscode.env.clipboard.writeText(text);
  const send = await agentSender();
  if (!send) {
    vscode.window.showInformationMessage(`Mr. Mak: the brief for "${name}" is on the clipboard. Click the chat box, paste (Ctrl+V) and press Enter.`);
    return;
  }
  const status = vscode.window.setStatusBarMessage(`Mr. Mak: sending the brief for "${name}" to the agent…`);
  const sent = await deliverBrief({ send: () => send(text), started: conversationStarted(), first: Number(delay) >= 0 ? Number(delay) : 3000 }).catch(() => false);
  status.dispose();
  if (sent !== false) {
    vscode.window.setStatusBarMessage(`Mr. Mak: the brief for "${name}" was sent to the agent.`, 15000);
    return;
  }
  // The user may have copied something else meanwhile.
  await vscode.env.clipboard.writeText(text);
  const choice = await vscode.window.showWarningMessage(`Mr. Mak: the agent did not take the brief for "${name}". Send it again, or paste it (Ctrl+V, already on the clipboard) and press Enter.`, 'Send again', 'Copy again');
  if (choice === 'Send again') await (await agentSender())?.(text);
  else if (choice === 'Copy again') await vscode.env.clipboard.writeText(text);
}

// Antigravity IDE's way to send a message to its agent panel. Antigravity 1.107's
// panel (Jetski) takes it through antigravity.addContext, which waits for the
// panel and pastes into its chat box, and antigravity.triggerSend, which sends
// it; the extension API and the older command reach only the earlier panel.
async function agentSender() {
  if (!/antigravity/i.test(vscode.env.appName)) return null;
  const commands = await vscode.commands.getCommands(true);
  if (commands.includes('antigravity.addContext') && commands.includes('antigravity.triggerSend')) {
    let pasted = false;
    return async text => {
      // A retry only sends again: pasting twice would put the brief in the box twice.
      if (!pasted) pasted = await run('antigravity.addContext', text);
      if (!pasted) return;
      await new Promise(resolve => setTimeout(resolve, 1000));
      await run('antigravity.triggerSend');
    };
  }
  const api = vscode.antigravityExtensibility;
  if (typeof api?.sendToAgentPanel === 'function') return text => Promise.resolve(api.sendToAgentPanel({ message: text, autoSend: true })).catch(() => {});
  if (!commands.includes('antigravity.sendPromptToAgentPanel')) return null;
  return text => run('antigravity.sendPromptToAgentPanel', text);
}

function activate(context) {
  context.subscriptions.push(vscode.commands.registerCommand('mrmak.chatOnly', () => chatOnly(true)));
  setTimeout(() => { chatOnly().catch(() => {}); }, 800);
}

module.exports = { activate, deactivate() {} };
