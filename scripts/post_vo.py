#!/usr/bin/env python3
"""Post-process per-beat voiceover WAVs: trim lead-in silence, +20% tempo, energy EQ.

1. Cut the 0.3-1.3s lead-in silence F5-TTS pads at the start of each clip.
2. ffmpeg atempo=1.2 (pitch-preserving), light presence boost, low-mid cut,
   compressor + makeup gain for a more energetic delivery.
Usage: python scripts/post_vo.py <dir>   (TEMPO env overrides 1.2)
"""
import array
import glob
import os
import subprocess
import sys
import wave

THRESH = 328  # ~0.01 full-scale for int16
TEMPO = os.environ.get("TEMPO", "1.2")


def trim_lead(f):
    with wave.open(f, "rb") as w:
        head = w.getparams()
        a = array.array("h")
        a.frombytes(w.readframes(w.getnframes()))
    n = len(a)
    i = 0
    while i < n and abs(a[i]) <= THRESH:
        i += 1
    cut = max(0, i - int(0.06 * head.framerate))
    if cut > 0:
        with wave.open(f, "wb") as w:
            w.setparams(head)
            w.writeframes(a[cut:].tobytes())
    return n / head.framerate, (n - cut) / head.framerate


def main():
    d = sys.argv[1] if len(sys.argv) > 1 else "prs/assets"
    files = sorted(glob.glob(os.path.join(d, "vo*.wav")),
                   key=lambda p: int("".join(c for c in os.path.basename(p) if c.isdigit()) or 0))
    chain = (f"atempo={TEMPO},highpass=f=85,"
             "equalizer=f=3200:t=q:w=1.0:g=2.5,equalizer=f=160:t=q:w=1.0:g=-2,"
             "acompressor=threshold=-20dB:ratio=3.5:attack=4:release=90:makeup=2")
    for f in files:
        a, b = trim_lead(f)
        tmp = f + ".tmp.wav"
        subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", f, "-af", chain,
                        "-ar", "24000", "-ac", "1", "-c:a", "pcm_s16le", tmp], check=True)
        os.replace(tmp, f)
        with wave.open(f, "rb") as w:
            dur = w.getnframes() / float(w.getframerate())
        print(f"{os.path.basename(f)}: {a:.2f}s -> trim {b:.2f}s -> post {dur:.2f}s", flush=True)


if __name__ == "__main__":
    main()
