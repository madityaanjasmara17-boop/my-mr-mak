#!/usr/bin/env node
// ElevenLabs audio through the API only, with API-key rotation (keys.mjs).
//
//   npm run voices -- list [--all true]                   premade voices (--all: every voice in the account)
//   npm run voices -- design "<description>" --out <folder> [--text "<100-1000 chars>"]   voice previews
//   npm run voices -- design-save <generated id> --name "<name>" [--description "..."]    keep a preview
//   npm run voices -- clone --name "<name>" --files a.wav,b.mp3                          instant voice clone
//   npm run voices -- library "<search>" [--gender female] [--age young] [--language ja] [--out <folder>]   Voice Library
//   npm run voices -- library-add <public owner id> <voice id> --name "<name>"            add a library voice
//   npm run voices -- render <cast.json> [--only guard/alert] [--force]
//   npm run voices -- sfx "<prompt>" --out <file.mp3> [--seconds 2] [--loop]
//   npm run voices -- music "<prompt>" --out <file.mp3> [--seconds 30]
//   npm run voices -- keys list | check | add | remove <…last4>
//
// Keys are never written into code or a cast file. Every request runs through
// withKey(): a key whose credits are used up is logged as "habis" and the next key
// takes over; the log is cleared on the 1st of the month.
//
// A cast file lists characters, each with a voice, voice settings and lines
// (see cast.example.json). Each line becomes <outDir>/<character>/<line>.<ext>
// with a stable take id "<character>/<line>". Takes that already exist are
// skipped so a rerun never pays twice; pass --force to redo them. Every render
// is recorded in <outDir>/manifest.json (voice, model, settings, text, request
// id, characters billed, key last4, sha256) as provenance for the game audio
// workflow.

import { createHash } from "node:crypto";
import { existsSync } from "node:fs";
import { mkdir, readFile, writeFile } from "node:fs/promises";
import { dirname, join, resolve } from "node:path";
import { KeysBlocked, keysCommand, withKey } from "./keys.mjs";

const EXT = { mp3: "mp3", pcm: "pcm", ulaw: "ulaw", alaw: "alaw", opus: "opus", wav: "wav" };

function usage(message) {
  if (message) console.error(message);
  console.error("Usage: voices.mjs list [--all true] | design <description> --out <folder> | design-save <generated id> --name <name> | clone --name <name> --files <a,b> | render <cast.json> [--only <character>[/<line>]] [--force] | sfx <prompt> --out <file> [--seconds n] [--loop] | music <prompt> --out <file> [--seconds n] | keys list|check|add|remove");
  process.exit(message ? 1 : 0);
}

function parseArgs(args) {
  const positional = [];
  const flags = {};
  for (let i = 0; i < args.length; i += 1) {
    const arg = args[i];
    if (arg === "--force" || arg === "--loop") flags[arg.slice(2)] = true;
    else if (arg.startsWith("--")) flags[arg.slice(2)] = args[(i += 1)];
    else positional.push(arg);
  }
  return { positional, flags };
}

const toBuffer = async (stream) => Buffer.from(await new Response(stream).arrayBuffer());
const sha256 = (buffer) => createHash("sha256").update(buffer).digest("hex");

async function listVoices() {
  const { voices } = await withKey((el) => el.voices.getAll());
  for (const v of voices.filter((voice) => voice.category === "premade")) {
    const labels = Object.values(v.labels ?? {}).join(", ");
    console.log(`${v.voiceId}  ${v.name}${labels ? `  (${labels})` : ""}`);
  }
}

async function readManifest(path) {
  if (!existsSync(path)) return { takes: {} };
  return JSON.parse(await readFile(path, "utf8"));
}

