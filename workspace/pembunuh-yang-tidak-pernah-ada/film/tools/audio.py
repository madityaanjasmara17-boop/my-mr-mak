"""Synthesized music bed + SFX stems (never an ElevenLabs job).

    python tools/audio.py --dur 48 --out work
Reads work/cues.json when present (a project rewrites this file's CUES table instead
if it prefers), writes work/music.wav and work/sfx.wav at 48 kHz stereo.

Music: a short march loop (kick/snare, plucked bass, brass pad); it stops at the twist
time and a low drone carries the payoff. SFX are placed on the exact frame / 30.
"""
import argparse
import json
import math
import os
import wave

import numpy as np

SR = 48000


# ------------------------------------------------------------------ synths
def t_axis(dur):
    return np.arange(int(dur * SR)) / SR


def env(n, att=0.005, rel=0.05, curve=2.0):
    a = max(1, int(att * SR))
    r = max(1, int(rel * SR))
    e = np.ones(n)
    e[:a] = np.linspace(0, 1, a) ** (1 / curve)
    e[-r:] *= np.linspace(1, 0, r) ** curve
    return e


def lp1(x, fc):
    a = math.exp(-2 * math.pi * fc / SR)
    y = np.empty_like(x)
    s = 0.0
    for i in range(len(x)):
        s = (1 - a) * x[i] + a * s
        y[i] = s
    return y


def hp1(x, fc):
    return x - lp1(x, fc)


def lp_fast(x, fc):
    """FFT low-pass: gentler to run than a Python loop on long buffers."""
    X = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / SR)
    X *= 1 / (1 + (f / max(fc, 20)) ** 2)
    return np.fft.irfft(X, len(x))


def hp_fast(x, fc):
    X = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / SR)
    X *= (f / max(fc, 20)) ** 2 / (1 + (f / max(fc, 20)) ** 2)
    return np.fft.irfft(X, len(x))


def pan_st(x, p=0.0):
    l = math.sqrt(0.5 * (1 - p))
    r = math.sqrt(0.5 * (1 + p))
    return np.stack([x * l, x * r], axis=1)


def kick(vel=1.0):
    d = 0.28
    t = t_axis(d)
    f = 48 + 70 * np.exp(-t * 28)
    x = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 14)
    x += 0.3 * np.random.randn(len(t)) * np.exp(-t * 90)
    return x * vel


def snare(vel=1.0):
    d = 0.22
    t = t_axis(d)
    n = np.random.randn(len(t)) * np.exp(-t * 22)
    x = 0.75 * hp_fast(n, 1200) + 0.35 * np.sin(2 * np.pi * 185 * t) * np.exp(-t * 30)
    return x * vel


def pluck(freq, dur=0.45, vel=1.0):
    t = t_axis(dur)
    x = np.sin(2 * np.pi * freq * t) * np.exp(-t * 7)
    x += 0.45 * np.sin(2 * np.pi * 2 * freq * t) * np.exp(-t * 10)
    x += 0.2 * np.sin(2 * np.pi * 3 * freq * t) * np.exp(-t * 14)
    return x * vel * env(len(x), 0.003, 0.08)


def saw(freq, n):
    t = np.arange(n) / SR
    ph = (freq * t) % 1.0
    return 2 * ph - 1


def brass(freq, dur, vel=0.8):
    n = int(dur * SR)
    x = 0.55 * saw(freq, n) + 0.3 * saw(freq * 1.003, n) + 0.15 * saw(freq * 0.5, n)
    x = lp_fast(x, 900 + 500 * vel)
    return x * env(n, 0.06, 0.18) * vel


def drone(dur, vel=0.5):
    n = int(dur * SR)
    t = np.arange(n) / SR
    x = 0.5 * np.sin(2 * np.pi * 55 * t) + 0.3 * np.sin(2 * np.pi * 82.5 * t) + 0.2 * np.sin(2 * np.pi * 110.3 * t)
    x += 0.05 * np.random.randn(n)
    x = lp_fast(x, 300)
    return x * env(n, 0.8, 1.2) * vel


def whoosh(dur=0.6, up=True):
    n = int(dur * SR)
    t = np.arange(n) / SR
    nz = np.random.randn(n)
    x = np.zeros(n)
    blocks = 24
    for k in range(blocks):
        a, b = int(n * k / blocks), int(n * (k + 1) / blocks)
        fc = 300 + (2600 * (k / blocks if up else 1 - k / blocks))
        x[a:b] = lp_fast(nz[a:b], fc) - lp_fast(nz[a:b], fc * 0.35)
    return x * env(n, dur * 0.45, dur * 0.45) * 0.8


