#!/usr/bin/env node
// Builds the Android APK without Gradle: filter lists -> assets, aapt2 for
// resources, javac + d8 for code, zipalign + apksigner for the final APK.
// Needs the Android SDK (build-tools + a platform) and a JDK 17+.
//   node android/build.mjs            build dist/AdFree-Browser-<version>.apk
//   node android/build.mjs --no-lists keep the filter assets already generated
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';

const HERE = import.meta.dirname;
const ROOT = path.resolve(HERE, '..');
const OUT = path.join(HERE, 'out');
const pkg = JSON.parse(fs.readFileSync(path.join(ROOT, 'package.json'), 'utf8'));
const log = (...a) => console.log('[apk]', ...a);

// ------------------------------------------------------------ tools
function findSdk() {
  const c = [process.env.ANDROID_HOME, process.env.ANDROID_SDK_ROOT, path.join(process.env.LOCALAPPDATA || '', 'Android', 'Sdk'),
    path.join(os.homedir(), 'Library', 'Android', 'sdk'), path.join(os.homedir(), 'Android', 'Sdk')].filter(Boolean);
  const sdk = c.find((d) => fs.existsSync(path.join(d, 'build-tools')));
  if (!sdk) throw new Error('Android SDK tidak ditemukan (set ANDROID_HOME)');
  return sdk;
}
const newest = (dir) => fs.readdirSync(dir).sort((a, b) => a.localeCompare(b, undefined, { numeric: true })).pop();
function findJdk() {
  const exe = process.platform === 'win32' ? 'javac.exe' : 'javac';
  const c = [process.env.JAVA_HOME,
    'C:\\Program Files\\Android\\Android Studio\\jbr', path.join(process.env.LOCALAPPDATA || '', 'Programs', 'Android Studio', 'jbr'),
    'C:\\Program Files\\Apache NetBeans\\jdk', '/Applications/Android Studio.app/Contents/jbr/Contents/Home'].filter(Boolean);
  for (const base of ['C:\\Program Files\\Java', 'C:\\Program Files\\Eclipse Adoptium', 'C:\\Program Files\\Microsoft']) {
    try { for (const d of fs.readdirSync(base)) c.push(path.join(base, d)); } catch { /* none */ }
  }
  const jdk = c.find((d) => fs.existsSync(path.join(d, 'bin', exe)));
  if (!jdk) throw new Error('JDK tidak ditemukan (set JAVA_HOME)');
  return jdk;
}

const SDK = findSdk();
const BT = path.join(SDK, 'build-tools', newest(path.join(SDK, 'build-tools')));
const PLATFORM = path.join(SDK, 'platforms', newest(path.join(SDK, 'platforms')));
const ANDROID_JAR = path.join(PLATFORM, 'android.jar');
const JDK = findJdk();
const win = process.platform === 'win32';
const tool = (name) => path.join(BT, win ? `${name}.exe` : name);
const JAVA = path.join(JDK, 'bin', win ? 'java.exe' : 'java');
// d8 and apksigner are run through Java directly (their .bat wrappers break on paths with spaces).
const d8 = (args) => run(JAVA, ['-cp', path.join(BT, 'lib', 'd8.jar'), 'com.android.tools.r8.D8', ...args]);
const apksigner = (args) => run(JAVA, ['-jar', path.join(BT, 'lib', 'apksigner.jar'), ...args]);
const env = { ...process.env, JAVA_HOME: JDK, PATH: `${path.join(JDK, 'bin')}${path.delimiter}${process.env.PATH}` };
const run = (cmd, args, opts = {}) => execFileSync(cmd, args, { stdio: 'inherit', env, ...opts });
log('SDK', SDK);
log('build-tools', path.basename(BT), 'platform', path.basename(PLATFORM), 'JDK', JDK);

