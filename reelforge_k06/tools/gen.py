#!/usr/bin/env python3
"""Generate the ReelForge K06 project (9:16) from the existing VoxCPM2 beat audio.

Writes: audio_meta.json, scene_specs.json, k06-preset.json, direction/*.md+json,
and scenes-src/sNN-free.html (12 free fragments).
"""
import hashlib
import json
import os
import re
import subprocess

ROOT = "/home/ubuntu/projects/reelforge"
PROJ = os.path.join(ROOT, "projects/k06")
SCENES = json.load(open("/home/ubuntu/projects/hfrepo/k06/scenes.json", encoding="utf-8"))
AUDIO = os.path.join(PROJ, "assets/audio")
SRC = os.path.join(PROJ, "scenes-src")
DIR = os.path.join(PROJ, "direction")

PAUSE_END = {",": 1.6, ".": 2.6, "?": 2.6, "!": 2.6, ":": 1.2, ";": 1.6}

BOWLS = [
    ("KEPERLUAN", "40%", "RM1,200", 3000, 1800, 40),
    ("MAKAN", "20%", "RM600", 1800, 1200, 20),
    ("HUTANG", "15%", "RM450", 1200, 750, 15),
    ("TRANSPORT", "10%", "RM300", 750, 450, 10),
    ("SIMPANAN", "10%", "RM300", 450, 150, 10),
    ("LAIN-LAIN", "5%", "RM150", 150, 0, 5),
]


def mp3_dur(path):
    out = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration",
                          "-of", "csv=p=0", path], capture_output=True, text=True).stdout.strip()
    return round(float(out), 3)


def words(text, dur):
    ws = text.split()
    wts = []
    for w in ws:
        wt = max(len(re.sub(r"[\W_]", "", w)), 1) + 0.7
        wt += PAUSE_END.get(w[-1] if w else "", 0.0)
        wts.append(wt)
    total = sum(wts)
    out, acc = [], 0.0
    for w, wt in zip(ws, wts):
        st = dur * acc / total
        en = dur * (acc + wt) / total
        if out and st < out[-1]["end"] + 0.06:
            st = out[-1]["end"] + 0.06
        st = min(st, dur - 0.12)
        en = max(en, st + 0.08)
        en = min(en, dur - 0.02)
        out.append({"word": w, "start": round(st, 3), "end": round(en, 3)})
        acc += wt
    return out


def sha(s):
    return hashlib.sha256(s.encode("utf-8")).hexdigest()


ALT = [
    "Skrin krim dengan perkataan besar GAJI. hitam, garis halus di bawahnya memanjang.",
    "Nombor besar RM 3,000 naik dari sifar; bar hitam panjang tumbuh di bawahnya.",
    "Bar pecah dua: segmen kanan keperluan menyala lime, baki malap; nombor turun ke RM 1,800.",
    "Segmen makan menyala lime dan terangkat; bar lain redam; nombor turun ke RM 1,200.",
    "Segmen hutang menyala lime; nombor turun ke RM 750.",
    "Segmen transport menyala lime; nombor turun ke RM 450.",
    "Segmen simpanan menyala lime dan naik paling tinggi; nombor turun ke RM 150.",
    "Segmen kecil lain-lain menyala; nombor jatuh ke RM 0 dan bertukar kepada RM 0.",
    "Bar penuh enam segmen; enam baris agihan dengan jumlah RM terpapar.",
    "Latar hitam: RM 300 turun ke sifar, jalur lime mengecut, perkataan KOSONG. melantun masuk.",
    "Bar disusun semula: segmen lime di depan, tag AUTO DEBIT · HARI GAJI, label RM2,700.",
    "Kad akhir: GAJI MASUK, / BAHAGI DULU. atas plat lime, nama HAKIM SHUKOR dan nota kecil.",
]

MOODS = ["urgent", "informative", "informative", "informative", "informative", "informative",
         "triumphant", "informative", "contemplative", "somber", "triumphant", "triumphant"]

HEADLINES = ["GAJI."] + ["RM 3,000"] + [b[0] for b in BOWLS] + \
            ["SETTLE DAH EXPENSES", "KOSONG.", "AUTO DEBIT", "BAHIAGI DULU."]
HEADLINES[-1] = "BAHAGI DULU."