async function render(castPath, { only, force }) {
  const cast = JSON.parse(await readFile(castPath, "utf8"));
  const model = cast.model ?? "eleven_v4";
  const outputFormat = cast.outputFormat ?? "mp3_44100_128";
  const ext = EXT[outputFormat.split("_")[0]] ?? "bin";
  const outDir = resolve(cast.outDir ?? join(dirname(castPath), "voices"));
  const manifestPath = join(outDir, "manifest.json");
  const manifest = await readManifest(manifestPath);

  let rendered = 0;
  let skipped = 0;
  for (const [character, spec] of Object.entries(cast.characters ?? {})) {
    if (!spec.voiceId) throw new Error(`${character}: voiceId is missing`);
    for (const [line, text] of Object.entries(spec.lines ?? {})) {
      const takeId = `${character}/${line}`;
      if (only && takeId !== only && character !== only) continue;
      const file = join(outDir, character, `${line}.${ext}`);
      if (existsSync(file) && !force) {
        skipped += 1;
        continue;
      }

      const voiceSettings = {
        stability: spec.stability ?? 0.5,
        similarityBoost: spec.similarityBoost ?? 0.75,
      };
      const request = { text, modelId: model, outputFormat, voiceSettings };
      if (spec.languageCode) request.languageCode = spec.languageCode;

      const { audio, rawResponse, key } = await withKey(async (el, key) => {
        const { data, rawResponse } = await el.textToSpeech.convert(spec.voiceId, request).withRawResponse();
        return { audio: await toBuffer(data), rawResponse, key };
      });
      await mkdir(dirname(file), { recursive: true });
      await writeFile(file, audio);

      manifest.takes[takeId] = {
        file: `${character}/${line}.${ext}`,
        character,
        line,
        text,
        voiceId: spec.voiceId,
        model,
        outputFormat,
        voiceSettings,
        languageCode: spec.languageCode ?? null,
        requestId: rawResponse.headers.get("request-id"),
        characters: Number(rawResponse.headers.get("x-character-count")) || null,
        apiKey: key.last4,
        bytes: audio.length,
        sha256: sha256(audio),
        state: "candidate",
        renderedAt: new Date().toISOString(),
      };
      await mkdir(outDir, { recursive: true });
      await writeFile(manifestPath, `${JSON.stringify(manifest, null, 2)}\n`);
      rendered += 1;
      console.log(`rendered ${takeId} -> ${file}`);
    }
  }
  console.log(`done: ${rendered} rendered, ${skipped} already there (use --force to redo)`);
}

// Designs a new voice from a description: writes the previews as
// <outDir>/preview-<n>.mp3 and their generated voice ids into
// <outDir>/previews.json. Nothing is saved to the account until design-save.
async function design(description, flags) {
  if (!description) usage("design needs a voice description");
  if (!flags.out) usage("design needs --out <folder>");
  const outDir = resolve(flags.out);
  const request = { voiceDescription: description, modelId: flags.model ?? "eleven_ttv_v3", outputFormat: "mp3_44100_128" };
  if (flags.text) request.text = flags.text;
  else request.autoGenerateText = true;
  if (flags.guidance) request.guidanceScale = Number(flags.guidance);
  const { result, key } = await withKey(async (el, key) => ({ result: await el.textToVoice.design(request), key }));
  await mkdir(outDir, { recursive: true });
  const previews = [];
  for (const [index, preview] of (result.previews ?? []).entries()) {
    const file = `preview-${index + 1}.mp3`;
    const audio = Buffer.from(preview.audioBase64, "base64");
    await writeFile(join(outDir, file), audio);
    previews.push({ file, generatedVoiceId: preview.generatedVoiceId, seconds: preview.durationSecs ?? null, sha256: sha256(audio) });
    console.log(`preview ${index + 1} -> ${join(outDir, file)}  (${preview.generatedVoiceId})`);
  }
  await writeFile(
    join(outDir, "previews.json"),
    `${JSON.stringify({ description, text: result.text ?? flags.text ?? null, model: request.modelId, apiKey: key.last4, createdAt: new Date().toISOString(), previews }, null, 2)}\n`,
  );
  console.log(`done: ${previews.length} previews`);
}

// Saves one designed preview as a voice in the account and prints its voice id.
async function designSave(generatedVoiceId, flags) {
  if (!generatedVoiceId) usage("design-save needs a generated voice id");
  if (!flags.name) usage("design-save needs --name <voice name>");
  const voice = await withKey((el) =>
    el.textToVoice.create({ voiceName: flags.name, voiceDescription: flags.description ?? flags.name, generatedVoiceId }),
  );
  console.log(`voice ${voice.voiceId} ${flags.name}`);
}

// Instant voice clone from one or more recordings; prints the new voice id.
async function clone(flags) {
  if (!flags.name) usage("clone needs --name <voice name>");
  const files = String(flags.files ?? "").split(",").map((file) => file.trim()).filter(Boolean);
  if (!files.length) usage("clone needs --files <a.wav,b.mp3>");
  const { createReadStream } = await import("node:fs");
  const voice = await withKey((el) =>
    el.voices.ivc.create({ name: flags.name, files: files.map((file) => createReadStream(resolve(file))), removeBackgroundNoise: true }),
  );
  console.log(`voice ${voice.voiceId} ${flags.name}`);
}

