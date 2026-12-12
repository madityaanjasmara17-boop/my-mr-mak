#!/usr/bin/env bash
# Encode the rendered frames + mix into the final MP4 and run picture QA.
#   bash tools/finish.sh "Tikus dan Pengacara" [frames dir] [audio]
set -euo pipefail
TITLE="${1:?usage: finish.sh \"Title\" [frames dir] [audio]}"
FRAMES="${2:-frames}"
AUDIO="${3:-work/mix.wav}"
OUT="out"
mkdir -p "$OUT"
SLUG="$(printf '%s' "$TITLE" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9' '-' | sed 's/^-//;s/-$//')"

ffmpeg -y -v warning -framerate 30 -i "$FRAMES/f%04d.jpg" -i "$AUDIO" \
  -filter_complex "[1:a]loudnorm=I=-14:TP=-1.0:LRA=11,alimiter=limit=0.891:level=false[a]" \
  -map 0:v:0 -map "[a]" -c:v libx264 -preset slow -crf 17 -pix_fmt yuv420p \
  -c:a aac -b:a 192k -ac 2 -shortest "$OUT/$SLUG.mp4"
echo "wrote $OUT/$SLUG.mp4"

# QA: frozen spans >= 0.4 s, black frames, loudness
ffmpeg -v info -i "$OUT/$SLUG.mp4" -vf "freezedetect=n=0.001:d=0.4" -an -f null - 2>"$OUT/qa_freeze.log" || true
ffmpeg -v info -i "$OUT/$SLUG.mp4" -vf "blackdetect=d=0.1:pix_th=0.02" -an -f null - 2>"$OUT/qa_black.log" || true
FR=$(grep -o "freeze_[a-z]*: [0-9.]*" "$OUT/qa_freeze.log" | wc -l)
BL=$(grep -o "black_[a-z]*: [0-9.]*" "$OUT/qa_black.log" | wc -l)
echo "QA freeze events: $FR   black events: $BL"

# contact sheet of the finished film, one frame every 4 s
ffmpeg -y -v warning -i "$OUT/$SLUG.mp4" -vf "fps=1/4,scale=270:-1,tile=4x3" -frames:v 1 "$OUT/qa_sheet.jpg"
echo "wrote $OUT/qa_sheet.jpg"
ffmpeg -v info -i "$OUT/$SLUG.mp4" -af loudnorm=print_format=summary -f null - 2>"$OUT/qa_loudness.log" || true
grep -E "Input Integrated|Input True Peak|Output Integrated" "$OUT/qa_loudness.log" || true
