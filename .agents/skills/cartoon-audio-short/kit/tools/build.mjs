// Bundle web/main.js (and the engine TS modules) into web/bundle.js for the browser.
import { execSync } from "node:child_process";
import path from "node:path";
import { fileURLToPath } from "node:url";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
execSync("npx esbuild web/main.js --bundle --format=esm --outfile=web/bundle.js", { cwd: root, stdio: "inherit" });
