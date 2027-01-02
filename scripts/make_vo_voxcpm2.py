#!/usr/bin/env python3
"""Per-beat / single-line voiceover with the speaker's cloned voice (VoxCPM2, ref mode).

Loads the model ONCE, then synthesises the requested beats.

Env:
  REF_AUDIO   reference clip of the speaker (required)
  REF_TEXT    exact transcript of REF_AUDIO (only used with ULTIMATE=1)
  ULTIMATE    "1" = audio-continuation clone (ref + transcript); default ref-only
  VO_SCENES   scenes json (e.g. k06/scenes.json) -> per-beat mode, uses "speak" or "text"
  VO_DIR      output dir for per-beat wavs (default: assets next to scenes json)
  BEATS       optional subset e.g. "1 2 3" (default: all)
  GEN_TEXT    single-line mode when VO_SCENES is not set
  OUT_DIR     output dir for single-line mode (default out)
  TIMESTEPS   diffusion timesteps (default 10)
  CFG         cfg_value (default 2.0)
  STYLE       optional delivery direction for ref mode, e.g.
              "warm, conversational, expressive, natural intonation".
              Prepended as "(STYLE) " control instruction in VoxCPM2 (timbre is
              still cloned from REF_AUDIO). Ignored in ultimate mode (VoxCPM2
              drops control instructions in Hi-Fi/continuation mode).
  MODES       single-line only: comma list of ref,ultimate (default ref)
"""
import json
import os
import resource
import time

import numpy as np
import soundfile as sf
import torch


def main():
    ref = os.environ["REF_AUDIO"]
    ref_text = os.environ.get("REF_TEXT", "").strip()
    ultimate_default = os.environ.get("ULTIMATE", "0").strip() == "1"
    ts = int(os.environ.get("TIMESTEPS", "10"))
    cfg = float(os.environ.get("CFG", "2.0"))
    style = os.environ.get("STYLE", "").strip().strip("()")
    torch.set_num_threads(max(1, os.cpu_count() or 4))

    # torch 2.16 dropped torch.jit.script; voxcpm 2.0.3 only uses it as a
    # decorator on an elementwise helper (snake), so a pass-through is safe.
    if not hasattr(torch.jit, "script"):
        def _noop_script(obj=None, *a, **k):
            if callable(obj):
                return obj
            return lambda f: f
        torch.jit.script = _noop_script

    from voxcpm import VoxCPM

    t0 = time.time()
    model = VoxCPM.from_pretrained(
        "openbmb/VoxCPM2", load_denoiser=False, optimize=False, device="cpu"
    )
    t_load = time.time() - t0
    sr = model.tts_model.sample_rate
    print(f"[load] {t_load:.1f}s (threads={torch.get_num_threads()}) sr={sr}", flush=True)

    def synth(text, mode):
        if style and mode == "ref" and not text.startswith("("):
            text = f"({style}) {text}"
        kwargs = dict(text=text, cfg_value=cfg, inference_timesteps=ts, reference_wav_path=ref)
        if mode == "ultimate":
            if not ref_text:
                return None, 0.0
            kwargs.update(prompt_wav_path=ref, prompt_text=ref_text)
        t1 = time.time()
        wav = model.generate(**kwargs)
        t_gen = time.time() - t1
        return np.asarray(wav, dtype=np.float32).reshape(-1), t_gen

    scenes_path = os.environ.get("VO_SCENES", "").strip()
    if scenes_path:
        scenes = json.load(open(scenes_path, encoding="utf-8"))
        out_dir = os.environ.get("VO_DIR") or os.path.join(os.path.dirname(scenes_path), "assets")
        os.makedirs(out_dir, exist_ok=True)
        beats = os.environ.get("BEATS", "").split()
        idx = [int(b) for b in beats] if beats else list(range(1, len(scenes) + 1))
        mode = "ultimate" if ultimate_default else "ref"
        for i in idx:
            scene = scenes[i - 1]
            text = (scene.get("speak") or scene["text"]).strip()
            print(f"[{i}/{len(scenes)}] synth ({len(text)} chars): {text[:70]}", flush=True)
            wav, t_gen = synth(text, mode)
            if wav is None:
                raise SystemExit("ULTIMATE=1 needs REF_TEXT")
            path = os.path.join(out_dir, f"vo{i}.wav")
            sf.write(path, wav, sr, subtype="PCM_16")
            dur = len(wav) / sr
            print(f"[{i}/{len(scenes)}] {path}: {dur:.2f}s gen {t_gen:.1f}s "
                  f"rtf {t_gen / max(dur, 0.01):.2f}x", flush=True)
    else:
        text = os.environ["GEN_TEXT"].strip()
        out_dir = os.environ.get("OUT_DIR", "out")
        os.makedirs(out_dir, exist_ok=True)
        modes = [m.strip() for m in os.environ.get("MODES", "ref").split(",") if m.strip()]
        for mode in modes:
            wav, t_gen = synth(text, mode)
            if wav is None:
                print("[ultimate] skipped: no REF_TEXT", flush=True)
                continue
            out = os.path.join(out_dir, f"voxcpm2_{mode}.wav")
            sf.write(out, wav, sr, subtype="PCM_16")
            dur = len(wav) / sr
            rms = float(np.sqrt(np.mean(wav ** 2))) if len(wav) else 0.0
            print(f"[{mode}] {out}: gen {t_gen:.1f}s audio {dur:.2f}s "
                  f"RTF {t_gen / max(dur, 0.01):.2f}x rms {20 * np.log10(max(rms, 1e-9)):.1f} dBFS",
                  flush=True)
            print(f"TIMING mode={mode} load={t_load:.1f}s gen={t_gen:.1f}s audio={dur:.2f}s "
                  f"rtf={t_gen / max(dur, 0.01):.2f}", flush=True)

    rss = resource.getrusage(resource.RUSAGE_SELF).ru_maxrss / 1024
    print(f"[mem] peak RSS {rss:.0f} MB", flush=True)


if __name__ == "__main__":
    main()
