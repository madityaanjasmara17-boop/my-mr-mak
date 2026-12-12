"""Phrase timing for the voiceover, with no speech model.

    python tools/timing.py voice.mp3 script.txt --out work

1. ffmpeg decodes the voice to 16 kHz mono.
2. A 10 ms RMS envelope finds speech segments (adaptive threshold, gaps < 0.22 s merged).
3. The script is split into phrases at punctuation and the phrases are aligned to the
   speech segments with a DP that matches syllable weight to duration and penalises a
   sentence end inside a segment and a long gap inside a phrase.
4. work/phrases.json gets per-phrase and per-word times, plus the frame count.

Everything is relative to the voice file's start; the picture is timed to it.
"""
import argparse
import json
import math
import os
import re
import subprocess
import sys
import wave

import numpy as np

SR = 16000
HOP = 0.01  # s
VOWELS = "aeiouAEIOU"


def decode(path, out_wav):
    subprocess.run(
        ["ffmpeg", "-y", "-v", "error", "-i", path, "-ac", "1", "-ar", str(SR), "-f", "wav", out_wav],
        check=True,
    )
    with wave.open(out_wav, "rb") as w:
        n = w.getnframes()
        raw = w.readframes(n)
    x = np.frombuffer(raw, dtype=np.int16).astype(np.float64) / 32768.0
    return x


def envelope(x):
    hop = int(SR * HOP)
    n = len(x) // hop
    x = x[: n * hop].reshape(n, hop)
    rms = np.sqrt(np.mean(x * x, axis=1) + 1e-12)
    db = 20 * np.log10(rms + 1e-9)
    return db


def segments(db):
    floor = float(np.percentile(db, 10))
    peak = float(np.percentile(db, 95))
    thr = floor + max(6.0, 0.28 * (peak - floor))
    active = db > thr
    segs = []
    i = 0
    while i < len(active):
        if not active[i]:
            i += 1
            continue
        j = i
        while j < len(active) and active[j]:
            j += 1
        segs.append([i * HOP, j * HOP])
        i = j
    # merge short gaps, drop short blips
    merged = []
    for s in segs:
        if merged and s[0] - merged[-1][1] < 0.22:
            merged[-1][1] = s[1]
        else:
            merged.append(s)
    merged = [s for s in merged if s[1] - s[0] >= 0.10]
    if not merged:
        return [0.0, len(db) * HOP], thr
    merged[0][0] = max(0.0, merged[0][0] - 0.05)
    merged[-1][1] = min(len(db) * HOP, merged[-1][1] + 0.10)
    return merged, thr


def parse_script(text):
    text = re.sub(r"\s+", " ", text).strip()
    parts = re.split(r"(?<=[.!?;:])\s+", text)
    phrases = []
    for p in parts:
        p = p.strip()
        if not p:
            continue
        words = p.split(" ")
        phrases.append({"text": p, "words": words, "syl": [syllables(w) for w in words]})
    return phrases


def syllables(word):
    w = re.sub(r"[^A-Za-zÀ-ÿ]", "", word).lower()
    if not w:
        return 1
    groups = 0
    prev_v = False
    for ch in w:
        v = ch in VOWELS
        if v and not prev_v:
            groups += 1
        prev_v = v
    return max(1, groups)


def align(phrases, db, speech_start, speech_end):
    """Syllable-weighted boundaries, each snapped to the quietest nearby 10 ms frame.

    The narrator often runs sentences together, so segment grouping alone mis-assigns a
    whole clause; proportional timing is stable and the snap keeps every boundary in an
    inter-word dip instead of inside a word."""
    m = len(phrases)
    weights = [sum(p["syl"]) for p in phrases]
    total_w = sum(weights) or 1
    span = max(0.5, speech_end - speech_start)
    hop = HOP
    # 70 ms smoothing of the dB envelope
    k = 7
    sm = np.convolve(db, np.ones(k) / k, mode="same")
    lo, hi = int(speech_start / hop), int(speech_end / hop)
    dmin = float(sm[lo:hi].min()) if hi > lo else float(sm.min())
    dmax = float(sm[lo:hi].max()) if hi > lo else float(sm.max())
    norm = (sm - dmin) / max(1e-6, dmax - dmin)

    cum = 0
    bounds = []
    for i in range(m - 1):
        cum += weights[i]
        exp = speech_start + span * cum / total_w
        win = 0.75
        a = max(speech_start + 0.35, exp - win)
        b = min(speech_end - 0.35, exp + win)
        idx = np.arange(int(a / hop), max(int(a / hop) + 1, int(b / hop)))
        idx = idx[(idx > 0) & (idx < len(norm))]
        if len(idx) == 0:
            bounds.append(exp)
            continue
        offs = (idx * hop - exp) / win
        score = 2.2 * offs ** 2 + norm[idx]
        bounds.append(float(idx[int(np.argmin(score))] * hop))

    prev = speech_start
    for i in range(len(bounds)):
        mn = prev + 0.45
        mx = speech_end - (m - 1 - i) * 0.45
        bounds[i] = max(mn, min(mx, bounds[i]))
        prev = bounds[i]
    edges = [speech_start] + bounds + [speech_end]
    return [[edges[i], edges[i + 1]] for i in range(m)]


def word_times(phrase, start, end):
    syl = phrase["syl"]
    total = sum(syl) or 1
    out = []
    t = start
    for w, s in zip(phrase["words"], syl):
        d = (end - start) * s / total
        out.append({"w": w, "s": round(t, 3), "e": round(t + d, 3)})
        t += d
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("voice")
    ap.add_argument("script")
    ap.add_argument("--out", default="work")
    ap.add_argument("--fps", type=int, default=30)
    args = ap.parse_args()

    os.makedirs(args.out, exist_ok=True)
    wav = os.path.join(args.out, "_voice16k.wav")
    x = decode(args.voice, wav)
    dur = len(x) / SR
    db = envelope(x)
    segs, thr = segments(db)
    with open(args.script, encoding="utf-8") as f:
        text = f.read()
    phrases = parse_script(text)
    if not phrases:
        sys.exit("empty script")
    spans = align(phrases, db, segs[0][0], segs[-1][1])

    out = []
    for p, (s, e) in zip(phrases, spans):
        out.append({"text": p["text"], "start": round(s, 3), "end": round(e, 3), "words": word_times(p, s, e)})
    data = {
        "duration": round(dur, 3),
        "frames": int(round(dur * args.fps)),
        "fps": args.fps,
        "speech": {"start": round(segs[0][0], 3), "end": round(segs[-1][1], 3), "threshold_db": round(thr, 2)},
        "segments": [[round(a, 3), round(b, 3)] for a, b in segs],
        "phrases": out,
    }
    with open(os.path.join(args.out, "phrases.json"), "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
    print(f"duration {dur:.3f} s  frames {data['frames']}")
    for p in out:
        print(f"  {p['start']:6.2f}-{p['end']:6.2f}  {p['text'][:64]}")
    print("wrote", os.path.join(args.out, "phrases.json"))


if __name__ == "__main__":
    main()
