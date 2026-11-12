import { readFile, stat, writeFile } from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { parse as parseEnv } from 'dotenv';

// Keys the Settings → API keys panel can store in the repository .env (Git
// ignores it). A value never leaves the service: the UI only sees whether a key
// is set and its last four characters.
export const API_KEYS = [
  { name: 'ROBLOX_OPEN_CLOUD_API_KEY', label: 'Roblox Open Cloud', note: 'Uploads models, meshes, audio and images with scripts/roblox-upload.mjs.' },
  { name: 'ROBLOX_CREATOR_ID', label: 'Roblox creator ID', note: 'Your user ID (or group ID) that owns uploaded assets.', plain: true },
  { name: 'ROBLOX_CREATOR_TYPE', label: 'Roblox creator type', note: 'user or group. Blank means user.', plain: true },
  { name: 'ROBLOX_UNIVERSE_ID', label: 'Roblox universe ID', note: 'Optional: the experience scripts publish to.', plain: true },
  { name: 'ELEVENLABS_API_KEY', label: 'ElevenLabs', note: 'Songs, music and sound effects are made through the ElevenLabs API (npm run voices). Character voices are made on the MiniMax Audio website and need no key.' },
  { name: 'OPENAI_API_KEY', label: 'OpenAI', note: 'Mr. Mak voice and OpenAI speech-to-text.' },
  { name: 'OPENROUTER_API_KEY', label: 'OpenRouter', note: 'Optional speech-to-text provider.' },
  { name: 'FAL_KEY', label: 'fal.ai', note: 'Only used when you ask for fal.ai generation.' },
  { name: 'GOOGLE_API_KEY', label: 'Google API key', note: 'Google Cloud key (AIza…) for Google APIs that accept a key, such as Gemini. Saving Colab history to Google Drive uses your signed-in account, not this key.' },
];

const known = new Map(API_KEYS.map(item => [item.name, item]));
const hint = (value, plain) => !value ? null : plain ? value : value.length <= 8 ? '••••' : `••••${value.slice(-4)}`;

// The Roblox key may already live outside the repository, encrypted with DPAPI.
export const robloxKeyFile = () => path.join(os.homedir(), '.roblox-opencloud', 'apikey.dpapi');

export class ApiKeys {
  constructor(repo, changed = () => {}) { this.file = path.join(repo, '.env'); this.changed = changed; this.writes = Promise.resolve(); }
  async values() { return parseEnv(await readFile(this.file, 'utf8').catch(() => '')); }
  async list() {
    const values = await this.values();
    const dpapi = await stat(robloxKeyFile()).then(info => info.isFile(), () => false);
    return API_KEYS.map(({ name, label, note, plain }) => {
      const value = values[name] || '';
      const external = !value && name === 'ROBLOX_OPEN_CLOUD_API_KEY' && dpapi;
      return { name, label, note, plain: !!plain, configured: !!value || external, hint: external ? 'Encrypted file in ~/.roblox-opencloud' : hint(value, plain) };
    });
  }
  // Replaces or appends one NAME=value line and keeps every other line and comment.
  set(name, value) {
    const operation = this.writes.catch(() => {}).then(async () => {
      const item = known.get(name);
      if (!item) throw Object.assign(new Error('Choose one of the listed keys.'), { status: 400 });
      const clean = typeof value === 'string' ? value.trim() : '';
      if (clean.length > 4096 || /[\r\n\x00]/.test(clean)) throw Object.assign(new Error('Paste the key on one line.'), { status: 400 });
      if (name === 'ROBLOX_CREATOR_TYPE' && clean && !['user', 'group'].includes(clean.toLowerCase())) throw Object.assign(new Error('Use user or group.'), { status: 400 });
      if (['ROBLOX_CREATOR_ID', 'ROBLOX_UNIVERSE_ID'].includes(name) && clean && !/^\d{1,20}$/.test(clean)) throw Object.assign(new Error('Use the numeric ID.'), { status: 400 });
      const source = await readFile(this.file, 'utf8').catch(() => '');
      const line = clean ? `${name}=${/[\s#"'`]/.test(clean) ? JSON.stringify(clean) : clean}` : `${name}=`;
      const lines = source ? source.replace(/\r\n/g, '\n').replace(/\n$/, '').split('\n') : [];
      const index = lines.findIndex(entry => new RegExp(`^\\s*(?:export\\s+)?${name}\\s*=`).test(entry));
      if (index >= 0) lines[index] = line; else lines.push(line);
      await writeFile(this.file, `${lines.join('\n')}\n`, { mode: 0o600 });
      this.changed();
      return (await this.list()).find(entry => entry.name === name);
    });
    this.writes = operation;
    return operation;
  }
}
