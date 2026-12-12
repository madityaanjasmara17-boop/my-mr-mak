"""Re-time the script to the narrator's real pauses.

timing.py falls back to proportional syllable timing; when the narrator pauses
after every line, the pauses are ground truth. This assigns consecutive speech
segments (found at -35 dB, 0.3 s) to consecutive phrases with a DP that keeps
each phrase's syllable share close to its duration share.

    python tools/retime.py voice.mp3 script.txt --out work
"""
import argparse
import json
import os
import subprocess
import sys
import wave

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import timing as T  # noqa: E402


def loud_segments(path, noise_db=-35, min_gap=0.30):
    """Speech spans from ffmpeg silencedetect (the narrator's audible pauses)."""
    proc = subprocess.run(
        ["ffmpeg", "-hide_banner", "-nostats", "-i", path,
         "-af", f"silencedetect=noise={noise_db}dB:d={min_gap}", "-f", "null", "-"],
        capture_output=True, text=True, errors="ignore",
    )
    text = proc.stderr
    starts, ends = [], []
    for line in text.splitlines():
        if "silence_start:" in line:
            starts.append(float(line.split("silence_start:")[1].split()[0]))
        elif "silence_end:" in line:
            ends.append(float(line.split("silence_end:")[1].split()[0]))
    dur = probe_duration(path)
    gaps = []
    for i, s in enumerate(starts):
        e = ends[i] if i < len(ends) else dur
        gaps.append((s, e))
    segs, cur = [], 0.0
    for s, e in gaps:
        if s - cur > 0.05:
            segs.append((cur, s))
        cur = e
    if dur - cur > 0.05:
        segs.append((cur, dur))
    return segs


def probe_duration(path):
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration",
         "-of", "default=noprint_wrappers=1:nokey=1", path],
        capture_output=True, text=True,
    )
    return float(out.stdout.strip())


def assign(phrases, segs):
    m, n = len(phrases), len(segs)
    syl = [sum(p["syl"]) for p in phrases]
    total_syl = sum(syl)
    total_speech = sum(b - a for a, b in segs)
    k = total_speech / total_syl
    INF = float("inf")
    pre = [0.0]
    for a, b in segs:
        pre.append(pre[-1] + (b - a))
    cost = [[INF] * (n + 1) for _ in range(m + 1)]
    back = [[-1] * (n + 1) for _ in range(m + 1)]
    cost[0][0] = 0.0
    for i in range(1, m + 1):
        for j in range(i, n - (m - i) + 1):
            want = syl[i - 1] * k
            for p in range(i - 1, j):
                if cost[i - 1][p] == INF:
                    continue
                got = pre[j] - pre[p]
                # a wrong split costs more than a slightly long phrase
                c = cost[i - 1][p] + ((got - want) / max(0.25, want)) ** 2
                if c < cost[i][j]:
                    cost[i][j] = c
                    back[i][j] = p
    if cost[m][n] == INF:
        raise SystemExit("could not align phrases to pauses")
    spans, j = [], n
    for i in range(m, 0, -1):
        p = back[i][j]
        spans.append((segs[p][0], segs[j - 1][1]))
        j = p
    spans.reverse()
    return spans, k


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("voice")
    ap.add_argument("script")
    ap.add_argument("--out", default="work")
    ap.add_argument("--fps", type=int, default=30)
    args = ap.parse_args()

    os.makedirs(args.out, exist_ok=True)
    text = open(args.script, encoding="utf-8").read()
    phrases = T.parse_script(text)
    segs = loud_segments(args.voice)
    spans, k = assign(phrases, segs)
    dur = probe_duration(args.voice)

    out = []
    for p, (s, e) in zip(phrases, spans):
        out.append({"text": p["text"], "start": round(s, 3), "end": round(e, 3),
                    "words": T.word_times(p, s, e)})
    data = {
        "duration": round(dur, 3),
        "frames": int(round(dur * args.fps)),
        "fps": args.fps,
        "speech": {"start": round(segs[0][0], 3), "end": round(segs[-1][1], 3),
                   "threshold_db": -35.0, "syllables_per_second": round(1 / k, 2)},
        "segments": [[round(a, 3), round(b, 3)] for a, b in segs],
        "phrases": out,
    }
    with open(os.path.join(args.out, "phrases.json"), "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
    print(f"duration {dur:.3f} s  frames {data['frames']}  rate {1/k:.2f} syl/s")
    for p, (a, b) in zip(out, spans):
        print(f"  {a:6.2f}-{b:6.2f}  {b - a:5.2f}s  {p['text'][:62]}")
    print("wrote", os.path.join(args.out, "phrases.json"))


if __name__ == "__main__":
    main()
