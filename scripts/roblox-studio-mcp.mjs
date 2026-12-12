// Roblox Studio MCP bridge for OpenCode.
//
// Studio ships its own MCP server (`StudioMCP.exe`, next to RobloxStudioBeta.exe)
// plus a launcher at %LOCALAPPDATA%\Roblox\mcp.bat. The exe path changes on every
// Studio update, so this wrapper finds the right one, starts it with the Roblox
// folder as its working directory and pipes stdio straight through.
//
// MCP_BRIDGE=roblox-studio   (handled here, no protocol code)
// Override the exe with ROBLOX_STUDIO_MCP=/path/to/StudioMCP.exe.

import { spawn } from 'node:child_process';
import { existsSync, readFileSync, readdirSync, statSync } from 'node:fs';
import { join } from 'node:path';

const robloxDir = join(process.env.LOCALAPPDATA || '', 'Roblox');
const exeName = 'StudioMCP.exe';

function fromEnv() {
  const forced = process.env.ROBLOX_STUDIO_MCP;
  return forced && existsSync(forced) ? forced : null;
}

// mcp.bat is rewritten by Studio on every update and names the matching build.
function fromMcpBat() {
  const bat = join(robloxDir, 'mcp.bat');
  if (!existsSync(bat)) return null;
  const match = readFileSync(bat, 'utf8').match(/[A-Za-z]:\\[^"\r\n]*StudioMCP\.exe/i);
  if (!match) return null;
  const exe = match[0].replace(/\\\\/g, '\\');
  return existsSync(exe) ? exe : null;
}

// Fallback: newest build that actually carries the server.
function newestInstalled() {
  const versions = join(robloxDir, 'Versions');
  if (!existsSync(versions)) return null;
  const found = [];
  for (const name of readdirSync(versions)) {
    const exe = join(versions, name, exeName);
    try {
      if (statSync(exe).isFile()) found.push({ exe, mtime: statSync(exe).mtimeMs });
    } catch {}
  }
  found.sort((a, b) => b.mtime - a.mtime);
  return found[0]?.exe ?? null;
}

const exe = fromEnv() ?? fromMcpBat() ?? newestInstalled();
if (!exe) {
  console.error(`[roblox-studio] ${exeName} not found - open Roblox Studio once so it installs its MCP server.`);
  process.exit(1);
}

const child = spawn(exe, [], { cwd: robloxDir, stdio: ['pipe', 'pipe', 'pipe'] });

child.stdout.pipe(process.stdout);
child.stderr.pipe(process.stderr);
process.stdin.pipe(child.stdin);

process.stdin.on('end', () => child.stdin.end());
child.on('error', (error) => {
  console.error(`[roblox-studio] ${error.message}`);
  process.exit(1);
});
child.on('exit', (code, signal) => {
  if (signal) console.error(`[roblox-studio] stopped by ${signal}`);
  process.exit(code ?? 0);
});

for (const signal of ['SIGINT', 'SIGTERM']) {
  process.on(signal, () => {
    child.kill();
    process.exit(0);
  });
}
