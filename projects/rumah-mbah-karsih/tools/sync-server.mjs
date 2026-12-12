#!/usr/bin/env node
// Serves this project's Luau sources to the Studio MCP on localhost, read-only,
// so one short execute_luau call can pull every script into the open place.
//   node projects/rumah-mbah-karsih/tools/sync-server.mjs
// GET /manifest -> JSON list of files with their paths; GET /file?p=<path> -> text.
import { createServer } from 'node:http';
import { readdirSync, readFileSync, statSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const port = Number(process.argv[2] || 34999);
const allowed = ['src', 'build', 'studio-only', 'data'];

function walk(dir, list = []) {
  for (const name of readdirSync(dir)) {
    const full = path.join(dir, name);
    if (statSync(full).isDirectory()) walk(full, list);
    else if (/\.(luau|json)$/.test(name)) list.push(path.relative(root, full).replaceAll('\\', '/'));
  }
  return list;
}

createServer((req, res) => {
  const url = new URL(req.url, 'http://localhost');
  res.setHeader('Content-Type', 'text/plain; charset=utf-8');
  try {
    if (url.pathname === '/manifest') {
      const files = allowed.flatMap(d => { try { return walk(path.join(root, d)); } catch { return []; } });
      res.end(JSON.stringify(files));
      return;
    }
    if (url.pathname === '/file') {
      const rel = String(url.searchParams.get('p') || '');
      const full = path.resolve(root, rel);
      if (!full.startsWith(root + path.sep) || !allowed.includes(rel.split('/')[0])) { res.statusCode = 403; res.end('forbidden'); return; }
      res.end(readFileSync(full, 'utf8'));
      return;
    }
    res.statusCode = 404; res.end('not found');
  } catch (error) { res.statusCode = 500; res.end(String(error.message)); }
}).listen(port, '127.0.0.1', () => console.log(`sync server on http://127.0.0.1:${port}`));
