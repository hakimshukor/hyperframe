#!/usr/bin/env python3
"""Post-process per-beat voiceover WAVs.

1. Trim F5-TTS lead-in silence (keep 0.06s).
2. Compress internal + trailing silences longer than MIN_GAP (keep KEEP).
   Short gaps between words are untouched, so delivery stays natural but
   dead air (F5 pauses) is removed -> tighter, faster narration.
3. ffmpeg atempo (pitch-preserving), presence EQ, low-mid cut, compressor
   + makeup gain for an energetic voice.

Usage: python scripts/post_vo.py <dir>   (TEMPO env, default 1.2)
"""
import array
import glob
import os
import subprocess
import sys
import wave

THRESH = 328          # ~-40 dBFS in int16
MIN_GAP = 0.18        # only silences longer than this get compressed
KEEP = 0.07           # kept from each long silence
TEMPO = os.environ.get("TEMPO", "1.2")


def read_wav(f):
    with wave.open(f, "rb") as w:
        return w.getparams(), array.array("h", w.readframes(w.getnframes()))


def write_wav(f, params, a):
    with wave.open(f, "wb") as w:
        w.setparams(params)
        w.writeframes(a.tobytes())


def trim_lead(f):
    p, a = read_wav(f)
    sr = p.framerate
    n = len(a)
    i = 0
    while i < n and abs(a[i]) <= THRESH:
        i += 1
    cut = max(0, i - int(0.06 * sr))
    if cut:
        write_wav(f, p, a[cut:])
    return n / sr, (n - cut) / sr


def cut_gaps(f):
    p, a = read_wav(f)
    sr = p.framerate
    n = len(a)
    keep_n = int(KEEP * sr)
    min_n = int(MIN_GAP * sr)
    out = array.array("h")
    removed = 0
    cuts = 0
    i = 0
    while i < n:
        if abs(a[i]) <= THRESH:
            j = i
            while j < n and abs(a[j]) <= THRESH:
                j += 1
            run = j - i
            if run > min_n:
                out.extend(a[i:i + keep_n])
                removed += run - keep_n
                cuts += 1
            else:
                out.extend(a[i:j])
            i = j
        else:
            out.append(a[i])
            i += 1
    write_wav(f, p, out)
    return n / sr, len(out) / sr, cuts, removed / sr


def main():
    d = sys.argv[1] if len(sys.argv) > 1 else "prs/assets"
    files = sorted(glob.glob(os.path.join(d, "vo*.wav")),
                   key=lambda p: int("".join(c for c in os.path.basename(p) if c.isdigit()) or 0))
    chain = (f"atempo={TEMPO},highpass=f=85,"
             "equalizer=f=3200:t=q:w=1.0:g=2.5,equalizer=f=160:t=q:w=1.0:g=-2,"
             "acompressor=threshold=-20dB:ratio=3.5:attack=4:release=90:makeup=2")
    for f in files:
        a, b = trim_lead(f)
        b1, c, cuts, rem = cut_gaps(f)
        tmp = f + ".tmp.wav"
        subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", f, "-af", chain,
                        "-ar", "24000", "-ac", "1", "-c:a", "pcm_s16le", tmp], check=True)
        os.replace(tmp, f)
        p, arr = read_wav(f)
        dur = len(arr) / float(p.framerate)
        print(f"{os.path.basename(f)}: {a:.2f} lead {b:.2f} gaps {c:.2f} ({cuts} cuts -{rem:.2f}s) -> {dur:.2f}s", flush=True)


if __name__ == "__main__":
    main()
