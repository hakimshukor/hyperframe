#!/usr/bin/env python3
"""Generate a Malay voiceover with mesolitica/Malaysian-TTS-0.6B-v1 (preset speaker).

Env:
  VO_SCRIPT   text to speak (numbers should be spelled out)
  VO_SPEAKER  husein | idayu  (default husein)
  VO_OUT      output wav path (default assets/vo.wav)
"""
import os
import re
import sys

import torch
from huggingface_hub import hf_hub_download
from distilcodec import DistilCodec
from transformers import AutoModelForCausalLM, AutoTokenizer

MODEL_ID = "mesolitica/Malaysian-TTS-0.6B-v1"
CODEC_ID = "IDEA-Emdoor/DistilCodec-v1.0"
SPEAKERS = {"husein", "idayu", "singaporean", "DisfluencySpeech",
            "singlish-speaker2050", "singlish-speaker2202", "haqkiem"}
MAX_CHARS = 700


def main():
    script = os.environ.get("VO_SCRIPT", "").strip()
    if not script:
        sys.exit("VO_SCRIPT is empty")
    if len(script) > MAX_CHARS:
        sys.exit(f"VO_SCRIPT too long ({len(script)} chars, max {MAX_CHARS}) — split the video")
    speaker = os.environ.get("VO_SPEAKER", "husein").strip()
    if speaker not in SPEAKERS:
        sys.exit(f"unknown speaker {speaker!r}; choose one of {sorted(SPEAKERS)}")
    out = os.environ.get("VO_OUT", "assets/vo.wav")
    os.makedirs(os.path.dirname(out) or ".", exist_ok=True)

    torch.manual_seed(0)

    print("loading codec ...", flush=True)
    config_path = hf_hub_download(repo_id=CODEC_ID, filename="model_config.json")
    ckpt_path = hf_hub_download(repo_id=CODEC_ID, filename="g_00204000")
    codec = DistilCodec.from_pretrained(
        config_path=config_path, model_path=ckpt_path, use_generator=True, is_debug=False
    ).eval()

    print("loading tts model ...", flush=True)
    tokenizer = AutoTokenizer.from_pretrained(MODEL_ID)
    model = AutoModelForCausalLM.from_pretrained(MODEL_ID, dtype=torch.float32).eval()

    prompt = f"<|im_start|>{speaker}: {script}<|speech_start|>"
    inputs = tokenizer(prompt, return_tensors="pt", add_special_tokens=False)

    print("generating ...", flush=True)
    with torch.no_grad():
        generation_output = model.generate(
            **inputs,
            max_new_tokens=1024,
            temperature=0.7,
            do_sample=True,
            repetition_penalty=1.1,
        )

    speech_token = (
        tokenizer.decode(generation_output[0])
        .split("<|speech_start|>")[-1]
        .replace("<|endoftext|>", "")
    )
    numbers = [int(n) for n in re.findall(r"speech_(\d+)", speech_token)]
    if not numbers:
        sys.exit("model produced no speech tokens")

    audio = codec.decode_from_codes(numbers, minus_token_offset=False)
    samples = audio[0, 0].cpu().numpy()
    import soundfile as sf
    sf.write(out, samples, 24000)
    print(f"wrote {out}: {len(samples) / 24000.0:.2f}s, {len(numbers)} tokens", flush=True)


if __name__ == "__main__":
    main()
