#!/usr/bin/env python3
"""Build prs/index.html — 56.0s PSR (PRS) motion graphic. One continuous timeline.

Reads scenes.json ([{text, speak?}]) and assets/vo1..voN.wav; computes scene
starts (audio + equalised tails) so the film totals exactly 56.00s, builds
caption word timings from `text`, and injects timing JSON + <audio> tags into
template.html.

Preview without audio:
  python3 build.py --no-audio --fake 4.4,2.6,4.6,2.6,3.0,2.8,3.2,3.3,2.8,4.0,2.4,3.8,2.7
"""
import argparse
import html
import json
import os
import re
import wave

HERE = os.path.dirname(os.path.abspath(__file__))
TOTAL = 58.0


def audio_durations(audio_dir, n):
    durs = []
    for i in range(1, n + 1):
        p = os.path.join(audio_dir, f"vo{i}.wav")
        if not os.path.isfile(p):
            raise SystemExit(f"missing audio: {p}")
        with wave.open(p, "rb") as w:
            durs.append(w.getnframes() / float(w.getframerate()))
    return durs


def word_timings(text, dur, em=()):
    words = text.split()
    weights = [max(len(re.sub(r"[^\w]", "", w)), 1) + 0.6 for w in words]
    total = sum(weights)
    out, acc = [], 0.0
    for j, (w, wt) in enumerate(zip(words, weights)):
        out.append({"w": w, "ws": round(dur * acc / total, 3), "wd": round(dur * wt / total, 3),
                    "em": j in em})
        acc += wt
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=os.path.join(HERE, "index.html"))
    ap.add_argument("--scenes", default=os.path.join(HERE, "scenes.json"))
    ap.add_argument("--audio-dir", default=os.path.join(HERE, "assets"))
    ap.add_argument("--template", default=os.path.join(HERE, "template.tpl"))
    ap.add_argument("--fake", default="")
    ap.add_argument("--no-audio", action="store_true")
    args = ap.parse_args()

    scenes = json.load(open(args.scenes, encoding="utf-8"))
    n = len(scenes)
    durs = ([float(x) for x in args.fake.split(",")] if args.fake
            else audio_durations(args.audio_dir, n))
    if len(durs) != n:
        raise SystemExit("duration count != scene count")
    rem = TOTAL - sum(durs)
    wts = [float(sc.get("tail", 1.0)) for sc in scenes]
    tails = [rem * w / sum(wts) for w in wts]
    if min(tails) < 0.10:
        raise SystemExit(f"voiceover too long: {sum(durs):.2f}s for {TOTAL}s total (min tail {min(tails):.2f}s)")

    S, t = [], 0.0
    for d, tl_ in zip(durs, tails):
        S.append(round(t, 3))
        t += d + tl_
    beats = []
    audio_tags = []
    for i, sc in enumerate(scenes, start=1):
        beats.append({
            "s": S[i - 1], "L": round(durs[i - 1] + tails[i - 1], 3), "dur": round(durs[i - 1], 3),
            "words": word_timings(sc["text"].strip(), durs[i - 1], set(sc.get("em", []))),
        })
        if not args.no_audio:
            audio_tags.append(
                f'      <audio id="vo{i}" class="clip" src="assets/vo{i}.wav" '
                f'data-start="{S[i - 1]:.2f}" data-duration="{durs[i - 1]:.2f}" '
                f'data-has-audio="true" data-track-index="1"></audio>')

    timing = json.dumps({"total": TOTAL, "beats": beats}, ensure_ascii=False, separators=(",", ":"))
    tpl = open(args.template, encoding="utf-8").read()
    doc = tpl.replace("/*__TIMING__*/null", timing)
    doc = doc.replace('data-duration="56.00"', f'data-duration="{TOTAL:.2f}"')
    doc = doc.replace("<!--AUDIO-->", "\n".join(audio_tags))
    with open(args.out, "w", encoding="utf-8") as fh:
        fh.write(doc)
    print(f"wrote {args.out}: total {TOTAL:.2f}s, {n} beats, tails {min(tails):.2f}-{max(tails):.2f}s, "
          f"VO {sum(durs):.2f}s, audio={'no' if args.no_audio else 'yes'}")


if __name__ == "__main__":
    main()
