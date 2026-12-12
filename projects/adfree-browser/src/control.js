'use strict';
// Local control API for AI agents (used by mcp/server.mjs). Listens on
// 127.0.0.1 only, on a random port, and every call needs the token that is
// written next to the browser's data in mcp.json (readable only by this user).

const fs = require('node:fs');
const path = require('node:path');
const http = require('node:http');
const crypto = require('node:crypto');

class ControlServer {
  constructor(file, handlers, log) {
    this.file = file;
    this.handlers = handlers;
    this.log = log;
    this.server = null;
  }

  get running() { return Boolean(this.server); }

  start() {
    if (this.server) return Promise.resolve();
    this.token = crypto.randomBytes(24).toString('hex');
    return new Promise((resolve) => {
      this.server = http.createServer((req, res) => this.handle(req, res));
      this.server.listen(0, '127.0.0.1', () => {
        const { port } = this.server.address();
        fs.mkdirSync(path.dirname(this.file), { recursive: true });
        fs.writeFileSync(this.file, JSON.stringify({ port, token: this.token, pid: process.pid }, null, 2), { mode: 0o600 });
        this.log('MCP control API on port', port);
        resolve();
      });
    });
  }

  stop() {
    if (!this.server) return;
    this.server.close();
    this.server = null;
    try { fs.rmSync(this.file, { force: true }); } catch { /* gone */ }
  }

  async handle(req, res) {
    const reply = (status, body) => {
      res.writeHead(status, { 'Content-Type': 'application/json; charset=utf-8' });
      res.end(JSON.stringify(body));
    };
    // Browsers send an Origin header; a web page must never reach this API.
    if (req.headers.origin || req.headers.authorization !== `Bearer ${this.token}`) return reply(403, { error: 'forbidden' });
    const name = (req.url || '').replace(/^\/api\//, '').split('?')[0];
    const fn = this.handlers[name];
    if (req.method !== 'POST' || typeof fn !== 'function') return reply(404, { error: `unknown command ${name}` });
    let raw = '';
    for await (const chunk of req) raw += chunk;
    try {
      const args = raw ? JSON.parse(raw) : {};
      reply(200, { ok: true, result: await fn(args) });
    } catch (e) {
      reply(200, { ok: false, error: e.message || String(e) });
    }
  }
}

module.exports = { ControlServer };
