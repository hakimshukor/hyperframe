#!/usr/bin/env python3
"""Build index.html: 6 motion-graphic scenes with kinetic (word-synced) captions.

Reads scripts/scenes.json ([{text, image}]) and assets/vo1.wav..voN.wav.

Env:
  VO_SCENES  default scripts/scenes.json
  VO_DIR     directory with vo1.wav..voN.wav (default assets)
  OUT_HTML   default index.html
"""
import html
import json
import os
import re
import wave

WIDTH, HEIGHT = 1080, 1920
TAIL = 0.45
FADE = 0.28
NEON = "#d8f63c"
INK = "#17170f"
CREAM = "#f4f1e6"


def audio_duration(path):
    with wave.open(path, "rb") as w:
        return w.getnframes() / float(w.getframerate())


def font_size(text):
    n = len(text)
    if n <= 45:
        return 62
    if n <= 70:
        return 54
    if n <= 95:
        return 46
    return 42


def word_timings(text, dur):
    words = text.split()
    weights = [max(len(re.sub(r"[^\w]", "", w)), 1) + 0.6 for w in words]
    total = sum(weights)
    out, acc = [], 0.0
    for w, wt in zip(words, weights):
        out.append((w, dur * acc / total, dur * wt / total))
        acc += wt
    return out


def main():
    scenes_path = os.environ.get("VO_SCENES", "scripts/scenes.json")
    vo_dir = os.environ.get("VO_DIR", "assets")
    out = os.environ.get("OUT_HTML", "index.html")
    scenes = json.load(open(scenes_path, encoding="utf-8"))
    if not scenes:
        raise SystemExit("no scenes")

    blocks, anims = [], []
    t = 0.0
    for i, scene in enumerate(scenes, start=1):
        audio = os.path.join(vo_dir, f"vo{i}.wav")
        dur = audio_duration(audio)
        sdur = dur + TAIL
        text = scene["text"].strip()
        image = scene["image"]
        spans = []
        for j, (w, ws, wd) in enumerate(word_timings(text, dur)):
            wid = f"w{i}_{j}"
            spans.append(f'<span id="{wid}" class="kw">{html.escape(w)}</span>')
            at = t + ws
            anims.append(
                f'      tl.fromTo("#{wid}", {{opacity:0, y:26, scale:0.86}}, '
                f'{{opacity:1, y:0, scale:1, duration:0.2, ease:"back.out(1.8)"}}, {at:.2f});\n'
                f'      tl.set("#{wid}", {{backgroundColor:"{NEON}", color:"{INK}"}}, {at:.2f});\n'
                f'      tl.set("#{wid}", {{backgroundColor:"rgba(0,0,0,0)", color:"{CREAM}"}}, {at + wd:.2f});'
            )
        anims.append(
            f'      tl.fromTo("#scene{i}", {{opacity:0}}, {{opacity:1, duration:{FADE}, ease:"power2.out"}}, {t:.2f});\n'
            f'      tl.fromTo("#sceneimg{i}", {{scale:1.05, y:26, opacity:0}}, '
            f'{{scale:1.0, y:0, opacity:1, duration:0.5, ease:"power3.out"}}, {t:.2f});\n'
            f'      tl.to("#sceneimg{i}", {{scale:1.03, duration:{max(sdur - 0.5, 0.4):.2f}, ease:"none"}}, {t + 0.5:.2f});'
        )
        blocks.append(
            f'      <div id="scene{i}" class="clip scene" data-start="{t:.2f}" data-duration="{sdur:.2f}" data-track-index="0">\n'
            f'        <img id="sceneimg{i}" src="{image}" alt="scene {i}" />\n'
            f'        <div class="capband"><p class="kcap" style="font-size:{font_size(text)}px">{"".join(spans)}</p></div>\n'
            f'        <audio id="vo{i}" class="clip" src="assets/vo{i}.wav" data-start="{t:.2f}" '
            f'data-duration="{dur:.2f}" data-has-audio="true" data-track-index="1"></audio>\n'
            f'      </div>'
        )
        t += sdur
    total = t

    doc = f"""<!doctype html>
<html lang="ms" data-resolution="portrait">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width={WIDTH}, height={HEIGHT}" />
    <script src="https://cdn.jsdelivr.net/npm/gsap@3.15.0/dist/gsap.min.js"></script>
    <style>
      * {{ margin: 0; padding: 0; box-sizing: border-box; }}
      html, body {{
        width: {WIDTH}px; height: {HEIGHT}px; overflow: hidden;
        background: {CREAM};
        font-family: "Helvetica Neue", Arial, sans-serif;
      }}
      #root {{ position: relative; width: 100%; height: 100%; }}
      .brand {{
        position: absolute; top: 22px; left: 50%; transform: translateX(-50%);
        z-index: 5; font-size: 24px; letter-spacing: 0.24em; font-weight: 700;
        color: #1a1a14; opacity: 0.72;
      }}
      .scene {{
        position: absolute; inset: 0;
        display: flex; flex-direction: column; align-items: center; justify-content: flex-start;
        padding: 58px 30px 0;
      }}
      .scene img {{
        width: auto; height: auto; max-width: 1010px; max-height: 1355px;
        border-radius: 26px;
        box-shadow: 0 18px 40px rgba(20, 20, 10, 0.18);
        transform-origin: 50% 45%;
        background: #fbfaf4;
      }}
      .capband {{
        position: absolute; left: 0; right: 0; bottom: 0; height: 410px;
        background: #0f0f0c;
        display: flex; align-items: center; justify-content: center;
        padding: 12px 54px;
        border-top: 8px solid {NEON};
      }}
      .kcap {{
        color: {CREAM}; font-weight: 900; text-align: center;
        line-height: 1.16; letter-spacing: -0.01em;
      }}
      .kw {{ display: inline-block; padding: 2px 10px; margin: 6px 5px; border-radius: 12px; }}
    </style>
  </head>
  <body>
    <div id="root" data-composition-id="main" data-start="0" data-duration="{total:.2f}"
         data-width="{WIDTH}" data-height="{HEIGHT}">
      <div class="brand">HAKIM SHUKOR</div>
{chr(10).join(blocks)}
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
    with open(out, "w", encoding="utf-8") as fh:
        fh.write(doc)
    print(f"wrote {out}: {total:.2f}s, {len(scenes)} scenes")


if __name__ == "__main__":
    main()
