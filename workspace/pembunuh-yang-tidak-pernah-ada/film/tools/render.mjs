// Playwright renderer.
//   node tools/render.mjs stills/a "5,40,90"       -> stills/a_0005.jpg, a_0040.jpg, a_0090.jpg
//   node tools/render.mjs stills "5,40"            -> stills/0005.jpg ...
//   node tools/render.mjs frames "0-1439"          -> frames/f0000.jpg ... (RESUME=1 skips existing)
import { chromium } from "playwright";
import http from "node:http";
import { readFile, writeFile, mkdir, access } from "node:fs/promises";
import path from "node:path";
import { execSync } from "node:child_process";
import { fileURLToPath } from "node:url";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const web = path.join(root, "web");
const args = process.argv.slice(2);
const mode = args[0] ?? "stills";
const spec = args[1] ?? "0";
const prefixArg = args[2] ?? "";
const resume = process.env.RESUME === "1";

const frames = (() => {
  const out = [];
  for (const part of spec.split(",")) {
    const m = part.match(/^(\d+)\s*-\s*(\d+)$/);
    if (m) for (let f = +m[1]; f <= +m[2]; f++) out.push(f);
    else if (/^\d+$/.test(part)) out.push(+part);
  }
  return out;
})();
if (!frames.length) { console.error("bad frame spec:", spec); process.exit(1); }

console.log("bundling…");
const esbuild = process.env.ESBUILD || path.join(root, "tools", "esbuild.exe");
execSync(`"${esbuild}" web/main.js --bundle --format=esm --outfile=web/bundle.js`, { cwd: root, stdio: "inherit" });

const mime = { ".html": "text/html", ".js": "text/javascript", ".jpg": "image/jpeg", ".png": "image/png", ".json": "application/json", ".wav": "audio/wav" };
const server = http.createServer(async (req, res) => {
  try {
    const urlPath = decodeURIComponent(req.url.split("?")[0]);
    const p = path.join(web, urlPath === "/" ? "/index.html" : urlPath);
    const data = await readFile(p);
    res.writeHead(200, { "Content-Type": mime[path.extname(p)] || "application/octet-stream" });
    res.end(data);
  } catch { res.writeHead(404); res.end("nope"); }
});
await new Promise((r) => server.listen(0, "127.0.0.1", r));
const port = server.address().port;

const gpu = process.env.GPU ?? "sw";
const browser = await chromium.launch({
  headless: !process.env.HEADFUL,
  args: gpu === "hw"
    ? ["--use-gl=angle", "--use-angle=d3d11", "--ignore-gpu-blocklist", "--enable-gpu", "--disable-gpu-sandbox"]
    : ["--use-angle=swiftshader", "--enable-unsafe-swiftshader", "--ignore-gpu-blocklist", "--disable-gpu-sandbox", "--disable-dev-shm-usage"],
});
const page = await browser.newPage({ viewport: { width: 1080, height: 1920 }, deviceScaleFactor: 1 });
page.on("pageerror", (e) => console.error("PAGEERROR:", e.message));
page.on("console", (m) => { if (m.type() === "error") console.error("PAGE:", m.text()); });
if (gpu === "hw") {
  // warm the GPU process: a context created before D3D11 is up silently falls back to SwiftShader
  await page.goto("about:blank");
  for (let i = 0; i < 20; i++) {
    const r = await page.evaluate(() => {
      const c = document.createElement("canvas");
      const gl = c.getContext("webgl2");
      const d = gl && gl.getExtension("WEBGL_debug_renderer_info");
      return gl ? (d ? gl.getParameter(d.UNMASKED_RENDERER_WEBGL) : "unknown") : "none";
    });
    console.log("warm", i, r);
    if (/Intel|NVIDIA|AMD|Direct3D|Radeon/i.test(r)) break;
    await page.waitForTimeout(500);
  }
}
await page.goto(`http://127.0.0.1:${port}/index.html`, { waitUntil: "load", timeout: 180000 });
await page.waitForFunction(() => window.ready === true, null, { timeout: 180000 });
console.log("GPU:", await page.evaluate(() => window.gpuInfo));

const exists = async (p) => { try { await access(p); return true; } catch { return false; } };
const outDir = mode === "frames" ? path.join(root, "frames") : path.join(root, mode);
await mkdir(outDir, { recursive: true });

const t0 = Date.now();
let done = 0, skipped = 0;
for (const f of frames) {
  const name = mode === "frames" ? `f${String(f).padStart(4, "0")}.jpg` : `${prefixArg ? prefixArg + "_" : ""}${String(f).padStart(4, "0")}.jpg`;
  const out = path.join(outDir, name);
  if (resume && await exists(out)) { skipped++; continue; }
  const url = await page.evaluate((frame) => {
    window.renderFrame(frame);
    return document.getElementById("c").toDataURL("image/jpeg", 0.95);
  }, f);
  await writeFile(out, Buffer.from(url.split(",")[1], "base64"));
  done++;
  if (done % 30 === 0 || done === frames.length) {
    const el = (Date.now() - t0) / 1000, rate = done / el;
    console.log(`${done}/${frames.length - skipped} frames  ${rate.toFixed(2)} f/s  ${(el / 60).toFixed(1)} min elapsed  frame ${f}`);
  }
}
console.log(`done: ${done} written, ${skipped} skipped, ${((Date.now() - t0) / 1000).toFixed(1)} s`);
await browser.close();
server.close();