CSS = """
        * { box-sizing: border-box; margin: 0; padding: 0; }
        main.free-%(sid)s {
          position: absolute; inset: 0; overflow: hidden; isolation: isolate;
          background: var(--rf-bg, #F7F7F2); color: var(--rf-text, #111111);
          font-family: var(--rf-font-sans, "Pretendard", system-ui, sans-serif);
        }
        .free-%(sid)s .ink { position: absolute; }
        .free-%(sid)s .hud {
          position: absolute; top: 4.4vh; font-size: 2.0vw; font-weight: 700;
          letter-spacing: 0.2em; color: var(--rf-muted-text, #5b5850); opacity: 0.85;
        }
        .free-%(sid)s .hud-l { left: 8vw; }
        .free-%(sid)s .hud-r { right: 8vw; }
        .free-%(sid)s .rule { position: absolute; left: 8vw; right: 8vw; height: 1px;
          background: var(--rf-hairline-strong, #111111); opacity: 0.18; }
        .free-%(sid)s .big { font-weight: 900; letter-spacing: -0.045em; line-height: 0.92; }
        .free-%(sid)s .lbl { font-size: 2.5vw; font-weight: 800; letter-spacing: 0.16em;
          color: var(--rf-muted-text, #5b5850); }
        .free-%(sid)s .bar { position: absolute; left: 8vw; top: 46vh; width: 84vw; height: 8.4vh;
          display: flex; transform-origin: left center; }
        .free-%(sid)s .seg { height: 100%; background: var(--rf-text, #111111); }
        .free-%(sid)s .seg.on { background: var(--rf-accent, #D7FF00); }
        .free-%(sid)s .num { position: absolute; left: 8vw; font-weight: 900;
          letter-spacing: -0.05em; line-height: 0.9; }
        .free-%(sid)s .rm { font-size: 8vw; font-weight: 900; letter-spacing: -0.02em; }
        @keyframes %(sid)s-breathe { from { opacity: 0.86; filter: brightness(0.96); }
          to { opacity: 1; filter: brightness(1.05); } }
        .free-%(sid)s .live { animation: %(sid)s-breathe 2.2s ease-in-out infinite alternate;
          animation-delay: calc(var(--rf-scene-start, 0s) + 1.0s); }
"""


def frag(sid, body, script, extra_css=""):
    return f"""<!doctype html>
<html lang="ms">
  <body>
    <template>
      <style>{CSS.replace("%(sid)s", sid)}{extra_css}
      </style>
      <main class="free-{sid}" data-composition-id="free-{sid}" data-rf-fragment-version="1.0">
        <div class="hud hud-l">K06 · AGIHAN GAJI</div>
        <div class="hud hud-r">GAJI RM3,000 / BULAN</div>
{body}
      </main>
      <script>
        (function () {{
          const tl = gsap.timeline({{ paused: true }});
{script}
          window.__timelines = window.__timelines || {{}};
          window.__timelines["free-{sid}"] = tl;
          tl.seek(0);
        }})();
      </script>
    </template>
  </body>
</html>
"""


def write(path, s):
    open(path, "w", encoding="utf-8").write(s)


def build_bar(active=None, swapped=False, with_cuts=False):
    order = [4, 0, 1, 2, 3, 5] if swapped else [0, 1, 2, 3, 4, 5]
    parts = []
    for idx in order:
        b = BOWLS[idx]
        cls = "seg" + (" on" if (active is not None and idx == active) else "")
        parts.append(f'          <div class="{cls}" data-bowl="{idx + 1}" style="width:{b[5]}%"></div>')
    return '        <div class="bar">\n' + "\n".join(parts) + "\n        </div>"


def sol(sid, n):
    return f'        <div class="ink" style="left:8vw;top:12vh"><div class="lbl">{"BAKI" if n > 2 else "CONTOH"}</div></div>'