def thunk(vel=1.0):
    t = t_axis(0.22)
    x = np.sin(2 * np.pi * 85 * t) * np.exp(-t * 26)
    x += 0.4 * np.random.randn(len(t)) * np.exp(-t * 70)
    return x * vel


def rumble(dur=1.2, vel=1.0):
    n = int(dur * SR)
    t = np.arange(n) / SR
    x = lp_fast(np.random.randn(n), 160) + 0.5 * np.sin(2 * np.pi * 42 * t)
    return x * env(n, 0.05, dur * 0.6) * vel


def crash(dur=1.0, vel=1.0):
    n = int(dur * SR)
    t = np.arange(n) / SR
    x = np.random.randn(n) * np.exp(-t * 4.5)
    x = hp_fast(x, 900)
    return x * vel


def scrape(dur=0.4, vel=1.0):
    n = int(dur * SR)
    x = np.random.randn(n)
    x = hp_fast(x, 1800)
    mod = 0.5 + 0.5 * np.sin(2 * np.pi * 23 * np.arange(n) / SR)
    return x * mod * env(n, 0.02, 0.1) * vel


def ting(vel=1.0):
    t = t_axis(1.4)
    x = np.sin(2 * np.pi * 2640 * t) * np.exp(-t * 4)
    x += 0.6 * np.sin(2 * np.pi * 3960 * t) * np.exp(-t * 5)
    x += 0.3 * np.sin(2 * np.pi * 5280 * t) * np.exp(-t * 6)
    return x * vel * 0.5


def sting(vel=1.0):
    n1 = int(1.6 * SR)
    t = np.arange(n1) / SR
    x = 0.5 * np.sin(2 * np.pi * 58 * t) + 0.3 * np.sin(2 * np.pi * 87 * t)
    x *= np.exp(-t * 1.6)
    b = 0.25 * brass(110, 1.2, 0.8)
    x[: len(b)] += b
    return x * vel


def creak(dur=0.8, vel=1.0):
    n = int(dur * SR)
    t = np.arange(n) / SR
    f = 600 + 300 * np.sin(2 * np.pi * 1.7 * t) + 200 * np.sin(2 * np.pi * 4.3 * t)
    x = np.sin(2 * np.pi * np.cumsum(f) / SR) * (0.5 + 0.5 * np.sin(2 * np.pi * 9 * t))
    return lp_fast(x, 1400) * env(n, 0.05, 0.2) * vel * 0.5


def snap(vel=1.0):
    t = t_axis(0.09)
    x = np.random.randn(len(t)) * np.exp(-t * 90)
    x += np.sin(2 * np.pi * 1200 * t) * np.exp(-t * 60) * 0.5
    return hp_fast(x, 700) * vel


def squeak(vel=1.0, f0=3200.0, dur=0.12):
    t = t_axis(dur)
    f = f0 + 900 * np.sin(np.pi * t / dur)
    x = np.sin(2 * np.pi * np.cumsum(f) / SR)
    return x * env(len(t), 0.01, 0.04) * vel * 0.4


def meow(vel=1.0):
    dur = 0.6
    t = t_axis(dur)
    f = 620 + 260 * np.sin(np.pi * t / dur)
    x = np.zeros(len(t))
    for h in range(1, 5):
        x += np.sin(2 * np.pi * h * np.cumsum(f) / SR) / h * (0.8 ** (h - 1))
    x = lp_fast(x, 1800)
    return x * env(len(t), 0.05, 0.25) * vel * 0.6


def rustle(dur=0.5, vel=1.0):
    n = int(dur * SR)
    x = hp_fast(np.random.randn(n), 2500)
    am = np.abs(np.sin(2 * np.pi * 13 * np.arange(n) / SR)) ** 2
    return x * am * env(n, 0.03, 0.2) * vel * 0.5


def water(dur, vel=0.25):
    n = int(dur * SR)
    x = lp_fast(np.random.randn(n), 900) - lp_fast(np.random.randn(n), 300)
    return x * vel * 0.5


# ------------------------------------------------------------------ cue table (rewrite per story)
DEFAULT_CUES = {
    "music_stop": None,          # seconds; the march stops here, the drone continues
    "drone": 0.3,
    "bpm": 120,
    "sfx": [
        # {"t": 0.5, "k": "whoosh", "g": -10, "p": 0.0},
    ],
}


