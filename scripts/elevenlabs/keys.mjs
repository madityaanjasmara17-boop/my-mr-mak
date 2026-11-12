// Pool of ElevenLabs API keys with rotation.
//
// Every ElevenLabs call goes through withKey(): it uses the current key and,
// when ElevenLabs says that key's credits are used up (quota_exceeded), writes
// the key into the "habis" log with the moment, moves to the next usable key and
// tries the same request again. On the 1st of every month the log is emptied
// and those keys join the rotation again. A key ElevenLabs refuses outright
// (invalid, missing permission, unusual activity) goes into the "ditolak" list,
// which is not emptied on the 1st: remove or replace that key.
//
// Keys live outside the repository in ~/.mrmak/elevenlabs/keys.json (or
// $MRMAK_ELEVENLABS_DIR), with history.jsonl beside it. ELEVENLABS_API_KEY from
// .env.local (made by `elevenlabs onboard`) is part of the pool too. Keys are
// only ever shown as "…last4". The month is read from an internet clock, the same
// one scripts/colab-accounts.mjs uses, so a wrong laptop clock does not matter.

import { createHash } from "node:crypto";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { realNow } from "../colab-accounts.mjs";

// The SDK is large and slow to load on Windows, so it loads only when a request
// is really made.
let sdk = null;
export async function makeClient(apiKey) {
  sdk ??= await import("@elevenlabs/elevenlabs-js");
  return new sdk.ElevenLabsClient({ apiKey });
}

export const stateDir = (env = process.env) =>
  env.MRMAK_ELEVENLABS_DIR || path.join(os.homedir(), ".mrmak", "elevenlabs");
const stateFile = (env) => path.join(stateDir(env), "keys.json");
const historyFile = (env) => path.join(stateDir(env), "history.jsonl");

export const idOfKey = (key) => createHash("sha256").update(key).digest("hex").slice(0, 12);
export const last4 = (key) => `…${key.slice(-4)}`;
const emptyState = () => ({ version: 1, keys: [], current: null, exhausted: [], refused: [], clock: null });

