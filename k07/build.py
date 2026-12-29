#!/usr/bin/env python3
"""Build k07/index.html from template.tpl + scenes.json + per-beat VO wavs.

Total is normalised to exactly 118.00s by distributing the remaining time
across beats using each scene's `tail` weight (end card gets the biggest hold).
"""
import argparse
import json
import os
import wave

HERE = os.path.dirname(os.path.abspath(__file__))
TARGET = 118.0
MAX_TOTAL = 120.0


def audio_durations(audio_dir, n):
    durs = []
    for i in range(1, n + 1):
        p = os.path.join(audio_dir, f"vo{i}.wav")
        if not os.path.isfile(p):
            raise SystemExit(f"missing audio: {p}")
        with wave.open(p, "rb") as w:
            durs.append(w.getnframes() / float(w.getframerate()))
    return durs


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

    weights = [float(sc.get("tail", 1.0)) for sc in scenes]
    vo_sum = sum(durs)
    if vo_sum >= TARGET:
        raise SystemExit(f"VO alone is {vo_sum:.2f}s; over the {TARGET:.0f}s target")
    rem = TARGET - vo_sum
    tails = [rem * w / sum(weights) for w in weights]
    if min(tails) < 0.12:
        raise SystemExit(f"tail too short: {min(tails):.2f}s")
    total = round(sum(durs) + sum(tails), 2)
    if total > MAX_TOTAL + 0.005:
        raise SystemExit(f"film is {total:.2f}s; must be <= {MAX_TOTAL:.0f}s")

    starts, t = [], 0.0
    for d, tail in zip(durs, tails):
        starts.append(round(t, 3))
        t += d + tail

    beats = []
    audio_tags = []
    for i, sc in enumerate(scenes):
        beats.append({
            "s": starts[i],
            "L": round(durs[i] + tails[i], 3),
            "dur": round(durs[i], 3),
            "tail": round(tails[i], 3),
            "w": weights[i],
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

        sfx = [
            ("sfx_pop1", "sfx_pop.wav", starts[0] + 0.35),
            ("sfx_whoosh1", "sfx_whoosh.wav", starts[2]),
            ("sfx_whoosh2", "sfx_whoosh.wav", starts[3]),
            ("sfx_whoosh3", "sfx_whoosh.wav", starts[4]),
            ("sfx_ticks", "sfx_ticks12.wav", starts[4] + 0.45),
            ("sfx_whoosh4", "sfx_whoosh.wav", starts[5]),
            ("sfx_whoosh5", "sfx_whoosh.wav", starts[6]),
            ("sfx_pop2", "sfx_pop.wav", starts[7] + 0.1),
            ("sfx_chime1", "sfx_chime.wav", starts[7] + 1.1),
            ("sfx_whoosh6", "sfx_whoosh.wav", starts[8] + 0.1),
            ("sfx_thud", "sfx_thud.wav", starts[9] + (durs[9] + tails[9]) * 0.55),
            ("sfx_chime2", "sfx_chime.wav", starts[11] + 0.2),
        ]
        for sid, fname, at in sfx:
            audio_tags.append(
                f'      <audio id="{sid}" class="clip" src="assets/{fname}" '
                f'data-start="{at:.2f}" data-duration="{wav_dur(fname):.2f}" '
                f'data-has-audio="true" data-track-index="3"></audio>'
            )

    timing = json.dumps({"total": total, "beats": beats},
                        ensure_ascii=False, separators=(",", ":"))
    tpl = open(args.template, encoding="utf-8").read()
    doc = tpl.replace("/*__TIMING__*/null", timing)
    doc = doc.replace('data-duration="118.00"', f'data-duration="{total:.2f}"', 1)
    doc = doc.replace("<!--AUDIO-->", "\n".join(audio_tags))
    with open(args.out, "w", encoding="utf-8") as fh:
        fh.write(doc)
    print(f"wrote {args.out}: total {total:.2f}s, {n} beats, VO {vo_sum:.2f}s, "
          f"tails {min(tails):.2f}-{max(tails):.2f}s, audio={'no' if args.no_audio else 'yes'}")


if __name__ == "__main__":
    main()
