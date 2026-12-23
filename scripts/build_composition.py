#!/usr/bin/env python3
"""Write index.html: 6 scene panels with per-scene voiceover (assets/voN.wav).

Reads scripts/scenes.json ([{text, image}]).

Env:
  VO_SCENES  default scripts/scenes.json
  VO_DIR     directory with vo1.wav..voN.wav (default assets)
  OUT_HTML   default index.html
"""
import html
import json
import os
import wave

WIDTH, HEIGHT = 1080, 1920
TAIL = 0.45          # seconds held after each scene's audio ends
FADE_IN = 0.3


def audio_duration(path):
    with wave.open(path, "rb") as w:
        return w.getnframes() / float(w.getframerate())


def main():
    scenes_path = os.environ.get("VO_SCENES", "scripts/scenes.json")
    vo_dir = os.environ.get("VO_DIR", "assets")
    out = os.environ.get("OUT_HTML", "index.html")
    scenes = json.load(open(scenes_path, encoding="utf-8"))
    if not scenes:
        raise SystemExit("no scenes")

    clips, anims = [], []
    t = 0.0
    for i, scene in enumerate(scenes, start=1):
        audio = os.path.join(vo_dir, f"vo{i}.wav")
        dur = audio_duration(audio)
        sdur = dur + TAIL
        text = scene["text"].strip()
        image = scene["image"]
        clips.append(
            f'      <div id="scene{i}" class="clip scene" data-start="{t:.2f}" '
            f'data-duration="{sdur:.2f}" data-track-index="0">\n'
            f'        <img id="sceneimg{i}" src="{image}" alt="scene {i}" />\n'
            f'        <div class="caption"><span>{html.escape(text)}</span></div>\n'
            f'        <audio id="vo{i}" class="clip" src="assets/vo{i}.wav" data-start="{t:.2f}" '
            f'data-duration="{dur:.2f}" data-has-audio="true" data-track-index="1"></audio>\n'
            f'      </div>'
        )
        anims.append(
            f'      tl.fromTo("#scene{i}", {{opacity: 0}}, {{opacity: 1, duration: {FADE_IN}, ease: "power2.out"}}, {t:.2f});\n'
            f'      tl.fromTo("#sceneimg{i}", {{scale: 1.0}}, {{scale: 1.04, duration: {sdur:.2f}, ease: "none"}}, {t:.2f});'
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
        background: #f4f1e6;
        font-family: "Helvetica Neue", Arial, sans-serif;
      }}
      #root {{ position: relative; width: 100%; height: 100%; }}
      .scene {{
        position: absolute; inset: 0;
        display: flex; flex-direction: column; align-items: center; justify-content: flex-start;
        padding: 70px 30px 250px;
      }}
      .scene img {{
        width: 1020px; max-height: 1500px; object-fit: contain;
        border-radius: 26px;
        box-shadow: 0 18px 40px rgba(20, 20, 10, 0.18);
        transform-origin: 50% 45%;
        background: #fbfaf4;
      }}
      .caption {{
        position: absolute; left: 60px; right: 60px; bottom: 70px;
        display: flex; align-items: center; justify-content: center;
        background: rgba(16, 16, 14, 0.92);
        color: #f7f5ea; border-radius: 26px;
        padding: 30px 36px; text-align: center;
        font-size: 42px; line-height: 1.34; font-weight: 600; letter-spacing: -0.01em;
      }}
      .brand {{
        position: absolute; top: 26px; left: 50%; transform: translateX(-50%);
        font-size: 24px; letter-spacing: 0.24em; font-weight: 700; color: #1a1a14;
        opacity: 0.72;
      }}
    </style>
  </head>
  <body>
    <div id="root" data-composition-id="main" data-start="0" data-duration="{total:.2f}"
         data-width="{WIDTH}" data-height="{HEIGHT}">
      <div class="brand">HAKIM SHUKOR</div>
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
    with open(out, "w", encoding="utf-8") as fh:
        fh.write(doc)
    print(f"wrote {out}: {total:.2f}s, {len(scenes)} scenes")


if __name__ == "__main__":
    main()
