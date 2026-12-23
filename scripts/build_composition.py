#!/usr/bin/env python3
"""Write index.html: timed captions following the voiceover in assets/vo.wav.

Env:
  VO_TEXT    the script that was spoken (same text passed to make_vo.py)
  VO_AUDIO   default assets/vo.wav
  OUT_HTML   default index.html
  ACCENT     hex accent colour (default #d4af37)
"""
import html
import os
import re
import wave

WIDTH, HEIGHT = 1080, 1920


def audio_duration(path):
    with wave.open(path, "rb") as w:
        return w.getnframes() / float(w.getframerate())


def chunks(text, limit=72):
    parts = []
    for sentence in re.split(r"(?<=[.!?…])\s+", text.strip()):
        sentence = sentence.strip()
        if not sentence:
            continue
        if len(sentence) <= limit:
            parts.append(sentence)
            continue
        line = ""
        for piece in re.split(r"(?<=[,;:])\s+", sentence):
            if len(line) + len(piece) + 1 > limit and line:
                parts.append(line.strip())
                line = piece
            else:
                line = f"{line} {piece}".strip()
        if line:
            parts.append(line.strip())
    return parts


def build(text, duration, accent):
    parts = chunks(text)
    weights = [max(len(p), 12) for p in parts]
    total = sum(weights)
    t = 0.0
    clips, anims = [], []
    for i, (part, w) in enumerate(zip(parts, weights)):
        d = duration * w / total
        start = t
        end = duration if i == len(parts) - 1 else start + d
        dur = max(end - start, 0.6)
        clips.append(
            f'      <div id="cap{i}" class="clip caption" data-start="{start:.2f}" '
            f'data-duration="{dur:.2f}" data-track-index="0">'
            f'<span>{html.escape(part)}</span></div>'
        )
        anims.append(
            f'      tl.fromTo("#cap{i}", {{opacity: 0, y: 34}}, '
            f'{{opacity: 1, y: 0, duration: 0.35, ease: "power3.out"}}, {start:.2f});'
        )
        t = end
    return f"""<!doctype html>
<html lang="ms" data-resolution="portrait">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width={WIDTH}, height={HEIGHT}" />
    <script src="https://cdn.jsdelivr.net/npm/gsap@3.15.0/dist/gsap.min.js"></script>
    <style>
      :root {{
        --ground: #0b1220;
        --accent: {accent};
        --ink: #f5f1e8;
      }}
      * {{ margin: 0; padding: 0; box-sizing: border-box; }}
      html, body {{
        width: {WIDTH}px; height: {HEIGHT}px; overflow: hidden;
        background: radial-gradient(circle at 50% 30%, #17324d 0%, var(--ground) 70%);
        font-family: "Helvetica Neue", Arial, sans-serif;
      }}
      #root {{ position: relative; width: 100%; height: 100%; color: var(--ink); }}
      .caption {{
        position: absolute; inset: 0; display: flex; align-items: center;
        justify-content: center; padding: 150px 96px; text-align: center;
        font-size: 68px; line-height: 1.32; font-weight: 600; letter-spacing: -0.01em;
      }}
      .caption span {{ max-width: 900px; }}
      .bar {{
        position: absolute; left: 0; right: 0; bottom: 0; height: 14px;
        background: linear-gradient(90deg, var(--accent), transparent);
      }}
      .brand {{
        position: absolute; top: 96px; left: 96px; font-size: 30px;
        letter-spacing: 0.22em; color: var(--accent); font-weight: 700;
      }}
    </style>
  </head>
  <body>
    <div id="root" data-composition-id="main" data-start="0" data-duration="{duration:.2f}"
         data-width="{WIDTH}" data-height="{HEIGHT}">
      <div class="brand">HAKIM SHUKOR</div>
      <div class="bar"></div>
      <audio id="vo" class="clip" src="assets/vo.wav" data-start="0"
             data-duration="{duration:.2f}" data-has-audio="true" data-track-index="1"></audio>
{chr(10).join(clips)}
    </div>
    <script>
      const tl = gsap.timeline({{ paused: true }});
{chr(10).join(anims)}
      window.__timelines = window.__timelines || {{}};
      window.__timelines["main"] = tl;
      tl.seek(0);
    </script>
  </body>
</html>
"""


def main():
    text = os.environ.get("VO_TEXT", "").strip()
    if not text:
        raise SystemExit("VO_TEXT is empty")
    audio = os.environ.get("VO_AUDIO", "assets/vo.wav")
    out = os.environ.get("OUT_HTML", "index.html")
    accent = os.environ.get("ACCENT", "#d4af37")
    duration = audio_duration(audio)
    with open(out, "w", encoding="utf-8") as fh:
        fh.write(build(text, duration, accent))
    print(f"wrote {out}: {duration:.2f}s, {len(chunks(text))} captions")


if __name__ == "__main__":
    main()
