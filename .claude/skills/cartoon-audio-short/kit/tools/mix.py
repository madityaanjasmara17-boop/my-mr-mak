"""Level-locked mix: music and SFX at exactly 50 % of the voice (-6 dB, gated RMS).

    python tools/mix.py voice.mp3 work/music.wav work/sfx.wav --out work/mix.wav

No ducking, no compression of the voice. One linear gain per stem, SFX peaks capped
at 0.7 x the voice peak, then a single look-ahead peak limiter on the summed mix.
Writes mix.wav (48 kHz stereo 24-bit) and voice/music/sfx stems at mix gain.
"""
import argparse
import os
import subprocess
import sys
import wave

import numpy as np

SR = 48000
TARGET = 0.5012  # -6 dB


def read_wav(path):
    with wave.open(path, "rb") as w:
        ch, sw, sr, n = w.getnchannels(), w.getsampwidth(), w.getframerate(), w.getnframes()
        raw = w.readframes(n)
    if sw == 2:
        x = np.frombuffer(raw, "<i2").astype(np.float64) / 32768.0
    elif sw == 3:
        b = np.frombuffer(raw, np.uint8).reshape(-1, 3).astype(np.int32)
        v = b[:, 0] | (b[:, 1] << 8) | (b[:, 2] << 16)
        v = np.where(v & 0x800000, v - 0x1000000, v)
        x = v.astype(np.float64) / 8388608.0
    elif sw == 4:
        x = np.frombuffer(raw, "<i4").astype(np.float64) / 2147483648.0
    else:
        sys.exit(f"unsupported sample width {sw} in {path}")
    x = x.reshape(-1, ch)
    if ch == 1:
        x = np.repeat(x, 2, axis=1)
    if sr != SR:
        sys.exit(f"{path}: {sr} Hz, expected {SR}")
    return x


def write_wav24(path, x):
    x = np.clip(x, -1.0, 1.0)
    v = np.round(x * 8388607.0).astype(np.int32).reshape(-1)
    b = np.empty((len(v), 3), dtype=np.uint8)
    b[:, 0] = v & 0xFF
    b[:, 1] = (v >> 8) & 0xFF
    b[:, 2] = (v >> 16) & 0xFF
    with wave.open(path, "wb") as w:
        w.setnchannels(2)
        w.setsampwidth(3)
        w.setframerate(SR)
        w.writeframes(b.tobytes())


def decode_voice(path, out):
    subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", path, "-ac", "2", "-ar", str(SR), "-f", "wav", out], check=True)
    return read_wav(out)


def gated_rms(x):
    m = x.mean(axis=1)
    win = int(0.05 * SR)
    n = len(m) // win
    if n < 2:
        return float(np.sqrt(np.mean(m * m) + 1e-12))
    b = m[: n * win].reshape(n, win)
    r = np.sqrt(np.mean(b * b, axis=1) + 1e-12)
    gate = 0.05 * float(np.percentile(r, 95))
    keep = r > gate
    if not keep.any():
        return float(np.sqrt(np.mean(m * m) + 1e-12))
    return float(np.sqrt(np.mean(r[keep] ** 2)))


def fit(x, n):
    if len(x) >= n:
        return x[:n]
    return np.pad(x, ((0, n - len(x)), (0, 0)))


def limit(x, ceil=0.89):
    """Look-ahead peak limiter on a 1 ms envelope, stereo-linked."""
    hop = 48
    n = len(x)
    nb = n // hop
    env = np.abs(x[: nb * hop]).reshape(nb, hop, 2).max(axis=(1, 2))
    need = np.minimum(1.0, ceil / np.maximum(env, 1e-6))
    # 6 ms look-ahead: take the minimum of the next few blocks
    la = 6
    pad = np.pad(need, (0, la), constant_values=1.0)
    need2 = np.array([pad[i:i + la + 1].min() for i in range(nb)])
    # 90 ms release when the gain comes back up
    g = np.empty(nb)
    cur = 1.0
    k = math_exp(nb)
    for i in range(nb):
        target = need2[i]
        cur = target if target < cur else cur + (target - cur) * k
        g[i] = cur
    gains = np.interp(np.arange(n) / hop, np.arange(nb), g, right=1.0)
    return x * gains[:, None]


def math_exp(nb):
    return 1.0 - pow(0.001, 1.0 / max(1.0, nb * 48 / SR / 0.09))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("voice")
    ap.add_argument("music")
    ap.add_argument("sfx")
    ap.add_argument("--out", default="work/mix.wav")
    ap.add_argument("--stems", default="work")
    args = ap.parse_args()

    outdir = os.path.dirname(args.out) or "."
    os.makedirs(outdir, exist_ok=True)
    tmp = os.path.join(outdir, "_voice48k.wav")
    v = decode_voice(args.voice, tmp)
    n = len(v)
    m = fit(read_wav(args.music), n)
    s = fit(read_wav(args.sfx), n)

    v_rms = gated_rms(v)
    m_rms = gated_rms(m)
    s_rms = gated_rms(s)
    m_gain = TARGET * v_rms / max(m_rms, 1e-9)
    s_gain = TARGET * v_rms / max(s_rms, 1e-9)
    v_peak = float(np.abs(v).max())
    s_peak = float(np.abs(s).max()) * s_gain
    if s_peak > 0.7 * v_peak:
        s_gain *= 0.7 * v_peak / s_peak
    m *= m_gain
    s *= s_gain

    mix = limit(v + m + s)
    write_wav24(args.out, mix)
    os.makedirs(args.stems, exist_ok=True)
    write_wav24(os.path.join(args.stems, "stem_voice.wav"), v)
    write_wav24(os.path.join(args.stems, "stem_music.wav"), m)
    write_wav24(os.path.join(args.stems, "stem_sfx.wav"), s)

    db = lambda a, b: 20 * np.log10(max(a, 1e-9) / max(b, 1e-9))
    print(f"voice gated RMS {v_rms:.4f}  peak {v_peak:.3f}")
    print(f"music: gain {m_gain:.3f}  -> {db(gated_rms(m), v_rms):+.1f} dB vs voice  (target -6.0)")
    print(f"sfx:   gain {s_gain:.3f}  -> {db(gated_rms(s), v_rms):+.1f} dB vs voice  peak {np.abs(s).max():.3f} (<= {0.7 * v_peak:.3f})")
    print(f"mix peak {np.abs(mix).max():.3f}  -> {args.out}")


if __name__ == "__main__":
    main()
