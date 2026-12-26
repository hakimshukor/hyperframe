#!/usr/bin/env python3
"""Voice-clone test line with VoxCPM2 (OpenBMB, Apache-2.0) on CPU.

Env:
  REF_AUDIO   reference clip of the speaker (10-15 s, any sample rate)
  REF_TEXT    exact transcript of REF_AUDIO (enables "ultimate cloning")
  GEN_TEXT    text to speak
  OUT_DIR     output dir (default out)
  TIMESTEPS   diffusion timesteps (default 10; 5 = faster)
  CFG         cfg_value (default 2.0)
  MODES       comma list of clone modes: "ref", "ultimate" (default both)

Writes <OUT_DIR>/voxcpm2_<mode>.wav at 48 kHz and prints load/gen timing + RTF.
"""
import os
import resource
import time

import numpy as np
import soundfile as sf
import torch


def main():
    ref = os.environ["REF_AUDIO"]
    ref_text = os.environ.get("REF_TEXT", "").strip()
    text = os.environ["GEN_TEXT"].strip()
    out_dir = os.environ.get("OUT_DIR", "out")
    ts = int(os.environ.get("TIMESTEPS", "10"))
    cfg = float(os.environ.get("CFG", "2.0"))
    modes = [m.strip() for m in os.environ.get("MODES", "ref,ultimate").split(",") if m.strip()]
    os.makedirs(out_dir, exist_ok=True)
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

    for mode in modes:
        kwargs = dict(text=text, cfg_value=cfg, inference_timesteps=ts, reference_wav_path=ref)
        if mode == "ultimate":
            if not ref_text:
                print("[ultimate] skipped: no REF_TEXT", flush=True)
                continue
            kwargs.update(prompt_wav_path=ref, prompt_text=ref_text)
        t1 = time.time()
        wav = model.generate(**kwargs)
        t_gen = time.time() - t1
        wav = np.asarray(wav, dtype=np.float32).reshape(-1)
        out = os.path.join(out_dir, f"voxcpm2_{mode}.wav")
        sf.write(out, wav, sr, subtype="PCM_16")
        dur = len(wav) / sr
        peak = float(np.max(np.abs(wav))) if len(wav) else 0.0
        rms = float(np.sqrt(np.mean(wav ** 2))) if len(wav) else 0.0
        print(f"[{mode}] {out}: gen {t_gen:.1f}s audio {dur:.2f}s RTF {t_gen / max(dur, 0.01):.2f}x "
              f"peak {peak:.3f} rms {20 * np.log10(max(rms, 1e-9)):.1f} dBFS", flush=True)
        print(f"TIMING mode={mode} load={t_load:.1f}s gen={t_gen:.1f}s audio={dur:.2f}s "
              f"rtf={t_gen / max(dur, 0.01):.2f}", flush=True)

    rss = resource.getrusage(resource.RUSAGE_SELF).ru_maxrss / 1024
    print(f"[mem] peak RSS {rss:.0f} MB", flush=True)


if __name__ == "__main__":
    main()