// ------------------------------------------------------------ filter assets
const LISTS = [
  'https://pgl.yoyo.org/adservers/serverlist.php?hostformat=hosts&showintro=0&mimetype=plaintext',
  'https://easylist.to/easylist/easylist.txt',
  'https://easylist.to/easylist/easyprivacy.txt',
  'https://ublockorigin.github.io/uAssets/filters/filters.txt',
  'https://ublockorigin.github.io/uAssets/filters/quick-fixes.txt',
  'https://raw.githubusercontent.com/ABPindo/indonesianadblockrules/master/subscriptions/abpindo.txt',
];
const NEVER = new Set(['youtube.com', 'm.youtube.com', 'www.youtube.com', 'youtubei.googleapis.com', 'googlevideo.com', 'ytimg.com', 'i.ytimg.com',
  'google.com', 'www.google.com', 'accounts.google.com', 'gstatic.com', 'www.gstatic.com', 'googleapis.com', 'fonts.googleapis.com', 'fonts.gstatic.com', 'youtube-nocookie.com']);
const BAD_OPT = /^(domain=|redirect|removeparam|document$|popup$|csp|~|denyallow|header|method|to=)/;

function parseLine(raw, blocked, allowed, generic, unhide) {
  const line = raw.trim();
  if (!line || line.startsWith('!') || line.startsWith('[')) return;
  // "site#@#.selector": that selector hides real content somewhere, so it is
  // not used as a generic rule at all.
  const ex = line.indexOf('#@#');
  if (ex >= 0 && unhide) { unhide.add(line.slice(ex + 3)); return; }
  if (line.startsWith('##') && generic) {
    const sel = line.slice(2);
    // plain CSS only: no uBO/ABP procedural or scriptlet syntax
    if (!/^[+^]/.test(sel) && !/:(-abp-|has-text|upward|xpath|remove|style|matches-|min-text|watch-attr|others|not\(.*:has-text)/.test(sel) && sel.length < 300) generic.add(sel);
    return;
  }
  if (line.startsWith('#')) return;
  if (/^(127\.0\.0\.1|0\.0\.0\.0)\s/.test(line)) {
    const d = line.split(/\s+/)[1]?.toLowerCase();
    if (d && d.includes('.') && d !== 'localhost') blocked.add(d);
    return;
  }
  let l = line;
  const exception = l.startsWith('@@');
  if (exception) l = l.slice(2);
  if (!l.startsWith('||')) return;
  const caret = l.indexOf('^');
  if (caret < 0) return;
  const domain = l.slice(2, caret).toLowerCase();
  const rest = l.slice(caret + 1);
  if (!domain.includes('.') || /[*/]/.test(domain)) return;
  if (rest) {
    if (!rest.startsWith('$')) return;
    for (const o of rest.slice(1).split(',').map((x) => x.trim())) if (BAD_OPT.test(o) || (o === 'important' && exception)) return;
  }
  if (NEVER.has(domain)) return;
  (exception ? allowed : blocked).add(domain);
}

async function buildLists() {
  const blocked = new Set();
  const allowed = new Set();
  const generic = new Set();
  const unhide = new Set();
  for (const url of LISTS) {
    try {
      const res = await fetch(url, { signal: AbortSignal.timeout(60000) });
      if (!res.ok) throw new Error(`HTTP ${res.status}`);
      const text = await res.text();
      for (const line of text.split(/\r?\n/)) parseLine(line, blocked, allowed, generic, unhide);
      log('list ok', url);
    } catch (e) { log('list skipped', url, e.message); }
  }
  if (blocked.size < 1000) throw new Error('daftar filter terlalu sedikit, cek koneksi internet');
  fs.writeFileSync(path.join(HERE, 'assets', 'blocklist.txt'), [...blocked, ...[...allowed].map((d) => `@${d}`)].join('\n'));
  // :where() ignores selectors it cannot parse, so one odd rule never disables
  // the rest. Opacity keeps bait elements their size (anti-adblock checks).
  const sels = [...generic].filter((x) => !unhide.has(x));
  const chunks = [];
  for (let i = 0; i < sels.length; i += 200) chunks.push(`:where(${sels.slice(i, i + 200).join(',')}){opacity:0!important;pointer-events:none!important}`);
  fs.writeFileSync(path.join(HERE, 'assets', 'cosmetic.css'), chunks.join('\n'));
  log(`blocklist: ${blocked.size} domains, ${allowed.size} exceptions; cosmetic: ${sels.length} generic selectors`);
}

// ------------------------------------------------------------ build
function walk(dir, ext, out = []) {
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const p = path.join(dir, e.name);
    if (e.isDirectory()) walk(p, ext, out); else if (p.endsWith(ext)) out.push(p);
  }
  return out;
}

