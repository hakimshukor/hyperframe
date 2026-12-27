#!/usr/bin/env python3
"""Build k06/index.html — "K06: Enam Mangkuk" Swiss-editorial motion graphic. One continuous timeline.

Reads scenes.json ([{text, speak?}]) and assets/vo1..voN.wav; computes scene
starts (audio + equalised tails) so the film totals exactly 56.00s, builds
caption word timings from `text`, and injects timing JSON + <audio> tags into
template.html.

Preview without audio:
  python3 build.py --no-audio --fake 3.84,2.63,4.79,2.79,3.58,3.0,4.16,3.21,2.53,2.89,3.0,2.89
"""
import argparse
import html
import json
import os
import re
import wave

HERE = os.path.dirname(os.path.abspath(__file__))
TOTAL = None  # computed from VO + per-beat tails


def audio_durations(audio_dir, n):
    durs = []
    for i in range(1, n + 1):
        p = os.path.join(audio_dir, f"vo{i}.wav")
        if not os.path.isfile(p):
            raise SystemExit(f"missing audio: {p}")
        with wave.open(p, "rb") as w:
            durs.append(w.getnframes() / float(w.getframerate()))
    return durs


PAUSE_END = {",": 1.6, ".": 2.6, "?": 2.6, "!": 2.6, ":": 1.2, ";": 1.6}


def word_weights(words):
    out = []
    for w in words:
        wt = max(len(re.sub(r"[\W_]", "", w)), 1) + 0.7
        wt += PAUSE_END.get(w[-1] if w else "", 0.0)
        out.append(wt)
    return out


def word_timings(text, dur, em=()):
    words = text.split()
    weights = word_weights(words)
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
    tails = [float(sc.get("tail", 0.5)) for sc in scenes]
    if min(tails) < 0.18:
        raise SystemExit(f"tail too short: {min(tails):.2f}s")
    TOTAL = round(sum(durs) + sum(tails), 2)
    if TOTAL >= 60:
        raise SystemExit(f"film is {TOTAL:.2f}s; must be under 60s")

    S, t = [], 0.0
    for d, tl_ in zip(durs, tails):
        S.append(round(t, 3))
        t += d + tl_
    beats = []
    audio_tags = []
    for i, sc in enumerate(scenes, start=1):
        beats.append({
            "s": S[i - 1], "L": round(durs[i - 1] + tails[i - 1], 3), "dur": round(durs[i - 1], 3),
            "ref": float(sc.get("ref", durs[i - 1] + tails[i - 1])),
            "words": ([] if sc.get("nocap") else
                      word_timings(sc["text"].strip(), durs[i - 1], set(sc.get("em", [])))),
            "swords": word_timings(sc.get("speak", sc["text"]).strip(), durs[i - 1]),
        })
        if not args.no_audio:
            audio_tags.append(
                f'      <audio id="vo{i}" class="clip" src="assets/vo{i}.wav" '
                f'data-start="{S[i - 1]:.2f}" data-duration="{durs[i - 1]:.2f}" '
                f'data-has-audio="true" data-track-index="1"></audio>')

    timing = json.dumps({"total": TOTAL, "beats": beats}, ensure_ascii=False, separators=(",", ":"))
    tpl = open(args.template, encoding="utf-8").read()
    doc = tpl.replace("/*__TIMING__*/null", timing)
    doc = doc.replace('data-duration="48.00"', f'data-duration="{TOTAL:.2f}"', 1)
    doc = doc.replace("<!--AUDIO-->", "\n".join(audio_tags))
    with open(args.out, "w", encoding="utf-8") as fh:
        fh.write(doc)
    print(f"wrote {args.out}: total {TOTAL:.2f}s, {n} beats, tails {min(tails):.2f}-{max(tails):.2f}s, "
          f"VO {sum(durs):.2f}s, audio={'no' if args.no_audio else 'yes'}")


if __name__ == "__main__":
    main()