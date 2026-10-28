// The terminal of an IDE chat tab. The conversation itself runs in the IDE;
// this tab opens it, shows how, and reopens it on Enter.
import { spawn } from 'node:child_process';

const args = Object.fromEntries(process.argv.slice(2).reduce((pairs, value, index, list) => value.startsWith('--') ? [...pairs, [value.slice(2), list[index + 1]?.startsWith('--') || index + 1 >= list.length ? true : list[index + 1]]] : pairs, []));
const pink = text => `\x1b[38;2;240;160;176m${text}\x1b[0m`, dim = text => `\x1b[2m${text}\x1b[0m`;

function open() {
  // Electron runs as plain Node whenever ELECTRON_RUN_AS_NODE is set, even empty.
  const env = Object.fromEntries(Object.entries(process.env).filter(([name]) => !/^(ELECTRON_RUN_AS_NODE|VSCODE_(DEV|CWD|IPC_HOOK.*|PID|NLS_CONFIG|HANDLES_.*|ESM_ENTRYPOINT|CODE_CACHE_PATH|CRASH_REPORTER.*))$/i.test(name)));
  const child = spawn(args.exe, [args.workspace], { detached: true, stdio: 'ignore', env });
  child.on('error', error => process.stdout.write(`\r\nCould not open ${args.label}: ${error.message}\r\n`));
  child.unref();
  process.stdout.write(`\r\n${pink('●')} Opened in ${args.label} at ${new Date().toLocaleTimeString()}.\r\n`);
}

process.stdout.write([
  '', pink(`  ${args.name}`), `  This chat runs in ${args.label}, with only the agent chat on screen.`, '',
  '  • The first time, Mr. Mak\'s brief is on the clipboard: paste it into the chat (Ctrl+V) and press Enter.',
  '  • Google Flow, Hunyuan 3D and ElevenLabs open in the IDE\'s browser. Sign in there once; it stays signed in.',
  '  • Get the file explorer back with Ctrl+Shift+E, or run "Mr. Mak: Show Only the Agent Chat" to hide it again.', '',
  dim('  Enter: open or bring back the IDE window   ·   Ctrl+C: close this tab\'s helper'), '',
].join('\r\n'));
if (args.open === true) open();
if (process.stdin.isTTY) process.stdin.setRawMode(true);
process.stdin.resume();
process.stdin.on('data', data => {
  const text = data.toString();
  if (text.includes('\x03')) process.exit(0);
  if (text.includes('\r') || text.includes('\n')) open();
});
