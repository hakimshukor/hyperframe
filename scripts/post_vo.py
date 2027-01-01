#!/usr/bin/env python3
"""Post-process per-beat voiceover WAVs (VoxCPM2 48 kHz source).

1. Trim lead-in silence (keep 0.05s).
2. Compress internal + trailing silences longer than MIN_GAP (keep KEEP).
3. Chain: high-pass 110Hz + presence EQ +1.5dB @3.2k. No afftdn and no
   compressor: VoxCPM2 output is already clean (-50 dB floor) and levelled;
   afftdn on clean TTS added a hollow "musical noise" tail (Hakim: "bergema")
   and the compressor's makeup gain lifted the noise floor by ~6 dB.
4. Keep 48 kHz (OUT_SR); the 24 kHz downmix was an F5-TTS-era left-over.
5. QA: print noise floor (10th percentile of 20ms RMS, dBFS); flag > QA_FLOOR.

Usage: python scripts/post_vo.py <dir>
"""
import array
import glob
import math
import os
import subprocess
import sys
import wave

THRESH = 328          # ~-40 dBFS int16
MIN_GAP = 0.16
KEEP = 0.06
TEMPO = os.environ.get("TEMPO", "1.0")
NF = os.environ.get("DENOISE_NF", "-34")
NR = int(os.environ.get("DENOISE_NR", "0"))   # 0 = skip afftdn (clean VoxCPM2 source)
QA_FLOOR = float(os.environ.get("QA_FLOOR", "-38"))
OUT_SR = os.environ.get("OUT_SR", "48000")   # keep VoxCPM2 48 kHz; 24k was F5-era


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
    i = 0
    while i < len(a) and abs(a[i]) <= THRESH:
        i += 1
    cut = max(0, i - int(0.05 * sr))
    if cut:
        write_wav(f, p, a[cut:])
    return len(a) / sr, (len(a) - cut) / sr


def cut_gaps(f):
    p, a = read_wav(f)
    sr = p.framerate
    n = len(a)
    keep_n = int(KEEP * sr)
    min_n = int(MIN_GAP * sr)
    out = array.array("h")
    cuts = 0
    removed = 0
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
    return len(out) / sr, cuts, removed / sr


def noise_floor(f):
    p, a = read_wav(f)
    sr = p.framerate
    fl = int(0.02 * sr)
    n = len(a) // fl
    if n < 3:
        return -90.0
    rms = []
    for k in range(n):
        seg = a[k * fl:(k + 1) * fl]
        s = 0
        for v in seg:
            s += v * v
        rms.append(math.sqrt(s / fl) + 1e-9)
    rms.sort()
    return 20 * math.log10(max(rms[max(0, int(n * 0.1) - 1)] / 32768.0, 1e-9))


def main():
    d = sys.argv[1] if len(sys.argv) > 1 else "nanti/assets"
    files = sorted(glob.glob(os.path.join(d, "vo*.wav")),
                   key=lambda p: int("".join(c for c in os.path.basename(p) if c.isdigit()) or 0))
    parts = []
    if TEMPO != "1.0":
        parts.append(f"atempo={TEMPO}")
    parts += ["highpass=f=110"]
    if NR > 0:
        # spectral denoise only when the source actually needs it: VoxCPM2 output
        # already sits at -50 dB, and afftdn on clean TTS adds a hollow/echoey
        # "musical noise" texture (Hakim: "bergema").
        parts += [f"afftdn=nf={NF}:nr={NR}"]
    # no compressor: VoxCPM2 output is already level and compressed; makeup
    # gain lifted the -50 dB floor to -35 and made the room sound louder.
    parts += ["equalizer=f=3200:t=q:w=1.0:g=1.5"]
    chain = ",".join(parts)
    for f in files:
        trim_lead(f)
        cut_gaps(f)
        tmp = f + ".tmp.wav"
        subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", f, "-af", chain,
                        "-ar", OUT_SR, "-ac", "1", "-c:a", "pcm_s16le", tmp], check=True)
        os.replace(tmp, f)
        p, arr = read_wav(f)
        dur = len(arr) / float(p.framerate)
        nf = noise_floor(f)
        flag = "" if nf <= QA_FLOOR else "  <-- NOISY"
        print(f"{os.path.basename(f)}: {dur:.2f}s floor {nf:.1f} dB{flag}", flush=True)


if __name__ == "__main__":
    main()
