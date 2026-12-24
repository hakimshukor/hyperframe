<!doctype html>
<html lang="ms" data-resolution="portrait">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=1080, height=1920" />
    <script src="https://cdn.jsdelivr.net/npm/gsap@3.15.0/dist/gsap.min.js"></script>
    <style>
      * { margin: 0; padding: 0; box-sizing: border-box; }
      html, body { width: 1080px; height: 1920px; overflow: hidden;
        background: #F7F7F2; font-family: "Helvetica Neue", Arial, sans-serif; }
      #root { position: relative; width: 1080px; height: 1920px; overflow: hidden;
        color: #111111; }
      #bg { position: absolute; inset: 0; background: #F7F7F2; z-index: 0; }
      #wipe { position: absolute; left: 0; top: 0; width: 1080px; height: 1920px; background: #111111; z-index: 35; clip-path: inset(0% 0% 0% 100%); }
      #cam { position: absolute; left: 0; top: 0; width: 1080px; height: 1920px; transform-origin: 50% 55%; }
      .odc { display: inline-block; overflow: hidden; height: 1em; width: 0.62em; text-align: center; vertical-align: bottom; }
      .odt { display: block; line-height: 1; }
      .odt div { height: 1em; line-height: 1; }
      #gridSvg { position: absolute; left: 0; top: 0; z-index: 1; }
      .hdr { position: absolute; top: 62px; font-size: 21px; font-weight: 700;
        letter-spacing: 0.24em; color: #111111; z-index: 5; }
      #hdrL { left: 72px; }
      #hdrR { right: 72px; }
      .h { opacity: 0; }
      .kicker { position: absolute; font-size: 26px; font-weight: 800;
        letter-spacing: 0.22em; color: #111111; z-index: 8; }
      .kicker.lime { color: #D7FF00; }
      .lab { position: absolute; font-size: 27px; font-weight: 800;
        letter-spacing: 0.14em; color: #111111; z-index: 8; }
      .lab.light { color: #F7F7F2; }
      .lab.lime { color: #D7FF00; }
      .lab.muted { color: rgba(17,17,17,0.5); font-size: 24px; letter-spacing: 0.12em; }
      .bigrow { position: absolute; display: flex; align-items: baseline; gap: 18px;
        z-index: 8; color: #111111; }
      .bigrow .rm { font-size: 104px; font-weight: 900; letter-spacing: -0.02em; }
      .bigrow .num { font-size: 236px; font-weight: 900; letter-spacing: -0.045em;
        line-height: 0.9; font-variant-numeric: tabular-nums; }
      #segs, #ticks { position: absolute; left: 0; top: 0; z-index: 7; }
      .seg { position: absolute; width: 26px; height: 26px; border-radius: 50%;
        background: #D7FF00; top: 720px; left: 0; }
      .tick { position: absolute; width: 5px; height: 26px; background: #111111;
        top: 1091px; left: 0; opacity: 0; transform-origin: 50% 100%; }
      #chip { position: absolute; background: #D7FF00; border: 0 solid transparent;
        z-index: 7; }
      #ringSvg, #riskSvg, #curveSvg { position: absolute; left: 0; top: 0; z-index: 6; }
      #pct { position: absolute; font-size: 72px; font-weight: 900; text-align: center;
        z-index: 8; color: #111111; letter-spacing: -0.02em; }
      .rect { position: absolute; transform-origin: left center; z-index: 6; }
      #barEPF, #barPRS { position: absolute; transform-origin: left center; z-index: 6; }
      #track { position: absolute; transform-origin: left center; background: #111111; z-index: 6; }
      #axis8 { position: absolute; transform-origin: left center; background: #111111; z-index: 6; }
      #gate8 { position: absolute; transform-origin: top center; background: #111111; z-index: 6; }
      #b55 { position: absolute; font-weight: 900; letter-spacing: -0.05em;
        line-height: 0.9; color: #111111; z-index: 8; }
      #axis10 { position: absolute; transform-origin: left center; z-index: 6; }
      #bigQ .rm { font-size: 150px; }
      #blankLine { position: absolute; transform-origin: left center; z-index: 7; }
      #cursor { position: absolute; z-index: 7; }
      #dot { position: absolute; left: 0; top: 0; width: 34px; height: 34px;
        border-radius: 50%; background: #D7FF00; z-index: 30; }
      #caption { position: absolute; left: 72px; top: 1452px; width: 936px; z-index: 40;
        font-size: 56px; font-weight: 800; line-height: 1.14; letter-spacing: -0.012em;
        color: #111111; text-wrap: balance; }
      #caption .cap { position: absolute; left: 0; top: 0; width: 936px; opacity: 0; }
      #caption .w { display: inline-block; padding: 2px 8px; margin: 4px 4px 4px 0;
        border-radius: 10px; color: inherit; }
      #caption .w.em { font-size: 1.22em; padding: 0 12px; }
      #endPRS { position: absolute; font-size: 250px; font-weight: 900;
        letter-spacing: -0.045em; line-height: 0.95; color: #D7FF00; z-index: 8; }
      #endRule { position: absolute; transform-origin: left center; z-index: 8; }
      #endBrand { position: absolute; font-size: 58px; font-weight: 900;
        letter-spacing: 0.12em; color: #F7F7F2; z-index: 8; }
      #endL1, #endL2 { position: absolute; font-size: 30px; font-weight: 600;
        color: rgba(247,247,242,0.84); z-index: 8; }
      #endL3 { position: absolute; font-size: 24px; font-weight: 600;
        color: rgba(247,247,242,0.55); z-index: 8; }
    </style>
  </head>
  <body>
    <div id="root" data-composition-id="main" data-start="0" data-duration="56.00"
         data-width="1080" data-height="1920">
      <div id="cam">
      <div id="bg"></div>
      <svg id="gridSvg" width="1080" height="1920" viewBox="0 0 1080 1920" xmlns="http://www.w3.org/2000/svg">
        <g id="gridG" stroke="#111111" stroke-width="1.5" opacity="0.10" fill="none">
          <line x1="72" y1="124" x2="72" y2="1410"/><line x1="228" y1="124" x2="228" y2="1410"/>
          <line x1="384" y1="124" x2="384" y2="1410"/><line x1="540" y1="124" x2="540" y2="1410"/>
          <line x1="696" y1="124" x2="696" y2="1410"/><line x1="852" y1="124" x2="852" y2="1410"/>
          <line x1="1008" y1="124" x2="1008" y2="1410"/>
        </g>
        <line id="ruleTop" x1="72" y1="106" x2="1008" y2="106" stroke="#111111" stroke-width="2"/>
        <line id="ruleBottom" x1="72" y1="1410" x2="1008" y2="1410" stroke="#111111" stroke-width="2"/>
      </svg>
      <div class="hdr" id="hdrL">PRS — PELEPASAN CUKAI</div>
      <div class="hdr" id="hdrR">EDUKASI · 2026</div>

      <!-- beat 1 -->
      <div id="k1" class="h kicker" style="left:72px;top:190px">01 — PELEPASAN CUKAI</div>
      <div id="big1" class="h bigrow" style="left:132px;top:300px"><span class="rm">RM</span><span class="num" id="n1val" style="display:inline-block">0</span></div>
      <div id="lab1" class="h lab" style="left:134px;top:600px">PELEPASAN CUKAI · SEHINGGA RM3,000 SETAHUN</div>
      <div id="segs"></div>
      <div id="lab12" class="h lab" style="left:72px;top:782px">RM250 × 12</div>

      <!-- beat 2 -->
      <div id="lab2" class="h lab" style="left:96px;top:664px">PENDAPATAN BERCUKAI</div>
      <div id="chip" class="h" style="left:758px;top:720px;width:250px;height:96px"><span id="chipTxt" style="position:absolute;left:0;top:0;width:100%;height:100%;display:flex;align-items:center;justify-content:center;font-size:40px;font-weight:900;letter-spacing:-0.02em;color:#111111;opacity:0">RM 3,000</span></div>

      <!-- beat 3 -->
      <svg id="ringSvg" width="1080" height="1920" viewBox="0 0 1080 1920" style="opacity:0">
        <circle cx="328" cy="1000" r="110" fill="none" stroke="#111111" stroke-width="20" opacity="0.14"/>
        <circle id="ringArc" cx="328" cy="1000" r="110" fill="none" stroke="#111111" stroke-width="20" stroke-linecap="round" transform="rotate(-90 328 1000)"/>
      </svg>
      <div id="pct" class="h" style="left:228px;top:959px;width:200px">11%</div>
      <div id="labPct" class="h lab" style="left:500px;top:972px">KADAR CUKAI</div>
      <div id="big2" class="h bigrow" style="left:132px;top:400px"><span class="rm">RM</span><span class="num" id="n2val" style="display:inline-block">0</span></div>
      <div id="lab3" class="h lab" style="left:134px;top:700px">ANGGARAN PENJIMATAN · RM3,000 × 11%</div>
      <div id="labIll" class="h lab muted" style="left:134px;top:744px">ANGKA ILUSTRASI SAHAJA</div>

      <div id="bridge4" class="h" style="left:72px;top:762px;width:936px;height:2px;background:#111111;transform-origin:left center;position:absolute;z-index:5"></div>
      <!-- beat 4 -->
      <div id="k4" class="h kicker" style="left:96px;top:190px">02 — BUKAN SETAKAT CUKAI</div>

      <!-- beat 5 -->
      <div id="labPRS" class="h lab" style="left:96px;top:700px">PRS</div>
      <div id="barPRS" class="h" style="left:72px;top:744px;width:620px;height:80px;background:#D7FF00"></div>
      <div id="labEPF" class="h lab" style="left:96px;top:826px">KWSP</div>
      <div id="lab5r" class="h lab" style="left:72px;top:986px">SUKARELA · TAMBAHAN KEPADA KWSP</div>

      <!-- beat 6 -->
      <div id="ticks"></div>
      <div id="lab6" class="h lab" style="left:72px;top:1160px">CARUMAN</div>
      <div id="lab6b" class="h lab" style="left:700px;top:1160px;width:308px;text-align:right">DANA: A · B · C</div>

      <!-- beat 7 -->
      <svg id="riskSvg" width="1080" height="1920" viewBox="0 0 1080 1920" style="opacity:0">
        <polyline id="riskPath" fill="none" stroke="#111111" stroke-width="8" stroke-linejoin="round" stroke-linecap="round"
          points="100,1150 190,1090 280,1136 370,1042 460,1112 550,1020 640,1092 730,1004 820,1066 900,980"/>
      </svg>
      <div id="lab7" class="h lab" style="left:72px;top:1215px">RISIKO PASARAN · PULANGAN TIDAK DIJAMIN</div>

      <!-- beat 8 -->
      <div id="axis8" class="h" style="left:72px;top:1136px;width:936px;height:4px;background:#111111"></div>
      <div id="lab8" class="h" style="left:72px;top:700px;width:780px;font-size:84px;font-weight:900;letter-spacing:-0.035em;line-height:0.98;color:#111111;position:absolute;z-index:8">SEBELUM UMUR</div>
      <div id="gate8" class="h" style="left:797px;top:612px;width:6px;height:524px;background:#111111"></div>
      <div id="ripple8" class="h" style="left:764px;top:1100px;width:72px;height:72px;border:6px solid #111111;border-radius:50%;position:absolute;z-index:9;opacity:0"></div>
      <div id="b55" class="h" style="left:592px;top:300px;font-size:330px">55</div>
      <div id="lab55" class="h" style="left:72px;top:1000px;width:780px;font-size:40px;font-weight:900;letter-spacing:0.005em;color:#111111;position:absolute;z-index:8">PENGELUARAN AWAL KENA CUKAI</div>

      <!-- dark beats 9-12 -->
      <div id="k9" class="h kicker lime" style="left:96px;top:190px">MASA</div>
      <svg id="curveSvg" width="1080" height="1920" viewBox="0 0 1080 1920">
        <defs><clipPath id="areaClip"><rect id="areaClipRect" x="0" y="1150" width="1080" height="0"/></clipPath></defs>
        <path id="areaFill" fill="#D7FF00" opacity="0" clip-path="url(#areaClip)"/>
        <path id="curveB" fill="none" stroke="#F7F7F2" stroke-width="6" stroke-linecap="round" opacity="0.85" d="M 380 1150 C 620 1120, 800 950, 930 640"/>
        <path id="curveA" fill="none" stroke="#D7FF00" stroke-width="10" stroke-linecap="round" d="M 110 1150 C 480 1120, 720 900, 930 430"/>
        <circle id="dotB" cx="930" cy="640" r="9" fill="#F7F7F2" opacity="0"/>
      </svg>
      <div id="axis10" class="h" style="left:72px;top:1150px;width:936px;height:3px;background:#F7F7F2"></div>
      <div id="yr25" class="h lab light" style="left:72px;top:1174px">25</div>
      <div id="yr55" class="h lab light" style="left:908px;top:1174px;width:100px;text-align:right">55</div>
      <div id="labAwal" class="h lab lime" style="left:748px;top:352px;width:232px;text-align:right;background:#F7F7F2;color:#111111;padding:6px 12px;z-index:9">MULA AWAL</div>
      <div id="labB" class="h lab light" style="left:726px;top:668px;width:254px;text-align:right;background:#F7F7F2;color:#111111;padding:6px 12px;z-index:9">MULA LAMBAT</div>
      <div id="gapWord" class="h" style="left:430px;top:740px;font-size:100px;line-height:1;font-weight:900;color:#111111;letter-spacing:-0.03em;position:absolute;z-index:9;background:#D7FF00;padding:14px 26px 20px;border-radius:22px">JURANG</div>

      <div id="masaBig" class="h" style="left:-40px;top:300px;position:absolute;z-index:2;font-size:360px;font-weight:900;color:#D7FF00;letter-spacing:-0.05em;line-height:1;opacity:0">MASA</div>
      <div id="big9" class="h" style="left:72px;top:470px;position:absolute;z-index:9;font-weight:900;font-size:196px;line-height:0.92;letter-spacing:-0.04em;color:#F7F7F2">BUKAN<br>CUKAI.</div>
      <div id="strike9" class="h" style="position:absolute;left:60px;top:726px;width:880px;height:26px;background:#D7FF00;z-index:10;transform-origin:left center"></div>
      <!-- beat 12 -->
      <div id="labQ" class="h kicker lime" style="left:72px;top:250px">SOALAN KAU</div>
      <div id="bigQ" class="h bigrow" style="left:110px;top:380px;color:#F7F7F2"><span class="rm">RM</span></div>
      <div id="cursor" class="h" style="left:352px;top:398px;width:54px;height:160px;background:#D7FF00"></div>
      <div id="blankLine" class="h" style="left:110px;top:840px;width:900px;height:14px;background:#F7F7F2"></div>

      <!-- beat 13 end card -->
      <div id="endPRS" class="h" style="left:72px;top:360px">PRS</div>
      <div id="endBrand" class="h" style="left:72px;top:700px">HAKIM SHUKOR</div>
      <div id="endL1" class="h" style="left:72px;top:820px">Edukasi sahaja — bukan nasihat pelaburan.</div>
      <div id="endL2" class="h" style="left:72px;top:864px">Baca dan fahami PDS sebelum melabur.</div>
      <div id="endL3" class="h" style="left:72px;top:940px;width:860px;font-size:26px;color:rgba(247,247,242,0.65)">Penjimatan cukai ialah anggaran dan bergantung pada kadar cukai marginal individu.</div>

      </div>
      <div id="wipe"></div>
      <div id="caption"></div>
      <div id="dot"></div>
<!--AUDIO-->
    </div>
    <script>
      window.__TIMING__ = /*__TIMING__*/null;
    </script>
    <script>
      (function () {
        const T = window.__TIMING__;
        const S = T.beats.map(b => b.s), L = T.beats.map(b => b.L);
        const at = (i, f) => S[i - 1] + (f || 0) * L[i - 1];
        const q = s => document.querySelector(s);
        const qa = s => Array.from(document.querySelectorAll(s));
        const tl = gsap.timeline({ paused: true });
        const INK = "#111111", PAPER = "#F7F7F2", LIME = "#D7FF00";
        function buildOdo(el, nDigits, commaAfter) {
          el.innerHTML = ""; const cols = [];
          for (let pos = 0; pos < nDigits; pos++) {
            const place = nDigits - 1 - pos;
            const c = document.createElement("span"); c.className = "odc";
            const t = document.createElement("span"); t.className = "odt";
            for (let d = 0; d < 11; d++) { const dd = document.createElement("div"); dd.textContent = d % 10; t.appendChild(dd); }
            c.appendChild(t); el.appendChild(c); cols.push({ t: t, place: place });
            if (pos === commaAfter) { const cm = document.createElement("span"); cm.textContent = ","; cm.style.cssText = "display:inline-block;width:.32em;text-align:left;vertical-align:bottom"; el.appendChild(cm); }
          }
          return cols;
        }
        function odoSet(cols, v, emPx) {
          cols.forEach(function (c) {
            var coord;
            if (c.place === 0) {
              coord = v % 10;                       // units roll continuously
            } else {
              var p10 = Math.pow(10, c.place);
              var digit = Math.floor(v / p10) % 10;
              var lower = v % p10;
              var t = Math.max(0, (lower / p10 - 0.9) / 0.1);   // mechanical carry in last 10% only
              coord = digit + t;
            }
            c.t.style.transform = "translateY(" + (-coord * emPx) + "px)";
          });
        }
        const cols1 = buildOdo(q("#n1val"), 4, 0);
        const cols2 = buildOdo(q("#n2val"), 3, -1);
        odoSet(cols1, 0, 236); odoSet(cols2, 0, 236);

        /* ---------- build caption blocks ---------- */
        const capRoot = q("#caption");
        T.beats.forEach((b, i) => {
          const no = i + 1;
          const base = no >= 9 ? PAPER : INK;
          const div = document.createElement("div");
          div.className = "cap"; div.id = "cap" + no;
          b.words.forEach((w, j) => {
            const sp = document.createElement("span");
            sp.className = "w" + (w.em ? " em" : ""); sp.id = "w" + no + "_" + j; sp.textContent = w.w;
            div.appendChild(sp);
          });
          capRoot.appendChild(div);
          tl.set(div, { opacity: 1 }, S[i]);
          b.words.forEach((w, j) => {
            const id = "#w" + no + "_" + j;
            const t0 = S[i] + w.ws, t1 = t0 + w.wd;
            if (w.em) {
              tl.fromTo(id, { opacity: 0, y: 26, scale: 1.32, rotation: -3 },
                { opacity: 1, y: 0, scale: 1, rotation: 0, duration: 0.24, ease: "back.out(2)" }, t0);
            } else {
              tl.fromTo(id, { opacity: 0, y: 24, scale: 0.9 },
                { opacity: 1, y: 0, scale: 1, duration: 0.18, ease: "back.out(1.8)" }, t0);
            }
            tl.set(id, { backgroundColor: LIME, color: INK }, t0);
            tl.set(id, { backgroundColor: "rgba(0,0,0,0)", color: base }, t1);
          });
          tl.to(div, { opacity: 0, duration: 0.16, ease: "power1.in" }, S[i] + L[i] - 0.16);
        });

        /* ---------- create 12 seg dots + 12 ticks ---------- */
        const segs = [];
        for (let i = 0; i < 12; i++) {
          const d = document.createElement("div");
          d.className = "seg"; d.id = "seg" + i;
          q("#segs").appendChild(d);
          gsap.set(d, { x: 72 + i * (936 - 26) / 11 });
          segs.push(d);
        }
        for (let i = 0; i < 12; i++) {
          const t = document.createElement("div");
          t.className = "tick";
          q("#ticks").appendChild(t);
          gsap.set(t, { x: 72 + i * (936 - 4) / 11 });
        }

        /* ---------- svg path prep ---------- */
        const RING_C = 2 * Math.PI * 110;
        gsap.set("#ringArc", { strokeDasharray: RING_C, strokeDashoffset: RING_C });
        const riskPath = q("#riskPath");
        const LEN_RISK = riskPath.getTotalLength();
        gsap.set(riskPath, { strokeDasharray: LEN_RISK, strokeDashoffset: LEN_RISK });
        const cA = q("#curveA"), cB = q("#curveB");
        const LEN_A = cA.getTotalLength(), LEN_B = cB.getTotalLength();
        gsap.set(cA, { strokeDasharray: LEN_A, strokeDashoffset: LEN_A });
        gsap.set(cB, { strokeDasharray: LEN_B, strokeDashoffset: LEN_B });

        function cubicPts(p0, p1, p2, p3, n) {
          const pts = [];
          for (let i = 0; i <= n; i++) {
            const t = i / n, m = 1 - t;
            pts.push([
              m * m * m * p0[0] + 3 * m * m * t * p1[0] + 3 * m * t * t * p2[0] + t * t * t * p3[0],
              m * m * m * p0[1] + 3 * m * m * t * p1[1] + 3 * m * t * t * p2[1] + t * t * t * p3[1]
            ]);
          }
          return pts;
        }
        const AP = cubicPts([110, 1150], [480, 1120], [720, 900], [930, 430], 26);
        (function () {
          const el = q("#curveA"), L0 = el.getTotalLength();
          for (let i = 0; i <= 25; i++) { const pt = el.getPointAtLength(L0 * i / 25); AP[i] = [pt.x, pt.y]; }
        })();
        const BP = cubicPts([380, 1150], [620, 1120], [800, 950], [930, 640], 26);
        q("#areaFill").setAttribute("d",
          "M " + AP.map(p => p[0].toFixed(1) + " " + p[1].toFixed(1)).join(" L ") +
          " L " + BP.slice().reverse().map(p => p[0].toFixed(1) + " " + p[1].toFixed(1)).join(" L ") + " Z");

        /* ---------- initial states ---------- */
        gsap.set("#dot", { x: 44, y: 360, scale: 0 });
        gsap.set("#cam", { scale: 1.02 });
        tl.to("#dot", { scale: 1, duration: 0.45, ease: "back.out(2)" }, 0.15);
        tl.to("#cam", { scale: 1, duration: 1.3, ease: "power2.out" }, 0.2);

        const REF_L = [6.554, 3.754, 6.054, 3.454, 4.054, 3.554, 4.154, 4.554, 3.454, 4.954, 3.154, 4.754, 3.554];
        const TS = (i, sec) => S[i - 1] + sec * (L[i - 1] / REF_L[i - 1]);

        /* ================= BEAT 1 ================= */
        tl.fromTo("#k1", { opacity: 0, y: -12 }, { opacity: 1, y: 0, duration: 0.3 }, TS(1, 0.02));
        tl.fromTo("#big1", { opacity: 0, y: 40, clipPath: "inset(0% 0% 100% 0%)" }, { opacity: 1, y: 0, clipPath: "inset(0% 0% 0% 0%)", duration: 0.45, ease: "power3.out" }, TS(1, 0.05));
        tl.to("#dot", { x: 84, y: 392, duration: 0.5, ease: "power2.inOut" }, TS(1, 0.05));
        tl.to("#cam", { scale: 1.045, duration: 0.9, ease: "power2.inOut" }, TS(3, 0.4));
        tl.to("#cam", { scale: 1, duration: 0.7, ease: "power2.inOut" }, TS(3, 2.35));
        const c1 = { v: 0 };
        tl.to(c1, { v: 3000, duration: 1.6, ease: "power3.out",
          onUpdate: () => { odoSet(cols1, c1.v, 236); } }, TS(1, 0.18));
        tl.fromTo("#lab1", { opacity: 0 }, { opacity: 1, duration: 0.3 }, TS(1, 0.35));
        segs.forEach((seg, i) => {
          tl.fromTo(seg, { opacity: 0, scale: 0 }, { opacity: 1, scale: 1, duration: 0.2, ease: "back.out(2)" }, TS(1, 3.55) + i * 0.035);
        });
        tl.fromTo("#lab12", { opacity: 0 }, { opacity: 1, duration: 0.25 }, TS(1, 4.6));

        /* ================= BEAT 2 ================= */
        tl.to(["#big1", "#lab1", "#k1"], { opacity: 0, y: -24, duration: 0.3, ease: "power1.in" }, TS(2, 0.02));
        tl.to("#lab12", { opacity: 0, duration: 0.2 }, TS(2, 0.06));
        tl.to(segs, { x: i => 72 + i * 78, width: 78, height: 96, borderRadius: 0,
          backgroundColor: INK, duration: 0.8, ease: "power3.inOut", stagger: 0.012 }, TS(2, 0.08));
        tl.to("#dot", { x: 44, y: 662, duration: 0.45, ease: "power2.inOut" }, TS(2, 0.2));
        tl.fromTo("#lab2", { opacity: 0 }, { opacity: 1, duration: 0.3 }, TS(2, 0.25));
        tl.fromTo("#chip", { opacity: 0, rotation: -6, y: -30 }, { opacity: 1, rotation: -2, y: 0, duration: 0.3, ease: "back.out(1.4)" }, TS(2, 0.4));
        tl.to("#chip", { y: 170, x: -100, duration: 0.5, ease: "power2.inOut" }, TS(2, 0.75));
        tl.to("#chipTxt", { opacity: 1, duration: 0.2 }, TS(2, 0.45));

        /* ================= BEAT 3 ================= */
        tl.to("#chipTxt", { opacity: 0, duration: 0.2 }, TS(3, 0.03));
        tl.to("#dot", { opacity: 0, duration: 0.2 }, TS(3, 0.05));
        tl.to("#segs", { opacity: 0, duration: 0.3 }, TS(3, 0.05));
        tl.to("#lab2", { opacity: 0, duration: 0.25 }, TS(3, 0.05));
        tl.to("#chip", { x: -550, y: 160, width: 240, height: 240, borderRadius: "50%",
          backgroundColor: "rgba(0,0,0,0)", borderWidth: 20, borderStyle: "solid", borderColor: LIME,
          duration: 0.65, ease: "power3.inOut" }, TS(3, 0.05));
        tl.to("#chip", { borderColor: INK, duration: 0.22, ease: "power1.inOut" }, TS(3, 0.5));
        tl.to("#chip", { opacity: 0, duration: 0.28 }, TS(3, 0.70));
        tl.to("#ringSvg", { opacity: 1, duration: 0.2 }, TS(3, 0.70));
        tl.to("#ringArc", { strokeDashoffset: RING_C * (1 - 0.11), duration: 0.55, ease: "power2.out" }, TS(3, 0.72));
        tl.fromTo("#pct", { opacity: 0, scale: 0.6 }, { opacity: 1, scale: 1, duration: 0.3, ease: "back.out(2)" }, TS(3, 0.9));
        tl.fromTo("#labPct", { opacity: 0 }, { opacity: 1, duration: 0.3 }, TS(3, 0.95));
        tl.to(["#ringSvg", "#pct", "#labPct", "#chip"], { opacity: 0, duration: 0.3 }, TS(3, 2.3));
        tl.to("#ringSvg", { scale: 0.4, transformOrigin: "328px 1000px", duration: 0.35, ease: "power2.in" }, TS(3, 2.3));
        tl.fromTo("#big2", { opacity: 0, y: 40, clipPath: "inset(0% 0% 100% 0%)" }, { opacity: 1, y: 0, clipPath: "inset(0% 0% 0% 0%)", duration: 0.45, ease: "power3.out" }, TS(3, 2.45));
        const c2 = { v: 0 };
        tl.to(c2, { v: 330, duration: 0.9, ease: "power2.out",
          onUpdate: () => { odoSet(cols2, c2.v, 236); } }, TS(3, 2.5));
        tl.fromTo("#lab3", { opacity: 0 }, { opacity: 1, duration: 0.3 }, TS(3, 2.7));
        tl.fromTo("#labIll", { opacity: 0 }, { opacity: 1, duration: 0.3 }, TS(3, 2.8));
        tl.to("#dot", { x: 84, y: 488, opacity: 1, duration: 0.45, ease: "power2.inOut" }, TS(3, 2.45));

        /* ================= BEAT 4 ================= */
        tl.to(["#big2", "#lab3", "#labIll"], { opacity: 0, y: -24, duration: 0.3 }, TS(4, 0.02));
        tl.fromTo("#k4", { opacity: 0, y: -12 }, { opacity: 1, y: 0, duration: 0.3 }, TS(4, 0.15));
        tl.to("#dot", { x: 44, y: 188, duration: 0.45, ease: "power2.inOut" }, TS(4, 0.2));
        tl.to("#dot", { x: 55, y: 745, duration: 0.45, ease: "power2.inOut" }, TS(4, 0.45));
        tl.fromTo("#bridge4", { scaleX: 0 }, { scaleX: 1, opacity: 1, duration: 1.0, ease: "power2.inOut" }, TS(4, 0.95));
        tl.to("#dot", { x: 991, y: 745, duration: 1.0, ease: "power2.inOut" }, TS(4, 0.95));

        /* ================= BEAT 5 ================= */
        tl.fromTo("#labEPF", { opacity: 0 }, { opacity: 1, duration: 0.25 }, TS(5, 0.72));
        tl.to("#bridge4", { y: 149, scaleY: 40, duration: 0.6, ease: "power3.inOut" }, TS(5, 0.08));
        tl.to("#dot", { x: 44, y: 698, duration: 0.5, ease: "power2.inOut" }, TS(5, 0.05));
        tl.fromTo("#labPRS", { opacity: 0 }, { opacity: 1, duration: 0.25 }, TS(5, 0.4));
        tl.fromTo("#barPRS", { scaleX: 0 }, { scaleX: 1, opacity: 1, duration: 0.65, ease: "power3.out" }, TS(5, 0.42));
        tl.fromTo("#lab5r", { opacity: 0 }, { opacity: 1, duration: 0.3 }, TS(5, 0.6));
        tl.to("#cam", { scale: 1.028, duration: 1.4, ease: "power1.inOut" }, TS(5, 0.2));

        /* ================= BEAT 6 ================= */
        tl.to(["#barPRS", "#labPRS", "#labEPF", "#lab5r"], { opacity: 0, y: -20, duration: 0.3 }, TS(6, 0.02));
        tl.to("#bridge4", { scaleY: 4, y: 341, duration: 0.6, ease: "power3.inOut" }, TS(6, 0.06));
        tl.fromTo("#ticks .tick", { opacity: 0, scaleY: 0 }, { opacity: 0.55, scaleY: 1, duration: 0.22, stagger: 0.02, ease: "back.out(1.6)" }, TS(6, 0.22));
        tl.fromTo(["#lab6", "#lab6b"], { opacity: 0 }, { opacity: 1, duration: 0.25 }, TS(6, 0.25));
        tl.to("#dot", { x: 76, y: 1078, scale: 1.5, duration: 0.45, ease: "power2.inOut" }, TS(6, 0.15));
        tl.to("#dot", { x: 548, duration: 0.9, ease: "power2.inOut" }, TS(6, 0.45));
        tl.to("#dot", { x: 420, duration: 0.4, ease: "power2.inOut" }, TS(6, 1.35));

        /* ================= BEAT 7 ================= */
        tl.to(["#bridge4", "#lab6", "#lab6b"], { opacity: 0, duration: 0.25 }, TS(7, 0.02));
        tl.to("#ticks .tick", { opacity: 0, duration: 0.2 }, TS(7, 0.02));
        tl.to("#riskSvg", { opacity: 1, duration: 0.2 }, TS(7, 0.04));
        tl.to("#riskPath", { strokeDashoffset: 0, duration: 1.4, ease: "none" }, TS(7, 0.08));
        const rpEl = q("#riskPath"), rpLen = rpEl.getTotalLength(), RP = [];
        for (let i = 0; i <= 20; i++) { const pt = rpEl.getPointAtLength(rpLen * i / 20); RP.push([pt.x - 17, pt.y - 17]); }
        tl.to("#dot", { x: RP[0][0], y: RP[0][1], scale: 1, duration: 0.25, ease: "power2.out" }, TS(7, 0.05));
        const rseg = 1.4 / 20;
        for (let i = 1; i <= 20; i++) {
          tl.to("#dot", { x: RP[i][0], y: RP[i][1], duration: rseg, ease: "none" }, TS(7, 0.08) + rseg * (i - 1));
        }
        tl.fromTo("#lab7", { opacity: 0 }, { opacity: 1, duration: 0.3 }, TS(7, 0.3));

        /* ================= BEAT 8 ================= */
        tl.to(["#riskSvg", "#lab7"], { opacity: 0, duration: 0.22 }, TS(8, 0.02));
        tl.to("#dot", { x: 59, y: 1121, scale: 1, duration: 0.3, ease: "power2.inOut" }, TS(8, 0.04));
        tl.fromTo("#axis8", { scaleX: 0 }, { scaleX: 1, opacity: 1, duration: 0.45, ease: "power3.out" }, TS(8, 0.06));
        tl.fromTo("#lab8", { opacity: 0, x: -24, clipPath: "inset(0% 100% 0% 0%)" }, { opacity: 1, x: 0, clipPath: "inset(0% 0% 0% 0%)", duration: 0.5, ease: "power3.out" }, TS(8, 0.3));
        tl.fromTo("#b55", { opacity: 0, scale: 1.55, rotation: -7, y: 30, clipPath: "inset(0% 0% 100% 0%)" }, { opacity: 1, scale: 1, rotation: 0, y: 0, clipPath: "inset(0% 0% 0% 0%)", duration: 0.55, ease: "back.out(1.5)" }, TS(8, 0.3));
        tl.to("#cam", { scale: 1.06, x: -18, y: -22, duration: 0.9, ease: "power2.inOut" }, TS(8, 0.3));
        tl.fromTo("#gate8", { scaleY: 0 }, { scaleY: 1, opacity: 1, duration: 0.45, ease: "power4.in" }, TS(8, 0.55));
        tl.fromTo("#lab55", { opacity: 0, y: 14 }, { opacity: 1, y: 0, duration: 0.3 }, TS(8, 0.78));
        tl.fromTo("#ripple8", { scale: 0.35, opacity: 0.95 }, { scale: 4.8, opacity: 0, duration: 0.75, ease: "power2.out" }, TS(8, 1.0));
        tl.fromTo("#ripple8", { scale: 0.3, opacity: 0.7 }, { scale: 2.9, opacity: 0, duration: 0.7, ease: "power1.out" }, TS(8, 1.22));
        tl.to("#dot", { x: 783, duration: 0.42, ease: "power3.out" }, TS(8, 0.95));
        tl.to("#dot", { scale: 1.8, duration: 0.2, yoyo: true, repeat: 1, ease: "power2.out" }, TS(8, 1.42));
        tl.to("#cam", { scale: 1.075, duration: 2.2, ease: "power1.inOut" }, TS(8, 1.3));

        /* ================= BEAT 9 : invert ================= */
        tl.to(["#axis8", "#gate8", "#b55", "#lab55", "#lab8"], { opacity: 0, duration: 0.25 }, TS(9, 0.0));
        tl.fromTo("#wipe", { clipPath: "inset(0% 0% 0% 100%)", opacity: 1 }, { clipPath: "inset(0% 0% 0% 0%)", duration: 0.5, ease: "power3.inOut" }, TS(9, 0.0));
        tl.set("#wipe", { opacity: 0 }, TS(9, 0.64));
        tl.to("#bg", { backgroundColor: "#111111", duration: 0.16, ease: "power1.in" }, TS(9, 0.42));
        tl.to(["#ruleTop", "#ruleBottom"], { stroke: PAPER, duration: 0.16 }, TS(9, 0.42));
        tl.to("#gridG", { stroke: PAPER, opacity: 0.16, duration: 0.16 }, TS(9, 0.42));
        tl.to([".hdr"], { color: PAPER, duration: 0.16 }, TS(9, 0.42));
        tl.to("#dot", { x: 44, y: 190, duration: 0.45 }, TS(9, 0.15));
        tl.to("#cam", { scale: 1, x: 0, y: 0, duration: 0.7, ease: "power2.inOut" }, TS(9, 0.05));
        tl.fromTo("#big9", { opacity: 0, clipPath: "inset(0% 0% 100% 0%)" }, { opacity: 1, clipPath: "inset(0% 0% 0% 0%)", duration: 0.5, ease: "power3.out" }, TS(9, 0.3));
        tl.fromTo("#strike9", { scaleX: 0 }, { scaleX: 1, opacity: 1, duration: 0.35, ease: "power3.out" }, TS(9, 0.78));
        tl.to(["#big9", "#strike9"], { scale: 0.3, opacity: 0, transformOrigin: "0% 0%", duration: 0.5, ease: "power3.in" }, TS(9, 1.6));
        tl.fromTo("#k9", { opacity: 0, y: -10 }, { opacity: 1, y: 0, duration: 0.3 }, TS(9, 2.05));

        /* ================= BEAT 10 ================= */
        tl.fromTo("#axis10", { scaleX: 0 }, { scaleX: 1, opacity: 0.8, duration: 0.5 }, TS(10, 0.02));
        tl.fromTo("#masaBig", { opacity: 0, x: -30 }, { opacity: 0.1, x: 20, duration: 6.5, ease: "none" }, TS(10, 0.05));
        tl.to("#cam", { scale: 1.035, duration: 2.6, ease: "power1.inOut" }, TS(10, 0.1));
        tl.fromTo(["#yr25", "#yr55"], { opacity: 0 }, { opacity: 1, duration: 0.3 }, TS(10, 0.1));
        const RIDE = 2.6;
        tl.to("#curveA", { strokeDashoffset: 0, duration: RIDE, ease: "none" }, TS(10, 0.12));
        tl.to("#dot", { x: AP[0][0] - 17, y: AP[0][1] - 17, duration: 0.3, ease: "power2.out" }, TS(10, 0.02));
        const seg = RIDE / (AP.length - 1);
        for (let i = 1; i < AP.length; i++) {
          tl.to("#dot", { x: AP[i][0] - 17, y: AP[i][1] - 17, duration: seg, ease: "none" }, TS(10, 0.12) + seg * (i - 1));
        }

        /* ================= BEAT 11 ================= */
        tl.to("#curveB", { strokeDashoffset: 0, duration: 1.3, ease: "power1.inOut" }, TS(11, 0.04));
        tl.fromTo("#labAwal", { opacity: 0 }, { opacity: 1, duration: 0.3 }, TS(11, 0.12));
        tl.fromTo("#labB", { opacity: 0 }, { opacity: 1, duration: 0.3 }, TS(11, 0.25));
        tl.to("#areaFill", { opacity: 0.9, duration: 0.15 }, TS(11, 0.4));
        tl.fromTo("#areaClipRect", { attr: { y: 1150, height: 0 } }, { attr: { y: 420, height: 730 }, duration: 0.9, ease: "power1.out" }, TS(11, 0.45));
        tl.fromTo("#gapWord", { opacity: 0, scale: 0.8, rotation: -7 }, { opacity: 1, scale: 1, rotation: -3, duration: 0.35, ease: "back.out(1.8)" }, TS(11, 0.5));
        tl.to("#dotB", { opacity: 0.9, duration: 0.3 }, TS(11, 1.36));

        /* ================= BEAT 12 ================= */
        tl.to(["#curveSvg", "#labAwal", "#labB", "#gapWord", "#k9", "#axis10", "#yr25", "#yr55"], { opacity: 0, duration: 0.3 }, TS(12, 0.02));
        tl.to("#masaBig", { opacity: 0, duration: 0.4 }, TS(12, 0.02));
        tl.to("#cam", { scale: 1, duration: 0.8, ease: "power2.inOut" }, TS(12, 0.03));
        tl.fromTo("#labQ", { opacity: 0, y: -10 }, { opacity: 1, y: 0, duration: 0.3 }, TS(12, 0.05));
        tl.fromTo("#bigQ", { opacity: 0, y: 30 }, { opacity: 1, y: 0, duration: 0.35 }, TS(12, 0.1));
        tl.fromTo("#blankLine", { scaleX: 0 }, { scaleX: 1, opacity: 1, duration: 0.6, ease: "power3.out" }, TS(12, 0.2));
        tl.fromTo("#cursor", { opacity: 0 }, { opacity: 1, duration: 0.2 }, TS(12, 0.25));
        tl.to("#cursor", { opacity: 0, duration: 0.42, repeat: 6, yoyo: true, ease: "steps(1)" }, TS(12, 0.5));
        tl.to("#dot", { x: 44, y: 430, duration: 0.45 }, TS(12, 0.05));

        /* ================= BEAT 13 ================= */
        tl.to(["#curveSvg", "#bigQ", "#labQ", "#cursor", "#gapWord", "#labAwal", "#labB"], { opacity: 0, duration: 0.4 }, TS(13, 0.02));
        tl.to("#blankLine", { x: -38, y: -180, scaleX: 0.2222, scaleY: 0.5714, backgroundColor: "#D7FF00", duration: 0.5, ease: "power3.inOut" }, TS(13, 0.04));
        tl.fromTo("#endPRS", { opacity: 0, y: 30, rotation: -4 }, { opacity: 1, y: 0, rotation: 0, duration: 0.45, ease: "power3.out" }, TS(13, 0.20));
        tl.to("#cam", { scale: 1.02, duration: 1.2, ease: "power1.out" }, TS(13, 0.03));
        tl.fromTo("#endBrand", { opacity: 0, y: 20 }, { opacity: 1, y: 0, duration: 0.4 }, TS(13, 0.2));
        tl.fromTo(["#endL1", "#endL2", "#endL3"], { opacity: 0 }, { opacity: 1, duration: 0.35, stagger: 0.08 }, TS(13, 0.3));
        tl.to("#dot", { x: 566, y: 532, scale: 1, duration: 0.45, ease: "power2.inOut" }, TS(13, 0.05));

        tl.set({}, {}, T.total);
        window.__timelines = window.__timelines || {};
        window.__timelines["main"] = tl;
        tl.seek(0);
      })();
    </script>
  </body>
</html>
