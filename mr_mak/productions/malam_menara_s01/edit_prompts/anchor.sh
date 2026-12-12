#!/usr/bin/env bash
# anchor.sh NN : blocking_chunk_segNN with the last frame of the accepted seg(NN-1)
# laid on top, fading from 100% to 0% over the first 0.75 s (timing unchanged).
set -e
R="/d/Data Dari C/1.projek/claude projek/mr-mak-workspace - update"
F="$R/projects/mak-buddy/node_modules/ffmpeg-static/ffmpeg.exe"
T="$R/mr_mak/temp_disposable/malam_menara_s01"; V="$R/mr_mak/productions/malam_menara_s01/segments_v2"
n=$1; p=$(printf %02d $((10#$n-1)))
"$F" -y -loglevel error -sseof -0.1 -i "$V/malam_menara_s01_seg$p.mp4" -update 1 -vf scale=1920:1080 "$T/chain_v2_seg$p.png"
"$F" -y -loglevel error -i "$T/blocking_chunk_malam_menara_s01_seg$n.mp4" -loop 1 -i "$T/chain_v2_seg$p.png" \
  -filter_complex "[1]format=rgba,fade=t=out:st=0.1:d=0.65:alpha=1,trim=duration=1[o];[0][o]overlay=eof_action=pass:shortest=0,format=yuv420p" \
  -c:v libx264 -crf 16 -an "$T/anchored_seg$n.mp4"
echo "$T/anchored_seg$n.mp4"
