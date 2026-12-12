#!/usr/bin/env node
// Publishes AdFree Browser through the GitHub REST API (no git, no gh CLI).
// The token comes from GH_TOKEN or GITHUB_TOKEN and is never written anywhere.
//   node build/publish-github.mjs code       source -> private repo adfree-browser
//   node build/publish-github.mjs download   installers -> public repo adfree-browser-download
//   node build/publish-github.mjs all
// Only the newest release is kept; older releases and their tags are removed.
import fs from 'node:fs';
import path from 'node:path';

const ROOT = path.resolve(import.meta.dirname, '..');
const step = process.argv[2] || 'all';
const token = process.env.GH_TOKEN || process.env.GITHUB_TOKEN;
if (!token) { console.error('Set GH_TOKEN (needs Contents + Administration: read and write)'); process.exit(1); }
const OWNER = process.env.ADFREE_GH_OWNER || 'madityaanjasmara17-boop';
const CODE = 'adfree-browser';
const DL = 'adfree-browser-download';
const VERSION = JSON.parse(fs.readFileSync(path.join(ROOT, 'package.json'), 'utf8')).version;

async function gh(method, url, body, extra = {}) {
  const full = url.startsWith('http') ? url : `https://api.github.com${url}`;
  const headers = { Authorization: `Bearer ${token}`, Accept: 'application/vnd.github+json', 'X-GitHub-Api-Version': '2022-11-28', 'User-Agent': 'adfree-publish', ...extra.headers };
  let payload;
  if (Buffer.isBuffer(body)) payload = body;
  else if (body !== undefined) { payload = JSON.stringify(body); headers['Content-Type'] = 'application/json'; }
  const res = await fetch(full, { method, headers, body: payload });
  const text = await res.text();
  let data;
  try { data = JSON.parse(text); } catch { data = text; }
  if (!res.ok && !extra.allow?.includes(res.status)) throw new Error(`${method} ${url} -> ${res.status} ${typeof data === 'object' ? data.message : data}`);
  return { status: res.status, data };
}

async function ensureRepo(name, opts) {
  const got = await gh('GET', `/repos/${OWNER}/${name}`, undefined, { allow: [404] });
  if (got.status === 200) return got.data;
  const made = await gh('POST', '/user/repos', { name, auto_init: true, ...opts });
  console.log('repo created', name, made.data.private ? 'private' : 'public');
  for (let i = 0; i < 20; i++) {
    const r = await gh('GET', `/repos/${OWNER}/${name}/git/ref/heads/${made.data.default_branch}`, undefined, { allow: [404, 409] });
    if (r.status === 200) break;
    await new Promise((res) => setTimeout(res, 1000));
  }
  return made.data;
}

