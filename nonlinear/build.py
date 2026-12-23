#!/usr/bin/env python3
"""Build nonlinear/index.html — a 30.00s non-linear motion graphic.

A compounding-curve chart, three time jumps (forward, rewind, zoom) and Malay
kinetic captions. Reads scenes.json ([{text}]) and assets/vo1..voN.wav; the
voiceover lengths decide each scene's length and the remaining time is spread
evenly as tails so the total is exactly 30.00s.

Preview without audio:
  python3 build.py --no-audio --fake 2.4,2.9,2.0,3.2,2.6,1.7,2.9,2.6,2.2
"""
import argparse
import bisect
import html
import json
import math
import os
import re
import wave

HERE = os.path.dirname(os.path.abspath(__file__))
WIDTH, HEIGHT = 1080, 1920
TOTAL = 30.0
NEON, CREAM, INK = "#d8f63c", "#f4f1e6", "#0f0f0c"

# chart plot box: year 0..30 across x, value floor..top along y
X0, X1 = 120.0, 960.0
Y_BASE, Y_TOP = 1250.0, 430.0
K = 5.5

# scene index (1-based) -> HUD badge; 9 is the end card
BADGES = {1: "TAHUN 01", 2: "TAHUN 03", 3: "TAHUN 15", 4: "TAHUN 17",
          5: "TAHUN 24", 6: "TAHUN 05", 7: "TAHUN 02", 8: "30 TAHUN"}
STAMPS = {3: "LOMPAT", 5: "NON-LINEAR", 6: "BALIK"}
# year the curve has been drawn to at the end of each scene
CURVE_TARGET = {1: 1, 2: 3, 3: 15, 4: 17, 5: 24, 6: 5, 7: 5, 8: 30, 9: 30}
MARKER_YEARS = [0.8, 2.2, 3.6]
YEAR_TICKS = [0, 5, 10, 15, 20, 25, 30]


def fx(t):
    return X0 + (t / 30.0) * (X1 - X0)


def fy(t):
    v = (math.exp(K * t / 30.0) - 1.0) / (math.exp(K) - 1.0)
    return Y_BASE - (Y_BASE - Y_TOP) * v


_PTS = [(fx(t / 4.0), fy(t / 4.0)) for t in range(0, 121)]
_CUM = [0.0]
for _a, _b in zip(_PTS, _PTS[1:]):
    _CUM.append(_CUM[-1] + math.hypot(_b[0] - _a[0], _b[1] - _a[1]))
_LEN = _CUM[-1]


def frac(t):
    """Fraction of the curve's arc length covered by year t."""
    idx = max(0.0, min(120.0, t * 4.0))
    lo = int(idx)
    hi = min(lo + 1, 120)
    return (_CUM[lo] + (_CUM[hi] - _CUM[lo]) * (idx - lo)) / _LEN


def off(t):
    """strokeDashoffset (pathLength=1) that leaves the curve drawn to year t."""
    return 1.0 - frac(t)


_FRACS = [frac(k / 4.0) for k in range(121)]


def year_at(f):
    """Inverse of frac(): year whose arc fraction is f."""
    f = max(0.0, min(1.0, f))
    i = bisect.bisect_left(_FRACS, f)
    if i <= 0:
        return 0.0
    if i >= 120:
        return 30.0
    f0, f1 = _FRACS[i - 1], _FRACS[i]
    return (i - 1 + (f - f0) / (f1 - f0)) / 4.0


SWEEP_STEPS = 10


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


