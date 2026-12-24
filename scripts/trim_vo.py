#!/usr/bin/env python3
"""Trim leading silence from per-beat voiceover WAVs (in place). Stdlib only.

F5-TTS pads each clip with 0.3-1.3s of lead-in silence; cutting it keeps the
edit snappy and gives the pacing back to the composition. Keeps 0.06s lead.
Usage: python scripts/trim_vo.py <dir>
"""
import array
import glob
import os
import sys
import wave

THRESH = 328  # ~0.01 full-scale for int16


def main():
    d = sys.argv[1] if len(sys.argv) > 1 else "prs/assets"
    files = sorted(glob.glob(os.path.join(d, "vo*.wav")),
                   key=lambda p: int("".join(c for c in os.path.basename(p) if c.isdigit()) or 0))
    for f in files:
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
        print(f"{os.path.basename(f)}: {n / head.framerate:.2f}s -> {(n - cut) / head.framerate:.2f}s (cut {cut / head.framerate:.2f}s)", flush=True)


if __name__ == "__main__":
    main()