// Everything except what is reinstalled (node_modules), too large for git
// (dist: installers live in the release) or temporary build output.
const SKIP = [/^node_modules\//, /^dist\//, /^android\/out\//, /^test-output\//, /^\.test-profile\//];
function listFiles(base = '') {
  const out = [];
  for (const e of fs.readdirSync(path.join(ROOT, base), { withFileTypes: true })) {
    const rel = base ? `${base}/${e.name}` : e.name;
    if (SKIP.some((r) => r.test(e.isDirectory() ? `${rel}/` : rel))) continue;
    if (e.isDirectory()) out.push(...listFiles(rel)); else out.push(rel);
  }
  return out;
}

async function pushCode(message) {
  const repo = await ensureRepo(CODE, { private: true, description: 'AdFree Browser: browser tanpa iklan (YouTube juga), tanpa ketahuan anti-adblock. Windows (Electron) + Android.' });
  const branch = repo.default_branch || 'main';
  const head = (await gh('GET', `/repos/${OWNER}/${CODE}/git/ref/heads/${branch}`)).data.object.sha;
  const files = listFiles();
  const tree = [];
  for (const rel of files) {
    const content = fs.readFileSync(path.join(ROOT, rel));
    const blob = await gh('POST', `/repos/${OWNER}/${CODE}/git/blobs`, { content: content.toString('base64'), encoding: 'base64' });
    tree.push({ path: rel, mode: '100644', type: 'blob', sha: blob.data.sha });
  }
  // A full tree (no base_tree): files deleted locally disappear from the repo too.
  const t = await gh('POST', `/repos/${OWNER}/${CODE}/git/trees`, { tree });
  const c = await gh('POST', `/repos/${OWNER}/${CODE}/git/commits`, {
    message: `${message || `AdFree Browser ${VERSION}`}\n\nCo-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`,
    tree: t.data.sha, parents: [head],
  });
  await gh('PATCH', `/repos/${OWNER}/${CODE}/git/refs/heads/${branch}`, { sha: c.data.sha });
  console.log(`code pushed: ${files.length} files, commit ${c.data.sha.slice(0, 7)} -> ${repo.html_url}`);
}

const ASSETS = [
  { file: `AdFree-Browser-Setup-${VERSION}.exe`, name: 'AdFree-Browser-Windows-Setup.exe', type: 'application/octet-stream', label: 'Windows (installer)' },
  { file: `AdFree-Browser-${VERSION}.apk`, name: 'AdFree-Browser-Android.apk', type: 'application/vnd.android.package-archive', label: 'Android (APK)' },
];

async function publishDownloads() {
  const repo = await ensureRepo(DL, { private: false, description: 'Download AdFree Browser untuk Windows dan Android.', has_issues: false, has_wiki: false, has_projects: false });
  const base = `https://github.com/${OWNER}/${DL}/releases/latest/download`;
  const readme = `# AdFree Browser — Download

Browser tanpa iklan, termasuk YouTube, yang tidak ketahuan oleh pendeteksi adblock.

| Perangkat | Download |
| --- | --- |
| **Windows** (laptop/PC, 64-bit) | [AdFree-Browser-Windows-Setup.exe](${base}/AdFree-Browser-Windows-Setup.exe) |
| **Android** | [AdFree-Browser-Android.apk](${base}/AdFree-Browser-Android.apk) |

Link di atas selalu mengarah ke versi terbaru. Versi sekarang: **${VERSION}**.

## Cara pasang

**Windows:** buka file \`.exe\`, pilih folder, selesai. Jika muncul "Windows protected your PC", klik **More info → Run anyway** (installer belum ditandatangani sertifikat).

**Android:** buka file \`.apk\` di HP, izinkan **Install unknown apps** untuk browser atau file manager yang Anda pakai, lalu **Install**.
`;
  const cur = await gh('GET', `/repos/${OWNER}/${DL}/contents/README.md`, undefined, { allow: [404] });
  await gh('PUT', `/repos/${OWNER}/${DL}/contents/README.md`, {
    message: `Download page for AdFree Browser ${VERSION}`,
    content: Buffer.from(readme).toString('base64'),
    ...(cur.status === 200 ? { sha: cur.data.sha } : {}),
  });

  const tag = `v${VERSION}`;
  let rel = await gh('GET', `/repos/${OWNER}/${DL}/releases/tags/${tag}`, undefined, { allow: [404] });
  if (rel.status === 404) {
    rel = await gh('POST', `/repos/${OWNER}/${DL}/releases`, {
      tag_name: tag, name: `AdFree Browser ${VERSION}`, make_latest: 'true',
      body: 'Download:\n- Windows: **AdFree-Browser-Windows-Setup.exe**\n- Android: **AdFree-Browser-Android.apk**\n\nFitur: blokir iklan termasuk YouTube tanpa ketahuan anti-adblock, login Google, akun/email tanpa batas, latar foto/video, MCP server untuk AI (Windows).\n\nBaru: jendela baru (2 AdFree berdampingan), saran pencarian dari riwayat, tab baru langsung siap cari, keyboard biasa di kolom alamat HP (bukan keyboard sandi), layar Riwayat, tekan lama link untuk buka di tab/jendela baru, salin link, tambah ke layar utama.',
    });
  }
  const release = rel.data;
  for (const a of ASSETS) {
    const old = (release.assets || []).find((x) => x.name === a.name);
    if (old) await gh('DELETE', `/repos/${OWNER}/${DL}/releases/assets/${old.id}`);
    const data = fs.readFileSync(path.join(ROOT, 'dist', a.file));
    const uploadUrl = `${release.upload_url.replace(/\{.*\}$/, '')}?name=${encodeURIComponent(a.name)}&label=${encodeURIComponent(a.label)}`;
    const up = await gh('POST', uploadUrl, data, { headers: { 'Content-Type': a.type } });
    console.log('uploaded', a.name, `${(up.data.size / 1048576).toFixed(1)} MB`);
  }
  const all = (await gh('GET', `/repos/${OWNER}/${DL}/releases?per_page=100`)).data;
  for (const r of all) {
    if (r.tag_name === tag) continue;
    await gh('DELETE', `/repos/${OWNER}/${DL}/releases/${r.id}`);
    await gh('DELETE', `/repos/${OWNER}/${DL}/git/refs/tags/${r.tag_name}`, undefined, { allow: [404, 422] });
    console.log('removed old release', r.tag_name);
  }
  for (const a of ASSETS) console.log('LINK', `${base}/${a.name}`);
}

const message = process.argv.slice(3).join(' ');
if (step === 'code' || step === 'all') await pushCode(message);
if (step === 'download' || step === 'all') await publishDownloads();
