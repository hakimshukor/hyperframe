#!/usr/bin/env python3
"""Pace per-beat voiceover on an explicit curve: fast start, progressively slower finish.

Each beat's spoken rate (characters/second) is measured, then rescaled with
ffmpeg atempo (pitch preserved) to a target rate that decays linearly from
RATE_START on beat 1 to RATE_END on the last beat. Beats already close to
target are left alone; rescale is clamped so nothing sounds garbled.

Usage: python scripts/rate_vo.py <scenes.json> <assets_dir>

Env:
  RATE_START  target chars/sec on beat 1 (default 22.0)
  RATE_END    target chars/sec on the last beat (default 15.0)
  RATE_CLAMP  max fractional change per beat (default 0.30)
  RATE_MIN    lower atempo bound (default 0.80)
  RATE_MAX    upper atempo bound (default 1.32)
"""
import json
import os
import re
import subprocess
import sys
import wave


def dur_of(path):
    with wave.open(path, "rb") as w:
        return w.getnframes() / float(w.getframerate())


def main():
    scenes_path = sys.argv[1] if len(sys.argv) > 1 else "k06/scenes.json"
    assets = sys.argv[2] if len(sys.argv) > 2 else "k06/assets"
    r_start = float(os.environ.get("RATE_START", "22.0"))
    r_end = float(os.environ.get("RATE_END", "15.0"))
    clamp = float(os.environ.get("RATE_CLAMP", "0.30"))
    lo = float(os.environ.get("RATE_MIN", "0.80"))
    hi = float(os.environ.get("RATE_MAX", "1.32"))

    scenes = json.load(open(scenes_path, encoding="utf-8"))
    n = len(scenes)
    for i, sc in enumerate(scenes, start=1):
        f = os.path.join(assets, f"vo{i}.wav")
        if not os.path.isfile(f):
            raise SystemExit(f"missing audio: {f}")
        text = (sc.get("speak") or sc["text"]).strip()
        chars = len(re.sub(r"\s+", " ", text))
        dur = dur_of(f)
        natural = chars / dur
        target = r_start + (r_end - r_start) * ((i - 1) / max(n - 1, 1))
        factor = target / natural
        factor = max(1.0 - clamp, min(1.0 + clamp, factor))
        factor = max(lo, min(hi, factor))
        if abs(factor - 1.0) < 0.02:
            print(f"vo{i}: keep  {dur:.2f}s  {natural:.1f} c/s (target {target:.1f})", flush=True)
            continue
        tmp = f + ".pace.wav"
        subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", f, "-af", f"atempo={factor:.3f}",
                        "-ar", "24000", "-ac", "1", "-c:a", "pcm_s16le", tmp], check=True)
        os.replace(tmp, f)
        nd = dur_of(f)
        print(f"vo{i}: tempo {factor:.3f}  {dur:.2f}s -> {nd:.2f}s  "
              f"{natural:.1f} -> {chars / nd:.1f} c/s (target {target:.1f})", flush=True)


if __name__ == "__main__":
    main()
