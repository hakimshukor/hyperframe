#!/usr/bin/env python3
"""Build k07/index.html from template.tpl + scenes.json + per-beat VO wavs.

Total is normalised to exactly 98.00s by distributing the remaining time
across beats using each scene's `tail` weight (end card gets the biggest hold).
Word-level caption cues are generated per sentence from `text` (display, with
numerals) and timed against the spoken `speak` sentence lengths.
"""
import argparse
import json
import os
import re
import wave

HERE = os.path.dirname(os.path.abspath(__file__))
TARGET = 98.0
MAX_TOTAL = 100.0

UNITS = ["", "satu", "dua", "tiga", "empat", "lima", "enam", "tujuh", "lapan", "sembilan"]


def _below100(n):
    if n < 10:
        return UNITS[n]
    if n == 10:
        return "sepuluh"
    if n == 11:
        return "sebelas"
    if n < 20:
        return UNITS[n - 10] + " belas"
    t, r = divmod(n, 10)
    return UNITS[t] + " puluh" + ((" " + UNITS[r]) if r else "")


def _below1000(n):
    if n < 100:
        return _below100(n)
    h, r = divmod(n, 100)
    hs = "seratus" if h == 1 else UNITS[h] + " ratus"
    return hs + ((" " + _below100(r)) if r else "")


def malay_int(n):
    if n == 0:
        return "sifar"
    parts = []
    jt, r = divmod(n, 1000000)
    if jt:
        parts.append("sejuta" if jt == 1 else (_below1000(jt) + " juta"))
    rb, r = divmod(r, 1000)
    if rb:
        parts.append("seribu" if rb == 1 else (_below1000(rb) + " ribu"))
    if r:
        parts.append(_below1000(r))
    return " ".join(parts) if parts else "sifar"


NUM_RE = re.compile(r"\d+(?:[.,]\d+)*")


def spoken_form(tok):
    def repl(m):
        raw = m.group(0)
        if "." in raw:
            a, b = raw.split(".", 1)
            return malay_int(int(a)) + " point " + " ".join(UNITS[int(c)] for c in b if c.isdigit())
        return malay_int(int(raw.replace(",", "")))
    return NUM_RE.sub(repl, tok)


def token_weight(tok):
    spoken = spoken_form(tok)
    clean = re.sub(r"[^\w]", "", spoken)
    w = max(len(clean), 1) + 0.6
    if tok.endswith(","):
        w += 0.9
    if tok.endswith("?") or tok.endswith("."):
        w += 0.5
    return w


def split_sentences(t):
    return [x.strip() for x in re.split(r"(?<=[.?!])\s+", t.strip()) if x.strip()]


def cue_size(text):
    n = len(text)
    if n <= 50:
        return 64
    if n <= 72:
        return 56
    if n <= 96:
        return 50
    if n <= 126:
        return 44
    if n <= 166:
        return 38
    return 34


def build_cues(disp, speak, dur):
    ds = split_sentences(disp)
    ss = split_sentences(speak)
    if len(ds) != len(ss):
        ds, ss = [disp.strip()], [speak.strip()]
    lens = [max(len(s), 1) for s in ss]
    tot = float(sum(lens))
    cues, off = [], 0.0
    for d, ln in zip(ds, lens):
        cd = dur * ln / tot
        toks = d.split()
        wts = [token_weight(t) for t in toks]
        wsum = sum(wts)
        words, acc = [], 0.0
        for t, wt in zip(toks, wts):
            words.append({
                "w": t,
                "ws": round(cd * acc / wsum, 3),
                "wd": round(cd * wt / wsum, 3),
                "num": bool(re.search(r"\d", t)),
            })
            acc += wt
        cues.append({"start": round(off, 3), "dur": round(cd, 3), "size": cue_size(d), "words": words})
        off += cd
    return cues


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
        beat = {
            "s": starts[i],
            "L": round(durs[i] + tails[i], 3),
            "dur": round(durs[i], 3),
            "tail": round(tails[i], 3),
            "w": weights[i],
        }
        if i < n - 1:
            beat["cues"] = build_cues(sc["text"], sc.get("speak", sc["text"]), durs[i])
        beats.append(beat)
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
