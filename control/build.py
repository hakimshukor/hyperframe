#!/usr/bin/env python3
"""Build control/index.html from template.tpl + scenes.json + per-beat VO wavs.

Total is NOT fixed: VO lengths + each scene's `tail` seconds.
"""
import argparse
import json
import os
import re
import wave

HERE = os.path.dirname(os.path.abspath(__file__))
MAX_TOTAL = 150.0
PAUSE_END = {",": 1.6, ".": 2.6, "?": 2.6, "!": 2.6, ":": 1.2, ";": 1.6}


def spoken_len(tok):
    """Approximate spoken length of a display token (digits spelled in Malay)."""
    clean = re.sub(r"[^\w%]", "", tok)
    if re.search(r"\d", tok):
        digits = re.sub(r"[^\d.]", "", tok)
        return max(len(clean), len(digits.replace(".", "")) * 3 + 4)
    return len(clean)


def word_timings(text, dur, em_words=()):
    words = text.split()
    if not words or dur <= 0:
        return []
    weights = [max(spoken_len(w), 1) + 0.7 + PAUSE_END.get(w[-1] if w else "", 0.0)
               for w in words]
    total = sum(weights)
    em_norm = {re.sub(r"[^\w%]", "", e).lower() for e in em_words}
    out, acc = [], 0.0
    for w, wt in zip(words, weights):
        out.append({"w": w, "ws": round(dur * acc / total, 3),
                    "wd": round(dur * wt / total, 3),
                    "em": re.sub(r"[^\w%]", "", w).lower() in em_norm})
        acc += wt
    return out


def audio_durations(audio_dir, n):
    durs = []
    for i in range(1, n + 1):
        p = os.path.join(audio_dir, f"vo{i}.wav")
        if not os.path.isfile(p):
            raise SystemExit(f"missing audio: {p}")
        with wave.open(p, "rb") as w:
            durs.append(w.getnframes() / float(w.getframerate()))
    return durs


def find_word(beat, target):
    """Absolute time of the first spoken `target` inside a beat, or None."""
    t = re.sub(r"[^\w%]", "", str(target)).lower()
    for sw in beat.get("swords", []):
        w = re.sub(r"[^\w%]", "", sw["w"]).lower()
        if w == t or w.startswith(t):
            return beat["s"] + sw["ws"]
    return None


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

    tails = [float(sc.get("tail", 1.0)) for sc in scenes]
    vo_sum = sum(durs)
    total = round(vo_sum + sum(tails), 2)
    if total > MAX_TOTAL + 0.005:
        raise SystemExit(f"film is {total:.2f}s; must be <= {MAX_TOTAL:.0f}s")

    starts, t = [], 0.0
    for d, tail in zip(durs, tails):
        starts.append(round(t, 3))
        t += d + tail

    beats, audio_tags = [], []
    for i, sc in enumerate(scenes):
        beats.append({
            "s": starts[i],
            "L": round(durs[i] + tails[i], 3),
            "dur": round(durs[i], 3),
            "tail": round(tails[i], 3),
            "words": word_timings(sc.get("text", "").strip(), durs[i], sc.get("em_words", [])),
            "swords": word_timings(sc.get("speak", sc.get("text", "")).strip(), durs[i]),
        })
        if not args.no_audio:
            audio_tags.append(
                f'      <audio id="vo{i+1}" class="clip" src="assets/vo{i+1}.wav" '
                f'data-start="{starts[i]:.2f}" data-duration="{durs[i]:.2f}" '
                f'data-has-audio="true" data-track-index="1"></audio>'
            )

    if not args.no_audio:
        audio_tags.append(
            f'      <audio id="music" class="clip" src="assets/music_bed.mp3" '
            f'data-start="0.00" data-duration="{total:.2f}" data-has-audio="true" '
            f'data-track-index="2"></audio>'
        )

        def wav_dur(name):
            with wave.open(os.path.join(args.audio_dir, name), "rb") as w:
                return w.getnframes() / float(w.getframerate())

        sfx = [("sfx_whoosh0", "sfx_whoosh.wav", starts[0] + 0.02)]

        def at(i, word):
            v = find_word(beats[i], word)
            return v if v is not None else starts[i] + 0.3

        # beat 0: tab pop on excited, tilt on nervous
        sfx.append(("sfx_pop0", "sfx_pop.wav", at(0, "excited")))
        sfx.append(("sfx_pop0b", "sfx_pop.wav", at(0, "nervous")))
        # beat 1: thesis ring pulse
        sfx.append(("sfx_chime1", "sfx_chime.wav", at(1, "control")))
        # beats 2-5: one thud per out-of-control beat start
        for k, i in enumerate((2, 3, 4, 5)):
            sfx.append((f"sfx_thud{i}", "sfx_thud.wav", starts[i] + 0.02))
        # beat 6: ticks on the receipt strikes
        t0 = at(6, "contohnya")
        span = max(starts[6] + beats[6]["L"] - 0.3 - t0, 0.4)
        for k in range(5):
            sfx.append((f"sfx_tick6_{k}", "sfx_tick.wav", t0 + span * k / 5.0))
        # beat 7: pops on the four coins
        for k, w in enumerate(("tetapkan", "simpanan", "dulu", "belanja")):
            sfx.append((f"sfx_coin{k}", "sfx_pop.wav", at(7, w)))
        # beat 8: chime on objective
        sfx.append(("sfx_chime8", "sfx_chime.wav", at(8, "objective")))
        # beat 9: sweep thud on perasaan
        sfx.append(("sfx_thud9", "sfx_thud.wav", at(9, "perasaan")))
        # beat 10: block ticks then settle
        t0 = at(10, "empat")
        span = max(at(10, "konsisten") - t0, 0.3)
        for k in range(4):
            sfx.append((f"sfx_blk{k}", "sfx_tick.wav", t0 + span * k / 4.0))
        sfx.append(("sfx_thud10", "sfx_thud.wav", at(10, "bahagian")))
        # beat 11: end card
        sfx.append(("sfx_thud11", "sfx_thud.wav", starts[11] + 0.02))

        for sid, fname, at_t in sfx:
            if at_t < 0:
                at_t = 0.0
            audio_tags.append(
                f'      <audio id="{sid}" class="clip" src="assets/{fname}" '
                f'data-start="{at_t:.2f}" data-duration="{wav_dur(fname):.2f}" '
                f'data-has-audio="true" data-track-index="3"></audio>'
            )

    timing = json.dumps({"total": total, "beats": beats},
                        ensure_ascii=False, separators=(",", ":"))
    tpl = open(args.template, encoding="utf-8").read()
    doc = tpl.replace("/*__TIMING__*/null", timing)
    doc = doc.replace('data-duration="0.00"', f'data-duration="{total:.2f}"', 1)
    doc = doc.replace("<!--AUDIO-->", "\n".join(audio_tags))
    with open(args.out, "w", encoding="utf-8") as fh:
        fh.write(doc)
    print(f"wrote {args.out}: total {total:.2f}s, {n} beats, VO {vo_sum:.2f}s, "
          f"tails {min(tails):.2f}-{max(tails):.2f}s, audio={'no' if args.no_audio else 'yes'}")


if __name__ == "__main__":
    main()