async function main() {
  if (!process.argv.includes('--no-lists') || !fs.existsSync(path.join(HERE, 'assets', 'blocklist.txt'))) await buildLists();

  fs.rmSync(OUT, { recursive: true, force: true });
  for (const d of ['flat', 'classes', 'dex']) fs.mkdirSync(path.join(OUT, d), { recursive: true });
  const mip = path.join(HERE, 'res', 'mipmap-xxxhdpi');
  fs.mkdirSync(mip, { recursive: true });
  fs.copyFileSync(path.join(ROOT, 'build', 'icon.png'), path.join(mip, 'ic_launcher.png'));

  log('aapt2 compile');
  run(tool('aapt2'), ['compile', '--dir', path.join(HERE, 'res'), '-o', path.join(OUT, 'res.zip')]);
  log('aapt2 link');
  const base = path.join(OUT, 'base.apk');
  run(tool('aapt2'), ['link', '-o', base, '-I', ANDROID_JAR, '--manifest', path.join(HERE, 'AndroidManifest.xml'),
    '-A', path.join(HERE, 'assets'), ...(process.argv.includes('--debug') ? ['--debug-mode'] : []), '--version-name', pkg.version, '--version-code', String(pkg.version.split('.').reduce((a, b) => a * 100 + Number(b), 0)),
    '--auto-add-overlay', path.join(OUT, 'res.zip')]);

  log('javac');
  run(path.join(JDK, 'bin', win ? 'javac.exe' : 'javac'), ['--release', '11', '-encoding', 'UTF-8', '-nowarn', '-Xlint:none', '-classpath', ANDROID_JAR,
    '-d', path.join(OUT, 'classes'), ...walk(path.join(HERE, 'src'), '.java')]);
  log('d8');
  d8(['--release', '--min-api', '24', '--lib', ANDROID_JAR, '--output', path.join(OUT, 'dex'), ...walk(path.join(OUT, 'classes'), '.class')]);
  run(tool('aapt'), ['add', base, 'classes.dex'], { cwd: path.join(OUT, 'dex') });

  log('zipalign');
  const aligned = path.join(OUT, 'aligned.apk');
  run(tool('zipalign'), ['-p', '-f', '4', base, aligned]);

  const ksDir = path.join(HERE, '.keystore');
  const ks = path.join(ksDir, 'adfree.jks');
  const pass = process.env.ADFREE_KEYSTORE_PASS || 'adfree-local';
  if (!fs.existsSync(ks)) {
    fs.mkdirSync(ksDir, { recursive: true });
    log('creating signing key', ks);
    run(path.join(JDK, 'bin', win ? 'keytool.exe' : 'keytool'), ['-genkeypair', '-keystore', ks, '-alias', 'adfree', '-keyalg', 'RSA', '-keysize', '2048',
      '-validity', '10000', '-storepass', pass, '-keypass', pass, '-dname', 'CN=AdFree Browser, O=Local']);
  }
  const dist = path.join(ROOT, 'dist');
  fs.mkdirSync(dist, { recursive: true });
  const apk = path.join(dist, `AdFree-Browser-${pkg.version}.apk`);
  log('apksigner');
  apksigner(['sign', '--ks', ks, '--ks-key-alias', 'adfree', '--ks-pass', `pass:${pass}`, '--key-pass', `pass:${pass}`, '--out', apk, aligned]);
  apksigner(['verify', apk]);
  execFileSync(process.execPath, [path.join(ROOT, 'build', 'clean-dist.js'), 'apk'], { stdio: 'inherit' });
  log('done', apk, `${(fs.statSync(apk).size / 1048576).toFixed(1)} MB`);
}

main().catch((e) => { console.error('[apk] FAILED', e.message); process.exit(1); });
