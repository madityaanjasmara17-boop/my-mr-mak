#!/usr/bin/env bash
# Copy the kit into a project, install the browser stack and bundle. Usage:
#   bash kit/tools/setup.sh ~/shorts/<slug>
set -euo pipefail
KIT="$(cd "$(dirname "$0")/.." && pwd)"
PROJ="${1:?usage: setup.sh <project dir>}"
mkdir -p "$PROJ"
echo "kit: $KIT"
echo "project: $PROJ"

# engine + entry point are kit-owned and always refreshed; story/world/cast are project files and never overwritten
mkdir -p "$PROJ/web" "$PROJ/tools"
rsync -a --delete "$KIT/web/engine/" "$PROJ/web/engine/" 2>/dev/null || {
  rm -rf "$PROJ/web/engine"; cp -r "$KIT/web/engine" "$PROJ/web/engine";
}
cp "$KIT/web/main.js" "$PROJ/web/main.js"
cp "$KIT/web/index.html" "$PROJ/web/index.html"
for f in story.js world.js; do
  [ -f "$PROJ/web/$f" ] || cp "$KIT/web/$f" "$PROJ/web/$f"
done
cp -r "$KIT/tools/." "$PROJ/tools/"

cd "$PROJ"
[ -f package.json ] || npm init -y >/dev/null
npm install --no-audit --no-fund three@0.170.0 postprocessing@6.36.6 playwright@1.63.0 esbuild >/dev/null
npx playwright install chromium >/dev/null 2>&1 || true
node tools/build.mjs
echo "ready: cd \"$PROJ\" && node tools/render.mjs stills/a \"0\""
