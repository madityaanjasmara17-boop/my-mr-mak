'use strict';
// A small control API on 127.0.0.1 so an AI CLI or a script can make the
// character speak or play an animation (bin/buddy.mjs is its command line).
// The port and a fresh token are written to data/api.json. Requests that carry
// an Origin header are refused, so no web page can reach it.
const crypto = require('node:crypto');
const fs = require('node:fs');
const http = require('node:http');
const path = require('node:path');

function start({ dataDir, routes }) {
  const token = crypto.randomBytes(24).toString('hex');
  const infoFile = path.join(dataDir, 'api.json');

  const server = http.createServer(async (request, response) => {
    const reply = (code, body) => {
      const text = JSON.stringify(body);
      response.writeHead(code, { 'content-type': 'application/json; charset=utf-8', 'content-length': Buffer.byteLength(text), 'cache-control': 'no-store' });
      response.end(text);
    };
    try {
      if (request.headers.origin || request.headers['sec-fetch-site']) return reply(403, { error: 'Browser requests are not allowed.' });
      const given = Buffer.from(String(request.headers['x-buddy-token'] || ''));
      if (given.length !== token.length || !crypto.timingSafeEqual(given, Buffer.from(token))) return reply(401, { error: 'Wrong or missing token.' });
      const name = new URL(request.url, 'http://127.0.0.1').pathname.replace(/^\/+|\/+$/g, '');
      const route = routes[`${request.method} ${name}`];
      if (!route) return reply(404, { error: `Unknown request: ${request.method} /${name}` });
      let body = {};
      if (request.method === 'POST') {
        const chunks = []; let size = 0;
        for await (const chunk of request) { size += chunk.length; if (size > 262144) return reply(413, { error: 'The request is too large.' }); chunks.push(chunk); }
        const text = Buffer.concat(chunks).toString('utf8').trim();
        if (text) body = JSON.parse(text);
        if (!body || typeof body !== 'object' || Array.isArray(body)) return reply(400, { error: 'Send a JSON object.' });
      }
      reply(200, (await route(body)) ?? { ok: true });
    } catch (error) {
      reply(error instanceof SyntaxError ? 400 : 500, { error: String(error && error.message || error) });
    }
  });

  server.listen(0, '127.0.0.1', () => {
    fs.mkdirSync(dataDir, { recursive: true });
    fs.writeFileSync(infoFile, `${JSON.stringify({ port: server.address().port, token, pid: process.pid }, null, 2)}\n`, { mode: 0o600 });
  });
  const close = () => { try { fs.rmSync(infoFile, { force: true }); } catch { /* Nothing to remove. */ } server.close(); };
  return { close };
}

module.exports = { start };