def html_parts():
    out = {}

    # s01 hook
    body = ('        <div class="ink big live" id="w1" style="left:7vw;top:26vh;font-size:31vw">GAJI.</div>\n'
            '        <div class="rule" id="r1" style="top:66vh"></div>')
    script = """          tl.fromTo("#w1", { opacity: 0, y: "-12vh", clipPath: "inset(0% 0% 100% 0%)" },
            { opacity: 1, y: 0, clipPath: "inset(0% 0% 0% 0%)", duration: 0.4, ease: "power4.out" }, 0.02);
          tl.fromTo("#r1", { scaleX: 0 }, { scaleX: 1, duration: 1.0, ease: "power3.out" }, 0.18);
"""
    out["s01"] = frag("s01", body, script)

    # s02 total
    body = ('        <div class="ink lbl" id="l2" style="left:8vw;top:16vh">CONTOH GAJI SEBULAN</div>\n'
            '        <div class="num" style="top:21vh"><span class="rm">RM</span><span id="n2" class="big" style="font-size:26vw">0</span></div>\n'
            + build_bar(None) + "\n"
            '        <div class="rule" style="top:60vh"></div>')
    script = """          const p = { v: 0 };
          const fmt = (v) => Math.round(v).toLocaleString("en-US");
          tl.fromTo("#l2", { opacity: 0, y: 10 }, { opacity: 1, y: 0, duration: 0.3 }, 0.05);
          tl.fromTo(".bar", { scaleX: 0 }, { scaleX: 1, duration: 0.4, ease: "power3.out" }, 0.1);
          tl.fromTo(".num", { opacity: 0 }, { opacity: 1, duration: 0.25 }, 0.1);
          tl.fromTo(p, { v: 0 }, { v: 3000, duration: 1.1, ease: "power2.out", immediateRender: false,
            onUpdate: () => { document.getElementById("n2").textContent = fmt(p.v); } }, 0.15);
          tl.to("#n2", { color: "var(--rf-accent, #D7FF00)", duration: 0.2 }, 0.55);
          tl.to("#n2", { color: "var(--rf-text, #111111)", duration: 0.2 }, 1.0);
"""
    out["s02"] = frag("s02", body, script)

    # s03..s08 bowls
    for k in range(6):
        sid = f"s0{k + 3}"
        name, pct, rm, frm, to, _w = BOWLS[k]
        active = k
        if k == 0:
            body0 = '        <div class="ink lbl" id="l" style="left:8vw;top:6vh">CONTOH</div>'
        else:
            body0 = '        <div class="ink lbl" id="l" style="left:8vw;top:6vh">BAKI</div>'
        big_num = (
            '        <div class="num" style="left:8vw;top:9vh"><span class="rm">RM</span>'
            f'<span id="n" class="big" style="font-size:15vw">{to:,}</span></div>')
        word = (f'        <div class="ink big" id="w" style="left:8vw;top:26vh;font-size:11.5vw">{name}</div>\n'
                f'        <div class="ink big live" id="amt" style="left:8vw;top:35vh;font-size:6vw">{pct} · {rm}</div>')
        bar = build_bar(active)
        extra = """
        .free-%(sid)s .bar .seg { opacity: 0.16; }
        .free-%(sid)s .bar .seg.on { opacity: 1; }
        """.replace("%(sid)s", sid)
        # active segment lift requires positioning -> use scaleY + translate via gsap on element
        script = f"""          const p = {{ v: {frm} }};
          const fmt = (v) => Math.round(v).toLocaleString("en-US");
          const amt = document.getElementById("n");
          amt.textContent = fmt({frm});
          tl.fromTo("#n", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.2 }}, 0.05);
          tl.fromTo("#l", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.2 }}, 0.05);
          tl.fromTo("#w", {{ opacity: 0, y: "3vh" }}, {{ opacity: 1, y: 0, duration: 0.3, ease: "power3.out" }}, 0.05);
          tl.fromTo("#amt", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.25 }}, 0.12);
          tl.fromTo(".bar", {{ scaleX: 0 }}, {{ scaleX: 1, duration: 0.32, ease: "power2.out" }}, 0.02);
          tl.fromTo(".bar .seg.on", {{ y: 0 }}, {{ y: "-1.6vh", duration: 0.22, ease: "power2.out" }}, 0.12);
          tl.fromTo(p, {{ v: {frm} }}, {{ v: {to}, duration: 0.8, ease: "power2.out", immediateRender: false,
            onUpdate: () => {{ amt.textContent = fmt(p.v); }} }}, 0.55);
          tl.to(".bar .seg.on", {{ filter: "brightness(1.06)", duration: 0.4, yoyo: true, repeat: -1 }}, 0.5);
"""
        out[sid] = frag(sid, f"{body0}\n{big_num}\n{word}\n{bar}", script, extra)

    # s09 recap
    rows = []
    for i, (name, pct, rm, *_rest) in enumerate(BOWLS):
        rows.append(f'          <div class="row" data-i="{i}" style="top:{32 + i * 7.4}vh">'
                    f'<span class="rn">0{i + 1}</span><span class="rname">{name}</span>'
                    f'<span class="rpct">{pct}</span><span class="rrm">{rm}</span></div>')
    body = ('        <div class="ink lbl" id="s9l" style="left:8vw;top:8vh">AGIHAN CONTOH · RM3,000</div>\n'
            + build_bar(None).replace('class="bar"', 'class="bar live" id="bar9"') + "\n"
            '        <div class="ink" id="tbl" style="left:8vw;right:8vw;top:0;height:100vh">\n'
            + "\n".join(rows) + "\n        </div>")
    extra = """
        .free-s09 .row { position: absolute; left: 8vw; right: 8vw; height: 6.2vh;
          display: flex; align-items: center; border-bottom: 1px solid rgba(17,17,17,0.16);
          font-weight: 900; }
        .free-s09 .rn { width: 8vw; font-size: 2.1vw; letter-spacing: 0.14em; opacity: 0.55; }
        .free-s09 .rname { flex: 1; font-size: 4.2vw; letter-spacing: -0.01em; }
        .free-s09 .rpct { width: 10vw; text-align: right; font-size: 3vw; opacity: 0.65; }
        .free-s09 .rrm { width: 16vw; text-align: right; font-size: 4.2vw; }
        .free-s09 #bar9 .seg:nth-child(5) { background: var(--rf-accent, #D7FF00); }
"""
    script = """          tl.fromTo("#s9l", { opacity: 0 }, { opacity: 1, duration: 0.25 }, 0.03);
          tl.fromTo("#bar9", { scaleX: 0 }, { scaleX: 1, duration: 0.4, ease: "power3.out" }, 0.05);
          tl.fromTo(".row", { opacity: 0, x: "-2vw" }, { opacity: 1, x: 0, duration: 0.26, stagger: 0.09 }, 0.15);
"""
    out["s09"] = frag("s09", body, script, extra)

    # s10 dark
    body = ('        <div class="ink lbl" id="d10l" style="left:8vw;top:12vh;color:var(--rf-bg,#F7F7F2)">SIMPANAN TUNGGU BAKI</div>\n'
            '        <div class="num" style="left:8vw;top:16vh;color:var(--rf-bg,#F7F7F2)">'
            '<span class="rm">RM</span><span id="n10" class="big" style="font-size:24vw">300</span></div>\n'
            '        <div class="ink live" id="sl10" style="left:8vw;top:47vh;width:8.4vw;height:8.4vh;background:var(--rf-accent,#D7FF00);transform-origin:left center"></div>\n'
            '        <div class="ink big" id="kos" style="left:7vw;top:60vh;font-size:23vw;color:var(--rf-bg,#F7F7F2)">KOSONG.</div>')
    extra = """
        .free-s10 { background: var(--rf-text, #111111) !important; }
        .free-s10 .hud { color: var(--rf-bg, #F7F7F2); opacity: 0.55; }
"""
    script = """          const p = { v: 300 };
          const fmt = (v) => Math.round(v).toLocaleString("en-US");
          const n = document.getElementById("n10");
          tl.fromTo("#d10l", { opacity: 0 }, { opacity: 1, duration: 0.25 }, 0.05);
          tl.fromTo("#sl10", { opacity: 0 }, { opacity: 1, duration: 0.2 }, 0.08);
          tl.fromTo(p, { v: 300 }, { v: 0, duration: 0.9, ease: "power2.inOut", immediateRender: false,
            onUpdate: () => { n.textContent = fmt(p.v); } }, 0.5);
          tl.fromTo("#sl10", { scaleX: 1 }, { scaleX: 0, duration: 0.9, ease: "power2.inOut", immediateRender: false }, 0.5);
          tl.fromTo("#kos", { opacity: 0, scale: 1.25, clipPath: "inset(0% 0% 100% 0%)" },
            { opacity: 1, scale: 1, clipPath: "inset(0% 0% 0% 0%)", duration: 0.36, ease: "power4.out" }, 1.9);
"""
    out["s10"] = frag("s10", body, script, extra)

    # s11 swap
    body = ('        <div class="ink big" id="tag11" style="left:8vw;top:24vh;font-size:5vw;background:var(--rf-accent,#D7FF00);padding:1.4vh 2.2vw">AUTO DEBIT · HARI GAJI</div>\n'
            '        <div class="bar live" id="bar11" style="top:44vh">\n' +
            "".join(f'          <div class="seg{" on" if i == 0 else ""}" style="width:{b[5]}%"></div>'
                    for i, b in enumerate([BOWLS[4]] + BOWLS[:4] + [BOWLS[5]])) + "\n        </div>\n"
            '        <div class="ink big" id="sub11" style="left:8vw;top:58vh;font-size:4.2vw">BAKI UNTUK BELANJA · RM2,700</div>')
    script = """          tl.fromTo("#bar11", { scaleX: 0 }, { scaleX: 1, duration: 0.35, ease: "power3.out" }, 0.05);
          tl.fromTo("#tag11", { opacity: 0, y: "-2vh", scale: 0.9 }, { opacity: 1, y: 0, scale: 1, duration: 0.28, ease: "back.out(1.8)" }, 0.35);
          tl.fromTo("#sub11", { opacity: 0, x: "-2vw" }, { opacity: 1, x: 0, duration: 0.3 }, 0.6);
"""
    extra = """
        .free-s11 .bar .seg { opacity: 0.9; }
        .free-s11 .bar .seg:first-child { transform: translateY(-1.2vh); }
"""
    out["s11"] = frag("s11", body, script, extra)

    # s12 end
    body = ('        <div class="ink big" id="e1" style="left:7vw;top:22vh;font-size:12vw">GAJI MASUK,</div>\n'
            '        <div class="ink live" id="plate" style="left:6vw;top:35vh;width:88vw;height:11vh;background:var(--rf-accent,#D7FF00);transform-origin:left center"></div>\n'
            '        <div class="ink big" id="e2" style="left:7vw;top:37vh;font-size:12vw">BAHAGI DULU.</div>\n'
            '        <div class="ink big" id="brand" style="left:14vw;top:52vh;font-size:4.6vw;letter-spacing:0.12em">HAKIM SHUKOR</div>\n'
            '        <div class="ink live" id="dot12" style="left:8vw;top:52.6vh;width:3.4vw;height:3.4vw;border-radius:50%;background:var(--rf-accent,#D7FF00);border:0.6vw solid var(--rf-text,#111111)"></div>\n'
            '        <div class="ink" id="dl" style="left:7vw;top:60vh;width:86vw;font-size:2.4vw;line-height:1.45;color:var(--rf-muted-text,#5b5850)">Edukasi sahaja — bukan nasihat kewangan atau pelaburan.<br/>Ilustrasi agihan RM3,000 sebulan. Peratusan ini contoh — ubah ikut keadaan kau.<br/>Bukan cadangan produk atau dana.</div>')
    script = """          tl.fromTo("#e1", { opacity: 0, clipPath: "inset(0% 0% 100% 0%)" },
            { opacity: 1, clipPath: "inset(0% 0% 0% 0%)", duration: 0.34, ease: "power3.out" }, 0.04);
          tl.fromTo("#plate", { scaleX: 0 }, { scaleX: 1, duration: 0.32, ease: "power3.out" }, 0.18);
          tl.fromTo("#e2", { opacity: 0, clipPath: "inset(0% 0% 100% 0%)" },
            { opacity: 1, clipPath: "inset(0% 0% 0% 0%)", duration: 0.34, ease: "power3.out" }, 0.2);
          tl.fromTo("#dot12", { opacity: 0, scale: 0 }, { opacity: 1, scale: 1, duration: 0.3, ease: "back.out(2)" }, 0.4);
          tl.fromTo("#brand", { opacity: 0, x: "-2vw" }, { opacity: 1, x: 0, duration: 0.3 }, 0.42);
          tl.fromTo("#dl", { opacity: 0, y: "1.4vh" }, { opacity: 1, y: 0, duration: 0.3 }, 0.52);
"""
    out["s12"] = frag("s12", body, script)

    return out