def kinetic_words(text, dur, t0, prefix, anims, size_px):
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
      #chartwrap {
        position: absolute; left: 0; top: 0; width: 1080px; height: 1920px;
        transform-origin: 0 0; z-index: 5;
      }
      #chart { display: block; }
      .grid { stroke: rgba(244,241,230,0.06); stroke-width: 2; }
      .axis { stroke: rgba(244,241,230,0.38); stroke-width: 3; fill: none; }
      .yrtick { fill: rgba(244,241,230,0.6); font-size: 24px; font-weight: 700;
        text-anchor: middle; opacity: 0; }
      .axiscap { fill: rgba(244,241,230,0.35); font-size: 20px; font-weight: 700;
        letter-spacing: 0.18em; }
      #ghost { fill: none; stroke: rgba(216,246,60,0.15); stroke-width: 6;
        stroke-linecap: round; stroke-linejoin: round; }
      #curve { fill: none; stroke: #d8f63c; stroke-width: 12; stroke-linecap: round;
        stroke-linejoin: round;
        filter: drop-shadow(0 0 18px rgba(216,246,60,0.5)); }
      #dot { fill: #d8f63c; opacity: 0; filter: drop-shadow(0 0 18px rgba(216,246,60,0.9)); }
      .mk { opacity: 0; }
      .mk line { stroke: #f4f1e6; stroke-width: 7; stroke-linecap: round; }
      #mklabel { fill: #f4f1e6; font-size: 26px; font-weight: 800;
        letter-spacing: 0.08em; text-anchor: middle; opacity: 0; }
      #flash { position: absolute; inset: 0; background: #d8f63c; opacity: 0;
        pointer-events: none; z-index: 25; }
      .badgeclip { position: absolute; left: 0; top: 0; width: 1080px; height: 1920px; z-index: 22; }
      .yb { position: absolute; top: 24px; left: 52px; font-size: 28px; font-weight: 800;
        letter-spacing: 0.12em; color: #d8f63c; border: 2px solid rgba(216,246,60,0.55);
        border-radius: 8px; padding: 4px 14px 7px; }
      .stamp { position: absolute; left: 0; top: 250px; width: 1080px; text-align: center; z-index: 26; }
      .chip { display: inline-block; background: #d8f63c; color: #0f0f0c; font-weight: 900;
        font-size: 116px; letter-spacing: -0.02em; line-height: 1; padding: 16px 40px 22px;
        border-radius: 24px; box-shadow: 0 18px 60px rgba(0,0,0,0.45); }
      .capband { position: absolute; left: 0; right: 0; bottom: 0; height: 410px;
        background: #0a0a07; border-top: 8px solid #d8f63c; z-index: 20;
        display: flex; align-items: center; justify-content: center; padding: 12px 38px; }
      .kcap { color: #f4f1e6; font-weight: 900; text-align: center;
        line-height: 1.16; letter-spacing: -0.01em; }
      .kw { display: inline-block; padding: 2px 10px; margin: 6px 5px; border-radius: 12px; }
      .endcard { position: absolute; left: 0; top: 0; width: 1080px; height: 1920px; z-index: 28; }
      .endtag { position: absolute; top: 540px; left: 0; width: 1080px; text-align: center;
        color: #d8f63c; font-size: 26px; font-weight: 800; letter-spacing: 0.4em; }
      .endline { position: absolute; top: 690px; left: 100px; width: 880px; text-align: center;
        color: #f4f1e6; font-weight: 900; font-size: 74px; line-height: 1.14;
        letter-spacing: -0.015em; }
      .endrule { position: absolute; top: 1296px; left: 440px; width: 200px; height: 6px;
        background: #d8f63c; }
      .endbrand { position: absolute; top: 1340px; left: 0; width: 1080px; text-align: center;
        color: #f4f1e6; font-size: 60px; font-weight: 900; letter-spacing: 0.14em; }
      .endnote { position: absolute; bottom: 132px; left: 0; width: 1080px; text-align: center;
        color: rgba(244,241,230,0.55); font-size: 28px; font-weight: 600; }
"""


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=os.path.join(HERE, "index.html"))
    ap.add_argument("--scenes", default=os.path.join(HERE, "scenes.json"))
    ap.add_argument("--audio-dir", default=os.path.join(HERE, "assets"))
    ap.add_argument("--fake", default="", help="comma-separated fake VO durations (preview)")
    ap.add_argument("--no-audio", action="store_true")
    args = ap.parse_args()

    scenes = json.load(open(args.scenes, encoding="utf-8"))
    n = len(scenes)
    if n != 9:
        raise SystemExit(f"expected 9 scenes, got {n}")
    durs = ([float(x) for x in args.fake.split(",")] if args.fake
            else audio_durations(args.audio_dir, n))
    if len(durs) != n:
        raise SystemExit("duration count != scene count")
    tail = (TOTAL - sum(durs)) / n
    if tail < 0.12:
        raise SystemExit(f"voiceover too long: {sum(durs):.2f}s for {TOTAL}s total "
                         f"(tail would be {tail:.2f}s)")

    starts, t = [], 0.0
    for d in durs:
        starts.append(t)
        t += d + tail
    lens = [d + tail for d in durs]
    S = starts  # S[i-1] = scene i start
    L = lens

    anims = []
    blocks = []
    audios = []

    # ---------- chart layer ----------
    grid = "\n".join(
        f'        <line class="grid" x1="{X0:.0f}" y1="{y}" x2="{X1:.0f}" y2="{y}"/>'
        for y in [430, 635, 840, 1045])
    yticks = "\n".join(
        f'        <text class="yrtick" x="{fx(y):.0f}" y="1308">{y}</text>' for y in YEAR_TICKS)
    curve_d = "M " + " L ".join(f"{x:.1f} {y:.1f}" for x, y in _PTS)
    markers = []
    for k, yr in enumerate(MARKER_YEARS, start=1):
        mx, my = fx(yr), fy(yr)
        markers.append(
            f'        <g id="mk{k}" class="mk">\n'
            f'          <line x1="{mx - 13:.1f}" y1="{my - 13:.1f}" x2="{mx + 13:.1f}" y2="{my + 13:.1f}"/>\n'
            f'          <line x1="{mx - 13:.1f}" y1="{my + 13:.1f}" x2="{mx + 13:.1f}" y2="{my - 13:.1f}"/>\n'
            f'        </g>')
    mlx, mly = fx(2.2), fy(2.2) + 74
    markers.append(f'        <text id="mklabel" x="{mlx:.0f}" y="{mly:.0f}">BERHENTI SINI</text>')

    blocks.append(f"""      <div id="chartwrap" class="clip" data-start="0" data-duration="{TOTAL:.2f}" data-track-index="0">
        <svg id="chart" viewBox="0 0 1080 1920" width="1080" height="1920" xmlns="http://www.w3.org/2000/svg">
{grid}
          <line class="axis" x1="{X0:.0f}" y1="{Y_BASE:.0f}" x2="{X1:.0f}" y2="{Y_BASE:.0f}"/>
          <line class="axis" x1="{X0:.0f}" y1="{Y_BASE:.0f}" x2="{X0:.0f}" y2="410"/>
          <text class="axiscap" x="{X1:.0f}" y="1232" text-anchor="end">TAHUN</text>
{yticks}
          <path id="ghost" d="{curve_d}"/>
          <path id="curve" d="{curve_d}"/>
          <g id="mkgroup">
{chr(10).join(markers)}
          </g>
          <circle id="dot" cx="0" cy="0" r="16"/>
        </svg>
      </div>""")

    anims.append(f'      gsap.set("#dot", {{x:{fx(0):.1f}, y:{fy(0):.1f}}});')
    anims.insert(0, '      const curveEl = document.getElementById("curve");\n'
                    '      const LEN = curveEl.getTotalLength();\n'
                    '      curveEl.style.strokeDasharray = LEN;\n'
                    '      curveEl.style.strokeDashoffset = LEN;')

    # timeline: curve + dot state changes (year targets per scene)
    moves = [
        # (scene, start offset, from year, to year, duration, flash)
        (1, 0.25, 0, 1, 0.90, False),
        (2, 0.60, 1, 3, 1.40, False),
        (3, 0.05, 3, 15, 0.45, True),
        (4, 0.90, 15, 17, 1.40, False),
        (5, 0.50, 17, 24, 2.20, False),
        (6, 0.15, 24, 5, 0.85, True),
        (8, 0.40, 5, 30, 1.60, False),
    ]
    anims.append('      tl.to("#dot", {opacity:1, duration:0.2}, 0.15);')
    for idx, d0, y_from, y_to, dur, flash in moves:
        at = S[idx - 1] + d0
        f0, f1 = frac(y_from), frac(y_to)
        seg = dur / SWEEP_STEPS
        for k in range(1, SWEEP_STEPS + 1):
            f = f0 + (f1 - f0) * k / SWEEP_STEPS
            yy = year_at(f)
            t0 = at + seg * (k - 1)
            anims.append(f'      tl.to("#curve", {{strokeDashoffset:{(1 - f):.4f} * LEN, duration:{seg:.3f}, ease:"none"}}, {t0:.3f});')
            anims.append(f'      tl.to("#dot", {{x:{fx(yy):.1f}, y:{fy(yy):.1f}, duration:{seg:.3f}, ease:"none"}}, {t0:.3f});')
        if flash:
            anims.append(f'      tl.set("#flash", {{opacity:0.45}}, {at:.3f});')
            anims.append(f'      tl.to("#flash", {{opacity:0, duration:0.3, ease:"power2.out"}}, {at:.3f});')

    # scene 5: emphasis pulse on the dot after the bend
    anims.append(f'      tl.to("#dot", {{scale:1.55, duration:0.25, yoyo:true, repeat:1, ease:"power2.out"}}, '
                 f'{S[4] + 2.75:.2f});')

    # scene 7: zoom into the early flat part + markers
    zx, zy, zs = fx(2.5), fy(2.5), 2.4
    dx = 540.0 - zs * zx
    dy = 760.0 - zs * zy
    anims.append(f'      tl.to("#chartwrap", {{scale:{zs}, x:{dx:.1f}, y:{dy:.1f}, transformOrigin:"0 0", '
                 f'duration:0.9, ease:"power3.inOut"}}, {S[6]:.2f});')
    at = S[6] + 0.95
    for k, yr in enumerate(MARKER_YEARS, start=1):
        anims.append(f'      tl.fromTo("#mk{k}", {{opacity:0, scale:0}}, {{opacity:1, scale:1, duration:0.24, '
                     f'ease:"back.out(2)", svgOrigin:"{fx(yr):.1f} {fy(yr):.1f}"}}, {at + (k - 1) * 0.42:.2f});')
    anims.append(f'      tl.to("#mklabel", {{opacity:1, duration:0.3}}, {at + len(MARKER_YEARS) * 0.42:.2f});')

    # scene 8: zoom back out, finish the curve, show year ticks
    anims.append(f'      tl.to("#chartwrap", {{scale:1, x:0, y:0, transformOrigin:"0 0", duration:0.9, '
                 f'ease:"power3.inOut"}}, {S[7]:.2f});')
    anims.append(f'      tl.to("#mkgroup", {{opacity:0, duration:0.3}}, {S[7]:.2f});')
    anims.append(f'      tl.to(".yrtick", {{opacity:1, duration:0.5, stagger:0.06}}, {S[7] + 0.5:.2f});')

    # scene 9: chart recedes behind the end card
    anims.append(f'      tl.to("#chartwrap", {{opacity:0.10, duration:0.8}}, {S[8] + 0.1:.2f});')
    anims.append(f'      tl.to("#dot", {{opacity:0, duration:0.4}}, {S[8] + 0.1:.2f});')

    # ---------- badges, stamps, captions ----------
    html_parts = []
    for i, scene in enumerate(scenes, start=1):
        s, ln = S[i - 1], L[i - 1]
        d = durs[i - 1]
        if i in BADGES:
            html_parts.append(
                f'      <div id="yb{i}" class="clip badgeclip" data-start="{s:.2f}" data-duration="{ln:.2f}">\n'
                f'        <span class="yb" id="ybs{i}">{BADGES[i]}</span>\n      </div>')
            anims.append(f'      tl.fromTo("#ybs{i}", {{opacity:0, y:-12}}, {{opacity:1, y:0, duration:0.25, '
                         f'ease:"power2.out"}}, {s + 0.03:.2f});')
        if i in STAMPS:
            html_parts.append(
                f'      <div id="st{i}" class="clip stamp" data-start="{s:.2f}" data-duration="{ln:.2f}">\n'
                f'        <span class="chip" id="stchip{i}">{STAMPS[i]}</span>\n      </div>')
            anims.append(f'      tl.fromTo("#stchip{i}", {{opacity:0, scale:1.4, rotation:-8}}, '
                         f'{{opacity:1, scale:1, rotation:-4, duration:0.26, ease:"back.out(2)"}}, {s + 0.06:.2f});')
            anims.append(f'      tl.to("#stchip{i}", {{opacity:0, scale:0.92, duration:0.2, ease:"power2.in"}}, '
                         f'{s + ln - 0.24:.2f});')
        if i < n:
            text = scene["text"].strip()
            spans = kinetic_words(text, d, s, f"w{i}_", anims, font_size(text))
            html_parts.append(
                f'      <div id="cap{i}" class="clip capband" data-start="{s:.2f}" data-duration="{ln:.2f}">\n'
                f'        <p class="kcap" style="font-size:{font_size(text)}px">{"".join(spans)}</p>\n'
                f'      </div>')
        if not args.no_audio:
            audios.append(
                f'      <audio id="vo{i}" class="clip" src="assets/vo{i}.wav" data-start="{s:.2f}" '
                f'data-duration="{d:.2f}" data-has-audio="true" data-track-index="1"></audio>')

    # ---------- end card (scene 9) ----------
    s, ln = S[8], L[8]
    d = durs[8]
    end_text = scenes[8]["text"].strip()
    end_spans = kinetic_words(end_text, d, s, "e", anims, 74)
    html_parts.append(f"""      <div id="endcard" class="clip endcard" data-start="{s:.2f}" data-duration="{ln:.2f}">
        <div class="endtag" id="endtag">NON-LINEAR</div>
        <div class="endline" id="endline">{"".join(end_spans)}</div>
        <div class="endrule" id="endrule"></div>
        <div class="endbrand" id="endbrand">HAKIM SHUKOR</div>
        <div class="endnote" id="endnote">Ilustrasi sahaja - bukan nasihat pelaburan.</div>
      </div>""")
    anims.append(f'      tl.fromTo("#endtag", {{opacity:0, y:-16}}, {{opacity:1, y:0, duration:0.35}}, {s + 0.05:.2f});')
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
{chr(10).join(blocks)}
      <div id="flash"></div>
{chr(10).join(html_parts)}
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
    print(f"wrote {args.out}: total {TOTAL:.2f}s, scenes {['%.2f' % x for x in lens]}, tail {tail:.2f}s")


if __name__ == "__main__":
    main()
