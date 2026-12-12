#!/usr/bin/env node
// Verifies multi-place Roblox Lobby (Main Server / Start Place) + Play (Reserved Private Server)
// manifests and optional .rbxlx place files so Lobby and Play can NEVER get swapped or ship the admin panel.
//
// Usage:
//   node .agents/skills/roblox-lobby-private-server/scripts/verify-places.mjs assets/<game>/places.json \
//     [--release assets/<game>/release.json] \
//     [--release-play assets/<game>/release-play.json] \
//     [--lobby assets/<game>/Lobby.rbxlx] \
//     [--play assets/<game>/Play.rbxlx]
import { existsSync, readFileSync } from 'node:fs';
import path from 'node:path';

const ADMIN_MARKER = 'STUDIO_ONLY_ADMIN_PANEL';
const ROLE_MARKER_RE = /PLACE_ROLE_MARKER:\s*(LOBBY|PLAY)\b/g;

const args = process.argv.slice(2);
const placesArg = args.find(a => !a.startsWith('--'));
const option = name => {
  const idx = args.indexOf(`--${name}`);
  return idx >= 0 && args[idx + 1] && !args[idx + 1].startsWith('--') ? args[idx + 1] : null;
};

if (!placesArg) {
  console.log('Usage: node verify-places.mjs <places.json> [--release <release.json>] [--release-play <release-play.json>] [--lobby <Lobby.rbxlx>] [--play <Play.rbxlx>]');
  process.exit(1);
}

const errors = [];
const fail = msg => errors.push(msg);
const isPositiveInt = val => Number.isInteger(val) && val > 0;

function readJson(filePath, label) {
  const abs = path.resolve(filePath);
  if (!existsSync(abs)) {
    fail(`${label} not found: ${filePath}`);
    return null;
  }
  try {
    return JSON.parse(readFileSync(abs, 'utf8'));
  } catch (err) {
    fail(`${label} is invalid JSON (${filePath}): ${err.message}`);
    return null;
  }
}

const places = readJson(placesArg, 'places.json');
if (places) {
  if (!isPositiveInt(places.universeId)) fail('places.json: universeId must be a positive integer.');

  const lobby = places.lobby;
  if (!lobby || typeof lobby !== 'object') {
    fail('places.json: missing "lobby" object.');
  } else {
    if (!isPositiveInt(lobby.placeId)) fail('places.json: lobby.placeId must be a positive integer.');
    if (lobby.role !== 'LOBBY') fail(`places.json: lobby.role must be "LOBBY" (got ${JSON.stringify(lobby.role)}).`);
    if (lobby.isStartPlace !== true) fail('places.json: lobby.isStartPlace must be true (Lobby must be the Start Place / Main Server).');
    if (lobby.requireReservedServer !== false) fail('places.json: lobby.requireReservedServer must be false (Main Lobby is public on join).');
  }

  const play = places.play;
  if (!play || typeof play !== 'object') {
    fail('places.json: missing "play" object.');
  } else {
    if (!isPositiveInt(play.placeId)) fail('places.json: play.placeId must be a positive integer.');
    if (play.role !== 'PLAY') fail(`places.json: play.role must be "PLAY" (got ${JSON.stringify(play.role)}).`);
    if (play.isStartPlace !== false) fail('places.json: play.isStartPlace must be false (Play Area must NOT be the Start Place).');
    if (play.requireReservedServer !== true) fail('places.json: play.requireReservedServer must be true (Play Area must be Reserved Private Server only).');
    if (play.allowDirectAccess !== false) fail('places.json: play.allowDirectAccess must be false (disable direct public joins on Play Sub-Place).');
  }

  if (lobby && play && isPositiveInt(lobby.placeId) && isPositiveInt(play.placeId) && lobby.placeId === play.placeId) {
    fail(`SWAP ERROR: lobby.placeId (${lobby.placeId}) equals play.placeId (${play.placeId})!`);
  }

  const seenPlayIds = new Set(isPositiveInt(play?.placeId) ? [play.placeId] : []);
  for (const [idx, extra] of (places.extraPlayPlaces || []).entries()) {
    if (!isPositiveInt(extra?.placeId)) {
      fail(`places.json: extraPlayPlaces[${idx}].placeId must be a positive integer.`);
      continue;
    }
    if (extra.role !== 'PLAY') fail(`places.json: extraPlayPlaces[${idx}].role must be "PLAY".`);
    if (extra.isStartPlace !== false) fail(`places.json: extraPlayPlaces[${idx}].isStartPlace must be false.`);
    if (extra.requireReservedServer !== true) fail(`places.json: extraPlayPlaces[${idx}].requireReservedServer must be true.`);
    if (lobby && extra.placeId === lobby.placeId) {
      fail(`SWAP ERROR: extraPlayPlaces[${idx}].placeId (${extra.placeId}) equals lobby.placeId!`);
    }
    if (seenPlayIds.has(extra.placeId)) {
      fail(`places.json: duplicate play placeId ${extra.placeId} in extraPlayPlaces[${idx}].`);
    }
    seenPlayIds.add(extra.placeId);
  }
}

