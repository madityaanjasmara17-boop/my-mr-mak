// What the native host, the AI clients and the installer share.
import { createHash } from 'node:crypto';
import os from 'node:os';
import path from 'node:path';

export const HOST_NAME = 'com.mrmak.chrome_bridge';
export const EXTENSION_ID = 'phcpgkhpfjckifplfmmofggafcpkgedh';
export const MCP_NAME = 'mrmak-chrome';

export const stateDir = (env = process.env) => env.MRMAK_CHROME_DIR || path.join(os.homedir(), '.mrmak-chrome-bridge');
export const tokenFile = (env = process.env) => path.join(stateDir(env), 'token');

// One pipe per user. No TCP port, so web pages cannot reach it.
export function pipePath(env = process.env) {
  if (env.MRMAK_CHROME_PIPE) return env.MRMAK_CHROME_PIPE;
  const user = createHash('sha256').update(os.userInfo().username).digest('hex').slice(0, 12);
  return process.platform === 'win32' ? `\\\\.\\pipe\\mrmak-chrome-bridge-${user}` : path.join(os.tmpdir(), `mrmak-chrome-bridge-${user}.sock`);
}

// Chrome native messaging: a 32-bit little-endian length, then JSON.
export function encodeFrame(value) {
  const body = Buffer.from(JSON.stringify(value), 'utf8');
  const head = Buffer.alloc(4);
  head.writeUInt32LE(body.length, 0);
  return Buffer.concat([head, body]);
}

export function frameReader(onMessage) {
  let buffer = Buffer.alloc(0);
  return chunk => {
    buffer = buffer.length ? Buffer.concat([buffer, chunk]) : chunk;
    while (buffer.length >= 4) {
      const size = buffer.readUInt32LE(0);
      if (buffer.length < 4 + size) return;
      const body = buffer.subarray(4, 4 + size);
      buffer = buffer.subarray(4 + size);
      onMessage(JSON.parse(body.toString('utf8')));
    }
  };
}

// Between clients and the host: one JSON document per line.
export function lineReader(onLine) {
  let pending = '';
  return chunk => {
    pending += chunk.toString('utf8');
    let index;
    while ((index = pending.indexOf('\n')) >= 0) {
      const line = pending.slice(0, index);
      pending = pending.slice(index + 1);
      if (line.trim()) onLine(line);
    }
  };
}

// Chrome accepts at most 1 MB from a native host in one message.
const PART_SIZE = 700000;
export function toExtensionFrames(message, partId) {
  const text = JSON.stringify(message);
  if (Buffer.byteLength(text, 'utf8') < PART_SIZE) return [encodeFrame(message)];
  const parts = [];
  for (let i = 0; i < text.length; i += PART_SIZE / 2) parts.push(text.slice(i, i + PART_SIZE / 2));
  return parts.map((data, i) => encodeFrame({ part: partId, i, n: parts.length, data }));
}
