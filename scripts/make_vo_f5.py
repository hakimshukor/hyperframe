#!/usr/bin/env python3
"""Per-beat voiceover with the speaker's cloned voice (F5-TTS + Malaysian-F5-TTS-v3).

Loads the model ONCE, then synthesises the requested beats.

Env:
  VO_SCENES   scenes json (default prs/scenes.json) -> uses "speak" if present
  VO_DIR      output dir (default prs/assets)
  REF_AUDIO   reference clip of the speaker (required)
  REF_TEXT    reference transcript ("" lets F5 auto-transcribe)
  BEATS       optional subset e.g. "1 2 3" (default: all)
  NFE_STEP    diffusion steps (default 32)
"""
import json
import os

import soundfile as sf
import torch
from cached_path import cached_path
from hydra.utils import get_class
from omegaconf import OmegaConf
from importlib.resources import files as pkg_files

from f5_tts.infer.utils_infer import (
    infer_process,
    load_model,
    load_vocoder,
    preprocess_ref_audio_text,
)


def main():
    scenes = json.load(open(os.environ.get("VO_SCENES", "prs/scenes.json"), encoding="utf-8"))
    out_dir = os.environ.get("VO_DIR", "prs/assets")
    os.makedirs(out_dir, exist_ok=True)
    ref_audio_in = os.environ["REF_AUDIO"]
    ref_text = os.environ.get("REF_TEXT", "")
    beats = os.environ.get("BEATS", "").split()
    idx = [int(b) for b in beats] if beats else list(range(1, len(scenes) + 1))
    nfe = int(os.environ.get("NFE_STEP", "32"))
    device = "cpu"
    torch.set_num_threads(4)

    vocoder = load_vocoder(vocoder_name="vocos", is_local=False, local_path="", device=device)
    model = "F5TTS_v1_Base"
    cfg = OmegaConf.load(str(pkg_files("f5_tts").joinpath(f"configs/{model}.yaml")))
    model_cls = get_class(f"f5_tts.model.{cfg.model.backbone}")
    ckpt = str(cached_path("hf://mesolitica/Malaysian-F5-TTS-v3/checkpoints/model_220000.pt"))
    ema_model = load_model(model_cls, cfg.model.arch, ckpt, mel_spec_type="vocos",
                           vocab_file="", device=device)

    ref_audio, ref_text_proc = preprocess_ref_audio_text(ref_audio_in, ref_text)
    for i in idx:
        text = (scenes[i - 1].get("speak") or scenes[i - 1]["text"]).strip()
        print(f"[{i}/{len(scenes)}] synth ({len(text)} chars): {text[:70]}", flush=True)
        audio, sr, _ = infer_process(
            ref_audio, ref_text_proc, text, ema_model, vocoder,
            mel_spec_type="vocos", nfe_step=nfe, cfg_strength=2.0,
            sway_sampling_coef=-1.0, speed=float(os.environ.get("SPEED", "1.0")), device=device,
        )
        path = os.path.join(out_dir, f"vo{i}.wav")
        sf.write(path, audio, sr)
        print(f"[{i}/{len(scenes)}] {path}: {len(audio) / sr:.2f}s", flush=True)


if __name__ == "__main__":
    main()
