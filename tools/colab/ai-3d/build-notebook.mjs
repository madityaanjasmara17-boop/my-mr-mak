// Builds ai-3d.ipynb (Colab, T4) from the percent-format source ai-3d.py.
// Usage: node tools/colab/ai-3d/build-notebook.mjs [out.ipynb]
//   Default output is ai-3d.ipynb next to this script. Pass a scratch path and hand it to
//   .agents/skills/colab-save-local/scripts/save-colab.mjs to keep the old copy in history/.
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const dir = path.dirname(fileURLToPath(import.meta.url));
const src = fs.readFileSync(path.join(dir, "ai-3d.py"), "utf8").replace(/\r\n/g, "\n");

const cells = [];
for (const chunk of src.split(/^# %%/m).slice(1)) {
  const nl = chunk.indexOf("\n");
  const isMd = chunk.slice(0, nl).includes("[markdown]");
  let body = chunk.slice(nl + 1).replace(/\n+$/, "");
  if (isMd) body = body.split("\n").map((l) => l.replace(/^# ?/, "")).join("\n");
  const lines = body.split("\n").map((l, i, a) => (i < a.length - 1 ? l + "\n" : l));
  cells.push(isMd
    ? { cell_type: "markdown", metadata: {}, source: lines }
    : { cell_type: "code", metadata: {}, execution_count: null, outputs: [], source: lines });
}

const nb = {
  nbformat: 4,
  nbformat_minor: 5,
  metadata: {
    accelerator: "GPU",
    colab: { gpuType: "T4", provenance: [], name: "Mr. Mak AI 3D" },
    kernelspec: { name: "python3", display_name: "Python 3" },
    language_info: { name: "python" },
  },
  cells,
};
const out = process.argv[2] ? path.resolve(process.argv[2]) : path.join(dir, "ai-3d.ipynb");
fs.writeFileSync(out, JSON.stringify(nb, null, 1) + "\n");
console.log(`${out}: ${cells.length} cells`);