const releasePath = option('release');
if (releasePath && places) {
  const rel = readJson(releasePath, 'release.json (Lobby)');
  if (rel) {
    if (rel.universeId !== places.universeId) fail(`release.json universeId (${rel.universeId}) != places.json universeId (${places.universeId}).`);
    if (rel.placeId !== places.lobby?.placeId) fail(`SWAP ERROR: release.json placeId (${rel.placeId}) != places.lobby.placeId (${places.lobby?.placeId}).`);
    if (rel.placeId === places.play?.placeId) fail(`SWAP ERROR: release.json points to PLAY placeId (${rel.placeId}) instead of LOBBY!`);
  }
}

const releasePlayPath = option('release-play');
if (releasePlayPath && places) {
  const relPlay = readJson(releasePlayPath, 'release-play.json (Play)');
  if (relPlay) {
    if (relPlay.universeId !== places.universeId) fail(`release-play.json universeId (${relPlay.universeId}) != places.json universeId (${places.universeId}).`);
    if (relPlay.placeId !== places.play?.placeId) fail(`SWAP ERROR: release-play.json placeId (${relPlay.placeId}) != places.play.placeId (${places.play?.placeId}).`);
    if (relPlay.placeId === places.lobby?.placeId) fail(`SWAP ERROR: release-play.json points to LOBBY Start Place (${relPlay.placeId}) instead of PLAY!`);
  }
}

function checkRbxlx(filePath, expectedRole) {
  const abs = path.resolve(filePath);
  if (!existsSync(abs)) {
    fail(`${expectedRole} .rbxlx not found: ${filePath}`);
    return;
  }
  const xml = readFileSync(abs, 'utf8');
  if (xml.includes(ADMIN_MARKER)) {
    fail(`RELEASE GATE FAILED: ${path.basename(filePath)} still contains ${ADMIN_MARKER}!`);
  }
  const roles = new Set([...xml.matchAll(ROLE_MARKER_RE)].map(m => m[1]));
  if (roles.size === 0) {
    fail(`${path.basename(filePath)}: missing "PLACE_ROLE_MARKER: ${expectedRole}" (from PlaceIdentity.luau).`);
  } else {
    const otherRole = expectedRole === 'LOBBY' ? 'PLAY' : 'LOBBY';
    if (roles.has(otherRole)) {
      fail(`SWAP ERROR: ${path.basename(filePath)} contains "PLACE_ROLE_MARKER: ${otherRole}" when expected "${expectedRole}"!`);
    }
    if (!roles.has(expectedRole)) {
      fail(`${path.basename(filePath)}: expected "PLACE_ROLE_MARKER: ${expectedRole}", found [${[...roles].join(', ')}].`);
    }
  }
}

const lobbyFile = option('lobby');
if (lobbyFile) checkRbxlx(lobbyFile, 'LOBBY');

const playFile = option('play');
if (playFile) checkRbxlx(playFile, 'PLAY');

if (errors.length) {
  for (const err of errors) console.error(`ERROR: ${err}`);
  process.exit(1);
}

console.log(JSON.stringify({
  ok: true,
  universeId: places.universeId,
  lobbyPlaceId: places.lobby.placeId,
  playPlaceId: places.play.placeId,
  extraPlayCount: (places.extraPlayPlaces || []).length,
  checkedRelease: Boolean(releasePath),
  checkedReleasePlay: Boolean(releasePlayPath),
  checkedLobbyRbxlx: Boolean(lobbyFile),
  checkedPlayRbxlx: Boolean(playFile),
}, null, 2));