// Searches the shared Voice Library (community voices). Prints owner id and
// voice id for library-add, and saves each match's preview when --out is given.
async function library(search, flags) {
  const request = { pageSize: Number(flags.size ?? 20) };
  if (search) request.search = search;
  for (const key of ["gender", "age", "language", "accent", "category"]) if (flags[key]) request[key] = flags[key];
  const { voices } = await withKey((el) => el.voices.getShared(request));
  const found = [];
  for (const v of voices ?? []) {
    console.log(`${v.publicOwnerId} ${v.voiceId}  ${v.name}  [${v.gender ?? "?"}, ${v.age ?? "?"}, ${v.language ?? "?"}${v.accent ? `, ${v.accent}` : ""}] free=${v.freeUsersAllowed ?? "?"} uses=${v.clonedByCount ?? 0}  ${(v.description ?? "").replace(/\s+/g, " ").slice(0, 110)}`);
    found.push({ publicOwnerId: v.publicOwnerId, voiceId: v.voiceId, name: v.name, gender: v.gender, age: v.age, language: v.language, accent: v.accent, freeUsersAllowed: v.freeUsersAllowed, description: v.description, previewUrl: v.previewUrl });
  }
  if (flags.out) {
    const outDir = resolve(flags.out);
    await mkdir(outDir, { recursive: true });
    for (const [index, v] of found.entries()) {
      if (!v.previewUrl) continue;
      const response = await fetch(v.previewUrl);
      if (response.ok) { v.previewFile = `library-${index + 1}.mp3`; await writeFile(join(outDir, v.previewFile), Buffer.from(await response.arrayBuffer())); }
    }
    await writeFile(join(outDir, "library.json"), `${JSON.stringify({ search, filters: request, found }, null, 2)}\n`);
  }
}

// Adds a Voice Library voice to the account so it can be used; prints its voice id.
async function libraryAdd(publicOwnerId, voiceId, flags) {
  if (!publicOwnerId || !voiceId) usage("library-add needs <public owner id> <voice id>");
  const added = await withKey((el) => el.voices.share(publicOwnerId, voiceId, { newName: flags.name ?? voiceId }));
  console.log(`voice ${added.voiceId} ${flags.name ?? voiceId}`);
}

// Every voice in the account (premade, designed, cloned).
async function listAll() {
  const { voices } = await withKey((el) => el.voices.getAll());
  for (const v of voices) console.log(`${v.voiceId}  ${v.name}  [${v.category}]`);
}

// One sound effect or music file, with a <file>.json beside it for provenance.
async function single(kind, prompt, flags) {
  if (!prompt) usage(`${kind} needs a prompt`);
  if (!flags.out) usage(`${kind} needs --out <file>`);
  const file = resolve(flags.out);
  if (existsSync(file) && !flags.force) {
    console.log(`already there: ${file} (use --force to redo)`);
    return;
  }
  const seconds = flags.seconds ? Number(flags.seconds) : undefined;
  const request =
    kind === "sfx"
      ? { text: prompt, modelId: "eleven_text_to_sound_v3", durationSeconds: seconds, loop: Boolean(flags.loop) }
      : { prompt, modelId: "music_v2_5", musicLengthMs: seconds ? Math.round(seconds * 1000) : undefined };
  const { audio, rawResponse, key } = await withKey(async (el, key) => {
    const call = kind === "sfx" ? el.textToSoundEffects.convert(request) : el.music.compose(request);
    const { data, rawResponse } = await call.withRawResponse();
    return { audio: await toBuffer(data), rawResponse, key };
  });
  await mkdir(dirname(file), { recursive: true });
  await writeFile(file, audio);
  await writeFile(
    `${file}.json`,
    `${JSON.stringify({ kind, ...request, requestId: rawResponse.headers.get("request-id"), apiKey: key.last4, bytes: audio.length, sha256: sha256(audio), state: "candidate", renderedAt: new Date().toISOString() }, null, 2)}\n`,
  );
  console.log(`${kind} -> ${file}`);
}

const [command, ...rest] = process.argv.slice(2);
try {
  const { positional, flags } = parseArgs(rest);
  if (command === "list") await (flags.all ? listAll() : listVoices());
  else if (command === "design") await design(positional[0], flags);
  else if (command === "design-save") await designSave(positional[0], flags);
  else if (command === "clone") await clone(flags);
  else if (command === "library") await library(positional[0], flags);
  else if (command === "library-add") await libraryAdd(positional[0], positional[1], flags);
  else if (command === "render") {
    if (!positional[0]) usage("render needs a cast file");
    await render(resolve(positional[0]), { only: flags.only ?? null, force: Boolean(flags.force) });
  } else if (command === "sfx" || command === "music") await single(command, positional[0], flags);
  else if (command === "keys") await keysCommand(rest);
  else usage(command ? `Unknown command: ${command}` : undefined);
} catch (error) {
  if (error instanceof KeysBlocked) console.error(error.message);
  else {
    if (error?.statusCode === 402) console.error("BLOCKED: this voice or setting needs a paid ElevenLabs plan (402).");
    console.error(error?.body ? JSON.stringify(error.body) : error?.message ?? error);
  }
  process.exit(1);
}
