'use strict';
// How to connect an AI app to this browser's MCP server, and a prompt the
// user can paste into any AI agent so it finds and installs the server by
// itself. The prompt holds no path: the agent looks it up on its own machine.

const path = require('node:path');

const NAME = 'adfree-browser';

/** Absolute path of mcp/server.mjs (outside app.asar in the installed app). */
function serverPath() {
  const inAsar = __dirname.includes(`${path.sep}app.asar${path.sep}`);
  const root = path.resolve(__dirname, '..');
  return inAsar ? path.join(root.replace(`${path.sep}app.asar`, `${path.sep}app.asar.unpacked`), 'mcp', 'server.mjs') : path.join(root, 'mcp', 'server.mjs');
}

function mcpInfo() {
  const server = serverPath();
  const q = `"${server}"`;
  const json = JSON.stringify({ mcpServers: { [NAME]: { command: 'node', args: [server] } } }, null, 2);
  const commands = {
    claudeCode: `claude mcp add ${NAME} --scope user -- node ${q}`,
    codex: `codex mcp add ${NAME} -- node ${q}`,
    gemini: `gemini mcp add ${NAME} node ${q}`,
  };

  const prompt = `Pasang MCP server "${NAME}" milik browser AdFree Browser di komputer ini, lalu pastikan bisa dipakai. Cari sendiri lokasi file servernya; jangan tanya saya path-nya kecuali benar-benar tidak ketemu.

1. Temukan file server (namanya server.mjs, di dalam folder "mcp"):
   a. Paling cepat: baca file launch.json di folder data AdFree Browser. Field "server" berisi path lengkap server.mjs.
      - Windows: %APPDATA%\\adfree-browser\\launch.json
      - macOS: ~/Library/Application Support/adfree-browser/launch.json
      - Linux: ~/.config/adfree-browser/launch.json
      (File ini dibuat setiap kali AdFree Browser dibuka. Kalau belum ada, minta saya membuka AdFree Browser sekali, atau lanjut ke langkah b.)
   b. Kalau tidak ada: cari file mcp/server.mjs di folder instalasi "AdFree Browser" (aplikasi terpasang: resources/app.asar.unpacked/mcp/server.mjs) atau di folder proyek bernama "adfree-browser". Pastikan isinya memuat teks "MCP server (stdio, JSON-RPC) for AdFree Browser".
2. Daftarkan dengan cara resmi aplikasi tempat kamu berjalan, cakupan pengguna/global, transport stdio, command "node", argumen = path lengkap server.mjs dari langkah 1:
   - Claude Code: claude mcp add ${NAME} --scope user -- node "<path server.mjs>"
   - Codex CLI: codex mcp add ${NAME} -- node "<path server.mjs>"  (atau [mcp_servers.${NAME}] di ~/.codex/config.toml)
   - Gemini CLI: gemini mcp add ${NAME} node "<path server.mjs>"
   - Claude Desktop, Cursor, Windsurf, Cline, dan aplikasi lain dengan "mcpServers": gabungkan {"mcpServers":{"${NAME}":{"command":"node","args":["<path server.mjs>"]}}} ke file konfigurasi MCP-nya.
   - VS Code (Copilot): {"servers":{"${NAME}":{"type":"stdio","command":"node","args":["<path server.mjs>"]}}} di mcp.json pengguna.
   Butuh Node.js 18+ di PATH (cek dengan node --version).
3. Jangan hapus atau ubah MCP server lain. Jika "${NAME}" sudah ada dengan path lama, perbarui path-nya saja.
4. Jika tool baru muncul hanya setelah restart/reload, beri tahu saya langkahnya.
5. Uji dengan tool browser_state (server membuka AdFree Browser sendiri bila belum terbuka) dan laporkan hasilnya singkat.

Cara memakai tool-nya nanti: browser_state untuk melihat jendela, tab dan akun; browser_open / browser_navigate untuk membuka halaman; browser_read untuk membaca isi; browser_screenshot untuk melihat; browser_click / browser_type / browser_key / browser_scroll untuk berinteraksi. Jangan pernah mengetik sandi, kode OTP atau data pembayaran; minta saya melakukannya sendiri.`;

  return { name: NAME, server, commands, json, prompt };
}

module.exports = { mcpInfo, serverPath, NAME };