// Year and month in the user's own time zone: the 1st starts at local midnight.
export const monthOf = (ms) => {
  const d = new Date(ms);
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, "0")}`;
};
export const firstOfNextMonth = (ms) => {
  const d = new Date(ms);
  return new Date(d.getFullYear(), d.getMonth() + 1, 1);
};
const tanggal = (value) => new Date(value).toLocaleDateString("id-ID", { dateStyle: "long" });

export function loadState(env = process.env) {
  try {
    return { ...emptyState(), ...JSON.parse(fs.readFileSync(stateFile(env), "utf8")) };
  } catch {
    return emptyState();
  }
}

export function saveState(state, env = process.env) {
  fs.mkdirSync(stateDir(env), { recursive: true });
  const file = stateFile(env);
  const tmp = `${file}.${process.pid}.tmp`;
  fs.writeFileSync(tmp, `${JSON.stringify(state, null, 2)}\n`, { mode: 0o600 });
  fs.renameSync(tmp, file);
}

export function logHistory(event, env = process.env) {
  fs.mkdirSync(stateDir(env), { recursive: true });
  fs.appendFileSync(historyFile(env), `${JSON.stringify({ at: new Date().toISOString(), ...event })}\n`);
}

// All keys in rotation order: the .env.local key first, then the added ones.
export function poolOf(state, env = process.env) {
  const pool = [];
  const envKey = env.ELEVENLABS_API_KEY?.trim();
  if (envKey) pool.push({ id: idOfKey(envKey), key: envKey, source: ".env.local" });
  for (const k of state.keys) if (!pool.some((p) => p.id === k.id)) pool.push({ ...k, source: "pool" });
  return pool;
}

const isExhausted = (state, id) => state.exhausted.some((e) => e.id === id);
const isRefused = (state, id) => state.refused.some((e) => e.id === id);
export const usable = (state, id) => !isExhausted(state, id) && !isRefused(state, id);

// Empties the "habis" log once a new month has started (on or after the 1st).
export function resetMonthly(state, now) {
  const month = monthOf(now);
  const released = state.exhausted.filter((e) => e.month < month);
  state.exhausted = state.exhausted.filter((e) => e.month >= month);
  return released;
}

export async function refresh(env = process.env, options = {}) {
  const state = loadState(env);
  const { now, source } = await realNow(state, options);
  const released = resetMonthly(state, now);
  for (const entry of released) logHistory({ event: "reset", id: entry.id, last4: entry.last4, month: monthOf(now) }, env);
  saveState(state, env);
  return { state, now, source, released };
}

// The current key if it is usable, otherwise the next usable one after it.
export function pickKey(state, pool, skip = new Set()) {
  if (!pool.length) return null;
  const start = Math.max(0, pool.findIndex((p) => p.id === state.current));
  for (let i = 0; i < pool.length; i += 1) {
    const candidate = pool[(start + i) % pool.length];
    if (usable(state, candidate.id) && !skip.has(candidate.id)) return candidate;
  }
  return null;
}

export function recordExhausted(state, entry, now, reason) {
  state.exhausted = state.exhausted.filter((e) => e.id !== entry.id);
  state.exhausted.push({ id: entry.id, last4: last4(entry.key), at: new Date(now).toISOString(), month: monthOf(now), reason });
}

export function recordRefused(state, entry, now, reason) {
  state.refused = state.refused.filter((e) => e.id !== entry.id);
  state.refused.push({ id: entry.id, last4: last4(entry.key), at: new Date(now).toISOString(), reason });
}

// What an ElevenLabs error means for the key that made the request.
export function classify(error) {
  const status = error?.statusCode;
  const text = `${JSON.stringify(error?.body ?? "")} ${error?.message ?? ""}`;
  if (/quota_exceeded|exceeds your quota|credits remaining|insufficient[_ ]credits/i.test(text)) return "exhausted";
  if (status === 429) return "busy";
  // A key without the permission for one endpoint (voices_write, …) still works
  // for the others: report the error, keep the key in the rotation.
  if (/missing the permission|missing_permissions/i.test(text)) return "other";
  if (status === 401) return "refused";
  return "other";
}

const reasonOf = (error) => {
  const detail = error?.body?.detail;
  const message = typeof detail === "string" ? detail : detail?.message ?? detail?.status ?? error?.message;
  return String(message ?? "unknown").slice(0, 300);
};

export function blockedLine(state, pool, now) {
  if (!pool.length) {
    return "BLOCKED: belum ada API key ElevenLabs. Tambah dengan: npm run voices -- keys add";
  }
  const back = state.exhausted.length ? `; yang habis bisa dipakai lagi ${tanggal(firstOfNextMonth(now))}` : "";
  return `BLOCKED: semua API key ElevenLabs habis atau ditolak (${state.exhausted.length} habis, ${state.refused.length} ditolak)${back}. Tambah key: npm run voices -- keys add`;
}

export class KeysBlocked extends Error {}

const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

// Runs task(client, key) with the current key, rotating on a used-up or refused
// key. Rate limits (429) are retried on the same key, then on the next key
// without recording anything.
export async function withKey(task, { env = process.env, log = console.error, fetchImpl, clientFor = makeClient } = {}) {
  const { state, now } = await refresh(env, { fetchImpl });
  const pool = poolOf(state, env);
  const skip = new Set();
  for (;;) {
    const entry = pickKey(state, pool, skip);
    if (!entry) throw new KeysBlocked(blockedLine(state, pool, now));
    if (state.current !== entry.id) {
      if (state.current) log(`Ganti ke API key ${last4(entry.key)}`);
      state.current = entry.id;
      saveState(state, env);
      logHistory({ event: "switch", id: entry.id, last4: last4(entry.key) }, env);
    }
    const client = await clientFor(entry.key);
    for (let attempt = 0; ; attempt += 1) {
      try {
        return await task(client, { id: entry.id, last4: last4(entry.key) });
      } catch (error) {
        const kind = classify(error);
        if (kind === "busy" && attempt < 3) {
          await sleep(2000 * (attempt + 1));
          continue;
        }
        if (kind === "other") throw error;
        const reason = reasonOf(error);
        if (kind === "exhausted") {
          recordExhausted(state, entry, now, reason);
          log(`API key ${last4(entry.key)} habis, dicatat sampai ${tanggal(firstOfNextMonth(now))}: ${reason}`);
        } else if (kind === "refused") {
          recordRefused(state, entry, now, reason);
          log(`API key ${last4(entry.key)} ditolak ElevenLabs: ${reason}`);
        } else {
          skip.add(entry.id);
          log(`API key ${last4(entry.key)} kena rate limit, coba key berikutnya`);
        }
        if (kind !== "busy") {
          saveState(state, env);
          logHistory({ event: kind, id: entry.id, last4: last4(entry.key), reason }, env);
        }
        break;
      }
    }
  }
}

// ---- keys command -------------------------------------------------------

function readKeysInput(args) {
  const fileAt = args.indexOf("--file");
  const raw = fileAt >= 0 ? fs.readFileSync(args[fileAt + 1], "utf8") : fs.readFileSync(0, "utf8");
  return [...new Set(raw.split(/[\s,;]+/).map((k) => k.trim()).filter((k) => /^sk_[A-Za-z0-9]{20,}$/.test(k)))];
}

const findIn = (state, pool, value) => {
  const v = String(value ?? "").replace(/^…/, "");
  return pool.find((p) => p.id === v || p.key.endsWith(v) || p.key === v) ?? null;
};

function statusOf(state, entry) {
  const ex = state.exhausted.find((e) => e.id === entry.id);
  if (ex) return `habis sejak ${tanggal(ex.at)}`;
  const rf = state.refused.find((e) => e.id === entry.id);
  if (rf) return `ditolak: ${rf.reason}`;
  return "aktif";
}

async function credits(entry) {
  try {
    const s = await (await makeClient(entry.key)).user.subscription.get();
    return { left: s.characterLimit - s.characterCount, limit: s.characterLimit, tier: s.tier };
  } catch (error) {
    return { error };
  }
}

export async function keysCommand(args, env = process.env) {
  const [sub = "list", ...rest] = args;
  const { state, now, source, released } = await refresh(env);
  for (const r of released) console.log(`Bisa dipakai lagi (bulan baru): ${r.last4}`);
  const pool = poolOf(state, env);

  if (sub === "add") {
    const keys = readKeysInput(rest);
    if (!keys.length) throw new Error("Tidak ada API key (sk_…) di input. Kirim lewat stdin atau --file <path>.");
    let added = 0;
    for (const key of keys) {
      const id = idOfKey(key);
      if (pool.some((p) => p.id === id)) {
        console.log(`Sudah ada: ${last4(key)}`);
        continue;
      }
      state.keys.push({ id, key, addedAt: new Date(now).toISOString() });
      pool.push({ id, key, source: "pool" });
      logHistory({ event: "add", id, last4: last4(key) }, env);
      console.log(`Ditambah: ${last4(key)}`);
      added += 1;
    }
    saveState(state, env);
    console.log(`${added} key ditambah, ${pool.length} key di rotasi.`);
    return;
  }

  if (sub === "remove") {
    const entry = findIn(state, pool, rest[0]);
    if (!entry) throw new Error(`Key tidak ditemukan: ${rest[0] ?? "(kosong)"}`);
    if (entry.source === ".env.local") throw new Error("Key ini dari .env.local; jalankan lagi elevenlabs onboard untuk menggantinya.");
    state.keys = state.keys.filter((k) => k.id !== entry.id);
    state.exhausted = state.exhausted.filter((e) => e.id !== entry.id);
    state.refused = state.refused.filter((e) => e.id !== entry.id);
    if (state.current === entry.id) state.current = null;
    saveState(state, env);
    logHistory({ event: "remove", id: entry.id, last4: last4(entry.key) }, env);
    console.log(`Dihapus: ${last4(entry.key)}`);
    return;
  }

  if (sub === "list" || sub === "check") {
    const check = sub === "check";
    console.log(`Waktu: ${new Date(now).toLocaleString("id-ID")} (${source})`);
    if (!pool.length) console.log("Belum ada API key. Tambah dengan: npm run voices -- keys add");
    for (const entry of pool) {
      let line = `${entry.id === state.current ? "*" : " "} ${last4(entry.key)}  ${entry.source.padEnd(10)}  ${statusOf(state, entry)}`;
      if (check) {
        const c = await credits(entry);
        if (c.error) {
          const kind = classify(c.error);
          if (kind === "refused" && !/missing_permissions/.test(JSON.stringify(c.error.body ?? ""))) {
            recordRefused(state, entry, now, reasonOf(c.error));
          }
          line += `  (kredit tidak terbaca: ${reasonOf(c.error)})`;
        } else {
          line += `  sisa ${c.left}/${c.limit} kredit (${c.tier})`;
          if (c.left <= 0 && !isExhausted(state, entry.id)) recordExhausted(state, entry, now, "sisa kredit 0");
        }
      }
      console.log(line);
    }
    if (check) saveState(state, env);
    if (state.exhausted.length) console.log(`Habis bulan ini: ${state.exhausted.length}, dihapus dari catatan ${tanggal(firstOfNextMonth(now))}.`);
    const next = pickKey(state, pool);
    if (!next && pool.length) console.log(blockedLine(state, pool, now));
    return;
  }

  throw new Error(`Perintah keys tidak dikenal: ${sub}. Pakai: keys list | check | add | remove <…last4>`);
}
