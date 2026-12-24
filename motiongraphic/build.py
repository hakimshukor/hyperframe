#!/usr/bin/env python3
"""Build motiongraphic/index.html — a 28.0s motion-graphic explainer.

Theme: why motion graphics beat plain kinetic typography. Eight scenes (7
caption scenes + end card); shapes, bars, dots and numbered steps carry the
meaning instead of a chart. Reads scenes.json ([{text}]) and
assets/vo1..voN.wav; the voiceover lengths set scene lengths and the
leftover time is spread evenly as tails so the total is exactly 28.00s.

Preview without audio:
  python3 build.py --no-audio --fake 2.4,1.9,2.9,2.2,2.7,2.4,2.3,2.3
"""
import argparse
import html
import json
import os
import re
import wave

HERE = os.path.dirname(os.path.abspath(__file__))
WIDTH, HEIGHT = 1080, 1920
TOTAL = 28.0
NEON, CREAM, INK = "#d8f63c", "#f4f1e6", "#0f0f0c"
N_SCENES = 8

CSS = """
      * { margin: 0; padding: 0; box-sizing: border-box; }
      html, body {
        width: 1080px; height: 1920px; overflow: hidden;
        background: #0f0f0c;
        font-family: "Helvetica Neue", Arial, sans-serif;
      }
      #root { position: relative; width: 100%; height: 100%; }
      .brand {
        position: absolute; top: 28px; left: 50%; transform: translateX(-50%);
        z-index: 30; font-size: 20px; letter-spacing: 0.34em; font-weight: 700;
        color: #f4f1e6; opacity: 0.5;
      }
      .scene { position: absolute; left: 0; top: 0; width: 1080px; height: 1920px;
        overflow: hidden; z-index: 5; }
      .txt { position: absolute; left: 0; width: 1080px; text-align: center;
        font-weight: 900; letter-spacing: -0.02em; line-height: 1; }
      .bigword { color: #f4f1e6; }
      .tag { position: absolute; left: 0; width: 1080px; text-align: center;
        color: #d8f63c; font-size: 26px; font-weight: 800; letter-spacing: 0.34em; }
      .shape { position: absolute; }
      .circle { border: 16px solid #d8f63c; border-radius: 50%; }
      .square { border: 16px solid #f4f1e6; }
      .bar { background: #d8f63c; border-radius: 12px 12px 0 0; transform-origin: 50% 100%; }
      .dot6 { width: 36px; height: 36px; border-radius: 50%; background: #d8f63c; }
      .label { position: absolute; width: 300px; text-align: center;
        color: rgba(244,241,230,0.78); font-size: 28px; font-weight: 800;
        letter-spacing: 0.2em; }
      .chipwrap { position: absolute; left: 0; width: 1080px; text-align: center; }
      .chip { display: inline-block; background: #d8f63c; color: #0f0f0c; font-weight: 900;
        letter-spacing: -0.02em; line-height: 1; padding: 16px 40px 22px;
        border-radius: 24px; box-shadow: 0 18px 60px rgba(0,0,0,0.45); }
      .readline { position: absolute; left: 230px; top: 900px; width: 620px; height: 14px;
        background: #d8f63c; border-radius: 7px; transform-origin: left center; }
      .baseline { position: absolute; left: 120px; top: 1240px; width: 840px; height: 6px;
        background: rgba(244,241,230,0.25); border-radius: 3px; }
      .conn { position: absolute; top: 705px; width: 290px; height: 10px;
        background: #d8f63c; border-radius: 5px; transform-origin: left center; }
      .num { position: absolute; width: 180px; height: 180px; border-radius: 50%;
        background: #d8f63c; color: #0f0f0c; font-size: 100px; font-weight: 900;
        display: flex; align-items: center; justify-content: center; }
      #flash { position: absolute; inset: 0; background: #d8f63c; opacity: 0;
        pointer-events: none; z-index: 25; }
      .badgeclip { position: absolute; left: 0; top: 0; width: 1080px; height: 1920px; z-index: 22; }
      .yb { position: absolute; top: 24px; left: 52px; font-size: 28px; font-weight: 800;
        letter-spacing: 0.12em; color: #d8f63c; border: 2px solid rgba(216,246,60,0.55);
        border-radius: 8px; padding: 4px 14px 7px; }
      .capband { position: absolute; left: 0; right: 0; bottom: 0; height: 410px;
        background: #0a0a07; border-top: 8px solid #d8f63c; z-index: 20;
        display: flex; align-items: center; justify-content: center; padding: 12px 38px; }
      .kcap { color: #f4f1e6; font-weight: 900; text-align: center;
        line-height: 1.16; letter-spacing: -0.01em; text-wrap: balance; }
      .kw { display: inline-block; padding: 2px 10px; margin: 6px 5px; border-radius: 12px; }
      .endcard { position: absolute; left: 0; top: 0; width: 1080px; height: 1920px; z-index: 28; }
      .endtag { position: absolute; top: 470px; left: 0; width: 1080px; text-align: center;
        color: #d8f63c; font-size: 26px; font-weight: 800; letter-spacing: 0.4em; }
      .endline { position: absolute; top: 600px; left: 50px; width: 980px; text-align: center;
        color: #f4f1e6; font-weight: 900; font-size: 62px; line-height: 1.18;
        letter-spacing: -0.015em; }
      .endrule { position: absolute; top: 1150px; left: 440px; width: 200px; height: 6px;
        background: #d8f63c; }
      .endbrand { position: absolute; top: 1200px; left: 0; width: 1080px; text-align: center;
        color: #f4f1e6; font-size: 60px; font-weight: 900; letter-spacing: 0.14em; }
      .endnote { position: absolute; bottom: 140px; left: 0; width: 1080px; text-align: center;
        color: rgba(244,241,230,0.65); font-size: 30px; font-weight: 600; }
"""