def load_cues(path):
    if path and os.path.exists(path):
        with open(path, encoding="utf-8") as f:
            return {**DEFAULT_CUES, **json.load(f)}
    return DEFAULT_CUES


# ------------------------------------------------------------------ music
def build_music(dur, cues):
    n = int(dur * SR)
    out = np.zeros((n, 2))
    stop = cues.get("music_stop")
    stop = dur if stop is None else float(stop)
    bpm = float(cues.get("bpm", 120))
    beat = 60.0 / bpm
    bar = beat * 4
    roots = [58, 46, 51, 53]  # Bb major-ish loop in midi
    bar_i = 0
    k = 0
    while k * bar < stop:
        t0 = k * bar
        r = roots[bar_i % len(roots)]
        fr = 440 * 2 ** ((r - 69) / 12)
        chord = [fr * 2 ** (s / 12) for s in (0, 4, 7)]
        # kick beats 1 and 3, snare 2 and 4
        for b in range(4):
            tpos = t0 + b * beat
            if tpos >= stop:
                break
            hit = kick(0.9 if b % 2 == 0 else 0.0) if b % 2 == 0 else snare(0.55)
            if len(hit):
                _place(out, pan_st(hit, 0.0), tpos)
        # plucked bass eighths
        for e in range(8):
            tpos = t0 + e * beat / 2
            if tpos >= stop:
                break
            note = fr * (2 if e in (3, 7) else 1)
            _place(out, pan_st(pluck(note, 0.28, 0.5), -0.15), tpos)
        # brass pad for two bars
        if bar_i % 2 == 0:
            pad_len = min(bar * 2, stop - t0)
            if pad_len > 0.2:
                pad = sum(brass(f, pad_len, 0.3) for f in chord) / 3
                _place(out, pan_st(pad, 0.0), t0)
        bar_i += 1
        k += 1
    # drone after the twist
    if stop < dur - 0.05:
        d = drone(dur - stop, cues.get("drone", 0.3))
        _place(out, pan_st(d, 0.0), stop)
    return out


def _place(buf, x, t):
    i = int(t * SR)
    if i >= len(buf):
        return
    j = min(len(buf), i + len(x))
    buf[i:j] += x[: j - i]


# ------------------------------------------------------------------ sfx
def gen(kind, dur=1.0):
    return {
        "whoosh": lambda: whoosh(min(0.6, dur), up=True),
        "whoosh_dn": lambda: whoosh(min(0.6, dur), up=False),
        "thunk": lambda: thunk(),
        "rumble": lambda: rumble(min(1.4, dur)),
        "crash": lambda: crash(min(1.0, dur)),
        "scrape": lambda: scrape(min(0.4, dur)),
        "ting": lambda: ting(),
        "sting": lambda: sting(),
        "creak": lambda: creak(min(0.8, dur)),
        "snap": lambda: snap(),
        "squeak": lambda: squeak(),
        "meow": lambda: meow(),
        "rustle": lambda: rustle(min(0.5, dur)),
        "water": lambda: water(min(2.0, dur)),
        "step": lambda: thunk(0.25),
    }[kind]()


def build_sfx(dur, cues):
    out = np.zeros((int(dur * SR), 2))
    for c in cues.get("sfx", []):
        x = gen(c["k"], c.get("dur", 1.0))
        g = 10 ** (float(c.get("g", -8)) / 20)
        _place(out, pan_st(x * g, float(c.get("p", 0.0))), float(c["t"]))
    return out


# ------------------------------------------------------------------ io
def write_wav(path, x):
    x = np.clip(x, -1, 1)
    pcm = (x * 32767).astype("<i2")
    os.makedirs(os.path.dirname(path) or ".", exist_ok=True)
    with wave.open(path, "wb") as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())
    print(f"wrote {path}  {len(x) / SR:.3f} s")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--dur", type=float, default=None)
    ap.add_argument("--out", default="work")
    ap.add_argument("--cues", default="work/cues.json")
    args = ap.parse_args()
    cues = load_cues(args.cues)
    dur = args.dur
    if dur is None:
        pj = os.path.join(args.out, "phrases.json")
        if os.path.exists(pj):
            with open(pj, encoding="utf-8") as f:
                dur = json.load(f)["duration"]
        else:
            ap.error("--dur is required when work/phrases.json does not exist")
    print(f"music + sfx: {dur:.3f} s, music stop at {cues.get('music_stop')}")
    write_wav(os.path.join(args.out, "music.wav"), build_music(dur, cues))
    write_wav(os.path.join(args.out, "sfx.wav"), build_sfx(dur, cues))


if __name__ == "__main__":
    main()
