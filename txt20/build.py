#!/usr/bin/env python3
"""Build txt20/index.html: fixed timing from timings.json + template.tpl.

Usage: python3 build.py [--no-audio]
"""
import argparse
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=os.path.join(HERE, "index.html"))
    ap.add_argument("--no-audio", action="store_true")
    args = ap.parse_args()

    t = json.load(open(os.path.join(HERE, "timings.json")))
    total = round(t["title"] + t["fx"] * t["n"] + t["recap"] + t["end"], 2)
    timing = json.dumps({
        "total": total, "title": t["title"], "fx": t["fx"], "n": t["n"],
        "recap": t["recap"], "end": t["end"],
    }, ensure_ascii=False, separators=(",", ":"))

    tpl = open(os.path.join(HERE, "template.tpl"), encoding="utf-8").read()
    doc = tpl.replace("/*__TIMING__*/null", timing)
    doc = doc.replace('data-duration="0.00"', f'data-duration="{total:.2f}"', 1)
    audio = "" if args.no_audio else (
        f'      <audio id="music" class="clip" src="assets/music_bed_txt.mp3" '
        f'data-start="0.00" data-duration="{total:.2f}" data-has-audio="true" '
        f'data-track-index="1"></audio>'
    )
    doc = doc.replace("<!--AUDIO-->", audio)
    with open(args.out, "w", encoding="utf-8") as fh:
        fh.write(doc)
    print(f"wrote {args.out}: total {total:.2f}s")


if __name__ == "__main__":
    main()
