import { mkdir, readFile, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { inflateRawSync } from 'node:zlib';

const SIG_EOCD = 0x06054b50;
const SIG_CDFH = 0x02014b50;
const SIG_LFH = 0x04034b50;

/**
 * Pure-Node ZIP archive reader (Stored=0 and Deflate=8) with strict Zip-Slip protection.
 * Returns an array of file entries: `{ path, size, compressedSize, method, data }`.
 */
export function readZipBuffer(buffer) {
  if (!Buffer.isBuffer(buffer) || buffer.length < 22) {
    throw Object.assign(new Error('The file is not a valid ZIP archive.'), { status: 400 });
  }
  // Locate End of Central Directory (EOCD) scanning backwards up to max 64 KB comment.
  const minPos = Math.max(0, buffer.length - 22 - 65535);
  let eocdOffset = -1;
  for (let pos = buffer.length - 22; pos >= minPos; pos--) {
    if (buffer.readUInt32LE(pos) === SIG_EOCD) {
      const commentLen = buffer.readUInt16LE(pos + 20);
      if (pos + 22 + commentLen === buffer.length) {
        eocdOffset = pos;
        break;
      }
    }
  }
  if (eocdOffset < 0) {
    throw Object.assign(new Error('ZIP central directory could not be found. The archive may be corrupted.'), { status: 400 });
  }

  const totalEntries = buffer.readUInt16LE(eocdOffset + 10);
  const cdSize = buffer.readUInt32LE(eocdOffset + 12);
  const cdOffset = buffer.readUInt32LE(eocdOffset + 16);
  if (cdOffset + cdSize > buffer.length) {
    throw Object.assign(new Error('ZIP central directory exceeds archive size.'), { status: 400 });
  }

  const entries = [];
  let cursor = cdOffset;
  for (let i = 0; i < totalEntries && cursor + 46 <= cdOffset + cdSize; i++) {
    if (buffer.readUInt32LE(cursor) !== SIG_CDFH) {
      throw Object.assign(new Error('Invalid ZIP central directory entry.'), { status: 400 });
    }
    const flags = buffer.readUInt16LE(cursor + 8);
    const method = buffer.readUInt16LE(cursor + 10);
    const compressedSize = buffer.readUInt32LE(cursor + 20);
    const uncompressedSize = buffer.readUInt32LE(cursor + 24);
    const nameLen = buffer.readUInt16LE(cursor + 28);
    const extraLen = buffer.readUInt16LE(cursor + 30);
    const commentLen = buffer.readUInt16LE(cursor + 32);
    const localHeaderOffset = buffer.readUInt32LE(cursor + 42);

    const rawName = buffer.subarray(cursor + 46, cursor + 46 + nameLen);
    // Bit 11 indicates UTF-8 encoding; most modern zip tools write UTF-8 even without it.
    const name = rawName.toString((flags & 0x0800) ? 'utf8' : 'utf8').replace(/\\/g, '/');
    cursor += 46 + nameLen + extraLen + commentLen;

    // Skip directories and OS metadata junk.
    if (!name || name.endsWith('/')) continue;
    const clean = sanitizeZipEntryPath(name);
    if (!clean) continue;
    if (clean.startsWith('__MACOSX/') || /(?:^|\/)(?:\.DS_Store|Thumbs\.db)$/i.test(clean)) continue;

    if (localHeaderOffset + 30 > buffer.length || buffer.readUInt32LE(localHeaderOffset) !== SIG_LFH) {
      throw Object.assign(new Error(`Corrupted ZIP local header for "${clean}".`), { status: 400 });
    }
    const lfhNameLen = buffer.readUInt16LE(localHeaderOffset + 26);
    const lfhExtraLen = buffer.readUInt16LE(localHeaderOffset + 28);
    const dataStart = localHeaderOffset + 30 + lfhNameLen + lfhExtraLen;
    const dataEnd = dataStart + compressedSize;
    if (dataEnd > buffer.length) {
      throw Object.assign(new Error(`Truncated ZIP payload for "${clean}".`), { status: 400 });
    }
    const compressed = buffer.subarray(dataStart, dataEnd);
    let data;
    if (method === 0) {
      data = Buffer.from(compressed);
    } else if (method === 8) {
      data = inflateRawSync(compressed);
    } else {
      throw Object.assign(new Error(`Unsupported ZIP compression method (${method}) for "${clean}".`), { status: 400 });
    }
    entries.push({ path: clean, size: uncompressedSize || data.length, compressedSize, method, data });
  }
  return entries;
}

/**
 * Strips any single top-level wrapper directory if every entry lives inside it
 * (common when users zip a folder instead of its contents).
 */
export function stripCommonTopFolder(entries) {
  if (!entries.length) return entries;
  const parts = entries.map(entry => entry.path.split('/'));
  if (parts.some(p => p.length < 2)) return entries;
  const first = parts[0][0];
  if (parts.every(p => p[0] === first)) {
    return entries.map(entry => ({ ...entry, path: entry.path.slice(first.length + 1) }));
  }
  return entries;
}

export function sanitizeZipEntryPath(rawPath) {
  const normalized = String(rawPath || '').replace(/\\/g, '/').replace(/^\/+/, '');
  const segments = normalized.split('/').filter(Boolean);
  if (!segments.length) return null;
  for (const seg of segments) {
    if (seg === '.' || seg === '..' || seg.includes(':') || /[\x00-\x1f]/.test(seg)) {
      throw Object.assign(new Error(`Unsafe path inside ZIP archive: "${rawPath}".`), { status: 400 });
    }
  }
  return segments.join('/');
}

export async function readZipFile(zipPath) {
  const buffer = await readFile(zipPath);
  return readZipBuffer(buffer);
}

export async function writeZipEntries(entries, destinationDir) {
  const root = path.resolve(destinationDir);
  await mkdir(root, { recursive: true });
  const written = [];
  for (const entry of entries) {
    const target = path.resolve(root, ...entry.path.split('/'));
    if (!target.startsWith(root + path.sep) && target !== root) {
      throw Object.assign(new Error(`Refused to extract outside target directory: ${entry.path}`), { status: 400 });
    }
    await mkdir(path.dirname(target), { recursive: true });
    await writeFile(target, entry.data);
    written.push({ path: entry.path, target, size: entry.data.length });
  }
  return written;
}
