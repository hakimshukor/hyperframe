#!/usr/bin/env python3
"""Generate a Malay voiceover per scene with mesolitica/Malaysian-TTS-0.6B-v1.

Reads scripts/scenes.json ([{text, image}]) and writes assets/vo1.wav ... voN.wav.

Env:
  VO_SPEAKER   husein | idayu  (default husein)
  VO_SCENES    scenes json path (default scripts/scenes.json)
  VO_DIR       output dir (default assets)
"""
import json
import os
import re
import sys

import torch

# DistilCodec's utility module uses @torch.jit.script, removed from newer torch.
if not hasattr(torch.jit, "script"):
    def _noop_script(fn=None, *args, **kwargs):
        if fn is not None and callable(fn):
            return fn
        return lambda f: f
    torch.jit.script = _noop_script

from huggingface_hub import hf_hub_download  # noqa: E402
from distilcodec import DistilCodec  # noqa: E402
from transformers import AutoModelForCausalLM, AutoTokenizer  # noqa: E402
import soundfile as sf  # noqa: E402

MODEL_ID = "mesolitica/Malaysian-TTS-0.6B-v1"
CODEC_ID = "IDEA-Emdoor/DistilCodec-v1.0"
SPEAKERS = {"husein", "idayu", "singaporean", "DisfluencySpeech",
            "singlish-speaker2050", "singlish-speaker2202", "haqkiem"}


def main():
    speaker = os.environ.get("VO_SPEAKER", "husein").strip()
    if speaker not in SPEAKERS:
        sys.exit(f"unknown speaker {speaker!r}")
    scenes_path = os.environ.get("VO_SCENES", "scripts/scenes.json")
    out_dir = os.environ.get("VO_DIR", "assets")
    os.makedirs(out_dir, exist_ok=True)
    scenes = json.load(open(scenes_path, encoding="utf-8"))
    if not scenes:
        sys.exit("no scenes")

    print("loading codec ...", flush=True)
    config_path = hf_hub_download(repo_id=CODEC_ID, filename="model_config.json")
    ckpt_path = hf_hub_download(repo_id=CODEC_ID, filename="g_00204000")
    codec = DistilCodec.from_pretrained(
        config_path=config_path, model_path=ckpt_path, use_generator=True, is_debug=False
    ).eval()

    print("loading tts model ...", flush=True)
    tokenizer = AutoTokenizer.from_pretrained(MODEL_ID)
    model = AutoModelForCausalLM.from_pretrained(MODEL_ID, dtype=torch.float32).eval()

    for i, scene in enumerate(scenes, start=1):
        text = scene["text"].strip()
        torch.manual_seed(100 + i)
        prompt = f"<|im_start|>{speaker}: {text}<|speech_start|>"
        inputs = tokenizer(prompt, return_tensors="pt", add_special_tokens=False)
        print(f"[{i}/{len(scenes)}] generating {len(text)} chars ...", flush=True)
        with torch.no_grad():
            out = model.generate(
                **inputs,
                max_new_tokens=2048,
                temperature=0.7,
                do_sample=True,
                repetition_penalty=1.1,
            )
        decoded = tokenizer.decode(out[0])
        speech_token = decoded.split("<|speech_start|>")[-1].replace("<|endoftext|>", "")
        numbers = [int(n) for n in re.findall(r"speech_(\d+)", speech_token)]
        if not numbers:
            sys.exit(f"scene {i}: model produced no speech tokens")
        audio = codec.decode_from_codes(numbers, minus_token_offset=False)
        samples = audio[0, 0].cpu().numpy()
        path = os.path.join(out_dir, f"vo{i}.wav")
        sf.write(path, samples, 24000)
        print(f"[{i}/{len(scenes)}] {path}: {len(samples) / 24000.0:.2f}s, {len(numbers)} tokens", flush=True)


if __name__ == "__main__":
    main()