def main():
    os.makedirs(SRC, exist_ok=True)
    os.makedirs(DIR, exist_ok=True)
    audio_meta = {"scenes": []}
    specs = {"version": "1.0.0", "projectId": "k06-agihan-gaji", "scenes": [], "transitions": []}
    copies = []
    for i, sc in enumerate(SCENES, start=1):
        sid = f"s{i:02d}"
        mp3 = os.path.join(AUDIO, f"{sid}.mp3")
        dur = mp3_dur(mp3)
        spoken = (sc.get("speak") or sc["text"]).strip()
        audio_meta["scenes"].append({
            "sceneId": sid,
            "audioPath": f"./assets/audio/{sid}.mp3",
            "audioDurationSec": dur,
            "words": words(spoken, dur),
            "sourceHash": sha(spoken),
            "provider": "voxcpm2",
            "voice": "hakim-ref-clone",
        })
        specs["scenes"].append({
            "sceneId": sid, "sceneNumber": i, "layout": "free",
            "sourceHtml": f"scenes-src/{sid}-free.html",
            "narration": sc["text"], "narration_tts": spoken,
            "altText": ALT[i - 1], "mood": MOODS[i - 1],
            "reveal": "fade_in", "emphasis": "keyword",
            "headline": HEADLINES[i - 1], "items": [],
            "source": "K06 · Video Content Bank (ReelForge rebuild)",
            "visual_kind": "none",
            "kenBurns": {"enabled": False, "zoomFactor": 1, "zoomDirection": "in", "panDirection": "none"},
            "subtitleMode": "karaoke",
        })
        copies.append(f"## {sid}\n{sc['text']}\n")
    for i in range(11):
        a, b = f"s{i + 1:02d}", f"s{i + 2:02d}"
        if i in (8, 9, 10):
            specs["transitions"].append({"from": a, "to": b, "type": "fade", "duration": 0.2})
        else:
            specs["transitions"].append({"from": a, "to": b, "type": "cut", "duration": 0})

    write(os.path.join(PROJ, "audio_meta.json"), json.dumps(audio_meta, ensure_ascii=False, indent=2))
    write(os.path.join(PROJ, "scene_specs.json"), json.dumps(specs, ensure_ascii=False, indent=2))

    # preset (design tokens)
    preset = {
        "version": "1.0.0", "presetId": "k06-paper",
        "colors": {
            "background": "#F7F7F2", "surface": "#EFEFE7", "panel": "#FFFFFF",
            "text": "#111111", "mutedText": "#5B5850", "accent": "#D7FF00",
            "accentAlt": "#B7DC00", "onAccent": "#111111", "inkSubtle": "#6E6A60",
            "inkTertiary": "#8A8578", "surface2": "#E9E9DF", "surface3": "#DEDED3",
            "hairline": "#D8D8CC", "hairlineStrong": "#B9B9AC", "success": "#1C7C54",
            "shadow": "#111111", "primary": "#111111", "onPrimary": "#F7F7F2",
        },
        "moods": {
            "urgent": {"accent": "#D7FF00", "speed": "fast", "glow": "none"},
            "informative": {"accent": "#D7FF00", "speed": "normal", "glow": "none"},
            "contemplative": {"accent": "#D7FF00", "speed": "slow", "glow": "none"},
            "somber": {"accent": "#D7FF00", "speed": "slow", "glow": "none"},
            "triumphant": {"accent": "#D7FF00", "speed": "normal", "glow": "none"},
            "dramatic": {"accent": "#D7FF00", "speed": "slow", "glow": "none"},
            "suspense": {"accent": "#D7FF00", "speed": "slow", "glow": "none"},
        },
        "subtitle": {
            "fontFamily": "Pretendard", "fontSize": 46, "fontWeight": 800,
            "color": "#111111", "strokeColor": "#F7F7F2", "strokeWidth": 0,
            "keywordColor": "#111111", "keywordStrokeColor": "#F7F7F2",
            "backgroundColor": "#D7FF00", "borderRadius": 10, "boxShadow": "none",
            "bottomOffset": 96, "maxWidth": 940, "lineHeight": 1.3, "maxCharsPerLine": 24,
            "visible": True,
        },
        "fonts": {
            role: {"family": "Pretendard",
                   "files": [{"path": "poc/fixtures/p0c/fonts/PretendardVariable.woff2",
                              "weight": w, "style": "normal"}]}
            for role, w in (("body", 400), ("headline", 800), ("value", 900), ("subtitle", 800), ("mono", 400))
        },
    }
    write(os.path.join(PROJ, "k06-preset.json"), json.dumps(preset, ensure_ascii=False, indent=2))

    # direction artifacts
    write(os.path.join(DIR, "concept.md"), """# D1 Concept — K06 Enam Bahagian (ReelForge rebuild, 9:16, ~48s)

- Dominant object: **satu bar RM3,000 yang berpecah enam** + kaunter BAKI di atasnya.
- World metaphor: meja agihan kertas (bone editorial) — setiap ringgit dapat tempat sebelum dibelanja.
- Arc: keyakinan (hook) → agihan berurutan → peraturan tenang → tamparan gelap (KOSONG) → penyelesaian (auto debit) → seal jenama.
- Named visual event per scene: s01 GAJI. slam; s02 kaunter 0→3,000 + bar tumbuh; s03-s08 setiap segmen menyala lime & kaunter turun; s09 bar penuh + ledger 6 baris; s10 latar gelap, RM300→0, KOSONG. slam; s11 bar disusun semula lime di depan + tag AUTO DEBIT; s12 plat lime + seal HAKIM SHUKOR.
- Timing authority: audio VoxCPM2 12 beat (kadar seragam 19 c/s) — bukan TTS ReelForge.
""")
    write(os.path.join(DIR, "arc.json"), json.dumps({"preset": "ramp"}, indent=2))
    sb = ["# K06 Storyboard (ReelForge, 9:16)", "",
          "| sceneId | duration | intent | intensity | refId | handoffAnchor |", "| --- | --- | --- | --- | --- | --- |"]
    intents = ["hook", "data", "data", "data", "data", "data", "hero", "data", "recap", "twist", "resolve", "cta"]
    for i, sc in enumerate(audio_meta["scenes"]):
        sb.append(f"| {sc['sceneId']} | {sc['audioDurationSec']:.2f}s | {intents[i]} | "
                  f"{[70, 60, 55, 50, 50, 48, 78, 66, 55, 88, 70, 40][i]} | sketch | "
                  f"{['word-slam', 'count-up', 'seg-1', 'seg-2', 'seg-3', 'seg-4', 'seg-5-hero', 'seg-6', 'recap', 'kosong', 'resequence', 'seal'][i]} |")
    write(os.path.join(DIR, "STORYBOARD.md"), "\n".join(sb) + "\n")
    write(os.path.join(DIR, "copy.md"), "# K06 Copy (on-screen narration)\n\n" + "\n".join(copies))
    write(os.path.join(DIR, "DESIGN-RULES.md"), """# K06 Design Rules (ReelForge rebuild)

- Palette: bone #F7F7F2, ink #111111, satu aksen lime #D7FF00. Latar gelap hanya s10 (ink penuh, teks bone).
- Tipografi: grotesk tebal; HERO 900, letter-spacing -0.045em; LABEL kecil tracked 0.16em; tanpa saiz badan pertengahan.
- Grid: margin 8vw; bar 84vw di 46vh; kaunter di atas kiri.
- Kotak/kad/panel/rounded chrome dilarang; hanya garis rambut & plat aksen lime (fungsian: highlight/plat teks).
- Satu lokus aksen per scene; motion masuk siap <0.4s; living loop mesti nampak berubah dalam strip 1fps.
- Determinisme: tiada Math.random/Date.now/fetch.
""")
    write(os.path.join(DIR, "frame.md"), "# Frame\n\n9:16, 1080x1920. Bone ground, ink type, satu aksen lime. Lihat DESIGN-RULES.md.\n")

    for sid, html in html_parts().items():
        write(os.path.join(SRC, f"{sid}-free.html"), html)

    print("wrote", len(audio_meta["scenes"]), "scenes; total",
          round(sum(s["audioDurationSec"] for s in audio_meta["scenes"]), 2), "s VO")


if __name__ == "__main__":
    main()