BADGES = {1: "01", 2: "02", 3: "03", 4: "04", 5: "05", 6: "06", 7: "07"}


def audio_durations(audio_dir, n):
    durs = []
    for i in range(1, n + 1):
        path = os.path.join(audio_dir, f"vo{i}.wav")
        if not os.path.isfile(path):
            raise SystemExit(f"missing audio: {path}")
        with wave.open(path, "rb") as w:
            durs.append(w.getnframes() / float(w.getframerate()))
    return durs


def font_size(text):
    n = len(text)
    if n <= 45:
        return 56
    if n <= 60:
        return 52
    if n <= 75:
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


def kinetic_words(text, dur, t0, prefix, anims):
    spans = []
    for j, (w, ws, wd) in enumerate(word_timings(text, dur)):
        wid = f"{prefix}{j}"
        spans.append(f'<span id="{wid}" class="kw">{html.escape(w)}</span>')
        at = t0 + ws
        anims.append(
            f'      tl.fromTo("#{wid}", {{opacity:0, y:26, scale:0.86}}, '
            f'{{opacity:1, y:0, scale:1, duration:0.2, ease:"back.out(1.8)"}}, {at:.2f});\n'
            f'      tl.set("#{wid}", {{backgroundColor:"{NEON}", color:"{INK}"}}, {at:.2f});\n'
            f'      tl.set("#{wid}", {{backgroundColor:"rgba(0,0,0,0)", color:"{CREAM}"}}, {at + wd:.2f});'
        )
    return spans


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=os.path.join(HERE, "index.html"))
    ap.add_argument("--scenes", default=os.path.join(HERE, "scenes.json"))
    ap.add_argument("--audio-dir", default=os.path.join(HERE, "assets"))
    ap.add_argument("--fake", default="")
    ap.add_argument("--no-audio", action="store_true")
    args = ap.parse_args()

    scenes = json.load(open(args.scenes, encoding="utf-8"))
    n = len(scenes)
    if n != N_SCENES:
        raise SystemExit(f"expected {N_SCENES} scenes, got {n}")
    durs = ([float(x) for x in args.fake.split(",")] if args.fake
            else audio_durations(args.audio_dir, n))
    if len(durs) != n:
        raise SystemExit("duration count != scene count")
    tail = (TOTAL - sum(durs)) / n
    if tail < 0.12:
        raise SystemExit(f"voiceover too long: {sum(durs):.2f}s for {TOTAL}s total "
                         f"(tail would be {tail:.2f}s)")

    S, t = [], 0.0
    for d in durs:
        S.append(t)
        t += d + tail
    L = [d + tail for d in durs]

    anims = []

    def pop(sel, at, dur=0.22, y=46, sc=0.85, ease="back.out(2)"):
        anims.append(f'      tl.fromTo("{sel}", {{opacity:0, y:{y}, scale:{sc}}}, '
                     f'{{opacity:1, y:0, scale:1, duration:{dur}, ease:"{ease}"}}, {at:.2f});')

    def fade(sel, at, dur=0.25, y=0):
        anims.append(f'      tl.fromTo("{sel}", {{opacity:0, y:{y}}}, '
                     f'{{opacity:1, y:0, duration:{dur}, ease:"power2.out"}}, {at:.2f});')

    def flash(at):
        anims.append(f'      tl.set("#flash", {{opacity:0.45}}, {at:.2f});')
        anims.append(f'      tl.to("#flash", {{opacity:0, duration:0.3, ease:"power2.out"}}, {at:.2f});')

    html_parts = []
    audios = []

    # ---------- scene 1: kinetic typography demo ----------
    s = S[0]
    html_parts.append(f"""      <div id="sc1" class="clip scene" data-start="{s:.2f}" data-duration="{L[0]:.2f}" data-track-index="0">
        <div class="tag" id="w1tag" style="top:300px">KINETIC TYPOGRAPHY</div>
        <div class="txt bigword" id="w1a" style="top:450px;font-size:170px">TEKS</div>
        <div class="txt bigword" id="w1b" style="top:680px;font-size:170px">GERAK</div>
        <div class="txt bigword" id="w1c" style="top:910px;font-size:170px;color:#d8f63c">JE.</div>
      </div>""")
    fade("#w1tag", s + 0.08, 0.3, -10)
    pop("#w1a", s + 0.12, 0.24, 70, 0.9)
    pop("#w1b", s + 0.48, 0.24, 70, 0.9)
    pop("#w1c", s + 0.84, 0.24, 70, 0.9)

    # ---------- scene 2: read-only ----------
    s = S[1]
    html_parts.append(f"""      <div id="sc2" class="clip scene" data-start="{s:.2f}" data-duration="{L[1]:.2f}" data-track-index="0">
        <div class="txt" id="w2a" style="top:440px;font-size:86px;color:rgba(244,241,230,0.85)">CANTIK,</div>
        <div class="chipwrap" style="top:600px"><span class="chip" id="w2b" style="font-size:150px">BACA</span></div>
        <div class="readline" id="w2l"></div>
      </div>""")
    fade("#w2a", s + 0.08, 0.25, 20)
    pop("#w2b", s + 0.45, 0.26, 60, 0.8)
    anims.append(f'      tl.fromTo("#w2l", {{scaleX:0}}, {{scaleX:1, duration:0.55, ease:"power2.inOut"}}, {s + 0.7:.2f});')

    # ---------- scene 3: motion graphic shapes ----------
    s = S[2]
    html_parts.append(f"""      <div id="sc3" class="clip scene" data-start="{s:.2f}" data-duration="{L[2]:.2f}" data-track-index="0">
        <div class="chipwrap" style="top:300px"><span class="chip" id="w3a" style="font-size:88px">MOTION GRAPHIC</span></div>
        <div class="shape circle" id="sh1" style="left:140px;top:720px;width:200px;height:200px"></div>
        <div class="shape square" id="sh2" style="left:450px;top:720px;width:200px;height:200px"></div>
        <div class="shape bar" id="sh3" style="left:770px;top:850px;width:44px;height:90px"></div>
        <div class="shape bar" id="sh4" style="left:830px;top:800px;width:44px;height:140px"></div>
        <div class="shape bar" id="sh5" style="left:890px;top:750px;width:44px;height:190px"></div>
      </div>""")
    flash(s)
    pop("#w3a", s + 0.08, 0.26, 60, 0.8)
    pop("#sh1", s + 0.55, 0.24, 30, 0.6)
    anims.append(f'      tl.fromTo("#sh2", {{opacity:0, scale:0.6, rotation:10}}, {{opacity:1, scale:1, rotation:10, duration:0.24, ease:"back.out(2)"}}, {s + 0.70:.2f});')
    pop("#sh3", s + 0.88, 0.2, 30, 0.6)
    pop("#sh4", s + 0.98, 0.2, 30, 0.6)
    pop("#sh5", s + 1.08, 0.2, 30, 0.6)

    # ---------- scene 4: circle / line / bars each mean something ----------
    s = S[3]
    html_parts.append(f"""      <div id="sc4" class="clip scene" data-start="{s:.2f}" data-duration="{L[3]:.2f}" data-track-index="0">
        <div class="shape circle" id="q1" style="left:90px;top:620px;width:250px;height:250px"></div>
        <div class="label" id="q1l" style="left:65px;top:910px">BULAT</div>
        <div class="shape" id="q2" style="left:400px;top:790px;width:280px;height:22px;background:#f4f1e6;border-radius:11px"></div>
        <div class="label" id="q2l" style="left:385px;top:930px">GARISAN</div>
        <div class="shape bar" id="q3" style="left:790px;top:830px;width:46px;height:110px"></div>
        <div class="shape bar" id="q4" style="left:850px;top:760px;width:46px;height:180px"></div>
        <div class="shape bar" id="q5" style="left:910px;top:690px;width:46px;height:250px"></div>
        <div class="label" id="q5l" style="left:780px;top:960px">BAR</div>
      </div>""")
    pop("#q1", s + 0.12, 0.24, 30, 0.6)
    fade("#q1l", s + 0.22, 0.2, 12)
    anims.append(f'      tl.fromTo("#q2", {{opacity:0, scale:0.7, rotation:-38}}, {{opacity:1, scale:1, rotation:-38, duration:0.24, ease:"back.out(2)"}}, {s + 0.5:.2f});')
    fade("#q2l", s + 0.6, 0.2, 12)
    pop("#q3", s + 0.9, 0.2, 20, 0.6)
    pop("#q4", s + 1.0, 0.2, 20, 0.6)
    pop("#q5", s + 1.1, 0.2, 20, 0.6)
    fade("#q5l", s + 1.2, 0.2, 12)

    # ---------- scene 5: bars show relationships ----------
    s = S[4]
    bars = [(150, 1090, 150), (302, 980, 260), (454, 860, 380), (606, 740, 500), (758, 600, 640)]
    barhtml = "\n".join(
        f'        <div class="shape bar" id="b5_{k}" style="left:{x}px;top:{top}px;width:120px;height:{h}px"></div>'
        for k, (x, top, h) in enumerate(bars, 1))
    html_parts.append(f"""      <div id="sc5" class="clip scene" data-start="{s:.2f}" data-duration="{L[4]:.2f}" data-track-index="0">
        <div class="chipwrap" style="top:380px"><span class="chip" id="w5a" style="font-size:84px">HUBUNGAN</span></div>
        <div class="baseline" id="w5base"></div>
{barhtml}
      </div>""")
    pop("#w5a", s + 0.08, 0.26, 60, 0.8)
    fade("#w5base", s + 0.15, 0.25, 0)
    for k in range(1, 6):
        anims.append(f'      tl.fromTo("#b5_{k}", {{scaleY:0, opacity:0.4}}, {{scaleY:1, opacity:1, duration:0.32, ease:"power2.out"}}, {s + 0.22 + 0.11 * (k - 1):.2f});')

    # ---------- scene 6: understanding without reading ----------
    s = S[5]
    html_parts.append(f"""      <div id="sc6" class="clip scene" data-start="{s:.2f}" data-duration="{L[5]:.2f}" data-track-index="0">
        <div class="txt" id="w6a" style="top:560px;font-size:220px;color:#f4f1e6">FAHAM</div>
        <div class="shape dot6" id="d6a" style="left:462px;top:930px"></div>
        <div class="shape dot6" id="d6b" style="left:522px;top:930px"></div>
        <div class="shape dot6" id="d6c" style="left:582px;top:930px"></div>
      </div>""")
    pop("#w6a", s + 0.1, 0.3, 80, 0.75)
    for k, sel in enumerate(["#d6a", "#d6b", "#d6c"]):
        pop(sel, s + 0.55 + 0.08 * k, 0.2, 16, 0.3)

    # ---------- scene 7: three steps, easy to remember ----------
    s = S[6]
    html_parts.append(f"""      <div id="sc7" class="clip scene" data-start="{s:.2f}" data-duration="{L[6]:.2f}" data-track-index="0">
        <div class="conn" id="l7a" style="left:250px"></div>
        <div class="conn" id="l7b" style="left:540px"></div>
        <div class="num" id="n7a" style="left:160px;top:620px">1</div>
        <div class="num" id="n7b" style="left:450px;top:620px">2</div>
        <div class="num" id="n7c" style="left:740px;top:620px">3</div>
        <div class="chipwrap" style="top:940px"><span class="chip" id="w7a" style="font-size:110px">INGAT</span></div>
      </div>""")
    pop("#n7a", s + 0.15, 0.22, 30, 0.5)
    anims.append(f'      tl.fromTo("#l7a", {{scaleX:0}}, {{scaleX:1, duration:0.3, ease:"power2.out"}}, {s + 0.45:.2f});')
    pop("#n7b", s + 0.55, 0.22, 30, 0.5)
    anims.append(f'      tl.fromTo("#l7b", {{scaleX:0}}, {{scaleX:1, duration:0.3, ease:"power2.out"}}, {s + 0.85:.2f});')
    pop("#n7c", s + 0.95, 0.22, 30, 0.5)
    pop("#w7a", s + 1.15, 0.26, 50, 0.8)

    # ---------- captions, badges, audio for scenes 1..7 ----------
    for i in range(1, n):
        s, ln, d = S[i - 1], L[i - 1], durs[i - 1]
        text = scenes[i - 1]["text"].strip()
        spans = kinetic_words(text, d, s, f"w{i}_", anims)
        html_parts.append(
            f'      <div id="cap{i}" class="clip capband" data-start="{s:.2f}" data-duration="{ln:.2f}">\n'
            f'        <p class="kcap" style="font-size:{font_size(text)}px">{"".join(spans)}</p>\n'
            f'      </div>')
        if i in BADGES:
            html_parts.append(
                f'      <div id="yb{i}" class="clip badgeclip" data-start="{s:.2f}" data-duration="{ln:.2f}">\n'
                f'        <span class="yb" id="ybs{i}">{BADGES[i]}</span>\n      </div>')
            anims.append(f'      tl.fromTo("#ybs{i}", {{opacity:0, y:-12}}, {{opacity:1, y:0, duration:0.25, ease:"power2.out"}}, {s + 0.03:.2f});')

    for i in range(1, n + 1):
        if not args.no_audio:
            audios.append(
                f'      <audio id="vo{i}" class="clip" src="assets/vo{i}.wav" data-start="{S[i - 1]:.2f}" '
                f'data-duration="{durs[i - 1]:.2f}" data-has-audio="true" data-track-index="1"></audio>')

    # ---------- scene 8: end card ----------
    s, ln, d = S[7], L[7], durs[7]
    end_spans = kinetic_words(scenes[7]["text"].strip(), d, s, "e", anims)
    if len(end_spans) > 3:
        end_spans.insert(3, "<br>")
    html_parts.append(f"""      <div id="endcard" class="clip endcard" data-start="{s:.2f}" data-duration="{ln:.2f}">
        <div class="endtag" id="endtag">KENAPA MOTION GRAPHIC</div>
        <div class="endline" id="endline">{"".join(end_spans)}</div>
        <div class="endrule" id="endrule"></div>
        <div class="endbrand" id="endbrand">HAKIM SHUKOR</div>
        <div class="endnote" id="endnote">Demo motion graphic.</div>
      </div>""")
    fade("#endtag", s + 0.05, 0.3, -14)
    anims.append(f'      tl.fromTo("#endrule", {{scaleX:0}}, {{scaleX:1, duration:0.4, ease:"power2.out"}}, {s + 0.95:.2f});')
    anims.append(f'      tl.fromTo("#endbrand", {{opacity:0, y:26}}, {{opacity:1, y:0, duration:0.5, ease:"power2.out"}}, {s + 0.95:.2f});')
    anims.append(f'      tl.fromTo("#endnote", {{opacity:0}}, {{opacity:1, duration:0.5}}, {s + 1.15:.2f});')

    doc = f"""<!doctype html>
<html lang="ms" data-resolution="portrait">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=1080, height=1920" />
    <script src="https://cdn.jsdelivr.net/npm/gsap@3.15.0/dist/gsap.min.js"></script>
    <style>{CSS}    </style>
  </head>
  <body>
    <div id="root" data-composition-id="main" data-start="0" data-duration="{TOTAL:.2f}"
         data-width="{WIDTH}" data-height="{HEIGHT}">
      <div class="brand">HAKIM SHUKOR</div>
{chr(10).join(html_parts)}
      <div id="flash"></div>
{chr(10).join(audios)}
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
    with open(args.out, "w", encoding="utf-8") as fh:
        fh.write(doc)
    print(f"wrote {args.out}: total {TOTAL:.2f}s, scenes {['%.2f' % x for x in L]}, tail {tail:.2f}s")


if __name__ == "__main__":
    main()
