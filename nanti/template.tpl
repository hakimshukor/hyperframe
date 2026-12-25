<!doctype html>
<html lang="ms" data-resolution="portrait">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=1080, height=1920" />
    <script src="https://cdn.jsdelivr.net/npm/gsap@3.15.0/dist/gsap.min.js"></script>
    <style>
      @font-face {
        font-family: 'Archivo';
        src: url('fonts/Archivo.ttf') format('truetype');
        font-weight: 100 900;
        font-stretch: 62% 125%;
        font-display: block;
      }
      * { margin: 0; padding: 0; box-sizing: border-box; }
      html, body { width: 1080px; height: 1920px; overflow: hidden;
        background: #F7F7F2; font-family: "Archivo", "Helvetica Neue", Arial, sans-serif; }
      #root { position: relative; width: 1080px; height: 1920px; overflow: hidden; color: #111111; }
      #bg { position: absolute; inset: 0; background: #F7F7F2; z-index: 0; }
      #cam { position: absolute; left: 0; top: 0; width: 1080px; height: 1920px; transform-origin: 50% 55%; }
      #wipeD, #wipeL { position: absolute; left: 0; top: 0; width: 1080px; height: 1920px; z-index: 35; }
      #wipeD { background: #111111; clip-path: inset(0% 0% 0% 100%); }
      #wipeL { background: #F7F7F2; clip-path: inset(0% 100% 0% 0%); }
      #grain { position: absolute; inset: 0; z-index: 45; pointer-events: none; opacity: 0.07; mix-blend-mode: multiply;
        background-image: url("data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='240' height='240'><filter id='n'><feTurbulence type='fractalNoise' baseFrequency='0.9' numOctaves='2' stitchTiles='stitch'/></filter><rect width='100%' height='100%' filter='url(%23n)'/></svg>");
        background-size: 240px 240px; }
      #gridSvg, #axisSvg, #plotSvg { position: absolute; left: 0; top: 0; }
      #gridSvg { z-index: 1; }
      #axisSvg, #plotSvg { z-index: 6; }
      .hdr { position: absolute; top: 62px; font-size: 21px; font-weight: 700;
        letter-spacing: 0.24em; color: #111111; z-index: 5; }
      #hdrL { left: 72px; }
      #hdrR { right: 72px; }
      .h { opacity: 0; }
      .lab { position: absolute; font-size: 27px; font-weight: 800;
        letter-spacing: 0.14em; color: #111111; z-index: 8; }
      .bigrow { position: absolute; display: flex; align-items: baseline; gap: 18px; z-index: 8; }
      .bigrow .rm { font-size: 104px; font-weight: 900; letter-spacing: -0.02em; }
      .bigrow .num { font-size: 236px; font-weight: 900; letter-spacing: -0.045em; line-height: 1; }
      .odc { display: inline-block; overflow: hidden; height: 1em; line-height: 1; width: 0.62em; text-align: center; vertical-align: bottom; }
      .odt { display: block; line-height: 1; }
      .odt div { height: 1em; line-height: 1; }
      .dot { position: absolute; left: 0; top: 0; width: 34px; height: 34px; border-radius: 50%; z-index: 30; }
      .tk { position: absolute; top: 1150px; width: 4px; height: 16px; background: #111111; transform-origin: top center; z-index: 7; }
      .tlbl { position: absolute; top: 1176px; font-size: 30px; font-weight: 800; letter-spacing: 0.02em; color: #111111; z-index: 8; }
      .chip { position: absolute; height: 56px; display: flex; align-items: center; justify-content: center;
        font-size: 30px; font-weight: 900; letter-spacing: 0.05em; border-radius: 10px; z-index: 10; white-space: nowrap; }
      .chip.ink { background: #111111; color: #D7FF00; }
      .chip.lime { background: #D7FF00; color: #111111; }
      .chip.out { background: #F7F7F2; border: 3px solid #111111; color: #111111; }
      #caption { position: absolute; left: 72px; top: 1452px; width: 936px; z-index: 40;
        font-size: 56px; font-weight: 800; line-height: 1.14; letter-spacing: -0.012em; color: #111111; text-wrap: balance; }
      #caption .cap { position: absolute; left: 0; top: 0; width: 936px; opacity: 0; }
      #caption .w { display: inline-block; padding: 2px 8px; margin: 4px 4px 4px 0; border-radius: 10px; color: inherit; }
      #caption .w.em { font-size: 1.22em; padding: 0 12px; }
      #nantiWord, #mulaWord { position: absolute; font-weight: 900; letter-spacing: -0.045em; line-height: 0.92; color: #111111; z-index: 12; }
      #endT1, #endT2, #endT3 { position: absolute; font-size: 128px; font-weight: 900; line-height: 0.94; letter-spacing: -0.035em; color: #111111; z-index: 9; }
      #endPlate { position: absolute; background: #D7FF00; z-index: 8; transform-origin: left center; border-radius: 4px; }
      #endBrand { position: absolute; font-size: 54px; font-weight: 900; letter-spacing: 0.12em; color: #111111; z-index: 9; }
      #endL1 { position: absolute; font-size: 30px; font-weight: 700; color: rgba(17,17,17,0.84); z-index: 9; }
      #endL2 { position: absolute; font-size: 28px; font-weight: 600; line-height: 1.32; color: rgba(17,17,17,0.72); z-index: 9; }
      #endL3 { position: absolute; font-size: 27px; font-weight: 600; color: rgba(17,17,17,0.55); z-index: 9; }
      #gapPlate { position: absolute; background: #D7FF00; transform-origin: left center; z-index: 7; border-radius: 4px; }
    </style>
  </head>
  <body>
    <div id="root" data-composition-id="main" data-start="0" data-duration="48.00"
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
        <div class="hdr" id="hdrL">NANTI — SATU PERKATAAN</div>
        <div class="hdr" id="hdrR">EDUKASI · 2026</div>

        <!-- beat 1 : hook -->
        <div id="nantiWord" class="h" style="left:60px;top:700px;font-size:290px">NANTI.</div>
        <div id="pin1" class="h" style="position:absolute;left:442px;top:958px;width:8px;height:192px;background:#111111;transform-origin:top center;z-index:9"></div>
        <div id="rip1" class="h" style="position:absolute;left:406px;top:1110px;width:80px;height:80px;border:4px solid #111111;border-radius:50%;z-index:9;opacity:0"></div>

        <!-- dots -->
        <div id="dotA" class="dot" style="background:#D7FF00;border:3px solid #111111;opacity:0"></div>
        <div id="dotB" class="dot" style="background:#111111;border:0 solid transparent;opacity:0"></div>
        <div id="dotC" class="dot" style="background:#D7FF00;border:3px solid #111111;opacity:0"></div>

        <svg id="axisSvg" width="1080" height="1920" viewBox="0 0 1080 1920">
          <path id="axisPath" fill="none" stroke="#111111" stroke-width="4" stroke-linecap="round" d=""/>
        </svg>
        <svg id="plotSvg" width="1080" height="1920" viewBox="0 0 1080 1920">
          <path id="pathA" fill="none" stroke="#111111" stroke-width="10" stroke-linecap="round"/>
          <path id="pathB" fill="none" stroke="#111111" stroke-width="5" stroke-linecap="round" opacity="0.7"/>
          <path id="pathC" fill="none" stroke="#111111" stroke-width="10" stroke-linecap="round" d="M 72 1150 C 320 1130, 520 900, 660 560"/>
        </svg>

        <!-- ticks / age labels -->
        <div id="tick30" class="h tk" style="left:70px"></div>
        <div id="tick40" class="h tk" style="left:444px"></div>
        <div id="tick55" class="h tk" style="left:1006px"></div>
        <div id="lbl30" class="h tlbl" style="left:72px">30</div>
        <div id="lbl40" class="h tlbl" style="left:414px;width:64px;text-align:center">40</div>
        <div id="lbl55" class="h tlbl" style="right:72px">55</div>
        <div id="labYear" class="h" style="position:absolute;left:0;top:0;font-size:62px;font-weight:900;letter-spacing:-0.02em;color:#111111;z-index:8;opacity:0">30</div>
        <div id="umurL" class="h lab" style="left:72px;top:1088px">UMUR</div>
        <div id="tick31" class="h tk" style="left:107px"></div>
        <div id="tick33" class="h tk" style="left:182px"></div>
        <div id="tick36" class="h tk" style="left:295px"></div>
        <div id="lb31" class="h tlbl" style="left:91px;width:36px;text-align:center;font-size:26px">31</div>
        <div id="lb33" class="h tlbl" style="left:166px;width:36px;text-align:center;font-size:26px">33</div>
        <div id="lb36" class="h tlbl" style="left:279px;width:36px;text-align:center;font-size:26px">36</div>

        <!-- beat 2-3 : salary bar + weight chips -->
        <div id="barGaji" class="h" style="position:absolute;left:72px;top:250px;width:560px;height:46px;background:#111111;transform-origin:left center;z-index:6"></div>
        <div id="labGajiL" class="h lab" style="left:72px;top:200px">GAJI SAMA</div>
        <div id="labGajiR" class="h lab" style="left:352px;top:200px;width:280px;text-align:right;font-size:28px;letter-spacing:0.05em">RM500 / BULAN</div>
        <div id="chipNaik" class="h chip lime" style="left:660px;top:246px;width:190px;font-size:28px">GAJI NAIK</div>
        <div id="stack" style="position:absolute;left:0;top:0;width:0;height:0;z-index:10">
          <div id="chipN" class="h chip ink" style="left:371px;top:1056px;width:150px">NANTI</div>
          <div id="chipW1" class="h chip out" style="left:306px;top:992px;width:280px;font-size:26px">BILA GAJI NAIK</div>
          <div id="chipW2" class="h chip out" style="left:348px;top:928px;width:196px;font-size:26px">BILA STABIL</div>
          <div id="chipW3" class="h chip out" style="left:347px;top:864px;width:198px;font-size:26px">BILA FAHAM</div>
        </div>
        <div id="chipCar" class="h chip lime" style="left:96px;top:878px;width:300px;font-size:28px">TAMBAH CARUMAN</div>
        <div id="chipAlasan" class="h chip ink" style="left:296px;top:930px;width:300px;font-size:28px">TAMBAH ALASAN</div>

        <!-- beat 6 : empty 10-year block -->
        <div id="block10y" class="h" style="position:absolute;left:72px;top:1170px;width:374px;height:142px;border:4px dashed #111111;z-index:8">
          <div style="position:absolute;left:0;top:0;width:100%;height:100%;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:6px">
            <div style="font-size:62px;font-weight:900;letter-spacing:-0.02em;color:#111111">10 TAHUN</div>
            <div style="font-size:24px;font-weight:800;letter-spacing:0.22em;color:rgba(17,17,17,0.55)">KOSONG</div>
          </div>
        </div>

        <!-- beat 7 : JURANG plate -->
        <div id="plateJ" class="h" style="position:absolute;left:620px;top:830px;width:268px;height:92px;background:#D7FF00;border-radius:16px;display:flex;align-items:center;justify-content:center;font-size:64px;font-weight:900;letter-spacing:-0.03em;color:#111111;z-index:9;transform-origin:50% 50%">JURANG</div>

        <!-- beat 8 : payoff numbers -->
        <div id="labA8" class="h lab" style="left:72px;top:206px">UMUR 30 · MULA AWAL</div>
        <div id="rowA8" class="h bigrow" style="left:72px;top:242px"><span class="rm" style="font-size:72px">RM</span><span class="num" id="nA8" style="display:inline-block;font-size:128px">0</span></div>
        <div id="labB8" class="h lab" style="left:72px;top:436px">UMUR 40 · MULA LAMBAT</div>
        <div id="rowB8" class="h bigrow" style="left:72px;top:472px"><span class="rm" style="font-size:72px">RM</span><span class="num" id="nB8" style="display:inline-block;font-size:128px">0</span></div>
        <div id="labC8" class="h" style="position:absolute;left:72px;top:650px;font-size:38px;font-weight:900;letter-spacing:-0.01em;color:#111111;z-index:8">TAMBAHAN CARUMAN +RM60,000</div>
        <div id="gapPlate" class="h" style="left:72px;top:724px;width:880px;height:226px"></div>
        <div id="rowG8" class="h bigrow" style="left:98px;top:744px"><span class="rm" style="font-size:88px">RM</span><span class="num" id="nG8" style="display:inline-block;font-size:172px">0</span></div>
        <div id="labG8" class="h lab" style="left:72px;top:962px">BEZA HASIL · UMUR 55</div>

        <!-- beat 9-10 : dark stage -->
        <div id="chaseLine" class="h" style="position:absolute;left:110px;top:979px;width:860px;height:2px;background:#F7F7F2;transform-origin:left center;z-index:8"></div>
        <div id="target" style="position:absolute;left:0;top:0;width:34px;height:34px;border-radius:50%;background:#FFFFFF;z-index:30;opacity:0"></div>
        <div id="labYakin" style="position:absolute;left:520px;top:872px;width:488px;text-align:right;font-size:56px;font-weight:900;letter-spacing:-0.01em;color:#FFFFFF;z-index:12;opacity:0">CUKUP YAKIN</div>
        <div id="block10" style="position:absolute;left:130px;top:330px;width:330px;height:470px;background:rgba(247,247,242,0.16);border:4px solid rgba(247,247,242,0.85);z-index:9;opacity:0">
          <div style="position:absolute;left:0;top:0;width:100%;height:100%;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:10px">
            <div style="font-size:150px;font-weight:900;letter-spacing:-0.04em;line-height:0.9;color:#F7F7F2">10</div>
            <div style="font-size:52px;font-weight:900;letter-spacing:0.10em;color:#F7F7F2">TAHUN</div>
            <div id="tlock" style="margin-top:22px;font-size:34px;font-weight:900;letter-spacing:0.2em;color:#D7FF00;opacity:0">TERKUNCI</div>
          </div>
        </div>

        <!-- beat 11 : MULA -->
        <div id="mulaWord" class="h" style="left:60px;top:250px;font-size:300px">MULA.</div>
        <div id="axisNew" class="h" style="position:absolute;left:72px;top:1148px;width:600px;height:4px;background:#111111;transform-origin:left center;z-index:6"></div>

        <!-- beat 12 : end card -->
        <div id="endT1" class="h" style="left:72px;top:320px">MULA AWAL,</div>
        <div id="endT2" class="h" style="left:72px;top:441px">BUKAN</div>
        <div id="endPlate" class="h" style="left:54px;top:548px;width:878px;height:150px"></div>
        <div id="endT3" class="h" style="left:72px;top:562px">MULA BESAR.</div>
        <div id="endBrand" class="h" style="left:128px;top:782px">HAKIM SHUKOR</div>
        <div id="endL1" class="h" style="left:72px;top:878px">Edukasi sahaja — bukan nasihat pelaburan.</div>
        <div id="endL2" class="h" style="left:72px;top:926px;width:900px">Ilustrasi: RM500 sebulan, pulangan contoh 5% setahun (kompaun bulanan), mula umur 30 vs 40 hingga 55.</div>
        <div id="endL3" class="h" style="left:72px;top:1016px">Bukan jaminan pulangan. Fahami PDS sebelum melabur.</div>
      </div>
      <div id="wipeD"></div>
      <div id="wipeL"></div>
      <div id="grain"></div>
      <div id="caption"></div>
<!--AUDIO-->
    </div>
    <script>
      (function () {
        const T = /*__TIMING__*/null;
        const q = (s) => document.querySelector(s);
        const qa = (s) => Array.from(document.querySelectorAll(s));
        const INK = "#111111", PAPER = "#F7F7F2", LIME = "#D7FF00", WHITE = "#FFFFFF";

        const S = T.beats.map(b => b.s), L = T.beats.map(b => b.L);
        const REF = T.beats.map(b => b.ref || b.L);
        const TS = (i, sec) => S[i - 1] + sec * (L[i - 1] / REF[i - 1]);
        const DARK_BEATS = [9, 10];

        /* ---------- geometry ---------- */
        const X0 = 72, X1 = 1008, AX = 1150, SPAN = 25, RATE = 0.05 / 12, PMT = 500;
        const fv = (m) => m <= 0 ? 0 : PMT * ((Math.pow(1 + RATE, m) - 1) / RATE);
        const xOf = (age) => X0 + (age - 30) / SPAN * (X1 - X0);
        const VMAX = fv(12 * SPAN);
        const yOf = (v) => AX - (v / VMAX) * 720;

        function bendY(x, depth) {
          if (!depth) return AX;
          const xc = 446, w = 520, dx = x - xc;
          if (Math.abs(dx) >= w / 2) return AX;
          return AX + depth * 0.5 * (1 + Math.cos(2 * Math.PI * dx / w));
        }
        function renderAxis(depth, reveal) {
          const end = X0 + (X1 - X0) * Math.max(0, Math.min(1, reveal === undefined ? 1 : reveal));
          let d = "";
          for (let x = X0; x <= end + 0.001; x += 8) {
            const xx = Math.min(x, end);
            d += (d ? " L " : "M ") + xx.toFixed(1) + " " + bendY(xx, depth).toFixed(1);
          }
          q("#axisPath").setAttribute("d", d);
        }

        function buildPts(ageFrom, ageTo) {
          const pts = [];
          for (let a = ageFrom; a <= ageTo + 1e-6; a += 0.25) {
            const years = Math.max(0, a - ageFrom);
            pts.push({ age: a, x: xOf(a), y: yOf(fv(Math.round(years * 12))) });
          }
          return pts;
        }
        const PA = buildPts(30, 55), PB = buildPts(40, 55);
        const dOf = (pts) => pts.map((p, i) => (i ? "L " : "M ") + p.x.toFixed(1) + " " + p.y.toFixed(1)).join(" ");
        function cumLen(pts) {
          const c = [0];
          for (let i = 1; i < pts.length; i++) {
            c.push(c[i - 1] + Math.hypot(pts[i].x - pts[i - 1].x, pts[i].y - pts[i - 1].y));
          }
          return c;
        }
        const CA = cumLen(PA), CB = cumLen(PB);
        function ptAt(pts, cum, age) {
          if (age <= pts[0].age) return [pts[0].x, pts[0].y, 0];
          const last = pts[pts.length - 1];
          if (age >= last.age) return [last.x, last.y, 1];
          for (let i = 0; i < pts.length - 1; i++) {
            if (age <= pts[i + 1].age) {
              const f = (age - pts[i].age) / (pts[i + 1].age - pts[i].age);
              return [pts[i].x + (pts[i + 1].x - pts[i].x) * f,
                      pts[i].y + (pts[i + 1].y - pts[i].y) * f,
                      (cum[i] + (cum[i + 1] - cum[i]) * f) / cum[cum.length - 1]];
            }
          }
        }
        q("#pathA").setAttribute("d", dOf(PA));
        q("#pathB").setAttribute("d", dOf(PB));
        const LA = q("#pathA").getTotalLength(), LB = q("#pathB").getTotalLength(),
              LC = q("#pathC").getTotalLength();

        /* ---------- odometer ---------- */
        function buildOdo(el, nDigits, commaAfter) {
          el.innerHTML = "";
          const cols = [];
          for (let pos = 0; pos < nDigits; pos++) {
            const place = nDigits - 1 - pos;
            const c = document.createElement("span"); c.className = "odc";
            const t = document.createElement("span"); t.className = "odt";
            for (let d = 0; d < 11; d++) { const dd = document.createElement("div"); dd.textContent = d % 10; t.appendChild(dd); }
            c.appendChild(t); el.appendChild(c); cols.push({ t: t, place: place });
            if (pos === commaAfter) {
              const cm = document.createElement("span"); cm.textContent = ",";
              cm.style.cssText = "display:inline-block;width:.32em;text-align:left;vertical-align:bottom";
              el.appendChild(cm);
            }
          }
          return cols;
        }
        function odoSet(cols, v, cell) {
          cols.forEach(function (c) {
            var coord;
            if (c.place === 0) { coord = ((v % 10) + 10) % 10; }
            else {
              var p10 = Math.pow(10, c.place);
              var digit = Math.floor(v / p10) % 10;
              var lower = v % p10;
              var t = Math.max(0, (lower / p10 - 0.9) / 0.1);
              coord = digit + t;
            }
            c.t.style.transform = "translateY(" + (-coord * cell) + "px)";
          });
        }
        const colsA8 = buildOdo(q("#nA8"), 6, 2);
        const colsB8 = buildOdo(q("#nB8"), 6, 2);
        const colsG8 = buildOdo(q("#nG8"), 6, 2);
        odoSet(colsA8, 0, 128); odoSet(colsB8, 0, 128); odoSet(colsG8, 0, 172);

        /* ---------- timeline ---------- */
        const tl = gsap.timeline({ paused: true });
        const dotA = q("#dotA"), dotB = q("#dotB"), dotC = q("#dotC");
        const setDot = (el, x, y) => gsap.set(el, { x: x - 17, y: y - 17 });

        const stR = { x: 72 };
        const stAxis = { depth: 0, reveal: 0 };
        const stW = { depth: 0 };
        const stA = { age: 30 }, stB = { age: 40 };
        const stRide = { t: 0 };
        const stC = { t: 0 };
        const cA8 = { v: 0 }, cB8 = { v: 0 }, cG8 = { v: 0 };

        function updAxis() { renderAxis(stAxis.depth, stAxis.reveal); }
        function updW() {
          renderAxis(stW.depth, stAxis.reveal);
          setDot(dotB, 446, bendY(446, stW.depth));
          setDot(dotA, 72, bendY(72, stW.depth));
        }
        function updA() {
          const p = ptAt(PA, CA, stA.age);
          gsap.set(dotA, { x: p[0] - 17, y: p[1] - 17 });
          q("#pathA").style.strokeDashoffset = (LA * (1 - p[2])) + "px";
          const ly = q("#labYear");
          ly.textContent = String(Math.round(stA.age));
          gsap.set(ly, { x: p[0] + 22, y: p[1] - 82 });
        }
        function updB() {
          const p = ptAt(PB, CB, stB.age);
          gsap.set(dotB, { x: p[0] - 17, y: p[1] - 17 });
          q("#pathB").style.strokeDashoffset = (LB * (1 - p[2])) + "px";
        }
        function updRide() {
          stA.age = 36 + 19 * stRide.t;
          stB.age = 40 + 15 * stRide.t;
          updA(); updB();
        }
        function updC() {
          const p = q("#pathC").getPointAtLength(LC * stC.t);
          gsap.set(dotC, { x: p.x - 17, y: p.y - 17 });
          q("#pathC").style.strokeDashoffset = (LC * (1 - stC.t)) + "px";
        }

        /* ---------- captions ---------- */
        const capRoot = q("#caption");
        T.beats.forEach((b, i) => {
          if (!b.words || !b.words.length) return;
          const no = i + 1;
          const base = DARK_BEATS.indexOf(no) >= 0 ? PAPER : INK;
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

        /* ---------- init ---------- */
        q("#pathA").style.strokeDasharray = LA + "px";
        q("#pathA").style.strokeDashoffset = LA + "px";
        q("#pathB").style.strokeDasharray = LB + "px";
        q("#pathB").style.strokeDashoffset = LB + "px";
        q("#pathC").style.strokeDasharray = LC + "px";
        q("#pathC").style.strokeDashoffset = LC + "px";
        gsap.set("#cam", { scale: 1.035, x: 0, y: 0 });
        gsap.set("#target", { x: 846 - 17, y: 980 - 17 });
        setDot(dotC, 72, 1150);
        setDot(dotA, 72, 1150);
        setDot(dotB, 446, 1150);
        renderAxis(0, 0);

        /* ================= BEAT 1 : hook ================= */
        tl.set(dotA, { opacity: 1 }, 0);
        tl.to("#cam", { scale: 1, duration: 1.8, ease: "power1.out" }, TS(1, 0.1));
        tl.fromTo("#umurL", { opacity: 0 }, { opacity: 1, duration: 0.25 }, TS(1, 0.12));
        tl.fromTo("#labYear", { opacity: 0 }, { opacity: 1, duration: 0.22 }, TS(1, 0.18));
        tl.to(stR, { x: xOf(40), duration: Math.max(0.4, TS(1, 2.25) - TS(1, 0.1)), ease: "power1.inOut",
          onUpdate: () => {
            renderAxis(0, (stR.x - X0) / (X1 - X0));
            setDot(dotA, stR.x, bendY(stR.x, 0));
            const ly = q("#labYear");
            const frac = (stR.x - X0) / (xOf(40) - X0);
            ly.textContent = String(Math.round(30 + frac * 10));
            gsap.set(ly, { x: stR.x + 22, y: bendY(stR.x, 0) - 82 });
          } }, TS(1, 0.1));
        stAxis.reveal = (xOf(40) - X0) / (X1 - X0);
        tl.fromTo("#nantiWord", { opacity: 0, y: -120, scale: 1.28, clipPath: "inset(0% 0% 100% 0%)" },
          { opacity: 1, y: 0, scale: 1, clipPath: "inset(0% 0% 0% 0%)", duration: 0.42, ease: "power4.out" }, TS(1, 2.28));
        tl.fromTo("#pin1", { scaleY: 0, opacity: 0 }, { scaleY: 1, opacity: 1, duration: 0.22, ease: "power4.in" }, TS(1, 2.66));
        tl.to(dotA, { scaleX: 1.28, scaleY: 0.55, duration: 0.12, ease: "power2.out" }, TS(1, 2.84));
        tl.to(dotA, { scaleX: 1, scaleY: 1, duration: 0.3, ease: "elastic.out(1, 0.45)" }, TS(1, 2.96));
        tl.fromTo("#rip1", { scale: 0.3, opacity: 0.9 }, { scale: 3.4, opacity: 0, duration: 0.6, ease: "power2.out", immediateRender: false }, TS(1, 2.86));

        /* ================= BEAT 2 : two people ================= */
        tl.to(["#labYear", "#umurL"], { opacity: 0, duration: 0.2 }, TS(2, 0.02));
        tl.to("#pin1", { scaleY: 0, duration: 0.2, ease: "power2.in" }, TS(2, 0.04));
        tl.to("#nantiWord", { scale: 0.17, x: -74, y: 244, opacity: 0, duration: 0.46, ease: "power3.inOut" }, TS(2, 0.2));
        tl.fromTo("#chipN", { opacity: 0, scale: 0.8 }, { opacity: 1, scale: 1, duration: 0.25, ease: "back.out(1.8)" }, TS(2, 0.56));
        tl.fromTo(dotB, { opacity: 0, scale: 0.5 }, { opacity: 1, scale: 1, duration: 0.25, ease: "back.out(2)" }, TS(2, 0.78));
        tl.to(stR, { x: X0, duration: 0.62, ease: "power2.inOut",
          onUpdate: () => { setDot(dotA, stR.x, AX); } }, TS(2, 0.86));
        tl.to(stAxis, { reveal: 1, duration: 0.85, ease: "power2.inOut", onUpdate: updAxis }, TS(2, 0.82));
        tl.fromTo(["#tick30", "#tick40", "#tick55"], { scaleY: 0, opacity: 0 }, { scaleY: 1, opacity: 1, duration: 0.28, stagger: 0.06, ease: "power2.out" }, TS(2, 1.15));
        tl.fromTo(["#lbl30", "#lbl40", "#lbl55"], { opacity: 0, y: 8 }, { opacity: 1, y: 0, duration: 0.22, stagger: 0.06 }, TS(2, 1.22));
        tl.fromTo("#barGaji", { scaleX: 0, opacity: 0 }, { scaleX: 1, opacity: 1, duration: 0.55, ease: "power3.out" }, TS(2, 1.32));
        tl.fromTo(["#labGajiL", "#labGajiR"], { opacity: 0, y: 10 }, { opacity: 1, y: 0, duration: 0.22, stagger: 0.07 }, TS(2, 1.46));

        /* ================= BEAT 3 : the excuses ================= */
        tl.to(["#tick40", "#lbl40"], { opacity: 0, duration: 0.2 }, TS(3, 0.16));
        tl.to("#chipN", { scale: 1.06, duration: 0.12, yoyo: true, repeat: 1, ease: "power1.out" }, TS(3, 0.05));
        const drops = [["#chipW1", 0.95, 12], ["#chipW2", 1.85, 26], ["#chipW3", 2.50, 42]];
        drops.forEach((d) => {
          tl.fromTo(d[0], { opacity: 0, y: -90, scale: 0.9 }, { opacity: 1, y: 0, scale: 1, duration: 0.3, ease: "back.out(1.6)" }, TS(3, d[1]));
          tl.to(stW, { depth: d[2], duration: 0.45, ease: "power2.out", onUpdate: updW }, TS(3, d[1] + 0.1));
          tl.to("#stack", { y: d[2], duration: 0.45, ease: "power2.out" }, TS(3, d[1] + 0.1));
        });
        tl.to(["#chipW1", "#chipW2", "#chipW3"], { y: -40, scale: 0.4, opacity: 0, duration: 0.3, stagger: 0.04, ease: "power2.in" }, TS(3, 3.1));
        tl.to("#chipN", { scale: 1.2, duration: 0.14, yoyo: true, repeat: 1, ease: "power2.out" }, TS(3, 3.3));

        /* ================= BEAT 4 : A starts ================= */
        tl.to(stW, { depth: 0, duration: 0.5, ease: "power2.out", onUpdate: updW }, TS(4, 0.02));
        tl.to("#stack", { y: 0, duration: 0.5, ease: "power2.out" }, TS(4, 0.02));
        tl.to(["#tick40", "#lbl40"], { opacity: 1, duration: 0.25 }, TS(4, 0.06));
        tl.to("#chipN", { opacity: 0, y: -16, scale: 0.85, duration: 0.2, ease: "power2.in" }, TS(4, 0.04));
        tl.fromTo("#labYear", { opacity: 0 }, { opacity: 1, duration: 0.22 }, TS(4, 0.32));
        tl.fromTo(stA, { age: 30 }, { age: 36, duration: Math.max(0.5, TS(4, 2.35) - TS(4, 0.32)), ease: "power1.inOut", onUpdate: updA, immediateRender: false }, TS(4, 0.32));
        [["#tick31", "#lb31", 0.9], ["#tick33", "#lb33", 1.34], ["#tick36", "#lb36", 2.36]].forEach((tk) => {
          tl.fromTo(tk[0], { scaleY: 0, opacity: 0 }, { scaleY: 1, opacity: 1, duration: 0.2, ease: "back.out(2)" }, TS(4, tk[2]));
          tl.fromTo(tk[1], { opacity: 0, y: 6 }, { opacity: 1, y: 0, duration: 0.2 }, TS(4, tk[2]));
        });
        tl.to("#labYear", { opacity: 0, duration: 0.2 }, TS(4, 2.38));
        tl.to("#cam", { scale: 1.02, duration: 2.0, ease: "power1.inOut" }, TS(4, 0.4));

        /* ================= BEAT 5 : both earn more ================= */
        tl.to(["#barGaji", "#labGajiL", "#labGajiR"], { y: -36, duration: 0.45, ease: "power2.out" }, TS(5, 0.08));
        tl.fromTo("#chipNaik", { opacity: 0, scale: 0.85, y: 14 }, { opacity: 1, scale: 1, y: 0, duration: 0.26, ease: "back.out(1.8)" }, TS(5, 0.14));
        tl.fromTo("#chipCar", { opacity: 0, y: -44, scale: 0.9 }, { opacity: 1, y: 0, scale: 1, duration: 0.28, ease: "back.out(1.6)" }, TS(5, 0.78));
        tl.to("#chipCar", { x: 51, y: 141, scale: 0.25, opacity: 0, duration: 0.42, ease: "power2.in" }, TS(5, 1.34));
        tl.to(dotA, { scale: 1.45, duration: 0.16, yoyo: true, repeat: 1, ease: "power2.out" }, TS(5, 1.76));
        tl.to(stA, { age: 37.5, duration: Math.max(0.5, TS(5, 2.7) - TS(5, 1.86)), ease: "power1.inOut", onUpdate: updA }, TS(5, 1.86));
        tl.fromTo("#chipAlasan", { opacity: 0, y: -46, scale: 0.9 }, { opacity: 1, y: 0, scale: 1, duration: 0.28, ease: "back.out(1.6)" }, TS(5, 1.45));
        tl.to("#chipAlasan", { scale: 0.35, opacity: 0, y: -8, duration: 0.3, ease: "power2.in" }, TS(5, 1.95));
        tl.fromTo("#chipN", { opacity: 0, scale: 0.8 }, { opacity: 1, scale: 1.12, duration: 0.24, ease: "back.out(1.8)" }, TS(5, 1.95));
        tl.to("#chipN", { scale: 1, duration: 0.2 }, TS(5, 2.2));

        /* ================= BEAT 6 : ten empty years ================= */
        tl.to(["#tick30", "#lbl30", "#tick40", "#lbl40", "#tick31", "#tick33", "#tick36", "#lb31", "#lb33", "#lb36"], { opacity: 0, duration: 0.25 }, TS(6, 0.06));
        tl.fromTo("#block10y", { opacity: 0, clipPath: "inset(0% 100% 0% 0%)" },
          { opacity: 1, clipPath: "inset(0% 0% 0% 0%)", duration: 0.55, ease: "power3.out" }, TS(6, 0.14));
        tl.to(dotB, { scale: 1.12, duration: 0.25, yoyo: true, repeat: 1 }, TS(6, 0.5));

        /* ================= BEAT 7 : two curves ================= */
        tl.to(["#block10y", "#chipN", "#barGaji", "#labGajiL", "#labGajiR", "#chipNaik"], { opacity: 0, duration: 0.26 }, TS(7, 0.02));
        tl.to("#cam", { scale: 1.0, duration: 0.8, ease: "power2.inOut" }, TS(7, 0.05));
        tl.fromTo(stA, { age: 37.5 }, { age: 55, duration: 2.6, ease: "power1.inOut", onUpdate: updA, immediateRender: false }, TS(7, 0.15));
        tl.fromTo(stB, { age: 40 }, { age: 55, duration: 2.6, ease: "power1.inOut", onUpdate: updB, immediateRender: false }, TS(7, 0.15));
        tl.fromTo("#plateJ", { opacity: 0, scale: 0.7, rotation: -8 }, { opacity: 1, scale: 1, rotation: -3, duration: 0.38, ease: "back.out(1.8)" }, TS(7, 2.05));
        tl.to("#cam", { scale: 1.02, duration: 2.6, ease: "power1.inOut" }, TS(7, 0.15));

        /* ================= BEAT 8 : payoff ================= */
        tl.to(["#plotSvg", "#axisSvg", "#tick30", "#tick40", "#tick55", "#tick31", "#tick33", "#tick36", "#lbl30", "#lbl40", "#lbl55", "#lb31", "#lb33", "#lb36", "#plateJ", "#dotA", "#dotB"],
          { opacity: 0.08, duration: 0.35 }, TS(8, 0.02));
        tl.fromTo("#labA8", { opacity: 0, y: -10 }, { opacity: 1, y: 0, duration: 0.24 }, TS(8, 0.06));
        tl.fromTo("#rowA8", { opacity: 0, clipPath: "inset(0% 0% 100% 0%)" }, { opacity: 1, clipPath: "inset(0% 0% 0% 0%)", duration: 0.34, ease: "power3.out" }, TS(8, 0.06));
        tl.to(cA8, { v: 297755, duration: 1.05, ease: "power3.out", onUpdate: () => odoSet(colsA8, cA8.v, 128) }, TS(8, 0.14));
        tl.fromTo("#labB8", { opacity: 0, y: -10 }, { opacity: 1, y: 0, duration: 0.24 }, TS(8, 0.3));
        tl.fromTo("#rowB8", { opacity: 0, clipPath: "inset(0% 0% 100% 0%)" }, { opacity: 1, clipPath: "inset(0% 0% 0% 0%)", duration: 0.34, ease: "power3.out" }, TS(8, 0.3));
        tl.to(cB8, { v: 133644, duration: 1.05, ease: "power3.out", onUpdate: () => odoSet(colsB8, cB8.v, 128) }, TS(8, 0.36));
        tl.fromTo("#labC8", { opacity: 0, x: -16 }, { opacity: 1, x: 0, duration: 0.28, ease: "power2.out" }, TS(8, 1.2));
        tl.fromTo("#gapPlate", { scaleX: 0, opacity: 0 }, { scaleX: 1, opacity: 1, duration: 0.34, ease: "power3.out" }, TS(8, 1.46));
        tl.fromTo("#rowG8", { opacity: 0, y: 22 }, { opacity: 1, y: 0, duration: 0.28 }, TS(8, 1.55));
        tl.to(cG8, { v: 164111, duration: 1.15, ease: "power3.out", onUpdate: () => odoSet(colsG8, cG8.v, 172) }, TS(8, 1.6));
        tl.fromTo("#labG8", { opacity: 0 }, { opacity: 1, duration: 0.25 }, TS(8, 1.62));
        tl.to("#cam", { scale: 1.035, duration: 1.0, ease: "power2.inOut" }, TS(8, 0.05));

        /* ================= BEAT 9 : CUKUP YAKIN (dark) ================= */
        tl.fromTo("#wipeD", { clipPath: "inset(0% 0% 0% 100%)", opacity: 1 },
          { clipPath: "inset(0% 0% 0% 0%)", duration: 0.5, ease: "power3.inOut" }, TS(9, 0.0));
        tl.set("#wipeD", { opacity: 0 }, TS(9, 0.64));
        tl.to("#bg", { backgroundColor: INK, duration: 0.16, ease: "power1.in" }, TS(9, 0.42));
        tl.to(["#ruleTop", "#ruleBottom"], { stroke: PAPER, duration: 0.16 }, TS(9, 0.42));
        tl.to("#gridG", { stroke: PAPER, opacity: 0.14, duration: 0.16 }, TS(9, 0.42));
        tl.to(qa(".hdr"), { color: PAPER, duration: 0.16 }, TS(9, 0.42));
        tl.to(["#plotSvg", "#axisSvg", "#tick30", "#tick40", "#tick55", "#tick31", "#tick33", "#tick36", "#lbl30", "#lbl40", "#lbl55", "#lb31", "#lb33", "#lb36", "#plateJ", "#dotA",
               "#labA8", "#labB8", "#rowA8", "#rowB8", "#labC8", "#gapPlate", "#rowG8", "#labG8", "#barGaji", "#labGajiL", "#labGajiR", "#chipNaik", "#chipN"],
          { opacity: 0, duration: 0.26 }, TS(9, 0.0));
        tl.to("#cam", { scale: 1.02, x: 0, y: 0, duration: 0.7, ease: "power2.inOut" }, TS(9, 0.05));
        tl.set(dotB, { opacity: 1, backgroundColor: "rgba(0,0,0,0)", borderStyle: "solid", borderColor: PAPER, borderWidth: 6,
                       x: 150 - 17, y: 980 - 17 }, TS(9, 0.4));
        tl.fromTo("#chaseLine", { scaleX: 0, opacity: 0 }, { scaleX: 1, opacity: 1, duration: 0.4, ease: "power2.out" }, TS(9, 0.44));
        gsap.set("#target", { x: 846 - 17, y: 980 - 17 });
        tl.fromTo("#target", { opacity: 0, scale: 0.4 }, { opacity: 1, scale: 1, duration: 0.26, ease: "back.out(2)", immediateRender: false }, TS(9, 0.64));
        tl.fromTo("#labYakin", { opacity: 0, x: 44 }, { opacity: 1, x: 0, duration: 0.4, ease: "power3.out" }, TS(9, 0.66));
        const steps = [[0.86, 340, 1.0, 900], [1.32, 470, 1.46, 932], [1.78, 560, 1.92, 950], [2.22, 618, 2.34, 958]];
        steps.forEach((s) => {
          tl.to(dotB, { x: s[1] - 17, duration: 0.32, ease: "power2.inOut" }, TS(9, s[0]));
          tl.to("#target", { x: s[3] - 17, duration: 0.3, ease: "power3.out" }, TS(9, s[2]));
        });
        tl.to("#target", { scale: 1.25, duration: 0.2, yoyo: true, repeat: 1, ease: "power1.inOut" }, TS(9, 2.6));

        /* ================= BEAT 10 : time can't be bought back ================= */
        tl.to(["#chaseLine", "#target", "#labYakin"], { opacity: 0, duration: 0.24 }, TS(10, 0.03));
        tl.to(dotB, { x: 500 - 17, y: 980 - 17, duration: 0.34, ease: "power2.inOut" }, TS(10, 0.06));
        tl.fromTo("#block10", { opacity: 0, scale: 1.22, clipPath: "inset(0% 0% 100% 0%)" },
          { opacity: 1, scale: 1, clipPath: "inset(0% 0% 0% 0%)", duration: 0.42, ease: "power4.out" }, TS(10, 0.12));
        tl.to("#cam", { scale: 1.05, x: -8, y: -10, duration: 0.8, ease: "power2.inOut" }, TS(10, 0.12));
        tl.to(dotB, { x: 478 - 17, duration: 0.24, ease: "power2.in" }, TS(10, 0.62));
        tl.to(dotB, { x: 522 - 17, duration: 0.28, ease: "power2.out" }, TS(10, 0.86));
        tl.to("#block10", { x: -7, duration: 0.05, yoyo: true, repeat: 1 }, TS(10, 0.86));
        tl.to(dotB, { x: 478 - 17, duration: 0.24, ease: "power2.in" }, TS(10, 1.24));
        tl.to(dotB, { x: 522 - 17, duration: 0.28, ease: "power2.out" }, TS(10, 1.48));
        tl.to("#block10", { x: -7, duration: 0.05, yoyo: true, repeat: 1 }, TS(10, 1.48));
        tl.fromTo("#tlock", { opacity: 0, scale: 0.7 }, { opacity: 1, scale: 1, duration: 0.28, ease: "back.out(2)" }, TS(10, 0.9));

        /* ================= BEAT 11 : MULA ================= */
        tl.to(["#block10", "#dotB"], { opacity: 0, duration: 0.24 }, TS(11, 0.02));
        tl.fromTo("#wipeL", { clipPath: "inset(0% 100% 0% 0%)", opacity: 1 },
          { clipPath: "inset(0% 0% 0% 0%)", duration: 0.5, ease: "power2.inOut" }, TS(11, 0.0));
        tl.set("#wipeL", { opacity: 0 }, TS(11, 0.58));
        tl.to("#bg", { backgroundColor: PAPER, duration: 0.16 }, TS(11, 0.34));
        tl.to(["#ruleTop", "#ruleBottom"], { stroke: INK, duration: 0.16 }, TS(11, 0.34));
        tl.to("#gridG", { stroke: INK, opacity: 0.10, duration: 0.16 }, TS(11, 0.34));
        tl.to(qa(".hdr"), { color: INK, duration: 0.16 }, TS(11, 0.34));
        tl.to("#cam", { scale: 1.0, x: 0, y: 0, duration: 0.7, ease: "power2.inOut" }, TS(11, 0.03));
        tl.fromTo("#mulaWord", { opacity: 0, scale: 1.35, clipPath: "inset(0% 0% 100% 0%)" },
          { opacity: 1, scale: 1, clipPath: "inset(0% 0% 0% 0%)", duration: 0.42, ease: "power4.out" }, TS(11, 0.32));
        tl.fromTo(dotC, { opacity: 0, scale: 0 }, { opacity: 1, scale: 1, duration: 0.3, ease: "back.out(2)" }, TS(11, 0.3));
        tl.fromTo("#axisNew", { scaleX: 0, opacity: 0 }, { scaleX: 1, opacity: 1, duration: 0.7, ease: "power2.out" }, TS(11, 0.4));
        tl.to(stC, { t: 1, duration: 1.15, ease: "power1.inOut", onUpdate: updC }, TS(11, 0.62));
        tl.to("#cam", { scale: 1.03, duration: 2.2, ease: "power1.inOut" }, TS(11, 0.5));

        /* ================= BEAT 12 : end card ================= */
        tl.to(["#mulaWord", "#axisNew", "#pathC"], { opacity: 0, duration: 0.28 }, TS(12, 0.02));
        tl.fromTo("#endT1", { opacity: 0, clipPath: "inset(0% 0% 100% 0%)" }, { opacity: 1, clipPath: "inset(0% 0% 0% 0%)", duration: 0.38, ease: "power3.out" }, TS(12, 0.05));
        tl.fromTo("#endT2", { opacity: 0, clipPath: "inset(0% 0% 100% 0%)" }, { opacity: 1, clipPath: "inset(0% 0% 0% 0%)", duration: 0.38, ease: "power3.out" }, TS(12, 0.15));
        tl.fromTo("#endPlate", { scaleX: 0, opacity: 0 }, { scaleX: 1, opacity: 1, duration: 0.32, ease: "power3.out" }, TS(12, 0.24));
        tl.fromTo("#endT3", { opacity: 0, clipPath: "inset(0% 0% 100% 0%)" }, { opacity: 1, clipPath: "inset(0% 0% 0% 0%)", duration: 0.38, ease: "power3.out" }, TS(12, 0.27));
        tl.to(dotC, { x: 92 - 17, y: 808 - 17, duration: 0.5, ease: "power2.inOut" }, TS(12, 0.3));
        tl.fromTo("#endBrand", { opacity: 0, x: -18 }, { opacity: 1, x: 0, duration: 0.34 }, TS(12, 0.42));
        tl.fromTo(["#endL1", "#endL2", "#endL3"], { opacity: 0, y: 12 }, { opacity: 1, y: 0, duration: 0.28, stagger: 0.08 }, TS(12, 0.5));
        tl.to("#cam", { scale: 1.035, duration: 1.4, ease: "power1.out" }, TS(12, 0.05));

        tl.set({}, {}, T.total);
        window.__timelines = window.__timelines || {};
        window.__timelines["main"] = tl;
        tl.seek(0);
      })();
    </script>
  </body>
</html>
